# The Great Wave in two layers: the print as it is, and the print before its blue (paper and the drawn line only).
import cv2, numpy as np
# Run beside `risorse/Tsunami_by_hokusai_19th_century.jpg`, the public-domain scan on Wikimedia Commons.
R=''
im=cv2.imread(R+'risorse/Tsunami_by_hokusai_19th_century.jpg'); k=im.shape[1]/1000
x0,x1,y0,y1=[int(v*k) for v in (206,726,44,592)]
c=im[y0:y1,x0:x1]; W=1110; H=int(W*c.shape[0]/c.shape[1]); c=cv2.resize(c,(W,H),interpolation=cv2.INTER_AREA)
lab=cv2.cvtColor(c,cv2.COLOR_BGR2LAB).astype(np.float32); L,A,B=lab[...,0]/2.55,lab[...,1]-128,lab[...,2]-128
E=lambda n:cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(n,n))
deep=np.clip((2-B)/10,0,1)*np.clip((78-L)/14,0,1)           # the two dark blues, and the line, which is blue as well
pale=np.clip((-A-3.2)/3,0,1)*np.clip((L-60)/12,0,1)         # the thin blue of the foam
D=((B<-3)&(L<62)).astype(np.uint8)
big=cv2.morphologyEx(cv2.morphologyEx(D,cv2.MORPH_OPEN,E(9)),cv2.MORPH_CLOSE,E(17))
thin=(D&(1-cv2.dilate(big,E(3)))).astype(np.float32); thin=cv2.GaussianBlur(thin,(0,0),.7)
soft=cv2.GaussianBlur(D.astype(np.float32),(0,0),1.5); P=(soft>.5).astype(np.uint8)
# foam drops too small to draw are dropped, so the empty wave is clean paper with its line
n,lb,st,_=cv2.connectedComponentsWithStats(1-P,connectivity=4)
for i in range(1,n):
    if st[i,4]<70: P[lb==i]=1
n,lb,st,_=cv2.connectedComponentsWithStats(P,connectivity=8)
for i in range(1,n):
    if st[i,4]<260: P[lb==i]=0
edge=cv2.morphologyEx(P,cv2.MORPH_GRADIENT,E(3)).astype(np.float32); edge=cv2.GaussianBlur(edge,(0,0),.85)
line=np.clip(np.maximum(thin,edge*1.05),0,1)[...,None]
wipe=np.clip(np.maximum(np.maximum(deep,pale),cv2.GaussianBlur(cv2.dilate(P,E(5)).astype(np.float32),(0,0),1)),0,1); wipe=cv2.GaussianBlur(wipe,(0,0),1.2)[...,None]
# paper: the foam's own white, with the grain of the sheet
foam=cv2.cvtColor(np.uint8([[[int(96*2.55),126,139]]]),cv2.COLOR_LAB2BGR)[0,0].astype(np.float32)
rng=np.random.default_rng(7); f=rng.normal(0,1,(H,W)).astype(np.float32); f=cv2.GaussianBlur(f,(0,0),1.1); f=cv2.GaussianBlur(f,(11,1),0); f=f/f.std()*1.9
under=foam+f[...,None]
ink=np.array([92,70,52],np.float32)
b=c.astype(np.float32)*(1-wipe)+under*wipe; b=b*(1-line)+ink*line
b=np.clip(b,0,255).astype(np.uint8)
cv2.imwrite(R+'onda-senza.webp',b,[cv2.IMWRITE_WEBP_QUALITY,84]); cv2.imwrite(R+'onda.webp',c,[cv2.IMWRITE_WEBP_QUALITY,86])
s=np.hstack([c,b]); cv2.imwrite(R+'risorse/onda-due.jpg',cv2.resize(s,(1500,int(1500*s.shape[0]/s.shape[1])),interpolation=cv2.INTER_AREA),[cv2.IMWRITE_JPEG_QUALITY,90]); print(W,H)
