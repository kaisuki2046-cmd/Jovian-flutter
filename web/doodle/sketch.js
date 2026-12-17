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
          if(binary[q]&&!seen[q]&&Math.abs(x-q%w)<2){seen[q]=1;queue[count++]=q;}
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
    // Close pinholes only. Open handles and the gaps between limbs matter.
    regions(bin(mask,v=>1-v),w,h,(part,edge)=>{
      if(!edge&&part.length<Math.max(10,total*.001))for(const i of part)mask[i]=1;
    });
    return mask;
  }

  // Fit flat paint to photographed colours. Bin nearby pixels for fast
  // clustering, but draw each swatch from an observed RGB neighbourhood.
  // This keeps neutral paper, bare metal and printed accents independent.
  function pigments({w,h,raw},mask) {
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
      const l=a[0]-b[0],r=a[1]-b[1],s=a[2]-b[2];
      return l*l+1.65*(r*r+s*s)-.7*r*s;
    }
    const centres=[samples.reduce((a,b)=>a[3]>=b[3]?a:b).slice(0,3)];
    // Seed by area and chromatic distance. A small vivid logo deserves a
    // swatch, a single noisy pixel does not.
    while(centres.length<8){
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
    const ids=self.take(Uint8Array,n);
    for(let i=0;i<n;i++)if(mask[i]){
      const j=i*4,key=(raw[j]>>3)*1024+(raw[j+1]>>3)*32+(raw[j+2]>>3);
      ids[i]=bins.get(key)[4];
    }
    const colors=[];
    for(let k=0;k<centres.length;k++){
      if(!sums[k][3])continue;
      // A weighted median rejects reflections and preserves the dominant
      // tint of a flat label even under a warm light.
      const group=samples.filter(p=>p[4]===k);
      const [l,r,b]=centres[k],rgb=[];
      for(let channel=0;channel<3;channel++){
        histogram.fill(0);
        for(const p of group){
          const green=p[0]-.285*p[1]-.155*p[2];
          histogram[range(Math.round(green+(channel===0?p[1]:channel===2?p[2]:0)),0,255)]+=p[3];
        }
        let remaining=sums[k][3]/2,value=0;
        while(value<255&&(remaining-=histogram[value])>0)value++;
        rgb.push(value);
      }
      colors.push([l,r,b,k,'rgb('+rgb.join(',')+')']);
    }
    colors.sort((a,b)=>sums[b[3]][3]-sums[a[3]][3]);
    return {colors,ids,total,y,u,v,contrast,median};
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
  function structure({w,h,lines},matte,{y,u,v,contrast}) {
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
    chains(line,7,false);chains(ridges,19,true);
    // Trace connected paths, following the most parallel exit at a
    // junction. Short branches in dense areas are usually texture.
    const strokes=[],dirs=[1,w+1,w,w-1,-1,-w-1,-w,1-w];
    function trace(binary,extra){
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
        if(path.length<(extra?12:5))return;
        const density=path.reduce((s,j)=>s+neighbourhood[j],0)/path.length;
        if(!extra&&path.length<6+17*density)return;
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
        strokes.push({points,width:extra?1.69:range(2.79-density*.96,1.78,2.6),extra});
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
    trace(ridges,true);trace(line,false);
    return strokes;
  }

  // Small high-contrast marks can disappear when the palette is fitted
  // globally. Keep compact, contrasting islands without guessing any text.
  function accents({w,h,raw},alpha,{total,y,u,v,colors,median},project) {
    const pix=raw;
    const white=self.take(Uint8Array,y.length),signal=self.take(Uint8Array,y.length);
    for(let i=0;i<y.length;i++) {
      if(alpha[i]<.985)continue;
      const chroma=Math.max(0,u[i],v[i])-Math.min(0,u[i],v[i]);
      if(y[i]>Math.max(171,median+68)&&chroma<38)white[i]=1;
      if(chroma>68 && y[i]>76 &&
        colors.every(c=>Math.hypot(u[i]-c[1],v[i]-c[2])>74))signal[i]=1;
    }
    const shapes=[];
    for(const binary of [white,signal]) {
      let count=0;
      const good=self.take(Uint8Array,binary.length);
      const spots=[];
      regions(binary,w,h,part=>{
        if(part.length<7||part.length>total*.008)return;
        let l=w,r=0,t=h,b=0;
        for(const i of part){
          const x=i%w,y=Math.floor(i/w);
          l=Math.min(x,l);r=Math.max(x,r);t=Math.min(y,t);b=Math.max(y,b);
        }
        if(part.length<(r-l+1)*(b-t+1)*.21)return;
        const rgb=[0,0,0];
        for(const i of part) {
          good[i]=1;count++;
          for(let c=0;c<3;c++)rgb[c]+=pix[4*i+c];
        }
        spots.push([part.slice(),rgb.map(v=>Math.round(v/part.length))]);
      });
      if(count<10||count>total*.038)continue;
      if(binary===white)shapes.push({color:'#fff',shape:contours(good,w,h,2,5,project)});
      else for(const [part,rgb] of spots.slice(0,24)){
        const left=part.reduce((x,i)=>Math.min(x,i%w),w),top=Math.floor(part[0]/w);
        const width=1+part.reduce((x,i)=>Math.max(x,i%w),0)-left;
        const height=1+Math.floor(part.reduce((x,i)=>Math.max(x,i),0)/w)-top;
        const tile=new Uint8Array(width*height);
        for(const i of part)tile[(Math.floor(i/w)-top)*width+i%w-left]=1;
        shapes.push({color:'rgb('+rgb.join(',')+')',shape:contours(tile,width,height,2,5,(x,y)=>project(x+left,y+top))});
      }
    }
    return shapes;
  }

  // Recover isolated dark features from the photo after colour reduction.
  // Keep the highlight only if surrounded by dark pixels in the source.
  function darkDetails({w,h,scene},alpha,{y,total,median},project){
    if(scene)return [];
    const cutoff=range(median*.34,18,55);
    const low=bin(y,(v,i)=>+(alpha[i]>.99&&v<cutoff));
    const dark=self.take(Uint8Array,w*h),glints=[];
    regions(low,w,h,part=>{
      if(part.length<14||part.length>total*.016)return;
      let l=w,r=0,t=h,b=0,sum=0;
      for(const i of part){
        l=Math.min(l,i%w);r=Math.max(r,i%w);t=Math.min(t,Math.floor(i/w));b=Math.max(b,Math.floor(i/w));sum+=y[i];
      }
      const width=r-l+1,height=b-t+1;
      if(part.length<.31*width*height||sum/part.length>cutoff*.82)return;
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
      if(peak>178)glints.push([pos%w,Math.floor(pos/w),Math.min(1.8,Math.min(width,height)*.11)]);
    });
    return [contours(bin(blur(dark,w,h,2),a=>+(a>.31)),w,h,3.1,10,project),glints];
  }
  // Trace fine printed marks from the photographed object before simplifying
  // them into pen paths. Test for contrast on both sides of a stroke, so
  // broad shadows and single edges cannot turn into solid black patches.
  function printPaths({w,h,print},alpha){
    if(!print)return null;
    alpha=alpha.slice();
    self.resetPaint();
    const near=self.take(Uint8Array,w*h);
    const W=w*3,H=h*3,n=W*H,lum=self.take(Uint8Array,n);
    const marks=self.take(Uint8Array,n),keep=self.take(Uint8Array,n);
    for(let i=0;i<n;i++)lum[i]=(print[i*4]*3+print[i*4+1]*6+print[i*4+2])/10;
    const axes=[1,W,W+1,W-1];
    for(let y=10;y<H-10;y++)for(let x=10;x<W-10;x++){
      const i=y*W+x,l=lum[i];
      if(l>115||alpha[(y/3|0)*w+(x/3|0)]<.97)continue;
      for(const d of axes){
        const side=Math.max(Math.min(lum[i-d*4],lum[i+d*4]),Math.min(lum[i-d*8],lum[i+d*8]));
        if(side>l+48&&side>l*1.48){marks[i]=1;break}
      }
    }
    regions(marks,W,H,part=>{
      if(part.length<12||part.length>n*.003)return;
      let left=W,right=0,top=H,bottom=0;
      for(const i of part){
        const x=i%W,y=i/W|0;
        left=Math.min(left,x);right=Math.max(right,x);top=Math.min(top,y);bottom=Math.max(bottom,y);
      }
      if(right-left>W*.23||bottom-top>H*.23)return;
      for(const i of part){
        keep[i]=1;
        const pos=(i/(W*3)|0)*w+(i%W/3|0);
        for(let j=-1;j<=1;j++)near.fill(1,pos+j*w-1,pos+j*w+2);
      }
    });
    return {shape:contours(keep,W,H,2.3,4,(x,y)=>[x/3,y/3]),near};
  }
  function objectDrawing(model) {
    const {w,h}=model,mask=cleanMask(model);
    const alpha=blur(mask,w,h,4);
    const wobble=(x,y)=>[x+.49*Math.sin(.16*y)+.28*Math.sin(.29*y+.1*x),
                         y+.5*Math.sin(.145*x+.04*y)+.26*Math.cos(.38*x-.07*y)];
    const silhouette=contours(bin(alpha,a=>+(a>.41)),w,h,3.6,8,wobble);
    const paints=pigments(model,mask);
    const strokes=structure(model,alpha,paints);
    const highlights=model.faces?.length?[]:accents(model,alpha,paints,wobble);
    const [black,glints]=darkDetails(model,alpha,paints,wobble);
    const layers=[];
    const portraits=model.faces?.length&&self.portraits?self.portraits({...model,raw:model.source},mask):null;
    const pen=model.options?.pen||1;
    for(const [,,,id,color] of paints.colors) {
      let shape=silhouette;
      if(layers.length){
        const field=blur(bin(mask,(a,i)=>+(a&&paints.ids[i]===id)),w,h,model.scene?6:5);
        shape=contours(bin(field,(v,i)=>+(v>.43*alpha[i]&&alpha[i]>.14)),
                       w,h,4.8,Math.max(9,paints.total*.00024),wobble);
      }
      layers.push({shape,color});
    }
    // All coarse layers are now paths. Reuse their scratch space for
    // high-resolution details, retaining only the alpha plane.
    const print=printPaths(model,alpha);
    const s=1360/Math.max(w,h);
    const width=Math.round(w*s+176),height=Math.round(h*s+176);
    return sheet(width,height,(ctx)=>{
      ctx.translate(88,88);ctx.scale(s,s);
      ctx.save();ctx.clip(silhouette,'evenodd');
      for(const layer of layers){
        ctx.fillStyle=layer.color;ctx.fill(layer.shape,'evenodd');
      }
      ctx.strokeStyle=inkColor;
      // Use quadratic joins to remove the pixel grid while retaining the
      // kinks in genuinely irregular edges.
      for(const {points,width,extra} of strokes){
        // Do not let a rough predicted stroke cross a finer printed mark.
        if(print&&points.reduce((sum,[x,y])=>sum+print.near[(y|0)*w+(x|0)],0)>.36*points.length)continue;
        const curve=new Path2D();
        curve.moveTo(...points[0]);
        for(let j=1;j<points.length-1;j++) {
          const [x,y]=points[j],[a,b]=points[j+1];
          curve.quadraticCurveTo(x,y,(a+x)/2,(b+y)/2);
        }
        curve.lineTo(...points.at(-1));
        ctx.lineWidth=width*pen;
        ctx.globalAlpha=extra ? .81 : 1;
        ctx.stroke(curve);
      }
      for(const {shape,color} of highlights){
        ctx.globalAlpha=1;ctx.fillStyle=color;ctx.fill(shape,'evenodd');
      }
      ctx.globalAlpha=1;
      if(black){
        ctx.fillStyle='#181518';ctx.fill(black,'evenodd');
        for(const [x,y,r] of glints){
          ctx.beginPath();ctx.arc(x,y,r,0,Math.PI*2);ctx.fillStyle='#fffcf5';ctx.fill();
        }
      }
      if(print){ctx.fillStyle=inkColor;ctx.fill(print.shape,'evenodd')}
      if(portraits)portraits(ctx);
      ctx.restore();
      ctx.lineWidth=pen*(model.scene?1.55:3.3);ctx.strokeStyle='#171619';ctx.stroke(silhouette);
    });
  }
  self.sketch=objectDrawing;
})();
