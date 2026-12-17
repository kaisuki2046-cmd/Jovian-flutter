'use strict';
// Prepare model weights while detecting faces, but never populate the
// large activation buffer until the landmark worker has been retired.
self.drawDoodle=(()=>{
  const base=document.currentScript.src,workers={},seen=new WeakMap();
  let busy=false,idle,compiled,warming;
  // Share only immutable local binaries across a burst. Releasing a worker
  // must not force the next photo to fetch and decompress the same files.
  const assets={};
  function dropAssets(){
    release('landmarks');
    compiled=null;
    for(const [name,url] of Object.entries(assets)){
      URL.revokeObjectURL(url);delete assets[name];
    }
  }
  async function prepare(portrait){
    if(self.makeDoodleWorker)return; // The file bridge already owns its blobs.
    const parallel=self.crossOriginIsolated&&typeof SharedArrayBuffer!=='undefined'&&navigator.hardwareConcurrency>1;
    const kernel=parallel?'pool.wasm':'solo.wasm';
    const names=['cut.bin','ink.bin',kernel];
    if(portrait)names.push('vision_wasm_internal.wasm','face_landmarker.task');
    const results=await Promise.allSettled(names.map(async name=>{
      if(assets[name]||name===kernel&&compiled)return;
      const res=await fetch(new URL(name,base));
      if(!res.ok)throw Error(name+' 未加载');
      if(name===kernel)compiled=await WebAssembly.compile(await res.arrayBuffer());
      else assets[name]=URL.createObjectURL(await res.blob());
    }));
    const failed=results.find(r=>r.status==='rejected');
    if(failed)throw failed.reason;
  }
  function release(key){
    workers[key]?.terminate();delete workers[key];
  }
  function ask(key,data,transfer){
    const w=workers[key]??=(self.makeDoodleWorker?.(key)||new Worker(new URL(key+'.js',base)));
    return new Promise((ok,fail)=>{
      const timer=setTimeout(()=>fail(Error('本地转绘超时，请检查可用内存。')),90000);
      w.onerror=e=>{clearTimeout(timer);fail(Error(key+' 加载失败。'+(e.message||'')))};
      w.onmessage=({data})=>{
        clearTimeout(timer);
        if(data?.error)fail(Error(data.error));else ok(data);
      };
      w.postMessage(data,transfer);
    });
  }
  // Start only when the user chooses an item. No camera data is needed
  // here. A cancelled picker must not leave a detector resident forever.
  self.prepareDoodle=()=>{
    if(busy||warming||self.makeDoodleWorker)return warming;
    clearTimeout(idle);
    warming=prepare(true)
      .then(()=>workers.landmarks?null:ask('landmarks',{assets}))
      .catch(()=>dropAssets()) // normal draw can retry a failed warmup
      .finally(()=>{
        warming=null;
        if(!busy)idle=setTimeout(dropAssets,20000);
      });
    return warming;
  };
  async function draw(file,{full=false,pen=1,portrait=true,edit}={}){
    if(busy)throw Error('上一张还在转绘中');
    busy=true;clearTimeout(idle);
    const cache=seen.get(file)||{};
    let photo;
    try{
      const decoded=createImageBitmap(file);
      const [image,setup]=await Promise.allSettled([decoded,
        warming?warming.then(()=>prepare(portrait)):prepare(portrait)]);
      if(image.status==='rejected')throw image.reason;
      photo=image.value;
      if(setup.status==='rejected')throw setup.reason;
      if(!portrait||cache.faces)release('landmarks');
      const {width:w,height:h}=photo;
      async function detect(){
        const img=await createImageBitmap(photo);
        return ask('compose',{detect:img},[img]);
      }
      async function landmarks(){
        const img=await createImageBitmap(photo);
        const pts=await ask('landmarks',{bitmap:img,assets},[img]),list=[];
        for(const f of pts){
          const [x,y]=f[1],span=Math.abs(f[454][0]-f[234][0]);
          if(!list.some(p=>Math.hypot(p[1][0]-x,(p[1][1]-y)*h/w)<.4*span))list.push(f);
        }
        return list;
      }
      // Avoid running the two large WASM heaps simultaneously.
      const [faces]=await Promise.all([
        portrait?cache.faces||landmarks().finally(()=>release('landmarks')):[],
        ask('compose',{warm:true,assets,compiled})
      ]);
      const mask=full?null:cache.mask!==undefined?cache.mask:await detect();
      if(!full)cache.mask=mask;
      if(portrait)cache.faces=faces;
      seen.set(file,cache);
      // Check cheeks, eyes and jaw as well as the nose before cutting a group out.
      full=!mask||faces.some(f=>[1,33,263,152,50,280].reduce((lost,k)=>{
        const [x,y]=f[k];
        const missing=x>=0&&x<1&&y>=0&&y<1&&!mask[(y*320|0)*320+(x*320|0)];
        return lost+(missing?(k===1?2:1):0);
      },0)>=2);
      const style=edit?await edit(photo,faces.length):null;
      const options={full,pen};
      const result=await ask('compose',{photo,edit:style,mask,faces,options},style?[photo,style]:[photo]);
      return {...result,faces:faces.length,full};
    }finally{
      Object.keys(workers).forEach(release);
      photo?.close();busy=false;
      idle=setTimeout(dropAssets,8000);
    }
  }
  return draw;
})();
