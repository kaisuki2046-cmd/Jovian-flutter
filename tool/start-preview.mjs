import { fork } from 'node:child_process';
import { randomBytes } from 'node:crypto';
import { once } from 'node:events';
import { existsSync } from 'node:fs';
import { copyFile, mkdir, readFile, writeFile } from 'node:fs/promises';
import { Script } from 'node:vm';
import { createServer } from 'node:net';
import { join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';
import { previewKey } from './preview-key.mjs';
import { loadBundle, previewServer } from './preview-web.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const backend = join(root, 'backend');
const state = join(root, '.local', process.argv.includes('--check') ? 'preview-check' : 'preview');
const host = '127.0.0.1';
const url = port => 'http://' + host + ':' + port;
const webPort = 8108;
const origin = url(webPort);
const compiled = existsSync(join(root, 'build', 'live', 'main.dart.js'));
const webRoot = join(root, 'build', compiled ? 'live' : 'web');
// Use the same match controls as open-match.mjs with the full app's services.
const endpoints = {
  ACCOUNT_API_URL: url(8899), DIVINATION_REPORT_URL: url(8900), DESTINY_REPORT_URL: url(8788),
  FORTUNE_TIME_URL: url(8791), SYNASTRY_REPORT_URL: url(8812),
};

// Use the existing phone simulator for direct synastry links on desktop.
// The device lives in the page, so it survives reloads and browser resizes.
async function preparePhonePreview(web) {
  if (compiled) {
    await copyFile(join(root, 'tool', 'phone_preview', 'index.html'), join(web, 'phone-preview.html'));
    return;
  }
  const loader = join(web, 'flutter_bootstrap.js');
  const original = await readFile(loader, 'utf8');
  const marker = '// Jovian phone preview';
  const load = '_flutter.loader.load({config:{';
  const call = original.split('\n').find(line => line.trim().startsWith(load));
  if (!call) throw Error('未知的 Flutter Web 启动器。');
  const start = original.indexOf(marker);
  const callIndex = original.indexOf(call);
  const base = original.slice(0, start === -1 ? callIndex : start);
  const tail = original.slice(callIndex + call.length);
  const suffix = start === -1 ? tail : tail.replace(/^\r?\n\}/, '');
  const host = 'hostElement:document.querySelector("[data-flutter-host]"),';
  const launch = call.trim().replace(host, '').replace(load, load + host);
  const bootstrap = base + marker + `
if (location.port === '${webPort}' && location.pathname === '/' &&
    location.hash === '#/synastry' && innerWidth > 520 &&
    !new URLSearchParams(location.search).has('previewPhone')) {
  location.replace('/phone-preview.html' + location.search + location.hash);
} else {
  ${launch}
}` + suffix;
  new Script(bootstrap, { filename: 'flutter_bootstrap.js' });
  await copyFile(join(root, 'tool', 'phone_preview', 'index.html'), join(web, 'phone-preview.html'));
  if (original !== bootstrap) await writeFile(loader, bootstrap);
}

if (process.argv.includes('--refresh-phone') || (compiled && process.argv.includes('--refresh-web'))) {
  await preparePhonePreview(webRoot);
  console.log('Preview folder:', webRoot);
  process.exit(0);
}
// Publish a new client on the running preview without terminating the five
// services or invalidating sessions. No server credentials are read here.
if (process.argv.includes('--refresh-web')) {
  const web = join(root, 'build', 'web');
  const loader = join(web, 'flutter_bootstrap.js');
  const original = await readFile(loader, 'utf8');
  const entry = 'main.preview.dart.js';
  const next = original.replace('"mainJsPath":"main.dart.js"', '"mainJsPath":"' + entry + '"');
  if (!next.includes('"mainJsPath":"' + entry + '"')) throw Error('未知的 Flutter Web 入口。');
  const bundle = await loadBundle(web, endpoints);
  new Script(bundle.toString('utf8'), { filename: entry });
  await writeFile(join(web, entry), bundle);
  if (original !== next) await writeFile(loader, next);
  await preparePhonePreview(web);
  console.log('Web preview updated:', entry);
  process.exit(0);
}
const children = [];
let server, stopping = false;
function stop(code = 0) {
  if (stopping) return;
  stopping = true;
  process.exitCode = code;
  server?.close();
  for (const child of children) child.kill();
}
process.once('SIGINT', () => stop());
process.once('SIGTERM', () => stop());

async function checkAvailable(port) {
  const probe = createServer();
  try {
    probe.listen(port, host);
    await once(probe, 'listening');
  } catch {
    throw Error('端口 ' + port + ' 已占用，请检查已有的木星环服务。');
  } finally {
    probe.close();
  }
}

