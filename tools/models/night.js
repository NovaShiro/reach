// The dark palette of the whole cast, measured on Hagane and Toma, whose colours are right and stay as they are.
// Cloth sinks to a deep shade of its own colour, gold turns antique, white turns to ash. Eyes and magic light keep their glow.
{const KEEP=new Set(['hagane','toma','blade']);
const toHsl=x=>{const n=parseInt(x.slice(1),16),r=(n>>16)/255,g=(n>>8&255)/255,b=(n&255)/255,M=Math.max(r,g,b),m=Math.min(r,g,b),l=(M+m)/2,d=M-m;if(!d)return[0,0,l];const s=d/(1-Math.abs(2*l-1)),h=M===r?((g-b)/d+6)%6:M===g?(b-r)/d+2:(r-g)/d+4;return[h/6,s,l]};
const hex=(h,s,l)=>{const a=s*Math.min(l,1-l),f=n=>{const k=(n+h*12)%12;return Math.round(255*(l-a*Math.max(-1,Math.min(k-3,9-k,1)))).toString(16).padStart(2,'0')};return'#'+f(0)+f(8)+f(4)};
const isHex=v=>typeof v==='string'&&/^#[0-9a-f]{6}$/i.test(v);
// base + span: where the shade lands; own: the fighter's hue, given to cloth that was white
const cloth=(base,span,max=.62)=>(v,own)=>{const[h0,s,l]=toHsl(v),pale=l>.8||s<.12,q=pale?own:h0,sun=q>.065&&q<.21,h=sun?.035:q; // yellow would turn to mud when dark: it chars to ember instead
 return hex(h,pale?(sun?.2:.24):Math.min(max,s*(sun?.6:.85)),(base+span*l*(pale?1.12:1))*(sun&&pale?.8:1))};
const metal=v=>{const[h,s,l]=toHsl(v);return s<.2||l>.88?hex(h||.62,Math.min(s,.14),Math.min(l*.82,.74)):hex(h,Math.min(s*.68,.56),Math.min(l*.84,.5))};
const hair=v=>{const[h,s,l]=toHsl(v);return l>.86||s<.12?hex(h||.64,Math.min(s,.12),Math.min(l*.88,.8)):hex(h,s*.68,Math.min(l*.8,.56))};
const wing=cloth(.09,.36,.6);
const R={main:cloth(.07,.15),skirt:cloth(.06,.14),coat:cloth(.09,.16),skFade:cloth(.13,.24,.68),coatFade:cloth(.05,.16),slFade:cloth(.12,.24,.66),inner:cloth(.2,.36,.5),scarf:cloth(.12,.3),pad2:cloth(.09,.2),
 trim:metal,trim2:metal,sash:v=>{const[h,s,l]=toHsl(v);return l>.8?metal(v):hex(h,Math.min(s*.72,.62),Math.min(l*.72,.36))},pad:metal,plate:metal,mc:v=>metal(v)};
const MET=/^(halo|bigpad|greaves|crown|circlet|topknot|bun|pony|emblem|oni|dragonhorn|tiara|faulds|arms)$/;
// what the weapon smith needs to know: rank, emblem and element
const TONE={toma:'ember',akane:'ember',daigo:'stone',suzune:'dawn',shiori:'tide',rin:'dusk',minato:'tide',tsubame:'gale',goro:'stone',ayame:'dawn',mitsuha:'dusk',kuro:'dusk',blade:'ember'},LIGHT={ember:'#ff7a24',tide:'#4cc4ff',gale:'#4cf0a8',dawn:'#ffd050',dusk:'#b060ff',stone:'#ffb040'};for(const f of ROSTER)TONE[f.id]=f.tone;
for(const id in CAST){const C=CAST[id],b=id.replace(/_[23]$/,''),up=id===b?0:+id.slice(-1)-1;C.weapon={...C.weapon,fx:{r:Math.min(4,({R:0,SR:1,SSR:2,UR:3,LR:4}[C.rank]??1)+up),m:C.lux?.crest||C.robe.motif||'diamond',g:up?C.weapon.glow||LIGHT[TONE[b]]:C.lux?C.lux.gem:LIGHT[TONE[b]]||'#ffb040'}}}
for(const id in CAST){const base=id.replace(/_[23]$/,'');if(KEEP.has(id))continue;const C=CAST[id]={...CAST[id]},r=C.robe={...C.robe};
 // the fighter's own hue: the strongest colour among the clothes
 let own=.66,best=0;for(const k of['coat','skirt','skFade','sash','coatFade','main','trim'])if(isHex(r[k])){const[h,s,l]=toHsl(r[k]),w=s*(1-Math.abs(2*l-1))*(k==='trim'||k==='sash'?.6:1);if(w>best){best=w;own=h}}
 for(const k in R)if(isHex(r[k]))r[k]=R[k](r[k],own);
 if(r.hat){r.hat={...r.hat};for(const k of['c','c2','f','goggles'])if(isHex(r.hat[k]))r.hat[k]=r.hat.t==='veil'?cloth(.16,.34)(r.hat[k],own):metal(r.hat[k])}
 for(const k of['hair','hairS','hairT'])if(isHex(C[k]))C[k]=hair(C[k]);if(isHex(C.shoe))C.shoe=metal(C.shoe);
 const w=C.weapon={...C.weapon};for(const k of['trim','rib'])if(isHex(w[k]))w[k]=metal(w[k]);if(isHex(w.grip))w.grip=cloth(.05,.2)(w.grip,own);if(isHex(w.col))w.col=/fan|parasol/.test(w.t)?wing(w.col,own):w.t==='lantern'?w.col:metal(w.col);
 if(C.lux){const L=C.lux={...C.lux};L.acc=metal(L.acc);L.band=cloth(.11,.2,.66)(L.band,own);L.band2=cloth(.05,.14)(L.band2,own);L.pearl=metal(L.pearl);if(L.metals)L.metals=L.metals.map(metal);const[h,s,l]=toHsl(L.rim);L.rim=hex(h,Math.min(s,.8),Math.min(l,.66))}
 C.x=(C.x||[]).map(e=>{const q={...e};for(const k of['c','c2','c3','f','e','mc'])if(isHex(q[k]))q[k]=q.t==='cape'?(k==='e'||k==='mc'?metal(q[k]):cloth(.06,.17)(q[k],own)):MET.test(q.t)&&q.k!=='lotus'?metal(q[k]):wing(q[k],own);return q})}
// Homurei burns: she keeps her orange, at the director's wish.
{const C=CAST.homurei;Object.assign(C.robe,{main:'#7a1a12',skirt:'#5c1210',skFade:'#e8641a',coat:'#c8441a',coatFade:'#6a1810',slFade:'#e8641a',sash:'#c88a2c',inner:'#e0a050',mc:'#ffa038'});Object.assign(C,{hair:'#c8321c',hairS:'#641418',hairT:'#ff8a28'});Object.assign(C.lux,{band:'#9c2414',band2:'#e0601c',acc:'#d89a38',rim:'#ff9a48'});C.weapon.leaf='#e05a1a';C.weapon.trim='#d89a38';
 C.x=C.x.map(e=>e.t==='wings'?{...e,c:'#b82a14',c2:'#f06a18',c3:'#ffb03c'}:e.t==='peacock'?{...e,c:'#c83a18',c2:'#f08a24'}:e)}
for(const k in MON){const c=MON[k].col={...MON[k].col};c.a=cloth(.08,.38,.5)(c.a,.1);c.b=cloth(.04,.26,.5)(c.b,.1);if(c.t)c.t=metal(c.t)}}
