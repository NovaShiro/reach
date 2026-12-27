// Paints the pieces of the big skills into assets/grand. node tools/build_grand.mjs [names]
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const {chromium}=createRequire(import.meta.url)('/opt/node22/lib/node_modules/playwright');const T=path.dirname(fileURLToPath(import.meta.url)),O=T+'/../assets/grand/',only=process.argv[2]?.split(',');
fs.mkdirSync(O,{recursive:true});const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body></body>');
for(const f of['lib.js','hq.js','figure.js','heroes.js','town.js','ui_art.js','menus.js','spirits.js','grand.js','legends.js'])await p.addScriptTag({content:fs.readFileSync(T+'/art/'+f,'utf8')});
const L=await p.evaluate(()=>{window.Q=1.6;return GRAND});
for(const n in L){if(only&&!only.includes(n))continue;const f=O+n+'.webp';fs.writeFileSync(f,Buffer.from((await p.evaluate(e=>eval(e).toDataURL('image/webp',.98),L[n])).split(',')[1],'base64'));
 fs.writeFileSync(f+'.import',`[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\nprocess/fix_alpha_border=true\n`)}
await b.close();
