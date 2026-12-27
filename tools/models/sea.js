// Chapter 2: what the tide brought back. Each creature is built from the helpers of char2.js; a = {lunge, open, down, hurt}, t = idle turn.
export function sea(o,G,a,t,H){
 const{T,V,L,put,loft,ring,tube,leaf,scaleM,leafM,metalM,glowM,shade,discM,mem,cv2,ctex,toon}=H,C=o.col,lunge=a.lunge||0,open=a.open||0,down=a.down||0,hurt=a.hurt||0,PI=Math.PI,S=Math.sin,K=Math.cos;
 let sd=7;const r=()=>(sd=(sd*16807)%2147483647)/2147483647;
 // wet skin: dark back with clouded spots and small lights, pale belly at both edges of the picture (the seam runs along the belly)
 const skin=(c,belly,spot,ru=1,rv=3,bw=.17)=>mem(['sk',c,belly,spot,ru,rv,bw].join(),()=>{const[q,g]=cv2(512,512);let e=11;const R=()=>(e=(e*16807)%2147483647)/2147483647;const f=g.createLinearGradient(0,0,512,0);f.addColorStop(0,belly);f.addColorStop(bw,belly);f.addColorStop(bw+.05,shade(c,.13,spot));f.addColorStop(.5,c);f.addColorStop(.95-bw,shade(c,.13,spot));f.addColorStop(1-bw,belly);f.addColorStop(1,belly);g.fillStyle=f;g.fillRect(0,0,512,512);
  const at=(x,y,s,w,o)=>{for(const k of[-512,0,512]){g.fillStyle=o;g.beginPath();g.ellipse(x,y+k,s,s*w,R()*.6,0,7);g.fill()}};for(let i=0;i<34;i++){const x=(bw+.08+R()*(.84-bw*2))*512,y=R()*512,s=10+R()*26;at(x,y,s,1.3,shade(c,-.5));at(x-s*.12,y-s*.16,s*.66,1.3,shade(c,.05,spot))}for(let i=0;i<46;i++)at((bw+.05+R()*(.9-bw*2))*512,R()*512,2+R()*4,1,spot);
  g.strokeStyle=shade(belly,-.3);g.lineWidth=4;for(let i=0;i<16;i++){for(const x of[0,512-bw*512]){g.beginPath();g.moveTo(x,i*32+8);g.quadraticCurveTo(x+bw*256,i*32+18,x+bw*512,i*32+8);g.stroke()}}
  const m=toon('#ffffff');m.map=ctex(q,[ru,rv]);return m});
 const ball=(p,s,c,w=.004,seg=26)=>put(G,new T.SphereGeometry(1,seg,Math.round(seg*.7)).scale(...(Array.isArray(s)?s:[s,s,s])).translate(p.x,p.y,p.z),c,w);
 const aim=(geo,d,p)=>geo.applyQuaternion(new T.Quaternion().setFromUnitVectors(V(0,1,0),d.clone().normalize())).translate(p.x,p.y,p.z);
 // A body along a curve. back(u) says where its back points, so that scales, belly and fins sit right.
 const snake=(pts,rad,m,n=56,k=26,flat=1,w=.004,guide)=>{const c=new T.CatmullRomCurve3(pts,false,'centripetal'),R=[],F=[];let up=null;for(let i=0;i<=n;i++){const u=i/n,p=c.getPoint(u),d=c.getTangent(u);if(!up){up=Math.abs(d.y)>.8?V(0,0,-1):V(0,1,0)}if(guide)up=guide(u);const x=d.clone().cross(up).normalize();up=x.clone().cross(d).normalize();const q=rad(u);F.push({p,d,x,up:up.clone(),q});R.push(ring(p,x,up,q*flat,q,k))}if(m)put(G,loft(R),m,w);return F};
 const glowDots=(F,every,s,c,off)=>{for(let i=every;i<F.length-2;i+=every)for(const q of[-1,1]){const f=F[i],p=f.p.clone().addScaledVector(f.x,q*f.q*.93).addScaledVector(f.up,f.q*off);put(G,new T.SphereGeometry(f.q*s,10,8).translate(p.x,p.y,p.z),glowM(c),0)}};
 const barn=(p,d,s)=>{put(G,aim(new T.CylinderGeometry(s*.45,s,s*.9,9),d,p),'#b8b4a4',.0022);put(G,aim(new T.CylinderGeometry(s*.3,s*.3,s*.1,9),d,p.clone().addScaledVector(d.clone().normalize(),s*.46)),'#241c28',0)};
 const coral=(p,d,s,c,n)=>{const q=p.clone().addScaledVector(d,s);put(G,tube(p,q,s*.13*(n+1)*.55,s*.09*(n+1)*.5,9),c,.003);if(n<1){ball(q,s*.12,shade(c,.45),.002,10);return}const m=n>2?2:2+Math.floor(r()*2);for(let i=0;i<m;i++)coral(q,d.clone().add(V((r()-.5)*1.5,.12+r()*.5,(r()-.5)*1.3)).normalize(),s*(.6+r()*.24),c,n-1)};
 const mask=(p,yaw,s,gape,roll=0)=>{const g=new T.Group();const add=(geo,c,w)=>put(g,geo,c,w);add(new T.SphereGeometry(1,32,24).scale(.72,1,.42),'#f0eade',.004/s);for(const q of[-1,1]){add(new T.SphereGeometry(.17,16,10).scale(1.25,.42,.4).rotateZ(-q*.34).translate(q*.29,.12,.37),'#120a18',0);add(new T.SphereGeometry(.05,10,8).translate(q*.29,.1,.45),glowM(C.g),0);add(new T.SphereGeometry(.1,12,8).scale(1.4,.35,.3).rotateZ(q*.3).translate(q*.28,.42,.36),'#4c5c74',0);add(new T.SphereGeometry(.07,10,8).scale(1,1,.3).translate(q*.4,-.2,.36),'#c8708c',0);add(new T.BoxGeometry(.022,.34,.02).translate(q*.3,-.17,.42),C.g,0)}
  add(new T.SphereGeometry(.17,18,12).scale(.75,.3+gape*.95,.4).translate(0,-.48,.33),'#120a18',0);add(new T.TorusGeometry(.15,.028,8,24).scale(.8,.4+gape*1.05,.6).translate(0,-.48,.38),'#a83c54',0);add(new T.SphereGeometry(.09,10,8).scale(.8,1.3,.8).translate(0,-.08,.42),'#f0eade',0);
  g.scale.set(s,s,s);g.rotation.set(0,yaw,roll);g.position.copy(p);G.add(g)};

 if(o.kind==='eel'){
  // a glass eel: a coil on the ground, a raised neck, fins like panes
  const f=lunge*.5-hurt*.3,dn=down,q=S(t)*.05,pts=[];
  for(let i=0;i<=8;i++){const u=i/8,an=-2.2+u*7.2;pts.push(V(S(an)*(.62-.22*u),.1+u*.09,K(an)*(.5-.2*u)-.12))}
  pts.push(V(.05,.34*(1-dn*.5),-.38),V(-.06+q,.78*(1-dn*.72),-.42+f*.2),V(.05-q,1.2*(1-dn*.82),-.16+f*.7),V(.02,1.44*(1-dn*.86)+open*.05,.14+f*1.25));
  const F=snake(pts,u=>u<.6?.03+.155*Math.pow(u/.6,.65):.185-.05*Math.pow((u-.6)/.4,1.2),skin(C.a,C.b,C.g,1,7,.2),84,30,1,.004,u=>u<.55?V(0,1,0):V(0,Math.max(0,1-(u-.55)*7),-1).normalize());
  glowDots(F,4,.17,C.g,-.05);
  for(let i=10;i<F.length-3;i+=2){const f=F[i],h=(.10+.17*S(i/F.length*PI))*(i%4?1:.72)*(i>58?1.25:1);put(G,leaf(f.p.clone().addScaledVector(f.up,f.q*.8),f.up.clone().addScaledVector(f.d,-.75).normalize(),h,.05,f.x,{tx:'crystal'}),C.f,.0022)}
  const e=F[F.length-1],hd=V(0,-.10-down*.25+open*.05,1).normalize(),hp=e.p.clone().addScaledVector(hd,.05),up=V(0,1,0);
  // head: skull, snout, jaw
  put(G,loft([0,.12,.3,.5,.7,.86,1].map((u,i)=>ring(hp.clone().addScaledVector(hd,-.06+u*.44).add(V(0,.03-u*.03,0)),V(1,0,0),up,[.10,.155,.165,.135,.105,.075,.012][i],[.1,.125,.12,.09,.07,.05,.01][i],30)),true,3),skin(C.a,shade(C.a,.3),C.g,1,1,.05));
  const jw=open*.62+.1,jd=V(0,-S(jw),K(jw)),jp=hp.clone().add(V(0,-.085,.04));put(G,loft([0,.35,.7,1].map((u,i)=>ring(jp.clone().addScaledVector(jd,u*.34),V(1,0,0),up,[.11,.1,.07,.012][i],[.05,.045,.03,.01][i],24)),true,3),C.b);
  put(G,new T.SphereGeometry(.075,16,10).scale(1.1,.4+open*.9,2).translate(jp.x,jp.y+.028,jp.z+.12),'#3a0c2c',0);
  for(const s of[-1,1]){for(let i=0;i<5;i++){const z=.1+i*.052;put(G,new T.ConeGeometry(.012,.075-i*.006,6).rotateX(PI).translate(hp.x+s*(.1-i*.014),hp.y-.09,hp.z+z+.03),'#ffffff',.0015);const jq=jp.clone().addScaledVector(jd,.1+i*.05);put(G,new T.ConeGeometry(.01,.06,6).translate(jq.x+s*(.082-i*.011),jq.y+.05,jq.z),'#ffffff',.0015)}
   ball(hp.clone().add(V(s*.122,.05,.12)),[.034,.04,.044],'#0c1420',.002,14);put(G,new T.SphereGeometry(.024,12,10).translate(hp.x+s*.143,hp.y+.054,hp.z+.135),glowM(C.e),0);
   for(let i=0;i<6;i++){const an=-.6+i*.42;put(G,leaf(hp.clone().add(V(s*.11,S(an)*.07,-.03)),V(s*(.75+open*.2),S(an)*1.05,-.62+open*.35).normalize(),.36-.035*Math.abs(i-2.5)+open*.05,.062,V(0,0,1),{tx:'crystal',bend:-.08}),i%2?C.f:C.g,.0024)}
   // two long feelers
   const fp=hp.clone().add(V(s*.06,.0,.34));snake([fp,fp.clone().add(V(s*.14,.09,.12)),fp.clone().add(V(s*.28,-.05+q,.1)),fp.clone().add(V(s*.38,-.3-q,-.04))],u=>.014*(1-u*.8),C.f,14,8,1,.002)}
  put(G,leaf(F[2].p,F[0].p.clone().sub(F[2].p).normalize(),.34,.12,V(0,1,0),{tx:'crystal'}),C.f,.0024)}

 if(o.kind==='shell'){
  // a hermit crab wearing a shrine's worth of shell
  const b=S(t)*.018,dn=down*.3,f=lunge*.3-hurt*.2,by=.44+b-dn;
  // the shell: five whorls, each with a shoulder of spikes, a ridge winding up to the tip
  const Sh=new T.Group(),prof=[[0,-.62]],W5=[[.52,.0],[.40,.42],[.285,.74],[.185,.98],[.1,1.15]];for(const[q,y]of W5){prof.push([q*.86,y-.34*q/.52],[q*1.12,y-.10*q/.52],[q*1.16,y+.06*q/.52],[q*.93,y+.2*q/.52])}prof.push([.03,1.27],[0,1.32]);
  put(Sh,loft(prof.map(([q,y])=>ring(V(0,y,0),V(1,0,0),V(0,0,1),Math.max(q,.004),Math.max(q,.004),64,z=>1+.018*S(z*22))),true,4),skin(C.a,C.a,C.t,3,3,.01),.006);
  for(const[q,y]of W5){put(Sh,new T.TorusGeometry(q*1.165,.018*(q+.3),8,64).rotateX(PI/2).translate(0,y+.03,0),C.t,.002);put(Sh,new T.TorusGeometry(q*.9,.014*(q+.3),8,64).rotateX(PI/2).translate(0,y+.215*q/.52,0),shade(C.a,-.4),0);const n=q>.3?11:8;for(let i=0;i<n;i++){const an=i/n*2*PI+y*2,d=V(S(an),.5,K(an)).normalize();put(Sh,aim(new T.ConeGeometry(q*.13,q*.5,10).translate(0,q*.2,0),d,V(S(an)*q*1.12,y+.02,K(an)*q*1.12)),i%2?C.t:shade(C.t,-.25),.0028)}}
  const BR=[];for(let i=0;i<26;i++){const an=(r()-.5)*4,y=-.3+r()*.75,q=.56-.28*Math.max(0,y),d=V(S(an),.1,K(an)).normalize();BR.push([V(S(an)*q,y,K(an)*q),d,.028+r()*.032])}
  Sh.rotation.set(-.42+f*.4,0,-.14);Sh.position.set(0,.98+b-dn*.9,-.2+f*.4);Sh.updateMatrixWorld(true);G.add(Sh);const sh=(x,y,z)=>V(x,y,z).applyMatrix4(Sh.matrix);
  for(const[p,d,q]of BR)barn(sh(p.x,p.y,p.z),sh(p.x+d.x,p.y+d.y,p.z+d.z).sub(sh(p.x,p.y,p.z)),q);
  coral(sh(-.42,.3,.25),V(-.7,.8,.25).normalize(),.17,C.c,3);coral(sh(.4,.36,.2),V(.75,.8,.2).normalize(),.14,C.c2,3);
  // a rope and paper charms of the shrine it was taken from
  {const R=[];for(let i=0;i<=40;i++){const an=i/40*2*PI;R.push(V(S(an)*.6,1.02+b-dn+.05*K(an*1),-.2+K(an)*.56+f*.4))}const F=snake(R,()=>.035,'#d8c48c',60,12);for(let i=0;i<3;i++){const p=V(-.3+i*.3,.97+b-dn,.32+f*.4-(i!==1)*.06);put(G,new T.PlaneGeometry(.12,.3,1,1).translate(p.x,p.y-.16+S(t+i)*.01,p.z+.05),'#f4ecd8',.003);put(G,new T.BoxGeometry(.05,.17,.004).translate(p.x,p.y-.17+S(t+i)*.01,p.z+.055),'#a82c34',0)}}
  // body, face
  ball(V(0,by,.22+f),[.40,.24,.36],C.b,.005,30);put(G,new T.TorusGeometry(.33,.03,8,40).scale(1,.7,1).rotateX(PI/2).translate(0,by+.02,.24+f),C.t,.003);
  for(const s of[-1,1]){const e=V(s*.15,by+.36+open*.05,.5+f);put(G,tube(V(s*.11,by+.12,.42+f),e,.032,.026),C.b,.003);ball(e,.062,'#0c0c18',.003,18);put(G,new T.SphereGeometry(.036,14,10).translate(e.x,e.y+.01,e.z+.038),glowM(C.g),0);
   for(let i=0;i<3;i++){const p=V(s*(.05+i*.045),by-.05,.53+f-i*.02);put(G,tube(p,p.clone().add(V(s*.02,-.13-open*.02,.05)),.022,.008,8),C.t,.002)}
   snake([V(s*.09,by+.12,.5+f),V(s*.22,by+.42,.72+f),V(s*.42,by+.5+S(t+s)*.05,.7+f),V(s*.62,by+.34,.55+f)],u=>.012*(1-u*.7),C.c,18,8,1,.0018);
   // legs
   for(let i=0;i<3;i++){const z=.24-i*.24,k=S(t+i*2)*.012,h=V(s*.3,by-.04,z+f*.6),n=V(s*(.72+i*.05),by+.2+k-dn*.3,z+.06-i*.1+f*.4),g=V(s*(.86+i*.07),.03,z+.14-i*.16);put(G,tube(h,n,.085,.062),C.b,.004);ball(n,.07,C.t,.003,16);put(G,tube(n,g,.06,.012),C.b2,.004)}
   // claws: the left one is the hammer
   const big=s<0?1.0:.7,up=open*(s<0?.5:.25),l=s<0?lunge:lunge*.35,h=V(s*.34,by+.02,.38+f),n=V(s*.70,by+.16+up*.6,.55+f+l*.2),w=V(s*(.56-l*.1),by+.16+up,.84+f+l*.62);put(G,tube(h,n,.1,.085),C.b,.004);ball(n,.105,C.t,.003,18);put(G,tube(n,w,.085,.1),C.b2,.004);
   const cp=w.clone().add(V(-s*.03,.03,.17*big)),ga=.18+open*.55-(l>.8?.3:0);ball(cp,[.21*big,.2*big,.25*big],C.b,.005,28);for(let i=0;i<5;i++)ball(cp.clone().add(V(s*(.09+.04*S(i*2))*big,(.12+.04*K(i))*big,(-.12+i*.06)*big)),.03*big,C.t,.002,10);
   for(const j of[-1,1]){const d=V(-s*.12*j,j*ga+.1,1).normalize(),x=cp.clone().add(V(0,j*.07*big,.15*big));put(G,loft([0,.3,.6,.85,1].map((u,i)=>ring(x.clone().addScaledVector(d,u*.4*big).add(V(0,-j*u*u*.13*big,0)),V(1,0,0),V(0,1,0),[.13,.115,.08,.045,.008][i]*big,[.1,.09,.065,.035,.008][i]*big,20)),true,3),j>0?C.b:shade(C.b,.2),.004);for(let i=0;i<4;i++){const q=x.clone().addScaledVector(d,(.12+i*.07)*big).add(V(0,-j*(.07+i*.006)*big,0));put(G,new T.ConeGeometry(.024*big,.06*big,6).rotateX(j>0?PI:0).translate(q.x,q.y,q.z),'#f4ead0',.0016)}}}}

 if(o.kind==='lure'){
  // a jellyfish that has learned to look like a street lantern
  const y=1.18+S(t)*.05-down*.75+open*.06,f=lunge*.5-hurt*.25,pu=1+S(t)*.035+open*.1,z0=f*.8;
  const prof=[[.02,.44],[.16,.43],[.31,.36],[.42,.22],[.47,.04],[.45,-.1],[.4,-.15]];
  const cap=(k,m,w)=>put(G,loft(prof.map(([q,h])=>ring(V(0,y+h*k*(2-pu),z0),V(1,0,0),V(0,0,1),q*k*pu,q*k*pu,64,an=>1+(h<.1?.045*S(an*12):0))),true,4),m,w);
  // stripes: petals of glass over a bright core
  cap(1,skin(C.a,C.a,C.b,2,1,.01),.006);
  for(let i=0;i<12;i++){const an=i/12*2*PI+.13,x=V(S(an),0,K(an)),R=prof.map(([q,h],j)=>{const c=V(0,y+h*(2-pu)+.004,z0).addScaledVector(x,q*pu*1.012),s=V(K(an),0,-S(an)),w=.012+.022*S(j/6*PI);return[c.clone().addScaledVector(s,-w),c.clone().addScaledVector(x,.012),c.clone().addScaledVector(s,w)]});put(G,loft(R,false,3),i%2?glowM(C.g):C.t,i%2?0:.002)}
  for(let i=0;i<24;i++){const an=i/24*2*PI,p=V(S(an)*.44*pu,y-.15*(2-pu),z0+K(an)*.44*pu);ball(p,.032,i%2?C.t:C.g,.002,12)}
  // a lantern hangs where its heart should be
  const ly=y-.36,lx=S(t+.6)*.03;put(G,tube(V(0,y-.02,z0),V(lx,ly+.2,z0),.02,.012,8),C.t,.002);put(G,loft([[.07,.17],[.15,.12],[.18,0],[.15,-.12],[.07,-.17]].map(([q,h])=>ring(V(lx,ly+h,z0),V(1,0,0),V(0,0,1),q,q,40,an=>1+.03*K(an*10))),true,4),glowM(C.l),.005);for(const h of[-.18,.18])put(G,new T.CylinderGeometry(.085,.085,.04,20).translate(lx,ly+h,z0),C.d,.003);for(let i=-2;i<=2;i++)put(G,new T.TorusGeometry(.183*K(i*.33),.006,6,40).rotateX(PI/2).translate(lx,ly+i*.056,z0),C.d,0);
  // two sad painted eyes on the lantern
  for(const s of[-1,1]){put(G,new T.SphereGeometry(.036,14,10).scale(1.3,.5,.3).rotateZ(-s*.35).translate(lx+s*.068,ly+.03,z0+.176),'#2a0c1c',0)}put(G,new T.SphereGeometry(.026,12,8).scale(1,.5+open*1.6,.3).translate(lx,ly-.055,z0+.18),'#2a0c1c',0);
  // frilled arms and long stingers
  for(let i=0;i<5;i++){const an=i/5*2*PI+.4,x0=S(an)*.13,zz=K(an)*.13+z0,R=[];for(let j=0;j<=18;j++){const u=j/18,c=V(x0*(1+u*1.5)+S(t+u*5+i)*.06*u,y-.12-u*(.72-down*.2),zz*(1)+K(an)*.2*u+lunge*u*.35),w=(.075*(1-u*.75))*(1+.4*S(j*2.2)),s=V(K(an+u*2.4),0,-S(an+u*2.4));R.push([c.clone().addScaledVector(s,-w),c,c.clone().addScaledVector(s,w)])}put(G,loft(R,false,2),i%2?C.f:shade(C.f,.35),.0025)}
  for(let i=0;i<14;i++){const an=i/14*2*PI,l=(.72+.22*S(i*3.1))*(1-down*.45),st=i%5===0?lunge*.9:lunge*.3;snake([0,.3,.65,1].map(u=>V(S(an)*(.41+u*.05)*pu+S(t+u*4+i)*.05*u,y-.15-l*u+st*u*u*.6,z0+K(an)*(.41+u*.05)*pu+st*u*.8+K(t+u*3+i)*.04*u)),u=>.013*(1-u*.65),i%2?C.g:C.t,14,7,1,.0016)}}

 if(o.kind==='choir'){
  // the Tide Bell: something with many arms has grown into the drowned bell and sings through the masks of the town
  const by=1.62+S(t)*.045-down*.72,f=lunge*.28-hurt*.25,B=new T.Group(),bz=-.05+f;
  const pts=[[0,.98],[.2,.97],[.42,.88],[.55,.62],[.60,.2],[.66,-.2],[.79,-.5],[.98,-.7],[.95,-.79],[.86,-.76],[.8,-.6],[0,-.3]].map(p=>new T.Vector2(...p));
  put(B,new T.LatheGeometry(new T.SplineCurve(pts).getPoints(60),72),metalM(C.a,'plate'),.010);
  for(const[y,q,w]of[[.7,.52,.026],[.60,.555,.012],[.02,.635,.026],[-.06,.65,.012],[-.46,.785,.03]])put(B,new T.TorusGeometry(q,w,10,72).rotateX(PI/2).translate(0,y,0),C.t,.004);
  for(let j=0;j<3;j++)for(let i=0;i<18;i++){const an=i/18*2*PI,y=.5-j*.13,q=.575+j*.017;put(B,new T.SphereGeometry(.03,10,8).translate(S(an)*q,y,K(an)*q),C.t,.002)}
  put(B,new T.TorusGeometry(.2,.055,12,32).translate(0,1.1,0),C.t,.007);
  // the crack, lit from inside
  const cr=[[.05,-.72],[.16,-.5],[.02,-.3],[.2,-.08],[.08,.12],[.22,.34]],P=([u,y])=>{const q=y<-.6?.97:y<-.4?.8:y<-.2?.70:y<.1?.65:.615;return V(S(u*1.6)*q,y,K(u*1.6)*q)};for(let i=0;i<cr.length-1;i++){put(B,tube(P(cr[i]),P(cr[i+1]),.040-i*.004,.034-i*.004,8),'#0c0818',0);put(B,tube(P(cr[i]).multiplyScalar(1.03),P(cr[i+1]).multiplyScalar(1.03),.018-i*.002,.014-i*.002,8),glowM(C.g),0)}
  B.rotation.set(-.20-open*.13+lunge*.35+down*.3,0,.09+S(t)*.03+down*.22);B.position.set(0,by,bz);B.updateMatrixWorld(true);G.add(B);const at=(x,y,z)=>V(x,y,z).applyMatrix4(B.matrix);
  // coral crown and barnacles
  for(const[x,y,z,dx,dy,dz,s,c,n]of[[-.36,.82,.2,-.7,.9,.2,.27,C.c,4],[.4,.76,.12,.8,.8,.1,.24,C.c2,4],[.05,.96,-.2,.1,1,-.2,.26,C.c,4],[-.62,.1,.3,-1,.35,.3,.16,C.c2,3],[.62,-.1,.32,1,.3,.4,.14,C.c,3]])coral(at(x,y,z),V(dx,dy,dz).normalize(),s,c,n);
  for(let i=0;i<34;i++){const an=(r()-.5)*4.4,y=-.66+r()*1.3,q=y<-.45?.86:y<-.1?.7:.63,p=at(S(an)*q,y,K(an)*q),d=p.clone().sub(at(0,y,0)).normalize();if(Math.abs(an)>.3||y>.4)barn(p,d,.028+r()*.045)}
  // weed hanging from the rim
  for(let i=0;i<16;i++){const an=i/16*2*PI+.2,p=at(S(an)*.96,-.74,K(an)*.96),l=.24+.3*r();put(G,leaf(p,V(S(t+i)*.12,-1,.05).normalize(),l,.05,V(S(an),0,K(an)),{tx:'feather'}),i%3?C.w:shade(C.w,.3),.0025)}
  // what lives inside: dark mantle, a ring of eyes
  const m=at(0,-.72,0);ball(m.clone().add(V(0,-.16,.04)),[.74,.52,.70],C.b,.006,36);
  const ec=m.clone().add(V(0,-.12,.05));for(const[x,y,s]of[[-.27,.02,.105],[.27,.02,.105],[-.47,-.12,.06],[.47,-.12,.06],[-.11,.13,.05],[.11,.13,.05]]){const z=Math.sqrt(Math.max(0,1-(x/.74)**2-((y+.04)/.52)**2))*.70,p=ec.clone().add(V(x,y,z));ball(p,[s*1.25,s*(1-down*.8),s*.6],'#0c0614',.003,18);put(G,new T.SphereGeometry(s*.72,16,12).scale(1.2,1-down*.85,.6).translate(p.x,p.y,p.z+s*.32),glowM(C.g),0);put(G,new T.SphereGeometry(s*.3,10,8).scale(.55,1.7-down*1.4,.5).translate(p.x,p.y,p.z+s*.72),'#1c0410',0)}
  put(G,new T.SphereGeometry(.16,20,12).scale(1.3,.35+open*.9,.6).translate(ec.x,ec.y-.29,ec.z+.60),'#1c0418',0);for(let i=-3;i<=3;i++)for(const k of[-1,1])put(G,new T.ConeGeometry(.02,.08,6).rotateX(k>0?PI:0).translate(ec.x+i*.05,ec.y-.29+k*(.045+open*.1),ec.z+.69),'#f4ead0',.0016);
  // arms on the ground
  const arm=(pts,q0,n=46)=>{const F=snake(pts,u=>q0*Math.pow(1-u,.75)+.014,skin(C.b,C.b2,C.g,1,4,.2),n,24,1,.005);for(let i=3;i<F.length-4;i+=2)for(const s of[-1,1]){const g=F[i],p=g.p.clone().addScaledVector(g.up,-g.q*.86).addScaledVector(g.x,s*g.q*.42);put(G,aim(new T.CylinderGeometry(g.q*.26,g.q*.2,g.q*.16,12),g.up.clone().negate(),p),C.s,.0018)}return F};
  const base=an=>V(S(an)*.42,m.y-.42,K(an)*.38+bz);
  for(let i=0;i<6;i++){const an=[-1.95,-1.25,-.55,.55,1.25,1.95][i],w=S(t+i*1.7)*.06,R=1.18+.16*S(i*2.3),b=base(an),s=Math.sign(an),wh=i===2?lunge:0;arm([b,V(S(an)*.82,.44-down*.2,K(an)*.72+bz),V(S(an)*R,.13+wh*.5,K(an)*R*.9+bz+wh*.35),V(S(an+s*.25)*(R+.34),.12+wh*.5,K(an+s*.2)*(R+.2)+w+wh*.7),V(S(an+s*.55)*(R+.42),.26+w+wh*.35,K(an+s*.42)*(R+.2)+wh*.75),V(S(an+s*.62)*(R+.18),.42+w,K(an+s*.5)*(R+.06)+wh*.5)],.2)}
  // three arms raised, each singing through a mask
  for(const[i,x,y,z]of[[0,-1.42,1.92,.36],[1,1.42,1.78,.42],[2,-.98,.98,1.0]]){const w=S(t+i*2.1)*.07,k=1-down*.62,l=i===0?lunge:lunge*.3,p=V(x+w-l*x*.25,(y+open*.18)*k+w*.6,z+bz+l*.85);arm([base(x<0?-1:1),V(x*.62,.5*k,.3+bz),V(x*1.02,.82*k*(y>1.2?1:.5),z*.35+bz),V(x*1.1,y*.78*k,z*.55+bz+l*.4),p.clone().add(V(-x*.02,-.05,-.12))],.17,40);mask(p,x*-.12,.30,.15+open*.85+.12*S(t+i*2),x*.12+w);
   for(let j=0;j<7;j++){const an=(j-3)*.42;put(G,leaf(p.clone().add(V(S(an)*.17,K(an)*.24,-.05)),V(S(an)*.9,K(an)*.8-.15,-.5).normalize(),.42,.055,V(0,0,1),{tx:'feather',bend:-.16}),j%2?'#1c2c40':'#2c4860',.0028)}}}
}
