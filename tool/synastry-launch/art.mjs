// Each drawing is centered at the origin. p = vertical travel, u = closure.
// Lengths are logical pixels on the 390 pt review phone.
const join = (n, fn) => Array.from({length:n}, (_,i)=>fn(i)).join('');
const pair = fn => [-1,1].map(fn).join('');
const turn = (a,art) => `<g transform="rotate(${a})">${art}</g>`;
const at = (x,y,art,s=1,sy=s) => `<g transform="translate(${x} ${y}) scale(${s} ${sy})">${art}</g>`;
const fade = (a,art) => `<g opacity="${Math.max(0,Math.min(a,1))}">${art}</g>`;
const color = x => x === 'none'||x[0]==='#' ? x : 'url(#'+x+')';
const style = (fill, stroke, w) => ` fill="${color(fill)}"`+(stroke?` stroke="${color(stroke)}" stroke-width="${w}"`:'');
const path = (d,f='none',s,w=1) => `<path d="${d}"${style(f,s,w)}/>`;
const line = (d,s,w=1)=>path(d,'none',s,w);
const dot = (x,y,r,f,s,w=1) => `<circle cx="${x}" cy="${y}" r="${r}"${style(f,s,w)}/>`;
const oval = (x,y,w,h,f,s,b=1) => `<ellipse cx="${x}" cy="${y}" rx="${w}" ry="${h}"${style(f,s,b)}/>`;
const box = (x,y,w,h,r,f,s,b=1) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}"${style(f,s,b)}/>`;
const stops = colors => colors.split(' ').map((c,i,a)=>{
  const [hex,offset,op]=c.split('/');
  return `<stop offset="${offset??i/(a.length-1)}" stop-color="#${hex}" stop-opacity="${op??1}"/>`;
}).join('');
const linear=(id,c,dir='x1="0" y1="0" x2="0" y2="1"')=>`<linearGradient id="${id}" ${dir}>${stops(c)}</linearGradient>`;
const radial=(id,c,x=.5,y=.5,r=.5)=>`<radialGradient id="${id}" cx="${x}" cy="${y}" r="${r}">${stops(c)}</radialGradient>`;
const slant='x1=".2" y1="0" x2=".78" y2="1"';
const horizontal='x1="0" x2="1" y1=".5" y2=".5"';
export const finishes = [
  linear('brass','e5ba7b fff4c9/0.13 b27a45/.34 f4d9a1/.58 fff3d2/.72 a56f3a/.92 ebc27d',slant),
  linear('metal','a6774b/0 eebc76/.08 fff7d3/.26 dba362/.49 a46d3c/.53 f4c37d/.76 fff1cb/.93 bd854b/1',horizontal),
  linear('fine','ffffef fff9d3/.32 e9be7b/.67 fce8bd'),
  linear('clay','fffefe f9f6fe/.4 e0d6ee/.92 c5b6d9'),
  linear('edge','8569a5 b9a5d0/.04 f2ebff/.21 b79fd4/.53 9b81af/.7 e7ddf4/.86 9479ac',horizontal),
  linear('wall','a392bc/0 e8e0f5/.09 bbaacf/.23 9883b3/.68 cebfdf/.93 9276ab',horizontal),
  linear('lilac','f8ebff d5bcef/.48 ba96df/.88 9972c6'),
  linear('enamel','b798ec/0 9975d3/.22 794eb8/.64 533297/.96'),
  linear('side','482768/0 9969be/.14 664097/.4 4e2b7c/.73 9d76c6/.96 5c3c92',horizontal),
  linear('hole','503271 877199/.22 b79ccc/.5 efddff'),
  radial('purple','f9edff c79df6/.17 a071da/.36 7644bb/.6 472176/.79 a77ad8/.96',.35,.24,.81),
  radial('violet','ccb0fa 9264d3/.41 693eae/.75 4f2a8c/.91 7850ac',.38,.18,.86),
  radial('ice','ffffff/0 f5efff/.19 e8def7/.44 ad91cb/.67 eddefa/.84 b197c2',.34,.24,.82),
  radial('pearl','ffffff/0 fffefe/.14 f7effb/.38 d0bada/.62 b09bc2/.71 fff7ed/.88',.36,.27,.84),
  radial('shade','39205d/0/.5 432765/.46/.3 543669/.79/.11 42295e/1/0'),
  radial('shine','fffceb/0/1 fff5ea/.4/.68 eaceff/1/0'),
  linear('gloss','ffffff/0/.85 ffffff/.55/.22 ffffff/1/0'),
].join('');
const glow=(x,y,r,op=1)=>fade(op,dot(x,y,r,'shine'));
const shadow=(x,y,w,h,alpha=.55)=>fade(alpha,oval(x,y,w,h,'shade'));
const star=(x,y,r,fill='fine',aspect=.82)=>at(x,y,path('M0 -1 Q.09 -.12 1 0 Q.1 .09 0 1 Q-.09 .1 -1 0 Q-.08 -.1 0 -1Z',fill),r*aspect,r);
const arc=(r,a,b)=> {
 const pt = d=>[r*Math.cos(d*Math.PI/180),r*Math.sin(d*Math.PI/180)].join(' ');
 return `M${pt(a)} A${r} ${r} 0 ${b-a>180?1:0} 1 ${pt(b)}`;
};
function pearl(x,y,r,kind='pearl') {
 return at(x,y,dot(0,0,19.6,kind,kind==='purple'?'#8050b4':'#b49bbd',.5)
  +fade(.66,path('M-15 -6 Q-10 -19 4 -16 C12 -14 11 -9 4 -9 Q-5 -10 -12 -3 Q-16 0 -15 -6','gloss'))
  +oval(-7,-11.5,3.4,1.65,'#ffffff')+fade(.69,line(arc(17,26,85),'#fffaed',1.05))
  +fade(.6,dot(-12,-7,1,'#fff')),r/20);
}
const seat=(x,y,r,kind='purple')=>at(x,y,dot(0,1,r+2,'#674173')+dot(0,0,r+2,'brass')+dot(0,0,r+.6,'#694973')+pearl(0,0,r,kind));
const spark=(u,r=10)=>u>.04?fade(u,glow(0,0,r*1.8,.8)+star(0,0,r*(.65+.35*u),'#fff')):'';
const arrows=(dx,y,c='#775390',size=1)=>pair(s=>at(dx*s,y,line('M3 -4 L-1 0 L3 4',c,2),size*s,size));
const ring=(x,y,r,c,w=3)=>dot(x,y,r,'none',c,w);
function links(distance, r=13.5, w=3.1, color='fine'){
 const d=distance;
 return pair(s=>ring(d*s,1.35,r,'#4d2a7a',w+1))+
  pair(s=>ring(d*s,0,r,color,w))+
  at(-d,0,line(arc(r,-75,-12),'#694389',w+1.8)+line(arc(r,-83,-8),color,w))+
  at(d,0,line(arc(r,103,168),'#694389',w+1.8)+line(arc(r,95,177),color,w));
}
// Guilloché crown and a pair of inlaid rings.
function seal(p,u) {
 const z=3.15*p;
 const base=shadow(0,27,55,25,.58)+shadow(0,32,44,15,.62)+dot(0,3,37.5,'metal','#986043',1)
  +dot(0,1,37.2,'brass')+dot(0,1,34.3,'#492d65')+ring(0,1,36.1,'fine',.65);
 const face=join(2,i=>dot(0,1.4-i,33.35,'side'))+dot(0,-1.5,33.45,'brass','#86506e',.6)
  +dot(0,-1.5,31.7,'violet','#fff1c9',.68)
  +join(60,i=>turn(i*6,line('M0 -30 L0 '+(i%5?'-28.6':'-27.4'),'#eed4ad',i%5?.57:.93)))
  +ring(0,0,26.6,'#eed3ab',.54)+fade(.61,path('M-28 -10 Q-18 -37 12 -29 Q24 -23 25 -15 Q-8 -24 -28 -6Z','gloss'))
  +links(10-u*3.7,13.2,3)+star(0,-17,4.25)+star(0,17,3.15)+spark(u);
 return base+at(0,-2.8+z,face,1-p*.012);
}
// The ceramic track has end stops. Both marbles nest in its center.
function track(p,u) {
 const trough=shadow(0,20,85,15,.59)+box(-70,-23,140,51,25.5,'wall','#b299c8',.7)
  +box(-70,-26,140,50,25,'clay','#bba4d3',.8)+box(-68.7,-24.6,137.4,46,23,'none','#fff',1)
  +box(-62,-19,124,38,19,'hole','#fcf7ff',1.6)+box(-60,-17.2,120,33,16.5,'#e0d5ee','#765592',.6)
  +line('M-39 1 H39','#c5b3d9',1.4)+line('M-39 2 H39','#f9f3ff',1.3)+arrows(12,0,'#815da8')
  +star(0,0,5,'#9770b5');
 const x=38-24*u;
 return trough+pair(s=>at(x*s,1.9*p,shadow(0,13,26,11,.92)+pearl(0,-3,19.6,s===1?'pearl':'purple'),1-p*.045))+
  at(0,-2,spark(u,12));
}
// Dark and light porcelain puzzle pieces. The tongue matches the cutout.
function puzzle(p,u) {
 const a='M-44 -25 H-3 Q0 -25 0 -22 V-10 C0 -6 3 -7 6 -8 A8.6 8.6 0 1 1 6 8 C3 7 0 6 0 10 V22 Q0 25 -3 25 H-44 Q-51 25 -51 18 V-18 Q-51 -25 -44 -25Z';
 const b='M44 -25 H4 Q1 -25 1 -22 V-10 C1 -7 3 -8 6 -9 A9.7 9.7 0 1 1 6 9 C3 8 1 7 1 10 V22 Q1 25 4 25 H44 Q51 25 51 18 V-18 Q51 -25 44 -25Z';
 const d=12.5*(1-u);
 const plank=(left)=>{
  const shape=left?a:b;
  const mask=left?'#6b469f':'#a394bc';
  const top=left?'enamel':'clay';
  const chord=left?'M-43 -13 Q-18 -31 -8 -13 M-43 13 Q-18 31 -8 13':'M43 -13 Q18 -31 9 -13 M43 13 Q18 31 9 13';
  const x=left?-26:32;
  return at(left?-d:d,0,at(0,4,path(shape,left?'side':'wall',mask,.9))+
    at(0,-2+p*3.9,path(shape,top,mask,1)+at(0,0,path(shape,'none','#fffbf4',.8),.96,.94)
      +fade(.55,line(chord,left?'#f8debe':'#a080ca',.75))+
      star(x,0,9,left?'fine':'enamel')+dot(x,0,1.6,left?'#8b5eb8':'#fff')+
      (left?star(-35,-6,3,'fine'):star(40,6,3,'enamel'))));
 };
 return shadow(0,23,78,13)+plank(false)+plank(true)+at(9,0,spark(u,8));
}
// The halves of a cut pearl are mounted on separate articulated leaves.
function lily(p,u){
 const z=4*p;
 const leaves=pair(i=>at(0,23,
  turn(-u*17,
   path('M2 2 Q41 10 68 -33 Q47 -13 22 -17Z','side','brass',2)
   +path('M2 -1 C8 -24 42 -16 69 -38 C54 1 27 4 2 -1Z',i===1?'lilac':'enamel','brass',1.3)
   +line('M5 -1 Q49 -11 63 -31 M33 -12 L47 -22 M44 -16 L55 -17','fine',.87)
   +path('M4 -8 C11 -27 36 -30 47 -51 Q53 -15 18 -6Z',i===1?'enamel':'lilac','brass',1.25)
   +line('M12 -9 Q40 -28 46 -46','fine',.95)),i,1));
 const split=pair(i=>at(i*12*(1-u),-9+z+3*u,turn(18,at(0,0,
     path('M0 -22 A22 22 0 0 1 0 22Z','metal','#af7e6b',1)
    +path('M.3 -20 A20 20 0 0 1 .3 20Z',i<0?'purple':'pearl','fine',.72)
    +line('M4 -17 Q15 -14 16 -3','gloss',2.8)
    +line('M4 -13 L12 0 L4 13',i<0?'#e7d7ff':'#b9a1ca',.75),i,1))));
 return shadow(0,23,66,17,.63)+leaves+pair(i=>at(0,23,turn(21*(1-u),
  box(-3,-31,6,32,2,'brass')),i,1))+split+
  pair(i=>at(0,24,turn(-u*17,path('M0 4 Q4 -15 42 -15 Q29 1 0 4Z','violet','brass',1.45)+line('M2 2 L36 -13','fine',1)),i,1))
  +seat(0,21+z,7.6,'pearl')+star(0,21+z,4.7,'enamel')+at(0,-7,spark(u,8));
}

