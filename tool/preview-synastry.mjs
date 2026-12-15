import { readFileSync } from 'node:fs';

// Same 144-unit artwork as SynastryCompass and SynastryCompassNeedle.
// Both archived and orbital controls pass the live angle of the gesture.
function paintRelationshipCompass(canvas, center, diameter, dark, angle, tint) {
  const ink = tint ?? A.bl(dark ? 0xffc2adee : 0xff7554ae);
  const pearl = A.bl(dark ? 0xff302548 : 0xfffcfaff);
  const fill = A.au(), state = canvas.c, origin = new A.k(0, 0);
  function polygon(x, y, ...vertices) {
    const path = A.ji();
    path.iZ(x, y);
    for (let i = 0; i < vertices.length; i += 2) path.f2(vertices[i], vertices[i + 1]);
    path.bH();
    return path;
  }
  state.save();
  state.translate(center, center);
  state.scale(diameter / 144, diameter / 144);
  canvas.c3(origin, 67.5, A.N5(ink, 6.5));
  fill.r = ink.gq();
  const ray = polygon(0, -48, 5.5, -20, -5.5, -20);
  state.save();
  for (let i = 0; i < 8; i++) {
    canvas.bD(ray, fill);
    canvas.nz(Math.PI / 4);
  }
  state.restore();
  canvas.nz(angle + Math.PI / 2);
  canvas.bD(polygon(0, -62, 16, 0, 0, 61, -16, 0), fill);
  fill.r = pearl.gq();
  canvas.bD(polygon(-8, 14, 0, 42, 8, 14), fill);
  fill.r = ink.gq();
  canvas.c3(origin, 16, fill);
  fill.r = pearl.gq();
  canvas.c3(origin, 9, fill);
  state.restore();
}

// Preserve the original selection lens, hit paths and shortest-turn animation.
export function relationshipCompass(code) {
  const start = code.indexOf('A.ab1.prototype={');
  const end = code.indexOf('A.aCM.prototype={', start);
  const angle = 'ckt(a){var s=a==null?null:a.a\nreturn((s==null?0:s)-1)*1.5707963267948966},';
  const needle = 'A.rK(B.x,r+1.5707963267948966,A.cR(a2,a2,!1,a2,new A.ab1(A.aNB(a1.f,p).a,q,a2),new A.P(k,k),!1),B.bH5)';
  const lens = 'new A.aCM(a1.e,r,s.e,q,B.bHT)';
  if (start < 0 || end < 0 || ![angle, needle, lens].every(s => code.includes(s))) {
    throw Error('无法识别合盘罗盘指针。');
  }
  const painter = `A.ab1.prototype={
aC(canvas,size){A.paintRelationshipCompass(canvas,size.a/2,size.a,this.b,this.c)},
cO(old){return old.b!==this.b||old.c!==this.c}}
`;
  return (code.slice(0, start) + painter + code.slice(end))
    .replace(angle, () => paintRelationshipCompass.toString().replace(/^function /, '') +
      ',\nckt(a){return a==null?-Math.PI/4:(a.a-1)*Math.PI/2},')
    .replace(lens, 'new A.aCM(a1.e,q?r:-Math.PI/2,s.e,q,B.bHT)')
    .replace(needle, 'A.rK(B.x,0,A.cR(a2,a2,!1,a2,new A.ab1(a1.e,r,a2),new A.P(n*.56,n*.56),!1),B.bH5)');
}

// Match the status-bar surface in SynastryPage. Read padding outside the
// Scaffold so the transparent toolbar and the ornament stay in place.
function synastryStatusBar(code) {
  const layer = 'q=A.b([new A.E7(q,m,o,k,p.z||p.x!=null,B.bHq)],j)';
  if (!code.includes(layer)) throw Error('无法识别合盘光晕图层。');
  return code.replace(layer, () => layer + `
const statusBarHeight=A.ag(a,B.bH,t.w).w.r.b
if(statusBarHeight>0){
  const surface=new A.ix(s.ax.a===B.F?B.r:B.q,true,new A.av(null,null,null,null),null)
  q.push(new A.oE(0,0,0,null,null,statusBarHeight,surface,null))
}`);
}

