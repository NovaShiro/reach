// The character rig. One design definition -> portraits, illustrations and battle frames.
const SKIN={fair:'#ffe3d0',light:'#fbd3b6',tan:'#e2a77c',dark:'#a86d4c',pale:'#f3e6ee',ash:'#c9c3d6'};
const T0=.5; // three-quarter turn
/* ---------- HEAD (space: skull radius ~100, chin at y=114) ---------- */
function facePath(d){const j=d.jaw??0;return spl([[-88,-6],[-83,38],[-64+j*-6,74],[-28,106+j*2],[14,126-j*2],[42,107+j*2],[66+j*3,72],[80,40],[78,16],[86,-14],[78,-66],[0,-104],[-76,-66]])}
function drawEye(g,d,cx,cy,sx,ex,side){ // side -1 near(outer corner left), +1 far
  const e=d.eye,w=(e.w||46)*sx*.94,h=(e.h||44)*(d.eyeK||.8),sl=(e.slant||0),o=side; // outer corner direction
  const X=x=>cx+x*w*.5*o, top=cy-h*.5, lash=d.lash||mix(shade(d.hair.col,.7),INK,.65);
  const iy=cy-Y(X(1),0), out=[X(1),cy-h*.06-sl*9],inn=[X(-1),cy+h*.12+sl*4];
  function Y(){return 0}
  if(ex==='closed'||ex==='happy'||ex==='pain'||ex==='down'){
    if(ex==='pain'){const s=side;stroke(g,[[X(.95),cy-13],[X(-.55),cy+3]],7,lash,{prof:t=>1-.35*t});stroke(g,[[X(-.55),cy+3],[X(.8),cy+16]],6,lash,{prof:t=>1-.5*t});return}
    const up=ex==='happy'?-1:1;stroke(g,[[X(1.02),cy+4-up*2],[X(.4),cy+4+up*11],[X(-.3),cy+4+up*11],[X(-.95),cy+4]],7.5,lash,{prof:t=>Math.sin(Math.PI*clamp(.12+t*.8,0,1))});
    if(up>0&&e.fem)[.95,.65].forEach((q,i)=>stroke(g,[[X(q),cy+9],[X(q+.22),cy+17-i]],3,lash));return}
  const lid=(e.lid||0)*h+(ex==='angry'?h*.1:0);
  const upMid=[X(.15),top+lid],upIn=[X(-.62),top+h*.2+lid+(ex==='angry'?4:0)],upOut=[X(.72),top+h*.14+lid-sl*7];
  const white=spl([[...out,1],upOut,upMid,upIn,[...inn,1],[X(-.5),cy+h*.42],[X(.15),cy+h*.5],[X(.72),cy+h*.36]]);
  g.save();g.fillStyle='#fffdfb';g.fill(white);g.clip(white);
  g.fillStyle='#c9bfe0';g.fill(spl([[...out,1],upOut,upMid,upIn,[...inn,1],[X(-.5),upIn[1]+h*.2],[X(.15),top+h*.24+lid],[X(.8),upOut[1]+h*.2]]));
  const ix=cx+(-o*w*.02)+3.5*T0+(o<0?2:-1),iw=(e.iw||30)*(sx*.5+.5)*.88,ih=(e.ih||h*.98),c=d.eye.col,icy=cy+h*.02+lid*.4;
  const ir=ell(ix,icy,iw/2,ih/2);
  g.fillStyle=linG(g,0,icy-ih/2,0,icy+ih/2,[[0,shade(c,.72)],[.42,shade(c,.3)],[.72,c],[1,light(c,.6)]]);g.fill(ir);
  g.save();g.clip(ir);g.fillStyle=alpha(light(c,.75),.75);g.fill(ell(ix,icy+ih*.36,iw*.36,ih*.17));g.restore();
  g.fillStyle=mix(shade(c,.85),'#120818',.6);
  if(e.slit)g.fill(ell(ix,icy,iw*.1,ih*.33));else g.fill(ell(ix,icy-ih*.02,iw*.2,ih*.2));
  if(e.ring){g.strokeStyle=alpha(light(c,.8),.8);g.lineWidth=2;g.stroke(ell(ix,icy,iw*.3,ih*.29))}
  g.strokeStyle=mix(shade(c,.8),INK,.4);g.lineWidth=3;g.stroke(ir);
  g.fillStyle='#fff';if(!e.dull){g.fill(ell(ix-iw*.2,icy-ih*.22,iw*.19,ih*.15,.2));g.fill(ell(ix+iw*.22,icy+ih*.2,iw*.09,ih*.07))}
  g.restore();
  // upper lash - thick, winged
  const lw=e.lashw||8, fl=e.fem?1:.55;
  const f=[out[0]+o*9*fl*sx,out[1]-6*fl-sl*3];
  g.fillStyle=lash;g.fill(spl([[f[0],f[1],1],[upOut[0]+o*2,upOut[1]-lw*.72],[upMid[0],upMid[1]-lw*.75],[upIn[0],upIn[1]-lw*.4],[inn[0]-o*1,inn[1],1],[upIn[0]+o*1,upIn[1]+lw*.22],[upMid[0],upMid[1]+lw*.35],[upOut[0]-o*1,upOut[1]+lw*.45],[out[0],out[1]+4,1]]));
  if(e.fem){stroke(g,[[X(.86),out[1]-3],[out[0]+o*12*sx,out[1]+3]],4,lash,{prof:t=>1-t*.9})}
  stroke(g,[[X(.8),cy+h*.34],[X(.3),cy+h*.5],[X(-.15),cy+h*.51]],2.6,lash,{prof:t=>1-t*.7});
  stroke(g,[[X(.82),upOut[1]-lw-4],[X(.1),upMid[1]-lw-4],[X(-.55),upIn[1]-lw-1]],2.4,alpha(shade(d.skinc,.6),.8));
}
function brow(g,d,cx,cy,sx,side,ex){const o=side,b=d.brow||{},w=24*sx,th=(b.w||6),tilt=(b.t||0)+({angry:9,pain:-6,sad:-8,happy:-2,shout:8}[ex]||0);
  const c=b.col||mix(shade(d.hair.col,.5),INK,.35);
  stroke(g,[[cx-o*w*.95,cy+tilt*.75],[cx+o*w*.1,cy-5-tilt*.25],[cx+o*w*1.05,cy+1-tilt*.55]],th,c,{prof:t=>.95-.75*t*t})}
function mouth(g,d,ex){const x=24*T0*1.7,y=84,l=mix(shade(d.skinc,.7),INK,.45);
  const open=(w,h,t)=>{const p=spl([[x-w,y-3,1],[x,y-1+t],[x+w,y-4,1],[x+w*.55,y+h*.75],[x,y+h],[x-w*.6,y+h*.72]]);g.fillStyle='#7c2233';g.fill(p);g.save();g.clip(p);g.fillStyle='#ff8a86';g.fill(ell(x,y+h*1.02,w*.72,h*.5));g.fillStyle='#fff';g.fill(ell(x,y-3,w*.82,h*.2));g.restore();g.strokeStyle=l;g.lineWidth=2.4;g.stroke(p)};
  if(ex==='happy')return open(14,15,1.5);if(ex==='angry'||ex==='shout')return open(12,14,-3);if(ex==='pain')return open(9,9,0);
  const m=d.mouth||'calm';
  if(m==='smile')stroke(g,[[x-12,y-3],[x,y+3],[x+12,y-4]],3.2,l,{prof:t=>.6+.4*Math.sin(Math.PI*t)});
  else if(m==='grin'){stroke(g,[[x-9,y],[x+3,y+2],[x+15,y-7]],3.6,l,{prof:t=>.55+.6*t*(t<.95)})}
  else if(m==='frown')stroke(g,[[x-10,y+2],[x,y-1],[x+10,y+2]],3.2,l,{prof:t=>.6+.4*Math.sin(Math.PI*t)});
  else if(m==='open')open(8,8,1);
  else stroke(g,[[x-9,y],[x,y+1],[x+8,y-1]],3,l,{prof:t=>.6+.4*Math.sin(Math.PI*t)});
  stroke(g,[[x-3,y+11],[x+5,y+11]],2,alpha(shade(d.skinc,.4),.8))}
// the front hair mass: crown silhouette + pointed fringe in a single shape
function frontHair(d,sw=0){const h=d.hair,p=new Path2D(),cr=h.crown||[],v=h.vol||1;
  const E=(a,r=1)=>{const t=rad(a);return[2+Math.cos(t)*100*r*(h.wide||1),-22+Math.sin(t)*110*r*v]};
  const pts=[[-93*(h.wide||1),h.sideY??34,1]];
  const spikes=cr.slice().sort((a,b)=>a[0]-b[0]);let a=184;
  for(const s of spikes){const [an,len,wd=12,cv=0]=s;for(let q=a;q<an-wd;q+=16)pts.push(E(q));pts.push([...E(an-wd),1]);const t=E(an+cv,1+len/100);pts.push([(E(an-wd)[0]+t[0])/2+(E(an,1.04)[0]-E(an)[0])*1.2,(E(an-wd)[1]+t[1])/2+(E(an,1.05)[1]-E(an)[1])*1.1]);pts.push([t[0]+sw*len*.12,t[1],1]);a=an+wd*.75;pts.push([...E(a),1])}
  for(let q=a;q<354;q+=16)pts.push(E(q));
  pts.push([95*(h.wide||1),(h.sideY??34)-14,1]);
  spl(pts,false,.5,p);
  const tips=h.bangs,rt=[95*(h.wide||1),(h.sideY??34)-14];let prev=rt;h._val=[];
  for(let i=tips.length-1;i>=0;i--){const t=tips[i],n=i>0?tips[i-1]:null;
    p.quadraticCurveTo(lerp(prev[0],t[0],.35)+4,lerp(prev[1],t[1],.62),t[0]+sw*3,t[1]);
    const vy=n?Math.min(t[1],n[1])-(n[2]??26):-30,vx=n?(t[0]+n[0])/2+(n[3]||0):-86;
    if(n){p.quadraticCurveTo(lerp(t[0],vx,.55)-3,lerp(t[1],vy,.4),vx,vy);prev=[vx,vy];h._val.push([vx,vy,t])}
    else p.quadraticCurveTo(-78,lerp(t[1],h.sideY??34,.4)-12,-93*(h.wide||1),h.sideY??34)}
  p.closePath();return p}
