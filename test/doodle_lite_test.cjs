// node --test test/doodle_lite_test.cjs
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm');
const root=path.join(__dirname,'../web/doodle');
const script=name=>fs.readFileSync(path.join(root,name),'utf8');
const {evidence,subjectRegions,coherentCut}=vm.runInNewContext(script('subject.js')+'\n;({evidence,subjectRegions,coherentCut})');
const plane=()=>new Float32Array(320*320);
function block(a,x,y,w,h,value){
  for(let j=y;j<y+h;j++)a.fill(value,j*320+x,j*320+x+w);
  return a;
}
test('no reliable subject or contradictory views preserve the full frame',()=>{
  assert.equal(evidence(plane()),null);
  assert.equal(evidence(plane().fill(.95)),null);
  assert.equal(subjectRegions(block(plane(),0,0,98,108,.96),
    block(plane(),180,180,98,108,.96)),null);
});
test('two companions and an attached thin part survive, detached noise does not',()=>{
  const scores=block(plane(),45,66,80,180,.98);
  block(scores,137,78,83,170,.97);
  block(scores,220,130,52,3,.25);
  block(scores,211,29,5,5,.71);
  const mask=subjectRegions(scores);
  for(const [x,y] of [[110,120],[167,90],[270,131]])assert.equal(mask[320*y+x],255);
  assert.equal(mask[320*29+211],0);
});
test('a detached distraction seen in only one view is dropped',()=>{
  const a=block(plane(),70,160,180,80,.98),b=a.slice();
  block(a,100,53,60,28,.92);
  const rgb=new Uint8Array(a.length*4);
  b.forEach((v,i)=>{if(v)rgb.fill(255,i*4,i*4+4)});
  const mask=subjectRegions(a,b,rgb);
  assert.equal(mask[195*320+140],255);
  assert.equal(mask[60*320+110],0);
});
function scoresToPhoto(scores){
  const rgb=new Uint8Array(scores.length*4);
  scores.forEach((v,i)=>rgb.fill(v>.4?200:32,4*i,4*i+3));
  return rgb;
}
test('a partial second subject with a long connected continuation keeps the whole photo',()=>{
  const a=block(plane(),30,70,90,70,.99);
  block(a,165,60,120,210,.98);
  const b=a.slice(),rgb=scoresToPhoto(a);
  // Two complete, well separated subjects remain a valid cutout.
  assert.ok(subjectRegions(a,b,rgb));
  block(a,42,140,62,60,.09);
  assert.equal(subjectRegions(a,b,rgb),null);
  assert.equal(subjectRegions(b,a,rgb),null);
});
test('a weak stem without any photographic edge still requires full framing',()=>{
  const a=block(plane(),70,50,170,100,.96);
  const rgb=scoresToPhoto(a);
  block(a,102,245,120,14,.10);
  assert.ok(subjectRegions(a,a,rgb));
  block(a,158,150,5,95,.10);
  assert.equal(subjectRegions(a,a,rgb),null);
});
test('connected clothing and bodies can outlast weak scores on multiple subjects',()=>{
  const a=block(plane(),30,70,90,70,.99);
  block(a,165,60,120,210,.98);
  const b=a.slice(),rgb=new Uint8Array(a.length*4);
  const parts=block(a.slice(),42,140,62,120,1);
  block(parts,202,12,46,25,1); // same colour, but detached from the two subjects
  block(a,42,140,62,54,.09);
  for(const colour of [[205,113,131],[50,171,195]]){
    for(let i=0;i<a.length;i++)rgb.set(parts[i]?colour:[105,108,104],4*i);
    const mask=subjectRegions(a,b,rgb);
    assert.ok(mask);
    for(const [x,y] of [[62,110],[56,217],[90,253],[201,180]])assert.equal(mask[y*320+x],255);
    for(const [x,y] of [[126,200],[215,26],[0,0]])assert.equal(mask[y*320+x],0);
  }
});
test('weak reflections can enclose a base on a plain backdrop without adding a second shadow',()=>{
  const a=block(plane(),70,50,170,100,.96);
  const rgb=new Uint8Array(a.length*4);
  block(a,158,150,8,90,.09);
  block(a,102,240,120,22,.09);
  block(a,108,244,108,14,0);
  block(a,20,245,50,12,.09);
  for(let i=0;i<a.length;i++){
    const level=a[i]>.4?90:a[i]>.05?201:234;
    rgb.fill(level,i*4,i*4+3);
  }
  const mask=subjectRegions(a,a,rgb);
  assert.ok(mask);
  for(const [x,y] of [[161,224],[108,242],[161,253],[218,249]])assert.equal(mask[y*320+x],255);
  for(const [x,y] of [[129,198],[43,250],[240,250]])assert.equal(mask[y*320+x],0);
});
test('opposite orientations must align in the original frame before a weak first view is replaced',async()=>{
  const first=block(plane(),40,42,130,75,.47);
  block(first,60,62,60,42,.98);
  const rgb=scoresToPhoto(first);
  const invert=block(plane(),40,320-42-75,130,75,.98);
  const both=block(plane(),320-40-130,320-42-75,130,75,.98);
  async function retry(third){
    const predictions=[first,invert.slice(),third];
    const {segment}=vm.runInNewContext(script('subject.js')+';({segment})',{
      ready:async()=>predictions.shift(),
      OffscreenCanvas:class{
        getContext(){
          return {setTransform(){},fillRect(){},drawImage(){},getImageData(){return {data:rgb}}};
        }
      }
    });
    return segment({width:320,height:320});
  }
  const mask=await retry(both);
  assert.ok(mask);
  assert.equal(mask[50*320+48],255);
  assert.equal(mask[250*320+48],0);
  assert.equal(await retry(invert.slice()),null);
});
test('two diffuse colour boundaries can still define a consistent silhouette',()=>{
  const a=block(plane(),104,34,120,255,.99);
  const rgb=scoresToPhoto(a);
  for(let i=0;i<a.length;i++)if(!a[i]&&i%320<161)rgb.fill(196,i*4,i*4+3);
  const mask=subjectRegions(a,a,rgb);
  assert.ok(mask);
  assert.equal(mask[220*320+106],255);
  assert.equal(mask[220*320+90],0);
});
test('a narrow margin of uncertain pixels does not discard a good cutout',()=>{
  const a=block(plane(),42,44,192,190,.12);
  block(a,48,50,180,178,.96);
  const mask=subjectRegions(a,a,scoresToPhoto(a));
  assert.ok(mask);
  assert.equal(mask[55*320+45],0);
});
// Both high-confidence views cover only the textured centre. Faint,
// attached extensions carry a common colour, unlike the rest of the scene.
function testSurface(colour,uniform=false){
  const a=plane(),b=plane(),rgb=new Uint8ClampedArray(a.length*4);
  for(let i=0;i<a.length;i++){
    const dx=i%320-135,dy=(i/320|0)-174;
    const radius=Math.hypot(dx,dy),angle=Math.atan2(dy,dx);
    const core=radius<28;
    const outer=radius<60+21*Math.cos(8*angle);
    const detached=Math.hypot(dx-99,dy+88)<12;
    const pixel=core?[42,30,23]:outer||detached||uniform?colour:[210,212,221];
    rgb.set([...pixel,255],4*i);
    if(core)a[i]=b[i]=.99;
    else if(outer||detached){a[i]=.04;b[i]=.009}
    // One smooth patch inside the surface and one actual background hole.
    if(Math.hypot(dx+47,dy)<5)a[i]=b[i]=.001;
    if(Math.hypot(dx-47,dy)<5&&!uniform)rgb.set([210,212,221,255],4*i);
  }
  return subjectRegions(a,b,rgb);
}
test('recovers weak attached surfaces of different hues without filling the gaps',()=>{
  for(const colour of [[234,183,13],[197,48,147],[22,145,186]]){
    const mask=testSurface(colour);
    assert.ok(mask);
    const at=(x,y)=>mask[(174+y)*320+135+x];
    assert.equal(at(-47,0),255);
    assert.equal(at(47,0),0);
    for(const [x,y] of [[0,0],[0,-76],[0,76],[75,0],[-76,0],[53,53]])assert.equal(at(x,y),255);
    for(const [x,y] of [[56,23],[99,-88],[0,89]])assert.equal(at(x,y),0);
  }
});
test('faint saliency on a uniform backdrop cannot create an outer contour',()=>{
  const mask=testSurface([179,37,88],true);
  assert.equal(mask[174*320+135],255);
  assert.equal(mask[174*320+184],0);
});
test('the web runtime has both compact models and both CPU paths',()=>{
  for(const name of ['cut.bin','ink.bin','face_landmarker.task']){
    assert.ok(fs.statSync(path.join(root,name)).size>1000000);
  }
  for(const name of ['pool.wasm','solo.wasm']){
    const code=fs.readFileSync(path.join(root,name));
    const m=new WebAssembly.Module(code);
    assert.deepEqual(WebAssembly.Module.imports(m),[{module:'env',name:'memory',kind:'memory'}]);
    assert.ok(WebAssembly.Module.exports(m).some(x=>x.name==='run'));
    assert.ok(code.length<32000);
  }
  assert.doesNotMatch(script('compose.js'),/contour_fp32|u2netp|ink\.js/);
});

