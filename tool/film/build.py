import os,re,json
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../lib/data/subject_icons.dart')).read()
ic=dict(re.findall(r"'([A-Z][A-Za-z ]+)':\s*'([^']+)'",src))
sp=open('a/sprite.svg').read()
open('film.html','w').write(f'<!doctype html><meta charset=utf8><link rel=stylesheet href=film.css><body><div style="position:absolute;width:0;height:0;overflow:hidden">{sp}</div><div id=film></div><script src=a/gsap.min.js></script><script src=a/CustomEase.min.js></script><script src=a/DrawSVGPlugin.min.js></script><script src=a/MotionPathPlugin.min.js></script><script>const ICONS={json.dumps(ic)}</script><script src=film.js></script>')
