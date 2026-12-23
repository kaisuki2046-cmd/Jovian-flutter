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
function subjectRegions(a,b,rgb,outer) {
  if(b&&agreement(a,b)<.68)return null;
  // Admit weak edge pixels connected to a solid core. A detached island
  // must have support in both views, unlike a sign floating above a car.
  const n=a.length,mask=new Uint8Array(n),q=new Int32Array(n);
  // A second view can recover a corner, strap or finger which was missing
  // in the first one. Only components anchored in both views survive.
  const score=i=>b ? .68*Math.max(a[i],b[i])+.32*Math.min(a[i],b[i]):a[i];
  const edgeThreshold=b ? .25 : .14;
  let total=0,largest=0,solid=0,uncertain=0;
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
      largest=Math.max(largest,end);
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
  // Repeatedly agreeing silhouettes can survive low photo contrast.
  const repair=()=>b&&rgb?refineCut(a,b,rgb,outer,mask,total,largest,q):null;
  if(lost>Math.max(32,total*.01))return repair();
  if(weak>edges*(solid<total*.7?.32:.48)&&
     (weak>edges*.68||solid<total*.92||agreement(a,b)<.96))return repair();
  const result=recoverSurround(mask,a,b,rgb,total,q,outer);
  if(result&&b&&rgb&&incomplete(result,a,b,total,largest,outer,q))return repair();
  return result;
}

// Check for substantial continuations missed by both hard cutoffs. Measure
// only weak regions connected to the cutout, ignoring its antialias fringe.
function incomplete(mask,a,b,area,largest,outer,q) {
  const n=mask.length,seen=new Uint8Array(n),steps=[-320,-1,1,320];
  let end=0,disputed=0;
  for(let i=0;i<n;i++)if(mask[i]){
    seen[i]=1;q[end++]=i;
    disputed+=Math.max(a[i],b[i])>.4&&Math.min(a[i],b[i])<.035;
  }
  // An accepted colour recovery may have more than doubled the core.
  // Judge residual uncertainty relative to the recovered silhouette.
  const recovered=end>area;
  const multiple=largest<area*.85;
  area=end;
  let far=0,weakPair=0,shared=0;
  for(let j=0;j<end;j++){
    const p=q[j],depth=seen[p];
    if(depth>9){
      far++;
      weakPair+=Math.min(a[p],b[p])>.01;
      shared+=Math.min(a[p],b[p])>.06;
    }
    for(const d of steps){
      const i=p+d;
      if(i<0||i>=n||seen[i]||Math.abs(i%320-p%320)>1)continue;
      if(Math.max(a[i],b[i])<.05&&Math.min(a[i],b[i])<.01)continue;
      q[end++]=i;seen[i]=Math.min(255,depth+1);
    }
  }
  // If there are several sizeable pieces or the framings disagree,
  // even a smaller continuation can account for most of a missing part.
  return far>area*.16||shared>area*.035||(!recovered&&(
    (far>area*.018&&(multiple||disputed>area*.06))||
    (outer&&weakPair>area*.04)
  ));
}

// When two crops lock onto a central motif, the remaining view may also
// include an unrelated neighbour. Only borrow a connected colour that
// wraps around the agreed object. Learn its hue at the seam, not from
// the entire disputed area.
function surroundingHue(mask,outer,rgb,total) {
  let overlap=0,added=0,u=0,v=0,count=0;
  for(let i=0;i<mask.length;i++){
    if(outer[i]<.6)continue;
    if(mask[i]){overlap++;continue}
    added++;
    const x=i%320;
    if(!(mask[i-2240]||mask[i+2240]||x>=7&&mask[i-7]||x<313&&mask[i+7]))continue;
    const j=4*i,r=rgb[j],g=rgb[j+1],b=rgb[j+2];
    const a=2*r-g-b,c=1.732*(g-b),d=Math.sqrt(a*a+c*c);
    if(d<36)continue;
    u+=a/d;v+=c/d;count++;
  }
  const length=Math.hypot(u,v);
  if(overlap<total*.9||added<total*.4||count<total*.04||length<count*.65)return null;
  return [u/length,v/length];
}

