import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { readFile, realpath, stat } from 'node:fs/promises';
import { createServer } from 'node:http';
import { extname, isAbsolute, relative, resolve } from 'node:path';
import { pipeline } from 'node:stream/promises';
import { matchControls } from './preview-match.mjs';
import { synastryOrnaments } from './preview-synastry.mjs';
import { applyControlGlass } from './preview-frost.mjs';
import { colorNoteIcons } from './preview-note-icons.mjs';
import { blossoms } from './peach-blossoms.mjs';

const types = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.json': 'application/json', '.wasm': 'application/wasm', '.mp4': 'video/mp4',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml',
  '.wav': 'audio/wav', '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2',
};

// Mirror the zodiac branch of src/ui/orbit_dial.dart for this exact dart2js
// release. Keep the other clock (the fortune compass) and all artwork intact.
function continuousReportOrbit(code) {
  const first = code.indexOf('A.a98.prototype={\nga5W()');
  const after = code.indexOf('A.bI8.prototype=', first);
  const state = code.slice(first, after);
  const dependencies = 'p.cX()\ns=p.c';
  const sync = 'a5y(){var s=this.y&&this.x';
  if (first < 0 || after < 0 || !state.includes(dependencies) || !state.includes(sync)) {
    throw Error('无法识别星盘动画组件。');
  }
  const updated = state.replace(dependencies, `p.cX()
if(p.a.c!=null){
  const turn=p.ga5W()
  if(A.ag(p.c,B.am,t.w).w.ax)turn.bL()
  else if(!turn.gmJ()){
    const period=B.q7.a
    turn.sq(($.cw.d1$.a%period)/period)
    turn.ki()
  }
  return
}
s=p.c`).replace(sync, 'a5y(){if(this.a.c!=null)return;var s=this.y&&this.x');
  return code.slice(0, first) + updated + code.slice(after);
}

