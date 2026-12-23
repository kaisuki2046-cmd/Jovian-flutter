// Face landmarks select sampling precision only. All colours and strokes
// come from the photograph, including any occlusion of the eyes or mouth.
'use strict';
(() => {
  // Where a fuzzy matte includes a strip of the backdrop, follow the
  // nearby colour break. Only move the outside edge if adjacent rows
  // agree and the entire strip matches the exterior. Leave occlusions alone.
  function trimFringe({w,h,scene,source:p},mask,focus){
    if(scene)return;
    const row=new Int32Array(h),start=new Int32Array(h);
    function distance(a,b){
      const r=p[4*a]-p[4*b],g=p[4*a+1]-p[4*b+1],z=p[4*a+2]-p[4*b+2];
      return (Math.abs(r)+2*Math.abs(g)+Math.abs(z))/4+Math.abs(r-g)+Math.abs(z-g);
    }
    for(const d of [1,-1]){
      const first=d>0?0:w-1;
      for(let y=0;y<h;y++){
        let i=y*w+first,x=0;
        while(x<w&&!mask[i]){i+=d;x++}
        start[y]=row[y]=x;
        if(x<5||x>w-36||(!focus[i+12*d]&&!focus[i+24*d]&&!focus[i+24*d-24*w]))continue;
        const ref=i-4*d;
        if(p[4*ref+3]<245||distance(i,ref)>49)continue;
        for(let j=1;j<28;j++){
          const k=i+j*d;
          if(!mask[k]||distance(k,ref)>116)break;
          if(distance(k,k+6*d)>46&&distance(k+6*d,ref)>110){
            row[y]=x+j+4;break;
          }
        }
      }
      for(let y=3;y<h-3;y++){
        const x=start[y];
        if(x<5||x>w-36)continue;
        let votes=0,sum=0,total=0;
        for(let j=Math.max(0,y-6);j<=Math.min(h-1,y+6);j++){
          if(row[j]<=start[j]||Math.abs(row[j]-x)>32)continue;
          const weight=8-Math.abs(y-j);
          sum+=row[j]*weight;
          total+=weight;
          if(weight>=5)votes++;
        }
        if(votes<3)continue;
        const target=Math.round(sum/total);
        if(target<=x||target>x+31)continue;
        let i=y*w+first+x*d;
        const ref=i-4*d;
        if(p[4*ref+3]<245||!mask[i+2*(target-x)*d]||x+2*(target-x)>=w)continue;
        for(let j=x;j<target&&mask[i]&&distance(i,ref)<133;j++,i+=d)mask[i]=0;
      }
    }
  }
  function precision({w,h,frame:[ox,oy,sx,sy],faces}){
    const focus=new Uint8Array(w*h);
    for(const face of faces){
      if(face.length<468)continue;
      const p=face.map(([x,y])=>[x*sx+ox,y*sy+oy]);
      const distance=(a,b)=>Math.hypot(p[a][0]-p[b][0],p[a][1]-p[b][1]);
      const span=Math.max(distance(234,454),distance(10,152)*.65);
      function mark(index,r,level){
        const [x,y]=p[index];
        for(let j=Math.max(0,Math.ceil(y-r));j<=Math.min(h-1,y+r);j++){
          const half=Math.sqrt(r*r-(j-y)**2);
          for(let i=Math.max(0,Math.ceil(x-half));i<=Math.min(w-1,x+half);i++){
            const k=j*w+i;
            focus[k]=Math.max(focus[k],level);
          }
        }
      }
      mark(168,span*.78,1);
      mark(6,span*.33,2);
      for(const id of [33,159,133,362,386,263,61,13,291,1,168,105,334])mark(id,Math.max(6,span*.148),2);
    }
    return focus;
  }

  // At 2x, look for actual local peaks and valleys, not expected
  // colours or shapes. Group the evidence before fitting a closed curve.
  function detailPaint({closeup:p,w,h},focus,mask,contours,regions){
    const W=w*2,H=h*2,N=W*H,gray=new Uint8Array(N),tags=new Uint8Array(N);
    for(let i=0;i<N;i++)gray[i]=(p[4*i]+2*p[4*i+1]+p[4*i+2])>>2;
    const offsets=[3,3*W,2*W+2,2*W-2,7,7*W,5*W+5,5*W-5,12,12*W,8*W-8,8*W+8];
    for(let k=0;k<focus.length;k++){
      const x=k%w,y=k/w|0;
      if(focus[k]!==2||!mask[k]||x<7||y<7||x>=w-7||y>=h-7)continue;
      for(let dy=0;dy<=1;dy++)for(let dx=0;dx<=1;dx++){
        const i=(y*2+dy)*W+2*x+dx;
        const l=gray[i];
        let dark=0,light=0;
        for(const d of offsets){
          const a=gray[i-d],b=gray[i+d];
          dark=Math.max(dark,Math.min(a,b)-l);
          light=Math.max(light,l-Math.max(a,b));
        }
        const sat=Math.max(p[4*i],p[4*i+1],p[4*i+2])-Math.min(p[4*i],p[4*i+1],p[4*i+2]);
        if(l>56&&light>23+sat*.38)tags[i]=2;
        else if(l<135&&dark>19+l*.39)tags[i]=1;
      }
    }
    const result=[];
    regions(tags,W,H,queue=>{
      const count=queue.length,id=tags[queue[0]];
      if(count<(id===2?6:13))return;
      let l=W,t=H,r=0,b=0,R=0,G=0,B=0;
      for(const k of queue){
        const x=k%W,y=k/W|0;
        l=Math.min(l,x);t=Math.min(t,y);r=Math.max(r,x);b=Math.max(b,y);
        R+=p[k*4];G+=p[k*4+1];B+=p[k*4+2];
      }
      const lum=(R+2*G+B)/(4*count);
      if(id===2&&lum>180&&Math.max(R,G,B)-Math.min(R,G,B)>26*count)return;
      const width=r-l+1,height=b-t+1,patch=new Uint8Array(width*height);
      for(let j=0;j<count;j++){
        const k=queue[j];patch[((k/W|0)-t)*width+k%W-l]=1;
      }
      const shape=contours(patch,width,height,3.3,3,(x,y)=>[(x+l)*.5,(y+t)*.5]);
      const color=[R,G,B].map(c=>Math.round(id===1?c/count*.62:Math.min(255,c/count+Math.min(41,(255-c/count)*.37))));
      result.push({shape,color:'rgb('+color.join(',')+')'});
    });
    return result;
  }

  self.portraits=(model,mask,{contours,centreline,eachStroke,regions,fair,traceBends})=>{
    const {w,h,lines,source}=model,n=w*h;
    const focus=precision(model);
    trimFringe(model,mask,focus);
    const light=new Uint8Array(n),edge=new Uint8Array(n);
    for(let i=0;i<n;i++)light[i]=(source[4*i]+2*source[4*i+1]+source[4*i+2])>>2;
    for(let i=4*w;i<n-4*w;i++){
      if(!mask[i]||i%w<4||i%w>=w-4||!mask[i-3]||!mask[i+3]||!mask[i-3*w]||!mask[i+3*w])continue;
      if(lines[i]>=.38||focus[i]===2)continue;
      let contrast=0;
      for(const d of [3,3*w,2*w-2,2*w+2]){
        const a=light[i-d],b=light[i+d];
        contrast=Math.max(contrast,Math.abs(a-b),Math.abs(a-light[i]));
      }
      if(contrast>(focus[i]?25:9))edge[i]=1;
    }
    const strokes=new Path2D();
    eachStroke(centreline(edge,w),w,indices=>{
      if(indices.length<(focus[indices[0]]?8:12))return;
      const points=indices.map(k=>[k%w+.5,(k/w|0)+.5]);
      const path=fair(points,.93);
      strokes.moveTo(...path[0]);traceBends(strokes,path);
    });
    const accents=detailPaint(model,focus,mask,contours,regions);
    return {focus,draw(ctx,pen){
      ctx.strokeStyle='#211d1e';
      ctx.lineWidth=pen*2.08;ctx.stroke(strokes);
      for(const {shape,color} of accents){ctx.fillStyle=color;ctx.fill(shape,'evenodd')}
    }};
  };
})();