// Two views can agree on a high-contrast centre while both assign low
// scores to a larger, connected surface. Learn that surface's chroma from
// weak foreground votes. The raw photo must confirm it before expansion.
function recoverSurround(mask,a,b,rgb,total,queue,outer){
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
  let ring;
  if(count>=total*.5&&count>=votes*.65&&len>=.95*power){
    u/=len;v/=len;
  }else{
    ring=outer&&surroundingHue(mask,outer,rgb,total);
    if(!ring)return mask;
    [u,v]=ring;
  }
  cx/=total;cy/=total;
  const minChroma=ring?14:Math.max(42,.56*chroma/count);
  const threshold=ring ? .91 : Math.min(.99,Math.max(.98,1-5*(1-len/power)));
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
    const prob=ring?outer[i]:Math.max(a[i],b[i]);
    if(prob<(ring ? .28:.00016))continue;
    // Neutral reflections in the larger view may fill a small enclosed
    // gap later, but can never grow the outside edge.
    if(ring&&prob>.55)candidate[i]=2;
    const j=4*i,r=rgb[j],g=rgb[j+1],blue=rgb[j+2];
    const x=2*r-g-blue,y=1.732*(g-blue);
    const color=Math.max(r,g,blue)-Math.min(r,g,blue);
    const guided=!ring&&prob>.044;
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
      hits+=ring?outer[p]>.6:Math.max(a[p],b[p])>=.008;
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
  if(added<total*.4||hits<added*(ring ? .82:.26)||visible<edge*.30||attached<contact*.52||
    sides.some(area=>area<added*(ring ? .05 : .09)))return mask;
  if(end>n*.70||border>12)return ring?mask:null;
  for(let j=total;j<end;j++)mask[queue[j]]=255;
  // A slender crease can reach the edge of the wrapper. Bridge it only
  // if the larger view is confident throughout and both ends are inside.
  if(ring)for(let i=0;i<n;i++){
    if(!mask[i]||mask[i+1]||i%320>304)continue;
    let j=i+1;
    while(j<=i+15&&!mask[j]&&outer[j]>.83)j++;
    if(j<=i+15&&mask[j])mask.fill(255,i+1,j);
  }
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
    if(enclosed&&size<=end*(ring ? .012 : .008))for(let j=0;j<size;j++)mask[queue[j]]=255;
  }
  return mask;
}