function hairShade(g,d,path){const h=d.hair,c=h.col,px=h.part??6;g.save();g.clip(path);
  g.fillStyle=linG(g,0,-140,0,70,[[0,alpha(shade(c,.4),.55)],[.28,alpha(c,0)],[.75,alpha(light(h.tip||c,.25),h.tip?.95:.25)],[1,alpha(h.tip||light(c,.3),h.tip?1:.4)]]);g.fillRect(-160,-190,320,300);
  for(const [vx,vy,t] of h._val){g.fillStyle=shade(c,.3);g.fill(spl([[vx,vy+2,1],[lerp(vx,t[0],.5)+1,lerp(vy,t[1],.55)],[t[0],t[1],1],[lerp(vx,t[0],.55)+11,lerp(vy,t[1],.4)-12],[lerp(vx,px,.38)+3,lerp(vy,-120,.38),1]]))}
  g.fillStyle=shade(c,.3);g.fill(spl([[84,-90],[76,-40],[88,30],[130,30],[130,-90]]));
  // angel-ring highlight
  const hl=h.hl||light(c,.55),up=[],dn=[],yy=x=>-60-Math.cos((x-2)/62)*17;for(let i=0;i<=16;i++){const x=-80+i*10,H=[4,13,6,17,8,15,5,12,18,7,14,6,16,8,13,6,3][i];up.push([x,yy(x)-H*.55,i%2]);dn.unshift([x+(x-px)*.03,yy(x)+H*.75,(i+1)%2])}
  g.globalAlpha=h.hl?.75:.6;g.fillStyle=linG(g,-80,0,85,0,[[0,alpha(hl,.15)],[.25,hl],[.62,hl],[1,alpha(hl,.05)]]);g.fill(spl([...up,...dn]));g.globalAlpha=1;
  g.restore();
  for(const [vx,vy] of h._val)stroke(g,[[vx,vy],[lerp(vx,px,.3)+(vx-px)*.12,lerp(vy,-118,.45)],[lerp(vx,px,.62),lerp(vy,-118,.8)]],3,alpha(ink(c,.45),.75),{prof:t=>1-t})}
function backHair(g,d,sw){const h=d.hair,b=h.back||{},c=shade(h.col,b.dark??.2),L=b.len||120,tip=h.tip;
  const col=c,fillG=tip?linG(g,0,0,0,L,[[0,c],[.55,c],[1,shade(tip,.12)]]):null;
  const sweep=(x,k=1)=>x+sw*k*L*.16;
  if(b.type==='long'||b.type==='bob'||b.type==='wild'){const w=(b.w||104),n=b.n||6,pts=[[-w*.92,-40],[-w-4,L*.3]];const q=[];
    for(let i=0;i<n;i++){const t=i/(n-1),x=lerp(-w*1.04,w*.92,t),y=L-(Math.abs(t-.45)*(b.round??40))+(i%2?12:0)*(b.type==='wild'?2.4:1);q.push([sweep(x+(b.type==='wild'?-14:0)),y,1]);if(i<n-1)q.push([sweep(lerp(-w*1.04,w*.92,t+.5/(n-1))),y-(b.type==='wild'?46:20),1])}
    const p=spl([...pts,...q,[w-2,L*.3],[w*.9,-40],[0,-110]]);cel(g,p,col,{grad:fillG,fn:g=>{for(let i=0;i<n*2;i++){const x=lerp(-w,w,(i+.5)/(n*2));stroke(g,[[x*.8,-10],[x,L*.45],[sweep(x*1.02),L*.92]],i%3?4:11,alpha(i%3?ink(col,.4):light(col,.14),i%3?.5:.6))}}})}
  if(b.type==='pony'||b.type==='side'){const [ax,ay]=b.at||[-62,-86];const R=[[0,1,0],[-26,.86,22],[24,.84,-10],[-46,.62,34]];
    for(const [o,k,bd] of R.reverse())lock(g,col,ax,ay,ax-(b.out??70)+o+sw*L*.24,ay+L*k,(b.w||54)*(.55+k*.45),(b.bend??42)+bd*.4,{sk:.3});
    cel(g,ell(ax+4,ay+4,14,18,-.6),b.tie||d.pal.acc)}
  if(b.type==='twin'){for(const s of [-1,1]){const ax=s*82,ay=-52;for(const [o,k] of [[-20,.72],[20,.8],[0,1]])lock(g,col,ax,ay,ax+s*(b.out??34)+o+sw*L*.24,ay+L*k,(b.w||46),-s*(b.bend??26),{sk:.3});cel(g,ell(ax,ay+2,13,16),b.tie||d.pal.acc)}}
  if(b.type==='braid'){const ax=-66,ay=62,n=Math.round(L/30);lock(g,col,-70,-30,ax+6,ay+30,70,0);for(let i=0;i<n;i++){const t=i/n,x=ax-6+sw*30*t*t-10*Math.sin(t*2),y=ay+i*27,r=20*(1-t*.35);cel(g,spl([[x-r,y-8],[x,y+16],[x+r,y-8],[x,y-13]]),col,{sh:[spl([[x,y-13],[x,y+16],[x+r,y-8]])]})}const y=ay+n*27;cel(g,ell(ax-10+sw*30,y-10,11,8),b.tie||d.pal.acc);lock(g,col,ax-10+sw*30,y-6,ax-14+sw*40,y+32,24,4)}
  if(b.type==='spiky'){const n=b.n||6;for(let i=0;i<n;i++){const t=i/(n-1),a=rad(lerp(200,-20,t)),r=70;lock(g,col,Math.cos(a)*r*.7,10+Math.sin(a)*r*.7,Math.cos(a)*(96+L*.36)+sw*12,18+Math.sin(a)*(72+L*.36)+(b.drop||8),52,(t-.5)*-22)}}
  if(b.nape){for(const [x,l] of [[-50,1],[-20,1.12],[14,.9]])lock(g,col,x,40,x-12+sw*16,40+b.nape*l,40,6)}}
function drawHead(g,d,o={}){const ex=o.exp||'calm',sw=o.sw||0,S=d.skinc,h=d.hair;
  // ear
  if(!d.noEar){cel(g,spl([[-80,18],[-97,12],[-100,34],[-88,56],[-78,50]]),S,{sh:[ell(-86,36,6,13)]});if(d.earring)cel(g,ell(-91,66,6,9),d.earring)}
  const fp=facePath(d),front=frontHair(d,sw);
  cel(g,fp,S,{fn:g=>{g.fillStyle=shade(S,.2);g.save();g.translate(7,15);g.fill(front);g.restore();
      g.fillStyle=shade(S,.17);g.fill(spl([[-90,20],[-74,40],[-62,78],[-20,106],[14,118],[-60,130],[-120,90]]));
      g.fillStyle=radG(g,-46,66,26,[[0,alpha('#ff7f73',d.blush??.38)],[1,alpha('#ff7f73',0)]]);g.fillRect(-80,30,70,70);
      g.fillStyle=radG(g,64,66,20,[[0,alpha('#ff7f73',d.blush??.38)],[1,alpha('#ff7f73',0)]]);g.fillRect(40,36,50,60);
      if(d.mark)d.mark(g,d)}});
  const ey=36,nx=-29,fx=51;
  if(!d.noEyes){drawEye(g,d,nx,ey,1,ex==='shout'?'angry':ex,-1);drawEye(g,d,fx,ey,.8,ex==='shout'?'angry':ex,1)}
  stroke(g,[[33,56],[37,63],[31,66]],2.8,alpha(shade(S,.65),.9));
  if(!d.mask)mouth(g,d,ex);
  if(d.preFront)d.preFront(g,d,sw);
  // side locks
  for(const s of h.side||[]){lock(g,h.col,s[0],s[1],s[2]+sw*10,s[3],s[4],s[5]||0,{sk:.28})}
  cel(g,front,h.col);hairShade(g,d,front);g.save();g.strokeStyle=ink(h.col);g.lineWidth=g.LW;g.lineJoin='round';g.stroke(front);g.restore();
  for(const s of h.top||[])lock(g,h.col,s[0],s[1],s[2]+sw*14,s[3],s[4],s[5]||0,{sk:.2});
  for(const s of h.streak||[]){lock(g,s[6]||h.tip,s[0],s[1],s[2]+sw*6,s[3],s[4],s[5]||0,{sk:.2})}
  g.save();g.globalAlpha=.85;const by=ey-(d.eye.h||44)*.5-15;if(!d.noEyes){brow(g,d,nx+1,by,1,-1,ex);brow(g,d,fx,by+1,.76,1,ex)}g.restore();
  if(d.headgear)d.headgear(g,d,sw)}
