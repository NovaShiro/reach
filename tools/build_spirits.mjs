// Paints the spirit blades into assets/blades: four moving layers, a still card and the sword for the rack. node tools/build_spirits.mjs [ids | pieces]
import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const {chromium}=createRequire(import.meta.url)('/opt/node22/lib/node_modules/playwright');const T=path.dirname(fileURLToPath(import.meta.url)),R=T+'/..',O=R+'/assets/blades/';
const ids=(process.argv[2]||'enrakuma,mizuhane,iwakura,yatsukage,arashima,fuyugami,muragetsu,amatsurugi,owari').split(',');
fs.mkdirSync(O,{recursive:true});const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('ERR',e.message));await p.setContent('<body></body>');
await p.evaluate(async u=>{const f=new FontFace('D',`url(${u})`);await f.load();document.fonts.add(f)},'data:font/ttf;base64,'+fs.readFileSync(R+'/assets/fonts/display.ttf').toString('base64'));
for(const f of['lib.js','hq.js','figure.js','heroes.js','town.js','ui_art.js','menus.js','spirits.js'])await p.addScriptTag({content:fs.readFileSync(T+'/art/'+f,'utf8')});
const save=async(n,e,q)=>{await p.evaluate(q=>{window.Q=q},/strike|_rack/.test(n)?1.6:/card/.test(n)?1.5:2);const f=O+n+'.webp';fs.writeFileSync(f,Buffer.from((await p.evaluate(([e,q])=>eval(e).toDataURL('image/webp',q),[e,q])).split(',')[1],'base64'));
 fs.writeFileSync(f+'.import',`[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\ncompress/high_quality=false\nmipmaps/generate=${/rack|card|beast|sword|strike/.test(n)}\nprocess/fix_alpha_border=true\n`)};
await save('stand_rack','bladeStand()',.92);await save('seal_rack','paperSeal()',.92);
const PIECES={fang_open:'strikeFang(1)',fang_shut:'strikeFang(0)',drum:'strikeDrum()',ice_a:'strikeIce(3)',ice_b:'strikeIce(11)',moon:'strikeMoon()',sun:'strikeSun()',bell:'strikeBell()'};for(const k in PIECES)await save('strike_'+k,PIECES[k],.92);
if(ids[0]!=='pieces')for(const i of ids){await save(i+'_beast',`beast("${i}")`,.92);for(const l of['back','sword','front'])await save(`${i}_${l}`,`${i}("${l}")`,.9);await save(i+'_card',`small(spiritPicture("${i}"),640,320)`,.92);await save(i+'_rack',`rackSword("${i}")`,.94);console.log(i)}
fs.writeFileSync(R+'/assets/icons/ui_blade.webp',Buffer.from((await p.evaluate(()=>bladeIcon().toDataURL('image/webp',.95))).split(',')[1],'base64'));
await b.close();
