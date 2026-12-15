import { spawn } from 'node:child_process';

const url = 'http://127.0.0.1:8108/';
async function isRunning() {
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(1800), redirect: 'error' });
    return response.ok && (await response.text()).includes('<title>木星环</title>');
  } catch {
    return false;
  }
}

if (!await isRunning()) await import('./start-preview.mjs');
if (!process.exitCode && await isRunning()) {
  console.log('木星环 ' + url);
  if (process.platform === 'win32') {
    spawn('explorer.exe', [url], { detached: true, windowsHide: true, stdio: 'ignore' }).unref();
  }
}