// The first four B.Lp entries in the archive point up, right, down and left.
// Use the Dart selection edges while keeping a2 for the original merge orbit.
function relationshipSelectionGlow(code, archivedPicker) {
  const file = new URL('../src/features/synastry/view/synastry_orb_field.dart', import.meta.url);
  const source = readFileSync(file, 'utf8');
  const edgeNames = ['topCenter', 'centerRight', 'bottomCenter', 'centerLeft'];
  const rows = [...source.matchAll(
    /\(SynastryRelationship\.\w+,\s*Alignment\.(\w+),\s*(?:Color\((0xff[\da-f]{6})\)|synastryRomanceGlow)\)/gi,
  )];
  const edges = rows.map(match => edgeNames.indexOf(match[1]));
  const colors = rows.map(match => match[2] ? Number(match[2]) : null);
  const geometry = source.match(
    /_selectionGlow\s*=\s*\(offset:\s*(0?\.\d+),\s*radius:\s*(0?\.\d+),\s*sideRadius:\s*(0?\.\d+)\)/,
  );
  const start = code.indexOf('A.a96.prototype={');
  const end = code.indexOf('A.bI3.prototype={', start);
  const painter = code.slice(start, end);
  const reach = 'a6=a3?d.$1(b):0';
  const origin = 'a9=a2.El(c2)';
  const destination = 'new A.k(k+b0*a5,j+b1*a5)';
  const tint = 'b9.b7g(c1,a,(a5+(i-a5)*b4)*b5,a1.b,';
  const draw = 'b7g(a,b,c,d,e){';
  const fade = 'm=l.$1(r?0.22:0.09)';
  const stops = 'l.$1(r?0.14:0.06),l.$1(0)],t.W),B.aPZ,null)';
  if (!geometry || edges.length !== 4 || edges.includes(-1) || start < 0 || end < 0 ||
      ![reach, origin, destination, tint, draw, fade, stops].every(part => painter.includes(part))) {
    throw Error('无法识别合盘关系光晕的绘制位置。');
  }
  const [, offset, radius, sideRadius] = geometry;
  const updated = painter
    .replace(reach, () => reach + `
const selectionEdge=a6>0?B.Lp[${JSON.stringify(edges)}[b]].a:a2
if(a6>0){
  a4=new A.k(selectionEdge.a,selectionEdge.b)
  a5=c2.b*(selectionEdge.a===0 ? ${radius} : ${sideRadius})
}
const selectionOffset=c2.b*${offset}`)
    .replace(origin, 'a9=selectionEdge.El(c2)')
    .replace(destination, 'new A.k(k+b0*selectionOffset,j+b1*selectionOffset)')
    .replace(tint, () => `const selectionColor=a6>0&&b4<1?${JSON.stringify(colors)}[b]:null
const orbTint=selectionColor==null?a1.b:b4===0?A.bl(selectionColor):A.a8(A.bl(selectionColor),a1.b,b4)
const softEdge=${archivedPicker ? 'selectionColor==null?0:1-b4' : '1'}
b9.b7g(c1,a,(a5+(i-a5)*b4)*b5,orbTint,softEdge,`)
    // The archive tapers to zero over only the last 2.5% of the radius.
    // Blend into the Dart falloff for the richer colors and back on merge.
    .replace(draw, 'b7g(a,b,c,d,softEdge,e){')
    .replace(fade, () => `m=l.$1(r ? .22-.09*softEdge : .09-.03*softEdge)
const outer=l.$1(r ? .14-.105*softEdge : .06-.045*softEdge)
const stops=softEdge===0?B.aPZ:A.b([0,.24,.45,.62,.79-.03*softEdge,.975-.075*softEdge,1],t.n)`)
    .replace(stops, () => 'outer,l.$1(0)],t.W),stops,null)');
  return code.slice(0, start) + updated + code.slice(end);
}

// Adapter for the pinned 12/13 dart2js release. The Flutter build uses the
// painter directly. Reuse its art and stagger timings here on the same canvas.
function readVines() {
  const file = new URL('../src/features/synastry/view/synastry_vines.dart', import.meta.url);
  const source = readFileSync(file, 'utf8');
  function rows(name, fields) {
    const match = source.split('const _' + name + ' = <List<double>>[')[1]?.split('];')[0];
    if (!match) throw Error('缺少合盘藤蔓路径 ' + name);
    const values = JSON.parse('[' + match.trim().replace(/,$/, '') + ']');
    for (const row of values) {
      if (!row.every(Number.isFinite) || !(0 <= row[0] && row[0] < row[1] && row[1] <= 1)
          || (fields ? row.length !== fields : row.length < 11 || (row.length - 5) % 6)) {
        throw Error('合盘藤蔓路径格式错误 ' + name);
      }
    }
    return values;
  }
  return { stems: rows('stems'), leaves: rows('leaves', 7), buds: rows('buds', 5) };
}

