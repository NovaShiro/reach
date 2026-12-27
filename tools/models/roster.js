// Turns the written fighter sheet (roster.json) into model definitions. Higher ranks get richer kit.
for(const f of ROSTER){const r={R:0,SR:1,SSR:2,UR:3}[f.rarity],b=f.robe,w=f.weapon,glow={ember:'#ff9a40',tide:'#7ad8ff',gale:'#8affc8',dawn:'#ffe48a',dusk:'#c08aff',stone:'#ffd070'}[f.tone],x=[],robe={...b};
 const trim=b.trim,ac=w.trim||trim,scarf=r>=3;if(!scarf)delete robe.scarf;
 if(f.head==='kasa')robe.hat={t:'kasa',y:.2};if(f.head==='band')robe.hat={t:'band',c:b.sash};if(f.head==='goggles')robe.hat={t:'band',c:b.sash,goggles:ac};if(f.head==='flower')robe.hat={t:'flower',c:trim,c2:b.main};if(f.head==='veil')robe.hat={t:'veil',c:b.inner,f:b.main};
 if(f.head==='oni')x.push({t:'oni',c:r>=3?ac:'#efe2c4',l:r*.02});if(f.head==='foxears')x.push({t:'foxears'});
 if(f.head==='crown')x.push(r>=3?{t:'crown',c:ac,g:glow,n:7,l:.08,a:2.6}:{t:'circlet',c:ac,g:glow});
 const L=[.6,.72,.95,1.2][r];if(f.hairdo!=='none')x.push({t:f.hairdo,l:f.hairdo==='mane'?L:L*.95,c:ac});
 for(const e of f.extras)x.push(({cape:{t:'cape',c:b.coat||b.main,f:b.coatFade||b.skirt,e:trim,l:.5+.1*(r-2),w:.85,m:b.motif,mc:b.mc},faulds:{t:'faulds',c:b.plate||b.pad||b.sash,c2:b.main,e:trim,n:r>=2?3:2},ribbon:{t:'ribbon',c:b.mc||trim,g:glow},tail:{t:'tail',c:f.hair,c2:glow},
  orbit_stones:{t:'orbit',k:'stone',c:'#a89c8c',n:5},orbit_orbs:{t:'orbit',k:'orb',g:glow,n:r>=3?5:3,s:.7},orbit_petals:{t:'orbit',k:'petal',c:b.sash,n:9},orbit_bells:{t:'orbit',k:'bell',c:'#e8b040',n:5},
  halo_ring:{t:'halo',k:'ring',g:glow,r:r>=3?.5:.4},halo_moon:{t:'halo',k:'moon',g:f.id==='shinogi'?'#ff3a50':glow,r:.46},
  wings_moth:{t:'wings',k:'moth',c:b.main,c2:b.skirt,g:'#d7f06a',s:.85},wings_feather:{t:'wings',k:'feather',c:r>=3?'#ffffff':b.main,c2:b.mc,c3:b.main,s:r>=3?.8:.58,n:11},wings_crystal:{t:'wings',k:'crystal',c:f.tone==='tide'?'#c8ecff':'#a878f0',c2:f.tone==='tide'?'#ffffff':'#e0b8ff',g:'#ffffff',s:.8}})[e]);
 if(r>=3)x.push({t:'bigpad',c:b.pad||ac,c2:b.coat||b.main,g:glow,l:.24,n:3},{t:'greaves',c:b.plate||ac,g:glow});
 const sh={pim:.42,sayo:.3,shiho:.36,yohei:.4,ringo:.34,tetsu:.44,shun:.46,daisu:.24,kosuke:.38,ayaka:.26,sora:.3,isamu:.4,jinpei:.12}[f.id];if(sh)robe.short=sh;
 const wp={...w};delete wp.dual;if(r>=2&&/katana|great|spear|halberd/.test(w.t))wp.glow=glow;
 const st={spear:'pole',halberd:'pole',scythe:'pole',oar:'pole',bow:'bow',fan:'fan',parasol:'parasol',lantern:'lantern'}[w.t]||f.st;
 CAST[f.id]={rank:f.rarity,name:f.name,st,fem:f.fem?1:0,model:f.body,hair:f.hair,hairS:f.hairS,eye:f.eye,weapon:wp,dual:w.dual||false,robe,x}}