test('native ships the models and licenses but fetches only pinned runtimes',()=>{
  const pubspec=script('../../pubspec.yaml');
  const bundled=[...pubspec.matchAll(/path: web\/doodle\/([^,\s]+)/g)].map(m=>m[1]);
  assert.doesNotMatch(pubspec,/path: web\/doodle\/\s/);
  const expected=fs.readdirSync(root,{withFileTypes:true})
    .filter(f=>f.isFile()&&f.name!=='vision_wasm_internal.wasm').map(f=>f.name);
  assert.deepEqual(bundled.sort(),expected.sort());
  const bytes=bundled.reduce((s,n)=>s+fs.statSync(path.join(root,n)).size,0);
  assert.ok(bytes<15000000,`mobile doodle assets: ${bytes}`);
  const runtime=script('../../src/features/synastry/control/doodle_runtime.dart');
  for(const wasm of ['vision_wasm_internal.wasm']){
    const binary=fs.readFileSync(path.join(root,wasm));
    const hash=require('node:crypto').createHash('sha256').update(binary).digest('hex');
    assert.ok(runtime.includes(hash)&&runtime.includes(String(binary.length)),wasm);
  }
});

// Check the arena against every long-edge size the renderer can request,
// including the extra eight pixels possible after floating-point rounding.
test('both trained graphs fit the 78 MiB arena for every crop',()=>{
  const plan=vm.runInNewContext(script('net.js')+'\n;plan',{self:{},navigator:{hardwareConcurrency:1}});
  const expected={cut:'6b41f17e9000be8db58a2598318713d8bf0665986507d06b063a9af5ef03b730',
    ink:'42566e11a9d1860ebaaf4646424d9a1b15e59a03ebadbdfad15430decfcbc5be'};
  for(const name of ['cut','ink']){
    const data=fs.readFileSync(path.join(root,name+'.bin'));
    assert.equal(require('node:crypto').createHash('sha256').update(data).digest('hex'),expected[name]);
    const ops=JSON.parse(data.subarray(4,4+data.readUInt32LE(0)));
    const bytes=ops.reduce((sum,op)=>op[0]===1||op[0]===5?sum+4*(op[2]+op[10]*op[11]):sum,26*65536);
    const start=Math.ceil(bytes/64)*64;
    function check(w,h){
      const info=plan(ops,w,h,start);
      assert.ok(info.bytes+start<=78*1024*1024,`${name} ${w} x ${h} exceeds memory cap`);
      assert.ok(info.input>=start&&info.out>=start);
    }
    if(name==='cut')check(320,320);
    else for(let e=48;e<=528;e+=8){check(e,528);check(528,e)}
  }
});