// A failed cutout can still contain reliable foreground seeds. Use weak
// votes only where the photograph supplies independent evidence.
function refineCut(a,b,rgb,outer,mask,total,largest,q){
  const n=a.length,fg=new Uint32Array(256),bg=new Uint32Array(256);
  const chroma=new Uint8Array(n),score=new Float32Array(n);
  let core=0,back=0,flat=0,light=0;
  const gradient=j=>Math.abs(rgb[j-4]-rgb[j+4])+Math.abs(rgb[j-1280]-rgb[j+1280]);
  for(let i=0;i<n;i++){
    const j=i*4,r=rgb[j],g=rgb[j+1],t=rgb[j+2];
    const c=chroma[i]=Math.max(r,g,t)-Math.min(r,g,t);
    score[i]=Math.max(a[i],b[i],outer?outer[i]:0);
    if(a[i]>.7&&b[i]>.7){core++;fg[c]++}
    if(score[i]<.01){
      back++;bg[c]++;light+=g;
      flat+=c<42&&gradient(j)<8;
    }
  }
  if(back<n*.12||core<total*.45)return null;
  function middle(hist,count){
    for(let k=0;k<256;k++)if((count-=hist[k]*2)<=0)return k;
  }
  const source=middle(fg,core),ground=middle(bg,back);
  const multiple=largest<total*.85;
  const plain=flat>back*.8&&!(multiple&&source>ground+16),dark=light<back*60;
  const threshold=(source+ground)/2;
  const stable=agreement(a,b)>.89;
  if(!plain&&!stable&&Math.abs(source-ground)<Math.max(16,.30*Math.max(source,ground)))return null;
  const bin=new Uint8Array(n);
  for(let i=0;i<n;i++){
    const p=score[i],s=Math.min(a[i],b[i]),c=chroma[i];
    if(plain){
      bin[i]=+(p>.045||p>.0035&&gradient(i*4+1)>=4||s>.014);
    }else if(stable&&!multiple){
      bin[i]=+(s>.095||p>.3);
    }else{
      const different=ground<source?c>threshold:c<threshold;
      // With separate subjects a whole part may lack a strong vote.
      // Require broad colour support if it extends beyond the proposals.
      const distinct=multiple&&source>ground&&(c>threshold+7||rgb[i*4+1]>light/back+60&&c>ground);
      const extension=distinct||different&&p>.0015;
      bin[i]=+(s>.1||p>.42||extension);
      if(multiple&&c<ground&&rgb[i*4+1]<light/back&&s<.05)bin[i]=0;
    }
  }
  if(!plain)for(const d of [1,320]){
    for(let i=0;i<n;i++){
      if(!bin[i]||i>=d&&bin[i-d]&&(d!==1||i%320))continue;
      let j=i+d;
      while(bin[j]&&(d!==1||j%320))j+=d;
      if(j-i<d*(multiple?16:6))for(let k=i;k<j;k+=d)if(score[k]<.23)bin[k]=0;
      // Do not let a narrow unsupported margin join a nearby frame edge.
      if(!multiple)continue;
      const first=d===1?i%320:i/320|0,last=first+(j-i)/d;
      if(!first||last===320)for(const dir of [d,-d]){
        if(dir>0?first!==0:last!==320)continue;
        const start=dir>0?i:j-d;
        let k=start;
        while(k>=i&&k<j&&score[k]<.22)k+=dir;
        if(k>=i&&k<j&&Math.abs(k-start)<16*d){
          for(let t=start;t!==k;t+=dir)if(chroma[t]<source*1.5)bin[t]=0;
        }
      }
    }
  }
  const candidate=bin.slice();
  for(let i=321;i<n-321;i++){
    if(i%320===0||i%320===319)continue;
    let count=0;
    for(let j=i-320;j<=i+320;j+=320)count+=bin[j-1]+bin[j]+bin[j+1];
    candidate[i]=+(count>=5);
  }
  // Join short gaps in a reflected contour. A broader gap requires a
  // faint but continuous model response across it.
  for(const d of [1,320])for(let i=0;i<n;i++){
    if(!candidate[i]||candidate[i+d])continue;
    let j=i+d;
    while(j<n&&!candidate[j]&&j<=i+d*(plain&&dark?14:multiple?9:4)&&
      (score[j]>.0003||multiple&&chroma[j]>ground+4))j+=d;
    if(!candidate[j]||d===1&&(i/320|0)!==(j/320|0))continue;
    for(let k=i+d;k<j;k+=d)candidate[k]=1;
  }
  // Retain only islands anchored in both views, then fill enclosed
  // transparent areas. Never flood across an open edge.
  const result=new Uint8Array(n),steps=[1,-1,320,-320];
  for(const inside of [1,0])for(let i=0;i<n;i++){
    if(inside?candidate[i]!==1:result[i])continue;
    let end=1,good=0,closed=true;
    q[0]=i;
    if(inside)candidate[i]=2;else result[i]=1;
    for(let k=0;k<end;k++){
      const p=q[k],x=p%320;
      if(p<320||p>=n-320||x===0||x===319)closed=false;
      good+=Math.min(a[p],b[p])>.2;
      for(const d of steps){
        const j=p+d;
        if(j<0||j>=n||Math.abs(x-j%320)>1)continue;
        if(inside?candidate[j]!==1:result[j])continue;
        if(inside)candidate[j]=2;else result[j]=1;
        q[end++]=j;
      }
    }
    if(inside?good>=12&&end>(stable&&!plain?total*.027:48):closed&&end<n*(plain ? .06 : .01)){
      for(let k=0;k<end;k++)result[q[k]]=255;
    }
  }
  let size=0,missing=0,added=0,edge=0,visible=0;
  for(let i=0;i<n;i++){
    if(result[i]!==255){result[i]=0;missing+=mask[i]>0;continue}
    size++;
    if(mask[i])continue;
    added++;
    for(const d of steps){
      const j=i+d*2;
      if(j<0||j>=n||result[j]===255||Math.abs(j%320-i%320)>2)continue;
      const p=i*4,k=j*4;
      visible+=Math.abs(rgb[p]-rgb[k])+Math.abs(rgb[p+1]-rgb[k+1])+Math.abs(rgb[p+2]-rgb[k+2])>(plain?6:32);
      edge++;
    }
  }
  // If the enlarged shape also swallows the background, or the new
  // contour is unsupported by pixels, return control to full framing.
  if(size>n*.84||added<total*.018||missing>total*.06||(!plain&&added>total*.48)||
     !edge||visible<edge*(plain ? .07 : .25))return null;
  return result;
}