// Scope each UI change to its own widget in the pinned Flutter release.
function applyWidgetStyles(code) {
  const padding = 'new A.a7(8,6,8,6)';
  const style = (color = 'null') =>
    `A.cs(null,null,${color},null,null,null,null,null,null,null,null,14,null,null,B.b4,null,20/14,!0,null,0,null,null,null,null,null,null)`;
  function update(widget, changes, first = 'A.' + widget + '.prototype={', after = '.prototype={') {
    const start = code.indexOf(first);
    const end = code.indexOf(after, start + first.length);
    if (start < 0 || end < 0) throw Error('未找到界面组件 ' + widget);
    let body = code.slice(start, end);
    for (const [before, after] of changes) {
      if (!body.includes(before)) throw Error('无法更新界面组件 ' + widget + ' / ' + before);
      body = body.replaceAll(before, () => after);
    }
    code = code.slice(0, start) + body + code.slice(end);
  }
  applyControlGlass(update);
  colorNoteIcons(update);
  // Begin the inbox with notifications, keeping the drawer's story action.
  update('bEZ', [['if(!p.x)k.push(new A.PV(o,e))\n', '']]);
  // B.a1 is TextAlign.start. Keep the alignment scoped to body copy so
  // controls, page titles and chart labels retain their own layouts.
  const startText = (child, textStyle) =>
    'new A.BL((' + textStyle + ')??B.lH,B.a1,true,B.dp,null,B.b2,null,' + child + ',null)';
  // Keep the overview headline and paragraph on the same left edge even
  // when the orbit reduces the space available to the headline.
  update('HX', [
    ['A.X(r.e,q,q,q,q,q,q,o,q,q,q)', 'A.X(r.e,q,q,q,q,q,q,o,B.a1,q,q)'],
    ['A.X(r.f,q,q,3,B.ad,q,q,l,q,q,q)', 'A.X(r.f,q,q,3,B.ad,q,q,l,B.a1,q,q)'],
  ]);
  update('aXK', [
    ['A.X(b,s,s,s,s,s,s,s,s,s,s)', 'A.X(b,s,s,s,s,s,s,s,B.a1,s,s)'],
  ]);
  // Only the outing rows have a label. Continuations start under the copy.
  update('daily phrases', [
    ['c8b(a,b){', 'c8b(a,b,label=null){'],
    ['if(l.length===1)', 'if(l.length===1&&label==null)'],
    ['A.X(a,m,m,m,m,m,m,m,m,m,m)', 'A.X(a,m,m,m,m,m,m,m,B.R,m,m)'],
    ['?n:n+b,m,m,m,m,m,m,m,m,m,m)', '?n:n+b,m,m,m,m,m,m,m,label==null?B.R:B.a1,m,m)'],
    ['return A.ak(m,m,m,A.dO(B.ay,s,B.aO,0,0),',
      'const phrases=A.dO(label==null?B.lQ:B.ay,s,B.aO,0,0)\n' +
      'if(label!=null)a=label+" "+a\n' +
      'return A.ak(m,m,m,label==null?phrases:A.b_(A.b([' +
      'A.X(label,m,m,m,m,m,m,m,B.a1,m,m),new A.e9(1,B.aL,phrases,m)],t.p),B.D,m,B.i,B.U,4,m),'],
  ], 'c8b(a,b){', 'OL:function');
  update('a9c', [
    ['A.c8b(s+" "+p.U(r.d),"\\u3001")', 'A.c8b(p.U(r.d),"\\u3001",s)'],
    ['new A.z(r.d,B.uZ,q,q,q,q)', 'new A.z(r.d,B.uZ,B.a1,q,q,q)'],
  ]);
  update('ZG', [
    ['l=p?4:6', 'l=p?5:6'],
    ['n=q.b', 'const lines=p?A.b([],t.p):o\nn=q.b'],
    ['o.push(new A.a9c(', 'lines.push(new A.a9c('],
    ['return A.pw(', 'if(p&&lines.length)o.push(A.cn(A.a0(lines,B.D,m,B.i,B.U,l,B.m),m,m))\nreturn A.pw('],
    ['new A.z(q.a,m,m,m,m,m)', 'new A.z(q.a,m,B.a1,m,m,m)'],
  ]);
  update('a93', [[',l,B.R,o,o)', ',l,B.a1,o,o)']]);
  update('azA', [
    ['],e),B.p,i,B.i,B.k,6,i)', '],e),B.D,i,B.i,B.k,6,i)'],
    ['A.cn(A.a_L(A.a0(s,B.z,i,B.i,B.k,4,B.m),B.a74,i),i,i)', 'A.a0(s,B.z,B.a74,B.i,B.k,4,B.m)'],
  ]);
  update('OL', [
    ['A.pw(B.bEH,!1,c,B.bEC', 'A.pw(B.bEH,!0,c,B.bEC'],
    ['A.pw(B.bFK,!1,c,B.bDT', 'A.pw(B.bFK,!0,c,B.bDT'],
  ]);
  update('ZD', [
    ['q*=0.66,l=0', 'q=h.gE(i)<3&&s.some(label=>label.c.length>3)?52:q*0.66,l=0'],
    ['h.gE(i)<3?52:q,j,k,j', 'q,j,k,j'],
  ]);
  for (const widget of ['aXB', 'brq']) {
    update(widget, [['.aN(270)', '.aN(284)']]);
  }
  // Card headings start 7px after the icon. Paragraphs use the card inset.
  update('ZB', [
    ['p=a3?B.D:B.p\no=a3?5:7', 'p=B.p\no=7'],
    ['k=a3?B.Gw:B.A', 'k=B.A'],
    ['g=c.w?13:14', 'g=14'],
    ['a3?1.4285714285714286:b', '20/14'],
    ['A.Yx(c.c,i)', startText('c.c', 'i')],
    ['m=a3?B.qq:B.A', 'm=B.A'],
    ['A.Yx(c.r,a3)', startText('c.r', 'a3')],
  ]);
  update('aXz', [
    ['A.Yx(this.b,A.cef(r))', startText('this.b', 'A.cef(r)')],
  ]);
  update('OM', [['new A.Ez(B.ay,8,7,B.aO,a6,b0)', 'new A.Ez(B.lQ,8,7,B.aO,a6,b0)']]);
  update('bQZ', [['A.dO(B.ay,p,B.aO,7,7)', 'A.dO(B.lQ,p,B.aO,7,7)']]);
  update('acA', [
    ['B.h3,k,k,k)', 'B.h3,B.a1,k,k)'],
    ['o.b:o.a,k,k,k,k,k,k,k,k,k,k)],j),B.D', 'o.b:o.a,k,k,k,k,k,k,k,B.a1,k,k)],j),B.z'],
  ]);
  // Preserve the archive's left-aligned account entries and report labels.
  update('acM', [['B.p,r,B.i,B.k,0,r)', 'B.p,r,B.i,B.k,5,r)']]);
  update('abx', [
    ['A.D(a).ok.f,s,s,s,s)', 'A.D(a).ok.f,B.R,s,s,s)'],
    ['),s,s,s,s)],t.p),B.D', '),B.a1,s,s,s)],t.p),B.z'],
  ]);
  update('jV', [
    ['return A.X(r,s,s,q,p', 'return new A.cu(B.bS,s,s,A.X(r,s,s,q,p'],
    ['),s,s,s)}}', '),B.a1,s,s),s)}}'],
  ]);
  update('a7Q', [
    ['q=A.b([],r)\np=l.x\nif(p&&!h)q.push(B.btP)\np=p?B.d5:B.i', ''],
    ['q.push(A.bA(A.b_(A.b([A.bX(l.d,o,k,k,k,17),new A.e9(1,B.aL,new A.z(l.c,B.uX,k,k,k,k),k)],r),B.p,k,p,B.k,7,k),1,k))',
     'q=A.b([A.bX(l.d,o,k,k,k,17),A.bA(new A.z(l.c,B.uX,B.a1,k,k,k),1,k)],r)'],
    ['A.b_(q,B.p,k,B.i,B.k,0,k)', 'A.b_(q,B.p,k,B.i,B.k,7,k)'],
    ['if(m!=null)h.push(m)', 'if(m!=null)h.push(' + startText('m', '(a.a3(t.sp)||B.q1).w') + ')'],
  ]);
  update('aHu', ['a6', 'b2', 'a5', 'h', 'n'].map(id =>
    ['),B.D,' + id + ',B.i,B.k,12,B.m)', '),B.p,' + id + ',B.i,B.k,12,B.m)']));
  update('aHt', [
    ['new A.z(r.a,p,s,s,s,s)', 'new A.z(r.a,p,B.R,s,s,s)'],
    ['],o),B.D,s,B.i,B.k,6,B.m)', '],o),B.p,s,B.i,B.k,6,B.m)'],
  ]);
  update('mU', [['A.dO(B.ay,i,B.aO,7,7)', 'A.dO(B.lQ,i,B.aO,7,7)']]);
  // Short paragraphs in centered columns need both start alignment and
  // a leading anchor. A.cu(B.bS, ...) is Align(centerStart).
  const startBlock = child => 'new A.cu(B.bS,null,null,' + child + ',null)';
  const anchorParagraph = source => [source, startBlock(source.replace(',B.R,', ',B.a1,'))];
  update('aDe', [anchorParagraph('A.X(s,p,p,p,p,p,p,p,B.R,p,p)')]); // Profile bio
  update('a8A', [anchorParagraph('A.X(r.c,a5,a5,a5,a5,a5,a5,B.bxG,B.R,a5,a5)')]); // Story
  update('W6', [anchorParagraph('A.X(h.e,p,p,p,p,p,p,m,B.R,p,p)')]); // Hexagram theme
  update('a7u', [
    ['new A.a2(B.ej,A.X(a.a,i,i,i,i,i,i,i,B.R,i,i),i)', startBlock('A.X(a.a,i,i,i,i,i,i,i,B.a1,i,i)')],
    ...[
      'A.X(a6,a0,a0,a0,a0,a0,a0,a0,B.R,a0,a0)',
      'A.X(a2[5],a0,a0,a0,a0,a0,a0,a0,B.R,a0,a0)',
      'A.X(a2,a0,a0,a0,a0,a0,a0,a0,B.R,a0,a0)',
      'A.X(p,i,i,i,i,i,i,i,B.R,i,i)',
      'A.X(o,s,s,s,s,s,s,s,B.R,s,s)',
      'new A.z(m,k,B.R,k,k,k)',
    ].map(anchorParagraph),
  ]);
  update('Gc', [
    anchorParagraph('A.X(r,m,m,m,m,m,m,m,B.R,m,m)'),
    ['o.push(B.bDI)', 'o.push(' + startBlock('B.bDI') + ')'],
  ]);
  update('about notice', [[',null,B.R,null,', ',null,B.a1,null,']], 'B.bDI=new A.z(', 'B.bDJ=');
  update('aGo', [[',r,B.R,o,o,o)', ',r,B.a1,o,o,o)']]);
  // Only prose is centered in these particular release widgets. Do not
  // change unrelated TextAlign.center constants in the rest of the bundle.
  for (const widget of [
    'a53', 'aPW',                    // Login and archive notices
    'a7s', 'bxX', 'aby',             // Assistant speech, tips and reading notes
    'aEF', 'pL',                     // Message notices
    'bSX', 'bSr', 'Am',              // Synastry notices
  ]) {
    update(widget, [[',B.R,', ',B.a1,']]);
  }
  // Personal report cards and details use the same tint throughout a topic.
  update('U8', [
    ['p=this.e,o=q.a6(p?0.19:0.09)', 'o=q.a6(0.09)'],
    ['q.a6(p?0.29:0.15)', 'q.a6(0.15)'],
    ['l=p?11:9,k=p?6:4,', ''],
    ['q=p?14:11.5\n', ''],
    ['new A.a7(l,k,l,k)', padding],
    ['A.cs(s,s,j,s,s,s,s,s,s,s,s,q,s,s,p?B.b4:B.bd,s,s,!0,s,s,s,s,s,s,s,s)', style('j')],
    [style('j') + ',s,s,s)', style('j') + ',B.R,s,s)'],
  ]);
  // Keep the funnel chart colors, but use the wealth tone for its tag.
  update('aLf', [
    ['new A.U8(A.AN(a,this.c),B.wS,!0,j)', 'new A.U8(A.AN(a,this.c),this.d,!1,j)'],
  ]);
  // Synastry report, profile tags and chart house labels.
  update('VN', [
    ['p=this.d,o=p?q.k3:q.k2.a6(0.62)', 'o=q.k2.a6(0.62)'],
    ['n=r.ok.at\nif(n==null)p=s\nelse{n=n.qz(p?q.k2:q.k3,B.aZ)\np=n}', 'n=' + style('q.k3') + '\n'],
    ['B.asj,new A.z(this.c,p,', padding + ',new A.z(this.c,n,'],
  ]);
  update('aGt', [
    ['B.btu,h,B.asn,h,B.aq', 'B.btu,h,' + padding + ',h,B.aq'],
    ['g.ok.Q,h)', style() + ',h)'],
  ]);
  update('aLi', [
    ['e.a(l.b).i(0,"label")),i,i,i,i,i,i,i,i,i,i)', 'e.a(l.b).i(0,"label")),i,i,i,i,i,i,' + style() + ',i,i,i)'],
  ]);
  return code;
}