test('picker warmup, immediate selection and cancellation share resources safely',async()=>{
  const workers=new Set(),fetched=[],active=new Set(),timers=new Set();
  let release,cancel;
  class Worker {
    constructor(url){this.face=url.pathname.endsWith('landmarks.js');workers.add(this)}
    postMessage(data){
      const answer=this.face?[]:data.warm?1:data.detect?null:{png:new Uint8Array([1,2])};
      if(data.detect)assert.equal(workers.size,1);
      queueMicrotask(()=>this.onmessage({data:answer}));
    }
    terminate(){workers.delete(this)}
  }
  class Url extends URL {
    static createObjectURL(name){active.add(name);return name}
    static revokeObjectURL(name){active.delete(name)}
  }
  const self={},scriptUrl='http://localhost/doodle/doodle.js';
  vm.runInNewContext(script('doodle.js'),{
    document:{currentScript:{src:scriptUrl}},self,URL:Url,Worker,
    createImageBitmap:async()=>({width:320,height:320,close(){}}),
    setTimeout(fn,ms){
      const handle=()=>{timers.delete(handle);fn()};
      timers.add(handle);
      if(ms===8000)release=handle;
      if(ms===20000)cancel=handle;
      return handle;
    },
    clearTimeout(fn){timers.delete(fn)},
    fetch:async url=>{
      fetched.push(url.pathname);
      return {ok:true,blob:async()=>url.pathname,arrayBuffer:async()=>fs.readFileSync(path.join(root,'solo.wasm'))};
    }
  });
  const warm=self.prepareDoodle();
  assert.equal(self.prepareDoodle(),warm);
  for(let i=0;i<3;i++){
    const result=await self.drawDoodle({});
    assert.equal(result.full,true);
    assert.equal(workers.size,0);
  }
  assert.equal(fetched.length,5);
  assert.equal(active.size,4);
  assert.equal(timers.size,1);
  await self.prepareDoodle();
  assert.equal(timers.has(release),false);
  assert.equal(workers.size,1);
  assert.equal(fetched.length,5);
  cancel();
  assert.equal(workers.size,0);
  assert.equal(active.size,0);
});
test('an attached corner missing from one view survives the second view',()=>{
  const full=block(plane(),55,62,164,144,.97);
  const cut=block(full.slice(),55,62,39,36,.01);
  const result=subjectRegions(cut,full);
  assert.equal(result[62*320+55],255);
  assert.equal(result[61*320+55],0);
});
test('the printed label, body and liquid retain their photographed colours',()=>{
  const {pigments}=vm.runInNewContext(script('sketch.js').replace('self.sketch=objectDrawing','self.sketch=objectDrawing;self.pigments=pigments')+';self',
    {self:{take:(T,n)=>new T(n)}});
  const raw=new Uint8Array(1200),swatches=[[174,158,119],[143,173,181],[170,142,9]];
  for(let i=0;i<300;i++)raw.set([...swatches[i%3],255],4*i);
  const {colors,ids}=pigments({w:20,h:15,raw},new Uint8Array(300).fill(1));
  for(let i=0;i<3;i++)assert.equal(colors.find(c=>c[3]===ids[i])[4],'rgb('+swatches[i]+')');
});
test('a wider mask can recover a coloured wrapper without a different-coloured neighbour',()=>{
  const core=block(plane(),112,116,96,88,.98);
  const wide=block(plane(),80,80,160,160,.97);
  block(wide,20,139,60,58,.98);
  for(const colour of [[119,168,207],[198,108,169]]){
    const rgb=new Uint8ClampedArray(4*core.length);
    for(let i=0;i<core.length;i++){
      const fill=core[i]?[201,35,30]:!wide[i]?[240,238,226]:i%320<80?[168,128,80]:colour;
      rgb.set([...fill,255],4*i);
    }
    const mask=subjectRegions(core,core,rgb,wide);
    assert.ok(mask);
    for(const [x,y] of [[88,88],[232,88],[88,232],[232,232],[160,160]])assert.equal(mask[y*320+x],255);
    assert.equal(mask[161*320+62],0);
    assert.equal(mask[160*320+241],0);
    assert.equal(subjectRegions(core,core,rgb)[88*320+88],0);
  }
});
test('flat paint unifies shaded folds but separates the print, fruit and adjacent warm colours',()=>{
  const {pigments}=vm.runInNewContext(script('sketch.js').replace('self.sketch=objectDrawing','self.sketch=objectDrawing;self.pigments=pigments')+';self',
    {self:{take:(T,n)=>new T(n)}});
  const swatches=[[60,91,109],[112,153,177],[147,192,217],[215,27,31],[196,145,4],[118,128,8],[240,232,211]];
  const raw=new Uint8Array(swatches.length*4*100);
  for(let i=0;i<raw.length/4;i++)raw.set([...swatches[i%swatches.length],255],4*i);
  const {ids}=pigments({w:swatches.length,h:100,raw},new Uint8Array(raw.length/4).fill(1));
  assert.equal(ids[0],ids[1]);
  assert.equal(ids[1],ids[2]);
  assert.equal(new Set(ids).size,5);
});
function sketchTools(){
  const memory=new WebAssembly.Memory({initial:26,maximum:1248});
  const wasm=new WebAssembly.Module(fs.readFileSync(path.join(root,'solo.wasm')));
  const {blur}=new WebAssembly.Instance(wasm,{env:{memory}}).exports;
  let offset=4*65536;
  return vm.runInNewContext(script('portrait.js')+'\n'+script('sketch.js')
    .replace('self.sketch=objectDrawing','Object.assign(self,{surfaces,pigments,structure,restoreGaps,fair,panels,paintPaths,printPaths,filaments,detailPass,mutedPaint,localPaint,inlays,restoreInserts,contours,centreline,eachStroke,regions,traceBends})')+';self',
    {Path2D:class {
      points=[];closed=0;
      moveTo(x,y){this.points.push([x,y])}
      lineTo(x,y){this.points.push([x,y])}
      quadraticCurveTo(a,b,x,y){this.points.push([x,y])}
      closePath(){this.closed++}
    },self:{blurPlane:blur,resetPaint(){offset=4*65536},take(T,length){
      const a=new T(memory.buffer,offset,length);
      offset+=a.byteLength;
      return a.fill(0);
    }}});
}

