// Paints equipment (and companions) into assets/gear and assets/pets. node tools/build_gear.mjs [names]
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const {chromium}=createRequire(import.meta.url)('/opt/node22/lib/node_modules/playwright');const T=path.dirname(fileURLToPath(import.meta.url)),O=T+'/../assets/',only=process.argv[2]?.split(',');
fs.mkdirSync(O,{recursive:true});const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body></body>');await p.evaluate(j=>{window.JR=j},JSON.parse(fs.readFileSync(T+'/story/roads.json','utf8')));
for(const f of['lib.js','hq.js','figure.js','heroes.js','town.js','ui_art.js','menus.js','spirits.js','grand.js','gear.js','pets.js','events.js','places.js','trials.js','map.js','halls.js','sea.js','lands.js','awakening.js','journey.js','journey2.js','journey3.js'])if(fs.existsSync(T+'/art/'+f))await p.addScriptTag({content:fs.readFileSync(T+'/art/'+f,'utf8')});
const L=await p.evaluate(()=>{window.Q=1.5;const L={};for(const s in GSETS)for(const k of['weapon','helm','robe','gauntlets','boots','charm'])L['gear/'+s+'_'+k]=`gearPiece('${s}','${k}')`;if(window.PETS)Object.assign(L,PETS);return L});
fs.mkdirSync(O+'gear',{recursive:true});fs.mkdirSync(O+'pets',{recursive:true});fs.mkdirSync(O+'events',{recursive:true});fs.mkdirSync(O+'places',{recursive:true});
for(const n in L){if(only&&!only.some(o=>n.includes(o)))continue;const f=O+n+'.webp';fs.writeFileSync(f,Buffer.from((await p.evaluate(([e,q])=>{window.Q=q;return eval(e).toDataURL('image/webp',.98)},[L[n],n.startsWith('bg/')?1.8:1.5])).split(',')[1],'base64'));
 if(!fs.existsSync(f+'.import'))fs.writeFileSync(f+'.import','[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\nprocess/fix_alpha_border=true\n')}
await b.close();

