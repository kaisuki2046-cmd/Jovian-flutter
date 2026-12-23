// Shared cleanup for previously unseen objects. Work at the network's
// native scale, then re-ink continuous paths on a high resolution sheet.
'use strict';
(() => {
  const range=(v,lo,hi)=>Math.min(hi,Math.max(lo,v));
  function bin(arr,fn){const dst=self.take(Uint8Array,arr.length);for(let i=0;i<arr.length;i++)dst[i]=fn(arr[i],i);return dst;}
  function blur(data,w,h,rounds=1) {
    const src=self.take(Float32Array,data.length);src.set(data);
    const tmp=self.take(Float32Array,src.length);
    self.blurPlane(src.byteOffset,tmp.byteOffset,w,h,rounds);
    return src;
  }
  // Build closed even-odd paths. Sample by perimeter distance and join
  // successive midpoints; large paint areas can use a much looser pen.
  function contours(mask,w,h,step,minArea,project=(x,y)=>[x,y]) {
    const edges=new Map(), stride=w+1;
    function edge(p,q){
      if(!edges.has(p))edges.set(p,[]);
      edges.get(p).push(q);
    }
    for(let y=0;y<h;y++)for(let x=0;x<w;x++) {
      const i=y*w+x;
      if(!mask[i])continue;
      const p=i+y;
      if(!y||!mask[i-w])edge(p,p+1);
      if(x===w-1||!mask[i+1])edge(p+1,p+stride+1);
      if(y===h-1||!mask[i+w])edge(p+stride+1,p+stride);
      if(!x||!mask[i-1])edge(p+stride,p);
    }
    const result=new Path2D();
    for(const [first,options] of edges) while(options.length) {
      const xs=[],ys=[];
      let a=first,area=0;
      do {
        const x=a%stride,y=Math.floor(a/stride),b=edges.get(a).pop();
        xs.push(x);ys.push(y);
        area+=x*Math.floor(b/stride)-y*(b%stride);
        a=b;
      }while(a!==first);
      if(Math.abs(area)<minArea*2) continue;
      const n=xs.length, count=Math.max(6,Math.round(n/step));
      const pts=[], radius=Math.min(Math.floor(step*.46),Math.floor(n/9));
      for(let i=0;i<count;i++) {
        const p=Math.floor(i*n/count);
        let x=0,y=0;
        for(let k=-radius;k<=radius;k++){
          const j=(p+k+n)%n;
          x+=xs[j];y+=ys[j];
        }
        pts.push(project(x/(2*radius+1),y/(2*radius+1)));
      }
      for(let i=0;i<=count;i++) {
        const a=pts[i%count],b=pts[(i+1)%count];
        const x=(a[0]+b[0])/2,y=(a[1]+b[1])/2;
        if(!i)result.moveTo(x,y);else result.quadraticCurveTo(a[0],a[1],x,y);
      }
      result.closePath();
    }
    return result;
  }
  async function sheet(width,height,draw) {
    const canvas=new OffscreenCanvas(width,height);
    try{
      const ctx=canvas.getContext('2d');
      ctx.fillStyle='#fff';ctx.fillRect(0,0,width,height);
      ctx.lineJoin='round';ctx.lineCap='round';
      draw(ctx);
      return new Uint8Array(await (await canvas.convertToBlob({type:'image/png'})).arrayBuffer());
    }finally{canvas.width=1;}
  }

  const inkColor='#201e21';
  // Four-connected runs of one nonzero value, for masks or paint labels.
  function regions(binary,w,h,callback) {
    const seen=self.take(Uint8Array,binary.length), queue=self.take(Int32Array,binary.length);
    for(let i=0;i<binary.length;i++){
      if(seen[i]||!binary[i])continue;
      let count=1,edge=false;
      seen[i]=1;queue[0]=i;
      for(let j=0;j<count;j++){
        const p=queue[j],x=p%w;
        if(!x||x===w-1||p<w||p>=w*(h-1))edge=true;
        for(const d of [-1,1,-w,w]){
          const q=p+d;
          if(binary[q]===binary[p]&&!seen[q]&&Math.abs(x-q%w)<2){seen[q]=1;queue[count++]=q;}
        }
      }
      callback(queue.subarray(0,count),edge);
    }
  }
  // Refine only the uncertain rim. Vote using nearby pixels of the same
  // colour on each side of the outline. Leave thin isolated strokes intact.
  function cleanMask({w,h,source,fills,scene}) {
    const mask=self.take(Uint8Array,w*h);
    let total=0;
    for(let i=0;i<mask.length;i++)total+=mask[i]=+(fills[4*i+3]>127);
    if(scene)return mask;
    const soft=blur(mask,w,h,5),before=mask.slice();
    for(let i=4*w;i<mask.length-4*w;i++){
      if(soft[i]<.06||soft[i]>.94||source[4*i+3]<32)continue;
      let inside=0,outside=0;
      const j=4*i;
      for(let y=-4;y<=4;y+=2)for(let x=-4;x<=4;x+=2){
        const k=i+y*w+x,t=k*4;
        if(source[t+3]<32)continue;
        const d=Math.abs(source[t]-source[j])+Math.abs(source[t+1]-source[j+1])+Math.abs(source[t+2]-source[j+2]);
        const weight=1/(1+d*d/1200);
        if(before[k])inside+=weight;else outside+=weight;
      }
      if(inside>3*outside+2)mask[i]=1;
      // Keep the full accepted contour, including tips and narrow straps.
    }
    restoreGaps(mask,source,w,h);
    // Close pinholes only. Open handles and the gaps between limbs matter.
    regions(bin(mask,v=>1-v),w,h,(part,edge)=>{
      if(edge)return;
      if(part.length<Math.max(10,total*.001)){
        for(const i of part)mask[i]=1;
      }else{
        // If repair has sealed off an existing opening, remove only
        // the added bridge. Keep enclosed holes such as handle centres.
        for(const i of part)for(const d of [-1,1,-w,w]){
          let p=i+d;
          while(mask[p]&&!before[p]){mask[p]=0;p+=d}
        }
      }
    });
    return mask;
  }

  // Revisit the *photograph* between cuts in the segmentation. A chord
  // may cross a missing strip or tip, but also the gap between two arms.
  // Require agreeing material on both banks and all along its span.
  function restoreGaps(mask,rgba,w,h){
    const add=self.take(Uint8Array,mask.length),candidate=self.take(Uint8Array,mask.length);
    const limit=Math.min(23,Math.ceil(Math.max(w,h)*.053));
    function distance(i,j){
      const r=rgba[i*4]-rgba[j*4],g=rgba[i*4+1]-rgba[j*4+1],b=rgba[i*4+2]-rgba[j*4+2];
      return Math.abs(r-g)+Math.abs(g-b)+.65*Math.abs(g);
    }
    for(const d of [1,w,w+1,w-1]){
      for(let i=d;i<mask.length-d;i++){
        if(!mask[i]||!mask[i-d]||mask[i+d])continue;
        const step=d===w?0:d===w-1?-1:1;
        let k=2;
        while(k<=limit&&!mask[i+k*d])k++;
        const j=i+k*d,xx=i%w+step*(k+1);
        if(k>limit||i%w-step<0||i%w-step>=w||xx<0||xx>=w||!mask[j+d]||distance(i-d,j+d)>53)continue;
        const cross=d===1?w:1;
        let surround=0,separated=0;
        for(const sign of [-1,1]){
          const p=i+(k>>1)*d;
          for(let z=1;z<=Math.max(48,limit*2);z+=3){
            const q=p+cross*sign*z;
            if(q<0||q>=mask.length||Math.abs(q%w-p%w)>48||rgba[4*q+3]<224)break;
            if(mask[q])break;
            surround++;
            if(distance(q,p)>48)separated++;
          }
        }
        const clear=separated>0&&separated>=surround*.22;
        let cost=0,worst=0;
        for(let p=i+d;p<j;p+=d){
          if(rgba[4*p+3]<224){worst=255;break}
          const e=Math.min(distance(p,i-d),distance(p,j+d));
          cost+=e;worst=Math.max(worst,e);
        }
        if(worst>48||cost>(k-1)*22)continue;
        // Require independent support for long spans: a continuation
        // parallel to this one, or a second direction across the gap.
        const bit=d===1?1:d===w?2:d===w+1?4:8;
        for(let p=i+d;p<j;p+=d){
          candidate[p]|=bit;
          if(clear)add[p]|=bit;
        }
      }
    }
    // Continue a supported repair a short distance into a narrow notch.
    // Read the original votes only, so growth is bounded and order-free.
    for(let i=w+1;i<mask.length-w-1;i++){
      let a=add[i];
      if(!a&&candidate[i]){
        const cross=candidate[i]&1?w:1;
        for(const dir of [-cross,cross]){
          for(let k=1;k<=limit;k++){
            const j=i+k*dir;
            if(!(candidate[j]&candidate[i])||distance(i,j)>26)break;
            if(add[j]&candidate[i]){a=candidate[i];break}
          }
        }
        if(a){mask[i]=1;continue}
      }
      if(!a)continue;
      const cross=(a&1)?w:(a&2)?1:(a&4)?w-1:w+1;
      if((a&(a-1))||(add[i-cross]&a)||(add[i+cross]&a))mask[i]=1;
    }
  }

  // Fit flat paint to photographed colours. Bin nearby pixels for fast
  // clustering, but draw each swatch from an observed RGB neighbourhood.
  // This keeps neutral paper, bare metal and printed accents independent.
  function pigments({w,h,raw,faces},mask) {
    const n=w*h,y=self.take(Float32Array,n),u=self.take(Float32Array,n),v=self.take(Float32Array,n);
    const histogram=new Uint32Array(256),bins=new Map();
    let total=0;
    for(let i=0;i<n;i++){
      if(!mask[i])continue;
      const r=raw[i*4],g=raw[i*4+1],b=raw[i*4+2];
      y[i]=.285*r+.56*g+.155*b;u[i]=r-g;v[i]=b-g;
      histogram[Math.round(y[i])]++;total++;
      const key=(r>>3)*1024+(g>>3)*32+(b>>3);
      let q=bins.get(key);
      if(!q){q=[0,0,0,0,0];bins.set(key,q)}
      q[0]+=y[i];q[1]+=u[i];q[2]+=v[i];q[3]++;
    }
    const quantile=f=>{
      let left=total*f;
      for(let i=0;i<256;i++)if((left-=histogram[i])<=0)return i;
      return 255;
    };
    const median=quantile(.5);
    const contrast=range(146/Math.max(1,quantile(.96)-quantile(.04)),.9,median>165?1.05:2.4);
    const samples=[...bins.values()];
    if(!samples.length)throw Error('没有可上色的主体');
    for(const p of samples)for(let j=0;j<3;j++)p[j]/=p[3];
    function distance(a,b){
      // Normalise some of the light falloff before fitting. A dark patch
      // of a coloured material should compete with its lit side first.
      const f=.55+68/(42+Math.max(Math.abs(a[1]),Math.abs(a[2])));
      const g=.55+68/(42+Math.max(Math.abs(b[1]),Math.abs(b[2])));
      const l=a[0]-b[0],r=f*a[1]-g*b[1],s=f*a[2]-g*b[2];
      return .58*l*l+1.65*(r*r+s*s)-.7*r*s;
    }
    const centres=[samples.reduce((a,b)=>a[3]>=b[3]?a:b).slice(0,3)];
    // Seed by area and chromatic distance. A small vivid logo deserves a
    // swatch, a single noisy pixel does not.
    while(centres.length<10){
      let next,score=0;
      for(const p of samples){
        let d=Infinity;
        for(const c of centres)d=Math.min(d,distance(p,c));
        const value=d*Math.sqrt(p[3]);
        if(d>22*22&&value>score){score=value;next=p}
      }
      if(!next||score<Math.sqrt(total)*42)break;
      centres.push(next.slice(0,3));
    }
    let sums;
    for(let step=0;step<7;step++){
      sums=centres.map(()=>[0,0,0,0]);
      for(const p of samples){
        let best=Infinity;
        for(let k=0;k<centres.length;k++){
          const d=distance(p,centres[k]);
          if(d<best){best=d;p[4]=k}
        }
        const t=sums[p[4]];
        for(let j=0;j<3;j++)t[j]+=p[j]*p[3];
        t[3]+=p[3];
      }
      for(let k=0;k<centres.length;k++)if(sums[k][3]){
        for(let j=0;j<3;j++)centres[k][j]=sums[k][j]/sums[k][3];
      }
    }
    // A fold changes the amount of light more than the pigment. Merge
    // neighbouring shades into the largest swatch of the same hue. Keep
    // distinct ink, pale paper and differently saturated printed colours.
    const order=centres.map((_,k)=>k).sort((a,b)=>sums[b][3]-sums[a][3]);
    const tones=centres.map(([l,u,v])=>{
      const hi=l-.285*u-.155*v+Math.max(0,u,v);
      const c=Math.max(0,u,v)-Math.min(0,u,v);
      return {l,x:2*u-v,y:-1.732*v,c,s:c/Math.max(1,hi)};
    });
    function related(i,j){
      const a=tones[i],b=tones[j],gap=Math.abs(a.l-b.l);
      const pale=Math.min(a.c,b.c)<21;
      if(pale)return gap<49&&Math.max(a.c,b.c)<(Math.min(a.l,b.l)>125?50:33);
      const dot=a.x*b.x+a.y*b.y;
      const cosine=dot/Math.sqrt((a.x*a.x+a.y*a.y)*(b.x*b.x+b.y*b.y));
      const vivid=Math.min(a.s,b.s)>.7;
      const similar=cosine>(vivid ? .985 : .943);
      const ds=Math.abs(a.s-b.s);
      return similar&&ds<.36&&gap<(cosine>.99&&ds<.18?112:92);
    }
    const bases=[],to=[];
    for(const k of order){
      const base=bases.find(i=>related(i,k));
      if(base===undefined){bases.push(k);to[k]=k}
      else{to[k]=base;sums[base][3]+=sums[k][3];sums[k][3]=0}
    }
    for(const p of samples)p[4]=to[p[4]];
    const ids=self.take(Uint8Array,n);
    for(let i=0;i<n;i++)if(mask[i]){
      const j=i*4,key=(raw[j]>>3)*1024+(raw[j+1]>>3)*32+(raw[j+2]>>3);
      ids[i]=bins.get(key)[4];
    }
    const colors=[];
    for(let k=0;k<centres.length;k++){
      if(!sums[k][3])continue;
      // Sample just above the median to avoid the dark side of folds.
      const group=samples.filter(p=>p[4]===k);
      const [l,r,b]=centres[k],rgb=[];
      for(let channel=0;channel<3;channel++){
        histogram.fill(0);
        for(const p of group){
          const green=p[0]-.285*p[1]-.155*p[2];
          histogram[range(Math.round(green+(channel===0?p[1]:channel===2?p[2]:0)),0,255)]+=p[3];
        }
        let remaining=sums[k][3]*.64,value=0;
        while(value<255&&(remaining-=histogram[value])>0)value++;
        rgb.push(value);
      }
      // Lift photographed midtones toward the colour of paint on paper.
      // A constant, already-flat swatch is reproduced exactly.
      if(group.length>1){
        const high=Math.max(...rgb);
        const lift=range((high-50)/95,0,1)*range((high-44)/68,0,1);
        const top=high+(255-high)*lift*(.62+.24*tones[k].s);
        const white=top*(.215-.025*tones[k].s)*lift;
        for(let j=0;j<3;j++)rgb[j]=Math.round(white+(top-white)*rgb[j]/Math.max(high,1));
        // Paper and pale neutrals reflect light. Leave strong printed
        // colours chromatic and never bleach intentionally dark ink.
        const sat=tones[k].s;
        const pale=range((l-94)/75,0,1)*range((.48-sat)/.39,0,1)*(sat>.20&&sat<.32 ? .25 : 1);
        for(let j=0;j<3;j++)rgb[j]=Math.round(rgb[j]+(255-rgb[j])*.83*pale);
        if(!faces?.length&&l>150&&sat>.42&&sat<.65){
          for(let j=0;j<3;j++)rgb[j]=Math.max(0,Math.round(rgb[j]-(255-rgb[j])*.24));
        }
        if(!faces?.length&&sat>.75&&l>72){
          const hi=Math.max(...rgb);
          for(let j=0;j<3;j++)rgb[j]=Math.round(rgb[j]+(255-rgb[j])*(.08+.28*rgb[j]/hi));
        }
      }
      colors.push([l,r,b,k,'rgb('+rgb.join(',')+')']);
    }
    colors.sort((a,b)=>sums[b[3]][3]-sums[a[3]][3]);
    return {colors,ids,total,y,u,v,contrast,median,tones};
  }

  // Give every pixel one winning paint. Independent thresholds leave
  // holes where three shades meet, letting the base colour leak through.
  function surfaces({w,h,scene,faces},mask,alpha,{ids,colors,total,tones}) {
    const n=w*h,detail=scene||faces?.length;
    const field=self.take(Float32Array,n),tmp=self.take(Float32Array,n);
    const best=self.take(Float32Array,n),labels=self.take(Uint8Array,n);
    for(const [,,,id] of colors){
      for(let i=0;i<n;i++)field[i]=+(mask[i]&&ids[i]===id);
      self.blurPlane(field.byteOffset,tmp.byteOffset,w,h,detail?9:16);
      for(let i=0;i<n;i++)if(alpha[i]>.04&&field[i]>best[i]){
        best[i]=field[i];labels[i]=id+1;
      }
    }
    // A darker fold may be more saturated, or slightly shifted in hue.
    // Let it inherit paint from a larger touching surface, never a remote
    // swatch. Keep separate strongly contrasting prints and dark details.
    const size=new Int32Array(tones.length+1);
    for(const label of labels)size[label]++;
    const contact=new Int32Array(size.length),neighbours=[-1,1,-w,w];
    const result=self.take(Uint8Array,n);
    regions(labels,w,h,part=>{
      const from=labels[part[0]],a=tones[from-1];
      let border=0,to=from,score=0;
      if(part.length<total*(detail ? .052 : .37)){
        contact.fill(0);
        for(const i of part)for(const step of neighbours){
          const k=labels[i+step];
          if(k&&k!==from){contact[k]++;border++}
        }
        for(let k=1;k<size.length;k++){
          // Strictly increasing support avoids two neighbours trading colours.
          if(!contact[k]||size[k]<=size[from])continue;
          const b=tones[k-1],gap=Math.abs(a.l-b.l);
          const cos=(a.x*b.x+a.y*b.y)/Math.max(1,Math.hypot(a.x,a.y)*Math.hypot(b.x,b.y));
          const ds=Math.abs(a.s-b.s),minor=part.length<size[k]*.28;
          const pale=Math.min(a.s,b.s)<.18||Math.min(a.c,b.c)<22;
          const neutral=Math.max(a.c,b.c)<25&&Math.max(a.s,b.s)<.19;
          const reflection=minor&&a.l>b.l&&a.s<.42&&b.s<.2;
          const gray=neutral&&gap<(Math.min(a.l,b.l)>103?94:54);
          // Similar brightness plus a jump in saturation is often a
          // different printed colour. Keep it even if the hues coincide.
          const fold=minor&&size[k]>size[from]*2&&cos>.99&&gap>50;
          const shade=cos>.976&&gap<128&&(ds<.34||fold);
          const edgeTint=cos>.913&&gap<56&&ds<.3&&part.length<total*.038;
          const close=pale ? gray||(reflection&&gap<54) : shade||edgeTint;
          // Dark cores and fine coloured patterns on pale material need
          // their own ink even when they share part of the base hue.
          if((a.l<48&&b.l>a.l+25)||(pale&&a.s>b.s+.12&&a.l<b.l))continue;
          const share=contact[k]/border;
          if(close&&share>.17&&size[k]>part.length*1.6&&share>score){
            to=k;score=share;
          }
        }
      }
      for(const i of part)result[i]=to;
    });
    return result;
  }

  // Topology-preserving thinning makes a thick prediction a single pen
  // stroke. It also prevents textured regions from turning into black blobs.
  function centreline(data,w) {
    const offsets=[-w,-w+1,1,w+1,w,w-1,-1,-w-1],remove=[];
    const candidates=[];
    for(let i=w+1;i<data.length-w-1;i++)if(data[i])candidates.push(i);
    for(let pass=0;pass<12;pass++){
      let changed=false;
      for(let side=0;side<2;side++){
        remove.length=0;
        for(const i of candidates){
          if(!data[i])continue;
          let count=0,transitions=0,last=data[i-w-1];
          for(const d of offsets){
            const cur=data[i+d];count+=cur;transitions+=cur>last?1:0;last=cur;
          }
          if(count<2||count>6||transitions!==1)continue;
          const N=data[i-w],E=data[i+1],S=data[i+w],W=data[i-1];
          if(side ? N*E*W||N*S*W : N*E*S||E*S*W)continue;
          remove.push(i);
        }
        if(remove.length)changed=true;
        for(const i of remove)data[i]=0;
      }
      if(!changed)break;
    }
    return data;
  }
  // Trace connected paths, following the most parallel exit at a
  // junction. Short branches in dense areas are usually texture.
  function eachStroke(binary,w,visit){
    const size=binary.length,dirs=[1,w+1,w,w-1,-1,-w-1,-w,1-w];
    const done=self.take(Uint8Array,size);
    function walk(start,dir) {
      let p=start,angle=dir;
      const path=[p];
      while(angle>=0) {
        done[p]|=1<<angle;
        p+=dirs[angle];
        done[p]|=1<<((angle+4)%8);path.push(p);
        const prev=angle;angle=-1;
        for(const turn of [0,1,-1,2,-2]){
          const next=(prev+turn+8)%8;
          if(!binary[p+dirs[next]] || done[p]&(1<<next))continue;
          if(next%2 && (binary[p+dirs[(next+1)%8]]||binary[p+dirs[(next+7)%8]]))continue;
          angle=next;break;
        }
      }
      visit(path);
    }
    for(let round=0;round<2;round++)for(let i=0;i<size;i++){
      if(!binary[i])continue;
      let count=0,dir=-1;
      for(let d=0;d<8;d++){
        if(!binary[i+dirs[d]]||done[i]&(1<<d))continue;
        if(d%2 && (binary[i+dirs[(d+1)%8]]||binary[i+dirs[(d+7)%8]]))continue;
        count++;dir=d;
      }
      if(dir>=0&&(round||count===1))walk(i,dir);
    }
  }

  function structure({w,h,lines,scene,faces,source},matte,{y,u,v,contrast,median,muted},surface) {
    const size=w*h;
    const sm=blur(y,w,h,2),a=blur(u,w,h,3),b=blur(v,w,h,3);
    const prior=self.take(Float32Array,size);
    for(let i=0;i<size;i++)prior[i]=range((.82-lines[i])*1.55,0,1);
    const neighbourhood=blur(prior,w,h,8);
    const strong=self.take(Uint8Array,size),ridges=self.take(Uint8Array,size),mag=self.take(Float32Array,size);
    const direction=self.take(Int32Array,size);
    // Non-maximum suppression only supplies evidence where the photograph
    // has a sustained edge which the learned line map missed.
    for(let i=3*w;i<size-3*w;i++){
      if(matte[i]<.972)continue;
      const grad=(arr,d)=>arr[i+d]-arr[i-d];
      const x=grad(sm,1),z=grad(sm,w);
      const light=x*x+z*z;
      mag[i]=Math.sqrt(light*contrast+.33*(grad(a,1)**2+grad(a,w)**2+grad(b,1)**2+grad(b,w)**2));
      direction[i]=Math.abs(x)>2.4*Math.abs(z)?1:Math.abs(z)>2.4*Math.abs(x)?w:x*z>0?w+1:w-1;
      if(prior[i]>.42+neighbourhood[i]*.14)strong[i]=1;
    }
    for(let i=3*w;i<size-3*w;i++){
      const d=direction[i];
      if(mag[i]>12 && mag[i]>mag[i-d]&&mag[i]>=mag[i+d]&&neighbourhood[i]<.085)
        ridges[i]=1;
    }
    // On near-monochrome surfaces the shape may be carried entirely by
    // faint ink. Find narrow light/dark ridges between similar neighbours
    // rather than drawing both sides of a broad lighting gradient.
    const fills=new Uint32Array(256);
    let pixels=0,flat=0,paper=0,outside=0;
    for(let i=0;i<size;i++)if(matte[i]>.97){
      pixels++;fills[surface[i]]++;
      // Don't amplify every ridge in a textured background.
      flat+=mag[i]<3.5&&Math.max(Math.abs(a[i]),Math.abs(b[i]))<32&&
        (median<32?sm[i]<32:sm[i]>176);
    }else if(source&&matte[i]<.02&&source[4*i+3]>240){
      // Only preserve pale interior reflections against a light surround.
      // Fur and fabric on a busy backdrop must not gain texture strokes.
      const j=4*i,r=source[j],g=source[j+1],b=source[j+2];
      outside++;
      paper+=g>165&&Math.max(r,g,b)-Math.min(r,g,b)<40;
    }
    const sparse=Math.max(...fills)>.86*pixels;
    const relief=scene?flat>pixels*.36:flat>pixels*.2&&
      (median<18||median<186&&paper>outside*.75);
    if(relief){
      const steps=[4,4*w,3*w+3,3*w-3];
      for(let i=5*w;i<size-5*w;i++){
        if(matte[i]<.99||neighbourhood[i]>.10||Math.max(Math.abs(a[i]),Math.abs(b[i]))>40)continue;
        if(sm[i]<156&&median>=32)continue;
        for(const d of steps){
          if(matte[i-d]<.98||matte[i+d]<.98)continue;
          const l=sm[i]-sm[i-d],r=sm[i]-sm[i+d];
          if(l*r>0&&Math.min(Math.abs(l),Math.abs(r))>5){strong[i]=1;break}
        }
      }
    }
    const line=centreline(strong,w);
    // Connect diagonal ridges for component filtering.
    function chains(binary,min,extra) {
      const seen=self.take(Uint8Array,size);
      for(let i=0;i<size;i++){
        if(seen[i]||!binary[i])continue;
        let l=w,r=0,t=h,d=0,peak=0;
        const q=[i];seen[i]=1;
        for(let j=0;j<q.length;j++){
          const p=q[j],x=p%w,y=Math.floor(p/w);
          l=Math.min(l,x);t=Math.min(t,y);r=Math.max(r,x);d=Math.max(d,y);
          peak=Math.max(peak,mag[p]);
          for(const e of [-w-1,-w,-w+1,-1,1,w-1,w,w+1]){
            if(binary[p+e]&&!seen[p+e]){seen[p+e]=1;q.push(p+e);}
          }
        }
        const span=Math.hypot(r-l,d-t);
        if(span<min || extra&&(peak<22||q.length>span*2.3))for(const p of q)binary[p]=0;
      }
    }
    chains(line,9,false);chains(ridges,26,true);
    const strokes=[];
    function trace(binary,extra){
      eachStroke(binary,w,path=>{
        const start=path[0];
        if(path.length<(extra?24:6))return;
        const density=path.reduce((s,j)=>s+neighbourhood[j],0)/path.length;
        if(!extra&&path.length<7+23*density)return;
        // Sample the length of each stroke across the fill. A crease
        // grazing a printed patch at one end is not a material boundary.
        if(!faces?.length&&!sparse){
          let samples=0,hits=0,strength=0,neutral=0;
          for(let j=2;j<path.length-2;j+=3){
            const i=path[j],p=path[j-2],q=path[j+2];
            const dx=q%w-p%w,dy=(q/w|0)-(p/w|0);
            const step=4/Math.max(1,Math.hypot(dx,dy));
            const normal=Math.round(dx*step)*w-Math.round(dy*step);
            const left=surface[i-normal],right=surface[i+normal];
            hits+=!!left&&!!right&&left!==right;
            if(relief&&sm[i]>156&&Math.max(Math.abs(a[i]),Math.abs(b[i]))<40)neutral++;
            strength+=mag[i];samples++;
          }
          const length=path.length;
          const end=path[length-1],span=Math.hypot(start%w-end%w,(start/w|0)-(end/w|0));
          const loop=span<5&&length>=24;
          // Two overlapping parts can share one paint. Keep the arc
          // that separates them, but not parallel glints on a fold.
          const arc=length>=58&&span>length*.54&&span<length*.88;
          const faint=neutral>samples*.5;
          if(hits<samples*(length>70 ? .2 : .38)&&!loop&&!faint){
            const seam=muted&&!extra&&length>24&&span>length*.58&&surface[path[length>>1]]>1&&hits<samples*.15;
            if(!seam&&((extra&&!arc)||length<(scene?24:55)||span<length*.5||
               strength<samples*(scene?4:14)))return;
          }else if(extra&&length<36)return;
        }
        const points=[];
        const stride=extra?4:path.length>22?3:2;
        for(let j=0;j<path.length;j+=stride) {
          let x=0,y=0;
          const rad=Math.min(j,2,path.length-1-j);
          for(let k=-rad;k<=rad;k++){
            const idx=path[j+k];x+=idx%w;y+=Math.floor(idx/w);
          }
          points.push([x/(rad*2+1)+.5,y/(rad*2+1)+.5]);
        }
        const end=path.at(-1);
        points.push([end%w+.5,Math.floor(end/w)+.5]);
        strokes.push({points,width:extra?1.69:range(2.79-density*.96,1.78,2.6)});
      });
    }
    trace(ridges,true);trace(line,false);
    return strokes;
  }

  // Restore printed details over the broad fills. Require local contrast
  // against the surround so that shiny folds are not painted as white ink.
  function accents({w,h,print},alpha,{total,y,u,v,colors,ids,median},project) {
    const white=self.take(Uint8Array,y.length);
    const cutoff=Math.max(149,median+20),shapes=[];
    for(let i=0;i<y.length;i++) {
      if(alpha[i]<.985)continue;
      const chroma=Math.max(0,u[i],v[i])-Math.min(0,u[i],v[i]);
      if(y[i]>cutoff&&chroma<96)white[i]=1;
    }
    regions(white,w,h,part=>{
      if(part.length<Math.max(12,total*.00017)||part.length>total*.014)return;
      let left=w,right=0,top=h,bottom=0,sum=0,count=0;
      const votes=[];
      for(const i of part){
        const x=i%w,row=i/w|0;
        left=Math.min(left,x);right=Math.max(right,x);top=Math.min(top,row);bottom=Math.max(bottom,row);
        for(const j of [i-3,i+3,i-3*w,i+3*w]){
          if(!alpha[j]||white[j])continue;
          sum+=y[i]-y[j];count++;
          votes[ids[j]]=(votes[ids[j]]||0)+1;
        }
      }
      const width=right-left+1,height=bottom-top+1;
      if(!count||sum<count*58||part.length<width*height*.18)return;
      const base=colors.find(c=>votes[c[3]]>count*.42);
      if(part.length<total*.0007&&(!base||base[0]>142))return;
      const z=print?3:1,W=width*z,H=height*z;
      const tile=new Uint8Array(W*H);
      for(const i of part){
        const p=((i/w|0)-top)*z*W+(i%w-left)*z;
        for(let dy=0;dy<z;dy++)for(let dx=0;dx<z;dx++){
          const j=4*(((i/w|0)*z+dy)*w*z+(i%w)*z+dx);
          if(!print||.3*print[j]+.6*print[j+1]+.1*print[j+2]>cutoff-10)tile[p+dy*W+dx]=1;
        }
      }
      const shape=contours(tile,W,H,3.2,4,(x,y)=>project(x/z+left,y/z+top));
      shapes.push({shape,under:base?.[4]});
    });
    return shapes;
  }

  // Recover isolated dark features from the photo after colour reduction.
  // Keep the highlight only if surrounded by dark pixels in the source.
  function darkDetails({w,h,scene},alpha,{y,u,v,total,median},project){
    // In a full frame, small dark marks (eyes, buttons, centres) may
    // have lost their own swatch to the added background.
    const cutoff=scene?Math.min(60,median*.42):range(median*.34,18,55);
    if(scene){
      if(median<95)return [];
      // If dark pixels are common, they describe background texture
      // or shadows instead of isolated marks that need restoring.
      let darkPixels=0;
      for(let i=0;i<y.length;i++)if(alpha[i]>.99&&y[i]<cutoff)darkPixels++;
      if(darkPixels>total*.1)return [];
    }
    const low=bin(y,(l,i)=>+(alpha[i]>.99&&l<cutoff&&Math.max(Math.abs(u[i]),Math.abs(v[i]))<(scene?52:28)));
    const dark=self.take(Uint8Array,w*h),glints=[];
    regions(low,w,h,part=>{
      if(part.length<14||part.length>total*(scene ? .032 : .016))return;
      let l=w,r=0,t=h,b=0,sum=0;
      for(const i of part){
        l=Math.min(l,i%w);r=Math.max(r,i%w);t=Math.min(t,Math.floor(i/w));b=Math.max(b,Math.floor(i/w));sum+=y[i];
      }
      const width=r-l+1,height=b-t+1;
      if(part.length<(scene ? .25 : .31)*width*height||sum/part.length>cutoff*.82)return;
      for(const i of part)dark[i]=1;
      if(width<6||height<6||width>height*1.9||height>width*2.15)return;
      let peak=0,pos=0;
      for(let row=t+2;row<b-1;row++)for(let x=l+2;x<r-1;x++){
        const i=row*w+x;
        if(y[i]<=peak)continue;
        let walls=0;
        for(const d of [1,-1,w,-w]){
          for(let k=1;k<Math.min(width,height)*.48;k++)if(low[i+k*d]){walls++;break}
        }
        if(walls>=3){peak=y[i];pos=i}
      }
      if(peak>125)glints.push([pos%w,Math.floor(pos/w),Math.min(1.8,Math.min(width,height)*.11)]);
    });
    return [contours(bin(blur(dark,w,h,2),a=>+(a>.31)),w,h,3.1,10,project),glints];
  }
  // Trace fine printed marks from the photographed object before simplifying
  // them into pen paths. Test for contrast on both sides of a stroke, so
  // broad shadows and single edges cannot turn into solid black patches.
  function printPaths({w,h,print},alpha,surface,tones){
    if(!print)return null;
    alpha=alpha.slice();surface=surface.slice();
    self.resetPaint();
    const near=self.take(Uint8Array,w*h);
    const W=w*3,H=h*3,n=W*H,lum=self.take(Uint8Array,n);
    const marks=self.take(Uint8Array,n),keep=self.take(Uint8Array,n);
    for(let i=0;i<n;i++)lum[i]=(print[i*4]*3+print[i*4+1]*6+print[i*4+2])/10;
    const axes=[1,W,W+1,W-1],tinted=[];
    for(let y=10;y<H-10;y++)for(let x=10;x<W-10;x++){
      const i=y*W+x,l=lum[i];
      const index=(y/3|0)*w+(x/3|0);
      if(l>115||alpha[index]<.97)continue;
      // On a light panel an ink contrasting with the underlying
      // pigment survives even inside dense type, where adjacent strokes
      // obscure the paper on both sides. Reject same-hue shading.
      const id=surface[index],base=tones[id-1];
      // Restore letters inside a swatch only. Colour just beside a seam
      // can be a remnant of the unfitted photo edge, not printed ink.
      if(base&&base.l>132&&base.l>l+39&&surface[index-6]===id&&surface[index+6]===id&&
         surface[index-w*6]===id&&surface[index+w*6]===id){
        const u=print[i*4]-print[i*4+1],v=print[i*4+2]-print[i*4+1];
        const chroma=Math.max(0,u,v)-Math.min(0,u,v);
        if(chroma>Math.max(46,l*.87)&&((2*u-v)*base.x-1.732*v*base.y<=0||base.c<16)){
          marks[i]=1;continue;
        }
      }
      for(const d of axes){
        const side=Math.max(Math.min(lum[i-d*4],lum[i+d*4]),Math.min(lum[i-d*8],lum[i+d*8]));
        if(side>l+60&&side>l*1.56){marks[i]=1;break}
      }
    }
    regions(marks,W,H,part=>{
      if(part.length<30||part.length>n*.003)return;
      let left=W,right=0,top=H,bottom=0;
      for(const i of part){
        const x=i%W,y=i/W|0;
        left=Math.min(left,x);right=Math.max(right,x);top=Math.min(top,y);bottom=Math.max(bottom,y);
      }
      if(right-left>W*.23||bottom-top>H*.23)return;
      // Preserve the pigment of fine print at sampling resolution.
      // A low-resolution threshold fuses the counters in small letters.
      let chromatic=0,r=0,g=0,b=0;
      for(const i of part){
        const x=print[4*i],y=print[4*i+1],z=print[4*i+2];
        r+=x;g+=y;b+=z;
        if(Math.max(x,y,z)-Math.min(x,y,z)>54)chromatic++;
      }
      if(chromatic>part.length*.52){
        if(part.length<70)return;
        const width=right-left+1,height=bottom-top+1;
        // A large solid patch is panel colour, not a glyph.
        if(Math.min(width,height)>15&&part.length>.69*width*height)return;
        const tile=new Uint8Array(width*height);
        for(const i of part)tile[((i/W|0)-top)*width+i%W-left]=1;
        const shape=contours(tile,width,height,2.2,3,(x,y)=>[(x+left)/3,(y+top)/3]);
        const rgb=[r,g,b].map(x=>Math.min(255,Math.round(1.38*x/part.length)));
        tinted.push({shape,color:'rgb('+rgb.join(',')+')'});
      }
      for(const i of part){
        keep[i]=1;
        const pos=(i/(W*3)|0)*w+(i%W/3|0);
        for(let j=-1;j<=1;j++)near.fill(1,pos+j*w-1,pos+j*w+2);
      }
    });
    return {shape:contours(keep,W,H,2.3,4,(x,y)=>[x/3,y/3]),near,tinted};
  }
  // Repair a printed panel when highlights join it to nearby paint.
  // Estimate each side independently by consensus, allowing perspective.
  // Reject fits defined by the silhouette itself or by short isolated runs.
  function panels(labels,w,h,total){
    function fit(points,n){
      if(points.length<n*.32)return;
      let score=0,line;
      for(let k=-24;k<=24;k++){
        const slope=k/100,votes=new Map();
        for(const [x,y] of points){
          const d=Math.round(x-slope*y);
          votes.set(d,(votes.get(d)||0)+1);
        }
        for(const [d] of votes){
          let votesHere=0;
          for(let j=-2;j<=2;j++)votesHere+=votes.get(d+j)||0;
          if(votesHere>score){score=votesHere;line=y=>d+slope*y}
        }
      }
      if(score<n*.29)return;
      const good=points.filter(([x,y])=>Math.abs(x-line(y))<3.5);
      if(good.at(-1)[1]-good[0][1]>.42*n)return line;
    }
    regions(labels.slice(),w,h,part=>{
      if(part.length<total*.058||part.length>total*.61)return;
      const id=labels[part[0]],l=new Int32Array(h).fill(w),r=new Int32Array(h);
      const t=new Int32Array(w).fill(h),b=new Int32Array(w);
      for(const i of part){
        const x=i%w,y=i/w|0;
        l[y]=Math.min(l[y],x);r[y]=Math.max(r[y],x);
        t[x]=Math.min(t[x],y);b[x]=Math.max(b[x],y);
      }
      const x0=Math.min(...l),x1=Math.max(...r),y0=Math.min(...t),y1=Math.max(...b);
      const dx=x1-x0,dy=y1-y0;
      if(Math.min(dx,dy)<38||part.length<dx*dy*.43)return;
      function side(bounds,delta,n){
        const list=[];
        for(let j=0;j<bounds.length;j++){
          const i=delta===1||delta===-1?j*w+bounds[j]:bounds[j]*w+j;
          if(labels[i]===id&&labels[i+delta]&&labels[i+delta]!==id)list.push([bounds[j],j]);
        }
        return fit(list,n);
      }
      const left=side(l,-1,dy),right=side(r,1,dy);
      if(!left||!right)return;
      const top=side(t,-w,dx),bottom=side(b,w,dx);
      if(!top||!bottom)return;
      const mid=(x0+x1)/2;
      if((right(y0)-left(y0))<dx*.45||bottom(mid)-top(mid)<dy*.6)return;
      // Extend the adjacent paints beside the panel. Do not erase a
      // third colour printed on it or bridge a real cutout.
      for(const sign of [-1,1]){
        let outside=0;
        for(let y=y0;y<=y1;y++){
          const x=Math.round(sign===-1?left(y):right(y));
          if(x<1||x>=w-1||y<top(x)-1||y>bottom(x)+1)continue;
          const i=y*w+x;
          let d=1;
          const room=sign===-1?x:w-1-x;
          while(d<Math.min(dx*.38,room)&&labels[i+sign*d]===id)d++;
          const next=labels[i+sign*d];
          if(next&&next!==id)outside=next;
          if(!outside)continue;
          for(let j=1;j<d;j++)labels[i+sign*j]=outside;
          for(let j=0;j<Math.min(dx*.32,w-room)&&labels[i-sign*j]===outside;j++)labels[i-sign*j]=id;
        }
      }
    });
  }

  // Recover coherent markings on light materials. In a pale swatch the
  // same coloured stain can move across several luminance bins. Follow
  // its chroma through the highlights instead of splitting it into dots.
  function markings({scene,faces},mask,surface,{colors,tones,y,u,v}){
    if(scene)return;
    const base=colors.find(c=>tones[c[3]].s<.17&&c[0]>168);
    if(!base)return;
    const bright=base[3]+1;
    for(const [l,r,b,k] of colors){
      const s=tones[k].s;
      if(l<(faces?.length?90:145)||s<.25||s>.72||Math.abs(r-b)<22)continue;
      const amount=Math.hypot(r,b);
      for(let i=0;i<mask.length;i++){
        if(!mask[i]||surface[i]!==bright||y[i]<86)continue;
        const dot=(u[i]*r+v[i]*b)/amount;
        if(dot<Math.max(12,(faces?.length ? .22 : .54)*amount)||
          Math.abs(u[i]*b-v[i]*r)>dot*amount*.64)continue;
        surface[i]=k+1;
      }
    }
  }

  // Remove small islands before fitting paths. Vote by *shared border*,
  // not global frequency, so a hole inherits its surrounding material.
  function consolidate(model,mask,surface,paints){
    const {w,h,faces,scene}=model,{total}=paints;
    const detail=faces?.length||scene;
    const cutoff=Math.max(21,total*(detail ? .00115 : .00265));
    for(let i=0;i<mask.length;i++)if(!mask[i])surface[i]=0;
    markings(model,mask,surface,paints);
    if(!detail&&!paints.muted)panels(surface,w,h,total);
    const next=surface.slice(),votes=new Uint32Array(12);
    regions(surface,w,h,part=>{
      if(part.length>total*.14)return;
      const id=surface[part[0]];
      let rim=0,sum=0,choice=0;
      votes.fill(0);
      for(const p of part)for(const d of [-1,1,w,-w]){
        const k=surface[p+d];
        if(!k)rim++;
        else if(k!==id){votes[k]++;sum++;if(votes[k]>votes[choice])choice=k}
      }
      if(!choice)return;
      const sliver=rim>sum*.47&&part.length<rim*10&&votes[choice]>sum*.69;
      if(part.length<cutoff||sliver)for(const p of part)next[p]=choice;
    });
    // Regularise all labels together, with the outer contour fixed.
    const tmp=self.take(Float32Array,w*h),field=self.take(Float32Array,w*h);
    const best=self.take(Float32Array,w*h);
    for(const [,,,k] of paints.colors){
      for(let i=0;i<mask.length;i++)field[i]=+(next[i]===k+1);
      self.blurPlane(field.byteOffset,tmp.byteOffset,w,h,detail?22:42);
      for(let i=0;i<mask.length;i++)if(mask[i]&&field[i]>best[i]){
        best[i]=field[i];surface[i]=k+1;
      }
    }
  }

  // Each junction has one fixed position. Smooth between junctions, then
  // keep only the bends needed to describe the curve at drawing scale.
  function fair(points,amount){
    const last=points.length-1;
    if(last<4)return points;
    const radius=Math.min(Math.ceil(2.3*amount),last>>2);
    const p=points.map(([x,y],i)=>{
      const n=Math.min(radius,i,last-i);
      for(let k=1;k<=n;k++){
        x+=points[i-k][0]+points[i+k][0];
        y+=points[i-k][1]+points[i+k][1];
      }
      return [x/(2*n+1),y/(2*n+1)];
    });
    const keep=[p[0]];
    function split(a,b){
      const [x,y]=p[a],dx=p[b][0]-x,dy=p[b][1]-y;
      let peak=amount*amount,at=0;
      for(let k=a+1;k<b;k++){
        const u=p[k][0]-x,v=p[k][1]-y;
        const t=range((u*dx+v*dy)/(dx*dx+dy*dy||1),0,1);
        const d=(u-dx*t)**2+(v-dy*t)**2;
        if(d>peak){peak=d;at=k}
      }
      if(at){split(a,at);split(at,b)}else keep.push(p[b]);
    }
    split(0,last);
    return keep;
  }
  // Round corners without shortening a long straight edge. Reversing
  // this list gives the exact same curve for the paint on the other side.
  function traceBends(path,pts){
    for(let j=1;j<pts.length-1;j++){
      const [x,y]=pts[j],[a,b]=pts[j-1],[c,d]=pts[j+1];
      const l=Math.hypot(x-a,y-b)||1,r=Math.hypot(c-x,d-y)||1;
      const dist=Math.min(10,.48*l,.48*r);
      path.lineTo(x+(a-x)*dist/l,y+(b-y)*dist/l);
      path.quadraticCurveTo(x,y,x+(c-x)*dist/r,y+(d-y)*dist/r);
    }
    path.lineTo(...pts.at(-1));
  }

  // Build a single planar drawing, including the paper (label zero).
  // Every shared seam is fitted once and used by BOTH closed paint paths.
  function paintPaths({w,h,scene,faces,lines},labels,paints){
    const stride=w+1,graph=new Map(),edges=[];
    function edge(i,j,a,b){
      if(a===b)return;
      const e={i,j,a,b};
      edges.push(e);
      for(const k of [i,j]){
        if(!graph.has(k))graph.set(k,[]);
        graph.get(k).push(e);
      }
    }
    for(let y=0;y<h;y++)for(let x=0;x<w;x++){
      const i=y*w+x,p=i+y;
      edge(p,p+1,labels[i],y?labels[i-w]:0);
      edge(p+stride,p,labels[i],x?labels[i-1]:0);
      if(x===w-1)edge(p+1,p+1+stride,labels[i],0);
      if(y===h-1)edge(p+1+stride,p+stride,labels[i],0);
    }
    const loops=new Map(),seams=[],near=self.take(Uint8Array,w*h),edgeMap=self.take(Uint8Array,w*h);
    function arc(id,start,end,pts){
      if(!loops.has(id))loops.set(id,new Map());
      const list=loops.get(id);
      if(!list.has(start))list.set(start,[]);
      list.get(start).push({end,pts});
    }
    function walk(e,start){
      const a=e.i===start?e.a:e.b,b=e.i===start?e.b:e.a;
      const outer=!a||!b,pts=[],indices=[];
      let k=start;
      do{
        pts.push([k%stride,k/stride|0]);indices.push(k);
        e.used=true;k=e.i===k?e.j:e.i;
        const fan=graph.get(k);
        if(fan.length!==2)break;
        e=fan[0].used?fan[1]:fan[0];
      }while(!e.used);
      pts.push([k%stride,k/stride|0]);
      const detail=!outer&&paints.focus?.[start-(start/stride|0)];
      const strength=detail ? (detail===2 ? .56 : .89)
        : paints.local&&!outer ? (paints.flat?1.32:.72) : scene||faces?.length?1.08:outer?1.32:1.89;
      const fit=fair(pts,Math.min(strength,.24+pts.length*.036));
      arc(a,start,k,fit);
      arc(b,k,start,fit.slice().reverse());
      // Mark the common boundary for the pen pass. A nearby prediction
      // belongs to the seam, not to a second line running alongside it.
      // Suppress outlining soft tonal patches. Honour a measured seam
      // even between two almost identical paints (e.g. a cap and body).
      let outline=outer;
      if(!outer){
        const left=paints.tones[a-1],right=paints.tones[b-1];
        const gap=Math.abs(left.l-right.l);
        let hits=0;
        for(const p of indices){
          const i=p-(p/stride|0);
          if(Math.min(lines[i],lines[i-2],lines[i+2],lines[i-2*w],lines[i+2*w])<.66)hits++;
        }
        const support=hits/indices.length;
        outline=paints.muted||support>.54||gap>59||(!faces?.length&&
          (Math.min(left.l,right.l)<65||Math.max(left.s,right.s)>.72||
          Math.min(left.s,right.s)<.12&&Math.min(left.l,right.l)<165&&Math.abs(left.s-right.s)>.23));
        if(paints.local&&gap<37&&Math.abs(left.s-right.s)<.23&&support<.54)outline=false;
        if(paints.flat&&support<.44&&gap<68)outline=false;
        if(outline)seams.push({a,b,fit,span:pts.length});
      }
      if(outline){
        const radius=outer?4:3;
        for(const p of indices){
          const x=p%stride,y=p/stride|0;
          edgeMap[y*w+x]=1;
          for(let d=Math.max(0,y-radius);d<=Math.min(h-1,y+radius);d++)
            near.fill(1,d*w+Math.max(0,x-radius),d*w+Math.min(w,x+radius+1));
        }
      }
    }
    for(const [k,fan] of graph)if(fan.length!==2)for(const e of fan)if(!e.used)walk(e,k);
    for(const e of edges)if(!e.used)walk(e,e.i);
    const layers=[],silhouette=new Path2D();
    for(const [id,runs] of loops){
      const path=id?new Path2D():silhouette;
      for(const [start,options] of runs)while(options.length){
        let k=start;
        path.moveTo(k%stride,k/stride|0);
        do{
          const {pts,end}=runs.get(k).pop();
          traceBends(path,pts);k=end;
        }while(k!==start);
        path.closePath();
      }
      if(id)layers.push({shape:path,color:(paints.local?paints.colors[id-1]:paints.colors.find(c=>c[3]===id-1))[4]});
    }
    return {layers,silhouette,seams,near,edgeMap};
  }

  // Find crosswise joins that nearly span the object even if both
  // sides were assigned the same paint. Require a sustained step across
  // independent samples, not an isolated high-contrast crease.
  function crossbars({w,h,scene,faces},mask,{y,u,v}){
    const bars=[];
    if(scene||faces?.length||h<w*1.42)return bars;
    const rows=[];
    for(let row=10;row<h-10;row++){
      let a=0,b=w-1;
      while(a<b&&!mask[row*w+a])a++;
      while(b>a&&!mask[row*w+b])b--;
      rows[row]=[a,b];
    }
    for(let row=25;row<h-25;row++){
      if(row>h*.34&&row<h*.82)continue;
      const [a,b]=rows[row],span=b-a;
      if(span<.28*w)continue;
      for(let s=-4;s<=4;s++){
        const tilt=s*.016,dx=span/22;
        let sum=0,peak=0,votes=0;
        for(let j=2;j<=20;j++){
          const x=Math.round(a+j*dx),i=Math.round(row+(x-(a+b)/2)*tilt)*w+x;
          if(!mask[i-w*4]||!mask[i+w*4])continue;
          const delta=arr=>arr[i-3*w]-arr[i+3*w];
          const change=delta(y);
          const strength=Math.hypot(change,.57*delta(u),.57*delta(v));
          if(strength>14)votes++;
          peak+=Math.min(strength,60);sum+=Math.sign(change);
        }
        if(votes<15||Math.abs(sum)<13||peak<399)continue;
        bars.push({row,score:peak+votes*12,tilt,a,b});
      }
    }
    const result=[];
    for(const {row,tilt,a,b} of bars.sort((a,b)=>b.score-a.score)){
      if(result.length===3)break;
      if(result.some(r=>Math.abs(r.row-row)<22))continue;
      const end=x=>[x,row+(x-(a+b)/2)*tilt];
      result.push({row,points:[end(a),end(b)],width:2.04});
    }
    return result;
  }

  // Extend free ends only along their existing tangent. Connect a
  // missing few pixels to a transverse boundary, not to a parallel edge.
  function meetBoundary(pts,w,h,edge){
    if(pts.length<4)return;
    const n=pts.length-1;
    for(const j of [0,n]){
      const [x,y]=pts[j],[a,b]=pts[j?j-3:3];
      const length=Math.hypot(x-a,y-b);
      if(length<4||edge[(y|0)*w+(x|0)])continue;
      const u=(x-a)/length,v=(y-b)/length;
      for(let t=1;t<=9;t++){
        const X=x+t*u,Y=y+t*v;
        if(X<1||X>=w-1||Y<1||Y>=h-1)break;
        if(!edge[(Y|0)*w+(X|0)])continue;
        const left=(Y+3*u|0)*w+(X-3*v|0),right=(Y-3*u|0)*w+(X+3*v|0);
        if(edge[left]||edge[right])pts[j]=[X+u,Y+v];
        break;
      }
    }
  }

  // Search the unmasked photograph for coherent fine lines. A true
  // filament is lighter or darker than BOTH sides, even across a cutout.
  function filaments({w,h,rim,pad},mask) {
    if(!rim)return [];
    const W=w+pad*2,H=h+pad*2,ridge=new Int16Array(rim.length);
    const candidates=[];
    for(const step of [1,W]){
      const cross=step===1?W:1;
      ridge.fill(0);
      for(let y=5;y<H-5;y++)for(let i=y*W+5;i<(y+1)*W-5;i++){
        const z=rim[i],a=z-rim[i-cross],b=z-rim[i+cross];
        if(a*b<0||!a)continue;
        const sign=a>0?1:-1;
        const side=Math.min(sign*(z-rim[i-cross*2]),sign*(z-rim[i+cross*2]));
        if(side>=4&&sign*(z-rim[i-cross*4])>1&&sign*(z-rim[i+cross*4])>1)
          ridge[i]=sign*side;
      }
      // At each scanline, take at most one local maximum in a narrow
      // cone. A short interruption at the rim does not terminate a path.
      // Visit origins in the direction of travel so the trough of a
      // shallow arc cannot consume the second half before its start.
      for(let i=0;i<ridge.length;i++){
        const start=step===1?(i%H)*W+(i/H|0):i;
        if(Math.abs(ridge[start])<7)continue;
        const sign=Math.sign(ridge[start]),path=[];
        let p=start,slope=0,strength=0,inside=0,deep=0;
        while(p>=0){
          const x=p%W-pad,y=(p/W|0)-pad;
          if(x>=0&&x<w&&y>=0&&y<h&&mask[y*w+x]){
            inside++;
            if(mask[y*w+x-6]&&mask[y*w+x+6]&&mask[(y-6)*w+x]&&mask[(y+6)*w+x])deep++;
          }
          path.push([x,y]);
          strength+=Math.min(37,Math.abs(ridge[p]));
          ridge[p]=0;
          let best=0,q=-1,tilt=0;
          for(let gap=1;gap<=4;gap++){
            const centre=Math.round(slope*gap);
            for(let offset=centre-1;offset<=centre+1;offset++){
              const j=p+step*gap+offset*cross;
              if(!(sign*ridge[j]>0)||Math.abs(offset)>gap)continue;
              const rank=Math.min(24,sign*ridge[j])+18-gap*7-Math.abs(offset-slope*gap)*7;
              if(rank>best){best=rank;q=j;tilt=offset/gap}
            }
            if(best>12)break;
          }
          slope=.68*slope+.32*tilt;p=q;
        }
        const n=path.length;
        if(n<22||inside<9||deep<6||strength<n*8)continue;
        const a=path[0],b=path.at(-1);
        const dx=b[0]-a[0],dy=b[1]-a[1],length=Math.hypot(dx,dy);
        if(n<.55*length||length<29)continue;
        // Fit the centreline as a single quadratic. No painted jitter.
        let sx=0,sy=0,weight=0,loss=0;
        for(const [x,y] of path){
          const t=step===1?(x-a[0])/dx:(y-a[1])/dy,u=1-t,k=2*t*u;
          sx+=k*(x-u*u*a[0]-t*t*b[0]);sy+=k*(y-u*u*a[1]-t*t*b[1]);weight+=k*k;
        }
        const c=[sx/weight,sy/weight];
        if(Math.hypot(2*c[0]-a[0]-b[0],2*c[1]-a[1]-b[1])>.57*length)continue;
        for(const [x,y] of path){
          const t=step===1?(x-a[0])/dx:(y-a[1])/dy,u=1-t;
          loss+=Math.abs(x-u*u*a[0]-2*t*u*c[0]-t*t*b[0])+Math.abs(y-u*u*a[1]-2*t*u*c[1]-t*t*b[1]);
        }
        if(loss/n>1.12)continue;
        candidates.push({a,b,c,sign,out:n-inside,deep,score:Math.round(strength),length:Math.round(length)});
      }
    }
    // A busy backdrop can contain many wires and stripes. Only release
    // a small fan of agreeing strokes with real support across the rim.
    const agree=(a,b)=>a.sign===b.sign&&
      Math.abs((a.b[0]-a.a[0])*(b.b[0]-b.a[0])+(a.b[1]-a.a[1])*(b.b[1]-b.a[1]))>.77*a.length*b.length;
    const crossing=candidates.filter(f=>f.out>=15&&f.deep>=8&&f.score>700);
    const rooted=crossing.filter(f=>crossing.some(g=>g!==f&&agree(f,g)&&
      Math.hypot(g.c[0]-f.c[0],g.c[1]-f.c[1])<112));
    if(!rooted.length)return [];
    const result=[];
    for(const item of candidates.sort((a,b)=>b.score-a.score)){
      if(!rooted.includes(item)){
        if(item.out||item.score<510||item.score<item.length*13||
          !rooted.some(f=>agree(f,item))||!candidates.some(g=>g!==item&&agree(item,g)&&
          Math.hypot(g.c[0]-item.c[0],g.c[1]-item.c[1])<54))continue;
      }
      if(result.some(g=>Math.hypot(item.c[0]-g.c[0],item.c[1]-g.c[1])<9||
        agree(g,item)&&Math.min(Math.hypot(item.a[0]-g.b[0],item.a[1]-g.b[1]),
        Math.hypot(item.b[0]-g.a[0],item.b[1]-g.a[1]))<7))continue;
      result.push(item);
      if(result.length>=9)break;
    }
    return result;
  }

  // A few supported valleys inside a recovered accent carry much more
  // information than the surrounding texture. Reject short and duplicate lines.
  function grooves(part,{w,source,print},fine=false){
    const area=new Set(part),choices=[],best=[];
    const lum=i=>{
      const j=fine&&print?4*((3*(i/w|0)+1)*(3*w)+3*(i%w)+1):4*i;
      const d=fine&&print?print:source;
      return (d[j]+2*d[j+1]+d[j+2])*.25;
    };
    for(let turn=0;turn<12;turn++){
      const a=Math.PI*turn/12,u=Math.cos(a),v=Math.sin(a);
      const shift=d=>Math.round(u*d)+Math.round(v*d)*w;
      const side=d=>Math.round(u*d)*w-Math.round(v*d);
      const p=side(fine?1:2),q=side(fine?2:4);
      for(const i of part){
        if(area.has(i-shift(2)))continue;
        let start=0,sum=0,run;
        for(let k=0;k<60;k++){
          const j=i+shift(k);
          if(!area.has(j))break;
          const response=Math.max(Math.min(lum(j-p),lum(j+p)),Math.min(lum(j-q),lum(j+q)))-lum(j);
          if(response<(fine?1.6:4)){
            if(run)choices.push(run);
            run=null;sum=0;start=k+1;continue;
          }
          sum+=Math.min(41,response);
          const len=k-start+1;
          if(len<(fine?4:8)||sum<len*(fine?5:11)||sum<(fine?32:106))continue;
          const point=t=>[i%w+t*u+.5,(i/w|0)+t*v+.5];
          const inset=fine?0:len*.13;
          run={score:sum,angle:turn,u,v,a:point(start+inset),b:point(k-inset),mid:point((start+k)*.5)};
        }
        if(run)choices.push(run);
      }
    }
    for(const c of choices.sort((a,b)=>b.score-a.score)){
      if(best.some(p=>{
        const x=c.mid[0]-p.mid[0],y=c.mid[1]-p.mid[1];
        const parallel=Math.abs(c.u*p.u+c.v*p.v)>.84;
        return Math.hypot(x,y)<(fine?3:9)||parallel&&Math.abs(x*p.v-y*p.u)<(fine?2.6:8);
      }))continue;
      if(!fine&&best.length&&Math.cos((best[0].angle-c.angle)*Math.PI/6)<.45)continue;
      best.push(c);if(best.length>=(fine?8:2))break;
    }
    return best.map(({a,b})=>[a,b]);
  }
  // A second, local palette for small structures lost in global paint
  // reduction. Use hue relative to the object, not absolute RGB ranges.
  function detailPass(model,mask,surface,paints){
    if(model.scene||model.faces?.length)return;
    const {w,h}=model,{y,u,v,total}=paints;
    const n=w*h,angle=new Uint8Array(n),mag=new Float32Array(n),votes=new Int32Array(72);
    const rad=Math.PI/36;
    for(let i=0;i<n;i++)if(mask[i]){
      const x=u[i]-.5*v[i],z=-.866*v[i];
      mag[i]=Math.sqrt(x*x+z*z);
      angle[i]=(Math.round(Math.atan2(z,x)/rad)+72)%72;
      if(mag[i]>14)votes[angle[i]]++;
    }
    const peak=votes.indexOf(Math.max(...votes));
    const count=votes.reduce((s,a)=>s+a,0);
    const aligned=votes.reduce((s,a,i)=>s+(Math.cos(rad*(peak-i))>.91?a:0),0);
    const shape=(part)=>{
      let l=w,r=0,t=h,b=0;
      for(const i of part){
        l=Math.min(l,i%w);r=Math.max(r,i%w);t=Math.min(t,i/w|0);b=Math.max(b,i/w|0);
      }
      return [l,t,r+1-l,b+1-t];
    };
    const patches=[];
    function delta(i,ref){return Math.sin(rad*ref)*(u[i]-.5*v[i])+Math.cos(rad*ref)*.866*v[i]}

    function path(part,step){
      const [x,y0,dx,dy]=shape(part),tile=new Uint8Array(dx*dy);
      for(const i of part)tile[((i/w|0)-y0)*dx+i%w-x]=1;
      return contours(tile,dx,dy,step,Math.max(5,part.length*.09),(a,b)=>[x+a,y0+b]);
    }
    function swatch(part,vivid,against){
      const rgb=[0,0,0];
      for(const i of part)for(let k=0;k<3;k++)rgb[k]+=model.source[4*i+k]/part.length;
      const light=Math.max(...rgb);
      if(against)for(let k=0;k<3;k++){
        let other=0;
        for(const i of against)other+=model.source[4*i+k]/against.length;
        rgb[k]=range(rgb[k]+.67*(rgb[k]-other),0,255);
      }
      const lo=Math.min(...rgb),hi=Math.max(...rgb);
      const lift=vivid?range(light+102,217,248):range(228+hi*.12,228,251);
      // Retain the hue difference between similarly saturated inks.
      const shade=vivid?lift*.73:range((hi-lo)*1.35,22,89);
      const out=rgb.map(c=>Math.round(lift-shade+shade*(c-lo)/Math.max(1,hi-lo)));
      if(!vivid){
        // Keep subtle, lighter tints distinct from the dominant material.
        const [r,g,b]=rgb;
        const hue=Math.atan2(.866*(g-b),r-(g+b)*.5);
        const a=hue+.85*Math.sin(hue-rad*peak);
        const tones=[0,1,2].map(k=>Math.cos(a-k*2*Math.PI/3));
        const m=Math.max(...tones),span=m-Math.min(...tones);
        for(let k=0;k<3;k++)out[k]=Math.round(lift-Math.max(44,shade)*(m-tones[k])/span);
      }
      return 'rgb('+out.join(',')+')';
    }
    // Preserve small chromatic islands in a mostly single-hue subject.
    // Require support from a cluster, including through light and shade.
    if(count>total*.23&&aligned>.79*count){
      const field=new Uint8Array(n),spots=[];
      for(const sign of [-1,1]){
        for(let i=0;i<n;i++)field[i]=+(mag[i]>16&&sign*delta(i,peak)>Math.max(4.7,mag[i]*.155));
        const smooth=blur(field,w,h,10);
        regions(bin(smooth,(a,i)=>+(mask[i]&&a>.43)),w,h,part=>{
          if(part.length<Math.max(85,total*.0007)||part.length>total*.023)return;
          const [x,y0,dx,dy]=shape(part);
          if(Math.min(dx,dy)<8||Math.max(dx,dy)>94||part.length<dx*dy*.32)return;
          let strong=0,border=0,light=0,chroma=0;
          for(const i of part){
            strong+=sign*delta(i,peak)>Math.max(7.2,mag[i]*.21);
            light+=y[i];chroma+=mag[i];
            if(!mask[i-w]||!mask[i+w]||!mask[i-1]||!mask[i+1])border++;
          }
          if(chroma>part.length*78||strong<part.length*.16||border>Math.sqrt(part.length)*1.6||light<part.length*34)return;
          spots.push({part:part.slice(),cx:x+dx/2,cy:y0+dy/2,light:light/part.length});
        });
      }
      const accents=[];
      if(spots.length<=14)for(const s of spots){
        if(!spots.some(p=>p!==s&&Math.hypot(s.cx-p.cx,s.cy-p.cy)<112))continue;
        const {part}=s;
        if(part.length<total*.0015&&!spots.some(p=>p!==s&&Math.hypot(s.cx-p.cx,s.cy-p.cy)<44))continue;
        const strokes=s.light>175?[]:grooves(part,model);
        accents.push({shape:path(part,part.length>340?9:5),color:swatch(part,false),strokes,cx:s.cx,cy:s.cy});
      }
      // Fine wrinkles on an isolated accent are often just texture.
      // Look for a repeated direction on a neighbouring accent.
      const direction=([a,b])=>Math.atan2(b[1]-a[1],b[0]-a[0]);
      for(const s of accents){
        const strokes=s.strokes.filter(line=>accents.some(p=>s!==p&&Math.hypot(s.cx-p.cx,s.cy-p.cy)<90&&
          p.strokes.some(other=>Math.abs(Math.cos(direction(line)-direction(other)))>.82)));
        patches.push({...s,strokes});
      }
      // Compact saturated accents can disappear in a neighbouring
      // colour during palette reduction. Require a real local contrast.
      for(let i=0;i<n;i++){
        const light=y[i]-.285*u[i]-.155*v[i]+Math.max(0,u[i],v[i]);
        field[i]=+(mag[i]>Math.max(74,light*.71)&&Math.cos(rad*(angle[i]-peak))<.88);
      }
      const centres=blur(field,w,h,7);
      regions(bin(centres,(a,i)=>+(a>.58&&mask[i])),w,h,part=>{
        if(part.length<Math.max(90,total*.001)||part.length>total*.016)return;
        const [,,dx,dy]=shape(part);
        if(part.length<dx*dy*.46||Math.min(dx,dy)<10||Math.max(dx,dy)>Math.min(dx,dy)*2)return;
        votes.fill(0);
        for(const i of part)votes[angle[i]]++;
        const main=votes.indexOf(Math.max(...votes));
        let same=0,diff=0,nearby=0,opposed=0;
        for(const i of part){
          if(Math.cos(rad*(main-angle[i]))<.91)opposed++;
          const tone=paints.tones[surface[i]-1];
          if(tone&&tone.s>.57&&tone.x*Math.cos(main*rad)+tone.y*Math.sin(main*rad)>
              .93*Math.hypot(tone.x,tone.y))same++;
          for(const j of [i-9,i+9,i-9*w,i+9*w]){
            if(!mask[j])return;
            if(field[j])continue;
            nearby++;
            if(mag[j]<mag[i]*.63||Math.cos(rad*(main-angle[j]))<.9)diff++;
          }
        }
        if(!nearby||same>.5*part.length||opposed>.12*part.length||diff<.43*nearby)return;
        patches.push({shape:path(part,6),color:swatch(part,true),strokes:[]});
      });
    }
    // Split an enclosed, vivid graphic only when it contains a second
    // coherent pigment. A fold changes brightness without this hue shift.
    regions(surface,w,h,part=>{
      if(part.length<total*.003||part.length>total*.078)return;
      const [x,y0,dx,dy]=shape(part);
      if(Math.min(dx,dy)<16||part.length<dx*dy*.52)return;
      votes.fill(0);
      let solid=0,sum=0;
      for(const i of part){
        if(!mask[i-1]||!mask[i+1]||!mask[i-w]||!mask[i+w])return;
        if(mag[i]>44){votes[angle[i]]++;solid++;sum+=mag[i]}
      }
      if(solid<part.length*.74)return;
      const k=votes.indexOf(Math.max(...votes));
      if(votes[k]<solid*.26)return;
      const side=part.filter(i=>Math.abs(delta(i,k))>mag[i]*.155&&mag[i]>40);
      if(side.length<part.length*.1||side.length>part.length*.41)return;
      const dir=Math.sign(side.reduce((v,i)=>v+delta(i,k),0));
      const W=dx+14,H=dy+14;
      const tile=new Uint8Array(W*H);
      for(let j=0;j<tile.length;j++){
        const col=x-7+j%W,i=(y0-7+(j/W|0))*w+col;
        if(col<0||col>=w||!mask[i])continue;
        if(mag[i]>sum/solid*.71&&dir*delta(i,k)>mag[i]*.103&&Math.cos(rad*(angle[i]-k))>.78)
          tile[j]=1;
      }
      const clean=blur(tile,W,H,5);
      regions(bin(clean,a=>+(a>.44)),W,H,blob=>{
        if(blob.length<part.length*.085||blob.length>part.length*.46)return;
        const detail=blob.map(j=>(y0-7+(j/W|0))*w+x-7+j%W);
        const [,,bw,bh]=shape(detail);
        if(detail.length<bw*bh*.34||Math.min(bw,bh)<6)return;
        let hits=0,interior=0;
        for(const i of detail){
          hits+=surface[i]===surface[part[0]];
          interior+=i%w>x+dx*.22&&i%w<x+dx*.78&&i/w>y0+dy*.22&&i/w<y0+dy*.78;
        }
        if(hits<detail.length*.68||interior<detail.length*.21)return;
        const base=part.filter(i=>Math.abs(delta(i,k))<=mag[i]*.10&&mag[i]>44);
        patches.push({shape:path(part,6),color:swatch(base,true,detail),strokes:[],ground:true});
        patches.push({shape:path(detail,4.5),color:swatch(detail,true),strokes:grooves(detail,model,true),fine:true});
      });
    });
    if(!patches.length)return;
    return (ctx,pen)=>{
      for(const {shape,color,strokes,ground,fine} of patches){
        ctx.fillStyle=color;ctx.fill(shape);
        ctx.strokeStyle=fine?'#5d4420':inkColor;
        ctx.lineWidth=pen*(fine?1.34:2.52);
        if(ground){ctx.lineWidth=pen*1.4;ctx.strokeStyle=color}
        ctx.stroke(shape);
        ctx.save();ctx.clip(shape);
        ctx.lineWidth=pen*(fine?1.04:2.1);
        for(const [a,b] of strokes){
          ctx.beginPath();ctx.moveTo(...a);ctx.lineTo(...b);ctx.stroke();
        }
        ctx.restore();
      }
    };
  }

  // Pale material under coloured light: learn the cast on the largest
  // surface, then separate coherent *relative* tints. Small dark emblems
  // are traced independently so their inner highlights remain open.
  function mutedPaint({scene,faces,w,h,lines},mask,{median,y,u,v,total}){
    if(scene||faces?.length||median<130)return;
    const n=w*h,hist=new Uint32Array(33*33);
    let vivid=0,dark=0;
    for(let i=0;i<n;i++)if(mask[i]){
      if(y[i]<median*.62){dark++;continue}
      if(Math.max(Math.abs(u[i]),Math.abs(v[i]),Math.abs(u[i]-v[i]))>77){vivid++;continue}
      hist[(16+Math.round(u[i]/5))*33+16+Math.round(v[i]/5)]++;
    }
    if(dark<total*.012||dark>total*.14||vivid>total*.032)return;
    const peak=hist.indexOf(Math.max(...hist));
    if(hist[peak]<total*.05)return;
    const r=((peak/33|0)-16)*5,b=(peak%33-16)*5;
    const bins=new Int32Array(24),sector=new Uint8Array(n),power=new Float32Array(n);
    let plain=0;
    for(let i=0;i<n;i++)if(mask[i]&&y[i]>median*.68){
      const a=u[i]-r,z=v[i]-b;
      const strength=power[i]=Math.hypot(a,z);
      const k=sector[i]=(Math.round(Math.atan2(z,a)*12/Math.PI)+24)%24;
      if(strength<11)plain++;
      if(strength>17&&strength<72)bins[k]++;
    }
    if(plain<total*.37)return;
    const dirs=[];
    while(dirs.length<3){
      const weight=bins.map((s,i)=>s+bins[(i+23)%24]+bins[(i+1)%24]);
      let k=0;
      for(let j=1;j<24;j++)if(weight[j]>weight[k]||weight[j]===weight[k]&&bins[j]>bins[k])k=j;
      if(weight[k]<total*(dirs.length ? .022 : .065))break;
      dirs.push(k);
      for(let j=-4;j<=4;j++)bins[(24+k+j)%24]=0;
    }
    if(dirs.length<2)return;
    const labels=new Uint8Array(n),colors=[],tones=[];
    function sample(id,a,z,amount){
      const lo=Math.min(0,a,z),hi=Math.max(0,a,z);
      const tint=x=>Math.round(249-amount*(hi-x)/Math.max(1,hi-lo));
      colors.push([median,a,z,id,'rgb('+[a,0,z].map(tint).join(',')+')']);
      tones.push({l:median,x:2*a-z,y:-1.732*z,c:amount,s:amount/249});
    }
    sample(0,r,b,10);
    for(let j=0;j<dirs.length;j++){
      const theta=dirs[j]*Math.PI/12;
      sample(j+1,Math.cos(theta),Math.sin(theta),54);
    }
    for(let i=0;i<n;i++)if(mask[i]){
      labels[i]=1;
      const rim=!mask[i-18]||!mask[i+18]||!mask[i-w*18]||!mask[i+w*18];
      if(power[i]<(rim?9:13))continue;
      let best=4;
      for(let j=0;j<dirs.length;j++){
        const d=Math.abs(sector[i]-dirs[j]),dist=Math.min(d,24-d);
        if(dist<best){best=dist;labels[i]=j+2}
      }
    }
    // Require support from the centre of each tint range. Disconnected
    // low-chroma transitions (e.g. shadows) stay the base colour.
    regions(labels,w,h,part=>{
      if(labels[part[0]]===1)return;
      let support=0;
      for(const i of part)if(power[i]>19)support++;
      if(support<part.length*.2)for(const i of part)labels[i]=1;
    });
    // Trace thin, high-contrast marks at their original scale. A dark
    // enclosing stroke can contain both pale inlays and smaller colours.
    const field=blur(y,w,h,2),black=new Uint8Array(n),accent=new Uint8Array(n);
    const local=blur(field,w,h,18);
    const ink=bin(field,(l,i)=>+(mask[i]&&(l<median*.66||l<median*.76&&l<local[i]-11)));
    regions(ink,w,h,part=>{
      if(part.length<24||part.length>total*.1)return;
      let score=0,rim=0;
      for(const i of part){
        score+=y[i]<median*.51;
        rim+=!mask[i-2]||!mask[i+2]||!mask[i-2*w]||!mask[i+2*w];
      }
      if(score<part.length*.11||rim>part.length*.1)return;
      for(const i of part)black[i]=1;
      // A bright inlay may interrupt the outside edge of a dark patch.
      // Only bridge it where the line model also saw the boundary.
      if(lines&&part.length>total*.009){
        let l=w,r=0,t=h,b=0;
        for(const i of part){
          l=Math.min(l,i%w);r=Math.max(r,i%w);
          t=Math.min(t,i/w|0);b=Math.max(b,i/w|0);
        }
        if(part.length>.27*(r-l+1)*(b-t+1)){
          for(let j=t;j<=b;j++)for(let i=j*w+l;i<=j*w+r;i++)
            if(mask[i]&&lines[i]<.34&&field[i]<median*.98)black[i]=1;
        }
      }
    });
    const keyline=contours(black,w,h,4.8,20);
    for(let i=0;i<n;i++)if(mask[i]&&y[i]>median*.46&&y[i]<median*.88&&
       Math.hypot(u[i]-r,v[i]-b)>20){
      let contacts=0;
      for(const d of [-w,w,-1,1])if(black[i+d*6]||black[i+d*3])contacts++;
      if(contacts>=2)accent[i]=1;
    }
    const dots=[];
    regions(accent,w,h,part=>{
      if(part.length<21||part.length>total*.008)return;
      let x=0,z=0,l=w,t=h,right=0,bottom=0;
      for(const i of part){
        x+=u[i]-r;z+=v[i]-b;
        l=Math.min(l,i%w);right=Math.max(right,i%w);
        t=Math.min(t,i/w|0);bottom=Math.max(bottom,i/w|0);
      }
      const hi=Math.max(x,z,0),lo=Math.min(x,z,0);
      if(hi-lo<part.length*17)return;
      const color=[x,0,z].map(c=>Math.round(247-94*(hi-c)/(hi-lo)));
      const dx=right-l+1,dy=bottom-t+1,tile=new Uint8Array(dx*dy);
      for(const i of part)tile[((i/w|0)-t)*dx+i%w-l]=1;
      dots.push({shape:contours(tile,dx,dy,4,18,(a,b)=>[a+l,b+t]),color:'rgb('+color.join(',')+')'});
    });
    return {labels,colors,tones,black,draw(ctx,pen){
      ctx.fillStyle=ctx.strokeStyle='#332932';ctx.lineWidth=pen*1.45;
      ctx.fill(keyline,'evenodd');ctx.stroke(keyline);
      for(const {shape,color} of dots){ctx.fillStyle=color;ctx.fill(shape)}
    }};
  }

  // Find coherent dark inlays with light on opposite sides, even on
  // curved or reflective surfaces. Use the actual stroke and its holes.
  function smallMarks({w,h,source:p},mask){
    const y=new Uint8Array(w*h),thin=new Uint8Array(w*h),dots=new Uint8Array(w*h);
    for(let i=0;i<y.length;i++)if(mask[i])y[i]=(p[4*i]+2*p[4*i+1]+p[4*i+2])>>2;
    for(let i=8*w;i<y.length-8*w;i++)if(mask[i]&&y[i]<148){
      const contrast=range(y[i]*.37,31,47);
      for(const d of [3,3*w,7,7*w,12,12*w]){
        if(Math.min(y[i-d],y[i+d])-y[i]>contrast){thin[i]=1;break}
      }
    }
    let count=0;
    regions(thin,w,h,part=>{
      if(part.length<9||part.length>690)return;
      let l=w,r=0,t=h,b=0,sum=0;
      for(const i of part){
        const x=i%w,q=i/w|0;
        l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,q);b=Math.max(b,q);sum+=y[i];
      }
      const area=(r-l+1)*(b-t+1);
      if(part.length<area*.29||sum>part.length*121)return;
      for(const i of part)dots[i]=1;
      count++;
    });
    if(!count||count>130)return;
    const shape=contours(dots,w,h,2.45,6);
    return ctx=>{ctx.fillStyle='rgba(39,23,25,.75)';ctx.fill(shape,'evenodd')};
  }
  // Isolated ink strokes can be much smaller than a fill. Inspect them
  // at line-map resolution, before the material colours are merged.
  function inlays({w,h,source:p,lines},mask){
    const n=w*h,y=new Uint8Array(n),ink=new Uint8Array(n),fine=new Uint8Array(n);
    const ridge=new Uint8Array(n),stride=w+1,sum=new Uint32Array(stride*(h+1));
    for(let j=0;j<h;j++){
      let row=0;
      for(let x=0;x<w;x++){
        const i=j*w+x,k=j*stride+x+1;
        y[i]=(p[4*i]+p[4*i+1]*2+p[4*i+2])>>2;
        ridge[i]=+(mask[i]&&lines[i]<.15);
        row+=ridge[i];sum[k+stride]=sum[k]+row;
      }
    }
    regions(ridge,w,h,part=>{
      if(part.length<7||part.length>1520)return;
      let l=w,r=0,t=h,b=0,low=255,light=0,core=0;
      for(const i of part){
        const x=i%w,q=i/w|0;
        l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,q);b=Math.max(b,q);
        low=Math.min(low,y[i]);light+=y[i];core+=lines[i]<.025;
      }
      light/=part.length;
      const area=(r-l+1)*(b-t+1);
      if(!core||part.length<area*.14||light>171||low>142)return;
      // Dense, repeated strokes around a mark are more likely to be
      // fibres than ink. Measure the outside ring, not the mark itself.
      function rect(x,y,u,v){
        return sum[v*stride+u]-sum[y*stride+u]-sum[v*stride+x]+sum[y*stride+x];
      }
      if(l<9||r>=w-9||t<9||b>=h-9)return;
      const clutter=(rect(l-8,t-8,r+9,b+9)-rect(l,t,r+1,b+1))/((r-l+17)*(b-t+17)-area);
      if(clutter>.19&&(part.length<68||low>46))return;
      let positive=0,total=0,ambient=0;
      for(const i of part){
        for(const d of [4,-4,4*w,-4*w]){
          const k=i+d;
          if(!mask[k]||ridge[k])continue;
          ambient+=y[k];total++;positive+=y[k]>light+19;
        }
      }
      if(positive<total*.40||!positive)return;
      const relief=ambient/total-light;
      if(relief<22||part.length<32&&relief<51||clutter>.12&&relief<48)return;
      if(area>part.length*3&&part.length<85&&relief<52)return;
      if(part.length<65&&clutter>.08&&light>74&&relief<53)return;
      const dest=light<125&&relief>32?ink:fine;
      for(const i of part)dest[i]=1;
    });
    // For shadowed prints the contrast may only be a few grey levels.
    // Only retrace thin, continuous dark strokes with two lighter banks.
    ridge.fill(0);
    for(let i=5*w;i<n-5*w;i++){
      if(!mask[i]||ink[i]||lines[i]>.25||y[i]>52||i%w<5||i%w>=w-5)continue;
      const j=i*4;
      if(Math.max(p[j],p[j+1],p[j+2])-Math.min(p[j],p[j+1],p[j+2])>39)continue;
      for(const d of [3,3*w,3*w-3,3*w+3,5,5*w]){
        const lo=Math.min(y[i-d],y[i+d]),hi=Math.max(y[i-d],y[i+d]);
        if(lo>y[i]+13&&hi>y[i]+23&&hi<106&&hi-lo<38&&mask[i-d]&&mask[i+d]){
          ridge[i]=1;break;
        }
      }
    }
    return {ink,bold:contours(ink,w,h,3.5,5),soft:contours(fine,w,h,3,5),
      dim:contours(ridge,w,h,2.25,32)};
  }
  // Pale inserts surrounding ink can have almost the same brightness as
  // the base. Recover only coherent patches with a real saturation dip
  // and nearby dark ink, rejecting isolated highlights and fur flecks.
  function restoreInserts({source:p,w,h},{tones,labels,colors},ink){
    const desat=new Uint8Array(w*h);
    for(let i=0;i<desat.length;i++)if(labels[i]&&!ink[i]){
      const tone=tones[labels[i]-1];
      if(tone.s<.43||tone.area<600)continue;
      const r=p[i*4],g=p[i*4+1],b=p[i*4+2],hi=Math.max(r,g,b);
      if(hi>94&&hi<247&&Math.min(r,g,b)>hi*(1.13-tone.s))desat[i]=1;
    }
    const smooth=blur(desat,w,h,8);
    const candidates=new Int32Array(w*h);
    for(let i=0;i<candidates.length;i++)if(smooth[i]>.52&&!ink[i])candidates[i]=labels[i];
    regions(candidates,w,h,part=>{
      const n=part.length;
      if(n<80)return;
      const tone=tones[labels[part[0]]-1];
      let l=w,t=h,r=0,b=0,red=0,green=0,blue=0,near=0;
      for(const i of part){
        const x=i%w,y=i/w|0;
        l=Math.min(l,x);t=Math.min(t,y);r=Math.max(r,x);b=Math.max(b,y);
        red+=p[4*i];green+=p[4*i+1];blue+=p[4*i+2];
        near+=!!(ink[i-3]||ink[i+3]||ink[i-3*w]||ink[i+3*w]);
      }
      if(near<Math.sqrt(n)||n>tone.area*.47||n<(r-l+1)*(b-t+1)*.32)return;
      const rgb=[red/n,green/n,blue/n],lum=(red+2*green+blue)/(4*n);
      const sat=1-Math.min(...rgb)/Math.max(...rgb);
      if(sat>tone.s-.135||lum<tone.l-18)return;
      const lift=range((255-lum)*.37,0,55);
      const swatch=rgb.map(c=>Math.min(255,Math.round(c+lift)));
      const id=tones.length;
      colors.push([lum,0,0,id,'rgb('+swatch.join(',')+')']);
      tones.push({l:lum,s:sat,area:n});
      for(const i of part)labels[i]=id+1;
    });
  }
  // Vote across shared edges at the working resolution. Never extend
  // the silhouette or vote through its holes. A narrow contrasting stripe
  // should not be absorbed by either large neighbour.
  function tidyFills(labels,tones,w,h,focus){
    const out=labels.slice(),count=new Uint8Array(tones.length+1);
    for(let i=w*2;i<labels.length-w*2;i++){
      const id=labels[i];
      if(!id||i%w<2||i%w>=w-2||focus?.[i]===2)continue;
      if(id===labels[i-1]&&id===labels[i+1]&&id===labels[i-w]&&id===labels[i+w])continue;
      let best=id;
      for(let dy=-2;dy<=2;dy++)for(let j=i+dy*w-2;j<=i+dy*w+2;j++){
        const k=labels[j];
        if(k&&++count[k]>count[best])best=k;
      }
      if(best!==id&&count[best]>=12&&
        (count[id]<6||Math.abs(tones[best-1].l-tones[id-1].l)<67))out[i]=best;
      for(let dy=-2;dy<=2;dy++)for(let j=i+dy*w-2;j<=i+dy*w+2;j++)count[labels[j]]=0;
    }
    labels.set(out);
  }
  function detailedPrint({w,h,source:p},mask){
    let total=0,detail=0,dim=0,spots=0;
    const light=i=>(p[4*i]+2*p[4*i+1]+p[4*i+2])>>2;
    for(let i=3*w;i<mask.length-3*w;i++)if(mask[i]){
      const l=light(i);
      total++;dim+=l<95;
      if(Math.max(Math.min(light(i+3),light(i-3)),Math.min(light(i+3*w),light(i-3*w)))-l>40)detail++;
      // A few larger, enclosed marks may be the only detail on a toy.
      if(l>=123||spots>24)continue;
      for(const radius of [10,20]){
        const dy=w*radius;
        if(mask[i-radius]&&mask[i+radius]&&mask[i-dy]&&mask[i+dy]&&
          Math.min(light(i-radius),light(i+radius),light(i-dy),light(i+dy))>l+56){
          spots++;break;
        }
      }
    }
    return detail>total*.009||dim>total*.55||spots>24;
  }
  // A global colour vote can erase an entire printed expression. Group
  // neighbouring pixels across the weakest colour edges first, retaining
  // small high-contrast islands (pupils, stitches, lettering, highlights).
  // Smooth the material only. The line pass still sees the untouched
  // pixels. Opposing samples distinguish mottling from a colour step.
  function baseCoat({w,h,source:p},mask){
    const out=p.slice(),n=w*h;
    for(let i=4*w;i<n-4*w;i++)if(mask[i]&&i%w>=4&&i%w<w-4){
      const x=i%w,a=i*4,r=p[a],g=p[a+1],b=p[a+2];
      let red=0,green=0,blue=0,total=0,rough=0;
      for(let dy=-4;dy<=4;dy+=2)for(let dx=-4;dx<=4;dx+=2){
        const k=i+dy*w+dx;
        if(!mask[k])continue;
        const j=4*k,dr=p[j]-r,dg=p[j+1]-g,db=p[j+2]-b;
        const diff=(dr*dr+2*dg*dg+db*db)*.25;
        if(x+dx>0&&x+dx<w-1)rough+=Math.min(30,Math.abs(2*p[j+1]-p[j-3]-p[j+5]));
        const weight=1/(1+diff/3300+((dr-dg)**2+(db-dg)**2)/1050);
        total+=weight;
        red+=p[j]*weight;green+=p[j+1]*weight;blue+=p[j+2]*weight;
      }
      if(total>=11){
        const mix=range(rough/375,.52,1);
        out[a]+=(red/total-r)*mix;
        out[a+1]+=(green/total-g)*mix;
        out[a+2]+=(blue/total-b)*mix;
      }
    }
    return out;
  }
  function localPaint(model,mask,focus){
    const {w,h,options}=model,n=w*h;
    const p=options.art?model.source:baseCoat(model,mask);
    // Faces use the original exposure. Keep fine transitions around features.
    if(focus)for(let i=0;i<n;i++)if(focus[i]){
      const t=focus[i]>1 ? .91 : .52;
      for(let k=i*4;k<i*4+3;k++)p[k]+=(model.source[k]-p[k])*t;
    }
    const labels=new Int32Array(n),size=new Int32Array(n);
    const first=new Int32Array(256).fill(-1),next=new Int32Array(2*n);
    const art=options.art;
    function link(i,j,k){
      if(!mask[j])return;
      const a=4*i,b=4*j;
      const d=(Math.abs(p[a]-p[b])+2*Math.abs(p[a+1]-p[b+1])+Math.abs(p[a+2]-p[b+2]))>>2;
      next[k]=first[d];first[d]=k;
    }
    for(let i=0;i<n;i++)if(mask[i]){
      labels[i]=i;size[i]=1;
      if(i%w)link(i,i-1,2*i);
      if(i>=w)link(i,i-w,2*i+1);
    }
    function root(i){
      while(i!==labels[i])i=labels[i]=labels[labels[i]];
      return i;
    }
    const red=new Int32Array(n),green=new Int32Array(n),blue=new Int32Array(n);
    for(let i=0;i<n;i++)if(mask[i]){
      red[i]=p[i*4];green[i]=p[i*4+1];blue[i]=p[i*4+2];
    }
    // Revisit small regions after the surrounding base colours settle.
    const base=art?15:25;
    for(let pass=0;pass<(art?2:4);pass++)for(let d=0;d<256;d++){
      for(let k=first[d];k!==-1;k=next[k]){
        const i=k>>1;
        let a=root(i),b=root(i-(k&1?w:1));
        if(a===b)continue;
        if(size[a]<size[b])[a,b]=[b,a];
        const m=size[a],s=size[b];
        const dr=red[a]/m-red[b]/s,dg=green[a]/m-green[b]/s,db=blue[a]/m-blue[b]/s;
        const delta=(Math.abs(dr)+2*Math.abs(dg)+Math.abs(db))*.25;
        const level=focus?.[i]||0;
        if(focus){
          const light=(red[b]+2*green[b]+blue[b])/(4*s);
          const exposure=range(.12+light/170,.28,1);
          // Large, dark surfaces may have almost the same luminance but
          // visibly different hues (hair against a coat, for example).
          const chroma=Math.abs(dr-dg)+Math.abs(db-dg);
          if(s>320&&light<85&&chroma>Math.max(6,light*.17))continue;
          const limit=(level===2?17:level?22:25)*exposure;
          if(pass===0){
            if(d>limit*.63+18/s||delta>limit+12/s||chroma>limit+20/s)continue;
          }else if(pass===1){
            if(s>=(level===2?6:level?17:26)||s>=2&&delta>68||s>=6&&delta>41)continue;
          }else{
            const tolerance=(pass===2 ? .82 : 1)*(level===2?26:level?37:40)*(s<32?1.17:1)*exposure;
            if(d>tolerance*.44||delta+.72*chroma>tolerance)continue;
          }
        }else if(!pass){
          if(d>base*.61+32/s||delta>base+20/s||Math.abs(dr-dg)+Math.abs(db-dg)>base*.97+24/s)continue;
        }else if(pass===1){
          const limit=art?11:23;
          if(s>=limit||s>=4&&delta>64||s>=9&&delta>45)continue;
        }else{
          // Normalise the colour difference for light and shade. Smooth
          // similar adjacent material much more than a change in pigment.
          const la=(red[a]+2*green[a]+blue[a])/(4*m),lb=(red[b]+2*green[b]+blue[b])/(4*s);
          const x=162/(90+la)/m,z=162/(90+lb)/s;
          const chroma=Math.abs((red[a]-green[a])*x-(red[b]-green[b])*z)+
            Math.abs((blue[a]-green[a])*x-(blue[b]-green[b])*z);
          const limit=(pass===2 ? .83 : s<50 ? 1.85 : s<180 ? 1.36 : 1.09)*
            (model.scene ? .83 : 1)*range(Math.min(la,lb)/74,.56,1);
          const vivid=Math.max(red[b],green[b],blue[b])-Math.min(red[b],green[b],blue[b])>s*68&&
            Math.max(red[a],green[a],blue[a])-Math.min(red[a],green[a],blue[a])>m*68;
          const shade=d<5&&vivid&&chroma<26&&delta<78&&Math.min(la,lb)>68;
          if(!shade&&(d>limit*15||chroma>limit*18||delta>limit*38||delta+1.1*chroma>limit*48))continue;
        }
        labels[b]=a;size[a]+=size[b];red[a]+=red[b];green[a]+=green[b];blue[a]+=blue[b];
      }
    }
    // Use smoothed samples only for grouping. Average the untouched
    // photo for each region so thin features don't pick up skin colour.
    if(focus){
      red.fill(0);green.fill(0);blue.fill(0);
      const original=model.source;
      for(let i=0;i<n;i++)if(mask[i]){
        const r=root(i);
        red[r]+=original[i*4];green[r]+=original[i*4+1];blue[r]+=original[i*4+2];
      }
    }
    const tones=[],colors=[],ids=new Int32Array(n);
    for(let i=0;i<n;i++)if(mask[i]){
      const r=labels[i]=root(i);
      if(!ids[r]){
        const rgb=[red[r],green[r],blue[r]].map(v=>v/size[r]);
        const l=(rgb[0]+2*rgb[1]+rgb[2])/4;
        const lum=l<54?17+l*.54:l+Math.min((l-54)*.32,(255-l)*(art ? .047 : .156));
        const out=focus?rgb.map(Math.round):rgb.map(x=>range(Math.round(lum+(x-l)*(art?1.05:1.22)),12,255));
        const id=tones.length;
        ids[r]=id+1;
        tones.push({l,s:(Math.max(...rgb)-Math.min(...rgb))/Math.max(...rgb,1),area:size[r]});
        colors.push([l,0,0,id,'rgb('+out.join(',')+')']);
      }
    }
    // Relabel in a separate pass: roots must stay valid until the end.
    for(let i=0;i<n;i++)if(mask[i])labels[i]=ids[labels[i]];
    if(!art)tidyFills(labels,tones,w,h,focus);
    return {labels,colors,tones,local:true,flat:!art,focus};
  }
  function drawLocal(model,mask,portrait){
    const {w,h,options,scene}=model,pen=options.pen||1;
    const paints=localPaint(model,mask,portrait?.focus);
    const marks=!portrait&&!options.art&&inlays(model,mask);
    if(marks)restoreInserts(model,paints,marks.ink);
    const accents=options.unconfirmed&&smallMarks(model,mask);
    const {layers,silhouette,seams}=paintPaths(model,paints.labels,paints);
    const s=1360/Math.max(w,h);
    return sheet(Math.round(w*s+176),Math.round(h*s+176),ctx=>{
      ctx.translate(88,88);ctx.scale(s,s);
      ctx.save();ctx.clip(silhouette,'evenodd');
      for(const {shape,color} of layers){
        ctx.strokeStyle=ctx.fillStyle=color;
        ctx.lineWidth=1.23/s;ctx.stroke(shape);ctx.fill(shape,'evenodd');
      }
      ctx.strokeStyle=inkColor;
      if(portrait)portrait.draw(ctx,pen);
      else for(const {a,b,fit,span} of seams){
        const l=paints.tones[a-1],r=paints.tones[b-1];
        if(span<12||Math.min(l.area,r.area)<64||Math.min(l.l,r.l)<56)continue;
        const path=new Path2D();path.moveTo(...fit[0]);traceBends(path,fit);
        ctx.lineWidth=pen*(scene?1.05:1.66);ctx.stroke(path);
      }
      if(accents)accents(ctx);
      if(marks){
        ctx.fillStyle='rgba(38,20,22,.82)';ctx.fill(marks.bold,'evenodd');
        ctx.fillStyle='rgba(53,26,19,.50)';ctx.fill(marks.soft,'evenodd');
        ctx.fillStyle='rgba(14,15,24,.73)';ctx.fill(marks.dim,'evenodd');
      }
      ctx.restore();
      ctx.lineWidth=pen*(portrait?2.9:scene?1.7:3.75);ctx.strokeStyle=inkColor;ctx.stroke(silhouette);
    });
  }
  function objectDrawing(model) {
    const {w,h}=model,mask=cleanMask(model);
    if(model.faces?.length&&self.portraits){
      return drawLocal(model,mask,self.portraits(model,mask,{contours,centreline,eachStroke,regions,fair,traceBends}));
    }
    const graphic=!model.faces?.length&&model.options;
    if(graphic&&(model.scene||graphic.unconfirmed))return drawLocal(model,mask);
    const alpha=blur(mask,w,h,4);
    const paints=pigments(model,mask);
    const muted=mutedPaint(model,mask,paints);
    // Preserve linework that extends outside the silhouette (e.g. whiskers).
    const threads=filaments(model,mask);
    if(graphic&&!muted&&!threads.length&&detailedPrint(model,mask))return drawLocal(model,mask);
    if(muted){paints.tones=muted.tones;paints.colors=muted.colors;paints.muted=true}
    const surface=muted?.labels||surfaces(model,mask,alpha,paints);
    consolidate(model,mask,surface,paints);
    const strokes=structure(model,alpha,paints,surface);
    const project=(x,y)=>[x,y];
    const highlights=muted||model.faces?.length||model.scene?[]:accents(model,alpha,paints,project);
    const [black,glints]=muted?[]:darkDetails(model,alpha,paints,project);
    const pen=model.options?.pen||1;
    const {layers,silhouette,seams,near,edgeMap}=paintPaths(model,surface,paints);
    const features=muted?.draw||detailPass(model,mask,surface,paints);
    const marks=graphic&&!muted&&!threads.length&&smallMarks(model,mask);

    const bars=crossbars(model,mask,paints);
    const inner=strokes.filter(({points})=>{
      if(muted&&points.some(([x,y])=>muted.black[(y|0)*w+(x|0)]))return false;
      const contacts=points.reduce((s,[x,y])=>s+near[(y|0)*w+(x|0)],0);
      return contacts<.42*points.length&&!bars.some(({row})=>points.every(([,y])=>Math.abs(y-row)<7));
    });
    for(const {points} of inner)meetBoundary(points,w,h,edgeMap);
    inner.push(...bars);
    // All coarse layers are now paths. Reuse their scratch space for
    // high-resolution details, retaining only the alpha plane.
    const print=muted?null:printPaths(model,alpha,surface,paints.tones);
    const s=1360/Math.max(w,h);
    const width=Math.round(w*s+176),height=Math.round(h*s+176);
    const outline=pen*(model.scene?1.5:3.5+1.5*Math.min(w,h)/Math.max(w,h));
    // Keep the output size. Reframe only when a confirmed stroke
    // extends beyond the existing white margin.
    let l=0,t=0,r=w,bottom=h;
    for(const f of threads)for(const [x,y] of [f.a,f.b,f.c]){
      l=Math.min(l,x);t=Math.min(t,y);r=Math.max(r,x);bottom=Math.max(bottom,y);
    }
    const zoom=Math.min(s,(width-176)/(r-l),(height-176)/(bottom-t));
    return sheet(width,height,(ctx)=>{
      ctx.translate((width-zoom*(r+l))/2,(height-zoom*(bottom+t))/2);ctx.scale(zoom,zoom);
      ctx.save();ctx.clip(silhouette,'evenodd');
      for(const {shape,color} of layers){
        ctx.strokeStyle=ctx.fillStyle=color;
        ctx.fill(shape,'evenodd');ctx.lineWidth=1/s;ctx.stroke(shape);
      }
      // Draw a single keyline on structural boundaries. Avoid a dark
      // lattice across low contrast markings and shaded patterns.
      const dark=paints.median<(model.scene?32:18);
      for(const {a,b,fit,span} of seams){
        const curve=new Path2D();
        curve.moveTo(...fit[0]);traceBends(curve,fit);
        const l=paints.tones[a-1],r=paints.tones[b-1];
        const tint=l.s>.57&&r.s>.57;
        ctx.strokeStyle=dark?'#f2ebdf':tint?'#583819':inkColor;
        ctx.lineWidth=pen*(model.scene?1.49:2.57);
        ctx.stroke(curve);
      }
      ctx.strokeStyle=dark?'#f2ebdf':inkColor;
      for(const {points,width} of inner){
        if(print&&points.reduce((sum,[x,y])=>sum+print.near[(y|0)*w+(x|0)],0)>.36*points.length)continue;
        const curve=new Path2D();
        curve.moveTo(...points[0]);
        traceBends(curve,fair(points,.92));
        ctx.lineWidth=width*pen*1.26;
        ctx.stroke(curve);
      }
      if(black){
        ctx.fillStyle='#181518';ctx.fill(black,'evenodd');
        for(const [x,y,r] of glints){
          ctx.beginPath();ctx.arc(x,y,r,0,Math.PI*2);ctx.fillStyle='#fffcf5';ctx.fill();
        }
      }
      if(print){
        ctx.fillStyle=inkColor;ctx.fill(print.shape,'evenodd');
        for(const {shape,color} of print.tinted){ctx.fillStyle=color;ctx.fill(shape,'evenodd')}
      }
      for(const {shape,under} of highlights)if(under){
        ctx.lineWidth=9;ctx.strokeStyle=ctx.fillStyle=under;
        ctx.stroke(shape);ctx.fill(shape);
      }
      ctx.fillStyle='#fff';
      for(const {shape} of highlights)ctx.fill(shape,'evenodd');
      if(marks)marks(ctx);
      if(features)features(ctx,pen);
      ctx.restore();
      ctx.lineWidth=outline;ctx.strokeStyle='#201e1c';ctx.stroke(silhouette);
      for(const {a,b,c} of threads){
        ctx.beginPath();ctx.moveTo(...a);ctx.quadraticCurveTo(...c,...b);
        ctx.lineWidth=pen*1.65;ctx.stroke();
      }
    });
  }
  self.sketch=objectDrawing;
})();