/* ---------- BODY ---------- */
const CHIBI={head:.56,torso:80,neck:7,ua:36,fa:34,th:50,sh:54,sw:27,ww:19,hw:23,arm:19,leg:25,hand:11,foot:1,lw:3.1};
const TALL={head:.5,torso:132,neck:17,ua:74,fa:70,th:122,sh:126,sw:47,ww:29,hw:36,arm:23,leg:36,hand:12.5,foot:1.28,lw:2.3};
// tall, slim proportions used in the field and in battle
const REAL={head:.35,torso:112,neck:15,ua:66,fa:62,th:112,sh:118,sw:36,ww:22,hw:27,arm:17,leg:27,hand:9.5,foot:1.0,lw:1.7};
const pt=(p,l,a)=>[p[0]+Math.sin(rad(a))*l,p[1]+Math.cos(rad(a))*l];
function limb(g,a,b,w0,w1,col,o={}){const dx=b[0]-a[0],dy=b[1]-a[1],l=Math.hypot(dx,dy)||1,nx=-dy/l,ny=dx/l,ux=dx/l,uy=dy/l,B=o.bulge??1.06;
  const P=(t,w,s)=>[a[0]+dx*t+nx*w/2*s,a[1]+dy*t+ny*w/2*s];
  const pts=[[a[0]-ux*w0*.36,a[1]-uy*w0*.36],P(.05,w0,1),P(.42,lerp(w0,w1,.4)*B,1),P(1,w1,1),...(o.flat?[]:[[b[0]+ux*w1*.4,b[1]+uy*w1*.4]]),P(1,w1,-1),P(.42,lerp(w0,w1,.4)*B,-1),P(.05,w0,-1)];
  if(o.flat){pts.shift();pts[0][2]=1;pts[2][2]=1;pts[3][2]=1;pts[5][2]=1}
  const p=spl(pts);const sd=(nx*.4+ny*-.0)>0?-1:1,s=spl([P(-.3,w0*.1*sd,1),P(.5,w0*.18*sd,1),P(1.3,w1*.1*sd,1),P(1.3,w1*2*sd,1),P(-.3,w0*2*sd,1)]);
  cel(g,p,col,{sh:[s],shc:shade(col,o.k||.24),fn:o.fn})}
function drawFigure(g,d,B,po,o={}){
  g.LW=B.lw;const k=B.torso/80,wm=(d.build||1),P=d.pal,sw=po.sw||0,t=po.t||0,fem=d.fem,tall=B!==CHIBI;
  const hip=[po.hx||0,-(B.th+B.sh+12*B.foot)+(po.hy||0)],ln=po.lean||0;
  const up=(p,x,y)=>{const a=rad(ln);return[p[0]+x*Math.cos(a)-y*Math.sin(a),p[1]+x*Math.sin(a)+y*Math.cos(a)]};
  const SW=B.sw*wm*(fem?.88:1.06),WW=B.ww*(fem?.88:1.08)*Math.sqrt(wm),HW=B.hw*(fem?1.02:.95)*Math.sqrt(wm);
  const shN=up(hip,-SW*.92,-B.torso*.86),shF=up(hip,SW*.84,-B.torso*.86),nk=up(hip,2,-B.torso-B.neck),hd=up(hip,3+(po.hdx||0),-B.torso-B.neck-114*B.head+(tall?4:10)+(po.hdy||0));
  const nA=po.nA,fA=po.fA,nL=po.nL,fL=po.fL;
  const elN=pt(shN,B.ua,nA[0]),haN=pt(elN,B.fa,nA[1]),elF=pt(shF,B.ua,fA[0]),haF=pt(elF,B.fa,fA[1]);
  const lN=up(hip,-HW*.5,2),lF=up(hip,HW*.52,2),knN=pt(lN,B.th,nL[0]),anN=pt(knN,B.sh,nL[1]),knF=pt(lF,B.th,fL[0]),anF=pt(knF,B.sh,fL[1]);
  const S=d.skinc,fit=d.fit,aw=B.arm*Math.sqrt(wm)*(fem?.84:1.02),lw=B.leg*Math.sqrt(wm)*(fem?.94:1);
  const J={hip,shN,shF,haN,haF,nk,hd,up,B,k,SW,WW,HW,anN,anF,knN,knF,elN,elF,sw,lN,lF};
  const inT=(f)=>{g.save();g.translate(...hip);g.rotate(rad(ln));f();g.restore()};
  const headT=f=>{g.save();g.translate(...hd);g.rotate(rad(ln*.35+(po.head||0)));g.scale(B.head*(d.headS||1),B.head*(d.headS||1));const l=g.LW;g.LW=B.lw/B.head*(tall?.8:.86);f();g.LW=l;g.restore()};
  if(d.behind)d.behind(g,d,J,po);
  if(d.cape)cape(g,d,J,B,po);
  headT(()=>backHair(g,d,sw));
  if(fit.tails)tails(g,d,J,B);
  const leg=(a,kn,an,far)=>{const sk=far?shade(S,.16):S,sock=fit.sock?(far?shade(fit.sock,.2):fit.sock):null,pc=far?shade(P.pants,.22):P.pants;
    const boot=far?shade(P.boots,.2):P.boots,ang=Math.atan2(an[0]-kn[0],an[1]-kn[1]);
    if(fit.legs==='pants'){limb(g,a,kn,lw*1.1,lw*.82,pc);limb(g,kn,an,lw*.86,lw*.62,pc)}
    else{limb(g,a,kn,lw*1.04,lw*.74,sk);limb(g,kn,an,lw*.78,lw*.54,sock||sk);if(sock){const m=[lerp(a[0],kn[0],.45),lerp(a[1],kn[1],.45)];limb(g,m,kn,lw*.95,lw*.78,sock,{flat:0});limb(g,kn,an,lw*.8,lw*.54,sock);
        limb(g,m,[lerp(m[0],kn[0],.12),lerp(m[1],kn[1],.12)],lw*.98,lw*.98,far?shade(P.trim,.2):P.trim,{flat:1})}}
    // boot
    const bh=fit.boot??.55;if(bh>0){const m=[lerp(kn[0],an[0],1-bh),lerp(kn[1],an[1],1-bh)];limb(g,m,an,lw*.92,lw*.66,boot);const m2=[lerp(m[0],an[0],.12),lerp(m[1],an[1],.12)];limb(g,m,m2,lw*1.02,lw*1.0,far?shade(P.trim,.2):P.trim,{flat:1})}
    g.save();g.translate(...an);g.rotate(-ang*.6+rad(po.foot||0)*(far?0:1));const f=B.foot*Math.sqrt(wm)*(fem?.9:1);
    cel(g,spl([[-10*f,-6*f],[-12*f,10*f,1],[21*f,12*f,1],[20*f,4*f],[9*f,-6*f]]),fit.sandal?sk:boot,{sh:[poly([[-20,6*f],[30*f,7*f],[30*f,20],[-20,20]])]});if(fit.sandal){cel(g,poly([[-13*f,10*f],[22*f,11*f],[22*f,15*f],[-13*f,15*f]]),P.boots);stroke(g,[[-2*f,-5*f],[12*f,8*f]],5,P.trim,{prof:()=>1})}g.restore()};
  const hak=(a,kn,an,far)=>{const c=far?shade(P.pants,.25):P.pants,dx=an[0]-a[0];const w=lw*(fit.flare||1.25);
    cel(g,spl([[a[0]-w*.62,a[1]-6,1],[lerp(a[0],kn[0],1)-w*.86,kn[1]],[an[0]-w*1.0+sw*8,an[1]-4,1],[an[0]+sw*6,an[1]+2],[an[0]+w*.9+sw*8,an[1]-5,1],[kn[0]+w*.8,kn[1]],[a[0]+w*.62,a[1]-6,1]]),c,{fn:g=>{for(const q of [-.42,0,.4])stroke(g,[[a[0]+w*q*.6,a[1]],[kn[0]+w*q,kn[1]],[an[0]+w*q*1.2+sw*8,an[1]]],4*k**.5,shade(c,.32),{prof:t=>.3+t});g.fillStyle=shade(c,.24);g.fill(poly([[a[0]+w*.25,a[1]],[kn[0]+w*.35,kn[1]],[an[0]+w*.4,an[1]+9],[an[0]+w*2,an[1]+9],[a[0]+w,a[1]]]))}})};
  const arm=(sh,el,ha,far)=>{const sl=fit.sleeve,sk=far?shade(S,.16):S,c0=fit.sleevec||P.main,c=far?shade(c0,.22):c0,gl=fit.glove?(far?shade(fit.glove,.2):fit.glove):null;
    if(sl==='bare'){limb(g,sh,el,aw*1.08,aw*.84,sk);limb(g,el,ha,aw*.88,aw*.62,sk);if(fit.wrap)limb(g,[lerp(el[0],ha[0],.3),lerp(el[1],ha[1],.3)],ha,aw*.9,aw*.74,far?shade(fit.wrap,.2):fit.wrap,{flat:1})}
    else if(sl==='wide'){limb(g,el,ha,aw*.8,aw*.6,sk);limb(g,sh,el,aw*1.2,aw*1.2,c);const dx=ha[0]-el[0],dy=ha[1]-el[1],e=[lerp(el[0],ha[0],.8),lerp(el[1],ha[1],.8)],W=aw*(fit.sleeveW||2.1);
      const n=[-dy,dx],l=Math.hypot(dx,dy)||1,down=W*.9;const nx=n[0]/l,ny=n[1]/l,s=ny<0?-1:1;
      const q=[[el[0]-nx*s*aw*.62,el[1]-ny*s*aw*.62],[e[0]-nx*s*aw*.72,e[1]-ny*s*aw*.72,1],[e[0]+nx*s*aw*.5-sw*4,e[1]+ny*s*aw*.5+down*.6],[e[0]+nx*s*aw*.5-sw*10-4,e[1]+ny*s*aw*.4+down,1],[el[0]+nx*s*aw*.7,el[1]+ny*s*aw*.6+down*.42]];
      cel(g,spl(q),c,{sh:[spl([[el[0],el[1]+down*.2],[e[0],e[1]+down*.34],[e[0]+30,e[1]+down*2],[el[0]-30,el[1]+down*2]])],fn:g=>{stroke(g,[[e[0]-nx*s*aw,e[1]-ny*s*aw],[e[0]+nx*s*aw*.5-sw*4,e[1]+down*.6],[e[0]+nx*s*aw*.5-sw*10-4,e[1]+down*1.25]],aw*.42,far?shade(P.trim,.22):P.trim,{prof:()=>1})}})}
    else{limb(g,sh,el,aw*1.16,aw*.92,c);limb(g,el,ha,aw*.96,aw*.76,c);if(fit.cuff!==0){const a=[lerp(el[0],ha[0],.62),lerp(el[1],ha[1],.62)];limb(g,a,ha,aw*1.02,aw*1.02,far?shade(P.trim,.22):P.trim,{flat:1})}}
    if(fit.bracer){const a=[lerp(el[0],ha[0],.18),lerp(el[1],ha[1],.18)];limb(g,a,ha,aw*1.12,aw*.94,far?shade(fit.bracer,.2):fit.bracer,{flat:1})}
    const a=Math.atan2(ha[1]-el[1],ha[0]-el[0]),r=B.hand*Math.sqrt(wm)*(fem?.86:1);g.save();g.translate(...ha);g.rotate(a);const hc=gl||sk;
    cel(g,spl([[-r*.5,-r*.62],[r*.5,-r*.86],[r*1.15,-r*.3],[r*1.1,r*.5],[r*.4,r*.86],[-r*.5,r*.62]]),hc,{sh:[ell(r*.2,r*.9,r*1.2,r*.6)]});stroke(g,[[r*.35,-r*.8],[r*.95,-r*.1]],B.lw*.9,ink(hc));g.restore()};
  const pad=(sh,far)=>{if(!fit.pad)return;const s=k**.72,c=far?shade(P.metal,.22):P.metal;g.save();g.translate(...sh);g.rotate(rad(ln+(far?8:-8)));for(let i=(fit.pad>1?2:0);i>=0;i--){const y=i*9*s,w=(19-i*1.5)*s*Math.sqrt(wm);cel(g,spl([[-w,6*s+y,1],[-w*.86,-9*s+y],[0,-15*s+y],[w*.86,-9*s+y],[w,6*s+y,1],[0,3*s+y]]),c,{sh:[spl([[2,-20*s+y],[w*1.2,-10*s+y],[w*1.2,12*s+y],[4,10*s+y]])],hi:[ell(-w*.42,-6*s+y,4*s,2.4*s,-.5)]});stroke(g,[[-w,6*s+y],[0,3*s+y],[w,6*s+y]],3*s,P.trim,{prof:()=>1})}g.restore()};
  // far side first
  const wf=()=>{if(d.weaponF)atHand(g,d,d.weaponF,haF,po.wf??po.wa??0,B,J,po,true)},wn=()=>{if(d.weapon)atHand(g,d,d.weapon,haN,po.wa??0,B,J,po,false)};
  if(po.weaponBack)wn();
  if(!po.farFront){wf();arm(shF,elF,haF,true);pad(shF,true)}
  if(fit.legs==='hakama'){[[knF,anF,1],[knN,anN,0]].forEach(([kn,an,f])=>leg(f?lF:lN,kn,an,f));hak(lF,knF,anF,true);hak(lN,knN,anN,false)}
  else{leg(lF,knF,anF,true);leg(lN,knN,anN,false)}
  if(fit.legs==='robe')robeSkirt(g,d,J,B);
  if(fit.legs==='skirt')skirt(g,d,J,B);
  // neck
  {const nw=B.head*(fem?(tall?42:30):(tall?60:40))*Math.sqrt(wm);limb(g,up(hip,1,-B.torso*.84),[nk[0]+1,nk[1]-10*B.head],nw,nw*.94,shade(S,.2))}
  inT(()=>torso(g,d,J,B));
  if(fit.flaps)flaps(g,d,J,B);
  if(d.scarf)scarf(g,d,J,B);
  headT(()=>drawHead(g,d,{exp:po.exp,sw}));
  if(po.farFront){wf();arm(shF,elF,haF,true);pad(shF,true)}
  if(d.over)d.over(g,d,J,po);
  if(!po.weaponBack&&!po.weaponOver)wn();
  arm(shN,elN,haN,false);pad(shN,false);
  if(po.weaponOver)wn();
  if(d.front)d.front(g,d,J,po);
  return J}
