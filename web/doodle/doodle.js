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
  // Stickers already have intentional linework. A landmark model can
  // confidently "see" a human expression in a few cartoon dots and arcs.
  // Check the actual paint before sending any pixels to that model.
  function inkDrawing(p,w,h){
    const bins=new Uint32Array(4096),marks=new Uint8Array(w*h);
    let area=0,ink=0,level=0,sharp=0,rim=0,blank=0;
    for(let y=0,i=0;y<h;y++)for(let x=0;x<w;x++,i++){
      const j=i*4,r=p[j],g=p[j+1],b=p[j+2];
      const white=Math.min(r,g,b)>=240;
      if(!x||!y||x===w-1||y===h-1){rim++;blank+=white}
      if(white)continue;
      marks[i]=1;area++;
      ink+=Math.max(r,g,b)<72;
      bins[(r>>4)*256+(g>>4)*16+(b>>4)]++;
      if(!x||!y)continue;
      let delta=0;
      for(let k=j;k<j+3;k++)delta=Math.max(delta,Math.abs(p[k]-p[k-4]),Math.abs(p[k]-p[k-4*w]));
      level+=delta<=6;sharp+=delta>=65;
    }
    if(blank<.88*rim||area<w*h*.018||ink<area*.012||sharp<area*.025||level<area*.47)return;
    // A white studio backdrop or a smooth cheek alone is insufficient.
    let flat=0;
    for(const count of bins)if(count>=area*.018)flat+=count;
    if(flat<area*.62)return;

    // Only use this small mask for framing. Include separated marks and
    // props and ignore isolated edge specks. Never trace or fill from it.
    const queue=new Int32Array(w*h);
    let l=w,t=h,r=-1,b=-1;
    for(let i=0;i<marks.length;i++)if(marks[i]){
      queue[0]=i;marks[i]=0;
      let n=1;
      for(let j=0;j<n;j++){
        const k=queue[j];
        for(const d of [-1,1,-w,w]){
          const q=k+d;
          if(marks[q]&&Math.abs(q%w-k%w)<2){marks[q]=0;queue[n++]=q}
        }
      }
      if(n<Math.max(6,w*h*.00018))continue;
      for(let j=0;j<n;j++){
        const x=queue[j]%w,y=queue[j]/w|0;
        l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y);
      }
    }
    if(r>l&&b>t)return [Math.max(0,l-2)/w,Math.max(0,t-2)/h,Math.min(w,r+3)/w,Math.min(h,b+3)/h];
  }
  // A landmark mesh is only a proposal. Check the underlying photo for
  // relief along the bridge, a nostril shadow and actual eye contrast.
  // Flat painted faces and duplicate proposals must each pass independently.
  function portraitEvidence(f,p,w,h){
    if(!p||!f[473])return false;
    const span=Math.hypot((f[33][0]-f[263][0])*w,(f[33][1]-f[263][1])*h);
    if(span<12)return false;
    const r=Math.max(1,Math.round(span*.027));
    function sample(k){
      const x=Math.round(f[k][0]*w),y=Math.round(f[k][1]*h);
      if(x<r||x>=w-r||y<r||y>=h-r)return NaN;
      let v=0;
      for(let j=y-r;j<=y+r;j++)for(let i=x-r;i<=x+r;i++){
        const t=4*(j*w+i);
        v+=p[t]+2*p[t+1]+p[t+2];
      }
      return v/(4*(2*r+1)**2);
    }
    const bridge=[168,6,197,195].map(sample);
    const relief=Math.max(...bridge)-Math.min(...bridge);
    const nose=sample(4)-Math.min(sample(98),sample(327),sample(2));
    const eyes=(sample(50)+sample(280)-sample(468)-sample(473))/2;
    return relief>11&&nose>11&&eyes>17;
  }
  function thumbnail(photo,max){
    if(typeof OffscreenCanvas==='undefined')return;
    const scale=Math.min(1,max/Math.max(photo.width,photo.height));
    const w=Math.round(photo.width*scale),h=Math.round(photo.height*scale);
    if(Math.min(w,h)<48)return;
    const c=new OffscreenCanvas(w,h).getContext('2d',{willReadFrequently:true});
    c.fillStyle='white';c.fillRect(0,0,w,h);
    c.imageSmoothingQuality='high';c.drawImage(photo,0,0,w,h);
    return {data:c.getImageData(0,0,w,h).data,width:w,height:h};
  }
  // Line art on a coloured background: narrow dark strokes surrounded
  // by flat patches. Preserve the scene, lettering and secondary figures.
  function lineArt({data:p,width:w,height:h}){
    const light=i=>(p[i]+p[i+1]*2+p[i+2])>>2;
    let thin=0,flat=0,level=0,dark=0;
    for(let y=2;y<h-2;y++)for(let x=2;x<w-2;x++){
      const i=4*(y*w+x);
      const peak=Math.max(Math.min(light(i-8),light(i+8)),Math.min(light(i-8*w),light(i+8*w)));
      thin+=peak-light(i)>36;dark+=light(i)<64;
      let d=0;
      for(let j=i;j<i+3;j++)d=Math.max(d,Math.abs(p[j]-p[j-4]),Math.abs(p[j]-p[j-4*w]));
      flat+=d<=2;level+=d<=6;
    }
    const n=(w-4)*(h-4);
    return thin>n*.021&&level>n*.36&&flat>n*.105&&dark<n*.4;
  }
  async function keepDrawing(photo,bounds,full){
    const [x,y,r,b]=full?[0,0,1,1]:bounds;
    const sw=(r-x)*photo.width,sh=(b-y)*photo.height,s=1320/Math.max(sw,sh);
    const w=Math.round(sw*s)+216,h=Math.round(sh*s)+216;
    const canvas=new OffscreenCanvas(w,h),c=canvas.getContext('2d');
    try{
      c.fillStyle='white';c.fillRect(0,0,w,h);
      c.imageSmoothingQuality='high';
      c.drawImage(photo,x*photo.width,y*photo.height,sw,sh,108,108,w-216,h-216);
      const blob=await canvas.convertToBlob({type:'image/png'});
      return {png:new Uint8Array(await blob.arrayBuffer()),faces:0,full,suggestion:'表情包'};
    }finally{canvas.width=1}
  }
  async function draw(file,{full=false,pen=1,portrait=true,edit}={}){
    if(busy)throw Error('上一张还在转绘中');
    busy=true;clearTimeout(idle);
    const cache=seen.get(file)||{};
    let photo;
    try{
      // Finish any picker warmup before releasing its workers. A cold
      // drawing needs only the original bitmap, not the photo models.
      const [image]=await Promise.allSettled([createImageBitmap(file),warming]);
      if(image.status==='rejected')throw image.reason;
      photo=image.value;
      const thumb=!edit&&thumbnail(photo,256);
      const drawing=thumb&&inkDrawing(thumb.data,thumb.width,thumb.height);
      if(drawing)return await keepDrawing(photo,drawing,full);
      await prepare(portrait);
      if(!portrait||cache.faces)release('landmarks');
      const {width:w,height:h}=photo;
      async function detect(){
        const img=await createImageBitmap(photo);
        return ask('compose',{detect:img},[img]);
      }
      async function landmarks(){
        const img=await createImageBitmap(photo);
        const pts=await ask('landmarks',{bitmap:img,assets},[img]),list=[];
        const px=pts.length&&thumbnail(photo,960);
        for(const f of pts){
          if(!px||!portraitEvidence(f,px.data,px.width,px.height))continue;
          const [x,y]=f[1],span=Math.abs(f[454][0]-f[234][0]);
          if(!list.some(p=>Math.hypot(p[1][0]-x,(p[1][1]-y)*h/w)<.4*span))list.push(f);
        }
        cache.unconfirmed=pts.length>0&&!list.length;
        return list;
      }
      // Avoid running the two large WASM heaps simultaneously.
      const [faces]=await Promise.all([
        portrait?cache.faces||landmarks().finally(()=>release('landmarks')):[],
        ask('compose',{warm:true,assets,compiled})
      ]);
      const art=!faces.length&&thumb&&lineArt(thumb);
      const mask=full||art?null:cache.mask!==undefined?cache.mask:await detect();
      if(!full&&!art)cache.mask=mask;
      if(portrait)cache.faces=faces;
      seen.set(file,cache);
      // Check cheeks, eyes and jaw as well as the nose before cutting a group out.
      full=!mask||faces.some(f=>[1,33,263,152,50,280].reduce((lost,k)=>{
        const [x,y]=f[k];
        const missing=x>=0&&x<1&&y>=0&&y<1&&!mask[(y*320|0)*320+(x*320|0)];
        return lost+(missing?(k===1?2:1):0);
      },0)>=2);
      const style=edit?await edit(photo,faces.length):null;
      const options={full,pen,art:!!art,unconfirmed:!!cache.unconfirmed&&!faces.length};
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
