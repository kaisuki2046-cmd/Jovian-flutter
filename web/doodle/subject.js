// One local, short-lived worker per photo. No image data leaves the worker.
'use strict';
self.onmessage = async ({data: rgba}) => {
  try {
    importScripts('ort.wasm.min.js');
    ort.env.wasm.numThreads = 1;
    ort.env.wasm.proxy = false;
    ort.env.wasm.wasmPaths = new URL('.', self.location.href).href;
    const file = await fetch('./u2netp.onnx', {mode:'same-origin'});
    if (!file.ok) throw Error('Model unavailable');
    const model = await ort.InferenceSession.create(await file.arrayBuffer(), {
      executionProviders:['wasm'], graphOptimizationLevel:'all'
    });
    const n = 320 * 320, pixels = new Float32Array(n * 3);
    const mean = [.485,.456,.406], sd = [.229,.224,.225];
    for (let i=0; i<n; i++) for(let j=0; j<3; j++) {
      pixels[i+j*n]=(rgba[i*4+j]/255-mean[j])/sd[j];
    }
    const out = model.outputNames[0];
    const results = await model.run({[model.inputNames[0]]:new ort.Tensor('float32',pixels,[1,3,320,320])},[out]);
    const scores=results[out].data;
    let lo=1,hi=0;
    for(const p of scores){lo=Math.min(p,lo);hi=Math.max(p,hi)}
    if(hi-lo < .03) throw Error('No dominant subject');
    const mask=Uint8Array.from(scores,p=>Math.round(255*(p-lo)/(hi-lo)));
    self.postMessage(mask,[mask.buffer]);
  } catch (e) {
    console.warn('Local subject mask unavailable',String(e).slice(0,240));
    self.postMessage(null);
  }
};
