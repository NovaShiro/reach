// The piece of country the Mapmaker folds, turned over its near edge in STEPS pictures, packed in one: assets/grand/b_land.webp and data/land.json (per picture: x y w h in it, and where the edge is).
// node tools/sculpt/land.mjs [look|pack]   (first: python3 tools/sculpt/props.py land)
import {createRequire} from 'module';import fs from 'fs';import http from 'http';import path from 'path';import {fileURLToPath} from 'url';import {execFileSync} from 'child_process';
const {chromium}=createRequire(import.meta.url)('/opt/node22/lib/node_modules/playwright');const M=path.dirname(fileURLToPath(import.meta.url))+'/../models',rd=f=>fs.readFileSync(M+'/'+f,'utf8');
const srv=http.createServer((q,r)=>{if(q.url.startsWith('/m/'))return r.end(fs.readFileSync(M+'/'+path.basename(q.url)));if(q.url==='/c.js'){r.setHeader('content-type','text/javascript');return r.end(rd('poses.js')+rd('cast.js')+rd('gods.js')+'\nconst ROSTER='+rd('roster.json')+';\n'+rd('roster.js')+rd('reborn.js')+rd('night.js')+rd('later.js')+rd('char.bundle.js'))}r.setHeader('content-type','text/html');r.end('<script src=/c.js></script>')}).listen(0);
const look=process.argv[2]==='look',pack=process.argv[2]==='pack',out=process.env.OUT||'/tmp/land';fs.mkdirSync(out,{recursive:true});
const T=look?[20,60,90,120,160]:Array.from({length:21},(_,i)=>4+i*8.6);
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage();p.on('pageerror',e=>console.log(e.message));p.on('console',e=>e.type()==='error'&&console.log(e.text().slice(0,600)));await p.goto(`http://localhost:${srv.address().port}/`);await p.waitForFunction('window.READY');
for(let i=0;i<T.length&&!pack;i++){const pitch=18-90+T[i],u=await p.evaluate(async([pitch])=>{const w=1240,h=1800,q=await RM({kind:'sculpt',sub:'p_land',heart:['root',[0,1.5,6]],far:.101,a:{},t:0,col:{g:'#ffb060',g2:'#fff2d8',e:'#ffb03a',rim:'#8c9ca8'},span:8,cy:0,yaw:0,pitch,raw:1,w:w*2,h:h*2}),c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d');g.imageSmoothingQuality='high';if(pitch>90){g.translate(w,h);g.rotate(Math.PI)}g.drawImage(q,0,0,w,h);return c.toDataURL('image/png')},[pitch]);fs.writeFileSync(`${out}/${String(i).padStart(2,'0')}.png`,Buffer.from(u.split(',')[1],'base64'))}
await b.close();srv.close();
if(!look)console.log(execFileSync('python3',['-c',`
import glob,json,sys
from PIL import Image
F=[Image.open(f).convert('RGBA').resize((1050,1524),Image.LANCZOS) for f in sorted(glob.glob(sys.argv[1]+'/*.png'))]; B=[f.getbbox() for f in F]; W=4096; x=y=row=0; at=[]
for i in sorted(range(len(F)),key=lambda i:-(B[i][3]-B[i][1])):
    w,h=B[i][2]-B[i][0]+4,B[i][3]-B[i][1]+4
    if x+w>W: x=0; y+=row; row=0
    at.append((i,x+2,y+2)); x+=w; row=max(row,h)
A=Image.new('RGBA',(W,y+row)); J=[0]*len(F)
for i,a,b in at: q=F[i].crop(B[i]); A.paste(q,(a,b)); J[i]=[a,b,q.width,q.height,B[i][0]-525,B[i][1]-762]
A.save(sys.argv[2]+'/assets/grand/b_land.webp',quality=93,method=5); json.dump({'step':8.6,'first':4,'unit':190.5,'at':J},open(sys.argv[2]+'/data/land.json','w')); print(A.size)
`,out,M+'/../..']).toString());
