import {createRequire} from 'module';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const require=createRequire(import.meta.url);let pw;try{pw=require('playwright')}catch{pw=require('/opt/node22/lib/node_modules/playwright')}
const here=path.dirname(fileURLToPath(import.meta.url));
export async function open(files){const b=await pw.chromium.launch();const p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERR',e.message));p.on('console',m=>{if(m.type()==='error')console.log(m.text())});
  await p.setContent('<html><body></body></html>');for(const f of files)await p.addScriptTag({content:fs.readFileSync(path.join(here,f),'utf8')});return{b,p}}
export function save(url,out){fs.mkdirSync(path.dirname(out),{recursive:true});fs.writeFileSync(out,Buffer.from(url.split(',')[1],'base64'))}
