// The 12/13 preview loads an immutable Flutter bundle (hash checked in
// preview-web.mjs). Draw on its own Canvas; retain the original widgets,
// gesture recognizers, labels, callbacks, focus order and report flow.
// Mirror _InwardDrag in the Flutter picker. Decide between turning and
// pulling once, using the initial movement from the selected disc.
function matchInwardDrag(selected, start, radius) {
  if (selected == null) return null;
  const [ux,uy] = [[0,-1],[1,0],[0,1],[-1,0]][selected.a];
  const x = start.a-radius, y = start.b-radius;
  if (Math.hypot(x-ux*radius*.70,y-uy*radius*.70) > radius*.296+3) return null;
  const threshold = Math.min(radius*.42,(x*ux+y*uy)*.8);
  return {
    locked:false, progress:0,
    update(point) {
      const dx = start.a-point.a, dy = start.b-point.b;
      const inward = dx*ux+dy*uy, sideways = Math.abs(dx*uy-dy*ux);
      if (!this.locked) {
        if (Math.hypot(dx,dy)<5) return true;
        if (inward<=sideways*1.2) return false;
        this.locked = true;
      }
      this.progress = sideways>radius*.25 ? 0 : Math.max(0,Math.min(1,inward/threshold));
      return true;
    }
  };
}

