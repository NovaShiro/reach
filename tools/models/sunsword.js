// Asahiko's sword, First Light. A royal blade with a waist and a broad shoulder; down its middle runs red enamel under gold carving,
// and low in the steel an open slit where five small suns climb, dawn to noon. Two wings of gold hold the root of it.
// The faces are painted flat in the blade's own x,y and laid over real bevels, so every line stays sharp.
export function sunsword(g,k,A){const{T,V,put,glow,mem,taper,loft,leaf,cv2,ctex,metalM,mix,GL,gold,goldM,goldL,goldD,goldE,stone,curl,thorn,beads,tassel,lathe,lac,blade,bind,torus}=A,PI=Math.PI,TAU=PI*2,S=Math.sin,C=Math.cos;
 const F=k.tier||1,Rd=k.red||'#7e1420',ST=k.steel||'#a09cab',y0=.175,Lb=(k.len||1.2)-.02,n=96,key=['sun',Rd,gold,GL,ST,Lb].join();
 // ---- outline: half the width of the blade at t. Long sweeps only: root, waist, shoulder, point.
 const WK=[[0,.044],[.07,.0475],[.20,.0455],[.38,.0425],[.56,.0500],[.70,.0580],[.79,.0570],[.88,.0420],[.95,.0215],[1,.0006]],wc=new T.CatmullRomCurve3(WK.map(e=>V(e[0],e[1],0)),false,'centripetal').getPoints(600);
 const hw=t=>{let a=0,b=600;while(b-a>1){const m=(a+b)>>1;if(wc[m].x<=t)a=m;else b=m}const p=wc[a],q=wc[b];return Math.max(.0006,p.y+(q.y-p.y)*Math.min(1,Math.max(0,(t-p.x)/Math.max(1e-6,q.x-p.x))))};
 const s0=.085,s1=.40,slit=t=>t<=s0||t>=s1?0:.0165*Math.pow(S((t-s0)/(s1-s0)*PI),.55),yy=t=>y0+t*Lb,U1=.40,U2=.60;
 // u: 0 the middle (or the lip of the slit) .. 1 the edge
 const X=(t,u)=>{const w=hw(t),a=slit(t);return a+(w-a)*u};
 // ---- the painting (one half, mirrored by the uv)
 const SC=1900,YT=y0+Lb+.02,CW=512,CH=2560,art=mem('ssart'+key,()=>{const[q,h]=cv2(CW,CH);h.lineCap=h.lineJoin='round';const px=(x,y)=>[CW/2+x*SC,(YT-y)*SC],N=200,T0=[...Array(N+1)].map((_,i)=>i/N);
  const go=p=>{h.beginPath();p.forEach((e,i)=>i?h.lineTo(...e):h.moveTo(...e))},ln=(u,w,c)=>{for(const e of[1,-1]){go(T0.map(t=>px(e*X(t,typeof u==='function'?u(t):u),yy(t))));h.strokeStyle=c;h.lineWidth=w;h.stroke()}};
  const zone=(a,b)=>{h.beginPath();for(const e of[1,-1]){const p=[...T0.map(t=>px(e*X(t,a),yy(t))),...[...T0].reverse().map(t=>px(e*X(t,b),yy(t)))];p.forEach((v,i)=>i?h.lineTo(...v):h.moveTo(...v));h.closePath()}};
  h.fillStyle=ST;h.fillRect(0,0,CW,CH);
  // the ground edge: folded grain, then a temper line of licking flames, then the bright edge itself
  h.save();zone(U2-.02,1.03);h.clip();ln(.70,60,mix(ST,'#14101c',.45));for(let j=0;j<14;j++)ln(t=>U2+(1-U2)*(j/14)+.018*S(t*40+j*1.9),2,j%2?'rgba(20,16,30,.24)':'rgba(255,255,255,.16)');
  // the temper line rolls like low flames: slow rise, quick fall
  const wave=t=>{const p=t*15%1,q=p<.72?S(p/.72*PI/2):C((p-.72)/.28*PI/2);return .865-.115*q*Math.min(1,(1-t)*5)+.012*S(t*70)};
  for(const[o,c]of[[-.035,'rgba(190,186,202,.45)'],[-.015,'rgba(208,204,216,.60)'],[0,'#d6d3dc']]){h.beginPath();for(const e of[1,-1]){const M2=600,p=[...Array(M2+1)].map((_,i)=>{const t=i/M2;return px(e*X(t,wave(t)+o),yy(t))}),q=[...T0].reverse().map(t=>px(e*X(t,1.05),yy(t)));[...p,...q].forEach((v,i)=>i?h.lineTo(...v):h.moveTo(...v));h.closePath()}h.fillStyle=c;h.fill()}
  ln(.955,10,'#eceaf0');ln(1,8,'#ffffff');h.restore();
  // between edge and enamel: black steel with gold rays leaning up the blade
  h.save();zone(U1,U2);h.fillStyle=mix(ST,'#0c0914',.80);h.fill();h.clip();for(const e of[1,-1])for(let i=0;i<64;i++){const t=.005+i*.0154;const P=(a,u)=>px(e*X(Math.min(.999,t+a),u),yy(Math.min(.999,t+a)));go([P(0,U1),P(.017,U2-.02)]);h.strokeStyle='rgba(0,0,0,.8)';h.lineWidth=i%2?7:10;h.stroke();go([P(0,U1),P(.017,U2-.02)]);h.strokeStyle=mix(gold,i%2?'#4a1c0c':'#ffe8b0',i%2?.40:.18);h.lineWidth=i%2?2.6:5;h.stroke()}h.restore();
  // the enamel: deep at the root, embers towards the point, feather scales showing through
  h.save();go([...T0.map(t=>px(X(t,U1),yy(t))),...[...T0].reverse().map(t=>px(-X(t,U1),yy(t)))]);h.closePath();h.clip();const f=h.createLinearGradient(0,CH,0,0);f.addColorStop(0,mix(Rd,'#060206',.62));f.addColorStop(.45,mix(Rd,'#060206',.25));f.addColorStop(.8,Rd);f.addColorStop(1,mix(Rd,'#ff6a30',.22));h.fillStyle=f;h.fillRect(0,0,CW,CH);
  for(let j=0;j<150;j++)for(let i=-6;i<7;i++){const x=CW/2+(i+(j%2)*.5)*17,y=CH-j*17;h.beginPath();h.moveTo(x-8,y+6);h.quadraticCurveTo(x-7,y-8,x,y-13);h.quadraticCurveTo(x+7,y-8,x+8,y+6);h.strokeStyle='rgba(8,0,4,.45)';h.lineWidth=2.6;h.stroke();h.beginPath();h.moveTo(x-5,y-5);h.lineTo(x,y-11);h.strokeStyle='rgba(255,150,100,.20)';h.lineWidth=2;h.stroke()}
  // gold in relief: a flame vine that climbs from the slit to the point
  const rel=(p,w,c)=>{h.save();h.translate(2.5,4);go(p);h.strokeStyle='rgba(8,0,6,.85)';h.lineWidth=w+7;h.stroke();h.restore();go(p);h.strokeStyle=mix(c,'#1c0808',.5);h.lineWidth=w+2.6;h.stroke();go(p);h.strokeStyle=c;h.lineWidth=w;h.stroke();h.save();h.translate(-w*.15,-w*.2);go(p);h.strokeStyle=mix(c,'#fff6dc',.6);h.lineWidth=w*.32;h.stroke();h.restore()},g1=mix(gold,'#ffe2a0',.42);
  const a0=.425,a1=.93,vx=t=>.30*S((t-a0)*TAU*8.5)*hw(t)*U1*1.5;rel([...Array(161)].map((_,i)=>{const t=a0+(a1-a0)*i/160;return px(vx(t),yy(t))}),6.4,g1);
  for(let i=0;i<17;i++){const t=a0+.016+i*.0294,d=i%2?1:-1,r=hw(t)*U1*.44,cx=-d*r*.75,c=px(cx,yy(t));rel([...Array(30)].map((_,j)=>{const b=j/29,a=(d>0?0:PI)-d*b*5.2,R=r*SC*(1-b*.80);return[c[0]+C(a)*R,c[1]+S(a)*R]}),4.4,g1);rel([[c[0]-d*r*SC*.2,c[1]-r*SC*.8],[c[0]-d*r*SC*.75,c[1]-r*SC*1.3],[c[0]-d*r*SC*.55,c[1]-r*SC*2.1]],3.8,mix(gold,'#8a3a18',.2))}
  h.restore();
  ln(U1,13,'rgba(8,0,6,.9)');ln(U2,9,'rgba(8,0,6,.9)');const tx=ctex(q);tx.anisotropy=16;return tx});
 const cap=mem('sscap',()=>{const[q,h]=cv2(256,256),f=h.createLinearGradient(50,0,190,256);for(const[t,c]of[[0,'#ffffff'],[.22,'#f4f2f6'],[.30,'#d2ced8'],[.56,'#aaa4b4'],[.62,'#7c7488'],[1,'#544c60']])f.addColorStop(t,c);h.fillStyle=f;h.fillRect(0,0,256,256);h.fillStyle='#ffffff';h.beginPath();h.ellipse(92,64,44,14,-.6,0,7);h.fill();return ctex(q)}),skin=mem('sssk'+key,()=>new T.MeshMatcapMaterial({matcap:cap,map:art,side:2})),bright=mem('ssbr'+key,()=>new T.MeshBasicMaterial({map:art,side:2}));
 const uv=G=>{const p=G.attributes.position,a=new Float32Array(p.count*2);for(let i=0;i<p.count;i++){a[i*2]=.5+p.getX(i)*SC/CW;a[i*2+1]=1-(YT-p.getY(i))*SC/CH}G.setAttribute('uv',new T.BufferAttribute(a,2));return G};
 const I=[...Array(n+1).keys()],hz=t=>Math.min(1,hw(t)/.034),prof=[[0,.0125],[U1-.03,.0135],[U1,.0185],[U2,.0165],[1,0]],pt=(e,z,t,u,d)=>V(e*X(t,u),yy(t),z*d*hz(t));
 for(const e of[1,-1]){put(g,loft(I.map(i=>{const t=i/n;return[...prof.map(([u,d])=>pt(e,1,t,u,d)),...prof.slice(0,-1).reverse().map(([u,d])=>pt(e,-1,t,u,d))]})),lac('#140c14'),.0030);
  for(const z of[1,-1]){for(let s=0;s<prof.length-1;s++)put(g,uv(loft(I.map(i=>{const t=i/n,a=pt(e,z,t,...prof[s]),b=pt(e,z,t,...prof[s+1]);a.z+=z*.0008;b.z+=z*.0008;return[a,a.clone().lerp(b,.5),b]}),false)),s===3?bright:skin,0);
   for(const[u,d,q,m,a,b]of[[U1,.0190,.0036,goldM,0,.985],[U2,.0170,.0021,goldL,0,.985]])put(g,taper([...Array(61)].map((_,i)=>pt(e,z,a+(b-a)*i/60,u,d)),t=>q*Math.min(1,.2+(1-t)*2.6),8,2),m,.0008);
   // the lip of the slit
   put(g,taper([...Array(41)].map((_,i)=>{const t=s0+(s1-s0)*i/40;return V(e*(slit(t)+.0005),yy(t),z*.0140)}),()=>.0030,7,2),goldL,.0008)}}
 // five suns climbing the slit, each larger and hotter than the last
 for(let i=0;i<5;i++){const t=s0+(s1-s0)*(.13+i*.185),q=.0056+.0009*i,y=yy(t);glow(g,new T.SphereGeometry(q,16,12).scale(1,1,.9).translate(0,y,0),i>2?mix(GL,'#fff0b0',.35):GL);glow(g,new T.SphereGeometry(q*.45,10,8).translate(-q*.2,y+q*.2,q*.62),'#fff6dc');put(g,new T.TorusGeometry(q*1.45,q*.20,8,24).translate(0,y,0),goldL,.0006);for(const e of[1,-1])put(g,taper([V(e*q*1.4,y,0),V(e*slit(t),y,0)],()=>.0016,5,1),goldD,.0004)}
 // the slit closes under a small noon sun set in the enamel
 for(const z of[1,-1]){const y=yy(s1)+.012;stone(0,y,z*.0165,.0100,z);for(let i=0;i<8;i++){const a=i/8*TAU+PI/8;put(g,leaf(V(C(a)*.0135,y+S(a)*.0135,z*.0170),V(C(a),S(a),0),i%2?.011:.015,.0034,V(0,0,z),{keel:.6,n:4}),goldL,.0006)}}
 // the point is sheathed in gold; barbs of flame leave the edge below the waist (and at the shoulder once he is reborn)
 for(const t of[.900,.912])put(g,taper([V(-hw(t)*1.06,yy(t)-.012,0),V(0,yy(t)+.010,.0165*hz(t)),V(hw(t)*1.06,yy(t)-.012,0),V(0,yy(t)+.010,-.0165*hz(t)),V(-hw(t)*1.06,yy(t)-.012,0)],()=>.0026,7,6),goldL,.0008);
 const barb=(t,s)=>{for(const e of[1,-1]){const x=e*hw(t),y=yy(t),L=p=>[x+e*p[0]*s,y+p[1]*s];blade([[.0,-.030],[.026,-.006],[.034,.030],[.024,.074]].map(L),[[-.010,.018],[.002,.026],[.010,.044],[.0235,.075]].map(L),.0095,{n:16,bv:.34,rd:.7,wr:.03,etch:0,inlay:0,body:goldD,edgeM:goldL,etchM:goldM,backM:goldD,w:.0022})}};
 barb(.055,1);if(F>1)barb(.50,.86);if(F>2)barb(.40,.62);
 // ---- guard: wings of gold, five feathers a side, red between them
 for(const e of[1,-1]){const L=[[.225,.30,.0245],[.200,.62,.0225],[.165,.93,.0205],[.128,1.20,.0175],[.092,1.42,.0145]];
  L.forEach(([l,a,w],i)=>{l*=F>1?1.10:1;const o=V(.030-.003*i,.118+.006*i,0),d=V(C(a),S(a),0),q=V(-S(a),C(a),0),P=(s,u)=>{const v=o.clone().addScaledVector(d,s*l).addScaledVector(q,u*w-l*.20*S(s*PI)*(1-.12*i)+l*.16*s*s);return[e*v.x,v.y,0]};
   const G=new T.Group(),sv=g.children.length;blade([P(0,-.55),P(.25,-.95),P(.55,-1.0),P(.82,-.55),P(1.02,.15)],[P(0,.55),P(.25,.80),P(.55,.72),P(.82,.50),P(1.02,.16)],.0105-.0010*i,{n:20,bv:.42,rd:.58,wr:.02,etch:0,iw:.0016,end:2,w:.0024,body:lac('#1a0c10'),edgeM:i%2?goldM:goldE,etchM:goldL,backM:lac(mix(Rd,'#10040a',.12))});
   for(const c of g.children.slice(sv))c.position.z+=(i%2?-.0042:.0042);
   for(const z of[1,-1])for(let j=1;j<6;j++){const s=.18+j*.125,a1=P(s,-.12),b1=P(s+.050,-.80);put(g,taper([V(a1[0],a1[1],z*.0112+(i%2?-.0042:.0042)),V(b1[0],b1[1],z*.0082+(i%2?-.0042:.0042))],t=>.0013*(1-t*.6),4,1),goldD,0)}});
  // a hooked quillon under the wing, and the scroll that carries it
  thorn([[e*.020,.098,0],[e*.075,.086,0],[e*.125,.092,0],[e*.158,.070,0],[e*.160,.036,0]],.0150,goldE);for(const z of[1,-1]){curl(e*.072,.104,z*.0165,.0175,-e,e>0?PI*.5:PI*.5,goldL,.0034);stone(e*.122,.090,z*.0135,.0066,z)}}
 // the sun itself, risen half out of the guard on both faces
 put(g,new T.CylinderGeometry(.043,.045,.046,36).rotateX(PI/2).translate(0,.128,0),lac(mix(Rd,'#0a040c',.45)),.0026);
 for(const z of[1,-1]){const Z=z*.0235;put(g,new T.TorusGeometry(.0425,.0052,10,40).translate(0,.128,Z),goldM,.0016);put(g,new T.TorusGeometry(.0270,.0024,8,32).translate(0,.128,Z+z*.002),goldL,.0006);
  for(let i=0;i<16;i++){const a=i/16*TAU+PI/2,b=i%2;put(g,leaf(V(C(a)*.0200,.128+S(a)*.0200,Z+z*.003),V(C(a),S(a),0),b?.0180:.0215,b?.0032:.0048,V(0,0,z),{keel:.7,n:5}),b?goldD:goldL,.0007)}
  for(let i=0;i<9;i++){const a=PI*(.14+.72*i/8),b=i%2,l=(b?.030:.050)*(1+.35*S((i/8)*PI))*(F>2?1.18:1);put(g,leaf(V(C(a)*.043,.128+S(a)*.043,Z-z*.0015),V(C(a),S(a),0),l,b?.0052:.0078,V(0,0,z),{keel:.7,n:6}),b?goldD:goldM,.0011)}
  stone(0,.128,Z+z*.0040,.0125,z)}
 // ---- hilt: collar, bound grip, a ring pommel holding the sun that has set
 lathe([[.016,.026],[.030,.018],[.024,.004],[.029,-.010],[.017,-.024]],.074,goldE);bind(-.185,.052,.0158);torus(-.066,.0175,.0030);
 lathe([[.016,.026],[.027,.016],[.021,.002],[.030,-.014],[.013,-.030]],-.206,goldE);beads(-.220,.0305,12,.0034);
 put(g,new T.TorusGeometry(.0335,.0072,12,40).translate(0,-.272,0),goldM,.0020);for(const z of[1,-1])put(g,new T.TorusGeometry(.0335,.0022,8,40).translate(0,-.272,z*.0068),goldL,.0004);
 glow(g,new T.SphereGeometry(.0145,18,14).translate(0,-.272,0),GL);glow(g,new T.SphereGeometry(.0060,10,8).translate(-.004,-.267,.0110),'#fff6dc');for(let i=0;i<8;i++){const a=i/8*TAU;put(g,leaf(V(C(a)*.0150,-.272+S(a)*.0150,0),V(C(a),S(a),0),.0135,.0036,V(0,0,1),{keel:.7,n:4}),goldL,.0006);if(i<5){const b=PI*(1.18+.64*i/4);put(g,leaf(V(C(b)*.039,-.272+S(b)*.039,0),V(C(b),S(b),0),i%2?.020:.032,.0062,V(0,0,1),{keel:.7,n:5}),goldM,.0010)}}
 tassel(.004,-.312,.30,.05,.012);if(F>1)tassel(-.004,-.312,.22,-.04,-.012);
 return[[0,.36],[0,y0+Lb]]}
