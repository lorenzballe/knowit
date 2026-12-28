# The Moon's face for the halftone card: NASA's CGI Moon Kit colour map (Lunar Reconnaissance Orbiter camera, public
# domain), in greys, with the local contrast raised so that the bright far side keeps its craters.
import sys
from PIL import Image, ImageOps, ImageFilter
import numpy as np
im=Image.open(sys.argv[1]).convert('L').resize((1080,540),Image.LANCZOS)
a=np.asarray(ImageOps.autocontrast(im,cutoff=(1,1)),float)/255
w=np.concatenate([a[:,-200:],a,a[:,:200]],1)
g=lambda m,r: np.asarray(Image.fromarray((np.clip(m,0,1)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r)),float)/255
m=g(w,34); sd=np.sqrt(np.maximum(g((w-m)**2*8,34)/8,1e-4)); loc=np.clip((w-m)/(3.4*sd)+.5,0,1)[:,200:-200]
Image.fromarray((np.clip(.58*a+.42*loc,0,1)*255).astype('uint8')).save(sys.argv[2],quality=82)
