import { existsSync, readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

export function previewKey() {
  let key = process.env.DEEPSEEK_API_KEY?.trim();
  const saved = fileURLToPath(new URL('../.local/deepseek.dpapi', import.meta.url));
  if (!key && process.env.DEEPSEEK_API_KEY_FILE) {
    key = readFileSync(process.env.DEEPSEEK_API_KEY_FILE, 'utf8').trim();
  }
  if (!key && process.platform === 'win32' && existsSync(saved)) {
    const command = [
      "$ErrorActionPreference='Stop'",
      '$s=ConvertTo-SecureString -String ([Console]::In.ReadToEnd().Trim())',
      "$c=[System.Net.NetworkCredential]::new('local',$s)",
      '[Console]::Out.Write($c.Password)',
    ].join(';');
    try {
      const env = { ...process.env };
      // Windows PowerShell must discover its own security module, even under pwsh.
      for (const k of Object.keys(env)) if (k.toLowerCase() === 'psmodulepath') delete env[k];
      key = execFileSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', command], {
        env,
        input: readFileSync(saved), stdio: ['pipe', 'pipe', 'pipe'], encoding: 'utf8', windowsHide: true,
      }).trim();
    } catch {
      throw Error('无法读取本机凭据。请用保存密钥的 Windows 账号启动。');
    }
  }
  if (!key || /\s/.test(key)) throw Error('缺少 DeepSeek 服务端凭据。请设置 DEEPSEEK_API_KEY 或 DEEPSEEK_API_KEY_FILE。');
  return key;
}
