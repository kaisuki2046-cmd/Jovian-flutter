// node --test test/doodle_lite_test.cjs
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm');
const root=path.join(__dirname,'../web/doodle');
const script=name=>fs.readFileSync(path.join(root,name),'utf8');
const {evidence,subjectRegions}=vm.runInNewContext(script('subject.js')+'\n;({evidence,subjectRegions})');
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

test('native ships the models and licenses with the pinned offline runtime',()=>{
  const pubspec=script('../../pubspec.yaml');
  const bundled=[...pubspec.matchAll(/path: web\/doodle\/([^,\s]+)/g)].map(m=>m[1]);
  assert.doesNotMatch(pubspec,/path: web\/doodle\/\s/);
  const expected=fs.readdirSync(root,{withFileTypes:true})
    .filter(f=>f.isFile()).map(f=>f.name);
  assert.deepEqual(bundled.sort(),expected.sort());
  // Budget the pinned offline binary separately from the model assets.
  assert.equal(fs.statSync(path.join(root,'vision_wasm_internal.wasm')).size,9423986);
  const bytes=bundled.filter(n=>n!=='vision_wasm_internal.wasm').reduce((s,n)=>s+fs.statSync(path.join(root,n)).size,0);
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
test('only one colour PNG is encoded and transmitted',()=>{
  assert.equal(script('sketch.js').match(/convertToBlob/g).length,1);
  assert.match(script('compose.js'),/\[png\.buffer\]/);
  for(const file of ['sketch.js','doodle.js','compose.js','native.html'])
    assert.doesNotMatch(script(file),/\bmono\b|\bboth:\s*true/);
});
