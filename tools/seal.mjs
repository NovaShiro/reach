// The seal of the court of the dead, for the Judge's great attack: assets/fx/seal.webp.
// Three pictures in one: red the outer ring (written by the first strike), green the inner wheel (the second), blue the scales in the middle (the third).
import{createRequire}from'module';import fs from'fs';import path from'path';import{fileURLToPath}from'url';
const{chromium}=createRequire(import.meta.url)('playwright');const R=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const b=await chromium.launch(),p=await b.newPage();
const url=await p.evaluate(()=>{
 const N=1024,mk=draw=>{const c=document.createElement('canvas');c.width=c.height=N*2;const g=c.getContext('2d');g.scale(2,2);g.translate(N/2,N/2);g.strokeStyle=g.fillStyle='#fff';g.lineCap='round';g.lineJoin='round';draw(g);const o=document.createElement('canvas');o.width=o.height=N;const h=o.getContext('2d');h.imageSmoothingQuality='high';h.drawImage(c,0,0,N,N);return h.getImageData(0,0,N,N).data};
 let s=7;const rnd=()=>(s=(s*16807)%2147483647)/2147483647,T=Math.PI*2;
 const ring=(g,r,w)=>{g.lineWidth=w;g.beginPath();g.arc(0,0,r,0,T);g.stroke()},at=(g,a,r,f)=>{g.save();g.rotate(a);g.translate(0,-r);f();g.restore()},line=(g,...q)=>{g.beginPath();g.moveTo(q[0],q[1]);for(let i=2;i<q.length;i+=2)g.lineTo(q[i],q[i+1]);g.stroke()};
 const taper=(g,x0,y0,x1,y1,w)=>{const a=Math.atan2(y1-y0,x1-x0),n=[-Math.sin(a)*w/2,Math.cos(a)*w/2];g.beginPath();g.moveTo(x0+n[0],y0+n[1]);g.lineTo(x1,y1);g.lineTo(x0-n[0],y0-n[1]);g.closePath();g.fill()};
 // letters of the dead: a stem, and strokes that leave it, cut with a chisel
 const glyph=(g,h,w)=>{g.lineWidth=h*.13;line(g,0,-h/2,0,h/2);const n=2+Math.floor(rnd()*2);for(let i=0;i<n;i++){const y=-h/2+h*(.1+.8*rnd()),d=rnd()<.5?-1:1,k=rnd();if(k<.45)line(g,0,y,d*w/2,y-h*.2);else if(k<.75)line(g,0,y,d*w/2,y,d*w/2,y+h*.22);else{g.beginPath();g.arc(d*w*.3,y,h*.10,0,T);g.stroke()}}if(rnd()<.35){g.beginPath();g.arc(0,-h*.66,h*.07,0,T);g.fill()}};
 const outer=mk(g=>{ring(g,498,7);ring(g,484,2);ring(g,404,2.5);ring(g,394,6);for(let i=0;i<180;i++)at(g,i*T/180,484,()=>{g.lineWidth=i%5?1.4:3;line(g,0,0,0,i%5?6:12)});
  for(let i=0;i<60;i++)if(i%10)at(g,i*T/60,443,()=>glyph(g,42,24));
  for(let i=0;i<6;i++)at(g,i*T/6,443,()=>{g.lineWidth=3;g.beginPath();g.arc(0,0,29,0,T);g.stroke();g.lineWidth=1.6;g.beginPath();g.arc(0,0,23,0,T);g.stroke();for(let k=0;k<4;k++){g.save();g.rotate(k*T/4);taper(g,0,-3,0,-22,9);g.restore()}});
  for(let i=0;i<12;i++)at(g,(i+.5)*T/12,394,()=>{taper(g,0,2,0,24,14);g.lineWidth=2;g.beginPath();g.arc(0,32,4,0,T);g.stroke()})});
 const wheel=mk(g=>{for(const q of[0,1,2]){g.save();g.rotate(q*T/12*1.0);g.lineWidth=q===1?5:3;const P=[];for(let i=0;i<4;i++){const a=i*T/4-T/4;P.push(Math.cos(a)*352,Math.sin(a)*352)}P.push(P[0],P[1]);line(g,...P);g.restore()}
  ring(g,352,2);ring(g,252,5);ring(g,240,1.8);for(let i=0;i<12;i++)at(g,i*T/12,352,()=>{g.beginPath();g.arc(0,0,7,0,T);g.fill()});
  for(let i=0;i<48;i++)at(g,(i+.5)*T/48,222,()=>glyph(g,20,11));ring(g,204,1.8);
  for(let i=0;i<12;i++)at(g,(i+.5)*T/12,296,()=>{g.lineWidth=2.4;g.beginPath();g.moveTo(0,-20);g.quadraticCurveTo(15,0,0,22);g.quadraticCurveTo(-15,0,0,-20);g.stroke();g.beginPath();g.arc(0,1,3.4,0,T);g.fill()})});
 const mid=mk(g=>{g.save();g.translate(0,8);const curve=(w,...q)=>{g.lineWidth=w;g.beginPath();g.moveTo(q[0],q[1]);for(let i=2;i<q.length;i+=6)g.bezierCurveTo(...q.slice(i,i+6));g.stroke()};
  taper(g,0,-96,0,168,17);taper(g,0,-96,0,-150,17);g.beginPath();g.arc(0,-96,13,0,T);g.fill();
  for(const d of[-1,1]){curve(8,0,-84,d*40,-108,d*80,-104,d*126,-82);curve(4,0,-70,d*40,-90,d*84,-88,d*122,-76);g.beginPath();g.arc(d*128,-80,6,0,T);g.fill();
   g.lineWidth=2;line(g,d*128,-78,d*92,28);line(g,d*128,-78,d*164,28);line(g,d*128,-78,d*128,28);
   g.beginPath();g.moveTo(d*128-46,28);g.quadraticCurveTo(d*128,84,d*128+46,28);g.closePath();g.lineWidth=5;g.stroke();g.lineWidth=2;g.beginPath();g.moveTo(d*128-34,36);g.quadraticCurveTo(d*128,68,d*128+34,36);g.stroke();
   // the horns of the one who judges
   curve(9,d*10,-118,d*30,-178,d*92,-176,d*88,-134,d*84,-112,d*58,-114,d*60,-132);curve(3,d*14,-124,d*32,-166,d*78,-166,d*77,-136)}
  // a heart in one pan, a feather in the other
  g.beginPath();g.moveTo(-128,24);g.bezierCurveTo(-158,2,-140,-18,-128,-4);g.bezierCurveTo(-116,-18,-98,2,-128,24);g.fill();g.lineWidth=3;curve(3,118,24,122,4,130,-10,142,-24);for(let i=0;i<6;i++){const u=i/6;line(g,119+u*20,20-u*40,132+u*13,20-u*36);line(g,119+u*20,20-u*40,113+u*22,6-u*34)}
  line(g,-26,132,26,132);line(g,-18,144,18,144);g.restore();
  for(let i=0;i<4;i++)at(g,i*T/4+T/8,178,()=>{g.lineWidth=2.4;g.beginPath();g.arc(0,0,10,0,T);g.stroke();g.beginPath();g.arc(0,0,4,0,T);g.fill()})});
 const c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d'),o=g.createImageData(N,N);for(let i=0;i<N*N*4;i+=4){o.data[i]=outer[i+3];o.data[i+1]=wheel[i+3];o.data[i+2]=mid[i+3];o.data[i+3]=255}g.putImageData(o,0,0);return c.toDataURL('image/webp',1)});
fs.writeFileSync(R+'/assets/fx/seal.webp',Buffer.from(url.split(',')[1],'base64'));await b.close();
