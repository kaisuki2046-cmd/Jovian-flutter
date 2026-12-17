$ErrorActionPreference='Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
$zig=if($env:ZIG_EXE){$env:ZIG_EXE}else{'zig'}
$out=Join-Path $PSScriptRoot '../../web/doodle'
$obj=Join-Path ([System.IO.Path]::GetTempPath()) ("doodle-"+[guid]::NewGuid()+".o")
$opts=@('cc','-target','wasm32-freestanding','-O3','-nostdlib','-msimd128','-mbulk-memory','-ffp-contract=off','-fno-math-errno','-c','kernel.c','-o',$obj)
foreach ($mode in @('pool','solo')){
 $cc=@();$ld=@()
 if($mode -eq 'pool'){$cc=@('-matomics');$ld=@('--shared-memory')}
 & $zig @opts @cc
 if($LASTEXITCODE){exit $LASTEXITCODE}
 & $zig wasm-ld --no-entry --import-memory --max-memory=100663296 --export=__stack_pointer --strip-all @ld -o (Join-Path $out "$mode.wasm") $obj
 if($LASTEXITCODE){exit $LASTEXITCODE}
}
} finally {
  Pop-Location
  if($obj -and (Test-Path -LiteralPath $obj)){ Remove-Item -LiteralPath $obj }
}