function torso(g,d,J,B){const P=d.pal,f=d.fit,{SW,WW,HW,k}=J,T=B.torso,fem=d.fem,S=d.skinc,r=k;
  const body=spl([[-HW,4],[-WW,-T*.4],[-SW*(fem?.92:.98),-T*.74],[-SW*.96,-T*.9],[-SW*.42,-T*1.0],[SW*.44,-T*1.0],[SW*.94,-T*.9],[SW*(fem?1.0:.98),-T*.7],[WW,-T*.4],[HW,4]]);
  const base=f.top==='bare'?S:(f.top==='haori'||f.top==='coat')?(P.inner||'#33293f'):P.main;
  cel(g,body,base,{fn:g=>{
    g.fillStyle=shade(base,.24);g.fill(spl([[SW*.3,-T*1.1],[WW*.35,-T*.5],[HW*.5,8],[HW*2,8],[SW*2,-T*1.1]]));
    if(fem&&f.top!=='armor'){g.fillStyle=shade(base,.2);g.fill(spl([[-SW*.8,-T*.62],[-SW*.1,-T*.54],[SW*.5,-T*.57],[SW*1.1,-T*.66],[SW,-T*.46],[0,-T*.45],[-SW*.7,-T*.5]]))}
    if(f.top==='bare'){const w=f.wrapc||'#f2ead9';g.fillStyle=w;g.fillRect(-SW*2,-T*.62,SW*4,T*.62+10);for(let i=0;i<5;i++)stroke(g,[[-SW*1.1,-T*(.08+i*.11)],[0,-T*(.05+i*.11)],[SW*1.1,-T*(.09+i*.11)]],2.4,shade(w,.35));stroke(g,[[-SW*.5,-T*.7],[0,-T*.67],[SW*.6,-T*.72]],2.4,shade(S,.4))}
  }});
  const V=(c1,c2,w,dp=.52)=>{ // crossed kimono collar
    const skin=spl([[-SW*.36,-T*1.04,1],[SW*.42,-T*1.04,1],[SW*.06,-T*(1-dp*.6),1]]);g.save();g.clip(body);g.fillStyle=shade(S,.12);g.fill(skin);g.restore();
    const col=(a,b,c)=>{const l=[[a[0]-w*.5,a[1]],[b[0]-w*.5,b[1]],[b[0]+w*.5,b[1]+w*.5],[a[0]+w*.5,a[1]]];cel(g,poly(l),c,{sh:[poly([[a[0]+w*.1,a[1]],[b[0]+w*.1,b[1]],[b[0]+w,b[1]+w],[a[0]+w,a[1]]])]})};
    col([SW*.42,-T*1.02],[-SW*.16,-T*(1-dp)],c2);col([-SW*.4,-T*1.02],[SW*.32,-T*(1-dp*1.12)],c1)};
  const obi=(h=.24,y=.12)=>{cel(g,spl([[-WW*1.14,-T*(y+h),1],[0,-T*(y+h-.03)],[WW*1.14,-T*(y+h),1],[HW*1.06,-T*y,1],[0,-T*(y-.05)],[-HW*1.06,-T*y,1]]),P.sash,{sh:[poly([[WW*.35,-T],[WW*3,-T],[WW*3,9],[WW*.5,9]])]});
    stroke(g,[[-WW*1.12,-T*(y+h*.55)],[0,-T*(y+h*.5-.03)],[WW*1.12,-T*(y+h*.55)]],4*r,P.trim,{prof:()=>1});};
  if(f.top==='haori'||f.top==='coat'){
    if(f.top==='haori'){V(P.trim,P.trim,8*r);obi()}else{for(let i=0;i<4;i++)cel(g,ell(SW*.12,-T*(.3+i*.15),2.6*r),P.metal,{lw:.6});cel(g,poly([[-HW*1.04,-T*.1],[HW*1.04,-T*.1],[HW*1.04,2],[-HW*1.04,2]]),P.sash);cel(g,poly([[-2*r,-T*.11],[10*r,-T*.11],[10*r,3],[-2*r,3]]),P.metal,{lw:.8})}
    const m=P.main;cel(g,spl([[-HW*1.12,6,1],[-WW*1.2,-T*.4],[-SW*1.03,-T*.76],[-SW,-T*.92],[-SW*.42,-T*1.03,1],[-SW*.34,-T*.7],[-WW*.5,-T*.34],[-HW*.42,6,1]]),m,{sh:[spl([[-WW*.8,-T*.6],[-WW*.62,-T*.2],[-HW*.7,10],[0,10],[0,-T]])]});
    cel(g,spl([[HW*1.12,6,1],[WW*1.2,-T*.4],[SW*1.03,-T*.72],[SW,-T*.92],[SW*.46,-T*1.03,1],[SW*.56,-T*.7],[WW*.8,-T*.34],[HW*.72,6,1]]),shade(m,.2));
    stroke(g,[[-SW*.4,-T*1.02],[-SW*.32,-T*.7],[-WW*.48,-T*.34],[-HW*.42,5]],6*r,P.trim,{prof:()=>1});stroke(g,[[SW*.45,-T*1.02],[SW*.55,-T*.7],[WW*.78,-T*.34],[HW*.72,5]],5*r,shade(P.trim,.15),{prof:()=>1});
    if(f.top==='coat'){cel(g,spl([[-SW*.62,-T*.96,1],[-SW*.5,-T*1.16,1],[-SW*.05,-T*.98],[-SW*.3,-T*.82,1]]),m);cel(g,spl([[SW*.66,-T*.96,1],[SW*.54,-T*1.16,1],[SW*.12,-T*.98],[SW*.42,-T*.8,1]]),shade(m,.2))}}
  if(f.top==='kimono'){V(P.trim,light(P.trim,.2),9*r);obi(.27,.13)}
  if(f.top==='jacket'){const c=P.trim;cel(g,spl([[-SW*.44,-T*.95,1],[-SW*.4,-T*1.1,1],[2,-T*1.03],[SW*.46,-T*1.1,1],[SW*.48,-T*.95,1],[SW*.06,-T*.87]]),shade(P.main,.15));stroke(g,[[-SW*.42,-T*1.08],[2,-T*1.01],[SW*.46,-T*1.08]],3.4*r,c,{prof:()=>1});
    stroke(g,[[SW*.08,-T*.88],[WW*.18,-T*.4],[HW*.18,4]],3*r,c,{prof:()=>1});for(let i=0;i<3;i++)for(const q of [-.24,.38])cel(g,ell(SW*q,-T*(.72-i*.15),3*r),P.metal,{lw:.7});
    cel(g,poly([[-HW*1.03,-T*.17],[HW*1.0,-T*.17],[HW*1.05,-T*.02],[-HW*1.06,-T*.02]]),P.sash);cel(g,poly([[-1*r,-T*.19],[13*r,-T*.19],[13*r,0],[-1*r,0]]),P.metal,{lw:.8})}
  if(f.top==='armor'){const m=P.metal;cel(g,spl([[-WW*1.1,-T*.32,1],[-SW*.98,-T*.62],[-SW*.8,-T*.9,1],[0,-T*.84],[SW*.84,-T*.9,1],[SW*.98,-T*.62],[WW*1.1,-T*.32,1],[2,-T*.24]]),m,{sh:[spl([[SW*.16,-T],[SW*.2,-T*.5],[WW*.3,-T*.2],[SW*2,-T*.2],[SW*2,-T]])],hi:[spl([[-SW*.72,-T*.78],[-SW*.5,-T*.8],[-SW*.58,-T*.5],[-SW*.74,-T*.52]])]});stroke(g,[[-SW*.8,-T*.88],[0,-T*.82],[SW*.84,-T*.88]],5*r,P.trim,{prof:()=>1});cel(g,ell(SW*.1,-T*.58,8*r),P.acc,{hi:[ell(SW*.1-3*r,-T*.6,3*r)]});
    for(let i=0;i<2;i++)cel(g,spl([[-HW*(1.02+i*.05),-T*(.3-i*.14),1],[0,-T*(.25-i*.14)],[HW*(1.02+i*.05),-T*(.3-i*.14),1],[HW*(1.08+i*.05),-T*(.13-i*.14),1],[0,-T*(.08-i*.14)],[-HW*(1.08+i*.05),-T*(.13-i*.14),1]]),i?shade(P.main,.1):P.main)}
  if(f.top==='bare'){const m=P.main;for(const s of [-1,1])cel(g,spl([[s*HW*1.1,4,1],[s*WW*1.22,-T*.4],[s*SW*1.03,-T*.78],[s*SW*.6,-T*1.0,1],[s*SW*.44,-T*.6],[s*WW*.75,-T*.2],[s*HW*.72,6,1]]),s>0?shade(m,.2):m);obi(.16,.0)}
  if(f.bell){const y=-T*.16;stroke(g,[[-WW*.2,y-6*r],[-WW*.24,y+8*r]],3*r,P.acc,{prof:()=>1});bellIcon(g,-WW*.25,y+16*r,9*r,'#f4c64e')}
  if(f.brooch)cel(g,ell(4*r,-T*.9,6*r),f.brooch,{hi:[ell(2*r,-T*.92,2*r)]})}