async function ready(port, path, method) {
  for (let attempt = 0; attempt < 160 && !stopping; attempt++) {
    try {
      const res = await fetch(url(port) + path, { method, headers: { Origin: origin },
        redirect: 'error', signal: AbortSignal.timeout(1200) });
      await res.body?.cancel();
      if (res.ok && res.headers.get('access-control-allow-origin') === origin) {
        console.log('Ready', port, path);
        return;
      }
      throw Error(String(res.status));
    } catch {
      await delay(250);
    }
  }
  throw Error('服务未就绪 ' + path);
}

try {
  await Promise.all([webPort, ...Object.values(endpoints).map(u => Number(new URL(u).port))].map(checkAvailable));
  await mkdir(state, { recursive: true });
  await preparePhonePreview(webRoot);
  server = await previewServer(webRoot, origin, endpoints, { compiled });
  const apiKey = previewKey();
  const invitationKey = randomBytes(32).toString('base64url');
  const env = {
    NODE_ENV: 'development', APP_WEB_ORIGIN: origin, APP_ACCOUNT_PORT: '8899',
    APP_ACCOUNT_ISOLATE_WEB_SESSION: '1', DIVINATION_REPORT_PORT: '8900',
    DIVINATION_REPORT_DB: join(state, 'reading.sqlite'), FORTUNE_FACT_DIRECTORY: join(state, 'fortune'),
  };
  for (const key of ['SystemRoot', 'TEMP', 'TMP', 'USERPROFILE', 'PATH', 'HOME']) {
    if (process.env[key]) env[key] = process.env[key];
  }
  function launch(entry, settings) {
    const child = fork(join(backend, 'src/features', entry + '.mjs'), [], {
      cwd: backend, env: { ...env, ...settings }, windowsHide: true,
      execArgv: ['--experimental-strip-types', '--import', new URL('./preview-worker.mjs', import.meta.url).href],
    });
    children.push(child);
    child.once('error', err => { console.error(entry, err.message); stop(1); });
    child.once('exit', code => {
      if (!stopping) { console.error(entry, 'exited', code); stop(1); }
    });
  }
  launch('account/server/index', {
    APP_ACCOUNT_HOST: host, APP_ACCOUNT_DB: join(state, 'account.sqlite'),
    SYNASTRY_INVITE_ACCOUNT_KEY: invitationKey, SYNASTRY_INVITE_SERVICE_URL: endpoints.SYNASTRY_REPORT_URL,
  });
  launch('divination/server/index', {
    DIVINATION_REPORT_BIND: host, DIVINATION_REPORT_WEB_ORIGIN: origin,
    DIVINATION_REPORT_HOSTS: host + ':8900', DEEPSEEK_API_KEY: apiKey,
  });
  launch('destiny/server/index', {
    DESTINY_HOST: host, DESTINY_PORT: '8788', DESTINY_ALLOWED_ORIGINS: origin, DEEPSEEK_API_KEY: apiKey,
  });
  launch('fortune/server/index', {
    FORTUNE_TIME_PORT: '8791', FORTUNE_ACCOUNT_BASE_URL: endpoints.ACCOUNT_API_URL, DEEPSEEK_API_KEY: apiKey,
  });
  launch('synastry/server/summary', {
    SYNASTRY_PORT: '8812', SYNASTRY_INVITE_ACCOUNT_KEY: invitationKey, DEEPSEEK_API_KEY: apiKey,
    SYNASTRY_INVITE_ACCOUNT_URL: endpoints.ACCOUNT_API_URL,
    SYNASTRY_INVITE_DB: join(state, 'invitations.sqlite'), SYNASTRY_KNOWLEDGE_DB: join(state, 'synastry.sqlite'),
  });
  await Promise.all([
    ready(8899, '/account/agreements/catalog', 'GET'), ready(8900, '/reading/understand', 'OPTIONS'),
    ready(8788, '/destiny/report', 'OPTIONS'), ready(8791, '/fortune/time', 'GET'),
    ready(8812, '/synastry/summary', 'OPTIONS'),
  ]);
  server.listen(webPort, host);
  await once(server, 'listening');
  await writeFile(join(state, 'server.pid'), String(process.pid));
  console.log('木星环 ' + origin + '/');
  if (process.argv.includes('--check')) {
    const r = await fetch(origin + '/main.dart.js');
    const bundle = await r.text();
    if (!r.ok || bundle.includes(apiKey) || Object.values(endpoints).some(u => !bundle.includes(u))) {
      throw Error('Web 配置检查失败');
    }
    const denied = await fetch(endpoints.DIVINATION_REPORT_URL + '/reading/understand', {
      method: 'POST', headers: { Origin: origin, 'Content-Type': 'application/json' },
      body: JSON.stringify({ question: '周末出游如何安排？', requireModel: true }),
    });
    if (denied.status !== 401) throw Error('算事会话校验失败');
    console.log('Web configuration and account checks passed');
    stop();
  }
} catch (e) {
  console.error(e.message);
  stop(1);
}
