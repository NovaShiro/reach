// Paints the menu kit into assets/menu. node tools/build_menus.mjs [name part]
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const {chromium}=createRequire(import.meta.url)('/opt/node22/lib/node_modules/playwright');const T=path.dirname(fileURLToPath(import.meta.url)),R=T+'/..',only=process.argv[2];
const L=[['marketWindow()','market_window'],...['red','orange','grey','green','card','slot0','slot1','slot2','slot3','slot4','slot5','slot6','tab_on','tab_off','well','cloth','rod','hot','sold','bubble','close','help','flame'].map(k=>[`part("${k}")`,k]),...['coins','chest','dust','dust2','crate','relic','shards','badge'].map(k=>[`goods("${k}")`,'item_'+k])].filter(x=>!only||x[1].includes(only));
fs.mkdirSync(R+'/assets/menu',{recursive:true});const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body></body>');
await p.evaluate(async u=>{const f=new FontFace('D',`url(${u})`);await f.load();document.fonts.add(f)},'data:font/ttf;base64,'+fs.readFileSync(R+'/assets/fonts/display.ttf').toString('base64'));
for(const f of['lib.js','hq.js','figure.js','heroes.js','town.js','ui_art.js','menus.js'])await p.addScriptTag({content:fs.readFileSync(T+'/art/'+f,'utf8')});
await p.evaluate(()=>{window.Q=1.5});for(const [e,n] of L){const f=`${R}/assets/menu/${n}.webp`;fs.writeFileSync(f,Buffer.from((await p.evaluate(e=>eval(e).toDataURL('image/webp',1),e)).split(',')[1],'base64'));
 fs.writeFileSync(f+'.import',`[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\ncompress/high_quality=false\nmipmaps/generate=true\nprocess/fix_alpha_border=true\n`)}
await b.close();
