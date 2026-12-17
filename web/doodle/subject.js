'use strict';
// Compare independent framings before accepting even a confident cutout.
function evidence(a) {
  let area=0,core=0,support=0;
  for(const v of a){area+=v>.4;core+=v>.85;support+=v>.08}
  if(area<a.length*.014||area>a.length*.87||core<area*.57||area<support*.53)return null;
  return {area,core,support};
}
function agreement(a,b){
  let overlap=0,union=0;
  for(let i=0;i<a.length;i++){
    overlap+=a[i]>.4&&b[i]>.4;
    union+=a[i]>.4||b[i]>.4;
  }
  return union?overlap/union:0;
}
function subjectRegions(a,b,rgb) {
  if(b&&agreement(a,b)<.68)return null;
  // Admit weak edge pixels connected to a solid core. A detached island
  // must have support in both views, unlike a sign floating above a car.
  const n=a.length,mask=new Uint8Array(n),q=new Int32Array(n);
  // A second view can recover a corner, strap or finger which was missing
  // in the first one. Only components anchored in both views survive.
  const score=i=>b ? .68*Math.max(a[i],b[i])+.32*Math.min(a[i],b[i]):a[i];
  const edgeThreshold=b ? .25 : .14;
  let total=0,solid=0,uncertain=0;
  for(let k=0;k<n;k++){
    if(mask[k]||score(k)<edgeThreshold)continue;
    let end=1,core=0,agree=0,first=0,second=0;
    q[0]=k;mask[k]=1;
    for(let j=0;j<end;j++){
      const p=q[j],x=p%320;
      core+=score(p)>.55;
      first+=a[p]>.55;second+=!!b&&b[p]>.55;
      agree+=!b||(a[p]>.24&&b[p]>.24);
      for(const d of [-321,-320,-319,-1,1,319,320,321]){
        const i=p+d;
        if(i>=0&&i<n&&!mask[i]&&Math.abs(i%320-x)<2&&score(i)>=edgeThreshold){q[end++]=i;mask[i]=1}
      }
    }
    if(b&&end>n*.03&&Math.max(first,second)>end*.35&&agree<end*.10)return null;
    if(end>=32&&core>=Math.max(4,.05*end)&&agree>.10*end){
      total+=end;solid+=core;
      if(core<end*.42)uncertain+=end;
      for(let j=0;j<end;j++)mask[q[j]]=255;
    }
  }
  if(total<1400||total>.87*n||uncertain>total*.025||solid<total*.5)return null;
  // A rejected piece seen at both scales could be a hand, a prop or part
  // of a larger subject. Test weak outlines against the real colour edge.
  let lost=0,edges=0,weak=0;
  for(let i=0;i<n;i++){
    if(mask[i]===1){
      mask[i]=0;
      if(b&&a[i]>.28&&b[i]>.08)lost++;
    }
    if(!rgb||!b||mask[i]!==255||i<1280||i>=n-1280||i%320<4||i%320>315)continue;
    for(const d of [-320,-1,1,320]){
      if(mask[i+d]===255||mask[i-4*d]!==255)continue;
      const p=(i-4*d)*4,q=(i+4*d)*4;
      weak+=Math.abs(rgb[p]-rgb[q])+Math.abs(rgb[p+1]-rgb[q+1])+Math.abs(rgb[p+2]-rgb[q+2])<51;
      edges++;
    }
  }
  if(lost>Math.max(32,total*.01)||weak>edges*(solid<total*.7?.32:.48))return null;
  return recoverSurround(mask,a,b,rgb,total,q);
}

