import { readFileSync } from 'node:fs';

// The archive runs the 12/13 Flutter engine. Read the shared control colours
// from Dart and use that engine's ClipRRect, BackdropFilter and BoxDecoration.
function controlPalette() {
  const source = readFileSync(new URL('../src/ui/frosted_glass.dart', import.meta.url), 'utf8');
  const colors = {};
  for (const name of ['frostLight', 'frostDark', 'frostSheen', 'lensLight', 'lensDark']) {
    const list = source.split('const _' + name + ' = [')[1]?.split('];')[0];
    colors[name] = Array.from(list?.matchAll(/Color\((0x[\da-f]{8})\)/gi) ?? [], m => Number(m[1]));
    if (colors[name].length !== 3) throw Error('找不到按键配色 ' + name);
  }
  return colors;
}

// These functions run inside dart2js. The existing widget owns gestures,
// semantics, layout and focus. Only its visual background is replaced.
function jovianFrost(child, radius, dark, kind, soft = false, opacity = 1) {
  const palette = CONTROL_PALETTE;
  const lens = kind === 'lens', tinted = kind === 'filled';
  const stops = lens ? (dark ? palette.lensDark : palette.lensLight)
    : tinted ? palette.frostSheen : (dark ? palette.frostDark : palette.frostLight);
  const colors = A.b(stops.map(value => {
    const color = A.bl(value);
    return opacity === 1 && !soft ? color : color.a6(soft ? .36 : color.a * opacity);
  }), t.W);
  const gradient = new A.fy(B.cm, B.dH, B.aw, colors, null, null);
  const edge = lens ? null : A.iu(A.bl(dark || tinted ? 0x42ffffff : 0x468493b4), 1);
  const fill = new A.bE(null, null, edge, radius, null, gradient, B.S);
  const surface = new A.cj(fill, B.a2, child, kind === 'dock' ? B.bHH : null);
  if (lens) return surface; // The dock and its moving selection share one blur.
  const glass = A.l1(radius, A.Gp(B.aW, surface, $.aO4(), null), B.aa, null);
  if (kind !== 'dock' && kind !== 'invite') return glass;
  const shade = new A.cL(0, B.ai, A.bl(dark ? 0x40000000 : 0x24465882), new A.k(0, 3), 10);
  const shadow = new A.bE(null, null, null, radius, A.b([shade], t.sq), null, B.S);
  return new A.cj(shadow, B.a2, glass, null);
}

function jovianButton(button, child, dark) {
  const icon = button instanceof A.aD8;
  const text = button instanceof A.a47;
  const filled = button instanceof A.yb;
  if (!icon && !text && !filled && !(button instanceof A.a15)) return child;
  // The wheel, period strip, invitation and tab switcher have a shared face.
  const group = button.a?.a?.a;
  if (button.a === B.bI0 || group === 'synastry-relationship-option' ||
      group === 'fortune-period-tab' || button.c instanceof A.bsJ ||
      (button.ay instanceof A.aJU && button.ay.c === B.bEK)) return child;
  const radius = icon || text ? B.pb : A.c5(14);
  let glass = A.jovianFrost(B.iC, radius, dark, filled ? 'filled' : 'button');
  if (icon) glass = A.cn(A.iG(glass, 32, null), null, null);
  const inset = text ? 2 : 0;
  const layers = A.b([A.kk(inset, glass, null, inset, inset, inset), child], t.p);
  return new A.bM(B.x, null, B.jH, B.G, layers, null);
}

