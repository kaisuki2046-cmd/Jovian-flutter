const entries=[
 ['locket','双玉合璧','白瓷扣下沉，两片玉沿金轴滑拢，扣成一枚圆璧。'],
 ['confluence','双星入轨','轻按中央瓷钮，两颗星珠沿金线滑向同一处。'],
 ['seal','双环压印','按下珐琅印面，两枚金环扣得更紧。'],
 ['puzzle','榫卯拼片','两块瓷片相向滑入，凸起刚好嵌进凹槽。'],
 ['book','叠星图','两片星图沿底座叠合，星点在中央相遇。'],
 ['track','磁吸双珠','两颗珠子沿凹槽滚向彼此，轻碰后停住。'],
 ['knot','同心结','按下菱形扣，两股丝绳同时向内收紧。'],
 ['lily','并蒂莲','按下花托，两侧花瓣内收，半珠合成一颗。'],
 ['keys','双向琴键','一指轻按，左右两键同时下沉，向中央靠拢。']
];
const $=id=>document.getElementById(id);
const phone=$('scene'),studio=$('studio'),grid=$('grid'),launch=$('launch'),demo=$('try');
const live=document.body.hasAttribute('data-live');
const motion=matchMedia('(prefers-reduced-motion: reduce)');
const touchLayout=matchMedia('(max-width:760px)');
const number=i=>String(i+1).padStart(2,'0');
let active=0,focused=touchLayout.matches,frame=0,playing=false,holding=false;
let gesture=0;
function fit(){
 const w=studio.clientWidth,h=studio.clientHeight;
 const scale=focused?Math.min((w-12)/390,h/334,1.9):Math.min((w-42)/404,(h-46)/858,1.18);
 const center=focused?(live?492:518):422;
 phone.style.transform=`scale(${scale}) translate(-195px,-${center}px)`;
 $('whole').setAttribute('aria-pressed',!focused);
 $('zoom').setAttribute('aria-pressed',focused);
}
$('zoom').onclick=()=>{focused=true;fit()};
$('whole').onclick=()=>{focused=false;fit()};
new ResizeObserver(fit).observe(studio);
touchLayout.addEventListener('change',e=>{focused=e.matches;fit()});
fit();
function draw(target,id,p,u,prefix) {
 const body=drawings[id](p,u).replace(/url\(#/g,'url(#'+prefix+'-');
 const svg=target.querySelector('svg');
 if(!svg||svg.dataset.type!==id) {
   target.innerHTML=picture(id,p,u,prefix);
   target.firstChild.dataset.type=id;
 } else {
   const defs=svg.firstChild;
   while(svg.lastChild!==defs)svg.lastChild.remove();
   svg.insertAdjacentHTML('beforeend',body);
 }
}
function pose(p,u){
 const id=entries[active][0];
 draw(launch.firstChild,id,p,u,'main');
 draw(grid.children[active].firstChild,id,p,u,id);
}
function merge(value){
 if(window.studyFrame)window.studyFrame(value);
 launch.style.opacity=1-Math.min(value*7,1);
 if(!live){
   const host=$('host');
   host.style.filter=`saturate(${1+value*.65}) hue-rotate(${value*80}deg)`;
 }
}
function end(){
 cancelAnimationFrame(frame);
 if(playing)merge(0);
 holding=playing=false;
 document.body.classList.remove('playing');
 demo.querySelector('span').textContent='试按';
 pose(0,0);
}
const smooth=t=>{const v=Math.min(1,Math.max(0,t));return v*v*(3-2*v)};
const curve=(id,v)=>id==='track'?v*v*(2-v):id==='keys'||id==='seal'?1-(1-v)**3:smooth(v);
function move(full=false) {
 const down=holding;end();
 const id=entries[active][0],start=performance.now();
 const reduced=motion.matches;
 if(full){
   playing=true;document.body.classList.add('playing');
   demo.querySelector('span').textContent='收起';
 }
 const contact=id==='keys'?270:id==='track'?430:500;
 const duration=full&&live&&!reduced?5540:full?1720:1150;
 function tick(time){
   const t=time-start;
   if(t>=duration){end();return}
   const intro=full&&live&&!reduced;
   const release=smooth((t-(duration-425))/365);
   const p=down?1:smooth(t/109);
   const u=curve(id,Math.max(0,Math.min(1,(t-75)/contact)));
   if(t<825||!intro||release>0)
     pose(reduced?0:p*(1-release),reduced?Number(t<650):u*(1-release));
   if(intro&&t>=775) {
     const v=t<4930?(t-775)/4155:1-smooth((t-4930)/530);
     merge(v);
   } else if(full&&!live&&!reduced) {
     $('host').style.filter=`saturate(${1+.42*u*(1-release)})`;
   }
   frame=requestAnimationFrame(tick);
 }
 frame=requestAnimationFrame(tick);
}
function choose(i,animate=true) {
 if(!grid.children[i])return;
 end();
 active=i;
 const [id,name,desc]=entries[i];
 for(const b of grid.children)b.setAttribute('aria-pressed',b===grid.children[i]);
 $('selection').innerHTML=`<span class="no">${number(i)}</span>${name}`;
 $('note').textContent=desc;
 launch.setAttribute('aria-label','试按'+name+'开始合盘');
 pose(0,0);
 if(touchLayout.matches) grid.children[i].scrollIntoView({block:'nearest',inline:'center',behavior:motion.matches?'instant':'smooth'});
 if(animate)move(false);
}
for(const [i,[id,title]] of entries.entries()) {
 const btn=document.createElement('button');
 btn.type='button';btn.className='choice';
 btn.innerHTML=`<span class="shape"></span><span class="label"><span class="no">${number(i)}</span>${title}</span>`;
 draw(btn.firstChild,id,0,0,id);
 btn.onclick=()=>choose(i);
 grid.append(btn);
}
launch.addEventListener('pointerdown',e=>{
 if(e.button!==0||playing)return;
 end();holding=true;gesture=e.pointerId;
 pose(.77,.05);
});
launch.onpointerleave=launch.onpointercancel=e=>{if(holding&&gesture===e.pointerId)end()};
launch.onclick=()=>{if(!playing)move(true)};
demo.onclick=()=>playing?end():move(true);
window.addEventListener('keydown',e=>{
 if(e.altKey||e.ctrlKey||e.metaKey||e.isComposing)return;
 if(e.key==='Escape')end();
 else if(/^[1-9]$/.test(e.key)){e.preventDefault();choose(Number(e.key)-1)}
 else if(['ArrowRight','ArrowLeft','ArrowUp','ArrowDown'].includes(e.key)){
   const offset={ArrowRight:1,ArrowLeft:-1,ArrowUp:-3,ArrowDown:3}[e.key];
   e.preventDefault();choose((active+offset+9)%9);
   if(grid.contains(document.activeElement))grid.children[active].focus({preventScroll:true});
 }
});
if(live&&!location.hash)history.replaceState(null,'',location.pathname+'?previewPhone=ios#/synastry');
choose(0,false);