test('short wrinkles within a fill disappear while a material boundary and faint outline survive',()=>{
  const w=160,h=112,n=w*h;
  function linesFor(boundary,scene){
    const {structure}=sketchTools();
    const lines=new Float32Array(n).fill(1),surface=new Uint8Array(n);
    const y=new Float32Array(n).fill(228);
    for(let i=0;i<n;i++){
      surface[i]=i%w<(boundary?64:100)?1:2;
      if(i%w===64&&i/w>35&&i/w<72){
        if(scene)y[i]=201;
        else lines[i]=0;
      }
    }
    return structure({w,h,scene,lines},new Uint8Array(n).fill(1),
      {y,u:new Float32Array(n),v:new Float32Array(n),contrast:1,median:228},surface);
  }
  assert.equal(linesFor(false,false).length,0);
  assert.ok(linesFor(true,false).length);
  assert.ok(linesFor(false,true).length);
});
test('pale textured backgrounds cannot activate the faint outline pass',()=>{
  const w=160,h=112,n=w*h;
  const {structure}=sketchTools();
  const y=Float32Array.from({length:n},(_,i)=>218+10*Math.sin((i%w)/1.7));
  const strokes=structure({w,h,scene:true,lines:new Float32Array(n).fill(1)},
    new Uint8Array(n).fill(1),{y,u:new Float32Array(n),v:new Float32Array(n),contrast:1,median:218},
    new Uint8Array(n).fill(1));
  assert.equal(strokes.length,0);
});
test('adjacent shadows flatten across hues without erasing a contrasting graphic or a detached colour',()=>{
  const w=192,h=128,n=w*h;
  const mask=new Uint8Array(n).fill(1),raw=new Uint8ClampedArray(4*n);
  for(let turn=0;turn<3;turn++){
    const {surfaces,pigments}=sketchTools();
    for(let i=0;i<n;i++){
      const x=i%w,y=i/w|0;
      const crease=x>=24&&x<43;
      const label=x>=75&&x<178&&y>=18&&y<110;
      const inset=x>=110&&x<142&&y>=46&&y<82;
      const rgb=crease||inset?[24,79,135]:label?[228,72,43]:[135,177,221];
      for(let k=0;k<3;k++)raw[4*i+k]=rgb[(k+turn)%3];
      raw[4*i+3]=255;
    }
    const model={w,h,raw};
    const paints=pigments(model,mask);
    const at=(plane,x)=>plane[64*w+x];
    assert.notEqual(at(paints.ids,12),at(paints.ids,33));
    const fill=surfaces(model,mask,mask,paints);
    assert.equal(at(fill,12),at(fill,33));
    assert.notEqual(at(fill,12),at(fill,96));
    assert.notEqual(at(fill,96),at(fill,126));
    assert.notEqual(at(fill,12),at(fill,126));
  }
});
test('the drawing pass repairs a missed strip but leaves a real opening and transparent pixels',()=>{
  const w=160,h=96,n=w*h;
  for(const material of [[193,154,76],[26,159,196]]){
    const {restoreGaps}=sketchTools();
    const mask=new Uint8Array(n),raw=new Uint8ClampedArray(n*4);
    for(let i=0;i<n;i++){
      const x=i%w,y=i/w|0;
      const inside=y>=14&&y<81&&x>=16&&x<141;
      const gap=x>=54&&x<61&&y<65;
      const opening=x>=87&&x<94&&y<65;
      const alpha=x>=110&&x<114&&y<65;
      raw.set([...(inside&&!opening?material:[228,230,237]),alpha?0:255],i*4);
      mask[i]=+(inside&&!gap&&!opening&&!alpha);
    }
    restoreGaps(mask,raw,w,h);
    assert.equal(mask[49*w+58],1);
    assert.equal(mask[49*w+89],0);
    assert.equal(mask[49*w+112],0);
    assert.equal(mask[13*w+58],0);
  }
});
test('long strokes lose pixel waves without losing a real corner',()=>{
  const {fair}=sketchTools();
  const corner=Array.from({length:141},(_,i)=>[Math.min(i,79)+(i%3)*.38,Math.max(0,i-79)]);
  const fit=fair(corner,1.55);
  assert.ok(fit.length<=5);
  assert.equal(fit[0][1],0);
  assert.ok(fit.some(([x,y])=>Math.abs(x-79)<2&&y<2));
  assert.equal(fit.at(-1)[1],61);
});
test('panel sides can be extended across glare without flattening printed details',()=>{
  const {panels}=sketchTools();
  const w=140,h=170,a=new Uint8Array(w*h).fill(1);
  for(let i=0;i<a.length;i++){
    const x=i%w,y=i/w|0;
    if(x>=37&&x<103&&y>=24&&y<148)a[i]=2;
    if(y>=60&&y<89&&x>=103&&x<118)a[i]=2;
    if(y>=93&&y<105&&x>=60&&x<80)a[i]=3;
  }
  panels(a,w,h,w*h);
  assert.equal(a[w*78+111],1);
  assert.equal(a[w*78+98],2);
  assert.equal(a[w*99+75],3);
});
test('shared paint edges traverse both ways and all regions close at a triple junction',()=>{
  const {paintPaths}=sketchTools();
  const w=112,h=80,n=w*h;
  const labels=Uint8Array.from({length:n},(_,i)=>{
    const x=i%w,y=i/w|0;
    return x<8||x>103||y<5||y>74?0:x<50?1:y<37?2:3;
  });
  const {layers,silhouette,seams}=paintPaths({w,h,lines:new Float32Array(n)},labels,
    {tones:[{l:18,s:.4},{l:158,s:.6},{l:222,s:.05}],colors:[0,1,2].map(i=>[0,0,0,i,i+1])});
  assert.equal(layers.length,3);
  assert.equal(seams.length,3);
  for(const path of [silhouette,...layers.map(l=>l.shape)])assert.equal(path.closed,1);
  for(const {a,b,fit} of seams){
    const [p,q]=[fit[0],fit.at(-1)];
    for(const [id,start,end] of [[a,p,q],[b,q,p]]){
      const {points}=layers.find(layer=>layer.color===id).shape;
      const j=points.findIndex(([x,y])=>x===start[0]&&y===start[1]);
      assert.ok(j>=0);
      const next=points[j+1]||points[1];
      assert.equal(next[0],end[0]);assert.equal(next[1],end[1]);
    }
  }
});
test('small ink strokes on a shaded panel survive even without bright paper on both sides',()=>{
  const w=96,h=64,W=3*w,print=new Uint8ClampedArray(36*w*h);
  for(let i=0;i<print.length;i+=4)print.set([106,93,73,255],i);
  for(let y=70;y<96;y++)for(let x=81;x<102;x++){
    if(x>=90&&x<=92||y>=79&&y<=81)print.set([10,70,118,255],4*(y*W+x));
  }
  const on=(base,edge=false)=>{
    const {printPaths}=sketchTools();
    const panel=Uint8Array.from({length:w*h},(_,i)=>edge&&i%w>31?0:1);
    return printPaths({w,h,print},new Float32Array(w*h).fill(1),panel,[base]);
  };
  const ink=on({l:168,x:45,y:32,c:40});
  assert.equal(ink.tinted.length,1);
  assert.equal(on({l:168,x:45,y:32,c:40},true).tinted.length,0);
  assert.equal(ink.near[26*w+30],1);
  assert.equal(ink.near[10*w+10],0);
  assert.equal(on({l:165,x:-55,y:-25,c:44}).tinted.length,0);
});
test('only one colour PNG is encoded and transmitted',()=>{
  assert.equal(script('sketch.js').match(/convertToBlob/g).length,1);
  assert.match(script('compose.js'),/\[png\.buffer\]/);
  for(const file of ['sketch.js','doodle.js','compose.js','native.html'])
    assert.doesNotMatch(script(file),/\bmono\b|\bboth:\s*true/);
});