// Two views can agree on a high-contrast centre while both assign low
// scores to a larger, connected surface. Learn that surface's chroma from
// weak foreground votes. The raw photo must confirm it before expansion.
function recoverSurround(mask,a,b,rgb,total,queue){
  const n=mask.length;
  if(!rgb||!b||total>n*.25)return mask;
  // Circular colour statistics avoid a hue wrap at red. Ignore pale edges.
  let votes=0,count=0,u=0,v=0,power=0,chroma=0,cx=0,cy=0;
  for(let i=0;i<n;i++){
    if(mask[i]){
      cx+=i%320;cy+=i/320|0;
      continue;
    }
    if(Math.max(a[i],b[i])<.008)continue;
    votes++;
    const j=4*i,r=rgb[j],g=rgb[j+1],blue=rgb[j+2];
    const hi=Math.max(r,g,blue),d=hi-Math.min(r,g,blue);
    if(d<50||d<.35*hi)continue;
    const x=2*r-g-blue,y=1.732*(g-blue);
    u+=x;v+=y;power+=Math.sqrt(x*x+y*y);chroma+=d;count++;
  }
  const len=Math.sqrt(u*u+v*v);
  if(count<total*.5||count<votes*.65||len<.95*power)return mask;
  u/=len;v/=len;cx/=total;cy/=total;
  const minChroma=Math.max(42,.56*chroma/count);
  const threshold=Math.min(.99,Math.max(.98,1-5*(1-len/power)));
  // Low confidence alone is insufficient. In ambiguous areas use local
  // sharpness to separate an in-focus surface from a similarly coloured blur.
  const rough=new Uint8Array(n),candidate=new Uint8Array(n);
  const intensity=i=>rgb[i*4]+2*rgb[i*4+1]+rgb[i*4+2];
  for(let i=321;i<n-321;i++){
    const p=2*intensity(i);
    rough[i]=Math.min(255,Math.abs(p-intensity(i-1)-intensity(i+1))+
      Math.abs(p-intensity(i-320)-intensity(i+320)));
  }
  for(let i=642;i<n-642;i++){
    if(mask[i]||i%320<2||i%320>317)continue;
    const prob=Math.max(a[i],b[i]);
    if(prob<.00016)continue;
    const j=4*i,r=rgb[j],g=rgb[j+1],blue=rgb[j+2];
    const x=2*r-g-blue,y=1.732*(g-blue);
    const color=Math.max(r,g,blue)-Math.min(r,g,blue);
    const guided=prob>.044;
    if(color<minChroma*(guided ? .7 : 1)||x*u+y*v<(guided ? .95 : threshold)*Math.sqrt(x*x+y*y))continue;
    let detail=0;
    for(let k=i-320;k<=i+320;k+=320)detail+=rough[k-1]+rough[k]+rough[k+1];
    // 1 = directly supported, 2 = colour alone, eligible only inside.
    candidate[i]=detail>=120||prob>.018 ? 1 : 2;
  }
  // Majority filter, then flood only from the accepted object. Never
  // enclose the mask in a convex hull: gaps between narrow parts matter.
  let end=0;
  for(let i=0;i<n;i++)if(mask[i]){queue[end++]=i;candidate[i]=1}
  const clean=new Uint8Array(n);
  for(let i=321;i<n-321;i++){
    let agree=0;
    for(let k=i-320;k<=i+320;k+=320)agree+=(candidate[k-1]&1)+(candidate[k]&1)+(candidate[k+1]&1);
    if(agree>=5)clean[i]=1;
  }
  let hits=0,border=0,contact=0,attached=0,edge=0,visible=0;
  const sides=[0,0,0,0];
  for(let k=0;k<end;k++){
    const p=queue[k],x=p%320;
    if(k>=total){
      const y=p/320|0;
      sides[(x>cx?1:0)+(y>cy?2:0)]++;
      hits+=Math.max(a[p],b[p])>=.008;
      border+=x<3||x>316||y<3||y>316;
    }
    for(const d of [-320,-1,1,320]){
      const i=p+d;
      if(i<0||i>=n||mask[i]||Math.abs(i%320-x)>1)continue;
      if(k<total){contact++;attached+=clean[i]!==0}
      else if(!clean[i]){
        const m=p*4,h=i*4;
        edge++;
        visible+=Math.abs(rgb[m]-rgb[h])+Math.abs(rgb[m+1]-rgb[h+1])+Math.abs(rgb[m+2]-rgb[h+2])>=30;
      }
      if(clean[i]===1){clean[i]=2;queue[end++]=i}
    }
  }
  // A surrounding surface should meet the core along much of its
  // perimeter, extend in several directions and have a real outer edge.
  const added=end-total;
  if(added<total*.4||hits<added*.26||visible<edge*.30||attached<contact*.52||
    sides.some(area=>area<added*.09))return mask;
  if(end>n*.70||border>12)return null;
  for(let j=total;j<end;j++)mask[queue[j]]=255;
  // Restore small smooth patches only if matching colour is enclosed on
  // all sides. Open gaps and actual holes showing the background stay open.
  for(let i=0;i<n;i++){
    if(!candidate[i]||mask[i])continue;
    let size=1,enclosed=true;
    queue[0]=i;candidate[i]=0;clean[i]=3;
    for(let j=0;j<size;j++)for(const d of [-320,-1,1,320]){
      const k=queue[j]+d;
      if(mask[k]||clean[k]===3)continue;
      if(!candidate[k]){enclosed=false;continue}
      candidate[k]=0;clean[k]=3;queue[size++]=k;
    }
    if(enclosed&&size<=end*.008)for(let j=0;j<size;j++)mask[queue[j]]=255;
  }
  return mask;
}