function matchArt(dark) {
  const hue = n => A.bl(0xff000000 + n);
  const iris = hue(dark ? 0xc2adee : 0x7554ae);
  const gold = hue(dark ? 0xf4d191 : 0xbc8644);
  const ivory = hue(dark ? 0x312844 : 0xfcfaff);
  const white = hue(0xffffff);
  const text = hue(dark ? 0xede6ff : 0x453758);
  const tau = 2 * Math.PI;
  const gradient = colors => new A.fy(B.cm, B.dH, B.aw, A.b(colors, t.W), null, null);
  const shadow = (color, blur, y) =>
    A.b([new A.cL(0, B.ai, color, new A.k(0, y), blur)], t.sq);
  const style = (color, size, tracking = 0, weight = B.b4) =>
    A.cs(null,null,color,null,null,null,null,null,null,null,null,size,null,null,
      weight,null,null,true,null,tracking,null,null,null,null,null,null);
  const custom = (key, draw, child = null) => {
    const painter = new A.adi(B.aw5, null, null, null);
    painter.artKey = key + ':' + dark;
    painter.cO = prev => prev.artKey !== painter.artKey;
    painter.aC = draw;
    return A.cR(child, null, false, null, painter, B.M, false);
  };
  function canvasTools(canvas) {
    const fill = color => {
      const p = A.au();
      p.r = color.gq();
      return p;
    };
    function circle(x, y, r, color, width = 0) {
      const point = new A.k(x, y);
      if (Array.isArray(color)) {
        const paint = fill(white);
        paint.x = gradient(color).hA(A.fB(point, r));
        canvas.c3(point, r, paint);
      } else canvas.c3(point, r, width ? A.N5(color, width) : fill(color));
    }
    function lines(pts, color, width = 0) {
      const path = A.ji();
      path.iZ(...pts[0]);
      for (const pt of pts.slice(1)) path.f2(...pt);
      if (!width) path.bH();
      canvas.bD(path, width ? A.N5(color, width) : fill(color));
    }
    function star(x, y, r, color) {
      const p = A.ji(), k = .14*r;
      p.iZ(x, y-r);
      for (const [dx,dy,tx,ty] of [[k,-k,.85*r,0],[k,k,0,r],[-k,k,-.85*r,0],[-k,-k,0,-r]]) {
        p.dI(x+dx,y+dy,x+dx,y+dy,x+tx,y+ty);
      }
      canvas.bD(p, fill(color));
    }
    function glow(x, y, radius, colors, stops) {
      const paint = fill(white);
      const point = new A.k(x, y);
      paint.sfd(new A.jM(B.x,.5,B.aw,null,0,A.b(colors,t.W),A.b(stops,t.n),null)
        .hA(A.fB(point,radius)));
      canvas.c3(point, radius, paint);
    }
    return {circle, lines, star, glow};
  }
  function dial(canvas, size) {
    const {circle, lines, star, glow} = canvasTools(canvas);
    const r = size.a/2;
    const at = (a, f) => [r + r*f*Math.cos(a), r + r*f*Math.sin(a)];
    const edge = iris.a6(dark ? .52 : .39);
    glow(r,r,r,dark
      ?[hue(0x8065ab).a6(.44),hue(0x3c3161).a6(.22),hue(0x231742).a6(0)]
      :[hue(0xebe3f8),hue(0xeae4ff).a6(.59),hue(0xd9c4fa).a6(0)],[0,.63,1]);
    for (const [ratio, color, thickness] of [
      [.887,iris.a6(.28),.8],[.70,edge,1.1],[.50,iris.a6(.22),.7],[.36,gold.a6(.48),.9]
    ]) circle(r,r,r*ratio,color,thickness);
    for (let i=0;i<120;i++) {
      if(i%30<8 || i%30>22) continue;
      const a = i*tau/120, major = i%5===0;
      lines([at(a,major?.76:.81),at(a,.854)],iris.a6(major?.53:.32),major?1.1:.7);
    }
    for (let i=0;i<4;i++) {
      const a = (i+.5)*tau/4;
      circle(...at(a,.70),r*.083,ivory);
      star(...at(a,.70),r*.073,iris);
      circle(...at(a,.887),2,gold);
      circle(...at(a,.50),1.6,iris);
      for(const sign of [-1,1]) circle(...at(a+sign*.17,.70),1.25,iris.a6(.73));
    }
    for (let i=0;i<4;i++) {
      const [x,y] = at(i*tau/4,.70), radius = r*.28;
      const shade = dark?B.r:iris;
      glow(x,y+2.5,radius*1.32,[shade.a6(.18),shade.a6(.14),shade.a6(.04),shade.a6(0)],[0,.69,.87,1]);
      circle(x,y,radius,dark?[hue(0x493e68),hue(0x251c3b)]:[white,hue(0xf7f3ff)]);
      circle(x,y,radius-.6,edge,1);
      circle(x,y,radius-3,iris.a6(.13),.8);
    }
  }
  function pointer(angle, active, dragging, ink, glow, progress) {
    return custom('pointer'+[angle,active,dragging,ink.gq(),progress], (canvas,size) => {
      const {circle} = canvasTools(canvas);
      const c = size.a/2;
      if (!active) return;
      const reach = c*(.70-.42*progress), radius = c*.296;
      const x = c + reach*Math.cos(angle), y = c + reach*Math.sin(angle);
      const rim = A.a8(ink,hue(dark?0xb6abbc:0xbcb0b9),.48);
      circle(x,y,radius,ivory);
      circle(x,y,radius,glow.a6(dragging?.17:.25));
      circle(x,y,radius-1.1,rim,dragging?1.5:2);
      circle(x,y,radius-3.5,white.a6(dark?.35:.86),1);
      if (progress>0) {
        const arc = A.ji();
        arc.C(new A.mk(A.fB(new A.k(x,y),radius-1.1),-Math.PI/2,tau*progress,true));
        canvas.bD(arc,A.N5(ink,2.5));
      }
    });
  }
  // Match the five filled sections of _LoveKnot. The gaps show the background
  // through the crossings, even over the moving gradient.
  function knot(canvas, x, y, gap, ink) {
    const cord = A.ji();
    cord.iZ(-123,-3);
    cord.f2(-81,-3);
    cord.dI(-59,-3,-42,-7,-24,-13);
    cord.dI(-20,-10,-17,-5,-15,1);
    cord.dI(-34,9,-57,13,-80,13);
    cord.f2(-123,13);
    cord.bH();
    cord.iZ(-72,-8);
    cord.dI(-67,-25,-53,-36,-34,-36);
    cord.dI(-14,-36,-4,-23,6,-4);
    cord.f2(-8,2.5);
    cord.dI(-16,-13,-22,-20,-34,-20);
    cord.dI(-43,-20,-50,-15,-54,-9);
    cord.f2(-72,-8);
    cord.bH();
    cord.iZ(-69,17);
    cord.f2(-50,15);
    cord.dI(-46,18,-42,19,-37,19);
    cord.dI(-17,19,6,-4,47,-11);
    cord.dI(50,-7,51,-1,49,5);
    cord.dI(14,12,-10,36,-38,36);
    cord.dI(-52,36,-63,29,-69,17);
    cord.bH();
    cord.iZ(0,-24);
    cord.dI(14,-32,24,-36,36,-36);
    cord.dI(56,-36,72,-20,72,0);
    cord.dI(72,20,55,36,34,36);
    cord.dI(23,36,13,32,6,25);
    cord.f2(22,17);
    cord.dI(25,19,29,20,34,20);
    cord.dI(46,20,55,11,55,0);
    cord.dI(55,-11,46,-20,35,-20);
    cord.dI(27,-20,18,-16,8,-10);
    cord.bH();
    cord.iZ(74,-14);
    cord.dI(91,-15,106,-17,123,-18);
    cord.f2(123,-1);
    cord.f2(75,2);
    cord.dI(76,-3,76,-8,74,-14);
    cord.bH();
    const paint = A.au();
    paint.r = ink.gq();
    const state = canvas.c;
    state.save();
    state.translate(x,y);
    state.scale(gap/240,gap/240);
    canvas.bD(cord,paint);
    state.restore();
  }
  function pair(canvas, size, diameter, gap, shade, active, progress) {
    const {circle} = canvasTools(canvas);
    const mid = size.a/2, r = diameter/2, y = r+7, edge = active?shade:iris;
    for (const side of [-1,1]) {
      const x = mid+side*(r+gap/2);
      circle(x,y,r-.5,edge.a6(.64),1.1);
      const arc = A.ji();
      arc.C(new A.mk(A.fB(new A.k(x,y),r+3),-.88*Math.PI,.76*Math.PI,true));
      canvas.bD(arc,A.N5(iris.a6(.43),.85));
      if(progress!=null) {
        const a = side*progress*tau - Math.PI/2;
        const trail = A.ji();
        trail.C(new A.mk(A.fB(new A.k(x,y),r),a-side*.73,side*.73,true));
        canvas.bD(trail,A.N5(edge.a6(.72),1.5));
        circle(x+Math.cos(a)*r,y+Math.sin(a)*r,1.9,edge);
      }
    }
    const silk = A.a8(edge,hue(dark ? 0x9f9aa6 : 0xc5c0c6),.60);
    knot(canvas,mid,y,gap,silk);
  }
  function heading(context,selected) {
    const lang = A.R(context,B.l,t.D)??B.j;
    const prompts = lang===B.Y
      ? ['Swipe Family down','Swipe Friendship left','Swipe Romance up','Swipe Collaboration right']
      : ['按住亲情，下滑合盘','按住友情，左滑合盘','按住爱情，上滑合盘','按住合作，右滑合盘'];
    const initial = lang===B.Y ? 'Choose the relationship you want to test' : '选择你想测试的关系';
    const label = selected==null ? initial : prompts[selected.a];
    const title = A.X(label,null,null,null,null,null,null,
        style(hue(dark?0xded2f4:0x65517f),14,label.length>4?0:2,B.bd),B.R,null,null);
    const ornament = sign => new A.av(30,12,custom('rule'+sign,(canvas,size)=>{
      const {lines} = canvasTools(canvas), x = sign<0?26:4;
      lines([[x,3],[x+3,6],[x,9],[x-3,6]],iris);
      for(let i=0;i<6;i++) lines([[x+sign*i*4,6],[x+sign*(i+1)*4,6]],iris.a6(.44-.065*i),.9);
    }),null);
    return label.length>10 ? title :
      A.b_(A.b([ornament(-1),title,ornament(1)],t.p),B.p,null,B.d5,B.U,8,null);
  }
  // Keep a tap and keyboard alternative on the compass.
  function compassTarget(context, radius, onStart, angle) {
    const label = (A.R(context,B.l,t.D)??B.j).U('开始合盘');
    const face = custom("compass"+angle, (canvas,size) => {
      A.paintRelationshipCompass(canvas,size.a/2,radius*.56,dark,angle,hue(dark?0xbdafd8:0x8973af));
    });
    const size = Math.max(48,radius*.56);
    const style = A.jr(null,B.O,null,null,null,null,null,null,null,null,null,iris,
      null,null,null,B.M,B.C,B.A,null,B.fX,null,B.Eh,null,B.fW,null,null);
    const button = A.aI(false,A.iG(face,size,null),null,null,true,new A.aq('synastry-compass-start',t.O),null,onStart,null,style);
    const target = A.mL(button,false,label,null,null);
    return A.cn(A.iG(new A.l0(new A.abM(null,null),B.aa,target,null),size,null),null,null);
  }
  return {dial, pointer, pair, heading, compassTarget, style, shadow, gradient, hue, iris, text, custom};
}

