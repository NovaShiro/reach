// What climbs out of the smoke when the Lamp Carrier takes the light away: a long-armed thing of shadow, modelled as one flowing body.
// Its hands hold the ground while the body is hauled after them. node tools/crawler.mjs  (LOOK=out.png: a contact sheet only)
// node tools/crawler.mjs wraith: the screaming dead that pour out of the Judge's gate, three of them, flying to the right, twelve frames that repeat.
// node tools/crawler.mjs grip: one of the Page Eater's many arms, closing round somebody's waist. Two pictures of each frame: what is behind them, and the fingers in front.
// Green here is bone. The one it holds stands at 0,0, and the arm comes up from far below.
// Writes assets/fx/crawler.webp and data/crawler.json (or wraith). Red: light from the lantern on its form. Green: eyes. Alpha: the body.
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const require=createRequire(import.meta.url),{chromium}=require('/opt/node22/lib/node_modules/playwright'),R=path.dirname(fileURLToPath(import.meta.url))+'/..';
const WHO=process.argv[2]||'crawler',FLY=WHO==='wraith',GRIP=WHO==='grip',[N,KIND,PX,VIEW]=GRIP?[20,2,230,[-.80,.80,-1.75,1.0]]:FLY?[12,3,190,[-1.75,1.25,-.72,.80]]:[62,2,200,[-1.0,2.3,-.22,1.75]];// frames, two of them (the other arm first), pictures per metre, what is seen
const page_=([FLY,GRIP])=>{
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
window.wraith=(f,kind)=>{const P=[],cap=(a,b,ra,rb,k=.03,m=0)=>P.push([a,b,ra,rb,k,m]),w=f/12*Math.PI*2,T=Math.PI*2;
 // one long wave runs down it from the head to the last rag
 const line=u=>V(.52-1.05*u-.25*u*u,.05+(.03+.13*u)*Math.sin(w-u*4.2+kind*2.1),(.02+.09*u)*Math.cos(w-u*3.6+kind));
 const C=line(.28),H=line(.80),ax=nz(sub(line(.18),line(.40))),up=nz(cross(V(0,0,1),ax)),mid=line(.55);
 cap(H,mid,.040,.055,.06);cap(mid,C,.060,.120,.08);cap(add(C,ax,-.08),add(C,ax,.08),.130,.095,.06);
 for(let i=0;i<4;i++){const b=add(add(C,ax,.03-.075*i),up,.0);for(const q of[-1,1])cap(add(b,V(0,0,q*.105)),add(add(b,up,-.12+.012*i),V(0,0,q*.045)),.019,.011,.014)}
 for(let i=0;i<9;i++){const b=line(.24+.07*i);cap(add(b,up,.070-.004*i),add(add(b,up,.105-.006*i),ax,-.03),.026,.012,.018)}
 const lk=nz(V(1,[.02,-.10,.14][kind]+.05*Math.sin(w+1),.62)),nk=add(add(C,ax,.10),up,.03),hd=add(nk,nz(add(ax,lk)),.19),sd=nz(cross(V(0,0,1),lk));
 cap(add(C,ax,.04),nk,.070,.045,.05);cap(nk,hd,.042,.050,.045);
 const sk=add(hd,lk,.03),i0=P.length;cap(add(sk,add(mul(lk,-.060),sd,.040)),add(sk,add(mul(lk,.045),sd,.022)),.086,.076,.04);cap(add(sk,add(mul(lk,.050),sd,-.030)),add(sk,add(mul(lk,.075),sd,-.070)),.046,.032,.020);
 for(const q of[-1,1])cap(add(add(sk,add(mul(lk,.075),sd,-.020)),mul(cross(lk,sd),q*.050)),add(add(sk,add(mul(lk,.02),sd,-.045)),mul(cross(lk,sd),q*.066)),.022,.014,.016);// cheekbones
 const gape=[.120,.095,.145][kind]+.018*Math.sin(w*2);cap(add(sk,add(mul(lk,-.020),sd,-.080-gape*.45)),add(sk,add(mul(lk,.066),sd,-.085-gape)),.027,.024,.014);for(const q of[-1,1])cap(add(add(sk,add(mul(lk,-.03),sd,-.045)),mul(cross(lk,sd),q*.045)),add(add(sk,add(mul(lk,.0),sd,-.085-gape*.6)),mul(cross(lk,sd),q*.034)),.017,.014,.012);
 for(const q of[-1,1]){const e=add(add(sk,add(mul(lk,.108),sd,.002)),mul(cross(lk,sd),q*.036));cap(e,add(e,add(mul(cross(lk,sd),q*.014),sd,.010)),.0165,.011,.004,1);cap(add(add(e,sd,.026),lk,.004),add(add(add(e,sd,.034),lk,-.014),cross(lk,sd),q*.036),.013,.010,.012)}P.length=i0;P.head=[sk,lk,sd,gape];
 const wave=(h0,dir,l,ph,amp,r)=>{let a=h0;for(let j=1;j<4;j++){const u=j/3,e=add(h0,add(mul(dir,l*u),V(0,amp*u*Math.sin(w-u*3.4+ph),amp*.6*u*Math.cos(w-u*3+ph))));cap(a,e,r*(1-(j-1)/3)+.002,r*(1-j/3)+.0015,.018);a=e}};
 for(let i=0;i<9;i++){const a=(i-4)/4;wave(add(add(sk,add(mul(lk,-.05),sd,.070-.05*a*a)),V(0,0,a*.080)),nz(V(-1,.10+.05*((i*3)%4),a*.25)),.34+.08*((i*5)%3),i*1.7,.055,.022)}
 for(let i=0;i<13;i++){const u=.30+.052*i,q=i%2?1:-1,b=line(u);wave(add(add(b,up,-.03+.05*((i*3)%3-1)),V(0,0,q*.07)),nz(V(-1,-.16+.11*((i*5)%4),q*.10)),.46+.16*((i*7)%4)/3,i*1.3+2,.10,.036-.0012*i)}
 const arm=(s_,W0,pole,curl)=>{const sh=add(add(C,V(0,0,s_*.14)),up,.03),[el,wr]=ik(sh,W0,.40,.42,pole);cap(add(C,up,.02),sh,.075,.052,.05);cap(sh,el,.046,.030,.03);cap(el,add(el,nz(sub(el,mul(add(sh,wr),.5))),.05),.022,.004,.016);cap(el,wr,.034,.020,.02);
  wave(add(sh,V(-.02,-.03,0)),V(-1,-.12,0),.42,s_+3,.09,.036);wave(mul(add(el,wr),.5),V(-1,-.20,0),.36,s_*2,.08,.026);
  const fd=nz(sub(wr,el)),side=nz(cross(fd,V(0,1,.2))),back=nz(cross(side,fd)),palm=add(wr,fd,.085);cap(wr,palm,.026,.036,.02);
  for(let i=0;i<5;i++){const u=i<4?(i-1.5)/1.5:-1.6,th=i===4,base=add(add(palm,side,u*.030),fd,th?-.05:0),d1=nz(add(add(fd,side,u*.55),back,.25)),kn=add(base,d1,th?.07:.105),d2=nz(add(add(fd,side,u*.25),back,-curl)),tp=add(kn,d2,th?.10:.165);cap(base,kn,.0155,.0130,.012);cap(kn,tp,.0135,.0015,.008)}};
 const b=.05*Math.sin(w),sh=C;
 if(kind===0){arm(1,add(sh,V(.62,-.42+b,.22)),V(.1,-1,.6),.9);arm(-1,add(sh,V(-.42,-.36-b,-.24)),V(-.2,1,-.8),.5)}
 else if(kind===1){arm(1,add(sh,V(.60,-.46+b,.26)),V(.0,-1,.8),.8);arm(-1,add(sh,V(.66,.26-b,-.20)),V(.0,1,-.8),.8)}
 else{arm(1,add(sh,V(-.30,.44+b,.34)),V(.6,.6,.8),.4);arm(-1,add(sh,V(-.36,-.42-b,-.30)),V(.6,-.6,-.8),.4)}
 return P};
window.grip=f=>{const P=[],cap=(a,b,ra,rb,k=.03,m=0)=>P.push([a,b,ra,rb,k,m]),T=Math.PI*2;
 const w=f<12?0:(f-12)/8*T,u=Math.min(1,f/11),open=f<12?(u<.35?.75+.25*E.o(u/.35):1-E.i((u-.35)/.65)):.035*(1+Math.sin(w));// it spreads, and shuts
 const y0=.0,bone=(a,b,r)=>{cap(a,b,r,r*.86,.014);cap(a,add(a,mul(sub(b,a),.02)),r*1.42,r*1.42,.012)};
 const palm=V(.03,y0-.07-.05*open,-.235),wr=add(palm,V(.02,-.20,-.02)),el=V(.13+.02*Math.sin(w),-1.02,-.20),end=V(-.02,-2.1,-.12);
 cap(palm,add(palm,V(.0,.07,.0)),.082,.070,.05);cap(add(palm,V(-.06,.02,.01)),add(palm,V(.07,.03,.02)),.055,.055,.05);cap(palm,wr,.062,.050,.05);
 cap(wr,add(wr,V(.012,-.012,0)),.062,.060,.03);// a wrist with two bones under the hide
 cap(add(wr,V(.030,0,.018)),add(el,V(.045,.05,.02)),.030,.044,.022);cap(add(wr,V(-.034,0,-.012)),add(el,V(-.040,.06,0)),.028,.040,.022);
 for(let i=0;i<5;i++){const q=(i+.6)/5.4,a=add(wr,mul(sub(el,wr),q)),o=T*(i*.37);cap(add(a,V(Math.cos(o)*.05,.06,Math.sin(o)*.035)),add(a,V(Math.cos(o+1.1)*.06,-.10,Math.sin(o+1.1)*.04)),.014,.010,.018)}// sinew
 cap(el,add(el,V(.10,.07,-.03)),.066,.012,.03);cap(el,end,.060,.092,.04);
 for(let i=0;i<4;i++){const a=add(wr,mul(sub(el,wr),.12+.24*i));cap(add(a,V(.050,0,0)),add(a,V(.125-.012*i,.085,-.02)),.019,.002,.014,1)}// thorns
 // fingers go round from one side, the thumb from the other
 for(let i=0;i<5;i++){const th=i===4,s=th?-1:1,h=th?.045:.135-.082*i,late=Math.min(1,Math.max(0,open*(1.15-.05*i)+.02*Math.sin(w+i))),A=th?[-128,-196,-262,-300]:[-62,2,62,112-7*Math.abs(i-1)],Z=[0,1,2,3].map(j=>{const a=A[j]/180*Math.PI,R=[.215,.285,.285,.225][j]*(1+late*[.05,.55,1.05,1.35][j]);return V(Math.cos(a)*R*(j?1:.7)+.01,y0+h+late*[.02,.13,.34,.62][j]*(th?.8:1)-(j===3?.03:0),Math.sin(a)*R*.86)});
  cap(add(palm,V(s*.03,.03+h*.2,.0)),Z[0],.040,.030,.03);
  for(let j=0;j<3;j++){const a=Z[j],b=Z[j+1],d=nz(sub(b,a));if(j<2){cap(a,b,.0265-.003*j,.0215-.003*j,.012);cap(a,add(a,mul(d,.01)),.036-.004*j,.034-.004*j,.012,j?1:0)}
   else{cap(a,add(a,mul(d,.02)),.030,.028,.010,1);cap(a,add(a,mul(sub(b,a),.45)),.021,.0215,.010);const m=add(a,mul(sub(b,a),.42));cap(m,b,.0245,.0012,.004,1);cap(m,add(m,mul(sub(b,a),.10)),.0275,.0275,.006,1)}}}// each claw is the nib of a pen
 return P};
const cv=document.createElement('canvas'),gl=cv.getContext('webgl2',{alpha:true,premultipliedAlpha:false,preserveDrawingBuffer:true});
const fs_=`#version 300 es
precision highp float;out vec4 o;uniform vec4 view;uniform vec2 res;uniform vec4 A[190];uniform vec4 B[190];uniform vec2 K[190];uniform int n;
const float yw=.46,pt=.20;
mat3 M=mat3(cos(yw),0.,sin(yw), 0.,1.,0., -sin(yw),0.,cos(yw));
float cone(vec3 p,vec3 a,vec3 b,float r1,float r2){vec3 ba=b-a,pa=p-a;float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-6),0.,1.);return length(pa-ba*h)-mix(r1,r2,h);}
float eye;uniform float lay;uniform vec3 hp,hf,hu;uniform float gape;
float box(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float teeth(vec3 q,float y,float h){float a=atan(q.z,q.x-.035);float r=length(vec2(q.x-.035,q.z*1.02));float slot=abs(fract(a*4.4+.5)-.5)/4.4*r;return max(max(abs(r-.058)-.008,abs(q.y-y)-h),max(.0022-slot,-(q.x-.035)));}
float skull(vec3 p){vec3 d=p-hp;float s=1.36;vec3 q=vec3(dot(d,hf),dot(d,hu),dot(d,cross(hf,hu)))/s;if(length(q)>.42)return (length(q)-.34)*s;q.z=abs(q.z);
 vec3 e=(q-vec3(-.022,.050,0.))/vec3(.118,.106,.088);float c=(length(e)-1.)*.088;
 c=smin(c,box(q-vec3(.050,-.040,0.),vec3(.046,.062,.046),.03),.05);// the face
 c=smin(c,length((q-vec3(.054,-.018,.064))*vec3(.7,1.1,1.))-.022,.03);// cheekbones
 c=smin(c,length((q-vec3(.092,.045,.034))*vec3(1.,1.6,.6))-.018,.022);// the brow
 c=smax(c,-(length((q-vec3(.112,.008,.037))*vec3(.8,1.,.95))-.030),.012);// eyes
 c=smax(c,-(length((q-vec3(.108,-.042,0.))*vec3(.9,.75,1.5))-.018),.008);// nose
 c=smax(c,-(length((q-vec3(.035,-.075,.075))*vec3(.8,.8,1.))-.030),.02);// hollow cheeks
 c=min(c,teeth(q,-.108,.014));
 float a=.35+gape*4.;vec3 j=q-vec3(-.030,-.055,0.);j.xy=mat2(cos(a),sin(a),-sin(a),cos(a))*j.xy;j+=vec3(-.030,-.055,0.);// the jaw swings
 float w=box(j-vec3(.048,-.142,0.),vec3(.056,.017,.047),.014);w=max(w,-box(j-vec3(.030,-.130,0.),vec3(.052,.030,.033),.014));
 w=smin(w,cone(j,vec3(-.030,-.060,.056),vec3(-.004,-.140,.046),.014,.017),.02);w=min(w,teeth(j,-.118,.012));
 c=min(c,w);eye=min(eye,(length(q-vec3(.092,.006,.036))-.0145)*s);return c*s*.8;}
float map(vec3 p){float d=9.;eye=9.;for(int i=0;i<n;i++){float c=cone(p,A[i].xyz,B[i].xyz,A[i].w,B[i].w);if(K[i].y>.5){eye=${GRIP?'smin(eye,c,.006)':'min(eye,c)'};continue;}float k=K[i].x,h=max(k-abs(d-c),0.)/k;d=min(d,c)-h*h*k*.25;}
 ${FLY?'d=smin(d,skull(p),.012);':''}return d;}
float both(vec3 p){float d=map(p);return ${GRIP?'min(d,eye)':'d'};}
void main(){vec2 q=vec2(mix(view.x,view.y,gl_FragCoord.x/res.x),mix(view.z,view.w,gl_FragCoord.y/res.y));
 // x runs to the right and a little towards us
 vec3 f=vec3(sin(yw)*-1.*cos(pt),-sin(pt),-cos(yw)*cos(pt));vec3 r=vec3(cos(yw),0.,-sin(yw)),u=cross(r,f);
 vec3 ro=r*q.x/1.+u*q.y/cos(pt)*1.-f*4.;ro.y+=0.;float t=1.5;vec3 p;float d=1.;bool hit=false;
 for(int i=0;i<${FLY?130:90};i++){p=ro+f*t;d=min(map(p),eye);if(d<.0012){hit=true;break;}t+=d*.9;if(t>7.)break;}
 float g=(ro.y-0.)/-f.y; // where the ground is met
 if(!hit||(t>g&&${FLY||GRIP?0:1}==1)){o=vec4(0);return;}
 if(lay*(p.z-.0)<0.)${'{o=vec4(0);return;}'}
 bool ey=${GRIP?'eye<map(p)':'eye<.003'};vec2 e=vec2(.0018,0);vec3 nn=normalize(vec3(both(p+e.xyy)-both(p-e.xyy),both(p+e.yxy)-both(p-e.yxy),both(p+e.yyx)-both(p-e.yyx)));
 float ao=1.;for(int i=1;i<5;i++){float s=.035*float(i);ao-=max(0.,s-map(p+nn*s))*2.2/float(i);}ao=clamp(ao,0.,1.);
 vec3 L=normalize(vec3(.75,.62,.25));float rim=pow(1.-max(dot(nn,-f),0.),2.2),l=max(dot(nn,L),0.);
 o=vec4(clamp(${GRIP?'(dot(nn,normalize(vec3(.35,.70,.62)))*.5+.5)*(.35+.65*ao)':'(l*l*.45+rim*(.25+.75*l))*ao'},0.,1.),ey?1.:0.,${FLY?'clamp((p.x+1.5)/1.5,0.,1.)':'clamp(p.y,0.,1.)'},1.);}`;
const sh=(t,s)=>{const x=gl.createShader(t);gl.shaderSource(x,s);gl.compileShader(x);if(!gl.getShaderParameter(x,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(x));return x};
const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,`#version 300 es
void main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.-1.,0,1);}`));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,fs_));gl.linkProgram(pr);if(!gl.getProgramParameter(pr,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(pr));gl.useProgram(pr);const U=n=>gl.getUniformLocation(pr,n);
window.shot=(f,kind,px,view)=>{const W=Math.round((view[1]-view[0])*px),H=Math.round((view[3]-view[2])*px),Q=2;cv.width=W*Q;cv.height=H*Q;gl.viewport(0,0,W*Q,H*Q);const P=(GRIP?window.grip:FLY?window.wraith:window.body)(f,kind);gl.uniform1f(U('lay'),GRIP?kind?1:-1:0);const a=[],b=[],k=[];for(const p of P){a.push(...p[0],p[2]);b.push(...p[1],p[3]);k.push(p[4],p[5])}gl.uniform4fv(U('A'),a);gl.uniform4fv(U('B'),b);gl.uniform2fv(U('K'),k);gl.uniform1i(U('n'),P.length);if(P.head){gl.uniform3f(U('hp'),...P.head[0]);gl.uniform3f(U('hf'),...P.head[1]);gl.uniform3f(U('hu'),...P.head[2]);gl.uniform1f(U('gape'),P.head[3]);P.push([add(P.head[0],V(.2,-.36,0)),add(P.head[0],V(-.1,.2,0)),.1,.1,0,0])}gl.uniform4f(U('view'),...view);gl.uniform2f(U('res'),W*Q,H*Q);// only where the body is
 let X0=9,X1=-9,Y0=9,Y1=-9;for(const q of P)for(const[e,z]of[[q[0],q[2]],[q[1],q[3]]]){const x=e[0]*Math.cos(.46)-e[2]*Math.sin(.46),y=(e[1]*Math.cos(.20)-(e[0]*Math.sin(.46)+e[2]*Math.cos(.46))*Math.sin(.20))*Math.cos(.20),m=z+.05;X0=Math.min(X0,x-m);X1=Math.max(X1,x+m);Y0=Math.min(Y0,y-m);Y1=Math.max(Y1,y+m)}
 const sx=x=>Math.max(0,Math.min(W*Q,Math.floor((x-view[0])*px*Q))),sy=y=>Math.max(0,Math.min(H*Q,Math.floor((y-view[2])*px*Q)));gl.disable(gl.SCISSOR_TEST);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.enable(gl.SCISSOR_TEST);gl.scissor(sx(X0),sy(Y0),Math.max(0,sx(X1)-sx(X0)),Math.max(0,sy(Y1)-sy(Y0)));gl.drawArrays(gl.TRIANGLES,0,3);const c=document.createElement('canvas');c.width=W;c.height=H;const g=c.getContext('2d',{willReadFrequently:true});g.imageSmoothingQuality='high';g.drawImage(cv,0,0,W,H);return c};
};
const start=()=>chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});// a browser for every worker: each draws on one processor
const L=process.env.LOOK,list=L?(process.env.F||(GRIP?'0,4,7,9,11,15':FLY?'0,3,6,9':'4,9,12,16,20,24,28,31,35,38,42,46,50,53,56,60')).split(',').flatMap(x=>(GRIP?[0,1]:FLY?[0,1,2]:[+(process.env.K||0)]).map(k=>[+x,k])):[...Array(N*KIND)].map((_,i)=>[i%N,Math.floor(i/N)]);
const jobs=list.map((x,i)=>[...x,i]),out=[];
await Promise.all([0,1,2,3].map(async()=>{const b=await start(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body>');await p.evaluate(`(${page_})([${FLY},${GRIP}])`);let j;while(j=jobs.shift())out[j[2]]=await p.evaluate(([f,k,px,v])=>{const c=window.shot(f,k,px,v),W=c.width,H=c.height,d=c.getContext('2d').getImageData(0,0,W,H).data;let x0=W,y0=H,x1=-1,y1=-1;for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(d[(y*W+x)*4+3]>8){x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y)}return{u:c.toDataURL(),W,H,x0,y0,x1,y1}},[j[0],j[1],PX,VIEW]);await b.close()}));
const b=await start();
const p=await b.newPage();await p.setContent('<body>');
if(L){const u=await p.evaluate(async out=>{const n=6,W=out[0].W,H=out[0].H,c=document.createElement('canvas');c.width=n*W;c.height=Math.ceil(out.length/n)*H;const g=c.getContext('2d');g.fillStyle='#8a5030';g.fillRect(0,0,c.width,c.height);for(let i=0;i<out.length;i++){const m=new Image;m.src=out[i].u;await m.decode();const t=document.createElement('canvas');t.width=W;t.height=H;const q=t.getContext('2d');q.drawImage(m,0,0);const d=q.getImageData(0,0,W,H);for(let k=0;k<d.data.length;k+=4){const l=d.data[k]/255,e=d.data[k+1];d.data[k]=8+l*170+e;d.data[k+1]=5+l*70+e*.7;d.data[k+2]=10+l*20+e*.2}q.putImageData(d,0,0);g.drawImage(t,i%n*W,Math.floor(i/n)*H)}return c.toDataURL()},out);fs.writeFileSync(L,Buffer.from(u.split(',')[1],'base64'))}
else{const r=await p.evaluate(async([out,ox,oy])=>{const im=await Promise.all(out.map(async o=>{const m=new Image;m.src=o.u;await m.decode();return m}));const S=out.map(o=>o.x1<0?[0,0,4,4]:[Math.max(0,o.x0-2),Math.max(0,o.y0-2),o.x1-o.x0+5,o.y1-o.y0+5]),ord=S.map((_,i)=>i).sort((a,b)=>S[b][3]-S[a][3]),MW=3072,P=[];let x=0,y=0,rh=0;for(const i of ord){const[,,w,h]=S[i];if(x+w>MW){x=0;y+=rh+4;rh=0}P[i]=[x,y];x+=w+4;rh=Math.max(rh,h)}const c=document.createElement('canvas');c.width=MW;c.height=Math.ceil((y+rh)/4)*4;const g=c.getContext('2d');S.forEach(([a,b,w,h],i)=>g.drawImage(im[i],a,b,w,h,...P[i],w,h));return{u:c.toDataURL('image/webp',ox<200?1:.95),h:c.height,fr:S.map(([a,b,w,h],i)=>[...P[i],w,h,Math.round(a-ox),Math.round(b-oy)])}},[out,-VIEW[0]*PX,VIEW[3]*PX]);
fs.writeFileSync(R+`/assets/fx/${WHO}.webp`,Buffer.from(r.u.split(',')[1],'base64'));fs.writeFileSync(R+`/data/${WHO}.json`,JSON.stringify({n:N,kinds:KIND,ppm:PX,fr:r.fr}));console.log(WHO,3072,r.h)}
await b.close();
