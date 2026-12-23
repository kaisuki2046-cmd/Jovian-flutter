'use strict';
const asset=name=>self.doodleFiles?.[name]||name;
importScripts(asset('net.js'),asset('subject.js'),asset('sketch.js'));
// Transfer the edited colours and edges while registering everything to the
// original photograph, never to a face or a pose guessed by the diffusion pass.
async function illustrate({photo,edit,mask,faces,options}){
  const scene=!mask||options.full;
  let left=0,right=319,top=0,bottom=319;
  if(!scene){
    left=top=319;right=bottom=0;
    for(let i=0;i<mask.length;i++)if(mask[i]){
      const x=i%320,y=Math.floor(i/320);
      left=Math.min(x,left);right=Math.max(x,right);top=Math.min(y,top);bottom=Math.max(y,bottom);
    }
  }
  const dx=photo.width/320,dy=photo.height/320;
  const scale=480/Math.max((right+1-left)*dx,(bottom+1-top)*dy);
  const sw=photo.width*scale,sh=photo.height*scale;
  const w=Math.ceil(((right-left+1)*dx*scale+40)/8)*8;
  const h=Math.ceil(((bottom-top+1)*dy*scale+40)/8)*8;
  const frame=[(w-(left+right+1)*dx*scale)/2,(h-(top+bottom+1)*dy*scale)/2,sw,sh];
  const sample=(source,zoom=1)=>{
    const c=new OffscreenCanvas(w*zoom,h*zoom).getContext('2d');
    c.scale(zoom,zoom);
    c.imageSmoothingQuality='high';c.drawImage(source,...frame);
    const data=c.getImageData(0,0,w*zoom,h*zoom).data;c.canvas.width=1;return data;
  };
  const source=sample(photo),styled=edit?sample(edit):source;
  // Match the white paper behind semi-transparent PNG pixels.
  for(let i=3;i<source.length;i+=4)if(source[i]<255){
    for(let j=i-3;j<i;j++)source[j]=255-(255-source[j])*source[i]/255;
  }
  // Preserve the original resampling of the subject. The expanded
  // sample is only used for detecting hairlines crossing the silhouette.
  const pad=scene||faces.length?0:96;
  let rim;
  if(pad){
    const W=w+2*pad,H=h+2*pad;
    const c=new OffscreenCanvas(W,H).getContext('2d');
    c.translate(pad,pad);c.imageSmoothingQuality='high';c.drawImage(photo,...frame);
    const data=c.getImageData(0,0,W,H).data;c.canvas.width=1;
    rim=new Uint8Array(W*H);
    for(let i=0;i<rim.length;i++){
      const j=4*i;
      rim[i]=data[j+3]===255?(data[j]+2*data[j+1]+data[j+2])>>2:255;
    }
  }
  const print=!scene&&!faces.length?sample(photo,3):null;
  // Retain one higher resolution sample for photo-derived facial strokes.
  const closeup=faces.length?sample(photo,2):null;
  photo.close();edit?.close();
  const m=new OffscreenCanvas(320,320);
  const alpha=m.getContext('2d'),img=alpha.createImageData(320,320);
  for(let i=0;i<320*320;i++)img.data[i*4+3]=scene?255:mask[i];
  alpha.putImageData(img,0,0);
  const fills=sample(m),n=w*h,pix=new Float32Array(n*3),raw=edit?source.slice():source;
  for(let i=0;i<n;i++){
    const j=4*i,a=fills[j+3]/255;
    // Let the source anchor very high contrast changes near moving details.
    const delta=Math.abs(styled[j+1]-source[j+1]);
    const weight=!edit?0:delta<56?.68:Math.max(.24,.68-(delta-56)/190);
    for(let c=0;c<3;c++){
      const colour=source[j+c]*(1-weight)+styled[j+c]*weight;
      raw[j+c]=colour;
      pix[i+n*c]=1-a+a*(colour*.7+source[j+c]*.3)/255;
    }
  }
  const lines=await (await ready)('ink',pix,w,h);
  return {w,h,rim,pad,lines,raw,source,print,closeup,fills,frame,faces,scene,options};
}
self.onmessage=async({data})=>{
  try{
    if(data.warm){
      ready=start(data.assets,data.compiled);
      await ready;return self.postMessage(1);
    }
    if(data.detect){
      const mask=await segment(data.detect);
      return self.postMessage(mask,mask?[mask.buffer]:[]);
    }
    const result=await illustrate(data);
    if(data.faces.length&&!self.portraits)importScripts(asset('portrait.js'));
    self.resetPaint();
    const png=await self.sketch(result);
    // The drawing bridge only supplies artwork. Names come from the photo classifier.
    self.postMessage({png,suggestion:null},[png.buffer]);
  }catch(err){self.postMessage({error:err.stack||String(err)})}
  finally{data.detect?.close()}
};