export function applyControlGlass(update) {
  const palette = JSON.stringify(controlPalette());
  const helpers = [jovianFrost, jovianButton]
    .map(fn => fn.toString().replace(/^function /, '').replace('CONTROL_PALETTE', palette))
    .join(',\n');
  update('control glass', [
    ['c9m(a,b,c){', helpers + ',\nc9m(a,b,c){'],
  ], 'c9m(a,b,c){', 'C4:function');
  update('control blur', [['A.aZu(11,11)', 'A.aZu(15,15)']], '"aO4",()=>', '\n');
  update('a5z', [
    ['if(a3!=null)b3=a3.$3(c9,b9.gfN().a,b3)',
      'if(a3!=null)b3=a3.$3(c9,b9.gfN().a,b3)\nelse b3=A.jovianButton(q,b3,c1.ax.a===B.F)'],
  ]);
  update('outlined controls', [
    ['new A.b7(a1,1,B.J,-1)', 'new A.b7(a1.a6(0.46),1,B.J,-1)'],
  ], 'c=A.St(a5,d,"JovianSansSC"', 'c0B:function');
  update('aKK', [
    ['A.l1(B.pb,A.Gp(B.aW,new A.cj(A.c9m(B.pb,q,q&&this.d?0.36:s),B.a2,new A.bM(B.a3,s,B.b1,B.t,A.b([this.e],t.p),s),B.bHH),r,s),B.aa,s)',
      'A.jovianFrost(new A.bM(B.a3,s,B.b1,B.t,A.b([this.e],t.p),s),B.pb,q,"dock",q&&this.d)'],
  ]);
  update('bAp', [
    ['a6=B.d.Y(a4-8,1,a5*1.36)', 'a6=B.d.Y(a4+4,1,a5*1.36)'],
    ['a5=B.d.Y(a6/1.36,22,a5)', 'a5=B.d.Y(a6/1.36,Math.min(50,a5),a5)'],
  ]);
  update('selection radius', [
    ['a6=b4.gek()/2', 'a6=Math.min(b4.gek()/2,b4.a*.26)'],
  ], 'cPE(b3,b4,b5){', 'ckx(a){');
  update('bAj', [
    ['new A.ix(q.a6(q.a*(1-n)),!0,f,f)', 'A.jovianFrost(new A.ix(q.a6(q.a*(1-n)),!0,f,f),null,p,"lens",false,Math.min(1,q.a/.07)*(1-n))'],
  ]);
  update('auQ', [
    ['new A.C4(B.DC,B.iC,r.a===B.F?0.76:0.86,s)', 'A.jovianFrost(B.iC,B.pb,r.a===B.F,"invite")'],
  ]);
  update('bTw', [
    ['new A.cj(new A.bE(s.ax.k2.a6(0.91),i,i,i,i,i,B.cJ),B.a2,new A.a2(B.xy,A.bX(B.r0,i,i,i,i,22),i),i)', 'A.bX(B.r0,i,i,i,i,22)'],
  ]);
  update('abE', [
    ['new A.cj(new A.bE(r.ax.k3.a6(0.095),s,s,s,s,s,B.cJ),B.a2,new A.av(24,24,A.bX(this.d,s,s,s,s,15),s),s)', 'new A.av(24,24,A.bX(this.d,s,s,s,s,15),s)'],
  ]);
  update('aGs', [
    ['return A.dd(!1,B.L,!0,null,this.d,B.aa,s,1,null,(r==null?B.r:r).a6(0.2),new A.dk(o,new A.b7(n,1,B.J,-1)),B.C,null,B.aT)',
      'return A.jovianFrost(A.dd(!1,B.L,!0,null,this.d,B.G,null,0,null,null,null,null,null,B.ck),o,p.a===B.F,"shortcut")'],
  ]);
  update('a8x', [
    ['new A.C4(B.pb,A.iG(A.bX(B.HN,p,p,p,p,22),31,p),p,p)', 'A.iG(A.bX(B.HN,p,p,p,p,22),31,p)'],
  ]);
  update('C4', [
    ['u(a){var s=A.D(a)', 'u(a){if(this.c===B.pb)return A.jovianFrost(this.d,this.c,A.D(a).ax.a===B.F,"button")\nvar s=A.D(a)'],
  ]);
  update('aBg', [
    ['new A.cj(new A.bE(s,c,c,r,c,c,B.S),B.a2,new A.a2(B.qt,A.b_(q,B.p,c,B.i,B.k,0,c),c),c)',
      'A.jovianFrost(new A.a2(B.qt,A.b_(q,B.p,c,B.i,B.k,0,c),c),r,b.ax.a===B.F,"group")'],
  ]);
  update('a7f', [
    ['new A.cj(new A.bE(A.bl(p?4281609794:4293847287),s,A.iu(q.k3.a6(0.09),1),o,s,s,B.S),B.a2,new A.a2(B.qt,A.d_(new A.bvo(this,r,p,q)),s),s)',
      'A.jovianFrost(new A.a2(B.qt,A.d_(new A.bvo(this,r,p,q)),s),o,p,"group")'],
  ]);
}
