import subprocess,numpy as np
import sys;F=sys.argv[1] if len(sys.argv)>1 else 'prevG.mp4'
v=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',F,'-vf','scale=96:54,format=gray','-f','rawvideo','-'],capture_output=True).stdout,np.uint8).reshape(-1,54*96).astype(float)
d=np.abs(np.diff(v,axis=0)).mean(1);print('frames',len(v))
bad=[]
for k in range(60,len(v),60):
    j=d[k-1];n=np.median(np.r_[d[k-4:k-1],d[k:k+3]])
    if j>3*n+1.2:bad.append((k/30,round(j,1),round(n,1)))
print('joins that jump more than their neighbours:',bad or 'none')
# something that vanishes for a moment: blocks of the picture that go and come back within ten frames
b=v.reshape(len(v),9,6,12,8).mean((2,4));fl=[]
for i in range(1,len(v)-11):
    gone=np.abs(b[i]-b[i-1])>25
    if gone.sum()<4:continue
    for k in range(1,10):
        back=(np.abs(b[i+k]-b[i-1])<10)&gone
        if back.sum()>=.8*gone.sum() and np.abs(b[i+k-1]-b[i-1])[gone].mean()>20:fl.append((round(i/30,2),k));break
print('gone for a moment (second, frames):',fl or 'nothing')
# a frozen stretch: the same picture for longer than a second and a half
run=0;fr=[]
for i,x in enumerate(d):
    run=run+1 if x<.02 else 0
    if run==45:fr.append(round(i/30-1.5,1))
print('still for more than 1.5 s from:',fr or 'nowhere')
a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',F,'-f','f32le','-ac','1','-ar','48000','-'],capture_output=True).stdout,np.float32)
e=np.sqrt(np.convolve(a**2,np.ones(480)/480,'same'))[::480]
for t in(1.,3.5,15,24.5,31,33,35.02,37,39,39.98,41,42.5,43,44,44.5,45,46,46.2,46.7,47,48,49,49.5,50,51.5,52.86,55,55.5,57,61,66,67,69,69.5,70.5,71,77):
    w=e[int((t-.12)*100):int((t+.14)*100)];g=np.diff(w);print(t,'strongest rise at',round(t-.12+np.argmax(g)*.01,2),end=' | ')
print()