function bellIcon(g,x,y,s,c){g.save();g.translate(x,y);const l=g.LW;g.LW*=.8;cel(g,ell(0,s*.86,s*.26),shade(c,.4));cel(g,spl([[-s*.95,s*.72,1],[-s*.62,s*.2],[-s*.55,-s*.55],[0,-s],[s*.55,-s*.55],[s*.62,s*.2],[s*.95,s*.72,1],[0,s*.86]]),c,{sh:[spl([[s*.1,-s*1.2],[s*.2,s],[s*1.2,s],[s*1.2,-s]])],hi:[ell(-s*.28,-s*.3,s*.12,s*.38,.1)]});g.LW=l;g.restore()}
function skirt(g,d,J,B){const {hip,HW,WW,k,sw,up,knN,knF}=J,P=d.pal,L=B.th*(d.fit.skirtL||.62),c=P.pants,n=7,a=up(hip,-WW*1.05,-B.torso*.14),b=up(hip,WW*1.05,-B.torso*.14);
  const x0=Math.min(a[0]-HW*.72,lerp(hip[0],knN[0],.8)-HW*.9)-4,x1=Math.max(b[0]+HW*.7,lerp(hip[0],knF[0],.8)+HW*.8)+4,y=hip[1]+L,pts=[[...a,1]];const bt=[];
  for(let i=0;i<=n;i++){const t=i/n;bt.push([lerp(x0,x1,t)+sw*9,y+Math.sin(t*Math.PI)*7*k+(i%2?-4*k:3*k),1])}
  cel(g,spl([[...a,1],[lerp(a[0],x0,.7),lerp(a[1],y,.5)],...bt,[lerp(b[0],x1,.7),lerp(b[1],y,.5)],[...b,1]]),c,{fn:g=>{for(let i=0;i<n;i++){const t=i/n;if(i%2)continue;g.fillStyle=shade(c,.26);g.fill(poly([[lerp(a[0],b[0],t+.06),a[1]],[bt[i][0],bt[i][1]+9],[bt[i+1][0],bt[i+1][1]+9]]))}stroke(g,bt.map(q=>[q[0],q[1]-7*k]),4*k,P.trim,{prof:()=>1})}})}
function robeSkirt(g,d,J,B){const {hip,HW,WW,k,sw,up,anN,anF,knN,knF}=J,P=d.pal,c=P.pants,a=up(hip,-WW*1.05,-B.torso*.13),b=up(hip,WW*1.05,-B.torso*.13);
  const y=Math.max(anN[1],anF[1])-(d.fit.robeUp||2)*k,x0=Math.min(anN[0],hip[0]-HW)-HW*.85+sw*10,x1=Math.max(anF[0],hip[0]+HW)+HW*.75+sw*7,m=lerp(x0,x1,.62);
  cel(g,spl([[...a,1],[Math.min(knN[0],hip[0])-HW*.98,lerp(a[1],y,.45)],[x0,y,1],[lerp(x0,x1,.3),y+6*k],[m,y+2*k,1],[x1,y,1],[Math.max(knF[0],hip[0])+HW*.92,lerp(a[1],y,.45)],[...b,1]]),c,{fn:g=>{g.fillStyle=shade(c,.24);g.fill(spl([[b[0]-WW*.5,b[1]],[lerp(hip[0],m,.7)+4,lerp(a[1],y,.5)],[m,y+20],[x1+40,y+20],[x1+40,b[1]]]));
    stroke(g,[[a[0]+WW*.9,a[1]],[lerp(hip[0],m,.6),lerp(a[1],y,.5)],[m,y+3*k]],7*k,P.trim,{prof:()=>1});stroke(g,[[x0,y-3*k],[lerp(x0,x1,.3),y+2*k],[m,y-1*k],[x1,y-3*k]],8*k,P.trim,{prof:()=>1});
    for(const q of [.18,.34])stroke(g,[[lerp(a[0],b[0],q),a[1]+20*k],[lerp(x0,x1,q*.9),lerp(a[1],y,.6)],[lerp(x0,x1,q*.8),y]],3.4*k,shade(c,.32))}})}
function tails(g,d,J,B){const {hip,HW,WW,k,sw,up}=J,P=d.pal,c=shade(P.main,.18),L=(B.th+B.sh)*(d.fit.tails===true?.72:d.fit.tails),a=up(hip,-WW*1.1,-B.torso*.3),b=up(hip,WW*1.1,-B.torso*.3),w=HW*.9;
  const lift=Math.abs(sw)*6;cel(g,spl([[...a,1],[a[0]-w*.7,lerp(a[1],hip[1]+L,.5)],[a[0]-w*1.05+sw*20,hip[1]+L-lift,1],[hip[0]-4+sw*12,hip[1]+L*.9,1],[b[0]+w*.8+sw*12,hip[1]+L*.96,1],[b[0]+w*.4,lerp(b[1],hip[1]+L,.5)],[...b,1]]),c,{fn:g=>{stroke(g,[[a[0]-w*1.2+sw*20,hip[1]+L-lift-3*k],[hip[0]-4+sw*12,hip[1]+L*.9-3*k],[b[0]+w+sw*12,hip[1]+L*.96-3*k]],8*k,P.trim,{prof:()=>1});stroke(g,[[hip[0],hip[1]],[hip[0]-4+sw*12,hip[1]+L]],4,shade(c,.4))}})}
