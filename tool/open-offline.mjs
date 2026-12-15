import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { access } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { previewServer } from './preview-web.mjs';
import { createAccountHandler } from '../backend/src/features/account/server/handler.mjs';
import { openAccountStore } from '../backend/src/features/account/storage/account-store.mjs';

const root = new URL('../build/offline/', import.meta.url);
for (const name of ['phone-preview.html', 'main.dart.js', 'legacy-compute.js', 'canvaskit/canvaskit.wasm']) {
  await access(new URL(name, root));
}
// localhost gives the existing account handler a per-port guest cookie,
// isolated from the 127.0.0.1 live app. Never read the live database.
const host = '127.0.0.1';
const store = openAccountStore(':memory:');
for (let port = 8128; port <= 8135; port++) {
  const origin = 'http://localhost:' + port;
  const account = createAccountHandler({
    store, webOrigin: origin, isolateLocalSession: true, phoneCodesEnabled: false,
  });
  const server = await previewServer(fileURLToPath(root), origin, {}, { compiled: true, account });
  try {
    server.listen(port, host);
    await once(server, 'listening');
  } catch (err) {
    if (err.code === 'EADDRINUSE' && port < 8135) continue;
    throw err;
  }
  const url = origin + '/phone-preview.html?previewPhone=ios#/divination';
  server.once('close', () => store.close());
  console.log('木星环 · 离线版\n' + url + '\n保持窗口开启，按 Ctrl+C 退出。');
  if (process.argv.includes('--check')) {
    try {
      for (const path of ['/phone-preview.html', '/main.dart.js', '/legacy-compute.js',
        '/assets/src/features/divination/assets/tarot/nocturne-front.jpg',
        '/assets/src/features/divination/assets/tarot/nocturne-back.jpg',
        '/canvaskit/canvaskit.wasm']) {
        const res = await fetch(origin + path, { method: 'HEAD' });
        if (!res.ok || !Number(res.headers.get('content-length'))) throw new Error(path);
      }
      const catalog = await fetch(origin + '/account/agreements/catalog');
      if (!catalog.ok || !(await catalog.json())) throw new Error('Local account store');
      console.log('Offline resources OK');
    } finally {
      server.close();
    }
  } else if (process.platform === 'win32' && !process.argv.includes('--no-open')) {
    spawn('explorer.exe', [url], { detached: true, windowsHide: true, stdio: 'ignore' }).unref();
  }
  break;
}
