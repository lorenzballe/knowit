import subprocess,numpy as np
import sys;F=sys.argv[1] if len(sys.argv)>1 else 'film.mp4'
v=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',F,'-vf','scale=96:54,format=gray','-f','rawvideo','-'],capture_output=True).stdout,np.uint8).reshape(-1,54*96).astype(float)
d=np.abs(np.diff(v,axis=0)).mean(1);print('frames',len(v))
bad=[]
for k in range(60,len(v),60):
    j=d[k-1];n=np.median(np.r_[d[k-4:k-1],d[k:k+3]])
    if j>3*n+1.2:bad.append((k/30,round(j,1),round(n,1)))
print('joins that jump more than their neighbours:',bad or 'none')
# a frozen stretch: the same picture for longer than a second and a half
run=0;fr=[]
for i,x in enumerate(d):
    run=run+1 if x<.02 else 0
    if run==45:fr.append(round(i/30-1.5,1))
print('still for more than 1.5 s from:',fr or 'nowhere')
a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',F,'-f','f32le','-ac','1','-ar','48000','-'],capture_output=True).stdout,np.float32)
e=np.sqrt(np.convolve(a**2,np.ones(480)/480,'same'))[::480]
for t in(1.,3.5,15,24.5,29,33,39,39.5,41,46,47.08,53,57,63.5,64.86,67,73):
    w=e[int((t-.12)*100):int((t+.14)*100)];g=np.diff(w);print(t,'strongest rise at',round(t-.12+np.argmax(g)*.01,2),end=' | ')
print()
