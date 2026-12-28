# python faces.py: the pictures faces.dart leaves in faces/, ready for the film (a/q, a/ask, a/back).
# the app's faces, laid on their own colour (so the round corners never show a dark thread) and made light to load
import glob,os
from PIL import Image
from multiprocessing import Pool
def one(x):
    f,o,w=x;im=Image.open(f).convert('RGBA');bg=Image.new('RGBA',im.size,im.getpixel((im.width//2,12)));bg.alpha_composite(im);im=bg.convert('RGB')
    if w!=im.width:im=im.resize((w,round(im.height*w/im.width)),Image.LANCZOS)
    im.save(o,quality=93,subsampling=0);return o
for d in('q','ask','back'):os.makedirs('a/'+d,exist_ok=True)
J=[(f,'a/q/'+os.path.basename(f)[2:-4]+'.jpg',1281) for f in glob.glob('faces/q-*.png')]
J+=[(f,'a/ask/'+os.path.basename(f)[:-4]+'.jpg',1647) for f in glob.glob('faces/ask/*.png')]
J+=[(f,'a/back/'+('f045' if 'end' in f else os.path.basename(f)[:-4])+'.jpg',1647) for f in glob.glob('faces/back/*.png')]
with Pool(4) as p:print(len(p.map(one,J)))