function flaps(g,d,J,B){const {hip,HW,WW,k,sw,up,knN,knF}=J,P=d.pal,L=B.th*(d.fit.flaps||.9);for(const s of [1,-1]){const c=s>0?shade(P.main,.2):P.main,a=up(hip,s*WW*1.14,-B.torso*.1),kn=s>0?knF:knN,x=lerp(hip[0]+s*HW,kn[0]+s*HW*.5,.75);
  cel(g,spl([[...a,1],[x+s*HW*.42,hip[1]+L*.5],[x+s*HW*.5+sw*10,hip[1]+L,1],[x-s*HW*.3+sw*8,hip[1]+L*1.06,1],[up(hip,s*WW*.35,0)[0],hip[1]+L*.4],[...up(hip,s*WW*.35,-B.torso*.1),1]]),c,{fn:g=>stroke(g,[[x+s*HW*.6+sw*10,hip[1]+L-3*k],[x-s*HW*.4+sw*8,hip[1]+L*1.06-3*k]],7*k,P.trim,{prof:()=>1})})}}
function cape(g,d,J,B){const {shN,shF,sw,k,hip}=J,c=d.cape.col,L=(B.torso+B.th+B.sh)*(d.cape.len||.8),n=5,x0=shN[0]-20*k+sw*34,x1=shF[0]+10*k+sw*18,y=shN[1]+L;const bt=[];
  for(let i=0;i<=n;i++){const t=i/n;bt.push([lerp(x0,x1,t),y+(i%2?9:-3)*k*(d.cape.rag?1.9:1)-Math.abs(sw)*8,d.cape.rag?1:0])}
  cel(g,spl([[shN[0]-2,shN[1]-6*k,1],[shN[0]-13*k+sw*10,shN[1]+L*.45],[...bt[0].slice(0,2),1],...bt.slice(1,-1),[...bt[n].slice(0,2),1],[shF[0]+9*k,shF[1]+L*.45],[shF[0]+3,shF[1]-6*k,1]]),c,{fn:g=>{g.fillStyle=d.cape.in||shade(c,.35);g.fill(spl([[hip[0]-16*k,shN[1]],[hip[0]-20*k+sw*14,hip[1]],[hip[0]-18*k+sw*24,y+30],[hip[0]+80*k,y+30],[hip[0]+70*k,shN[1]]]));for(let i=0;i<4;i++)stroke(g,[[lerp(shN[0],shF[0],i/4),shN[1]],[lerp(shN[0]-8*k,shF[0],i/4)+sw*12,hip[1]],[lerp(x0,x1,i/4+.05),y]],5*k,alpha(shade(c,.5),.6));if(d.cape.trim)stroke(g,bt.map(q=>[q[0],q[1]-5*k]),7*k,d.cape.trim,{prof:()=>1})}})}
function scarf(g,d,J,B){const {nk,k,sw,up,hip,SW}=J,c=d.scarf,y=up(hip,0,-B.torso*.97),r=k**.75;
  for(const [dx,dy,w] of [[-78,34,20],[-58,62,18]])lock(g,shade(c,.12),y[0]-SW*.4,y[1]+2,y[0]-SW*.4+(dx+sw*-26)*r,y[1]+(dy-Math.abs(sw)*20)*r+sw*8,w*r,-14*r,{root:.6});
  cel(g,spl([[y[0]-SW*.74,y[1]-3*r],[y[0]-SW*.3,y[1]-13*r],[y[0]+SW*.5,y[1]-12*r],[y[0]+SW*.8,y[1]-1*r],[y[0]+SW*.4,y[1]+12*r],[y[0]-SW*.4,y[1]+12*r]]),c,{sh:[spl([[y[0]-SW,y[1]+4*r],[y[0],y[1]+6*r],[y[0]+SW,y[1]-2*r],[y[0]+SW,y[1]+20*r],[y[0]-SW,y[1]+20*r]])],fn:g=>{stroke(g,[[y[0]-SW*.6,y[1]-1],[y[0],y[1]+3*r],[y[0]+SW*.7,y[1]-4*r]],2.6,shade(c,.45))}})}
