// The war banners of Bankoku. They stand in the ground by themselves and are drawn as pictures.
export function standard(G0,H,k){const{T,V,put,glow,taper,loft,leaf,shade,metalM,mem,cv2,ctex}=H,G=new T.Group(),S=Math.sin,PI=Math.PI,TAU=PI*2,gold=metalM(k.gold),gold2=metalM(shade(k.gold,.08)),lac=metalM('#3a0f12'),kind=k.kind;G.userData.only='banner';G0.add(G);
 const top=3.5,bar=3.12,W=kind===1?1.02:.80,L=kind===1?2.18:1.75;
 put(G,taper([V(0,-.2,0),V(.01,1,0),V(0,2.2,0),V(0,top,0)],()=>.030,30,10),lac,.0036);
 for(const y of[.55,1.05,1.55,2.05,2.55])for(const e of[-.03,.03])put(G,taper([V(0,y+e-.012,0),V(0,y+e+.012,0)],()=>.043,3,12),gold,.0018);
 for(let i=0;i<26;i++){const y=1.12+i*.015,a=i*.9;put(G,taper([V(S(a)*.034,y,Math.cos(a)*.034),V(S(a+.9)*.036,y+.02,Math.cos(a+.9)*.036)],()=>.007,3,5),shade('#8c1a1c',.05),.0008)}
 // finial: a crescent blade between two horns over a tuft of red hair
 put(G,taper([V(0,top-.10,0),V(0,top,0),V(0,top+.07,0)],u=>.035+.040*S(u*PI),12,12),gold2,.0026);
 put(G,leaf(V(0,top+.05,0),V(0,1,0),.52,.085,V(0,0,1),{keel:.6}),metalM('#77737c'),.0030);
 for(const s of[1,-1]){put(G,taper([V(0,top+.06,0),V(s*.16,top+.05,0),V(s*.25,top+.16,0),V(s*.24,top+.36,0)],u=>.036*Math.pow(1-u,.65)+.002,18,8),gold,.0026)}
 for(let i=0;i<16;i++){const a=i/16*TAU;put(G,taper([V(0,top-.08,0),V(S(a)*.07-.03,top-.15,Math.cos(a)*.07),V(S(a)*.09-.13,top-.40-.05*S(i*2.7),Math.cos(a)*.08)],u=>.017*(1-.8*u),8,5),i%2?'#8c1518':'#b0231c',.0012)}
 // crossbar
 put(G,taper([V(-W-.10,bar+.02,.04),V(-W*.5,bar,.05),V(.22,bar,.04)],()=>.021,16,8),lac,.0028);for(const x of[-W-.10,.22])put(G,taper([V(x,bar,.04),V(x+Math.sign(x)*.05,bar+.01,.04),V(x+Math.sign(x)*.13,bar+.06,.04)],u=>.032*Math.pow(1-u,.6)+.002,10,8),gold2,.0022);
 // the cloth
 const tx=mem('wbn'+kind+k.red+k.gold,()=>{const w=640,h=Math.round(w*L/W),[q,g]=cv2(w,h),f=g.createLinearGradient(0,0,w*.3,h);f.addColorStop(0,shade(k.red,.02));f.addColorStop(.55,k.red);f.addColorStop(1,'#1c0608');g.fillStyle=f;g.fillRect(0,0,w,h);
  g.globalAlpha=.16;for(let i=0;i<900;i++){g.fillStyle=i%2?'#000':'#e06038';g.fillRect((S(i*91.7)*.5+.5)*w,(S(i*47.3)*.5+.5)*h,1.5,10+30*(S(i*13.1)*.5+.5))}g.globalAlpha=1;
  const gl=g.createLinearGradient(0,0,w,h);gl.addColorStop(0,'#f0cf86');gl.addColorStop(.5,k.gold);gl.addColorStop(1,'#7c5220');g.strokeStyle=gl;g.fillStyle=gl;g.lineJoin='round';g.lineCap='round';
  g.lineWidth=13;g.strokeRect(24,16,w-48,h);g.lineWidth=4;g.strokeRect(46,38,w-92,h);
  // flame border inside
  g.lineWidth=5;for(let y=80;y<h;y+=62)for(const s of[1,-1]){const x=s>0?50:w-50;g.beginPath();g.moveTo(x,y);g.quadraticCurveTo(x+s*40,y-4,x+s*30,y-40);g.quadraticCurveTo(x+s*22,y-18,x,y-26);g.stroke()}
  const cx=w/2,cy=kind===1?h*.36:h*.30,R=w*.235;
  const brush=(pts,r)=>{const c=new T.CatmullRomCurve3(pts.map(p=>V(p[0],p[1],0)));for(let i=0;i<=160;i++){const u=i/160,p=c.getPoint(u),z=r*(.35+.65*Math.pow(S(Math.min(1,.15+u*.85)*PI),.6))*(1+.08*S(i*1.7));g.beginPath();g.arc(p.x,p.y,z,0,TAU);g.fill()}};
  // the horned sun of his crown
  g.lineWidth=26;g.beginPath();g.arc(cx,cy,R,0,TAU);g.stroke();g.lineWidth=6;g.beginPath();g.arc(cx,cy,R*.74,0,TAU);g.stroke();
  for(const s of[1,-1]){brush([[cx+s*R*.55,cy-R*.85],[cx+s*R*1.25,cy-R*1.05],[cx+s*R*1.42,cy-R*1.75],[cx+s*R*.95,cy-R*2.1]].map(p=>[p[0],p[1]]),19);brush([[cx+s*R*.98,cy+R*.3],[cx+s*R*1.42,cy+R*.75],[cx+s*R*1.2,cy+R*1.5]],14)}
  g.beginPath();g.moveTo(cx-R*.62,cy);g.quadraticCurveTo(cx,cy-R*.62,cx+R*.62,cy);g.quadraticCurveTo(cx,cy+R*.62,cx-R*.62,cy);g.fill();g.fillStyle='#1c0608';g.beginPath();g.ellipse(cx,cy,R*.09,R*.33,0,0,TAU);g.fill();g.fillStyle=gl;
  brush([[cx,cy+R*1.15],[cx+8,cy+R*1.9],[cx-4,cy+R*2.7]],20);for(const s of[1,-1])brush([[cx+s*8,cy+R*1.75],[cx+s*R*.55,cy+R*1.62],[cx+s*R*.85,cy+R*1.95]],13);
  // torn hem, arrow holes, scorched rims
  const cut=(fn)=>{g.globalCompositeOperation='destination-out';fn();g.globalCompositeOperation='source-over'};
  const hem=[];for(let i=0;i<=46;i++){const u=i/46;hem.push([u*w,h*(kind===1?.95-.13*Math.abs(S(u*7.3+.4))-.05*(i%2)-(i>10&&i<14?.18:0)-(i>31&&i<34?.13:0):.98-.42*Math.pow(1-Math.abs(u*2-1),1.1)-.045*(i%2))])}
  g.lineWidth=34;g.strokeStyle='rgba(10,3,4,.75)';g.beginPath();hem.forEach((p,i)=>i?g.lineTo(...p):g.moveTo(...p));g.stroke();g.lineWidth=9;g.strokeStyle='#e0561c';g.stroke();
  cut(()=>{g.beginPath();g.moveTo(-9,h+9);hem.forEach(p=>g.lineTo(...p));g.lineTo(w+9,h+9);g.fill()});
  for(const[x,y,r]of[[.22,.62,20],[.80,.52,15],[.70,.80,24],[.14,.30,11]]){const e=[...Array(9)].map((_,i)=>{const a=i/9*TAU;return[x*w+S(a)*r*(1+.5*S(i*3)),y*h+Math.cos(a)*r*1.6*(1+.4*S(i*5))]});g.lineWidth=7;g.strokeStyle='#b03a14';g.beginPath();e.forEach((p,i)=>i?g.lineTo(...p):g.moveTo(...p));g.closePath();g.stroke();cut(()=>g.fill())}
  const z=ctex(q);z.anisotropy=8;return z});
 const N=26,M=40,ps=[],uv=[],ix=[];for(let j=0;j<=M;j++)for(let i=0;i<=N;i++){const u=i/N,v=j/M,b=Math.pow(v,1.2),x=.12-(W+.12)*u-b*.34-.05*b*S(u*5+v*3),y=bar-.03-v*L*(1-.05*b)+.05*b*S(u*6.5-v*4),z=.05+(.02+.16*b)*S(u*7.5+v*5.2)+.10*b;ps.push(x,y,z);uv.push(1-u,1-v);if(i<N&&j<M){const a=j*(N+1)+i;ix.push(a,a+1,a+N+1,a+1,a+N+2,a+N+1)}}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(ps,3));g.setAttribute('uv',new T.Float32BufferAttribute(uv,2));g.setIndex(ix);g.computeVertexNormals();G.add(new T.Mesh(g,new T.MeshLambertMaterial({map:tx,side:2,alphaTest:.5,emissive:'#ffffff',emissiveMap:tx,emissiveIntensity:.42})));
 for(let i=0;i<7;i++){const x=.08-(W+.02)*i/6;put(G,taper([V(x,bar+.03,.04),V(x,bar-.05,.07)],()=>.017,3,6),gold,.0014)}
 for(const x of[-W-.05,.17])put(G,taper([V(x,bar,.05),V(x-.05,bar-.30,.08),V(x-.17,bar-.66,.10)],u=>.012+.022*Math.max(0,u-.55),14,6),'#8c1518',.0014);
 return G}