// Two polished jade arcs slide along a gilt crosspin.
function locket(p,u){
 const d=12*(1-u);
 const D='M0 -34 A34 34 0 0 1 0 34 V12 A12 12 0 0 0 0 -12Z';
 const piece=i=>at(i*d,-2+p*3,at(0,3,path(D,i===1?'edge':'side','#8b719f',.9))+
   path(D,i===1?'ice':'violet','brass',1.5)+
   line(arc(30,-85,85),i===1?'#fffdf0':'#e3ceff',.78)+
   line(arc(27,-81,82),i===1?'#b393be':'#c5a5ed',.55)+
   path('M3 -30 A30 30 0 0 1 28 -9 Q18 -19 4 -16Z','gloss')+
   dot(20,0,4.8,'brass')+dot(20,0,3.55,i===1?'violet':'pearl')+
   pair(j=>at(0,0,path('M17 6 Q19 14 9 21 Q15 10 13 9Z',i===1?'#ad92c6':'fine'),1,j)),
   i,1);
 return shadow(0,26,62,18,.62)+box(-27,-5,54,11,3,'metal','#906579')+pair(piece)
   +at(0,-3+5*p,seat(0,0,11.5,'pearl')+star(0,0,7.3,'enamel')+dot(0,0,1.8,'fine')+spark(u,6));
}
// Silk passes over and under the opposite loop, through a jeweled slide.
function knot(p,u){
 const w=1-.24*u;
 const loop='M-6 0 C-24 -18 -44 -33 -61 -17 C-82 3 -57 37 -31 15 L-6 0';
 const silk=(a,b)=>line(a,'#503277',11.3)+line(a,b,9.3)+at(0,-1.8,line(a,'#e4c7ff',1.7))+at(0,2,fade(.6,line(a,'#724590',1.1)));
 const clasp=turn(45,box(-18,-18,36,36,7,'metal','#704782',1.2)
  +box(-15,-15,30,30,5,'brass','#fff9ce',.78)+box(-12.5,-12.5,25,25,4,'violet','#844f45',1.5)
  +pair(i=>dot(14*i,0,1.15,'#fff8de')+dot(0,14*i,1.15,'#fff8de')))+star(0,0,10,'fine')+star(0,0,4,'#fff');
 return shadow(0,18,83,20,.58)+pair(i=>at(0,1,silk(loop,i===-1?'lilac':'enamel'),w*i,1+.08*u))
  +pair(i=>at(0,2,silk('M-38 19 C-20 13 4 -28 36 -20',i===-1?'lilac':'enamel'),w*i,1))
  +shadow(0,8,36,25,.73)+at(0,p*4-3,clasp,1-.06*p)+spark(u);
}
// Paired transparent star charts under a riveted slide.
function book(p,u){
 const shift=29*(1-u);
 const panel=i=>at(i*shift,0,turn(i*(1-u)*12,
   box(-27,-36,54,70,5,'none','#a696b8',2.7)
  +fade(.73,box(-27,-37,54,70,5,i===1?'violet':'enamel','fine',2.5))
  +box(-24,-34,48,64,3,'none','#ffedc3',.8)
  +fade(.42,path('M-22 -32 H22 L-22 2Z','gloss'))
  +fade(.78,ring(0,-5,20,'#eee4ff',.65))
  +line(i<0?'M-17 4 L-10 -15 L4 -6 L13 -17':'M-12 8 L4 -6 L15 4 L9 14','#fff4d4',1.4)
  +(i<0?star(-17,4,4)+star(-10,-15,6)+star(13,-17,3):star(-12,8,4)+star(15,4,5)+star(9,14,3))
  +star(4,-6,4,'#fff')+dot(-6,-22,1,'#fff')+dot(18,11,1,'#fff')
  +line('M-12 20 H12 M-7 23 H7','#fff1c7',.94)));
 return shadow(0,31,73,14)+box(-56,20,112,13,5,'metal','#ab8195')+pair(panel)
  +box(-31,22,62,7,3,'brass','#b29289',.7)+arrows(21,25,'#6d468e',.7)
  +seat(0,23+p*4,11,'purple')+star(0,23+4*p,6,'fine')+at(4,-6,spark(u,12));
}
// Two opposing halves travel down a mechanical key bed.
function keys(p,u){
 const base=shadow(0,24,83,15,.67)+box(-67,-25,134,55,14,'wall','#9e88ad',1)
  +box(-67,-29,134,55,14,'clay','#b7a6cf',1)+box(-62,-24,124,46,10,'hole');
 const half=i=>at(i*(29-4*u),p*4-1,box(-25,-23,50,47,8,i===1?'side':'wall','#664979',1)
   +box(-25,-28+2*p,50,46,9,i===1?'enamel':'clay',i===1?'#5b3494':'#b396c4',.65)
   +box(-23.7,-26.7+2*p,47.4,43.3,8,'none',i===1?'#cdb1ff':'#fff',.9)
   +at(0,-5+p*2,at(0,0,line('M-7 -10 L3 0 L-7 10',i===1?'fine':'enamel',4)
     +line('M2 -6 L8 0 L2 6',i===1?'fine':'enamel',2.4),-i,1)));
 return base+pair(half)+at(0,-5,spark(u,14));
}
// A shallow spring-loaded porcelain bar. Two inlaid paths meet at a stone.
function confluence(p,u) {
 const trails=pair(i=>at(0,0,
   line('M-64 0 C-54 -23 -24 20 0 0 M-64 0 C-49 21 -23 -21 0 0','brass',1.36)
   +line('M-58 1 Q-44 -11 -27 0 T0 0','#fff4c8',1.1)
   +at(-54+34*u,-2*Math.sin(2*Math.PI*u),seat(0,0,5.7,i>0?'pearl':'purple')),i,1));
 return shadow(0,21,93,16,.65)+box(-79,-22,158,50,25,'metal','#93728d',1)
  +box(-79,-26,158,50,25,'brass','#b7a0c7',.8)+box(-76,-23,152,44,22,'#57386f')
  +at(0,-3+p*3,box(-75,-22,150,44,22,'violet','fine',1.1)+box(-71,-18,142,36,18,'none','#c09adc',.6)
   +trails+arrows(29,0,'#fff1c9',.82))+at(0,-4+p*6,
  seat(0,0,18,'pearl')+star(0,0,13,'enamel')+star(0,0,5,'fine')+spark(u));
}
export const drawings = {locket,confluence,seal,puzzle,book,track,knot,lily,keys};
export function picture(key,p=0,u=0,tag=key) {
 const body=drawings[key](p,u);
 const prefix = str=>str.replace(/url\(#/g,'url(#'+tag+'-').replace(/id="/g,'id="'+tag+'-');
 return `<svg xmlns="http://www.w3.org/2000/svg" width="196" height="112" viewBox="-98 -56 196 112" aria-hidden="true" stroke-linecap="round" stroke-linejoin="round"><defs>${prefix(finishes)}</defs>${prefix(body)}</svg>`;
}