/* ---------- WEAPONS (grip at origin, pointing up) ---------- */
function atHand(g,d,w,p,a,B,J,po,far){g.save();g.translate(p[0],p[1]);g.rotate(rad(a));const s=(B===CHIBI?1.12:1.62)*(w.s||1);g.scale(w.flip&&a<20?-s:s,s);const l=g.LW;g.LW=B.lw/s;WEAPON[w.t](g,w,d,J,po,far);g.LW=l;g.restore()}
const blade=(g,L,W,c,o={})=>{const cv=o.curve||0;cel(g,spl([[-W*.5,-10,1],[-W*.5+cv*.6,-L*.5],[cv*1.2+W*.4,-L,1],[W*.5+cv*.75,-L*.5],[W*.5,-10,1]]),c,{sh:[spl([[W*.02,-8,1],[cv*.72,-L*.5],[cv*1.2+W*.4,-L,1],[W+cv,-L*.5],[W,-8,1]])],shc:o.shc||shade(c,.28)})};
const WEAPON={
 katana(g,w){blade(g,w.L||104,w.W||9,w.c||'#e9eef8',{curve:10});if(w.glow){g.save();g.globalCompositeOperation='lighter';g.globalAlpha=.55;g.shadowColor=w.glow;g.shadowBlur=14;blade(g,w.L||104,w.W||9,w.glow,{curve:10});g.restore()}cel(g,ell(0,-9,9,4),w.g||'#d9a93d');cel(g,poly([[-3.6,-7],[3.6,-7],[3.6,20],[-3.6,20]]),w.h||'#3a2a55');for(let i=0;i<3;i++)stroke(g,[[-3,-3+i*8],[3,2+i*8]],2,'#f3e2b8',{prof:()=>1})},
 dagger(g,w){blade(g,54,10,w.c||'#dff3ea',{curve:7});cel(g,ell(0,-9,8,3.6),w.g||'#c99a35');cel(g,poly([[-3.2,-7],[3.2,-7],[3.2,12],[-3.2,12]]),w.h||'#2f3a4a');cel(g,ell(0,15,5),w.g||'#c99a35');if(w.rib)lock(g,w.rib,0,17,-16,42,8,5)},
 great(g,w){const L=w.L||146,W=w.W||25;cel(g,poly([[-W*.5,-14],[-W*.62,-L*.72],[W*.1,-L],[W*.56,-L*.78],[W*.5,-14]]),w.c||'#d8dbe8',{sh:[poly([[W*.02,-10],[W*.06,-L*.98],[W,-L*.8],[W,-10]])]});cel(g,poly([[-W*.16,-22],[-W*.18,-L*.66],[W*.14,-L*.7],[W*.16,-22]]),w.core||'#e2512f',{lw:.6});cel(g,spl([[-W*.95,-17,1],[0,-11],[W*.95,-17,1],[W*.6,-6],[-W*.6,-6]]),w.g||'#c8952f');cel(g,poly([[-4,-6],[4,-6],[4,30],[-4,30]]),w.h||'#40203a');cel(g,ell(0,33,7),w.g||'#c8952f')},
 hammer(g,w){cel(g,poly([[-4,-88],[4,-88],[4,46],[-4,46]]),w.h||'#6b4630');const c=w.c||'#8d95a6';cel(g,spl([[-40,-116,1],[40,-116,1],[45,-92],[40,-68,1],[-40,-68,1],[-45,-92]]),c,{sh:[poly([[-50,-86],[50,-86],[50,-60],[-50,-60]])]});cel(g,poly([[-30,-120],[-22,-120],[-22,-64],[-30,-64]]),w.g||'#d9a93d');cel(g,poly([[22,-120],[30,-120],[30,-64],[22,-64]]),w.g||'#d9a93d');cel(g,ell(0,-92,10),w.gem||'#ffb03a',{hi:[ell(-3,-95,3)]})},
 shield(g,w){g.save();g.translate(4,4);cel(g,spl([[-38,-56,1],[0,-66],[38,-56,1],[40,10],[0,64,1],[-40,10]]),w.c||'#59647e',{sh:[poly([[2,-80],[60,-80],[60,80],[2,80]])]});cel(g,spl([[-26,-44,1],[0,-51],[26,-44,1],[27,6],[0,44,1],[-27,6]]),w.in||'#39425c',{sh:[poly([[2,-80],[60,-80],[60,80],[2,80]])]});bellIcon(g,0,-6,19,w.g||'#e3b341');g.restore()},
 staff(g,w){cel(g,poly([[-3.2,-92],[3.2,-92],[3.2,64],[-3.2,64]]),w.h||'#7c4a36');g.save();g.strokeStyle=ink(w.g||'#f0c14d');g.lineWidth=10;g.beginPath();g.arc(0,-112,21,rad(130),rad(410));g.stroke();g.strokeStyle=w.g||'#f0c14d';g.lineWidth=5.4;g.stroke();g.restore();bellIcon(g,0,-108,12,w.g||'#f0c14d');for(const s of [-1,1])lock(g,w.rib||'#e2512f',s*4,-88,s*13-4,-52,8,s*4)},
 scythe(g,w){cel(g,poly([[-3.6,-112],[3.6,-112],[3.6,66],[-3.6,66]]),w.h||'#33284a');cel(g,spl([[-6,-116,1],[30,-128],[74,-110],[98,-66,1],[62,-92],[28,-98],[-4,-96,1]]),w.c||'#cfc6ea',{sh:[spl([[0,-100],[40,-104],[98,-60],[60,-80],[0,-90]])]});cel(g,ell(0,-106,9),w.gem||'#a24be0',{hi:[ell(-3,-109,3)]});lock(g,w.rib||'#7a2fb0',0,-90,-22,-50,9,6)},
 spear(g,w){cel(g,poly([[-3.2,-96],[3.2,-96],[3.2,78],[-3.2,78]]),w.h||'#2f4a66');cel(g,spl([[-6,-94,1],[-12,-112],[0,-150,1],[12,-112],[6,-94,1]]),w.c||'#e6f1f7',{sh:[poly([[0,-160],[30,-160],[30,-80],[0,-80]])]});cel(g,poly([[-9,-97],[9,-97],[7,-88],[-7,-88]]),w.g||'#d9a93d');for(const s of [-1,1])lock(g,w.rib||'#3bbf8f',s*3,-88,s*11-5,-56,9,s*4)},
 fan(g,w){const n=7,R=52;for(let i=0;i<n;i++){const a=rad(-64+i*18.6),b=a+rad(20);cel(g,poly([[0,0],[Math.sin(a)*R,-Math.cos(a)*R],[Math.sin(b)*R,-Math.cos(b)*R]]),i%2?(w.c||'#dff2ff'):shade(w.c||'#dff2ff',.16),{lw:.7})}g.save();g.strokeStyle=w.g||'#4aa8e0';g.lineWidth=6;g.beginPath();g.arc(0,0,R-6,rad(-154),rad(-17));g.stroke();g.restore();cel(g,ell(0,0,4.5),'#d9a93d');lock(g,w.rib||'#4aa8e0',0,2,-14,30,6,4)},
 bow(g,w,d,J,po){const c=w.c||'#c78a3c',dr=po.draw||0;g.save();g.strokeStyle='#fff6d8';g.lineWidth=1.8;g.beginPath();g.moveTo(-26,-76);g.lineTo(-26-dr*34,0);g.lineTo(-26,76);g.stroke();g.restore();for(const s of [-1,1])cel(g,spl([[-4,0,1],[2,s*26],[-10,s*58],[-28,s*80,1],[-20,s*56],[-7,s*24]]),c);cel(g,poly([[-7,-12],[5,-12],[5,12],[-7,12]]),w.g||'#e8c25a');if(dr>.1){cel(g,poly([[-26-dr*34,-1.6],[44,-1.6],[44,1.6],[-26-dr*34,1.6]]),'#ffe9a0',{lw:.5});cel(g,poly([[42,-6],[58,0],[42,6]]),'#fff3c0');}},
 flute(g,w){cel(g,poly([[-4,-46],[4,-46],[4,34],[-4,34]]),w.c||'#f4e2c0');for(let i=0;i<5;i++){g.fillStyle='#5a3a2a';g.fill(ell(0,-26+i*11,1.8))}cel(g,poly([[-5,-40],[5,-40],[5,-34],[-5,-34]]),w.g||'#e05c86');lock(g,w.rib||'#e05c86',0,34,-12,66,8,5)},
 parasol(g,w){cel(g,poly([[-2.6,-104],[2.6,-104],[2.6,34],[-2.6,34]]),w.h||'#6b3b2e');const n=6,R=60;for(let i=0;i<n;i++){const x0=lerp(-R,R,i/n),x1=lerp(-R,R,(i+1)/n);cel(g,spl([[0,-116,1],[lerp(0,x0,.75),-100],[x0,-66,1],[(x0+x1)/2,-71],[x1,-66,1],[lerp(0,x1,.75),-100]]),i%2?(w.c||'#f49ab4'):(w.c2||'#fff1ec'),{lw:.8})}cel(g,ell(0,-117,4),'#e8c25a')},
 fist(g,w,d,J,po,far){const c=far?shade(w.c||'#c23b2c',.2):(w.c||'#c23b2c');cel(g,spl([[-17,-16,1],[13,-20],[20,-4],[17,14],[-17,15,1]]),c,{sh:[ell(4,16,24,12)]});for(let i=0;i<3;i++)cel(g,poly([[14,-14+i*9],[27,-10+i*9],[14,-6+i*9]]),w.g||'#f1d27a',{lw:.8});cel(g,poly([[-19,-15],[-11,-16],[-11,16],[-19,15]]),w.g||'#f1d27a')},
 book(g,w){g.save();g.translate(6,-14);cel(g,poly([[-30,-16],[0,-10],[30,-16],[30,14],[0,20],[-30,14]]),w.c||'#2f5fa8');cel(g,spl([[-26,-20,1],[-12,-22],[0,-14,1],[0,14,1],[-12,7],[-26,9,1]]),'#fff8e6');cel(g,spl([[26,-20,1],[12,-22],[0,-14,1],[0,14,1],[12,7],[26,9,1]]),'#f1e6cf');for(let i=0;i<3;i++){stroke(g,[[-22,-14+i*7],[-5,-9+i*7]],1.8,'#6f86b0');stroke(g,[[22,-14+i*7],[5,-9+i*7]],1.8,'#6f86b0')}g.restore()},
 orb(g,w){g.save();g.translate(0,-30);glow(g,0,0,46,w.c||'#66d0ff',.7);cel(g,ell(0,0,17),w.c||'#66d0ff',{sh:[ell(8,9,17)],hi:[ell(-6,-6,5,4)]});g.strokeStyle=w.g||'#f0c14d';g.lineWidth=3.4;g.stroke(ell(0,0,29,8,-.35));g.restore()},
 threads(g,w,d,J,po,far){g.save();g.strokeStyle=alpha(w.c||'#e04a7a',.85);g.lineWidth=1.8;for(let i=0;i<5;i++){g.beginPath();g.moveTo(0,0);g.quadraticCurveTo(20+i*7,-36+i*18,58+i*5,-58+i*27);g.stroke()}g.restore();cel(g,ell(0,0,5),w.g||'#e8c25a')},
 bellw(g,w){bellIcon(g,0,26,24,w.c||'#f1f3ff')},
 axe(g,w){cel(g,poly([[-4,-100],[4,-100],[4,40],[-4,40]]),w.h||'#5a3b2a');cel(g,spl([[2,-104,1],[34,-118,1],[46,-84],[34,-50,1],[2,-66,1]]),w.c||'#a9b0bd',{sh:[spl([[2,-80],[50,-80],[40,-44],[2,-60]])]})}
};
/* ---------- POSES ---------- */
const mixPose=(a,b,t)=>{const o={};for(const k of new Set([...Object.keys(a),...Object.keys(b)])){const x=a[k]??(typeof b[k]==='number'?0:b[k]),y=b[k]??(typeof a[k]==='number'?0:a[k]);o[k]=Array.isArray(x)?x.map((v,i)=>lerp(v,y[i],t)):typeof x==='number'&&typeof y==='number'?lerp(x,y,t):(t<.5?x:y)}return o};
const STAND={nL:[-14,-16],fL:[16,6],lean:0};
const POSES={
 sword:{idle:{...STAND,lean:4,hy:5,nL:[-22,-30],fL:[28,2],nA:[-26,30],fA:[24,70],wa:62},wind:{lean:-12,hy:8,nL:[-26,-40],fL:[30,6],nA:[-120,-150],fA:[50,80],wa:-50,exp:'angry',sw:-.4},hit:{lean:22,hx:14,hy:16,nL:[-44,-58],fL:[52,-6],nA:[64,78],fA:[-46,-70],wa:112,exp:'shout',sw:-1.2},cast:{lean:-4,hy:6,nL:[-22,-28],fL:[26,4],nA:[152,172],fA:[-20,-50],wa:4,exp:'angry',sw:-.9},vic:{...STAND,nA:[148,168],fA:[-24,26],wa:14,exp:'happy',head:-3}},
 heavy:{idle:{...STAND,lean:6,hy:7,nL:[-26,-34],fL:[30,4],nA:[-8,64],fA:[14,60],wa:-48,weaponBack:0},wind:{lean:-16,hy:6,nL:[-24,-36],fL:[34,8],nA:[160,196],fA:[170,214],wa:-46,exp:'angry',sw:-.4},hit:{lean:30,hx:16,hy:20,nL:[-46,-62],fL:[54,-4],nA:[52,70],fA:[40,74],wa:122,exp:'shout',sw:-1.2},cast:{lean:-6,hy:4,nL:[-24,-30],fL:[26,4],nA:[146,170],fA:[-28,-40],wa:0,exp:'shout',sw:-.9},vic:{...STAND,nA:[-34,20],fA:[-10,96],wa:-62,exp:'happy',weaponBack:1}},
 dual:{idle:{...STAND,lean:10,hy:12,nL:[-32,-46],fL:[36,0],nA:[-40,40],fA:[36,96],wa:76,wf:40},wind:{lean:-6,hy:16,nL:[-34,-56],fL:[38,4],nA:[-96,-130],fA:[70,110],wa:-70,wf:20,exp:'angry',sw:-.4},hit:{lean:32,hx:22,hy:22,nL:[-56,-76],fL:[58,-8],nA:[78,92],fA:[-70,-90],wa:98,wf:-110,exp:'shout',sw:-1.3},cast:{lean:2,hy:10,nL:[-30,-42],fL:[32,2],nA:[118,150],fA:[-108,-140],wa:-30,wf:30,exp:'angry',sw:-.9},vic:{...STAND,nA:[-30,70],fA:[30,150],wa:30,wf:-14,exp:'happy',head:4}},
 staff:{idle:{...STAND,lean:0,hy:2,nA:[-44,14],fA:[14,40],wa:-3,nL:[-10,-12],fL:[13,4]},wind:{lean:-8,hy:4,nA:[-40,20],fA:[60,86],wa:-28,exp:'angry',sw:-.4,nL:[-14,-20],fL:[18,4]},hit:{lean:12,hx:8,hy:6,nA:[74,88],fA:[40,100],wa:38,exp:'shout',sw:-1,nL:[-24,-34],fL:[30,2]},cast:{lean:-5,nA:[136,162],fA:[104,140],wa:4,exp:'closed',sw:-1,nL:[-10,-14],fL:[14,4]},vic:{...STAND,nA:[-50,10],fA:[60,156],wa:-6,exp:'happy',head:-5}},
 spear:{idle:{...STAND,lean:6,hy:9,nL:[-28,-38],fL:[32,2],nA:[-34,34],fA:[30,72],wa:66},wind:{lean:-10,hy:12,nL:[-30,-48],fL:[36,6],nA:[-84,-60],fA:[60,86],wa:82,exp:'angry',sw:-.4},hit:{lean:26,hx:20,hy:18,nL:[-52,-68],fL:[56,-6],nA:[74,88],fA:[-40,-60],wa:92,exp:'shout',sw:-1.3},cast:{lean:-4,hy:4,nL:[-22,-28],fL:[26,4],nA:[150,172],fA:[-30,-44],wa:52,exp:'angry',sw:-.9},vic:{...STAND,nA:[-18,40],fA:[-12,102],wa:3,exp:'happy'}},
 bow:{idle:{...STAND,lean:2,hy:4,nA:[-10,46],fA:[30,56],wa:0,wf:14,nL:[-16,-20],fL:[20,4]},wind:{lean:-5,hy:6,nL:[-22,-28],fL:[28,4],nA:[62,108],fA:[88,92],wf:0,draw:1,exp:'angry',sw:-.3,farFront:0},hit:{lean:-9,hy:6,nL:[-24,-30],fL:[30,4],nA:[-54,-96],fA:[90,94],wf:-6,draw:0,exp:'angry',sw:-1},cast:{lean:-14,hy:6,nL:[-22,-28],fL:[28,4],nA:[92,140],fA:[124,128],wf:-36,draw:1,exp:'angry',sw:-.9},vic:{...STAND,nA:[-20,150],fA:[20,40],wf:20,exp:'happy',head:-4}},
 fist:{idle:{...STAND,lean:8,hy:11,nL:[-30,-42],fL:[34,2],nA:[-24,96],fA:[36,120],wa:0,wf:0},wind:{lean:-14,hy:12,nL:[-28,-46],fL:[36,8],nA:[-86,10],fA:[60,110],wa:0,wf:0,exp:'angry',sw:-.4},hit:{lean:26,hx:24,hy:18,nL:[-54,-70],fL:[56,-6],nA:[84,90],fA:[-40,60],wa:0,wf:0,exp:'shout',sw:-1.3},cast:{lean:-6,hy:10,nL:[-30,-40],fL:[32,2],nA:[-60,-170],fA:[60,170],wa:0,wf:0,exp:'shout',sw:-1},vic:{...STAND,nA:[150,174],fA:[-30,60],wa:0,wf:0,exp:'happy'}},
 magic:{idle:{...STAND,lean:0,hy:2,nA:[-16,34],fA:[28,92],wa:20,wf:0,nL:[-10,-12],fL:[13,4]},wind:{lean:-9,hy:4,nA:[-60,-20],fA:[40,120],wa:-30,wf:0,exp:'angry',sw:-.4,nL:[-14,-20],fL:[18,4]},hit:{lean:12,hx:8,hy:5,nA:[80,92],fA:[60,88],wa:84,wf:0,exp:'angry',sw:-1,nL:[-24,-32],fL:[28,2]},cast:{lean:-6,nA:[120,150],fA:[96,140],wa:20,wf:0,exp:'closed',sw:-1.1,nL:[-10,-14],fL:[14,4]},vic:{...STAND,nA:[-20,120],fA:[30,130],wa:-10,wf:0,exp:'happy',head:-5}},
};
const HURT={lean:-20,hx:-10,hy:8,nL:[-8,-34],fL:[34,16],nA:[-10,46],fA:[34,70],exp:'pain',sw:.8,head:-8};
const KNEEL={lean:26,hy:50,nL:[4,-88],fL:[72,-14],nA:[24,18],fA:[26,10],exp:'down',sw:.1,head:16,hdy:4};
const FALLEN={lean:44,hy:60,nL:[16,-90],fL:[56,-54],nA:[40,30],fA:[30,16],exp:'down',sw:.1,head:22,hdy:6};
const ease=t=>t<.5?2*t*t:1-2*(1-t)*(1-t);
const ANIMS={idle:8,attack:7,cast:6,hurt:2,defeat:3,victory:6};
function animPose(d,an,i){const S=POSES[d.stance]||POSES.sword,I={...S.idle,...(d.idleP||{})},br=(p,ph,a=1)=>{const s=Math.sin(ph*TAU),c=Math.cos(ph*TAU);return{...p,hy:(p.hy||0)+s*2.4*a+2.4,hdy:(p.hdy||0)-s*1.4,lean:(p.lean||0)+c*1.0*a,nA:[p.nA[0]-s*3*a,p.nA[1]-s*4*a],fA:[p.fA[0]+s*2.5*a,p.fA[1]+c*4*a],sw:(p.sw||0)-.28+Math.sin((ph-.18)*TAU)*.24}};
  const n=ANIMS[an];
  if(an==='idle')return br(I,i/n);
  if(an==='attack')return[mixPose(I,S.wind,.6),S.wind,mixPose(S.wind,S.hit,.55),S.hit,{...S.hit,sw:-.5,lean:S.hit.lean+2},mixPose(S.hit,I,.45),mixPose(S.hit,I,.82)][i];
  if(an==='cast'){const c=S.cast;return[mixPose(I,c,.35),mixPose(I,c,.8),c,{...c,sw:c.sw-.25,hy:(c.hy||0)-3},{...c,sw:c.sw+.2},mixPose(c,I,.6)][i]}
  if(an==='hurt')return[{...HURT,wa:I.wa,wf:I.wf},mixPose({...HURT,wa:I.wa,wf:I.wf},I,.4)][i];
  if(an==='defeat')return[{...mixPose({...HURT,wa:I.wa,wf:I.wf},{...KNEEL,wa:100,wf:100},.5),exp:'pain'},{...KNEEL,wa:104,wf:100},{...FALLEN,wa:106,wf:104}][i];
  if(an==='victory')return br({...I,...S.vic},i/n,1.2)}

