"""Pack the current trained weights verbatim. Fuse the fixed graph's padding,
activation, normalization and concatenation with the kernels consuming them."""
from pathlib import Path
import json,struct
import numpy as np
import hashlib
import sys

def fields(buf):
    i=0
    def readvi():
        nonlocal i
        v=0
        for j in range(10):
            b=buf[i];i+=1
            v|=(b&127)<<(j*7)
            if b<128:return v
        raise ValueError()
    while i<len(buf):
        k=readvi();n=k>>3;t=k&7
        if t==0:yield (n,readvi())
        elif t==2:
            size=readvi();yield(n,buf[i:i+size]);i+=size
        else:raise ValueError((n,t))

# This is intentionally a packer for these exact source graphs. The channel
# streaming schedule in kernel.c is not a general ONNX interpreter.
expected={
    'cut':'d38738adc00b990818e526528a1c85f7beb983b4e430b27e0ddff6d099bdfe4c',
    'ink':'4b9c13fcc78b5c7867637b6dc4720435f49432a12d0fece5d436b916f0f5f119',
}
if len(sys.argv)!=3:
    raise SystemExit('usage: pack.py <original-model-directory> <output-directory>')
here=Path(sys.argv[2])
here.mkdir(parents=True,exist_ok=True)
for net,digest in expected.items():
    raw=(Path(sys.argv[1])/f'{net}.onnx').read_bytes()
    if hashlib.sha256(raw).hexdigest()!=digest:
        raise ValueError(f'Incompatible {net}.onnx')
    graph=list(fields(dict(fields(raw))[7]))
    ts={dict(fields(v))[8]:v for k,v in graph if k==5}
    def data(x):return dict(fields(ts[x]))[9]
    def shape(x):return [v for k,v in fields(ts[x]) if k==1]
    ops=[[0]]
    ids={b'image':[0],b'input.1':[0]}
    packed=bytearray()
    def add(data):
        off=len(packed)
        packed.extend(data)
        packed.extend(bytes(-len(packed)%4))
        return off
    def emit(op,args,*meta):
        ids[out]=[len(ops)]
        ops.append([op,args,*meta])
    for k,p in graph:
        if k!=1: continue
        node=dict(fields(p));op=node[4];out=node[2]
        x=[a for t,a in fields(p) if t==1]
        if not x or x[0] not in ids:continue
        src=ids[x[0]]
        if op in (b'Conv',b'ConvTranspose'):
            trans=op==b'ConvTranspose'
            attrs={dict(fields(a))[1]:[v for t,v in fields(a) if t==8] for t,a in fields(p) if t==5}
            w=x[1]
            kind=next(s for s in (b'',b'@h',b'@q') if w+s in ts)
            d=shape(w+kind)
            assert d[2]==d[3] and (d[2]==3 or d[2]==7 or d[2]==1)
            b=add(data(x[2]))
            assert not kind or kind==b'@h' or not any(data(w+b'@z'))
            scale=add(data(w+b'@s')) if kind==b'@q' else -1
            weight=add(data(w+kind))
            emit(5 if trans else 1, src, d[trans],d[2],attrs[b'strides'][0],attrs[b'dilations'][0],0,b,scale,weight,d[0],d[1]*d[2]*d[3],{b'':0,b'@h':1,b'@q':2}[kind])
        elif op==b'MaxPool':emit(2,src)
        elif op==b'Resize':emit(3,src,int(out)>=1876)
        elif op==b'Add':emit(4,src+ids[x[1]])
        elif op==b'Concat':ids[out]=sum((ids[a] for a in x),[])
        elif op in (b'InstanceNormalization',b'Relu',b'Pad',b'Sigmoid'):
            ids[out]=src
            if op==b'InstanceNormalization':
                assert all(np.all(np.frombuffer(data(t),dtype='<f4')==n) for t,n in zip(x[1:],[1,0]))
                ops[src[0]][6]|=2
            if op==b'Relu':ops[src[0]][6]|=1
            if op==b'Sigmoid':break
        elif op!=b'Shape':raise ValueError(op)
    header=json.dumps(ops,separators=(',',':')).encode()
    header+=b' ' * (-len(header)%4)
    (here/(net+'.bin')).write_bytes(struct.pack('<I',len(header))+header+packed)
    print(net,len(ops),len(header),len(packed),ops[-1])
