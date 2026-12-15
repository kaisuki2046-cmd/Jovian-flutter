// node tool/synastry-launch/build.mjs
// Publish an isolated design study. The registered app, its bundle and
// endpoints stay untouched. No comparison call or report is triggered.
import {readFileSync as read,writeFileSync as write,mkdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';
import {Script} from 'node:vm';
import {picture, drawings} from './art.mjs';
const root=fileURLToPath(new URL('../../', import.meta.url));
const here=join(root,'tool/synastry-launch'), web=join(root,'build/web');
const load=name=>read(join(here,name),'utf8');
const readWeb=name=>read(join(web,name),'utf8');
const out=join(root,'../合盘启动设计');
mkdirSync(join(out,'SVG'),{recursive:true});
let app=readWeb('main.preview.dart.js');
function adapt(from,to) {
 if (!app.includes(from)||app.indexOf(from)!==app.lastIndexOf(from)) throw Error('预览包中的合盘组件已改变 '+from);
 app=app.replace(from,()=>to);
}
// Suppress the sensor and its circuit tail. Keep the real widget anchors,
// two portraits, compass, relationship gestures, tints and frame painter.
const start=app.indexOf('A.auP.prototype={'),end=app.indexOf('A.auQ.prototype={',start);
if(start<0||end<0||!app.slice(start,end).includes('B.bI0'))throw Error('启动控件版本不匹配');
adapt(app.slice(start,end),`A.auP.prototype={
u(a){return new A.av(136,this.e.c+26,new A.av(112,this.e.c,null,this.c),null)}}
`);
adapt('a1=a0.a\na2=a0.b\na3=a2.a\na4=a2.b\na5=a1>=3','a1=a0.a\nif(a1>=2)continue\na2=a0.b\na3=a2.a\na4=a2.b\na5=a1>=3');
const init='r.d!==$&&A.ap("_merge")';
adapt(init,init+'\n'+`window.studyFrame=value=>{if(r.c!=null){r.f=value>0;s.sq(value)}}`);
new Script(app);
write(join(web,'synastry-press.js'),app);
const loader=readWeb('flutter_bootstrap.js').replace('"mainJsPath":"main.preview.dart.js"','"mainJsPath":"synastry-press.js"');
if(!loader.includes('"mainJsPath":"synastry-press.js"')) throw Error('未找到手机预览入口');
const ui=load('index.html'),js=load('art.mjs').replaceAll('export ','')+'\n'+load('board.js');
new Script(js);
const html=ui.replace('/* BOARD */',()=>js);
write(join(web,'synastry-press.html'),html.replace('/* FLUTTER */',()=>loader));
const screen=join(root,'.local/old-match.png'), compass=join(root,'../合盘-紫色罗盘.svg');
if (process.argv.includes('--offline')) {
 const frame=`<img class="static" alt="" src="data:image/png;base64,${read(screen).toString('base64')}">
 <div class="blank"></div><img class="needle" alt="" src="data:image/svg+xml;base64,${read(compass).toString('base64')}">`;
 write(join(out,'合盘启动 · 可试按.html'),html.replace('<!-- STATIC -->',()=>frame).replace('data-live','data-offline'));
}
for(const [i,k] of Object.keys(drawings).entries()){
 const svg=picture(k).replace('width="196" height="112"','width="588" height="336"');
 write(join(out,'SVG','0'+(i+1)+'-'+k+'.svg'),svg);
}
console.log('Ready, '+Object.keys(drawings).length+' independent press studies.');