test('flat artwork keeps the source marks in crop and full modes without a face or photo model',async()=>{
  const w=96,h=96,p=new Uint8ClampedArray(w*h*4).fill(255);
  for(let y=15;y<80;y++)for(let x=22;x<74;x++){
    const border=x<25||x>70||y<18||y>76;
    p.set(border?[15,18,21]:[68,167,217],4*(y*w+x));
  }
  p.set([0,0,0],0); // isolated corner speck
  const calls=[],photo={width:w,height:h,close(){}};
  const self={};
  class Canvas{
    getContext(){return this}
    fillRect(){}
    drawImage(...args){if(args.length===9)calls.push(args)}
    getImageData(){return {data:p}}
    async convertToBlob(){return new Blob(['png'])}
  }
  vm.runInNewContext(script('doodle.js'),{
    self,document:{currentScript:{src:'http://localhost/doodle.js'}},
    OffscreenCanvas:Canvas,createImageBitmap:async()=>photo,setTimeout(){},clearTimeout(){}
  });
  for(const full of [false,true]){
    const result=await self.drawDoodle({},{full});
    assert.equal(result.faces,0);
    assert.equal(result.suggestion,'表情包');
    assert.equal(result.full,full);
    assert.equal(result.png.length,3);
  }
  assert.equal(calls.length,2);
  assert.equal(calls[0][0],photo);
  assert.ok(calls[0][1]>0&&calls[0][1]<22);
  assert.ok(calls[0][2]>0&&calls[0][2]<15);
  assert.ok(calls[0][1]+calls[0][3]>=74&&calls[0][2]+calls[0][4]>=80);
  assert.deepEqual(calls[1].slice(1,5),[0,0,w,h]);
});

test('white margins alone do not classify shaded or textured photos as stickers',()=>{
  const {inkDrawing}=vm.runInNewContext(script('doodle.js')
    .replace('return draw;', 'self.inkDrawing=inkDrawing;return draw;')+';self',
    {self:{},document:{currentScript:{src:'http://localhost/doodle.js'}}});
  const p=new Uint8ClampedArray(4*128*128).fill(255);
  assert.equal(inkDrawing(p,128,128),undefined);
  for(let y=16;y<112;y++)for(let x=16;x<112;x++){
    const rim=x<20||y<20||x>107||y>107;
    p.set(rim?[12,15,17]:[2*x,2*y,x+y],4*(128*y+x));
  }
  assert.equal(inkDrawing(p,128,128),undefined);
});

