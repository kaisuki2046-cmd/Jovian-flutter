// The preview only needs the local chart engines. Use the existing lock and
// skip optional cloud SMS and Metro, without running dependency scripts.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = fileURLToPath(new URL('../backend/', import.meta.url));
const { packages } = JSON.parse(readFileSync(resolve(root, 'package-lock.json')));
const names = new Set(['astronomy-engine', 'iztro', 'lunar-javascript']);
for (const name of names) {
  const pkg = packages['node_modules/' + name];
  if (!/^(@[\w-]+\/)?[\w.-]+$/.test(name) || !pkg || new URL(pkg.resolved).origin !== 'https://registry.npmjs.org') throw Error('Unexpected package');
  for (const dep of Object.keys(pkg.dependencies ?? {})) names.add(dep);
}
const cache = resolve(root, '.local/packages');
mkdirSync(cache, { recursive: true });
await Promise.all(Array.from(names, async name => {
  const pkg = packages['node_modules/' + name];
  const file = resolve(cache, pkg.resolved.split('/').at(-1));
  const output = resolve(root, 'node_modules', name);
  const bytes = existsSync(file) ? readFileSync(file) : await (async () => {
    const res = await fetch(pkg.resolved, { redirect: 'error', signal: AbortSignal.timeout(45000) });
    if (!res.ok) throw Error(name + ' HTTP ' + res.status);
    return Buffer.from(await res.arrayBuffer());
  })();
  if ('sha512-' + createHash('sha512').update(bytes).digest('base64') !== pkg.integrity) throw Error('Invalid checksum for ' + name);
  writeFileSync(file, bytes);
  mkdirSync(output, { recursive: true });
  execFileSync('tar', ['-xzf', file, '-C', output, '--strip-components=1']);
  console.log(name, pkg.version);
}));