// Executed inside Flutter's module. A.ji / A.Oy / A.cdU are Path,
// PathMetrics and extractPath in this release. Keep the metrics per frame widget.
function makeVines(A, B, t, art) {
  const branches = art.stems.map(([start, end, width, x, y, ...points]) => {
    const path = A.ji();
    path.iZ(x, y);
    for (let i = 0; i < points.length; i += 6) path.dI(...points.slice(i, i + 6));
    const metric = new A.Oy(new A.HD(A.tw(path), false, A.b([], t.tX))).gad(0);
    return { start, end, width, path, metric };
  });
  const leaf = A.ji();
  leaf.iZ(0, 0);
  leaf.dI(.2, -.65, .59, -.63, 1, 0);
  leaf.dI(.64, -.06, .53, .46, .12, .09);
  leaf.dI(.29, .08, .46, -.14, .69, -.14);
  leaf.dI(.37, -.26, .21, .02, 0, 0);
  leaf.bH();

  function grow(time, from, to) {
    const u = Math.min(1, Math.max(0, (time - from) / (to - from)));
    return u * u * (3 - 2 * u);
  }

  return (canvas, height, progress, dark) => {
    const reach = (height / 2 - 148) / 283;
    if (reach <= 0) return;
    const spread = (1 + reach) / 2;
    const ink = A.bl(0xffaf9ad9).a6(dark ? .72 : 1);
    const stroke = A.N5(ink, 1), fill = A.au(), state = canvas.c;
    fill.r = ink.gq();
    for (const bottom of [false, true]) {
      const time = progress - (bottom ? .022 : 0);
      if (time <= branches[0].start) continue;
      const strokes = [];
      for (const {start, end, width, path, metric} of branches) {
        const f = grow(time, start, end);
        if (!f) continue;
        const line = f === 1 ? path : A.cdU(metric.a.a, metric, 0, metric.gE(0) * f, true);
        strokes.push([line, width]);
      }
      for (const right of [false, true]) {
        state.save();
        state.translate(right ? 412 : 13, bottom ? height - 148 : 148);
        state.scale(right ? -spread : spread, bottom ? -reach : reach);
        for (const [path, width] of strokes) {
          stroke.c = width;
          canvas.bD(path, stroke);
        }
        for (const [from, to, x, y, dx, dy, breadth] of art.leaves) {
          const f = grow(time, from, to);
          if (!f) continue;
          state.save();
          state.translate(x, y);
          canvas.nz(Math.atan2(dy, dx));
          state.scale(Math.hypot(dx, dy) * f, breadth * f ** 1.5);
          canvas.bD(leaf, fill);
          state.restore();
        }
        for (const [from, to, x, y, radius] of art.buds) {
          const f = grow(time, from, to);
          if (f) canvas.c3(new A.k(x, y), radius * f, fill);
        }
        state.restore();
      }
    }
  };
}

export function synastryOrnaments(code, { archivedPicker = true } = {}) {
  code = relationshipCompass(code);
  code = synastryStatusBar(code);
  code = relationshipSelectionGlow(code, archivedPicker);
  const start = code.indexOf('A.aJo.prototype={');
  const end = code.indexOf('A.bId.prototype={', start);
  const widget = 'new A.S7(s.f,l)';
  const mergeInit = 's=A.bI(null,B.arj,0,null,1,null,r)\nr.d!==$&&A.ap("_merge")';
  const old = code.slice(start, end);
  if (start < 0 || end < 0 || !old.includes('B.bGT') || !old.includes('B.buL')
      || !code.includes(widget) || !code.includes(mergeInit) || !code.includes('B.arj=new A.aY(43e5)')) {
    throw Error('无法识别合盘边框组件。');
  }

  // Replace the separate 460 ms TweenAnimationBuilder with a ListenableBuilder
  // observing the existing _merge controller. Retain the image stream, layout,
  // original frame drawing, shader, report navigation and reduced-motion path.
  const build = old.indexOf('u(a){var s,r=null,q=this.a.c?1:0');
  const listener = old.indexOf('A.bSR.prototype=');
  const builder = old.indexOf('A.bSS.prototype=');
  const painter = old.indexOf('A.a9b.prototype=');
  if (!(build > 0 && listener > build && builder > listener && painter > builder)
      || !old.includes('o.$2(q,889-q)') || !old.includes('return a.b!=this.b||a.c!==this.c')) {
    throw Error('无法识别合盘边框的绘制顺序。');
  }
  const state = old.slice(0, build) + `
u(a){
  const builder=new A.bSS()
  builder.frame=this
  return new A.db(true,new A.cz(builder,null,this.a.c,null),null)
}}
`;
  const animated = `A.bSS.prototype={
$2(context,child){
  const frame=this.frame, progress=frame.a.c.x
  const painter=new A.a9b(frame.f==null?null:frame.f.a,A.D(context).ax.a,null)
  painter.progress=progress
  if(progress>0){
    frame.paintVines??=(${makeVines.toString()})(A,B,t,${JSON.stringify(readVines())})
    painter.paintVines=frame.paintVines
  }
  const art=A.cR(null,null,false,B.bGT,painter,B.M,false)
  if(!progress)return art
  const tint=B.df.ab(Math.min(1,progress/.95))*.83
  return new A.au1(B.buL.aN(tint).gbnr(),B.DA,art,null)
},
$S:252}
`;
  const paint = old.slice(painter)
    .replace('o.$2(q,889-q)', () => 'o.$2(q,889-q)\nif(this.progress>0)this.paintVines(a,2*q,this.progress,this.c===B.F)')
    .replace('return a.b!=this.b', 'return a.progress!==this.progress||a.b!=this.b');
  // Local art review only. Park the existing animation at its last frame
  // without invoking comparison, writing history or opening a report.
  const review = `if(new URLSearchParams(window.location.search).get("synastryFrame")==="expanded"){
  r.f=true
  s.sq(1)
}`;
  return (code.slice(0, start) + state + old.slice(listener, builder) + animated + paint + code.slice(end))
    .replace(mergeInit, () => mergeInit + '\n' + review)
    .replace(widget, 'new A.S7(s.gzf(),l)');
}
