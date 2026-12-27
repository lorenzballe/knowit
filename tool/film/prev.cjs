// quick look: node prev.cjs <from> <to> <out.mp4>, 15 a second, half size, no blur
const {chromium}=require('playwright'),{spawn}=require('child_process');const [a,b,out]=[+process.argv[2],+process.argv[3],process.argv[4]];
(async()=>{const br=await chromium.launch({args:['--allow-file-access-from-files']});const p=await br.newPage({viewport:{width:1920,height:1080},deviceScaleFactor:.5});p.on('pageerror',e=>{console.error(e.message);process.exit(1)});
await p.goto('file://'+__dirname+'/film.html');await p.evaluate(()=>ready);const ff=spawn('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-c:v','mjpeg','-framerate','15','-i','-','-vf','scale=in_range=pc:out_range=tv,format=yuv420p','-c:v','libx264','-preset','veryfast','-crf','21','-threads','1',out],{stdio:['pipe','inherit','inherit']});
for(let f=Math.round(a*15);f<Math.round(b*15);f++){await p.evaluate(t=>seek(t),f/15+1e-5);const s=await p.screenshot({type:'jpeg',quality:88});if(!ff.stdin.write(s))await new Promise(r=>ff.stdin.once('drain',r))}
ff.stdin.end();await new Promise(r=>ff.on('close',r));await br.close()})();
