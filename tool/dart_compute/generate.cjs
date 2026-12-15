// Build-time translation of the pinned calculation graph. This tool never runs in Flutter.
// Each input module becomes Dart declarations. No code strings or AST are shipped.
const fs = require('node:fs');
const {execFileSync} = require('node:child_process');
const path = require('node:path');
const babel = require('@babel/core');
const traverse = require('@babel/traverse').default;
const root = 'src/shared/local_compute';
const modules = new Map();
const posix = s => s.replaceAll('\\','/');
const str = s => JSON.stringify(s).replaceAll('$','\\$').replace(/[\u0000-\u001f]/g,c=>'\\u'+c.charCodeAt(0).toString(16).padStart(4,'0'));
const lunar = {LunarUtil:'lunarUtil', Solar:'solarClass', LunarYear:'lunarYearClass',LunarMonth:'lunarMonthClass'};
const extern = {
  'lunar-javascript':{...lunar, '*':'lunarLibrary'},
  'iztro':{astro:'(ziweiAstro())',util:'(ziweiUtil())'},
  'iztro/lib/astro/FunctionalAstrolabe.js':{default:'ziweiConstructor()'},
  'iztro/lib/astro/config.js':{withConfig:'ziweiConfig()'},
  'iztro/lib/i18n/index.js':{withLanguage:'withLanguage'},
};
const vendor = 'node_modules/astronomy-engine/esm/astronomy.js';
const worker = 'tool/legacy_compute/worker.ts';
function read(id){
  let code = fs.readFileSync(id,'utf8');
  if(id===worker) code=code.slice(0,code.indexOf('type WorkerChannel'))+code.slice(code.indexOf('async function run('),code.indexOf('worker.addEventListener'));
  if(id.endsWith('/requests/report.ts')) code = code.slice(code.indexOf('import { chartFacts'),code.indexOf('const baseUrl'))+code.slice(code.indexOf('function sharedFacts'),code.indexOf('export async function requestReport'));
  if(id===vendor){
    // Emit the library's numeric and string enums as constants, including reverse mappings.
    code=code.replace(/(?:export )?var (\w+);\s*\(function \(\1\) \{([\s\S]*?)\}\)\(\1 \|\| \(\1 = \{\}\)\);/g,(_,name,body)=>{
      const items={};for(const m of body.matchAll(/\["([^"]+)"\]\s*=\s*("[^"]+"|-?\d+)/g)){
        const v=JSON.parse(m[2]);items[m[1]]=v;if(typeof v==='number')items[v]=m[1];
      }
      if(!Object.keys(items).length)throw Error(name);
      return 'export const '+name+' = '+JSON.stringify(items)+';';
    });
  }
  return code;
}
function load(id){
  if(modules.has(id))return modules.get(id);
  const cjs=id.startsWith('node_modules/')&&id!==vendor;
  const label=id.split('/').pop().split('.')[0].replaceAll('-','_');
  const m={id,cjs,prefix:'v'+modules.size+'_'+label+'_',imports:{},exports:{},code:read(id)};
  modules.set(id,m);
  m.ast=babel.transformSync(m.code,{filename:id,configFile:false,babelrc:false,ast:true,code:false,plugins:['@babel/plugin-transform-typescript']}).ast;
  for(const n of m.ast.program.body){
    if(n.type==='ImportDeclaration'||n.source){
      const src=n.source.value;
      let file=src==='astronomy-engine'?vendor:src.startsWith('.')?posix(path.join(path.dirname(id),src)):src.replace('jovian-legacy/','src/');
      if(!fs.existsSync(file))file+='.ts';
      const dep=extern[src]||load(file).exports;
      for(const s of n.specifiers){
        const key=s.imported?.name??(s.type==='ImportNamespaceSpecifier'?'*':s.type==='ExportSpecifier'?s.local.name:'default');
        if(n.type==='ImportDeclaration')m.imports[s.local.name]=[dep,key,src];
        else Object.defineProperty(m.exports,s.exported.name,{get:()=>dep[key]});
      }
    }else if(n.type==='ExportNamedDeclaration'){
      const d=n.declaration;
      for(const key of d?.declarations?.map(x=>x.id.name)??(d?[d.id.name]:[]))m.exports[key]=m.prefix+key;
      for(const s of n.specifiers)m.exports[s.exported.name]=m.prefix+s.local.name;
    }
  }
  return m;
}
const main=load(worker);
// CommonJS is limited to the fixed iztro/lunar-lite calculation packages. Resolve
// imports now, including their circular references through the package indexes.
function requireValue(id,s){
  if(s==='dayjs')return 'dayClock';
  if(s==='lunar-typescript')return 'lunarLibrary';
  if(s==='../i18n')return 'ziweiNames';
  if(s==='../data'||s==='../data/constants')return 'ziweiTables';
  const file=posix(path.relative('.',require.resolve(s,{paths:[path.resolve(path.dirname(id))]})));
  if(!/^node_modules\/(iztro|lunar-lite)\/lib\//.test(file))throw Error(file);
  return load(file).prefix+'load()';
}
const iz='node_modules/iztro/lib/';
const bridges=Object.entries({ziweiAstro:'astro/index',ziweiUtil:'utils/index',ziweiConstructor:'astro/FunctionalAstrolabe',ziweiConfig:'astro/config'})
 .map(([key,s])=>'dynamic '+key+'() => '+load(iz+s+'.js').prefix+'load()'+(key==='ziweiConstructor'?'["default"]':key==='ziweiConfig'?'["withConfig"]':'')+';').join('\n');
for(const m of modules.values())if(m.cjs)traverse(m.ast,{CallExpression({node:n}){if(n.callee.name==='require')n.resolved=requireValue(m.id,n.arguments[0].value)}});
const globals={undefined:'absent',NaN:'double.nan',Infinity:'double.infinity',Boolean:'booleanFn',Number:'numberFn',String:'stringFn',BigInt:'bigIntFn',send:'progressEvent',Date:'dateFn',Array:'arrayFn',Object:'objectClass',Math:'mathClass',JSON:'jsonClass',Intl:'intlClass',Error:'errorFn',RangeError:'errorFn',TypeError:'errorFn',Set:'setFn',WeakSet:'setFn',Map:'mapFn',AbortController:'abortFn',console:'debugClass',arguments:'argv'};
const helpers={__rest:'restFn',__assign:'assignFn',__spreadArray:'spreadArrayFn',__importDefault:'defaultFn',__exportStar:'exportFn',__importStar:'namespaceFn'};
let current,seq=0;
function fail(n){throw Error(current.id+':'+n.loc?.start.line+' '+n.type+' '+current.code.slice(n.start,n.end).slice(0,150))}
function names(m){
  traverse(m.ast,{Identifier(p){
    const n=p.node,b=p.scope.getBinding(n.name);
    if(!b){n.dart=globals[n.name]??('$'+n.name);return}
    if(m.cjs&&helpers[n.name]){n.dart=helpers[n.name];return}
    if(b.scope.path.isProgram()){
      if(m.imports[n.name]){
        const [dep,k,src]=m.imports[n.name];
        if(!dep[k])throw Error(m.id+' imports '+k+' from '+src);
        n.dart=dep[k];
      }else n.dart=m.cjs?'$'+n.name:m.prefix+n.name;
    }else n.dart='$'+n.name;
  }});
}
function key(n){const k=n.key??n.property;return n.computed?'keyOf('+expr(k)+')':str(k.name??String(k.value))}
function args(nodes){return '<dynamic>['+nodes.map(n=>!n?'absent':n.type==='SpreadElement'?'...valuesOf('+expr(n.argument)+')':expr(n)).join(',')+']'}
function block(n){return n.type==='BlockStatement'?stmt(n):'{'+stmt(n)+'}'}
function statements(list){
  if(current.cjs){
    const defs=list.filter(n=>n.type==='FunctionDeclaration');
    return defs.map(n=>'late dynamic '+n.id.dart+';').join('\n')+'\n'+defs.map(n=>n.id.dart+'='+fn({...n,id:null})+';').join('\n')+'\n'+list.filter(n=>!defs.includes(n)).map(stmt).join('\n');
  }
  return list.map(stmt).join('\n');
}
function bind(p,v,declare=true){
  if(p.type==='Identifier')return (declare?'dynamic ':'')+p.dart+'='+v+';';
  if(p.type==='AssignmentPattern')return bind(p.left,'defaultValue('+v+',()=>'+expr(p.right)+')',declare);
  const t='temp'+(++seq);
  let out='final '+t+'='+(p.type==='ArrayPattern'?'valuesOf('+v+').toList()':v)+';';
  if(p.type==='ArrayPattern')p.elements.forEach((e,i)=>{if(e)out+=e.type==='RestElement'?bind(e.argument,t+'.skip('+i+').toList()',declare):bind(e,'arg('+t+','+i+')',declare)});
  else if(p.type==='ObjectPattern'){
    const keys=[];
    for(const k of p.properties){
      if(k.type==='RestElement')out+=bind(k.argument,'omit('+t+',['+keys+'])',declare);
      else{keys.push(key(k));out+=bind(k.value,'get('+t+','+key(k)+')',declare)}
    }
  }else fail(p);
  return out;
}
// 'var' declarations in the published CommonJS files have function scope.
function hoist(n){
  const names=new Set();
  function walk(x){if(!x||typeof x!=='object'||/Function|Method/.test(x.type))return;
    if(x.type==='VariableDeclaration'&&x.kind==='var')for(const d of x.declarations)if(!d.id.name.startsWith('__'))names.add(d.id.dart);
    for(const v of Object.values(x))walk(v);
  }
  walk(n);
  return [...names].map(k=>'dynamic '+k+'=absent;').join('');
}
function fn(n,name=''){
  let init=current.cjs?hoist(n.body):'';
  for(const [i,p] of n.params.entries())init+=p.type==='RestElement'?bind(p.argument,'argv.skip('+i+').toList()'):bind(p,'arg(argv,'+i+')');
  const body=n.body.type==='BlockStatement'?statements(n.body.body)+'\nreturn absent;':'return '+expr(n.body)+';';
  const sig='(dynamic self,List argv)'+(n.async?' async':'')+'{'+init+'\n'+body+'\n}';
  if(name)return 'dynamic '+name+sig;
  if(n.id)return '((){dynamic '+n.id.dart+sig+' return '+n.id.dart+';})()';
  return sig;
}
function decl(n){
  return n.declarations.map(d=>{
    if(current.cjs&&d.id.name.startsWith('__'))return '';
    if(current.cjs&&n.kind==='var'&&!d.init)return '';
    return bind(d.id,d.init?expr(d.init):'absent',!(current.cjs&&n.kind==='var'));
  }).join('\n');
}
function stmt(n){
  switch(n.type){
    case 'ImportDeclaration':case 'EmptyStatement':return '';
    case 'ExportNamedDeclaration':return n.declaration?stmt(n.declaration):'';
    case 'BlockStatement':return '{\n'+statements(n.body)+'\n}';
    case 'VariableDeclaration':return decl(n);
    case 'FunctionDeclaration':{
      // The inner ephemeris loops run millions of times for an annual window.
      if(current.id===vendor){
        if(n.id.name==='VsopFormula')return 'final '+n.id.dart+'=vsopFormula;';
        if(n.id.name==='VsopDeriv')return 'final '+n.id.dart+'=vsopDerivative;';
        if(n.id.name==='Term'&&n.params.length===4)return 'dynamic $Term(dynamic self,List argv)=>lunarTerm($coArray,$siArray,argv);';
        if(n.id.name==='GeoVector'){
          const k=n.id.dart;
          return fn(n,k+'Raw')+'\ndynamic '+k+'(dynamic self,List a)=>cachedPosition('+k+'Raw,a);';
        }
      }
      return fn(n,n.id.dart);
    }
    case 'ClassDeclaration':{
      const ctor=n.body.body.find(el=>el.kind==='constructor');
      const methods=s=>n.body.body.filter(el=>el!==ctor&&!!el.static===s).map(el=>key(el)+':'+fn(el)).join(',');
      return 'dynamic '+n.id.dart+'=DartClass('+str(n.id.name)+','+(ctor?fn(ctor):'emptyFn')+',<String,dynamic>{'+methods(false)+'},<String,dynamic>{'+methods(true)+'});';
    }
    case 'ReturnStatement':return 'return '+(n.argument?expr(n.argument):'absent')+';';
    case 'BreakStatement':return 'break;';
    case 'ContinueStatement':return 'continue;';
    case 'ThrowStatement':return 'throw '+expr(n.argument)+';';
    case 'IfStatement':return 'if('+test(n.test)+')'+block(n.consequent)+(n.alternate?'else '+block(n.alternate):'');
    case 'WhileStatement':return 'while('+test(n.test)+')'+block(n.body);
    case 'DoWhileStatement':return 'do'+block(n.body)+'while('+test(n.test)+');';
    case 'ForStatement':{
      const ini=n.init?.type==='VariableDeclaration'?decl(n.init):n.init?expr(n.init)+';':'';
      return '{'+ini+'for(;'+(n.test?test(n.test):'true')+';'+(n.update?expr(n.update):'')+')'+block(n.body)+'}';
    }
    case 'ForInStatement':case 'ForOfStatement':{
      const tmp='loop'+(++seq),d=n.left.type==='VariableDeclaration';
      return 'for(final '+tmp+' in '+(n.type==='ForInStatement'?'keysOf(':'valuesOf(')+expr(n.right)+')){'+bind(d?n.left.declarations[0].id:n.left,tmp,d&&!(current.cjs&&n.left.kind==='var'))+block(n.body)+'}';
    }
    case 'SwitchStatement':return 'switch('+expr(n.discriminant)+'){\n'+n.cases.map(c=>(c.test?'case '+expr(c.test)+':':'default:')+(c.consequent.length?'{'+statements(c.consequent)+'}':'')).join('\n')+'}';
    case 'TryStatement':return 'try'+stmt(n.block)+(n.handler?'catch('+(n.handler.param?.dart??'caughtError')+',caughtStack){traceFailure('+(n.handler.param?.dart??'caughtError')+',caughtStack);'+stmt(n.handler.body)+'}':'')+(n.finalizer?'finally'+stmt(n.finalizer):'');
    case 'ExpressionStatement':{
      const e=n.expression;
      if(current.cjs&&e.callee?.object?.name==='Object'&&e.callee.property.name==='defineProperty'&&e.arguments[0].name==='exports'){
        if(e.arguments[1].value==='__esModule')return '';
        const getter=e.arguments[2].properties.find(p=>p.key.name==='get');
        return getter?'$exports['+expr(e.arguments[1])+']=callFn('+expr(getter.value)+',[]);':'';
      }
      if(e.type==='AssignmentExpression'&&e.left.type==='ArrayPattern')return bind(e.left,expr(e.right),false);
      return expr(e)+';';
    }
    default:fail(n);
  }
}

function test(n){
  if(n.type==='LogicalExpression'&&n.operator!=='??')return '('+test(n.left)+n.operator+test(n.right)+')';
  if(n.type==='UnaryExpression'&&n.operator==='!')return '!'+test(n.argument);
  return 'truth('+expr(n)+')';
}
function binary(a,op,b){
  if(op==='+')return 'plus('+a+','+b+')';
  if(op==='%')return 'remainder('+a+','+b+')';
  if(op==='in')return 'hasKey('+b+','+a+')';
  if(op==='instanceof')return 'isKind('+a+','+b+')';
  if(op==='**')return 'math.pow('+a+','+b+')';
  if(op==='=='||op==='!=')return (op==='!='?'!':'')+'equalLoose('+a+','+b+')';
  if(['<','>','>=','<='].includes(op))return 'relation('+a+','+str(op)+','+b+')';
  return '('+a+' '+({'===':'==','!==':'!='}[op]??op)+' '+b+')';
}
function expr(n){
 switch(n.type){
  case 'Identifier':return n.dart;
  case 'StringLiteral':return str(n.value);
  case 'BooleanLiteral':return String(n.value);
  case 'NullLiteral':return 'null';
  case 'NumericLiteral':return String(n.value);
  case 'BigIntLiteral':return 'BigInt.parse('+str(n.value)+')';
  case 'ThisExpression':return 'self';
  case 'RegExpLiteral':return 'RegExp('+str(n.pattern)+',caseSensitive:'+!n.flags.includes('i')+',unicode:'+n.flags.includes('u')+')';
  case 'TemplateLiteral':return '['+n.quasis.map((v,i)=>str(v.value.cooked)+(i<n.expressions.length?',textOf('+expr(n.expressions[i])+')':'')).join(',')+'].join()';
  case 'ArrowFunctionExpression':case 'FunctionExpression':return fn(n);
  case 'ArrayExpression':return args(n.elements);
  case 'ObjectExpression':return '<String,dynamic>{'+n.properties.map(p=>p.type==='SpreadElement'?'...fields('+expr(p.argument)+')':key(p)+':'+(p.type==='ObjectMethod'?fn(p):expr(p.value))).join(',')+'}';
  case 'ConditionalExpression':return '('+test(n.test)+'?'+expr(n.consequent)+':'+expr(n.alternate)+')';
  case 'LogicalExpression':return ({'&&':'both','||':'either','??':'fallback'}[n.operator])+'('+expr(n.left)+',()=>'+expr(n.right)+')';
  case 'BinaryExpression':return binary(expr(n.left),n.operator,expr(n.right));
  case 'UnaryExpression':{
    const a=expr(n.argument);
    switch(n.operator){
      case 'typeof':return 'kindOf('+a+')';
      case 'void':return 'absent';
      case 'delete':return 'deleteKey('+expr(n.argument.object)+','+key(n.argument)+')';
      case '!':return '(!'+test(n.argument)+')';
      case '+':return 'numberOf('+a+')';
      case '-':case '~':return '('+n.operator+' '+a+')';
      default:fail(n);
    }
  }
  case 'AssignmentExpression':case 'UpdateExpression':{
    const l=n.left??n.argument,op=n.operator,a=expr(l);
    const b=n.right?expr(n.right):'1',right=op==='='?b:binary(a,op.slice(0,-1),b);
    if(l.type==='Identifier')return n.right?'('+a+'='+right+')':'('+(n.prefix?op+a:a+op)+')';
    if(l.type==='MemberExpression')return 'put('+expr(l.object)+','+key(l)+','+right+')';
    fail(n);
  }
  case 'MemberExpression':case 'OptionalMemberExpression':return (n.type.startsWith('Optional')?'maybeGet':'get')+'('+expr(n.object)+','+key(n)+')';
  case 'SequenceExpression':return n.expressions.length===2&&n.expressions[0].value===0?expr(n.expressions[1]):'['+n.expressions.map(expr).join(',')+'].last';
  case 'NewExpression':if(n.callee.name==='Promise')return 'Future<void>.delayed(Duration.zero)';return 'construct('+expr(n.callee)+','+args(n.arguments)+')';
  case 'AwaitExpression':return '(await '+expr(n.argument)+')';
  case 'CallExpression':case 'OptionalCallExpression':{
    if(n.resolved)return n.resolved;
    const f=n.callee,arr=args(n.arguments),optional=n.type.startsWith('Optional');
    if(f.object?.name==='Math'&&!f.computed&&/^(sin|cos|tan|asin|acos|atan|atan2|sqrt|pow|exp)$/.test(f.property.name)){
      const method=({sin:'orbitSin',cos:'orbitCos',atan:'orbitAtan',atan2:'orbitAtan2'})[f.property.name]??'math.'+f.property.name;
      return method+'('+n.arguments.map(expr).join(',')+')';
    }
    if(f.type==='MemberExpression'||f.type==='OptionalMemberExpression'){
      return (optional?'maybeInvoke':'invoke')+'('+expr(f.object)+','+key(f)+','+arr+')';
    }
    return (optional?'maybeCall':'callFn')+'('+expr(f)+','+arr+')';
  }
  default:fail(n);
 }
}
function emit(m){
  current=m;seq=0;names(m);
  const header='// GENERATED from '+m.id+' by tool/dart_compute/generate.cjs.\n// See tool/dart_compute/README.md for rule ownership and parity checks.\n// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison\n';
  let code=statements(m.ast.program.body).replace(/case get\(v\d+_astronomy_Body,("[^"]+")\):/g,'case $1:').replace(/case get\(v\d+_astronomy_NodeEventKind,"(Ascending|Descending)"\):/g,(_,key)=>key==='Ascending'?'case 1:':'case -1:');
  if(m.cjs){
    code='final '+m.prefix+'cache=<String,dynamic>{};\nMap '+m.prefix+'load(){\nfinal $exports='+m.prefix+'cache;\nif($exports.isNotEmpty)return $exports;\n$exports["__esModule"]=true;\n'+hoist(m.ast.program)+'\n'+code+'\nreturn $exports;\n}';
  }
  const feature=m.id.match(/^src\/features\/(\w+)/)?.[1];
  const folder=feature?'src/features/'+feature+'/control/dart_rules':root+'/rules';
  const file=folder+'/'+m.id.replace(/^.*?(?:control\/|features\/\w+\/|legacy_compute\/|node_modules\/)/,'').replace(/\.[^.]+$/,'').replace(/\W/g,'_').toLowerCase()+'.g.dart';
  const part=posix(path.relative(folder,root+'/engine.dart'));
  fs.mkdirSync(folder,{recursive:true});
  fs.writeFileSync(file,header+"part of '"+part+"';\n\n"+code.trim().replace(/\n{3,}/g,'\n\n')+'\n');
  return "part '"+posix(path.relative(root,file))+"';";
}
const parts=[...modules.values()].map(emit);
if(new Set(parts).size!==parts.length)throw Error('duplicate Dart module');
const zh=require('iztro/lib/i18n/locales/zh-CN').default;
const aliases=require('iztro/lib/i18n/starAliases').STAR_ALIASES;
const tables=require('iztro/lib/data');
const reverse={};
for(const language of ['en-US','ja-JP','ko-KR','zh-CN','zh-TW','vi-VN']){
 for(const [k,v] of Object.entries(require('iztro/lib/i18n/locales/'+language).default))(reverse[v]??=[]).push(k);
}
const data={zh,aliases,reverse,tables};
fs.writeFileSync(root+'/engine.dart',[
 '// GENERATED library index. See tool/dart_compute/README.md.',
 "import 'orbit_math.dart';","import 'dart:convert';","import 'dart:math' as math;",
 "import 'package:jovian_civil_time/jovian_civil_time.dart';","import 'package:lunar/lunar.dart';",
 "part 'ephemeris.dart';","part 'values.dart';","part 'libraries.dart';","part 'execute.dart';",...parts,bridges,
 'final Map dictionaries=jsonDecode('+str(JSON.stringify(data))+');',
 'dynamic catalogPlace(String id) => '+modules.get('src/features/destiny/model/birth-places.ts').exports.findBirthPlace+'(absent,[id]);',
 'Future<dynamic> runOperation(Map operation) async => '+main.prefix+'run(absent,[operation]);'
].join('\n')+'\n');
// Format only the generated files; keep the developer's own files untouched.
const files=[root+'/engine.dart',...parts.map(p=>path.join(root,p.split("'")[1]))];
for(let i=0;i<files.length;i+=32){
  execFileSync(process.env.JOVIAN_DART_EXECUTABLE||'dart',
    ['format','--line-length','120','--output=write','--summary=none',...files.slice(i,i+32)]);
}
console.log('Generated '+modules.size+' Dart modules.');