test('thin curves need support inside and outside the silhouette, in either polarity',()=>{
  const {filaments}=sketchTools();
  const w=144,h=144,pad=32,W=w+2*pad;
  const mask=Uint8Array.from({length:w*h},(_,i)=>+(i%w>=28&&i%w<123&&(i/w|0)>=28&&(i/w|0)<123));
  for(const vertical of [false,true])for(const ink of [54,206]){
    const rim=new Uint8Array(W*W).fill(135);
    const add=(offset,end)=>{
      for(let x=-20;x<end;x++){
        const y=offset+Math.round((x-28)**2/720);
        rim[(pad+(vertical?x:y))*W+pad+(vertical?y:x)]=ink;
      }
    };
    const get=()=>filaments({w,h,rim,pad},mask);
    add(41,16);add(60,16);
    assert.equal(get().length,0,'detached background');
    add(41,97);
    assert.equal(get().length,0,'one unsupported line');
    add(60,97);
    const lines=get();
    assert.equal(lines.length,2);
    assert.ok(lines.every(line=>line.out>28&&line.deep>20));
  }
});

function recoveredPaint(w,h,point){
  const {pigments,detailPass}=sketchTools(),n=w*h;
  const raw=new Uint8Array(n*4),surface=new Uint8Array(n),mask=new Uint8Array(n).fill(1);
  for(let i=0;i<n;i++){
    const [label,rgb]=point(i%w,i/w|0);
    surface[i]=label;raw.set(rgb,4*i);raw[4*i+3]=255;
  }
  const model={w,h,raw,source:raw,faces:[]};
  const render=detailPass(model,mask,surface,pigments(model,mask));
  const fills=[];
  render?.({fill(shape){assert.ok(shape.closed);fills.push(this.fillStyle)},
    stroke(){},save(){},clip(){},restore(){},beginPath(){},moveTo(){},lineTo(){}},.76);
  return fills;
}

test('a small graphic keeps a second pigment across hues but ignores same-hue shadows',()=>{
  function sample(turn,pigment){
    return recoveredPaint(160,128,(x,y)=>{
      if(x<50||x>98||y<40||y>69)return [1,[230,230,230]];
      const rgb=x>65&&x<81&&y>42&&y<66?pigment:[110,100,6];
      return [2,rgb.map((_,k)=>rgb[(k+turn)%3])];
    });
  }
  for(let turn=0;turn<3;turn++){
    const colors=sample(turn,[173,107,8]);
    assert.equal(new Set(colors).size,2);
    assert.equal(sample(turn,[80,74,4]).length,0);
  }
});

test('neighbouring low-chroma accents survive but isolated noise is rejected',()=>{
  function sample(count){
    return recoveredPaint(160,128,(x,y)=>{
      const spot=y>=47&&y<60&&((x>=50&&x<62)||(count===2&&x>=78&&x<90));
      return [1,spot?[153,93,92]:[220,174,124]];
    });
  }
  assert.equal(sample(1).length,0);
  assert.equal(sample(2).length,2);
});

test('a saturated inset is preserved, but not if it is just an extension of the same material',()=>{
  const sample=(accent)=>recoveredPaint(160,128,(x,y)=>{
    const inset=(x-74)**2+(y-64)**2<=91;
    return [1,inset?accent:[203,160,105]];
  });
  assert.equal(sample([184,27,37]).length,1);
  assert.equal(sample([96,77,51]).length,0);
});

test('a disputed rim is cut without erasing enclosed colour or keeping detached specks',()=>{
  const n=320*320,mask=block(new Uint8Array(n),80,80,160,160,255);
  block(mask,240,111,56,31,255);
  const rgba=new Uint8Array(n*4);
  for(let i=0;i<n;i++){
    const x=i%320,y=i/320|0;
    const mark=x>110&&x<140&&y>126&&y<156;
    rgba.set(x>=240||mark?[212,119,50,255]:[192,178,172,255],4*i);
  }
  const out=coherentCut(mask,rgba);
  assert.equal(out[125*320+267],0);
  assert.equal(mask[125*320+267],255);
  assert.equal(out[133*320+125],255);
  assert.equal(out[110*320+233],255);
  const saturated=rgba.slice();
  for(let i=0;i<n;i++)if(i%320<240)saturated.set([220,32,30,255],4*i);
  assert.ok(coherentCut(mask,saturated)===null);
  block(mask,27,103,40,80,255);
  assert.ok(coherentCut(mask,rgba)===null);
});

test('relative pastels separate under a warm cast, with light inlays inside dark marks',()=>{
  const w=160,h=128,n=w*h,raw=new Uint8Array(n*4),mask=new Uint8Array(n).fill(1);
  const {pigments,mutedPaint}=sketchTools(),model={w,h,raw};
  for(let i=0;i<n;i++){
    const x=i%w,y=i/w|0;
    let rgb=[188,168,148];
    if(x>20&&x<65&&y>25&&y<85)rgb=[193,165,168];
    if(x>96&&x<125&&y>25&&y<64)rgb=[212,168,148];
    if(x>68&&x<90&&y>65&&y<98&&!(x>73&&x<84&&y>74&&y<87))rgb=[43,41,38];
    raw.set(rgb,4*i);
  }
  const paints=pigments(model,mask),tint=mutedPaint(model,mask,paints);
  assert.equal(new Set([tint.labels[0],tint.labels[45*w+30],tint.labels[45*w+101]]).size,3);
  assert.equal(tint.black[70*w+77],1);
  assert.equal(tint.black[80*w+77],0);
  assert.equal(mutedPaint({...model,faces:[{}]},mask,paints),undefined);
  paints.u.fill(20);paints.v.fill(-20);
  assert.equal(mutedPaint(model,mask,paints),undefined);
});

