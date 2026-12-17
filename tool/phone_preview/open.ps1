param([switch]$NoBrowser)

$ErrorActionPreference = 'Stop'
$scriptPath = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $env:JOVIAN_PHONE_PREVIEW_SCRIPT }
$project = (Resolve-Path -LiteralPath (Join-Path $scriptPath '../..')).Path
$backend = Join-Path $project 'backend'
$web = Join-Path $project 'build/web'
$origin = 'http://localhost:8085'
$preview = "$origin/phone-preview.html"
$services = @(
    @{ Name='account'; Key='ACCOUNT_API_URL'; Env='APP_ACCOUNT_PORT'; Port=61386; Entry='src/features/account/server/index.mjs' },
    @{ Name='divination'; Key='DIVINATION_REPORT_URL'; Env='DIVINATION_REPORT_PORT'; Port=61387; Entry='src/features/divination/server/index.mjs' },
    @{ Name='destiny'; Key='DESTINY_REPORT_URL'; Env='DESTINY_PORT'; Port=61388; Entry='src/features/destiny/server/index.mjs' },
    @{ Name='fortune'; Key='FORTUNE_TIME_URL'; Env='FORTUNE_TIME_PORT'; Port=61389; Entry='src/features/fortune/server/index.mjs' },
    @{ Name='synastry'; Key='SYNASTRY_REPORT_URL'; Env='SYNASTRY_PORT'; Port=61390; Entry='src/features/synastry/server/summary.mjs' }
)

function Test-LocalPort([int]$Port) {
    $client = New-Object System.Net.Sockets.TcpClient
    try { return $client.ConnectAsync('127.0.0.1', $Port).Wait(250) -and $client.Connected }
    catch { return $false }
    finally { $client.Dispose() }
}

function Find-LocalNode {
    $command = Get-Command node.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return $command.Source }
    foreach ($package in Get-AppxPackage -Name OpenAI.CodexPrimaryRuntime -ErrorAction SilentlyContinue) {
        $binary = Join-Path $package.InstallLocation 'dependencies/node/bin/node.exe'
        if (Test-Path -LiteralPath $binary) { return $binary }
    }
    throw '找不到本机 Node.js，无法启动木星环的本地服务。'
}

function Build-LocalWeb {
    $flutter = Get-Command flutter -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
    if (!$flutter) {
        $toolchain = Join-Path (Split-Path -Parent $project) 'Jovian/.local/flutter-toolchain'
        $flutter = Join-Path $toolchain 'flutter/bin/flutter.bat'
        $env:PUB_CACHE = Join-Path $toolchain 'pub-cache'
    }
    if (!(Test-Path -LiteralPath $flutter -PathType Leaf)) {
        throw '找不到 Flutter。请先用项目的本地工具链生成网页版本。'
    }
    $options = @('build','web','--release','--no-web-resources-cdn','--no-wasm-dry-run','--pwa-strategy=none','--target','src/app/main.dart')
    foreach ($service in $services) {
        $options += "--dart-define=$($service.Key)=http://localhost:$($service.Port)"
    }
    Push-Location -LiteralPath $project
    try {
        Write-Host '正在生成木星环网页版本，首次打开需要等一会儿。'
        & $flutter @options
        if ($LASTEXITCODE -ne 0) { throw '木星环网页版本生成失败。' }
    } finally { Pop-Location }
}

function Start-LocalProcess($Binary, $Arguments, $Directory, $Name) {
    $stdout = Join-Path $logs "$Name.out.log"
    $stderr = Join-Path $logs "$Name.err.log"
    Start-Process -FilePath $Binary -ArgumentList $Arguments -WorkingDirectory $Directory `
        -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
}

try {
    $appJs = Join-Path $web 'main.dart.js'
    # Worker scripts can change independently of the main bridge.
    $needsBuild = !(Test-Path -LiteralPath $appJs -PathType Leaf)
    foreach ($script in Get-ChildItem -LiteralPath (Join-Path $project 'web/doodle') -File -Filter '*.js') {
        $copy = Join-Path $web ('doodle/' + $script.Name)
        if (!(Test-Path -LiteralPath $copy -PathType Leaf) -or
            (Get-FileHash -LiteralPath $copy).Hash -ne (Get-FileHash -LiteralPath $script.FullName).Hash) {
            $needsBuild = $true
            break
        }
    }
    if ($needsBuild) { Build-LocalWeb }
    $appCode = [System.IO.File]::ReadAllText($appJs)
    $differentServices = $services | Where-Object { !$appCode.Contains("http://localhost:$($_.Port)") }
    if ($differentServices) { Build-LocalWeb }
    Copy-Item -LiteralPath (Join-Path $scriptPath 'index.html') -Destination (Join-Path $web 'phone-preview.html')

    $logs = Join-Path $project ('.local/phone-preview/' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    $env:APP_ACCOUNT_HOST = '127.0.0.1'
    $env:APP_WEB_ORIGIN = $origin
    $env:APP_ACCOUNT_ISOLATE_WEB_SESSION = '1'
    $env:DIVINATION_REPORT_BIND = '127.0.0.1'
    $env:DIVINATION_REPORT_WEB_ORIGIN = $origin
    $env:DIVINATION_REPORT_HOSTS = 'localhost:61387,127.0.0.1:61387'
    $env:DESTINY_HOST = '127.0.0.1'
    $env:DESTINY_ALLOWED_ORIGINS = $origin
    $env:FORTUNE_ACCOUNT_BASE_URL = 'http://127.0.0.1:61386'
    if (!$env:FORTUNE_FACT_DIRECTORY) {
        $env:FORTUNE_FACT_DIRECTORY = Join-Path $backend '.local/fortune-preview'
    }
    foreach ($service in $services) {
        [Environment]::SetEnvironmentVariable($service.Env, [string]$service.Port, 'Process')
    }

    $missing = @($services | Where-Object { !(Test-LocalPort $_.Port) })
    $startWeb = !(Test-LocalPort 8085)
    if ($missing.Count -gt 0 -or $startWeb) {
        $node = Find-LocalNode
        New-Item -ItemType Directory -Path $logs -Force | Out-Null
        $processes = @{}
        foreach ($service in $missing) {
            $processes[$service.Port] = Start-LocalProcess $node @('--env-file-if-exists=.env','--experimental-strip-types',$service.Entry) $backend $service.Name
        }
        if ($startWeb) {
            $webEntry = 'tool/phone_preview/serve.mjs'
            $processes[8085] = Start-LocalProcess $node @($webEntry) $project 'web'
        }
        foreach ($port in $processes.Keys) {
            $deadline = [DateTime]::UtcNow.AddSeconds(35)
            while (!(Test-LocalPort $port)) {
                if ($processes[$port].HasExited -or [DateTime]::UtcNow -ge $deadline) {
                    throw "端口 $port 的本地服务未能启动。日志位于 $logs"
                }
                Start-Sleep -Milliseconds 200
            }
        }
    }
    $response = Invoke-WebRequest -Uri $preview -UseBasicParsing -TimeoutSec 5
    if (!$response.Content.Contains('Jovian Phone Preview')) {
        throw '本地网页服务没有返回木星环手机模拟器。'
    }
    if (!$NoBrowser) { Start-Process $preview }
    Write-Output $preview
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