async function segment(bitmap){
  const net=await ready,s=320,n=s*s;
  const c=new OffscreenCanvas(s,s).getContext('2d',{willReadFrequently:true});
  c.imageSmoothingQuality='high';
  const input=new Float32Array(3*n);
  let rgb;
  async function run(pad,width=s,height=s){
    const px0=(s-width)/2,py0=(s-height)/2;
    c.fillStyle=pad?'#aaa':'white';c.fillRect(0,0,s,s);
    if(pad)c.setTransform(-1,0,0,1,s,0);
    c.drawImage(bitmap,px0,py0,width,height);
    const px=c.getImageData(0,0,s,s).data;
    if(!pad)rgb=px;
    for(let i=0;i<n;i++){
      input[i]=(px[4*i]/255-.485)/.229;
      input[n+i]=(px[4*i+1]/255-.456)/.224;
      input[2*n+i]=(px[4*i+2]/255-.406)/.225;
    }
    const score=await net('cut',input,s,s);
    if(!pad)return score;
    const result=new Float32Array(n);
    for(let y=0;y<s;y++)for(let x=0;x<s;x++){
      const sx=Math.floor(px0+(x+.5)*width/s),sy=Math.floor(py0+(y+.5)*height/s);
      result[y*s+x]=score[sy*s+s-1-sx];
    }
    return result;
  }
  // The first view covers the frame. The second mirrors and letterboxes it
  // so that a long object does not have to survive two identical distortions.
  const ratio=bitmap.width/bitmap.height;
  const width=Math.round(292*rangeRatio(ratio)),height=Math.round(292*rangeRatio(1/ratio));
  function rangeRatio(x){return Math.min(1,Math.max(.52,x))}
  const a=await run(false);
  if(!evidence(a))return null;
  const b=await run(true,width,height);
  const valid=evidence(b);
  if(valid&&agreement(a,b)>=.76)return subjectRegions(a,b,rgb);
  // If padding pulled in background or dropped a component, arbitrate
  // with an unpadded reflection. With no consensus retain the full photo.
  const third=await run(true);
  if(!evidence(third))return null;
  const ab=valid?agreement(a,b):0,ac=agreement(a,third),bc=valid?agreement(b,third):0;
  if(ab>=ac&&ab>=bc)return subjectRegions(a,b,rgb);
  return subjectRegions(ac>=bc?a:b,third,rgb);
}