// Use the app's own Flutter canvas in this pinned build. Reuse only the
// CustomPainter interface of the topic art, leaving its prototype untouched.
function vectorPeachBlossoms(code) {
  const start = code.indexOf('A.ZI.prototype={');
  const end = code.indexOf('A.am9.prototype=', start);
  const old = code.slice(start, end);
  const rotation = 'B.aWS[B.c.M(A.aNg(this.c),3)]';
  if (start < 0 || end < 0 || !old.includes('peach_blossom/') || !old.includes(rotation)) {
    throw Error('无法识别每日桃花图案。');
  }
  const vector = `A.ZI.prototype={
u(a){
  const name=${rotation}, layers=${JSON.stringify(blossoms)}[name]
  const painter=new A.adi(B.aw5,null,null,null)
  painter.blossom=name
  painter.cO=previous=>previous.blossom!==name
  painter.aC=(canvas,size)=>{
    const scale=Math.min(size.a,size.b)/64, state=canvas.c
    if(scale<=0)return
    state.save()
    state.translate(size.a/2,size.b/2+1.5*scale)
    canvas.aN(scale)
    for(const layer of layers){
      const paint=A.au()
      paint.r=A.bl(0xff000000+parseInt(layer.color,16)).gq()
      let path,center
      if(layer.path){
        path=new A.aO($.a4().r,B.w,null,null,A.b([],t.v))
        path.C(new A.bu(...layer.path[0]))
        for(let j=1;j<layer.path.length;j++)path.C(new A.bz(...layer.path[j]))
        path.C(new A.ed())
      }else center=new A.k(layer.circle[0],layer.circle[1])
      state.save()
      canvas.nz(layer.angle*Math.PI/180)
      for(let i=0;i<layer.count;i++){
        if(path)canvas.bD(path,paint)
        else canvas.c3(center,layer.circle[2],paint)
        if(i+1<layer.count)canvas.nz(2*Math.PI/layer.count)
      }
      state.restore()
    }
    state.restore()
  }
  return new A.av(this.d,this.d,A.cR(null,null,!1,null,painter,B.M,!1),null)
}}
`;
  return code.slice(0, start) + vector + code.slice(end);
}

