import {open,save} from './render.mjs';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const root=path.join(path.dirname(fileURLToPath(import.meta.url)),'../../assets');
const ids=['toma','akane','kuro','suzune','tsubaki','hakuro','rin','daichi','jin','goro'];
const only=process.argv[2];const F=['lib.js','figure.js','heroes.js','town.js'];
const jobs=[async p=>save(await p.evaluate(()=>townGround().toDataURL('image/webp',.93)),root+'/bg/town_ground.webp'),
 async p=>{for(const k of['hall','pavilion','maple','pine','lamp','bridge','bush'])save(await p.evaluate(k=>PROPS[k]().toDataURL('image/webp',.94),k),`${root}/bg/${k}.webp`);for(const k of['party','form','bag','weapon','skill','recruit','map','quest','boss'])save(await p.evaluate(k=>uiIcon(k).toDataURL('image/webp',.95),k),`${root}/icons/ui_${k}.webp`)},
 ...[0,1].map(h=>async p=>{for(const id of ids.filter((_,i)=>i%2===h)){
  save(await p.evaluate(id=>{const S=2.6,FW=300,FH=330,[cv,g]=mk(FW*8,FH*2);for(let r=0;r<2;r++)for(let i=0;i<8;i++){const d=design(HEROES[id],1),[c,h]=mk(FW*2,FH*2);h.translate(FW-10,FH*2-26);h.scale(S*.46,S*.46);drawFigure(h,d,REAL,fieldPose(d,r===1,i/8));rim(c,'#ffe2b0',-2.5,2.5,.45);const q=paint(c);g.imageSmoothingQuality='high';g.drawImage(q,i*FW,r*FH,FW,FH)}return cv.toDataURL('image/webp',.95)},id),`${root}/heroes/${id}_field.webp`);
  save(await p.evaluate(id=>{const [c,g]=mk(320,320),d=design(HEROES[id],1);g.fillStyle=radG(g,160,140,220,[[0,mix(TONE[d.tone],'#3a2430',.55)],[1,'#120c14']]);g.fillRect(0,0,320,320);g.save();g.translate(166,1040);g.scale(1.9,1.9);drawFigure(g,d,REAL,{...fieldPose(d,false,0),sw:0});g.restore();return paint(c,{sat:.92}).toDataURL('image/webp',.95)},id),`${root}/heroes/${id}_face.webp`)}})];
await Promise.all(jobs.map(async j=>{const {b,p}=await open(F);await j(p);await b.close()}));
