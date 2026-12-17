// Draw measured face features over the flat colour layers. The geometry
// follows the photographed head angle, gaze, eyelid opening and mouth.
'use strict';
(() => {
  const ink='#251c1d';
  function curve(points,closed=true){
    const p=new Path2D(),n=points.length;
    const mid=(a,b)=>[(a[0]+b[0])/2,(a[1]+b[1])/2];
    p.moveTo(...(closed?mid(points[n-1],points[0]):points[0]));
    for(let i=closed?0:1;i<(closed?n:n-1);i++){
      p.quadraticCurveTo(...points[i],...mid(points[i],points[(i+1)%n]));
    }
    if(closed)p.closePath();else p.lineTo(...points[n-1]);
    return p;
  }
  const dist=(a,b)=>Math.hypot(a[0]-b[0],a[1]-b[1]);
  const jaw=[127,234,93,132,58,172,136,150,149,176,148,152,377,400,378,379,365,397,288,361,323,454,356];
  const forehead=[389,251,284,332,297,338,10,109,67,103,54,21,162];
  function facePlan(points,model,mask){
    const {frame:[ox,oy,sx,sy],raw,w,h}=model;
    const p=points.map(([u,v])=>[ox+u*sx,oy+v*sy]);
    const size=dist(p[234],p[454]),length=dist(p[10],p[152]);
    if(size<25||length<size*.69||length>size*2.5)return;
    const pick=indices=>indices.map(i=>p[i]);
    const samples=[];
    for(const [x,y] of pick([50,101,205,187,4,197,168,151,425,330,280,411,36,266,116,345,117,346])){
      const xx=Math.round(x),yy=Math.round(y),i=yy*w+xx;
      if(xx<0||yy<0||xx>=w||yy>=h||!mask[i])continue;
      samples.push([raw[4*i],raw[4*i+1],raw[4*i+2]]);
    }
    if(samples.length<10)return;
    samples.sort((a,b)=>a[1]-b[1]);
    const [r,g,b]=samples[Math.floor(samples.length*.60)];
    const skin='rgb('+[r,g,b].join(',')+')';
    // On a turned head the far temple can project inside the visible eye.
    // Extend just that edge, tapering the correction down to the chin.
    for(const [side,corner,brow] of [[-1,33,70],[1,263,300]]){
      const offset=side*Math.min(size*.19,Math.max(0,
        side*(p[corner][0]-p[side<0?234:454][0])+size*.055,
        side*(p[brow][0]-p[side<0?127:356][0])+size*.018));
      const cheek=side<0?jaw.slice(0,11):jaw.slice(-11).reverse();
      cheek.forEach((id,i)=>{p[id][0]+=offset*Math.max(0,1-i/10)});
      const temple=side<0?forehead.slice(-5).reverse():forehead.slice(0,5);
      temple.forEach((id,i)=>{p[id][0]+=offset*(1-(i+1)/6)});
    }
    const upper=forehead.map(i=>{
      // Follow the skin/hair transition nearest the brow rather than
      // flattening bangs, hat edges or strong partings into the skin.
      const x=p[i][0],y=p[i][1],low=p[9][1],center=p[9][0];
      let u=x,v=y;
      for(let j=0;j<9;j++){
        const k=Math.round(v)*w+Math.round(u);
        if(raw[k*4+1]>g*.55||Math.abs(low-v)<.04*length)break;
        v+=(low-y)*.08;u+=(center-x)*.022;
      }
      return [u,v];
    });
    const zone=curve([...pick(jaw),...upper]);
    const scale=Math.max(.82,size/70);
    return {center:p[1],size,paint(ctx){
      ctx.save();
      const stroke=(shape,width=1.16,color=ink)=>{
        ctx.lineWidth=width*scale;ctx.strokeStyle=color;ctx.stroke(shape);
      };
      const fill=(shape,color)=>{ctx.fillStyle=color;ctx.fill(shape)};
      const path=(ids,closed=false)=>curve(pick(ids),closed);
      const dot=([x,y],radius,color)=>{
        ctx.beginPath();ctx.arc(x,y,radius,0,Math.PI*2);ctx.fillStyle=color;ctx.fill()
      };
      fill(zone,skin);
      stroke(path(jaw.slice(1,-1)),1.25);
      ctx.clip(zone);
      function eye(top,base,iris,brow){
        const upper=pick(top),lower=pick(base),a=upper[0],b=upper.at(-1);
        const width=dist(a,b),gap=dist(upper[3],lower[3]);
        if(width<size*.055)return;
        const shape=curve([...upper,...lower.slice(1,-1)]);
        if(gap>width*.11){
          fill(shape,'#fffdf8');
          const eyeCenter=[(a[0]+b[0])*.5,(upper[3][1]+lower[3][1])*.5];
          const glance=p[iris]||eyeCenter;
          const pupil=eyeCenter.map((v,j)=>v+Math.max(-.21*width,Math.min(.21*width,
            1.55*(glance[j]-v)+.073*(p[1][j]-(p[234][j]+p[454][j])*.5))));
          ctx.save();ctx.clip(shape);dot(pupil,width*.166,ink);
          if(width>10)dot([pupil[0]-width*.048,pupil[1]-width*.046],width*.032,'#fff');
          ctx.restore();
          stroke(curve(lower.slice(0,5),false),.60);
        }
        stroke(curve(upper,false),1.35);
        stroke(path(brow),1.54);
      }
      eye([33,246,160,159,158,157,133],[133,155,153,145,144,163,33],468,[70,63,105,66,107]);
      eye([263,466,387,386,385,384,362],[362,382,380,374,373,390,263],473,[300,293,334,296,336]);
      const turn=(p[1][0]-(p[234][0]+p[454][0])*.5)/size;
      if(Math.abs(turn)>.16){
        stroke(path([6,4,1,2]),.86);
        stroke(path(turn<0?[2,326,327]:[2,97,98]),.73);
      }else{
        const tip=[p[1][0],p[1][1]-length*.009];
        const a=[tip[0]-size*.068,tip[1]-size*.022];
        const b=[tip[0]+size*.068,tip[1]-size*.022];
        stroke(curve([a,[a[0],tip[1]+size*.018],tip,[b[0],tip[1]+size*.018],b],false),.92);
      }
      const mouth=path([61,40,37,0,267,270,291,321,314,17,84,91],true);
      const gap=dist(p[13],p[14]),width=dist(p[61],p[291]);
      if(gap>width*.085){
        fill(mouth,'#412423');
        const open=path([78,81,13,311,308,402,14,178],true);
        fill(open,'#e88e79');
        ctx.save();ctx.clip(open);
        const teeth=[78,81,13,311,308,402,14,178].map((n,i)=>{
          if(i<=4)return p[n];
          const center=p[[0,0,0,0,0,311,13,81][i]];
          return [.65*p[n][0]+.35*center[0],.65*p[n][1]+.35*center[1]];
        });
        fill(curve(teeth),'#fffefa');ctx.restore();
        stroke(mouth,.72);
      } else {
        fill(mouth,'#e58977');
        stroke(path([61,78,81,13,311,308,291]),1.05);
      }
      ctx.restore();
    }};
  }
  self.portraits=(model,mask)=>{
    if(!model.frame||!model.raw)return null;
    const faces=[];
    for(const f of model.faces){
      if(f.length<468)continue;
      const item=facePlan(f,model,mask);
      if(!item||faces.some(a=>dist(a.center,item.center)<.43*Math.min(item.size,a.size)))continue;
      faces.push(item);
    }
    return (ctx)=>{for(const face of faces)face.paint(ctx)};
  };
})();
