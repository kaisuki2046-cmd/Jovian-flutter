'use strict';
self.onmessage=({data:{memory,module,stack,t,cores}})=>{
  const exec=new WebAssembly.Instance(module,{env:{memory}}).exports;
  exec.__stack_pointer.value=stack;
  self.postMessage(1);
  self.onmessage=({data:[ops,len,bar,scratch]})=>exec.run(ops,len,t,cores,bar,scratch);
};
