# pagina.py: writes pagine/<id>.html for every card in carte/*.js (a head of comments: //@ key: value, then the script)
import glob,os,re,shutil
S=os.path.dirname(os.path.abspath(__file__))+'/'
T=open(S+'modello.html').read()
os.makedirs(S+'pagine',exist_ok=True)
for f in ('due.js','due.css'): shutil.copy(S+f,S+'pagine/'+f)
open(S+'pagine/sagome.js','w').write('window.SAGOME='+open(S+'sagome.json').read().strip()+';')
for f in sorted(glob.glob(S+'carte/*.js')):
    s=open(f).read(); m=dict(re.findall(r'^//@ (\w+): (.*)$',s,re.M)); body=re.sub(r'^//@ .*\n','',s,flags=re.M); i=os.path.basename(f)[:-3]
    out=T; m.setdefault('hintclass',''); m.setdefault('css','')
    for k in ('topic','kind','tag','q','head','hint','sum','keep','src','css','hintclass','aria'): out=out.replace('{{'+k+'}}',m.get(k,''))
    open(S+f'pagine/{i}.html','w').write(out.replace('{{script}}',body).replace('{{id}}',i))
