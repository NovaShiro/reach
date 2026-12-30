// What climbs out of the smoke when the Lamp Carrier takes the light away: a long-armed thing of shadow, modelled as one flowing body.
// Its hands hold the ground while the body is hauled after them. node tools/crawler.mjs  (LOOK=out.png: a contact sheet only)
// Writes assets/fx/crawler.webp and data/crawler.json. Red: light from the lantern on its form. Green: eyes. Alpha: the body.
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const require=createRequire(import.meta.url),{chromium}=require('/opt/node22/lib/node_modules/playwright'),R=path.dirname(fileURLToPath(import.meta.url))+'/..';
const N=62,KIND=2,PX=200,VIEW=[-1.0,2.3,-.22,1.75];// frames, two of them (the other arm first), pictures per metre, what is seen
const page_=()=>{
const V=(x,y,z)=>[x,y,z],add=(a,b,k=1)=>a.map((x,i)=>x+b[i]*k),sub=(a,b)=>a.map((x,i)=>x-b[i]),len=a=>Math.hypot(...a),nz=a=>{const l=len(a)||1;return a.map(x=>x/l)},mul=(a,k)=>a.map(x=>x*k),dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const E={s:t=>t*t*(3-2*t),i:t=>t*t*t,o:t=>1-(1-t)**3,b:t=>1+2.2*(t-1)**3+1.2*(t-1)**2};
// keys: [frame, value…, ease, arc]
const at=(K,f)=>{if(f<=K[0][0])return K[0][1];for(let i=1;i<K.length;i++)if(f<=K[i][0]){const[a,A]=K[i-1],[b,B,e='s',arc=0]=K[i],t=(f-a)/(b-a),u=E[e](t);const v=A.map((x,j)=>x+(B[j]-x)*u);if(arc)v[1]+=arc*Math.sin(Math.PI*u);return v}return K[K.length-1][1]};
const ik=(a,b,l1,l2,pole)=>{let d=sub(b,a),D=len(d);const M=(l1+l2)*.995;if(D>M){d=mul(d,M/D);D=M;b=add(a,d)}const n=nz(d),c=(l1*l1+D*D-l2*l2)/(2*l1*D),p=nz(sub(pole,mul(n,dot(pole,n))));return[add(add(a,n,l1*c),p,l1*Math.sqrt(Math.max(0,1-c*c))),b]};
// the first hand, the second, and the body that follows them
const first=[[0,[.02,-.40]],[5,[.06,.62],'o'],[8,[.10,.66]],[11,[.44,.03],'i'],[25,[.44,.03]],[31,[1.00,.03],'s',.24],[40,[1.00,.03]],[45,[1.42,.03],'s',.22],[48,[1.42,.03]],[53,[1.60,1.52],'o'],[56,[1.86,1.18],'i'],[61,[1.66,.12],'i']];
const second=[[0,[-.05,-.60]],[8,[-.05,-.35]],[13,[.10,.50],'o'],[17,[.36,.03],'i'],[31,[.36,.03]],[37,[1.16,.03],'s',.26],[47,[1.16,.03]],[52,[1.44,1.44],'o'],[56,[1.80,1.02],'i'],[61,[1.60,.10],'i']];
const chest=[[0,[-.02,-.75]],[11,[.00,-.42]],[17,[.08,-.10]],[24,[.20,.44],'s'],[27,[.22,.40]],[33,[.52,.46]],[36,[.60,.42]],[41,[.84,.46]],[47,[1.08,.38]],[53,[1.22,1.04],'o'],[56,[1.38,.92]],[61,[1.34,.12],'i']];
const pelvis=[[0,[-.10,-1.25]],[17,[-.14,-.62]],[24,[-.22,-.12]],[33,[.02,.34]],[41,[.36,.40]],[47,[.62,.36]],[53,[.84,.62],'o'],[56,[.94,.56]],[61,[.86,.04],'i']];
const legA=[[0,[-.2,-1.9]],[24,[-.30,-.60]],[29,[-.05,.10],'o'],[33,[.12,.03]],[40,[.12,.03]],[46,[.62,.03],'s',.12],[61,[.62,.03]]];
const legB=[[0,[-.3,-1.9]],[27,[-.50,-.50]],[33,[-.48,.03]],[36,[-.48,.03]],[43,[.26,.03],'s',.12],[61,[.26,.03]]];
const look=[[0,[.5,1]],[17,[.3,1]],[22,[.9,-.5]],[26,[1,.30],'o'],[33,[1,.0]],[40,[1,.28]],[47,[1,.05]],[53,[1,.40]],[61,[1,-.5]]];
const spread=[[0,[1]],[9,[1]],[12,[.35]],[25,[.35]],[28,[.8]],[32,[.35]],[48,[.4]],[52,[1.15]],[56,[.55]],[61,[.35]]];
window.body=(f,kind)=>{const P=[],cap=(a,b,ra,rb,k=.03,m=0)=>P.push([a,b,ra,rb,k,m]),m=kind?-1:1,tr=f<9?.012*Math.sin(f*2.6):0;
 const c2=at(chest,f),p2=at(pelvis,f),lk=nz([...at(look,f),0]);const sway=.07*Math.sin((f-24)/9*Math.PI)*(f>24&&f<50?1:0)*m;
 const C=V(c2[0],c2[1],sway),H=V(p2[0],p2[1],-sway*.7),ax=nz(sub(C,H)),up=nz(cross(V(0,0,1),ax)),mid=add(mul(add(C,H),.5),up,.07);
 cap(H,mid,.085,.070,.07);cap(mid,C,.075,.135,.08);cap(add(C,ax,-.10),add(C,ax,.06),.145,.11,.07);// belly, ribs
 for(let i=0;i<3;i++){const b=add(add(C,ax,-.04-.075*i),up,-.02);for(const s of[-1,1])cap(add(b,V(0,0,s*.10)),add(add(b,up,-.115),V(0,0,s*.05)),.020,.012,.018)}
 for(let i=0;i<7;i++){const t=i/6,b=t<.5?add(H,sub(mid,H),t*2):add(mid,sub(C,mid),t*2-1),h=.012;cap(add(b,up,.075),add(add(b,up,.085+h),ax,-.012),.030,.020,.022)}// the bones of the back
 const nk=add(add(C,ax,.07),up,.05),hd=add(nk,nz(add(add(ax,lk,.9),up,.25)),.20),sd=cross(V(0,0,1),lk);
 cap(add(C,ax,.02),nk,.085,.055,.06);cap(nk,hd,.050,.055,.05);
 const sk=add(hd,lk,.03);cap(add(sk,add(mul(lk,-.055),sd,.035)),add(sk,add(mul(lk,.035),sd,.020)),.080,.074,.04);cap(add(sk,add(mul(lk,.045),sd,-.03)),add(sk,add(mul(lk,.060),sd,-.080)),.048,.034,.022);// a human skull, the cheeks
 const gape=.03+.05*Math.max(0,Math.sin((f-22)/6*Math.PI))*(f>22&&f<28?1:0)+(f>48&&f<58?.075:0);cap(add(sk,add(mul(lk,-.02),sd,-.080-gape*.45)),add(sk,add(mul(lk,.062),sd,-.105-gape*.8)),.027,.022,.020);// the jaw drops
 for(let i=0;i<9;i++){const a=(i-4)/4,w=.05*Math.sin(f*.42+i*1.9),l=.24+.09*((i*5)%3);const h0=add(add(sk,add(mul(lk,-.03-.05*(1-Math.abs(a))),sd,.075-.05*a*a)),V(0,0,a*.082)),h1=add(add(h0,lk,-.085),V(w*.4,-l*.55,a*.045)),h2=add(h1,V(-.07+w,-l*.75,a*.01));cap(h0,h1,.030,.018,.022);cap(h1,h2,.018,.0015,.014)}// hair, hanging
 for(const s of[-1,1])cap(add(add(sk,add(mul(lk,.112),sd,.004)),V(0,0,s*.030)),add(add(sk,add(mul(lk,.092),sd,.014)),V(0,0,s*.056)),.0125,.009,.004,1);
 const sp=at(spread,f)[0];
 for(const[K,s,off]of[[first,m,0],[second,-m,1]]){const h=at(K,f),wide=.17+(h[1]<.1?.09:.03),W0=V(h[0]+tr,h[1]+.075,s*wide),sh=add(add(C,V(0,0,s*.15)),up,.035);
  const[el,wr]=ik(sh,W0,.44,.47,V(-.45,1.0,s*.75));cap(add(C,up,.02),sh,.085,.062,.05);cap(sh,el,.056,.036,.04);cap(el,add(el,nz(sub(el,mul(add(sh,wr),.5))),.055),.026,.004,.02);cap(el,wr,.040,.024,.025);
  const fl=h[1]<.12,fd=fl?nz(V(1,-.32,0)):nz(add(nz(sub(wr,el)),f>50?V(.55,-.25,0):V(.10,.25,0),.8)),side=V(0,0,1),dn=nz(cross(fd,side)),palm=add(wr,fd,.10);cap(wr,palm,.030,.040,.025);
  const back=dn[1]>0?dn:mul(dn,-1);
  for(let i=0;i<5;i++){const u=i<4?(i-1.5)/1.5:s>0?-1.5:1.5,sd2=u*sp*.62,th=i===4;const base=add(add(palm,side,u*.030),fd,th?-.06:.0),d1=nz(add(add(fd,side,sd2),back,fl?.55:.10)),kn=add(base,d1,th?.08:.120-.012*Math.abs(u)),d2=nz(add(add(fd,side,sd2*.55),back,fl?-1.25:-.35-.55*(1.1-sp))),tp=add(kn,d2,(th?.13:.20)-.012*Math.abs(u));cap(base,kn,.017,.0145,.014);cap(kn,tp,.0150,.0016,.010)}}
 for(const[K,s]of[[legA,m],[legB,-m]]){const h=at(K,f),A=V(h[0],h[1]+.05,s*.16),hp=add(H,V(0,0,s*.085));const[kn,an]=ik(hp,A,.44,.46,V(.75,.65,s*.55));cap(hp,kn,.072,.042,.05);cap(kn,an,.042,.024,.03);for(let i=-1;i<2;i++)cap(an,add(an,V(.17,-.045,i*.06)),.024,.004,.018)}
 for(let i=0;i<11;i++){const u=i/10,o=i%2?1:-1,b=u<.5?add(H,sub(mid,H),u*2):add(mid,sub(C,mid),u*2-1),w=.06*Math.sin(f*.33+i*1.3),l=.20+.10*((i*7)%4)/3,a=add(add(b,up,.0),V(0,0,o*.10)),k=add(a,V(-.05+w*.4,-l*.6,o*.03)),e=add(k,V(-.09+w,-l*.6,0));cap(a,k,.030,.017,.03);cap(k,e,.017,.0015,.012)}// what is left of a shroud
 return P};
const cv=document.createElement('canvas'),gl=cv.getContext('webgl2',{alpha:true,premultipliedAlpha:false,preserveDrawingBuffer:true});
const fs_=`#version 300 es
precision highp float;out vec4 o;uniform vec4 view;uniform vec2 res;uniform vec4 A[130];uniform vec4 B[130];uniform vec2 K[130];uniform int n;
const float yw=.46,pt=.20;
mat3 M=mat3(cos(yw),0.,sin(yw), 0.,1.,0., -sin(yw),0.,cos(yw));
float cone(vec3 p,vec3 a,vec3 b,float r1,float r2){vec3 ba=b-a,pa=p-a;float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-6),0.,1.);return length(pa-ba*h)-mix(r1,r2,h);}
float eye;
float map(vec3 p){float d=9.;eye=9.;for(int i=0;i<n;i++){float c=cone(p,A[i].xyz,B[i].xyz,A[i].w,B[i].w);if(K[i].y>.5){eye=min(eye,c);continue;}float k=K[i].x,h=max(k-abs(d-c),0.)/k;d=min(d,c)-h*h*k*.25;}
 return d;}
void main(){vec2 q=vec2(mix(view.x,view.y,gl_FragCoord.x/res.x),mix(view.z,view.w,gl_FragCoord.y/res.y));
 // x runs to the right and a little towards us
 vec3 f=vec3(sin(yw)*-1.*cos(pt),-sin(pt),-cos(yw)*cos(pt));vec3 r=vec3(cos(yw),0.,-sin(yw)),u=cross(r,f);
 vec3 ro=r*q.x/1.+u*q.y/cos(pt)*1.-f*4.;ro.y+=0.;float t=1.5;vec3 p;float d=1.;bool hit=false;
 for(int i=0;i<90;i++){p=ro+f*t;d=min(map(p),eye);if(d<.0012){hit=true;break;}t+=d*.9;if(t>7.)break;}
 float g=(ro.y-0.)/-f.y; // where the ground is met
 if(!hit||t>g){o=vec4(0);return;}
 bool ey=eye<.003;vec2 e=vec2(.0018,0);vec3 nn=normalize(vec3(map(p+e.xyy)-map(p-e.xyy),map(p+e.yxy)-map(p-e.yxy),map(p+e.yyx)-map(p-e.yyx)));
 float ao=1.;for(int i=1;i<5;i++){float s=.035*float(i);ao-=max(0.,s-map(p+nn*s))*2.2/float(i);}ao=clamp(ao,0.,1.);
 vec3 L=normalize(vec3(.75,.62,.25));float rim=pow(1.-max(dot(nn,-f),0.),2.2),l=max(dot(nn,L),0.);
 o=vec4(clamp((l*l*.45+rim*(.25+.75*l))*ao,0.,1.),ey?1.:0.,clamp(p.y,0.,1.),1.);}`;
const sh=(t,s)=>{const x=gl.createShader(t);gl.shaderSource(x,s);gl.compileShader(x);if(!gl.getShaderParameter(x,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(x));return x};
const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,`#version 300 es
void main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.-1.,0,1);}`));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,fs_));gl.linkProgram(pr);if(!gl.getProgramParameter(pr,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(pr));gl.useProgram(pr);const U=n=>gl.getUniformLocation(pr,n);
window.shot=(f,kind,px,view)=>{const W=Math.round((view[1]-view[0])*px),H=Math.round((view[3]-view[2])*px),Q=2;cv.width=W*Q;cv.height=H*Q;gl.viewport(0,0,W*Q,H*Q);const P=window.body(f,kind);const a=[],b=[],k=[];for(const p of P){a.push(...p[0],p[2]);b.push(...p[1],p[3]);k.push(p[4],p[5])}gl.uniform4fv(U('A'),a);gl.uniform4fv(U('B'),b);gl.uniform2fv(U('K'),k);gl.uniform1i(U('n'),P.length);gl.uniform4f(U('view'),...view);gl.uniform2f(U('res'),W*Q,H*Q);// only where the body is
 let X0=9,X1=-9,Y0=9,Y1=-9;for(const q of P)for(const[e,z]of[[q[0],q[2]],[q[1],q[3]]]){const x=e[0]*Math.cos(.46)-e[2]*Math.sin(.46),y=(e[1]*Math.cos(.20)-(e[0]*Math.sin(.46)+e[2]*Math.cos(.46))*Math.sin(.20))*Math.cos(.20),m=z+.05;X0=Math.min(X0,x-m);X1=Math.max(X1,x+m);Y0=Math.min(Y0,y-m);Y1=Math.max(Y1,y+m)}
 const sx=x=>Math.max(0,Math.min(W*Q,Math.floor((x-view[0])*px*Q))),sy=y=>Math.max(0,Math.min(H*Q,Math.floor((y-view[2])*px*Q)));gl.disable(gl.SCISSOR_TEST);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.enable(gl.SCISSOR_TEST);gl.scissor(sx(X0),sy(Y0),Math.max(0,sx(X1)-sx(X0)),Math.max(0,sy(Y1)-sy(Y0)));gl.drawArrays(gl.TRIANGLES,0,3);const c=document.createElement('canvas');c.width=W;c.height=H;const g=c.getContext('2d',{willReadFrequently:true});g.imageSmoothingQuality='high';g.drawImage(cv,0,0,W,H);return c};
};
const start=()=>chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});// a browser for every worker: each draws on one processor
const L=process.env.LOOK,list=L?(process.env.F||'4,9,12,16,20,24,28,31,35,38,42,46,50,53,56,60').split(',').map(x=>[+x,+(process.env.K||0)]):[...Array(N*KIND)].map((_,i)=>[i%N,Math.floor(i/N)]);
const jobs=list.map((x,i)=>[...x,i]),out=[];
await Promise.all([0,1,2,3].map(async()=>{const b=await start(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body>');await p.evaluate(`(${page_})()`);let j;while(j=jobs.shift())out[j[2]]=await p.evaluate(([f,k,px,v])=>{const c=window.shot(f,k,px,v),W=c.width,H=c.height,d=c.getContext('2d').getImageData(0,0,W,H).data;let x0=W,y0=H,x1=-1,y1=-1;for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(d[(y*W+x)*4+3]>8){x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y)}return{u:c.toDataURL(),W,H,x0,y0,x1,y1}},[j[0],j[1],PX,VIEW]);await b.close()}));
const b=await start();
const p=await b.newPage();await p.setContent('<body>');
if(L){const u=await p.evaluate(async out=>{const n=4,W=out[0].W,H=out[0].H,c=document.createElement('canvas');c.width=n*W;c.height=Math.ceil(out.length/n)*H;const g=c.getContext('2d');g.fillStyle='#8a5030';g.fillRect(0,0,c.width,c.height);for(let i=0;i<out.length;i++){const m=new Image;m.src=out[i].u;await m.decode();const t=document.createElement('canvas');t.width=W;t.height=H;const q=t.getContext('2d');q.drawImage(m,0,0);const d=q.getImageData(0,0,W,H);for(let k=0;k<d.data.length;k+=4){const l=d.data[k]/255,e=d.data[k+1];d.data[k]=8+l*170+e;d.data[k+1]=5+l*70+e*.7;d.data[k+2]=10+l*20+e*.2}q.putImageData(d,0,0);g.drawImage(t,i%n*W,Math.floor(i/n)*H)}return c.toDataURL()},out);fs.writeFileSync(L,Buffer.from(u.split(',')[1],'base64'))}
else{const r=await p.evaluate(async([out,ox,oy])=>{const im=await Promise.all(out.map(async o=>{const m=new Image;m.src=o.u;await m.decode();return m}));const S=out.map(o=>o.x1<0?[0,0,4,4]:[Math.max(0,o.x0-2),Math.max(0,o.y0-2),o.x1-o.x0+5,o.y1-o.y0+5]),ord=S.map((_,i)=>i).sort((a,b)=>S[b][3]-S[a][3]),MW=3072,P=[];let x=0,y=0,rh=0;for(const i of ord){const[,,w,h]=S[i];if(x+w>MW){x=0;y+=rh+4;rh=0}P[i]=[x,y];x+=w+4;rh=Math.max(rh,h)}const c=document.createElement('canvas');c.width=MW;c.height=Math.ceil((y+rh)/4)*4;const g=c.getContext('2d');S.forEach(([a,b,w,h],i)=>g.drawImage(im[i],a,b,w,h,...P[i],w,h));return{u:c.toDataURL('image/webp',.95),h:c.height,fr:S.map(([a,b,w,h],i)=>[...P[i],w,h,Math.round(a-ox),Math.round(b-oy)])}},[out,-VIEW[0]*PX,VIEW[3]*PX]);
fs.writeFileSync(R+'/assets/fx/crawler.webp',Buffer.from(r.u.split(',')[1],'base64'));fs.writeFileSync(R+'/data/crawler.json',JSON.stringify({n:N,kinds:KIND,ppm:PX,fr:r.fr}));console.log('crawler',3072,r.h)}
await b.close();