// A padded view can include a hand or background strip at the rim.
// On a retry only, estimate the main material from opponent colours.
// Remove parts that run out to the background, never enclosed prints.
function coherentCut(mask,rgb){
  if(!mask)return null;
  const n=mask.length,hist=[0,1,2].map(()=>new Uint32Array(511));
  let area=0;
  for(let i=0;i<n;i++)if(mask[i]){
    area++;
    for(let k=0;k<3;k++)hist[k][255+rgb[4*i+k]-rgb[4*i+(k+1)%3]]++;
  }
  const bounds=hist.map(row=>{
    const quant=p=>{
      let count=p*area;
      for(let j=0;j<511;j++)if((count-=row[j])<=0)return j-255;
    };
    const mid=quant(.5),radius=Math.max(16,2*(quant(.75)-quant(.25)));
    return [mid,radius];
  });
  // A saturated object against a matching backdrop offers no reliable
  // colour boundary. Clipping it by hue would remove contrasting parts.
  if(bounds.some(([mid])=>Math.abs(mid)>65)||bounds.every(([,r])=>r>42))return null;
  const result=new Uint8Array(n),q=new Int32Array(n);
  for(let i=0;i<n;i++)if(mask[i]){
    for(let k=0;k<3;k++){
      const [mid,radius]=bounds[k];
      if(Math.abs(rgb[4*i+k]-rgb[4*i+(k+1)%3]-mid)>radius){result[i]=1;break}
    }
  }
  // Retain the dominant connected core, then put internal accents back.
  let best=0,start=-1,runnerUp=0;
  function walk(i,from,to){
    let end=1;
    q[0]=i;result[i]=to;
    for(let j=0;j<end;j++){
      const p=q[j];
      for(const d of [-320,-1,1,320]){
        const t=p+d;
        if(!mask[t]||result[t]!==from||Math.abs(t%320-p%320)>1)continue;
        q[end++]=t;result[t]=to;
      }
    }
    return end;
  }
  for(let i=0;i<n;i++)if(mask[i]&&!result[i]){
    const size=walk(i,0,2);
    if(size>best){runnerUp=best;start=i;best=size}
    else runnerUp=Math.max(runnerUp,size);
  }
  if(best<area*.72||runnerUp>area*.035)return null;
  walk(start,2,255);
  for(let i=0;i<n;i++)if(mask[i]&&result[i]!==255)result[i]=1;
  let removed=0;
  for(let i=0;i<n;i++)if(result[i]===1&&(!mask[i-1]||!mask[i+1]||!mask[i+320]||!mask[i-320]||i%320===0||i%320===319)){
    removed+=walk(i,1,0);
  }
  if(removed<area*.012||removed>area*.19)return null;
  // Remove one-pixel colour fringes only at the newly trimmed boundary.
  // A real supported tip, wire or strap elsewhere stays untouched.
  for(let pass=0;pass<2;pass++){
    let end=0;
    for(let i=640;i<n-640;i++)if(result[i]&&i%320>1&&i%320<318){
      let count=0,cut=0;
      for(let y=-2;y<=2;y++)for(let x=-2;x<=2;x++){
        const j=i+y*320+x;
        if(result[j])count++;
        else if(mask[j])cut++;
      }
      if(count<=10&&cut>=3)q[end++]=i;
    }
    for(let j=0;j<end;j++)result[q[j]]=0;
  }
  // A severed fringe cannot become a new detached speck.
  best=0;
  for(let i=0;i<n;i++)if(result[i])result[i]=1;
  for(let i=0;i<n;i++)if(result[i]===1){
    const size=walk(i,1,2);
    if(size>best){start=i;best=size}
  }
  if(best<area*.80)return null;
  walk(start,2,255);
  for(let i=0;i<n;i++)if(result[i]===2)result[i]=0;
  return result;
}

