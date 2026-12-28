# Caesar's dial on its way to being the Sun: twenty more frames after the 130th. first everything round it goes dark, then the dial itself, the letters last
import os,glob
import numpy as np
from PIL import Image
D='clips/h_film-caesar/';os.makedirs(D,exist_ok=True)
for i in range(131):
    if not os.path.exists(D+f'f{i:05d}.jpg'):os.link(f'clips/h_history-caesar-cipher-wheel/f{i:05d}.jpg',D+f'f{i:05d}.jpg')
im=np.asarray(Image.open(D+'f00130.jpg').convert('RGB'),float);h,w=im.shape[:2];y,x=np.mgrid[:h,:w]
r=np.hypot(x-640.2,y-1299.3);ins=np.clip((547.5-r)/2+.5,0,1)[...,None]           # the circle, measured on that frame
lum=im.max(2,keepdims=True)/255;cream=np.clip((im[...,2:3]-90)/90,0,1)           # what is cream goes first, the amber letters stay a moment more
s=lambda u:u*u*(3-2*u)
for n in range(1,21):
    a=s(min(1,n/10));b=s(max(0,(n-10)/10))
    o=im*(ins*(1-b*(.55+.45*cream)-.45*(1-cream)*max(0,(n-15)/5))+(1-ins)*(1-a))
    Image.fromarray(np.clip(o,0,255).astype('uint8')).save(D+f'f{130+n:05d}.jpg',quality=95,subsampling=0)
if not os.path.exists('a/q/film-caesar.jpg'):os.link('a/q/history-caesar-cipher-wheel.jpg','a/q/film-caesar.jpg')
