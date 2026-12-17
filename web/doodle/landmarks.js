// A separate worker keeps the two WASM runtimes isolated. Only coordinates
// are returned. No embeddings, identity data, uploads or remote model URLs.
'use strict';
self.exports={};
let assets;
const local=name=>assets?.[name]||self.doodleFiles?.[name]||new URL(name,self.location.href).href;
importScripts(local('vision_bundle.js'));
let detector;
self.onmessage=async({data})=>{
  const {bitmap}=data;assets=data.assets;
  try{
    if(!detector){
      detector=await self.exports.FaceLandmarker.createFromOptions({
        wasmLoaderPath:local('vision_wasm_internal.js'),wasmBinaryPath:local('vision_wasm_internal.wasm')
      },{
        baseOptions:{modelAssetPath:local('face_landmarker.task'),delegate:'CPU'},
        runningMode:'IMAGE',numFaces:6,minFaceDetectionConfidence:.45,minFacePresenceConfidence:.62
      });
    }
    if(!bitmap)return self.postMessage(1);
    const result=detector.detect(bitmap).faceLandmarks;
    self.postMessage(result.map(f=>f.map(p=>[p.x,p.y])));
  } catch(e) {
    self.postMessage({error:'人脸细节模型未能运行，请检查资源后重试。'});
  } finally {bitmap?.close()}
};
