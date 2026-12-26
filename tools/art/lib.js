// Shared vector drawing helpers. Runs inside a browser page (Canvas2D).
const TAU=Math.PI*2, rad=d=>d*Math.PI/180;
function rng(seed){let s=seed>>>0||1;return()=>{s=(s+0x6D2B79F5)|0;let t=Math.imul(s^s>>>15,1|s);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
const lerp=(a,b,t)=>a+(b-a)*t, clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
function hex(c){if(Array.isArray(c))return c;c=c.replace('#','');if(c.length===3)c=[...c].map(x=>x+x).join('');return[0,2,4].map(i=>parseInt(c.substr(i,2),16))}
const rgb=a=>'#'+a.map(v=>clamp(Math.round(v),0,255).toString(16).padStart(2,'0')).join('');
const mix=(a,b,t)=>{a=hex(a);b=hex(b);return rgb(a.map((v,i)=>lerp(v,b[i],t)))};
const alpha=(c,a)=>{c=hex(c);return`rgba(${c[0]},${c[1]},${c[2]},${a})`};
const SH='#2b1a5e', INK='#231327';
// cel shadow: darker and hue-shifted towards violet
const shade=(c,k=.34)=>{const h=hex(c);return mix(rgb(h.map((v,i)=>v*(1-k*[.9,1.05,.7][i]))),SH,k*.35)};
const light=(c,k=.35)=>mix(c,'#fff6e0',k);
const ink=(c,k=.8)=>mix(shade(c,.6),INK,k);
// smooth path through points; a point with third value 1 is a sharp corner
function spl(pts,closed=true,ten=.5,path){
  const p=path||new Path2D(),n=pts.length,at=i=>closed?pts[(i+n)%n]:pts[clamp(i,0,n-1)];
  p.moveTo(pts[0][0],pts[0][1]);const m=closed?n:n-1;
  for(let i=0;i<m;i++){const a=at(i-1),b=at(i),c=at(i+1),d=at(i+2),k=ten/3*1;
    const t1=b[2]?[(c[0]-b[0])*.6,(c[1]-b[1])*.6]:[c[0]-a[0],c[1]-a[1]];
    const t2=c[2]?[(c[0]-b[0])*.6,(c[1]-b[1])*.6]:[d[0]-b[0],d[1]-b[1]];
    p.bezierCurveTo(b[0]+t1[0]*k,b[1]+t1[1]*k,c[0]-t2[0]*k,c[1]-t2[1]*k,c[0],c[1]);}
  if(closed)p.closePath();return p}
function poly(pts,closed=true){const p=new Path2D();pts.forEach((q,i)=>i?p.lineTo(q[0],q[1]):p.moveTo(q[0],q[1]));if(closed)p.closePath();return p}
function ell(x,y,rx,ry=rx,rot=0){const p=new Path2D();p.ellipse(x,y,Math.max(rx,.01),Math.max(ry,.01),rot,0,TAU);return p}
// fill + clipped cel shading + outline
function cel(g,path,col,o={}){
  g.save();g.fillStyle=o.grad||col;g.fill(path);
  if(o.sh||o.hi||o.fn){g.save();g.clip(path);
    for(const s of o.sh||[]){g.fillStyle=o.shc||shade(col);g.fill(s)}
    for(const s of o.hi||[]){g.fillStyle=o.hic||light(col);g.fill(s)}
    if(o.fn)o.fn(g);g.restore()}
  if(o.lw!==0){g.strokeStyle=o.line||ink(col);g.lineWidth=(o.lw||1)*g.LW;g.lineJoin=o.join||'round';g.lineCap='round';g.stroke(path)}
  g.restore()}
// tapered ink stroke along points
function stroke(g,pts,w,col,o={}){
  const s=[],n=22;const at=t=>{const f=t*(pts.length-1),i=Math.min(pts.length-2,Math.floor(f)),u=f-i,q=k=>pts[clamp(k,0,pts.length-1)];
    const c=j=>{const a=q(i-1)[j],b=q(i)[j],d=q(i+1)[j],e=q(i+2)[j];return .5*((2*b)+(-a+d)*u+(2*a-5*b+4*d-e)*u*u+(-a+3*b-3*d+e)*u*u*u)};return[c(0),c(1)]};
  const L=[],R=[];for(let i=0;i<=n;i++){const t=i/n,a=at(Math.max(0,t-.02)),b=at(Math.min(1,t+.02)),c=at(t);const dx=b[0]-a[0],dy=b[1]-a[1],l=Math.hypot(dx,dy)||1;
    const prof=o.prof?o.prof(t):Math.pow(Math.sin(Math.PI*clamp(t*(o.end?.9:1)+(o.start?.0:0),0,1)),.7);const h=w*.5*Math.max(prof,.04);L.push([c[0]-dy/l*h,c[1]+dx/l*h]);R.unshift([c[0]+dy/l*h,c[1]-dx/l*h])}
  g.fillStyle=col;g.fill(poly(L.concat(R)))}
// hair lock / flame / ribbon: tapered from root to tip with bend
function lockPath(x0,y0,x1,y1,w,bend=0,o={}){
  const dx=x1-x0,dy=y1-y0,l=Math.hypot(dx,dy)||1,nx=-dy/l,ny=dx/l,cx=(x0+x1)/2+nx*bend,cy=(y0+y1)/2+ny*bend;
  const L=[],R=[],n=7;for(let i=0;i<=n;i++){const t=i/n,a=(1-t)*(1-t),b=2*t*(1-t),c=t*t,x=a*x0+b*cx+c*x1,y=a*y0+b*cy+c*y1;
    const tx=2*(1-t)*(cx-x0)+2*t*(x1-cx),ty=2*(1-t)*(cy-y0)+2*t*(y1-cy),m=Math.hypot(tx,ty)||1;
    const p=(o.root??.75)+(1-(o.root??.75))*Math.sin(Math.min(1,t/.4)*Math.PI/2);const h=w*.5*p*(t<.4?1:Math.pow(1-(t-.4)/.6,.8));
    L.push([x-ty/m*h,y+tx/m*h]);R.unshift([x+ty/m*h,y-tx/m*h])}
  L[n]=[x1,y1,1];R.shift();L[0][2]=1;R[R.length-1][2]=1;return spl(L.concat(R))}
function lock(g,col,x0,y0,x1,y1,w,bend=0,o={}){
  const p=lockPath(x0,y0,x1,y1,w,bend,o);const s=lockPath(x0+w*.28,y0,x1+w*.12,y1,w*.72,bend,o);
  cel(g,p,col,{sh:o.flat?[]:[s],shc:shade(col,o.sk||.26),lw:o.lw,line:o.line})}
function linG(g,x0,y0,x1,y1,stops){const l=g.createLinearGradient(x0,y0,x1,y1);stops.forEach(([o,c])=>l.addColorStop(o,c));return l}
function radG(g,x,y,r,stops,r0=0){const l=g.createRadialGradient(x,y,r0,x,y,r);stops.forEach(([o,c])=>l.addColorStop(o,c));return l}
function mk(w,h){const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d');g.LW=3;return[c,g]}
function glow(g,x,y,r,c,a=1){g.save();g.globalCompositeOperation='lighter';g.fillStyle=radG(g,x,y,r,[[0,alpha(c,a)],[.35,alpha(c,a*.4)],[1,alpha(c,0)]]);g.fillRect(x-r,y-r,2*r,2*r);g.restore()}
// coloured rim light on the silhouette edge
function rim(cv,col,dx,dy,a,lw=1.1){const [m,h]=mk(cv.width,cv.height);const n=Math.hypot(dx,dy),ux=dx/n,uy=dy/n,L=n*lw;h.drawImage(cv,ux*L,uy*L);h.globalCompositeOperation='destination-in';h.drawImage(cv,0,0);h.globalCompositeOperation='destination-out';h.drawImage(cv,ux*L+dx,uy*L+dy);h.globalCompositeOperation='source-in';h.fillStyle=col;h.fillRect(0,0,m.width,m.height);
  const g=cv.getContext('2d');g.save();g.setTransform(1,0,0,1,0,0);g.globalCompositeOperation='source-atop';g.globalAlpha=a;g.drawImage(m,0,0);g.restore()}
