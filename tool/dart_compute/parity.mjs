// Exercise the original operation dispatcher without browser transport or a server.
import {registerHooks} from 'node:module';
import {mock} from 'node:test';
import {readFileSync,writeFileSync,mkdirSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
import {extname} from 'node:path';
import {spawnSync} from 'node:child_process';
import assert from 'node:assert/strict';
const folder='.dart_tool/dart_compute/';
mkdirSync(folder,{recursive:true});
const read=file=>JSON.parse(readFileSync(folder+file+'.json','utf8'));
const write=(file,obj)=>writeFileSync(folder+file+'.json',JSON.stringify(obj));
const entry=pathToFileURL('tool/legacy_compute/worker.ts').href;
registerHooks({
 resolve(s,c,next){
  if(s.startsWith('jovian-legacy/'))s=pathToFileURL('src/'+s.slice('jovian-legacy/'.length)+'.ts').href;
  if(s.startsWith('.')&&!extname(s)&&c.parentURL?.endsWith('.ts'))s+='.ts';
  return next(s,c);
 },
 load(url,context,next){
  if(url!==entry)return next(url,context);
  const src=readFileSync(new URL(url),'utf8');
  return {format:'module-typescript',shortCircuit:true,source:src.slice(0,src.indexOf('worker.addEventListener'))+'\nexport { run };'};
 }
});
// Only freeze Date. Timers and the original calculation code still run normally.
mock.timers.enable({apis:['Date'],now:Date.UTC(2026,11,15,4)});
const {run}=await import(entry);
const {findBirthPlace}=await import('../../src/features/destiny/model/birth-places.ts');
const a={date:{year:1990,month:7,day:1},time:{timeKnown:true,hour:12,minute:0},gender:'female',place:findBirthPlace('1796236')};
const b={...a,date:{year:1992,month:4,day:8},time:{timeKnown:true,hour:8,minute:30},gender:'male',place:findBirthPlace('1816670')};
const cases=[];
async function add(id,op){
 cases.push(id);
 if(process.argv.includes('--reuse'))return read(id+'.expected').result;
 write(id+'.input',op);
 const stages=[];
 globalThis.postMessage=s=>stages.push(JSON.parse(s).stage);
 let output;
 try{output={result:await run(op)}}catch(e){output={error:e.message}}
 write(id+'.expected',{...output,stages});
 return output.result;
}
const result=await add('natal',{name:'calculateDestiny',profile:a});
const chart=result.archive.chartSnapshot;
await add('restore',{name:'restoreDestinyPresentation',snapshot:chart});
const sparse=structuredClone(chart);
sparse.bazi.rawResult[0].analysis={};
delete sparse.ziwei.rawResult[0].palaces[0].heavenlyStem;
await add('sparse',{name:'restoreDestinyPresentation',snapshot:sparse});
await add('invalid',{name:'calculateDestiny',profile:{...a,date:{...a.date,month:13}}});
const chartA=await add('manualA',{name:'calculateManualSubjectChart',profile:a});
const chartB=await add('manualB',{name:'calculateManualSubjectChart',profile:b});
await add('compare',{name:'compareSynastry',a:{mode:'manual_subject',chart:chartA},b:{mode:'manual_subject',chart:chartB}});
await add('calendar',{name:'queryFortuneCalendar',reference:{date:'2026-11-10',time:'23:40'}});
await add('badDate',{name:'queryFortuneCalendar',reference:{date:'2026-02-30',time:'12:00'}});
// Edge cases exercise leap years, the late Zi hour, DST gaps/folds and partial inputs.
for(const [id,year,month,day,hour,minute,place,gender='male'] of [
  ['leap',2000,2,29,23,59,'1816670'],
  ['zi',1988,2,4,0,0,'1795565','female'],
  ['london',2001,6,21,13,8,'2643743'],
  ['newyork',1995,12,31,22,58,'5128581','female'],
  ['gap',2024,3,10,2,30,'5128581'],
  ['fold',2024,11,3,1,30,'5128581'],
  ['other',1992,10,25,19,31,'1816670','other'],
  ['partial',1994,9,2,10,null,'1796236'],
  ['unknown',1983,1,22,null,null,'1816670','female'],
  ['first',1900,1,31,0,1,'1816670'],
]){
 await add(id,{name:'calculateDestiny',profile:{date:{year,month,day},time:{timeKnown:hour!==null&&minute!==null,hour,minute},gender,place:findBirthPlace(place)}});
}
await add('chain',{name:'compareSynastry',a:{mode:'manual_subject',chart:chartA},b:{mode:'manual_subject',chart:chartB}});
await add('reverse',{name:'compareSynastry',a:{mode:'manual_subject',chart:chartB},b:{mode:'manual_subject',chart:chartA}});
await add('incomplete',{name:'compareSynastry',a:{mode:'manual_subject',chart:{...chartA,bazi:{...chartA.bazi,status:'partial'}}},b:{mode:'manual_subject',chart:chartB}});
await add('spring',{name:'previewFortune',timeZone:'America/New_York',period:'day',asOf:Date.UTC(2026,2,8,9)});
await add('boundary',{name:'queryFortuneCalendar',reference:{date:'2024-02-29',time:'23:59'}});
const archive={snapshotId:'fixture',chart};
// Civil target dates, fractional-hour offsets and skipped dates use the same contracts.
for(const [id,input] of [
 ['targetDay',{periodType:'day',displayTimezone:'Asia/Kathmandu',targetPeriod:{date:'2024-02-29'}}],
 ['targetWeek',{periodType:'week',displayTimezone:'America/New_York',targetPeriod:{weekStartDate:'2026-03-08'},weekStartsOn:0}],
 ['targetMonth',{periodType:'month',displayTimezone:'Australia/Lord_Howe',targetPeriod:{year:2024,month:4}}],
 ['targetYear',{periodType:'year',displayTimezone:'Asia/Shanghai',targetPeriod:{year:2025}}],
 ['badZone',{periodType:'day',displayTimezone:'+08:00'}],
 ['skipped',{periodType:'day',displayTimezone:'Pacific/Apia',targetPeriod:{date:'2011-12-30'}}],
])await add(id,{name:'prepareFortunePeriod',input,asOf:Date.UTC(2026,9,8),archive});
for(const periodType of ['day','week','month','year']){
 const input={periodType,displayTimezone:'America/Los_Angeles'},asOf=Date.UTC(2026,10,1,9,30);
 await add('preview'+periodType,{name:'previewFortune',asOf,period:periodType,timeZone:input.displayTimezone,archive:result.archive});
 await add('prepare'+periodType,{name:'prepareFortunePeriod',input,asOf,archive});
 const report={reportId:'a'.repeat(64),calculationRunId:'b'.repeat(64),natalChartSnapshotId:archive.snapshotId,periodType,
 sections:['overall','wealth','romance'].map(sectionId=>({sectionId,summary:'用于核对归档格式。'}))};
 await add('report'+periodType,{name:'archiveFortuneReport',input,asOf,report});
 await add('facts'+periodType,{name:'buildFortuneFactSubmission',input:{periodType,displayTimezone:'Asia/Shanghai'},asOf:Date.UTC(2026,9,8,1,30),archive});
}
if(process.argv.includes('--prepare'))process.exit();
const filter=process.argv.find(s=>s.startsWith('--only='))?.slice(7);
const ids=cases.filter(id=>!filter||new RegExp(filter).test(id));
assert.ok(ids.length,'No cases matched');
if(!process.argv.includes('--diff')){
 const compiled=process.argv.includes('--aot');
 const p=spawnSync(compiled?folder+(process.platform==='win32'?'compare.exe':'compare'):process.env.JOVIAN_DART_EXECUTABLE||'dart',
   compiled?ids:[...(process.argv.includes('--trace')?['-DtraceRules=true']:[]),'tool/dart_compute/compare.dart',...ids],{stdio:'inherit'});
 assert.equal(p.status,0,p.error?.message);
}
let passed=0;
for(const id of ids){
 const expected=read(id+'.expected'),actual=read(id+'.actual');
 let broken=0,drift=0,max=0;
 function compare(e,v,path){
  if(e===v)return;

  if(e&&v&&typeof e==='object'&&typeof v==='object'&&Array.isArray(e)===Array.isArray(v)){
   if(Array.isArray(e)&&e.length!==v.length)compare(e.length,v.length,path+'.length');
   for(const k of new Set([...Object.keys(e),...Object.keys(v)]))compare(e[k],v[k],path+'.'+k);
   return;
  }
  if(typeof e==='number'&&typeof v==='number'&&Math.abs(e-v)<1e-9){drift++;max=Math.max(max,Math.abs(e-v));return}
  if(++broken<=6)console.log(id,path,String(e).slice(0,88),'!=',String(v).slice(0,88));
 }
 compare(expected,actual,'');
 if(id.startsWith('facts')&&!broken){
   const {readClientFactTime,bindClientFortuneRun}=await import('../../src/features/fortune/server/client-facts.mjs');
   const op=read(id+'.input'),batch=actual.result;
   const time=readClientFactTime(op.input,batch,op.asOf);
   const bound=bindClientFortuneRun(op.input,batch,time,'fixture-run',op.archive);
   assert.equal(bound.facts.length,batch.facts.length);
 }
 if(!broken&&!drift)passed++;
 console.log(id,broken||drift?'FAIL '+(broken+drift):'OK',drift?'numeric drift '+drift+' max '+max:'');
}
console.log(passed+'/'+ids.length);
if(passed!==ids.length)process.exitCode=1;