// On crowded shelves a reflected view may absorb the adjacent item and
// its stand. Only keep a centred, closed primary silhouette if BOTH other
// views support its interior and their extra area is mostly peripheral.
function centralCut(a,b,c,rgb){
  const n=a.length,mask=new Uint8Array(n),q=new Int32Array(n);
  const mid=160*320+160;
  if(a[mid]<.85)return null;
  q[0]=mid;mask[mid]=255;
  let end=1,lost=0,edge=0,weak=0,border=0;
  for(let k=0;k<end;k++){
    const i=q[k],x=i%320,y=i/320|0;
    lost+=Math.min(b[i],c[i])<.14;
    if(!x||x===319||!y||y===319)border++;
    for(const d of [1,-1,320,-320]){
      const j=i+d;
      if(j<0||j>=n||Math.abs(j%320-x)>1||mask[j])continue;
      if(a[j]>.46){mask[j]=255;q[end++]=j;continue}
      if(x<4||x>315||y<4||y>315)continue;
      const u=4*i-16*d,v=4*i+16*d;
      weak+=Math.abs(rgb[u]-rgb[v])+Math.abs(rgb[u+1]-rgb[v+1])+Math.abs(rgb[u+2]-rgb[v+2])<54;
      edge++;
    }
  }
  if(end<n*.12||end>n*.8||border>36||lost>end*.017||!edge||weak>edge*.26)return null;
  let outside=0,central=0,other=0;
  for(let i=0;i<n;i++)if(!mask[i]&&Math.max(b[i],c[i])>.5){
    const x=i%320,y=i/320|0;
    outside++;other+=a[i]>.65;
    central+=x>=64&&x<256&&y>=64&&y<256;
  }
  return other<end*.035&&outside<end*.34&&central<outside*.24?mask:null;
}

// If a tight, off-centre cutout has an equally sharp neighbour on its
// open side, keep the composition. Compare both margins to avoid treating
// uniform background grain as a companion.
function busyMargin(mask,p){
  let l=320,r=0;
  for(let i=0;i<mask.length;i++)if(mask[i]){
    l=Math.min(l,i%320);r=Math.max(r,i%320);
  }
  if(r-l>160||l<32||r>287||Math.max(l,319-r)<96)return false;
  const light=i=>(p[i*4]+p[i*4+1]*2+p[i*4+2])>>2;
  function density(a,b){
    let hits=0;
    for(let x=a;x<b;x++)for(let y=40;y<280;y++){
      const i=y*320+x;
      hits+=Math.max(Math.abs(light(i)-light(i+1)),Math.abs(light(i)-light(i+320)))>25;
    }
    return hits/((b-a)*240);
  }
  const left=density(0,l-3),right=density(r+3,319);
  return l>319-r?left>Math.max(.055,2*right):right>Math.max(.055,2*left);
}