// The immutable archive remains available for rebuilding and hash checks.
export async function loadBundle(web, endpoints, { archivedPicker = false } = {}) {
  const bytes = await readFile(resolve(web, 'main.dart.js'));
  if (createHash('sha256').update(bytes).digest('hex') !==
      '57016b8a459683637bfd3477f731ad26fe541445b92227d9641f89a43ee8cb9c') {
    throw Error('需要 12 月 13 日的原版 Flutter Web 构建。');
  }
  let code = bytes.toString('utf8');
  for (const [setting, url] of Object.entries(endpoints)) {
    const argument = new RegExp('ag6\\("[^"]*","' + setting + '"\\)', 'g');
    const count = code.match(argument)?.length;
    if (count !== (setting === 'FORTUNE_TIME_URL' ? 2 : 1)) throw Error(setting);
    code = code.replace(argument, 'ag6("' + url + '","' + setting + '")');
  }
  // Omit the offline-only rule label. The online service still requires consent.
  const offline = 'if(k&&a6==null&&a3)j.push(B.bCz)';
  if (!code.includes(offline)) throw Error('Unexpected offline build');
  code = continuousReportOrbit(code.replace(offline, ''));
  code = synastryOrnaments(code, { archivedPicker });
  code = vectorPeachBlossoms(applyWidgetStyles(code));
  return Buffer.from(archivedPicker ? code : matchControls(code));
}