// Only replace the archived widgets' visual layers, after the common theme
// and ornament updates. Fail closed if the locked Flutter bundle changes.
export function matchControls(code) {
  function change(before, after) {
    const start = code.indexOf(before);
    if (start < 0 || code.indexOf(before,start+before.length) >= 0)
      throw Error('合盘控件版本不匹配 ' + before.slice(0,56));
    code = code.slice(0,start)+after+code.slice(start+before.length);
  }
  function section(first,last,body) {
    const i=code.indexOf(first), j=code.indexOf(last,i+first.length);
    if (i<0 || j<0 || j-i>7000) throw Error('合盘绘制层不匹配 '+first);
    change(code.slice(i,j),body);
  }
  change('c9m(a,b,c){', matchInwardDrag.toString().replace(/^function /,'')+',\n'+matchArt.toString().replace(/^function /,'')+',\nc9m(a,b,c){');
  change('r.Q=B.atY\nr.r=B.q.a6(this.c===B.F?0.72:1).gq()', [
    'const strength=this.c===B.F?.46+.26*this.progress:.59+.41*this.progress',
    'const matrix=B.aNs.slice();matrix[15]*=strength;matrix[19]*=strength',
    'r.Q=new A.ps(null,null,A.b(matrix,t.n),B.mp)',
    'r.r=B.q.gq()',
  ].join('\n'));
  change('i=B.d.Y(b*0.212,48,98)', 'i=B.d.Y(b*.222,52,92)');
  change('s=B.d.Y(b*0.54,144,B.d.Y(c*0.45,144,208))',
    's=B.d.Y(b*.72,152,B.d.Y(c*.48,152,276))');
  // Drop the old animated heart/fingerprint painter, keeping the page state.
  change('new A.E5(i,n,r,new A.bSX(q,i,b*0.048,m,k,l,j,o>16,s,b*0.656),p)',
    'new A.bSX(q,i,B.d.Y(b*.19,46,82),m,k,l,j,c,s,B.d.Y(b*.67,172,264)).$3(p,p,p)');
  change('d.a(a)\nd.a(b)\nd.a(c)\nd=f.a\ns=f.d','d=f.a\ns=f.d');
  section('if(p===B.a2m||p===B.a2n||f.w)o=12','q=d.w\nm=d.gfn()',`
n=t.p
o=q
`);
  section('l=A.iG(new A.KL(q,l,d.gb9e(),e),f.x,b)','i=A.b([],n)',`
j=d.gagS()?d.gbfm():e
l=A.iG(Object.assign(new A.KL(q,l,d.gb9e(),e),{onStart:j}),f.x,b)
`);
  section('return A.a0(A.b([B.ax,o,A.a0(A.b([l,new A.av(e,q,e,e),new A.auP(c,j,p,k,e)', ',\n$C:"$3"', `
const compact=f.w<440, short=f.w<350
const title=A.matchArt(A.D(d.c).ax.a===B.F).heading(d.c,j==null?null:d.w)
const box=children=>A.a0(A.b(children,n),B.p,e,B.i,B.U,0,B.m)
const space=h=>new A.av(e,h,e,e)
const dial=box([space(compact?4:10),title,space(short?6:compact?10:16),l])
const status=new A.av(f.y,e,A.a0(i,B.z,e,B.i,B.k,0,B.m),e)
return A.a0(A.b([B.ax,o,dial,status],n),B.p,e,B.fq,B.k,0,B.m)}`);
  // Avatar surfaces, orbit and the love knot.
  change('b=A.iu(b.a6(0.68),1)\nr=e==null',`const match=A.matchArt(f.a===B.F)
b=A.iu(match.iris.a6(.22),1)
r=e==null`);
  change('n=c?1:7\nl=f.ry','n=2\nl=f.ry');
  change('new A.bE(h,h,l,h,h,h,B.cJ),h,d,h,B.mW,h,h,d)',
    'new A.bE(h,h,h,h,match.shadow(match.iris.a6(.21),13,4),match.gradient(f.a===B.F?[match.hue(0x645280),match.hue(0x332946)]:[B.q,match.hue(0xf1eaff)]),B.cJ),h,d,h,B.mW,h,h,d)');
  change('r=c?3:7\nk=d<64','r=c?6:9\nk=d<64');
  section('if(q)b=""\nq=g.ok\nif(c){q=q.at', 'return new A.av(d,h,A.ak(h,h,h,A.mL(A.dd',`if(q)b=s
q=match.style(match.text,k?11.5:c?13:14)
`);
  section('l=B.d.Y(i.a.d*0.86,10,16)*2', 'return new A.dL(A.cR(k,h,!1,h,new A.a9j',
    'q=i.a.c\nr=i.a.d\nj=s!=null\nk=h\n');
  change('new A.a9j(q,r,o,n,h,j,h)', 'Object.assign(new A.a9j(q,r,o,n,m,j,m),{dark:g.ax.a===B.F})');
  section('A.a9j.prototype={','A.ab0.prototype=',`A.a9j.prototype={
aC(a,b){A.matchArt(this.dark).pair(a,b,this.b,this.c,this.d,this.r,this.f==null?null:this.f.x)},
cO(a){return this.dark!==a.dark||this.b!==a.b||this.c!==a.c||this.r!==a.r||this.f!==a.f||!this.d.j(0,a.d)}}
`);
  // Keep the existing pan recognizer, including the original down point.
  change('s.B(new A.bTB(s))\ns.ase(a.b,this.b)',`
s.pull=s.a.onStart==null?null:A.matchInwardDrag(s.a.c,a.b,this.b)
s.B(new A.bTB(s))
if(s.pull)s.gCy().sq(A.ckt(s.a.c))
else s.ase(a.b,this.b)`);
  change('if(s.e)s.ase(a.b,this.b)',`
if(!s.e)return
if(s.pull){
  if(s.a.onStart==null){s.a0n();return}
  if(s.pull.update(a.b)){
    if(s.pull.progress===1){
      s.B(new A.bTA(s))
      s.a.onStart.$0()
    }else s.B(new A.bTB(s))
    return
  }
  s.pull=null
}
s.ase(a.b,this.b)`);
  change('a0n(){var s=this\nif(!s.e)return', 'a0n(){var s=this\nif(!s.e)return\ns.pull=null');
  change('if(r.e&&r.a.d==null||r.a.c!=a.c){if(r.r!=null)',`
if(r.pull&&!r.e&&r.a.onStart!=null)r.pull=null
if(r.e&&(r.a.d==null||r.pull&&r.a.onStart==null)||r.a.c!=a.c){r.pull=null
if(r.r!=null)`);
  // Preserve the sector hit paths and rotate as before on tangential drags.
  change('s=Math.min(208,new A.P(A.W(1/0,b.a,b.b)', 's=Math.min(276,new A.P(A.W(1/0,b.a,b.b)');
  change('new A.abM(o,g)', 'new A.abM(null,g)');
  section('new A.l0(new A.Mw(r,q,g,o,g),B.aa,A.Gp(B.aW,', ',g),g,0,0,0)),l,B.a4,!0,g)',
    'B.ax');
  // Let the pearl shadows extend beyond the hit circle.
  change('i=h.c\nreturn A.iG(A.ak(g,g,g,A.alW(new A.l0(new A.abM(null,g)',
    'i=h.c\nconst art=A.matchArt(i)\nreturn art.custom("dial",art.dial,A.iG(A.ak(g,g,g,A.alW(new A.l0(new A.abM(null,g)');
  change('B.n,g),s,B.bHt)},', 'B.n,g),s,B.bHt))},');
  section('k=n*0.42\nk=A.b([a4,A.kk(', 'for(j=A.cC(B.Q5,0,t.B9)',`
const art=A.matchArt(a1.e), color=A.aNB(a1.f,p)
const pull=s.pull&&(s.e||s.a.onStart==null)?s.pull.progress:0
const compass=art.compassTarget(a3,n,s.a.onStart,r)
k=A.b([a4,A.kk(0,new A.db(!0,art.pointer(r,q,s.e&&!pull,color.a,color.b,pull),null),null,0,0,0)],t.p)
if(pull)k.unshift(compass)
`);
  change('k.push(A.oF(new A.OI(new A.aqM(c),new A.l0(new A.Mw(n,new A.k(e-b.a,m-b.b)',`
let slot=b
if(pull&&p===d){
  const dx=-n*.42*pull*Math.cos(a),dy=-n*.42*pull*Math.sin(a)
  slot=new A.O(b.a+dx,b.b+dy,b.c+dx,b.d+dy)
}
k.push(A.oF(new A.OI(new A.aqM(c),new A.l0(new A.Mw(n,new A.k(e-b.a,m-b.b)`);
  change('new A.aq(d,g),b))}return A.r6(B.di,new A.bM(B.a3,a2,B.aA,B.t,k,a2)',
    'new A.aq(d,g),slot))}if(!pull)k.push(compass)\nreturn A.r6(B.di,new A.bM(B.a3,a2,B.aA,B.t,k,a2)');
  change('s.b6K(a3,d,n,c,a0,l,p===d&&Math.abs(a0)<0.7,o)','s.b6K(a3,d,n,c,a0,false,p===d,0)');
  change('if(a8)s=a1.k3\nelse{r=a1.rx\ns=r==null?a1.k3:r}q=B.b_Z.i(0,a3)',
    'const art=A.matchArt(a1.a===B.F)\ns=a8?A.aNB(a0,a3).a:art.text\nq=B.b_Z.i(0,a3)');
  change('f=(a5&1)===0?0.92:0.52','f=.55');
  change('d=a8?A.aNB(a0,a3).a:s','d=a8?s:art.iris');
  change('Math.min(21,a4*0.22)','B.d.Y(a4*.205,15,25)*(a8?1.06:1)');
  change('c=a4>=92?15:14\ne=e.a7N(c,a8?B.aZ:B.bd)', 'c=a4>=101?15:a4<86?12:14\ne=art.style(s,c,0,B.bd)');
  change('new A.av(a4*f,a4*0.5,A.a0(A.b([d,','new A.av(a4*f,a4*.55,A.a0(A.b([d,');
  return code;
}