const FIELD={sword:{wa:-146,nA:[-16,6]},heavy:{wa:-38,nA:[-6,74]},dual:{wa:-150,wf:150,nA:[-20,2],fA:[16,26]},staff:{wa:-4,nA:[-32,22]},spear:{wa:-7,nA:[-30,20]},bow:{wf:10,fA:[20,40]},fist:{},magic:{fA:[18,74]}};
function fieldPose(d,walk,t){const b={lean:1,hy:0,nL:[-6,-8],fL:[9,3],nA:[-15,8],fA:[12,24],wa:-150,wf:0,...FIELD[d.stance],...(d.fieldP||{})},s=Math.sin(t*TAU),c=Math.cos(t*TAU);
  if(!walk)return{...b,hy:1.5+s*1.5,hdy:-s*.8,sw:-.12+Math.sin((t-.2)*TAU)*.16,fA:[b.fA[0]+s*1.5,b.fA[1]+s*2]};
  const L=q=>{const a=Math.sin(q*TAU)*27,k=Math.max(0,Math.cos(q*TAU))*42+6;return[a+4,a-k+8]};
  return{...b,lean:6,hy:-Math.abs(c)*5+4,nL:L(t),fL:L(t+.5),nA:[b.nA[0]-s*7,b.nA[1]-s*6],fA:[14+s*22,34+s*22],sw:-.75+Math.sin(t*2*TAU)*.14}}
// painterly finish: soft form light, muted palette, cloth grain
function paint(cv,o={}){const w=cv.width,h=cv.height,[c,g]=mk(w,h);g.filter=`saturate(${o.sat??.84}) contrast(1.07)`;g.drawImage(cv,0,0);g.filter='none';
  g.globalCompositeOperation='source-atop';g.fillStyle=linG(g,0,h*.05,0,h,[[0,'rgba(255,236,205,.16)'],[.35,'rgba(255,236,205,0)'],[.6,'rgba(20,12,40,0)'],[1,'rgba(20,12,40,.4)']]);g.fillRect(0,0,w,h);
  // blurred self-overlay gives the edges a painted roll-off
  g.globalAlpha=.4;g.globalCompositeOperation='soft-light';const [b,bg]=mk(w,h);bg.filter=`blur(${(o.blur||w/90)}px)`;bg.drawImage(cv,0,0);bg.globalCompositeOperation='destination-in';bg.filter='none';bg.drawImage(cv,0,0);g.drawImage(b,0,0);
  g.globalAlpha=1;g.globalCompositeOperation='source-atop';const r=rng(7);for(let i=0;i<w*h/160;i++){g.fillStyle=r()<.5?'rgba(255,240,220,.05)':'rgba(10,0,25,.07)';const x=r()*w,y=r()*h;g.fillRect(x,y,1+r()*2,2+r()*7)}
  return c}