async function segment(bitmap){
  const net=await ready,s=320,n=s*s;
  const c=new OffscreenCanvas(s,s).getContext('2d',{willReadFrequently:true});
  c.imageSmoothingQuality='high';
  const input=new Float32Array(3*n);
  let rgb;
  async function run(pad,width=s,height=s,invert=false){
    const px0=(s-width)/2,py0=(s-height)/2;
    c.fillStyle=pad?'#aaa':'white';c.fillRect(0,0,s,s);
    c.setTransform(pad?-1:1,0,0,invert?-1:1,pad?s:0,invert?s:0);
    c.drawImage(bitmap,px0,py0,width,height);
    const px=c.getImageData(0,0,s,s).data;
    if(!pad&&!invert)rgb=px;
    for(let i=0;i<n;i++){
      input[i]=(px[4*i]/255-.485)/.229;
      input[n+i]=(px[4*i+1]/255-.456)/.224;
      input[2*n+i]=(px[4*i+2]/255-.406)/.225;
    }
    const score=await net('cut',input,s,s);
    if(!pad&&!invert)return score;
    const result=new Float32Array(n);
    for(let y=0;y<s;y++)for(let x=0;x<s;x++){
      const sx=Math.floor(px0+(x+.5)*width/s),sy=Math.floor(py0+(y+.5)*height/s);
      result[y*s+x]=score[(invert?s-1-sy:sy)*s+(pad?s-1-sx:sx)];
    }
    return result;
  }
  // The first view covers the frame. The second mirrors and letterboxes it
  // so that a long object does not have to survive two identical distortions.
  const ratio=bitmap.width/bitmap.height;
  const width=Math.round(292*rangeRatio(ratio)),height=Math.round(292*rangeRatio(1/ratio));
  function rangeRatio(x){return Math.min(1,Math.max(.52,x))}
  const a=await run(false);
  if(!evidence(a)){
    // With a weak initial proposal, retry from the opposite orientation.
    // Require two strong matching views before admitting thinner parts
    // supported by all three. Blank and saturated predictions stop here.
    let core=0;
    for(const p of a)core+=p>.85;
    if(core<n*.014||core>n*.80)return null;
    const x=await run(false,s,s,true);
    if(!evidence(x))return null;
    const y=await run(true,s,s,true);
    if(!evidence(y)||agreement(x,y)<.85)return null;
    for(let i=0;i<n;i++)if(Math.min(a[i],x[i],y[i])>.005){
      x[i]=Math.max(x[i],.28);y[i]=Math.max(y[i],.28);
    }
    return subjectRegions(x,y,rgb);
  }
  const b=await run(true,width,height);
  const valid=evidence(b);
  if(valid&&agreement(a,b)>=.76){
    const cut=subjectRegions(a,b,rgb);
    if(cut)return busyMargin(cut,rgb)?null:cut;
    if(agreement(a,b)<.84)return null;
    // When weak extensions caused a full-frame fallback, use a reflection
    // without padding. Do not reconsider conflicting or diffuse proposals.
    const plain=await run(true);
    if(!evidence(plain))return null;
    if(agreement(a,plain)<.91)return centralCut(a,b,plain,rgb);
    return coherentCut(subjectRegions(a,plain,rgb),rgb);
  }
  // If padding pulled in background or dropped a component, arbitrate
  // with an unpadded reflection. With no consensus retain the full photo.
  const third=await run(true);
  if(!evidence(third))return null;
  const ab=valid?agreement(a,b):0,ac=agreement(a,third),bc=valid?agreement(b,third):0;
  if(ab>=ac&&ab>=bc)return subjectRegions(a,b,rgb);
  return subjectRegions(ac>=bc?a:b,third,rgb,valid?(ac>=bc?b:a):null);
}
