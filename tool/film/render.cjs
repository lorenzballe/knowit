// node render.cjs <from s> <to s> <out.mp4>: eight looks a frame over a 180 degree shutter, averaged. One where nothing moves.
const {chromium}=require('playwright'),{spawn}=require('child_process');const [a,b,out]=[+process.argv[2],+process.argv[3],process.argv[4]];
(async()=>{const br=await chromium.launch({args:['--allow-file-access-from-files']});const p=await br.newPage({viewport:{width:1920,height:1080}});p.on('pageerror',e=>{console.error(e.message);process.exit(1)});
await p.goto('file://'+__dirname+'/film.html');await p.evaluate(()=>ready);
const ff=spawn('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-c:v','mjpeg','-framerate','240','-i','-','-vf',"tmix=frames=8,select='eq(mod(n,8),7)',setpts=N/(30*TB),scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p",'-r','30','-c:v','libx264','-preset','medium','-crf','15','-threads','2','-g','30','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-video_track_timescale','15360',out],{stdio:['pipe','inherit','inherit']});
const put=x=>ff.stdin.write(x)?0:new Promise(r=>ff.stdin.once('drain',r));const shot=async t=>{await p.evaluate(t=>seek(t),t);return p.screenshot({type:'jpeg',quality:97})};
const A=Math.round(a*30),B=Math.round(b*30);for(let f=A;f<B;f++){const t=f/30+1e-5,q=[];q[0]=await shot(t);q[7]=await shot(t+7/8*.5/30);if(q[0].equals(q[7]))q.fill(q[0]);else for(let k=1;k<7;k++)q[k]=await shot(t+k/8*.5/30);for(let k=0;k<8;k++)await put(q[k])}
ff.stdin.end();await new Promise(r=>ff.on('close',r));await br.close();console.log(out,B-A)})();
