import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { previewServer } from './preview-web.mjs';

// Local design review with the sample charts. Leave signed-in sessions and
// the existing five preview services alone.
const port = 8136;
const origin = 'http://127.0.0.1:' + port;
const url = origin + '/phone-preview.html?device=ios#/synastry';
const compiled = existsSync(new URL('../build/offline/main.dart.js', import.meta.url));
const web = fileURLToPath(new URL(compiled ? '../build/offline/' : '../build/web/', import.meta.url));
const running = await fetch(url, { signal: AbortSignal.timeout(1500) })
  .then(async res => res.ok && (await res.text()).includes('Jovian Phone Preview'))
  .catch(() => false);
if (!running) {
  const server = await previewServer(web, origin, {
    ACCOUNT_API_URL: '', SYNASTRY_REPORT_URL: '', FORTUNE_TIME_URL: '',
    DIVINATION_REPORT_URL: '', DESTINY_REPORT_URL: '',
  }, { compiled });
  server.listen(port, '127.0.0.1');
  await once(server, 'listening');
}
console.log(url);
if (process.platform === 'win32' && !process.argv.includes('--no-open')) {
  spawn('explorer.exe', [url], { detached: true, windowsHide: true, stdio: 'ignore' }).unref();
}
