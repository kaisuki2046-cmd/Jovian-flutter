'use strict';
// Model activations can reuse the same space if their live ranges do not
// intersect. Residual sums overwrite their final input in place.
function plan(ops,w,h,photo){
  const buf=[{w,h,c:3,slot:{begin:0,end:0,bytes:w*h*12}}],used=[];
  for(let i=1;i<ops.length;i++){
    const [type,ids,m,k,stride]=ops[i],inputs=ids.map(j=>buf[j]);
    for(const b of inputs)b.slot.end=i;
    const a=inputs[0],scale=type===5?2:type===2?.5:type===3?m?320/a.w:2:1/(stride||1);
    const b={w:a.w*scale,h:a.h*scale,c:type===1||type===5?m:a.c};
    // Mirror the streaming joins in kernel.c. Keep one extra partial
    // sum plane for the very last 7x7 convolution.
    let planes=b.c;
    if(ops.length===16){
      if(i===1||i===14)planes=16;
      if(i===15)planes=2;
    }else if(i===164)planes=16;
    b.slot=type===4?a.slot:{begin:i,end:i,bytes:b.w*b.h*planes*4};
    buf.push(b);
  }
  // A streamed layer continues reading its input during its consumer.
  if(ops.length===16){buf[0].slot.end=2;buf[13].slot.end=15;}
  else buf[163].slot.end=Math.max(165,buf[163].slot.end);
  const slots=[...new Set(buf.map(b=>b.slot))].sort((a,b)=>b.bytes-a.bytes);
  let end=0;
  for(const s of slots){
    let offset=0;
    for(const q of used){
      if(s.end<q.begin||s.begin>q.end)continue;
      if(offset+s.bytes<=q.offset)break;
      offset=Math.max(offset,q.offset+q.bytes);
    }
    s.offset=offset;end=Math.max(end,offset+s.bytes);used.push(s);
    used.sort((a,b)=>a.offset-b.offset);
  }
  const shape=new Int32Array((ops.length-1)*22);
  for(let i=1;i<ops.length;i++){
    const [type,ids,m,k,s,d,flags,bias,,weight]=ops[i],b=buf[i];
    const src=ids.map(j=>buf[j]),a=src[0],ptr=src.map(x=>x.slot.offset+photo);
    const c=type===4?a.c:src.reduce((sum,r)=>sum+r.c,0);
    const p=(i-1)*22;
    shape.set([ids.length===6?6:type,a.w,a.h,c,b.w,b.h,b.c,k,s,d,flags,ops.length===16&&s===1?1:0,
      b.slot.offset+photo,weight,bias,...ptr],p);
    shape[p+21]=a.c;
  }
  return {shape,input:buf[0].slot.offset+photo,out:buf.at(-1).slot.offset+photo,bytes:end};
}
const shared=!self.doodleFiles&&self.crossOriginIsolated&&typeof SharedArrayBuffer!=='undefined'&&navigator.hardwareConcurrency>1;
const cores=shared?Math.min(8,navigator.hardwareConcurrency):1;
// One capped 78 MiB buffer for all phases, including the paint stage.
const page=65536,descriptors=page,bar=page+32000,scratch=page*12,weights=page*26;
let ready;
async function start(assets,compiled){
  async function binary(name){
    const r=await fetch(assets[name]||asset(name));
    if(!r.ok)throw Error(name+' 未加载');
    return r.arrayBuffer();
  }
  // Compile while landmarks run, committing only the stack and scratch.
  const memory=new WebAssembly.Memory({initial:26,maximum:1248,shared});
  const module=compiled||await WebAssembly.compile(await binary(shared?'pool.wasm':'solo.wasm'));
  const exec=new WebAssembly.Instance(module,{env:{memory}}).exports;
  exec.__stack_pointer.value=page*3;
  const workers=[],started=[];
  for(let t=1;t<cores;t++){
    const worker=new Worker('lane.js');
    workers.push(worker);
    started.push(new Promise((ok,fail)=>{
      worker.onmessage=ok;
      worker.onerror=()=>fail(Error('计算线程启动失败'));
    }));
    worker.postMessage({memory,module,stack:page*(3+t),t,cores});
  }
  await Promise.all(started);
  let current,graph,arena,heap,views;
  // The previous model is completely dead when we switch from mask to ink.
  // Reuse even its weights. Keep the mask network for the optional second pass.
  async function initialize(name){
    const bytes=await binary(name+'.bin');
    if(!heap){
      memory.grow(1248-26);
      heap=new Float32Array(memory.buffer);
      views=new Uint8Array(memory.buffer);
    }
    let high=weights;
    const half=new Float32Array(65536);
    for(let i=0;i<65536;i++){
      const e=(i>>>10)&31;
      half[i]=(i&32768?-1:1)*(e?1024+(i&1023):i&1023)*Math.pow(2,(e||1)-25);
    }
    function unpack(bytes){
      const length=new Uint32Array(bytes,0,1)[0],base=4+length;
      const graph=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,4,length)));
      for(const o of graph){
        if(o[0]!==1&&o[0]!==5)continue;
        const [type,,out,,,,,bo,so,wo,rows,cols,kind]=o;
        views.set(new Uint8Array(bytes,base+bo,out*4),high);o[7]=high;high+=out*4;
        o[9]=high;
        const size=rows*cols,at=high/4;high+=size*4;
        if(!kind)views.set(new Uint8Array(bytes,base+wo,size*4),o[9]);
        else if(kind===1){
          const x=new Uint16Array(bytes,base+wo,size);
          for(let j=0;j<size;j++)heap[at+j]=half[x[j]];
        }else{
          const x=new Int8Array(bytes,base+wo,size),scales=new Float32Array(bytes,base+so,rows);
          for(let j=0;j<rows;j++)for(let z=0;z<cols;z++){
            const dst=type===5?(z%9*out+Math.floor(z/9))*rows+j:j*cols+z;
            heap[at+dst]=x[j*cols+z]*scales[j];
          }
        }
      }
      return graph;
    }
    graph=unpack(bytes);
    current=name;
    if(graph.length!==(name==='cut'?202:16))throw Error('转绘模型版本不匹配');
    arena=Math.ceil(high/64)*64;
  }
  let cursor;
  self.blurPlane=exec.blur;
  self.resetPaint=()=>{cursor=arena};
  self.take=(T,n)=>{
    const start=cursor;cursor+=Math.ceil(n*T.BYTES_PER_ELEMENT/4)*4;
    return new T(memory.buffer,start,n).fill(0);
  };
  return async (name,x,w,h)=>{
    if(current!==name)await initialize(name);
    const {shape,input,out,bytes}=plan(graph,w,h,arena);
    if(arena+bytes>views.length)throw Error('超出转绘内存上限');
    const n=graph.length-1;
    new Int32Array(memory.buffer,descriptors,shape.length).set(shape);
    heap.set(x,input/4);
    for(const worker of workers)worker.postMessage([descriptors,n,bar,scratch]);
    // Flush posted tasks before entering the worker-side atomic barrier.
    if(workers.length)await new Promise(r=>setTimeout(r,0));
    exec.run(descriptors,n,0,cores,bar,scratch);
    if(name==='ink')for(const w of workers)w.terminate();
    const y=heap.slice(out/4,out/4+w*h);
    for(let i=0;i<y.length;i++)y[i]=1/(1+Math.exp(-y[i]));
    return y;
  };
}
