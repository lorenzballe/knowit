# the app's own A: a clean cut-out of it
import numpy as np
from PIL import Image
g=np.asarray(Image.open('../logo/ios.png').convert('L')).astype(float);al=np.clip((g-19)/(240-19),0,1)
ys,xs=np.where(al>.5);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;print(x0,x1,y0,y1)
c=al[y0-4:y1+4,x0-4:x1+4];im=np.zeros((*c.shape,4),np.uint8);im[...,:3]=(244,241,234);im[...,3]=(c*255).astype(np.uint8);Image.fromarray(im).save('a/mark-a.png');print(im.shape)