function photoGuards(){
  return vm.runInNewContext(script('doodle.js')
    .replace('return draw;', 'Object.assign(self,{portraitEvidence,lineArt});return draw;')+';self',
    {self:{},document:{currentScript:{src:'http://localhost/doodle.js'}}});
}

test('a landmark mesh on painted eyes and a lower mark is not a portrait',()=>{
  const {portraitEvidence}=photoGuards();
  const w=120,p=new Uint8ClampedArray(w*w*4).fill(206);
  const f=Array.from({length:478},()=>[.5,.5]);
  const mark=(k,x,y,l)=>{
    f[k]=[x/w,y/w];
    for(let j=y-2;j<=y+2;j++)p.fill(l,4*(j*w+x-2),4*(j*w+x+3));
  };
  mark(33,25,41,160);mark(263,95,41,160);
  mark(468,41,41,38);mark(473,79,41,32);
  mark(2,60,80,83);
  const ok=()=>portraitEvidence(f,p,w,w);
  assert.equal(ok(),false);
  mark(168,60,40,119);
  assert.equal(ok(),true);
  mark(2,60,80,206);
  assert.equal(ok(),false);
  f[2]=[1.1,.5];assert.equal(ok(),false);
});

test('fine source marks on a coloured field preserve the composition, a smooth field does not',()=>{
  const {lineArt}=photoGuards();
  const data=new Uint8ClampedArray(100*100*4).fill(190),image={data,width:100,height:100};
  assert.equal(lineArt(image),false);
  for(let x=15;x<90;x+=13)for(let y=18;y<82;y++)data.fill(24,4*(y*100+x),4*(y*100+x+2));
  assert.equal(lineArt(image),true);
});

test('central recovery needs support and edges and rejects a second strong subject',()=>{
  const {centralCut}=vm.runInNewContext(script('subject.js')+';({centralCut})');
  const a=block(plane(),68,48,184,216,.96),b=block(a.slice(),0,0,62,74,.95);
  const rgb=scoresToPhoto(a);
  const cut=centralCut(a,b,b,rgb);
  assert.equal(cut[160*320+160],255);
  assert.equal(cut[20*320+10],0);
  assert.equal(centralCut(a,b,b,rgb.map(()=>96)),null);
  assert.equal(centralCut(a,b,plane(),rgb),null);
  assert.equal(centralCut(b,b,b,rgb),null);
});

test('neighbouring paint keeps dark rings, light centres and isolated accents distinct',()=>{
  const {localPaint}=vm.runInNewContext(script('sketch.js')
    .replace('self.sketch=objectDrawing','self.localPaint=localPaint')+';self',{self:{}});
  const w=96,h=90,n=w*h,mask=new Uint8Array(n).fill(1),source=new Uint8Array(n*4);
  for(let i=0;i<n;i++){
    const x=i%w,y=i/w|0,r=(x-41)**2+(y-39)**2;
    source.set(r<16?[248,250,245]:r<81?[73,40,31]:
      x>55&&x<63&&y>35&&y<42?[232,157,158]:[221+(i%5),212,177],i*4);
  }
  mask[0]=0;
  const {labels,colors}=localPaint({w,h,source,options:{}},mask);
  const at=(x,y)=>labels[y*w+x];
  assert.equal(labels[0],0);
  assert.equal(new Set([at(41,39),at(47,39),at(58,39),at(30,39)]).size,4);
  assert.equal(at(16,8),at(64,78));
  assert.ok(labels.every((k,i)=>!mask[i]||k>0&&k<=colors.length));
});

test('repeating low contrast fibres collapse into one fill without bleeding across an imprint or hole',()=>{
  const {localPaint}=sketchTools();
  const w=96,h=80,n=w*h,mask=new Uint8Array(n).fill(1),source=new Uint8ClampedArray(n*4);
  const at=(x,y)=>y*w+x;
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const d=((x>>1)^(y>>1))&1?24:-24;
    if(x<5||y<5||(x-33)**2+(y-52)**2<36)mask[at(x,y)]=0;
    source.set(x>=63?[59,123,155,255]:[184+d,128+d,76+d,255],4*at(x,y));
  }
  const before=source.slice();
  const {labels}=localPaint({w,h,source,options:{}},mask);
  assert.deepEqual(source,before);
  assert.ok(labels.every((k,i)=>!!k===!!mask[i]));
  assert.notEqual(labels[at(60,25)],labels[at(66,25)]);
  let same=0;
  for(let y=10;y<40;y++)for(let x=10;x<60;x++)same+=labels[at(x,y)]===labels[at(20,25)];
  assert.ok(same>1450);
});

test('isolated fine marks stay intact next to a dense field of similar strokes',()=>{
  const {inlays}=sketchTools();
  const w=110,h=82,n=w*h,mask=new Uint8Array(n).fill(1);
  const source=new Uint8ClampedArray(n*4).fill(178),lines=new Float32Array(n).fill(1);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const isolated=y>=26&&y<39&&x>=72&&x<(y>=36?81:75);
    const repeated=x>=12&&x<50&&x%5<2&&y>=14&&y<65&&y%13<10;
    if(isolated||repeated){
      source.set([93,84,72,255],4*(y*w+x));
      lines[y*w+x]=.005;
    }
  }
  const {ink,bold}=inlays({w,h,source,lines},mask);
  assert.equal(ink[28*w+73],1);
  assert.equal(ink[37*w+79],1);
  assert.equal(ink[32*w+79],0);
  assert.equal(ink[32*w+30],0);
  assert.ok(bold.closed>0);
});