export async function previewServer(root, origin, endpoints, options) {
  const web = await realpath(root);
  // A full source build already contains its widgets and public endpoints.
  // Only the pinned archive needs the legacy adapters.
  const bundle = options?.compiled ? null : await loadBundle(web, endpoints, options);
  const host = new URL(origin).host;
  const csp = [
    "default-src 'self'", "connect-src 'self' " + Object.values(endpoints).join(' '),
    "script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval' blob:", "style-src 'self' 'unsafe-inline'",
    "font-src 'self' data: blob:", "img-src 'self' data: blob:", "media-src 'self' data: blob:",
    "worker-src 'self' blob:", "object-src 'none'", "base-uri 'self'", "frame-ancestors 'none'",
  ].join('; ');
  return createServer(async (req, res) => {
    if (req.headers.host !== host) return res.writeHead(403).end();
    if (options?.account && req.url.startsWith('/account/')) {
      return options.account(req, res);
    }
    if (!['GET', 'HEAD'].includes(req.method)) return res.writeHead(405).end();
    try {
      const { pathname } = new URL(req.url, origin);
      const name = pathname === '/' ? 'index.html' : decodeURIComponent(pathname.slice(1));
      if (name.includes(':') || name.includes('\\') || name.split('/').some(p => p.startsWith('.'))) {
        return res.writeHead(404).end();
      }
      const file = await realpath(resolve(web, name));
      const inside = relative(web, file);
      if (isAbsolute(inside) || inside.startsWith('..')) return res.writeHead(404).end();
      const info = await stat(file);
      if (!info.isFile()) return res.writeHead(404).end();
      const main = bundle != null && /^(?:main|main\.preview)\.dart\.js$/i.test(inside);
      res.writeHead(200, {
        'Content-Length': main ? bundle.length : info.size,
        'Content-Type': types[extname(file).toLowerCase()] ?? 'application/octet-stream',
        'Content-Security-Policy': csp, 'X-Content-Type-Options': 'nosniff',
        'Cache-Control': 'no-store', 'Referrer-Policy': 'no-referrer',
      });
      if (req.method === 'HEAD') res.end();
      else if (main) res.end(bundle);
      else await pipeline(createReadStream(file), res);
    } catch {
      if (!res.headersSent && !res.destroyed) res.writeHead(404).end();
    }
  });
}