// The first heroes, dressed up to their new rank.
const RANKS={toma:'SSR',akane:'SSR',shiori:'SSR',tsubame:'SSR',ayame:'SSR',suzune:'SR',daigo:'SR',minato:'SR',goro:'SR',rin:'UR',mitsuha:'UR'};for(const k in RANKS)CAST[k].rank=RANKS[k];
CAST.minato.st='pole';CAST.rin.st='pole';CAST.tsubame.dual=true;CAST.toma.weapon.glow='#ff9a48';CAST.akane.robe.gem='#ff5a2a';
Object.assign(CAST.toma,{st:'bell',hair:'#b84a1e',hairS:'#641a16',hairT:'#f09a40',weapon:{t:'katana',lb:1.02,clean:1,plain:1,trim:'#8c7a5c',grip:'#2c2432',glow:'#c8b8a0'},
 lux:{crest:'bell',acc:'#c89a48',band:'#6c1420',band2:'#1c0a10',gem:'#ff8a30',pearl:'#e8dcc8',rim:'#e08850',metals:[]},
 bell:{lacquer:'#2a2630',lacquer2:'#6a1a20',lining:'#4a1a14',trim:'#241c26',rope:'#c0a884',wrap:'#d0c4b0',wrap2:'#1c1820',burn:'#b8441c',stitch:'#5c2a22',flame:'#c8601c',fire:'#ff8a30',plain:1}});
Object.assign(CAST.toma.robe,{main:'#221e2a',inner:'#d8ccb8',skirt:'#262230',skFade:'#4a1822',sash:'#b02a28',coat:'#7c2a2c',coatFade:'#4c161c',short:0});
CAST.toma.x=[{t:'none'}];
CAST.akane.x=[{t:'cape',c:'#93202c',f:'#2a0812',e:'#d6b05a',l:.6,w:.85,m:'flame',mc:'#f0a848'},{t:'faulds',c:'#d6b05a',c2:'#8a2430',e:'#fff0c0'},{t:'mane',l:.8}];
CAST.shiori.x=[{t:'circlet',c:'#c8d8f8',g:'#8ad8ff'},{t:'ribbon',c:'#a8c8ff',g:'#ffffff'},{t:'orbit',k:'orb',n:4,g:'#8ad8ff',s:.6},{t:'mane',l:1}];
CAST.tsubame.x=[{t:'ribbon',c:'#ffb0c8',g:'#ffffff'},{t:'orbit',k:'petal',c:'#ff9ab8',n:10}];
CAST.ayame.x=[{t:'orbit',k:'petal',c:'#7ab8ff',n:8},{t:'cape',c:'#3a5ca8',f:'#e8a850',e:'#ffe8a8',l:.55,w:.8,m:'wave',mc:'#ffe8a8'}];
CAST.rin.x=[{t:'circlet',c:'#c8b0f0',g:'#d080ff'},{t:'halo',k:'moon',g:'#c890ff',r:.5},{t:'cape',c:'#1a1030',star:'#6a2f9a',e:'#b89af0',l:.7},{t:'bigpad',c:'#b89af0',c2:'#3a2458',g:'#d080ff',l:.24,n:3},{t:'orbit',k:'flame',n:5,g:'#b060ff'},{t:'mane',l:1.1}];
CAST.mitsuha.x=[{t:'wings',k:'moth',c:'#6a58a8',c2:'#a04c78',g:'#ffc070',s:.95},{t:'halo',k:'ring',g:'#ffb45a',r:.5},{t:'orbit',k:'orb',n:5,g:'#ffb45a',s:.7},{t:'greaves',c:'#ffb45a',g:'#fff0c8'},{t:'mane',l:1.1}];
for(const k in CAST)if(CAST[k].dual&&CAST[k].st==='sword')CAST[k].st='twin';
for(const k in CAST){const w=CAST[k].weapon;if(w&&w.t==='katana'&&!CAST[k].lux&&!w.clean)w.clean=1}