test('a pale patch under printed ink is recovered without lifting an unrelated reflection',()=>{
  const {restoreInserts}=sketchTools();
  const w=104,h=80,n=w*h,ink=new Uint8Array(n),source=new Uint8ClampedArray(n*4);
  const labels=new Int32Array(n).fill(1),tones=[{l:130,s:.7,area:n}],colors=[[]];
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const i=y*w+x;
    const pale=Math.min((x-26)**2,(x-78)**2)+(y-40)**2<16**2;
    ink[i]=Math.abs(x-26)<4&&Math.abs(y-40)<5;
    source.set(ink[i]?[50,23,30]:pale?[206,190,148]:[195,134,53],4*i);
  }
  labels[40*w+35]=0;
  restoreInserts({source,w,h},{tones,labels,colors},ink);
  assert.equal(labels[40*w+35],0);
  assert.equal(labels[40*w+26],1);
  assert.equal(labels[40*w+18],2);
  assert.equal(labels[40*w+78],1);
  assert.equal(colors.length,2);
});

test('shadowed letters require a continuous line and brighter material on both sides',()=>{
  const {inlays}=sketchTools();
  const w=112,h=80,n=w*h,mask=new Uint8Array(n).fill(1);
  const source=new Uint8ClampedArray(n*4).fill(57),lines=new Float32Array(n).fill(1);
  for(let y=26;y<51;y++)for(let x=0;x<w;x++){
    if((x>=25&&x<28)||(x>=65&&x<89)){
      const i=y*w+x;
      source.set([27,28,32],4*i);
      if(x<28||x<68)lines[i]=.04;
    }
  }
  const {dim}=inlays({w,h,source,lines},mask);
  assert.equal(dim.closed,1);
  assert.ok(dim.points.every(([x])=>x<35));
});

function portraitSample(){
  const w=96,h=88,n=w*h,source=new Uint8ClampedArray(4*n),closeup=new Uint8ClampedArray(16*n);
  const points=Array.from({length:478},()=>[.5,.5]);
  points[234]=[.2,.5];points[454]=[.8,.5];points[10]=[.5,.1];points[152]=[.5,.9];
  const mask=new Uint8Array(n).fill(1),lines=new Float32Array(n).fill(1);
  for(const p of [source,closeup])for(let i=0;i<p.length;i+=4)p.set([130,116,85,255],i);
  return {w,h,source,closeup,mask,lines,faces:[points],frame:[0,0,w,h],options:{}};
}

test('landmarks alone cannot paint a face or add features to an occluded area',()=>{
  const tools=sketchTools(),m=portraitSample();
  // Even an unsupported prediction should not put ink onto a flat surface.
  m.lines.fill(.01);
  const portrait=tools.portraits(m,m.mask,tools);
  let marks=0;
  portrait.draw({fill(p){marks+=p.points.length},stroke(p){marks+=p.points.length}},1);
  assert.equal(marks,0);
  const {labels,colors}=tools.localPaint(m,m.mask,portrait.focus);
  assert.equal(new Set(labels).size,1);
  assert.equal(colors[labels[0]-1][4],'rgb(130,116,85)');
});

test('a measured thin mark follows the photo even with identical face landmarks',()=>{
  function position(x){
    const tools=sketchTools(),m=portraitSample();
    for(let y=86;y<91;y++)for(let j=x;j<x+8;j++)m.closeup.set([18,12,10,255],4*(y*m.w*2+j));
    const pts=[];
    tools.portraits(m,m.mask,tools).draw({fill(p){pts.push(...p.points)},stroke(){}},1);
    assert.ok(pts.length>3);
    return pts.reduce((s,p)=>s+p[0],0)/pts.length;
  }
  assert.ok(Math.abs(position(102)-position(82)-10)<.1);
});

test('portrait fills preserve the measured light, a crossing strand and the shadow colour',()=>{
  const tools=sketchTools(),m=portraitSample();
  const focus=tools.portraits(m,m.mask,tools).focus;
  for(let i=0;i<m.w*m.h;i++){
    const x=i%m.w;
    const rgb=x<47?[224,180,146]:x<50?[23,32,17]:[101,82,69];
    m.source.set(rgb,4*i);
  }
  const {labels,colors}=tools.localPaint(m,m.mask,focus);
  const at=x=>colors[labels[44*m.w+x]-1][4];
  assert.equal(at(31),'rgb(224,180,146)');
  assert.equal(at(48),'rgb(23,32,17)');
  assert.equal(at(64),'rgb(101,82,69)');
});

test('near-black surfaces keep distinct hues and a soft matte is trimmed only on corroborated edges',()=>{
  const m=portraitSample(),tools=sketchTools();
  const {w,h,source,mask}=m;
  for(let i=0;i<w*h;i++){
    const x=i%w;
    source.set(x<20?[126,163,150]:x<49?[39,49,19]:[38,57,31],4*i);
    mask[i]=+(x>=12&&x<=88);
  }
  const original=mask.slice();
  tools.portraits({...m,scene:true},mask,tools);
  assert.deepEqual(mask,original);
  const {focus}=tools.portraits(m,mask,tools);
  assert.equal(mask[44*w+14],0);
  assert.equal(mask[44*w+22],1);
  assert.equal(mask[44*w+88],1);
  const {labels}=tools.localPaint(m,mask,focus);
  assert.notEqual(labels[44*w+27],labels[44*w+72]);
});
