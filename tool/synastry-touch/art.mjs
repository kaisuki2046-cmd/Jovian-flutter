// Hand-drawn hardware in a 196 × 112 point stage. p = travel, u = linkage.
const S=(color)=>color[0]==='@'?`url(#${color.slice(1)})`:color;
const fixed=v=>Math.round(v*100)/100;
const attrs=(f,s,w,a)=>`fill="${S(f)}"${s?` stroke="${S(s)}" stroke-width="${w}"`:''}${a!==1?` opacity="${fixed(a)}"`:''}`;
const oval=(x,y,rx,ry,f,s='',w=1,a=1)=>`<ellipse cx="${x}" cy="${fixed(y)}" rx="${fixed(rx)}" ry="${fixed(ry)}" ${attrs(f,s,w,a)}/>`;
const dot=(x,y,r,...args)=>oval(x,y,r,r,...args);
const rect=(x,y,w,h,r,f,s='',sw=1,a=1)=>`<rect x="${fixed(x)}" y="${fixed(y)}" width="${fixed(w)}" height="${fixed(h)}" rx="${r}" ${attrs(f,s,sw,a)}/>`;
const path=(d,f='none',s='',w=1,a=1)=>`<path d="${d}" ${attrs(f,s,w,a)}/>`;
const line=(d,s,w=1,a=1)=>path(d,'none',s,w,a);
const g=(m,ink,a=1)=>`<g transform="${m}" opacity="${fixed(a)}">${ink}</g>`;
const tr=(x,y,ink,a=1)=>g(`translate(${fixed(x)} ${fixed(y)})`,ink,a);
const multi=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
const both=fn=>fn(1)+g('translate(196) scale(-1 1)',fn(-1));
const mir=ink=>both(()=>ink);
const shade=(x,y,w,h,strength=.65)=>oval(x,y,w,h,'@shadow','',1,strength);
const glint=(x,y,w,h,strength=1)=>oval(x,y,w,h,'@glow','',1,strength);
const gradients={
 shadow:'403057cc 57426967 614b7c00',glow:'ffffffed ffffff66 ffffff00',
 pearl:'ffffff fefdfc f4f0f7 e4dfeb',bone:'e6dfdf fffef9 fff8ef f1e2d7',porcelain:'ffffff f5f4fc e7e5ef d5d2e3',
 edge:'aaa1bc d2cbe1 e1dcec b1a8c8 887e9c',rim:'b2a9c5 ffffff d0ccda 9c94b3 f1edf8',
 silver:'524d64 948da3 f9f9fd cbc6d9 918da9 d6d3e7 ffffff 948ba9 554f67',nickel:'fffefd ddd8e4 8e899f 696479 edeaf4 9695aa',
 chrome:'332e43 6c6681 c6c4d7 fbfaff 9c96b2 655f7a 4a455d b1aec6 fbfaff b2a9be 585064 383245',
 brass:'66412e b57e4d ffe2ae fff5d9 e4b889 b58655 f5dda2 fffeeb ca945e 89533d',
 ink:'57526f 34304e 211e36',cavity:'1d172b 302746 524863 827b96',black:'3d3958 131024 2a253b 1c182f 0f0b1e',
 grape:'c5b0ff 9577e4 805ccf 6744b5',lilac:'f8f5ff ede6ff c6b5ef',plum:'342052 6534aa 9068d5 6c44bd 462474 2d184e',
 candy:'f9dfef e7a3cb c25994 982863',rose:'722961 a73977 df82aa ca508e 872969',honey:'fff3ca ffda7a ff995a e57247',
 mint:'cbfff4 84dcca 5ab4ad 328f95',aqua:'284562 4394a2 66bfc4 408a9c 315475',
 glass:'fafaff bdadf5 8964dd 5833ac 8d65eb bfa8ff',guava:'fffdf9 ffc6bd e77c9a ce4277 ac2a6c e8668c',
 plumglass:'f9e7ff c49bfa 9864e7 7037be 50228d ba83ff',steel:'ffffff e1e0f0 c4bfde 797599 4a445c 8a84a2',
 satin:'c4b5f7 846adb 6741bc 5632a5',nacre:'fffefa f1edfb d4c9e8 9a85be c3afed',
 bell:'ffffff f4f3ff ded8ee aba3c3 847899 b2a8d6 f6f2ff',
};
const radial=['shadow','glow','glass','guava','plumglass','steel','nacre','bell'];
const across=['silver','chrome','brass','plum','rose','aqua','black'];
function gradient(name){
 const colors=gradients[name].split(' '), type=radial.includes(name)?'radialGradient':'linearGradient';
 const props=radial.includes(name)?name==='glow'||name==='shadow'?'':`cx=".36" cy=".19" r=".84"`:across.includes(name)?'x2="1" y2="0"':'x2="0" y2="1"';
 return `<${type} id="${name}" ${props}>${colors.map((c,i)=>`<stop offset="${i/(colors.length-1)}" stop-color="#${c.slice(0,6)}"${c.length===8?` stop-opacity="${parseInt(c.slice(6),16)/255}"`:''}/>`).join('')}</${type}>`;
}
function picture(id,p=0,u=0,prefix=id){
 const art=drawings[id](p,u), ids=new Set(Array.from(art.matchAll(/url\(#([a-z]+)\)/g),m=>m[1]));
 const defs=Array.from(ids,gradient).join('');
 return `<svg xmlns="http://www.w3.org/2000/svg" width="196" height="112" viewBox="0 0 196 112" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><defs>${defs.replaceAll('id="',`id="${prefix}-`)}</defs>${art.replaceAll('url(#',`url(#${prefix}-`)}</svg>`;
}
const sheen=(x,y,w,h,a=1)=>g(`translate(${x} ${y}) scale(${w/40} ${h/25})`,
 path('M-36 -7 C-30 -22 -15 -24 3 -23 C-10 -22 -27 -17 -32 -6 Q-36 -3 -36 -7Z','#fff','',1,.73)+
 oval(-19,-16,7,2.3,'white','',1,.76)+oval(22,17,10,1.6,'#fff','',1,.26),a);
function pair(x,y,r,u,base='#faf9ff',other='#ede1ff',core='#fff'){
 const l=r*(.72-.72*u),a=Math.acos(l/r),h=Math.sin(a)*r;
 return tr(x,y,dot(-l,0,r,base,'',1,.92)+dot(l,0,r,other,'',1,.86)+
 path(`M0 ${-h} A${r} ${r} 0 0 1 0 ${h} A${r} ${r} 0 0 1 0 ${-h}`,core));
}
const inwards=(x,y,gap,color='#fff',opacity=1)=>tr(x,y,[-1,1].map(t=>g(`scale(${t} 1)`,line(`M${gap+4} -4 l-4 4 4 4`,color,2.5))).join(''),opacity);
const barrel=(x,y,w,h,ry,f,outline='')=>path(`M${x-w} ${y} h${w*2} v${h} a${w} ${ry} 0 0 1 ${-2*w} 0Z`,f,outline,.75);
const screw=(x,y,r=2)=>dot(x,y+1,r+.5,'#fff','',1,.52)+dot(x,y,r,'@nickel','#706986',.6)+line(`M${x-1} ${y+1}l2 -2`,'#706986',1);
const wire=(d,w=4,color='@silver')=>line(d,'#382e4a',w+1)+line(d,color,w)+tr(0,-.7,line(d,'#fffeff',.65,.7));
const base=(y,w,ry,h=7,top='@porcelain',side='@silver',stroke='#988aa9')=>
 shade(98,y+ry+h-1,w*1.37,10,.47)+shade(98,y+ry+h-2,w,6,.5)+barrel(98,y,w,h,ry,side,stroke)+oval(98,y,w,ry,top,stroke,.7)+oval(98,y,w-1.3,ry-1,'none','white',.85,.8);

function space(p,u) {
 const down=11*p;
 return shade(98,82,96,15,.5)+rect(14,37,168,47,16,'@edge','#a69ebd',1)+rect(14,31,168,49,16,'@pearl','#c8c1d6')+
 rect(18,34,160,43,13,'@cavity')+rect(20,35,156,41,12,'#ba9bff','',1,.86*u)+
 mir(rect(37,45,18,28,3,'@chrome')+rect(36,65,20,4,2,'@silver'))+
 shade(98,71,80,8,.85-.5*p)+
 tr(0,down,rect(22,30,152,43-8*p,11,'@plum','#382756',.9)+rect(22,31,152,41-8*p,11,'#3d1b78','',1,.24)+
 path('M22 49V39Q22 27 36 27H160Q174 27 174 39V49Q174 62 162 62H34Q22 62 22 49Z','@satin','#674abb',.85)+
 rect(23,26,150,35,10,'@grape','#8968cd',.75)+rect(24,27,148,33,9,'none','white',1,.47)+line('M30 30Q63 26 101 29','#fff',1,.47)+
 pair(98,43,8.6,u,'#fff','#dcd3ff','#5a35ad')+dot(98,43,8.6*u,'white','',1,u*u)+
 inwards(98,43,23-9*u,'#fff',.83)+
 line(`M${68+10*u} 43h-18 M${128-10*u} 43h18`,'white',1.5,.67)+
 line(`M${91-33*u} ${67-4*p}H${105+33*u}`,'#dfd0ff',2.3,.5+.5*u));
}
function coil(p,u){
 const y=30+15*p;
 const dy=(81-y)/4;
 const spring=multi(4,i=>{
  const yy=y+dy*i;
  return line(`M116 ${yy} C116 ${yy-4} 80 ${yy+dy/2-6} 80 ${yy+dy/2}`,'#5a516e',4.5);
 });
 const front=multi(4,i=>{
  const yy=y+dy*i;
  return wire(`M80 ${yy+dy/2} C80 ${yy+dy/2+7} 116 ${yy+dy+6} 116 ${yy+dy}`,3.7);
 });
 return base(81,40,12,5)+oval(98,80,29,8,'@cavity')+oval(98,80,27,6,'#b397ff','',1,u)+
 spring+barrel(98,27,9,56,4,'@plum')+barrel(98,64,12,19,3,'@chrome')+front+
 tr(0,y-30,barrel(98,21,34,11,11,'@plum','#422768')+
 oval(98,21,34,11.6,'@grape','#60419b',1)+oval(98,21,32.5,10.3,'none','#fff',1,.62)+
 g('translate(98 20) scale(1 .52)',pair(0,0,8,u)+inwards(0,0,17-6*u,'#fff')));
}
function arcade(p,u){
 const k=13*p;
 return base(59,52,32,5,'@pearl','@edge','#aea6c1')+
 oval(98,58,46,28,'@cavity')+oval(98,59,43,27,'@plum')+oval(98,59,44,27,'#a681ff','',1,u)+
 tr(0,k,barrel(98,41,39,16-k,24,'@plum','#502385')+oval(98,40,39,24,'@plumglass','#632da1',1)+
 oval(98,40,36,21,'none','#f6c8fc',1,.44)+sheen(98,40,38,24,.87)+
 line('M74 54C86 63 112 62 125 51','#ffc9ff',1.2,.67)+
 g('translate(98 39) scale(1 .85)',pair(0,1,10,u,'#5c208b','#67319b','#501283')+pair(0,0,10,u,'#fff','#e3d8ff','#fffce8')+inwards(0,0,22-8*u,'white',.94)))+
 mir(tr(25*u,4*u,dot(73,84,2.6,'#8556d9')+dot(73,83.5,1.3,'#d5b2ff')));
}
function instant(p,u){
 const y=9*p, drop=36*u;
 return shade(98,86+drop*.31,70,10,.43)+
 rect(42,33,112,52,14,'@edge','#a397ae')+rect(42,29,112,50,13,'@bone','#c8b8b2')+
 rect(43.5,30,109,46,12,'none','white',1,.82)+
 rect(59,28,78,17,8,'@cavity')+
 tr(0,y,rect(64,13,68,28-6*p,9,'@rose','#8d3854')+rect(64,10,68,22,8,'@candy','#be4861',.75)+
 line('M67 16Q69 11 75 11H120','white',1.5,.72)+
 inwards(98,21,16-8*u)+pair(98,21,5.7,u))+
 rect(52,52,92,12,6,'@edge','#fefdfd',1.6)+rect(55,54,86,8,4,'@cavity')+
 multi(3,i=>dot(133+i*5,44,1.5,['#fb9e72','#dc77a1','#9b88d3'][i]))+
 '<svg x="50" y="58" width="96" height="54" viewBox="50 58 96 54" overflow="hidden">'+
 tr(0,drop,shade(98,65,40,5,.36)+
 rect(65,22,66,45,2,'@pearl','#b9acbe',.85)+rect(69,25,58,36,1,'@ink')+
 dot(98,43,14.5,'none','#b899e4',.75)+dot(98,43,12,'none','#a587c7',.6)+
 multi(12,i=>g(`rotate(${i*30} 98 43)`,line('M98 29v2','#fff',.8)))+
 pair(98,43,5.8,0,'#ffba8f','#b5a6ff','#fffbe9')+
 line('M73 46l4 -8 6 3 M113 46l4 4 6 -9','#b6a7e8',.7)+
 dot(73,46,1.3,'#fff')+dot(77,38,1.2,'#fff')+dot(83,41,.95,'white')+dot(117,50,1.2,'white')+dot(123,41,1.5,'white'))+
 rect(66,58,64,2,1,'#33283f','',1,.52)+'</svg>';
}

function bubble(p,u){
 const k=p*8, pop=Math.max(0,Math.min(1,(u-.15)/.55));
 return shade(98,90,64,14,.48)+rect(47,21,102,77,25,'@edge','#ada1c4',.7)+rect(47,15,102,77,25,'@lilac','#c3b1dc',1)+rect(49,16.6,98,74,23,'none','white',1,.8)+
 oval(98,55,43,34,'#faf6ff')+oval(98,54,42,33,'@edge')+oval(98,55,39.5,31,'@plum')+
 oval(98,55,38,30,'@satin')+oval(98,61,31,22,'#afa2fa','',1,pop*.9)+
 tr(0,k,oval(98,45,38+1.5*p,37-7*p,'@glass','#7950ce',.7,1-pop)+
 sheen(98,45,39,36-7*p,1-pop)+oval(83,28,3.8,2.1,'white','',1,.8*(1-pop))+
 oval(98,46,35,33-7*p,'none','white',1,.39*(1-pop))+
 g(`translate(98 ${47+3*p}) scale(1 ${1-.2*p})`,dot(-11+11*u,0,10+2*u,'#e5f6ff','#fff',.65,.92)+dot(11-11*u,0,10+2*u,'#ffcfdb','#fff',.65,.92)+
 dot(0,0,12*u,'@bone','',1,u*.84)+glint(0,0,17,16,u*.45)))+
 mir(multi(3,i=>dot(56+i*4,80-i%2*3,1.03,'#a48bcd')));
}
function stamp(p,u) {
 const returnStroke=Math.max(0,Math.min(1,(u-.52)/.42)),dy=22*p*(1-returnStroke);
 const sheet=(x,angle,f)=>g(`translate(${x} 80)rotate(${angle})`,rect(-33,-12,66,29,3,f,'#bcabbe',.8)+rect(-30,-10,60,24,1,'none','#fff',.8,.7)+tr(f==='@lilac'?-22:22,0,path('M0 -4L1 -1 4 0 1 1 0 4 -1 1 -4 0 -1 -1Z','#b697c1')));
 return shade(98,92,69,14,.42)+sheet(81+13*u,-9+9*u,'@lilac')+sheet(115-13*u,9-9*u,'@bone')+
 tr(0,0,g('translate(98 81)scale(1 .49)',dot(0,0,19,'none','#894388',2.9)+pair(0,0,8,0,'#692a78','#b776a7','#672d7e')),returnStroke)+
 shade(98,78,49,12,.19+.49*dy/17)+
 tr(0,dy,barrel(98,48,38,7,10,'@black')+barrel(98,44,39,7,10,'@brass','#956645')+
 oval(98,44,39,10,'@bone','#cb9b6b',.85)+oval(98,44,28,7.5,'@brass','#aa7249',.75)+
 path('M73 43Q88 36 78 27C54 8 81 4 98 4S142 9 118 27Q108 36 123 43Q98 51 73 43Z','@plum','#4d257f',1)+
 oval(98,14,26.6,10,'@satin','#774cb2',.6)+oval(87,9,10,2,'white','',1,.44)+
 line('M77 13C68 20 89 24 87 35','#fff',2.5,.3)+
 oval(98,44,8,1.2,'#422154','',1,.55)+
 line('M82 36Q99 42 114 36','@brass',3)+
 line('M69 56Q98 63 127 56','#ffd698',1.4,.9))+
 mir(tr(0,dy*.5,line('M43 44L49 50L55 44','#875eb4',2,.65*(1-returnStroke))));
}
function type(p,u){
 const capY=24+17*p,T=capY+11,dx=26+4*p;
 const front=`M${98+dx} ${T}L${98-dx} 81`,back=`M${98-dx} ${T}L${98+dx} 81`;
 const pivot=(x,y)=>dot(x,y,4,'@nickel','#4f4756',.8)+dot(x,y,1.9,'@brass');
 return shade(98,92,68,13,.52)+
 rect(46,77,104,19,9,'@plum','#423948')+rect(46,73,104,16,8,'@ink','#574d63')+rect(53,77,90,7,3.5,'#171127')+
 wire(back,7,'@brass')+wire(front,7,'@brass')+pivot(98,(81+T)/2)+
 mir(pivot(98-dx,81))+
 tr(0,capY,barrel(98,0,38,11-4*p,17,'@black','#322a34')+barrel(98,0,39,6,17,'@brass','#926950')+
 oval(98,0,39,17,'@brass','#9c704e',.8)+oval(98,0,36.5,15,'@bone','#6b4834',1.7)+oval(98,-1,33,12.8,'none','#dac4b3',.62)+
 g('scale(1 .7)',dot(90+8*u,0,9,'none','#433548',2.7)+dot(106-8*u,0,9,'none','#433548',2.7)+inwards(98,0,21-6*u,'#675369')))+
 mir(rect(67+28.5*u,90,5,2,1,'#f3ca8e'));
}
function piano(p,u) {
 const k=12*p;
 const note=(x,y,angle)=>g(`translate(${x} ${y})rotate(${angle})`,oval(0,0,5.2,3.8,'#563975')+line('M4 0V-17','#563975',2.6));
 return shade(98,91,58,14,.44)+rect(55,14,86,83,14,'@black','#362843')+
 rect(55,10,86,79,14,'@ink','#564c68')+rect(61,16,74,70,10,'#181324')+rect(65,23,66,59,6,'#ac8dfe','',1,.1+.9*u)+
 path(`M66 ${57+k}V81Q66 90 76 90H120Q130 90 130 81V${57+k}Z`,'@edge','#716089',.8)+
 path(`M73 20 L123 20 L130 ${63+k} Q132 ${74+k} 121 ${74+k} H75 Q64 ${74+k} 66 ${63+k} Z`,'@pearl','#c0b3cf',1)+
 line(`M68 ${68+k}Q70 ${72+k} 75 ${72+k}H121Q126 ${72+k} 128 ${68+k}`,'#fff',1.6)+
 tr(0,k*.8,note(83+6*u,55,0)+note(105-3*u,55-4*u,0)+line(`M${87+6*u} 38L${87+19*u} ${38-u*4}`,'#563975',4)+line('M87 38Q94 40 93 46','#563975',2.6,1-u)+line('M109 38Q116 40 115 46','#563975',2.6,1-u))+
 rect(58,13,80,13,5,'@ink','#332840')+rect(79,19,38,2.3,1,'#c99fff','',1,.6+.4*u)+
 mir(rect(60,18,15,22,4,'@black','#161122')+rect(60,15,15,20,4,'@ink','#221932')+line('M63 17H72','#807692',1,.77));
}

function bloom(p,u){
 const k=10*p;
 const petals=multi(10,i=>{
   const baseColor=i%2===0?'@lilac':'@pearl';
   return g(`translate(98 55)scale(1 .85) rotate(${i*36+(i%2===0?16*u:-16*u)}) translate(0 ${3*u})`,
    path('M0 -12C-10 -18 -22 -39 -11 -49Q0 -58 11 -49C22 -39 10 -18 0 -12Z',baseColor,'#a690c6',.85)+
    line('M0 -24C-8 -32 -12 -47 -3 -50','white',1.6,.89)+
    path('M0 -23 Q-4 -30 1 -45 Q6 -35 0 -23',i%2===0?'#9678c6':'#c6a4c6','',1,.49)+
    dot(0,-46,1.9,i%2===0?'#8752c6':'#bf70a5'));
 });
 return shade(98,95,63,12,.44)+tr(0,3,petals)+petals+oval(98,55,33,27,'@cavity')+oval(98,56,31,26,'@plum')+
 tr(0,k,barrel(98,42,28,13-k,22,'@plum')+oval(98,41,28,22,'@glass','#6b47b2')+
 sheen(98,41,29,22)+
 g(`translate(98 41)rotate(${90*u})scale(.89 .88)`,path(`M${-4+4*u} -10a10 10 0 1 0 0 20Q${-14+10*u} 0 ${-4+4*u} -10Z`,'white')+
 path(`M${4-4*u} -10a10 10 0 1 1 0 20Q${14-10*u} 0 ${4-4*u} -10Z`,'#ffdda6')));
}
function prism(p,u){
 const y=12*p;
 return shade(98,95,76,12,.51)+rect(31,32,134,65,19,'@plum','#251f43')+
 rect(31,28,134,64,19,'#504069','#3e3852',.85)+rect(33,30,130,60,17,'none','#9790ae',.75)+
 rect(38,46,120,40,12,'@cavity','#8c80ad',.9)+rect(40,48,116,35,10,'#242039')+
 both(t=>{const b=t===1?'#a2e2ee':'#f8add2';return rect(46,55,7,20,3,b,'',1,.79)+
  line('M51 65H98',b,9,.13)+line('M51 65H98',b,2.1)+
  dot(64+34*u,65,8,b,'',1,.35)+dot(64+34*u,65,4.8,b)+dot(64+34*u,65,2.5,'white');
 })+
 path('M98 49L113 76H83Z','#e3dafa','#f7f6ff',1,.52)+line('M89 73L98 55L107 73','#fff',.8,.68)+
 tr(0,0,glint(98,65,22,21)+dot(98,65,8.6,'#f6f0ff')+dot(98,65,5,'#bb8eff'),u**3)+
 rect(52,28,92,16,8,'@black')+
 tr(0,y,rect(56,10,84,30-y*.85,9,'@edge','#88809c',.84)+rect(56,8,84,21,9,'@pearl','#eee7f8',.85)+
 rect(58,9,80,17,8,'none','#fff',.84)+
 line('M78 18H92M104 18H118','#9589b2',1.4)+
 line('M86 14L92 18L86 22M110 14L104 18L110 22','#7c60b3',1.8)+dot(98,18,3.1,'#7143b3'));
}

function moons(x,y,u,r=1,color='#6c48b1',light='#df9967'){
 return g(`translate(${x} ${y})scale(${r})`,
  path(`M${-6+6*u} -11 a11 11 0 0 0 0 22 Q${-16+16*u} 0 ${-6+6*u} -11`,color)+
  path(`M${6-6*u} -11 a11 11 0 0 1 0 22 Q${16-16*u} 0 ${6-6*u} -11`,light)+
  dot(0,0,3.1,'white',color,.7));
}
function leaf(p,u){
 const k=11*p;
 return shade(98,91,58,14,.44)+rect(55,14,86,83,14,'@plum','#453367')+
 rect(55,10,86,79,14,'@satin','#584582')+rect(61,16,74,70,10,'#312052')+rect(65,23,66,59,6,'#ac8dfe','',1,.1+.9*u)+
 path(`M66 ${57+k}V81Q66 90 76 90H120Q130 90 130 81V${57+k}Z`,'@edge','#716089',.8)+
 path(`M73 20 L123 20 L130 ${63+k} Q132 ${74+k} 121 ${74+k} H75 Q64 ${74+k} 66 ${63+k} Z`,'@pearl','#c0b3cf',1)+
 line(`M68 ${68+k}Q70 ${72+k} 75 ${72+k}H121Q126 ${72+k} 128 ${68+k}`,'#fff',1.6)+
 moons(98,47+k*.57,u,1.12)+
 tr(0,k,line('M93 64l5 3 5 -3','#8b73b9',1.7))+
 rect(58,13,80,13,5,'@ink','#332840')+rect(79,19,38,2.3,1,'#c99fff','',1,.6+.4*u)+
 mir(rect(60,18,15,15,4,'@black','#161122')+rect(60,15,15,15,4,'@ink','#221932')+line('M63 17H72','#807692',1,.77));
}

function parfum(p,u){
 const k=10*p;
 return shade(98,96,60,11,.46)+rect(84,16,28,30,5,'@brass','#967047')+
 tr(0,k,rect(69,7,58,20,7,'@plum','#4e2b78')+rect(69,5,58,14,7,'@grape','#7954b2')+
 line('M75 8Q94 5 118 8','#edeaff',1.2)+line('M91 10L98 14L105 10','#f7f1ff',2))+
 rect(75,32,46,13,5,'@brass','#9f7657',.85)+
 path('M80 42C68 50 45 43 47 70Q48 90 70 97H126Q147 90 149 70C151 43 128 50 116 42Z','@pearl','#b1a5cb',1)+
 both(t=>g(`translate(${6*u} 0)`,
 path('M95 49Q51 47 53 69Q54 91 87 91Q95 91 95 77Z',t===1?'@candy':'@grape','#9f7cae',.6,.9)+
 path('M60 66Q61 54 82 53Q67 56 65 67Z','white','',1,.72)+
 line('M54 74Q57 87 76 91','#fff',1.1,.53)))+
 tr(0,0,path(`M98 48C${92-15*u} 48 ${98-33*u} 60 ${98-28*u} 74Q${97-19*u} 94 98 91Q${100+27*u} 92 ${98+30*u} 68Q${96+30*u} 48 98 48Z`,'@grape','',1,.7)+oval(98,70,5+34*u,21,'@glass','#fff',.8)+sheen(98,70,40,21)+
 dot(98,70,13,'none','#ffefd1',1)+pair(98,70,6.4,0,'#fff','#ffe9dc','#e7b1b9'),Math.min(1,u*1.24))+
 line('M63 92Q98 100 133 92','white',1.3,.92)+
 tr(0,0,oval(100,65,21,10,'@glow'),.3);
}
function cradle(p,u){
 const k=10*p;
 return shade(98,95,85,13,.41)+
 path('M20 45Q16 46 22 55Q52 98 98 98Q146 98 174 55Q179 44 174 44Z','@edge','#988bb2',1)+
 path('M20 45Q23 35 32 42Q98 100 164 42Q174 35 176 45Q98 138 20 45Z','@lilac','#ad9ac8',1)+
 line('M25 44Q98 130 171 44','#fff',1.72)+line('M33 47Q98 116 163 47','#9d85bf',1.55)+
 rect(89,32,18,54,4,'@chrome','#61536e',.75)+
 tr(0,k,rect(48,26,100,16,7,'@plum','#583b87',.75)+rect(48,18,100,18,8,'@grape','#7b54bc',.9)+
 line('M53 22Q59 18 105 20','#fff',1.1,.68)+line('M85 24L98 31L111 24','#fff',2.4))+
 both(t=>{
  const x=40+58*u,y=36+34*u*(2-u);
  return dot(x,y,14,t===1?'@guava':'@glass','#694a85',.8)+sheen(x,y,14,14);
 })+
 tr(0,0,dot(98,70,15,'@plumglass','#71469f',1)+sheen(98,70,15,15)+dot(98,70,10,'none','#efe4fc',.8)+pair(98,70,4.6,0,'#ffcedb','#cab4ff','#fff'),u**5);
}

const drawings={cradle,bubble,space,bloom,type,instant,leaf,prism,parfum,stamp,coil,arcade};
export {picture,drawings};

