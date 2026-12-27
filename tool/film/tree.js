// A tree made of light: grown branch by branch, then given back to the air it came from.
const Tree=(()=>{const r=rnd(11),g=()=>{let u=0;for(let i=0;i<4;i++)u+=r();return(u-2)*.87};const P=[];
 const V=(x,y,z)=>[x,y,z],add=(a,b,k=1)=>[a[0]+b[0]*k,a[1]+b[1]*k,a[2]+b[2]*k],len=a=>Math.hypot(...a),nor=a=>{const l=len(a)||1;return[a[0]/l,a[1]/l,a[2]/l]};
 const tips=[];(function grow(p,d,L,w,t,k){const n=9;let q=p,dir=d;for(let i=0;i<n;i++){dir=nor(add(dir,[g()*.16,g()*.10+.035,g()*.16]));const q2=add(q,dir,L/n),m=Math.max(5,Math.round((k<2?900:k<4?170:k<6?46:15)*L*Math.sqrt(w)*2.2));for(let j=0;j<m;j++){const u=r(),a=r()*6.283,ww=w*(1-.32*(i+u)/n),s=Math.cos(a)*ww,c=Math.sin(a)*ww,b=add(q,add(q2,q,-1),u);P.push([b[0]+s,b[1],b[2]+c,t+(i+u)/n*L*.21,.42+.7*r(),0,k])}q=q2}
   const te=t+L*.21;if(k>=5)tips.push([q,te]);if(k>=7)return;const kids=k<1?4:k<5?3:2,off=r()*6.283;for(let i=0;i<kids;i++){const a=off+i/kids*6.283+g()*.35,sp=k<1?.62:.55+.2*r(),nd=nor([dir[0]*(1-sp*.4)+Math.cos(a)*sp,dir[1]*(1-sp*.4)+.10,dir[2]*(1-sp*.4)+Math.sin(a)*sp]);grow(q,nd,L*(.70+.12*r()),w*.60,te,k+1)}})([0,0,0],[0,1,0],1.25,.125,0,0);
 // roots
 for(let i=0;i<9;i++){let a=i/9*6.283+g()*.3,q=[0,.03,0];for(let j=0;j<46;j++){a+=g()*.13;const st=.032;q=[q[0]+Math.cos(a)*st,q[1]-.006-.012*r(),q[2]+Math.sin(a)*st];for(let e=0;e<8;e++)P.push([q[0]+g()*.018*(1-j/50),q[1]+g()*.014,q[2]+g()*.018,.02+j*.006,.25+.45*r(),0,1])}}
 const nl=Math.min(62000/tips.length,40);for(const [q,t] of tips)for(let j=0;j<nl;j++){const s=.085+.12*r();P.push([q[0]+g()*s*1.25,q[1]+g()*s,q[2]+g()*s*1.25,t+.02+.22*r(),.28+.8*r()*r(),1,8])}
 let ym=0,tm=0;for(const p of P){ym=Math.max(ym,p[1]);tm=Math.max(tm,p[3])}
 const N=P.length,F=new Float32Array(N*12);P.forEach((p,i)=>{const o=i*12;F[o]=p[0]/ym;F[o+1]=p[1]/ym;F[o+2]=p[2]/ym;F[o+3]=p[3]/tm;F[o+4]=p[4];F[o+5]=p[5];F[o+6]=r();F[o+7]=r();F[o+8]=g();F[o+9]=g();F[o+10]=g();F[o+11]=p[6]});
 const WW=1920,HH=1080,B=new Float32Array(WW*HH*3),c=document.createElement('canvas');c.width=WW;c.height=HH;const x=c.getContext('2d'),im=x.createImageData(WW,HH),D=im.data;for(let i=3;i<D.length;i+=4)D[i]=255;
 const lin=h=>[1,3,5].map(i=>Math.pow(parseInt(h.slice(i,i+2),16)/255,2.2));const TW=SUB.map(s=>lin(s[2]));
 function draw(s){B.fill(0);const {grow,air,ring,rot,cx,cy,H,lum,hue}=s,cr=Math.cos(rot),sr=Math.sin(rot);
  for(let i=0;i<N;i++){const o=i*12;const b=F[o+3]*.93,gr=(grow-b)/.07;if(gr<=0)continue;const k=Math.min(1,gr),e=1-(1-k)**3,s1=F[o+6],s2=F[o+7];let X=F[o],Y=F[o+1],Z=F[o+2];
   // comes in from the air around it, settles where it belongs
   const fr=(1-e)*.5;X+=F[o+8]*fr;Y+=F[o+9]*fr*.6;Z+=F[o+10]*fr;
   if(air>0){const dl=.45*(1-Y)*.6+s1*.28,a=Math.max(0,Math.min(1,(air-dl)/(1-.55))),q=a*a*(3-2*a)*1.0,sw=3.2*q*(.4+s2),d=q*(1.1+1.5*s1);const ax=X+F[o+8]*d+.35*q*Math.sin(Y*7+s1*6+air*4),az=Z+F[o+10]*d;X=ax*Math.cos(sw*.35)-az*Math.sin(sw*.35);Z=ax*Math.sin(sw*.35)+az*Math.cos(sw*.35);Y+=F[o+9]*d*.55+q*.34*s2}
   const xr=X*cr-Z*sr,zr=X*sr+Z*cr,pz=1/(1+zr*.26);let sx=cx+xr*H*pz,sy=cy-(Y-.5)*H*pz+zr*H*.05;let I=F[o+4]*lum*k*(.55+.75*Math.max(0,.5-zr*.55));
   let R,G,Bl;if(F[o+5]){R=.62;G=1;Bl=.60}else{R=1;G=.86;Bl=.62}if(air>0){const w=Math.min(1,air*1.4);R+=(.75-R)*w;G+=(.95-G)*w;Bl+=(1-Bl)*w}
   if(ring>0){const n=Math.floor(s1*20),u=Math.max(0,Math.min(1,(ring*1.35-s2*.35)));const q=1-(1-u)**3,a=-Math.PI/2+(n+.5+(s2-.5)*.74)/20*2*Math.PI+s.spin+(1-q)*2.2,rr=s.RR+F[o+9]*5+(1-q)*F[o+8]*200;sx+=(960+Math.cos(a)*rr-sx)*q;sy+=(540+Math.sin(a)*rr-sy)*q;const T=TW[n];R+=(T[0]*1.6-R)*q;G+=(T[1]*1.6-G)*q;Bl+=(T[2]*1.6-Bl)*q;I*=1-.45*q}
   else if(hue>0){const T=TW[Math.floor(s1*20)];R+=(T[0]*1.5-R)*hue;G+=(T[1]*1.5-G)*hue;Bl+=(T[2]*1.5-Bl)*hue}
   const xi=Math.floor(sx),yi=Math.floor(sy);if(xi<1||yi<1||xi>=WW-2||yi>=HH-2)continue;const fx=sx-xi,fy=sy-yi;
   for(let m=0;m<4;m++){const wx=m&1?fx:1-fx,wy=m>>1?fy:1-fy,w=wx*wy*I,z=((yi+(m>>1))*WW+xi+(m&1))*3;B[z]+=R*w;B[z+1]+=G*w;B[z+2]+=Bl*w}}
  for(let i=0,j=0;i<B.length;i+=3,j+=4){const a=B[i],b=B[i+1],d=B[i+2];if(a+b+d===0){D[j]=D[j+1]=D[j+2]=0;continue}D[j]=255*Math.pow(1-Math.exp(-a),.4545);D[j+1]=255*Math.pow(1-Math.exp(-b),.4545);D[j+2]=255*Math.pow(1-Math.exp(-d),.4545)}x.putImageData(im,0,0);return c}
 return{N,draw}})();
function treeLayer(p){const d=el(p,'<canvas width="1920" height="1080" style="position:absolute;left:0;top:0"></canvas>','position:absolute;inset:0'),g=d.firstChild.getContext('2d');const s1=document.createElement('canvas');s1.width=480;s1.height=270;const sg=s1.getContext('2d');const st={grow:0,air:0,ring:0,rot:0,cx:1330,cy:545,H:960,lum:.5,hue:0,spin:0,RR:285,a:1};
 return{d,st,put(){const c=Tree.draw(st);g.globalCompositeOperation='source-over';g.globalAlpha=1;g.filter='none';g.drawImage(c,0,0);sg.filter='blur(3px)';sg.globalCompositeOperation='copy';sg.drawImage(c,0,0,480,270);g.globalCompositeOperation='lighter';g.globalAlpha=.55;g.imageSmoothingQuality='high';g.drawImage(s1,0,0,1920,1080);sg.filter='blur(14px)';sg.drawImage(c,0,0,480,270);g.globalAlpha=.5;g.drawImage(s1,0,0,1920,1080);d.style.opacity=st.a}}}
