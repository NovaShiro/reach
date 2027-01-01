const D=[0,-1,0],RA=[-1,0,0],LA=[1,0,0];
const mk=(p)=>({hy:p.hy||0,rot:{spine:p.sp||[0,0,0],chest:p.ch||[0,0,0],neck:p.ne||[0,0,0],head:p.he||[0,0,0]},v:{lu:p.L[0],ll:p.L[1],ru:p.R[0],rl:p.R[1],ra:p.ra,rf:p.rf,la:p.la||[.5,-1,.1],lf:p.lf||[.1,-1,.4],w:p.w},two:p.two||0,sway:p.sway??.12,wind:p.wind??.25,exp:p.exp||{},wface:p.wface});
const LG={wide:{L:[[.14,-1,.46],[.04,-1,-.12]],R:[[-.24,-1,-.26],[-.12,-1,-.6]]},lunge:{L:[[.12,-.72,.9],[.03,-1,-.1]],R:[[-.16,-1,-.6],[-.1,-.75,-.8]]},stand:{L:[[.12,-1,.12],[.04,-1,-.03]],R:[[-.13,-1,-.05],[-.05,-1,-.1]]},back:{L:[[.14,-1,.25],[.04,-1,.0]],R:[[-.2,-1,-.1],[-.1,-1,-.75]]},kneel:{L:[[.16,-.25,1],[.05,-1,-.05]],R:[[-.14,-1,.1],[-.08,-.12,-1]]}};
const ang={angry:.85},shout={angry:.9,aa:.6},joy={happy:.9},pain={sad:.7,blink:1,oh:.4},calm={};
const ST={
sword:{idle:mk({hy:-.05,sp:[.08,-.2,0],ch:[.02,-.12,0],ne:[-.04,.15,0],he:[-.02,.15,0],...LG.wide,ra:[-.34,-1,.15],rf:[.42,-.12,1],w:[-.10,.74,.66],two:-.115}),
 wind:mk({hy:-.09,sp:[-.02,-.5,0],ch:[-.05,-.3,0],ne:[0,.35,0],he:[0,.35,0],...LG.back,ra:[-.75,.25,.1],rf:[.45,.9,.15],w:[-.35,.6,-.75],two:-.115,exp:ang,sway:.05}),
 hit:mk({hy:-.2,sp:[.3,.4,0],ch:[.12,.3,0],ne:[-.2,-.3,0],he:[-.12,-.3,0],...LG.lunge,ra:[-.15,-.25,1],rf:[.25,-.5,1],w:[.35,-.18,1],la:[.8,-.45,-.6],lf:[.5,-.4,-.8],exp:shout,sway:.42,wind:1}),
 cast:mk({hy:-.03,sp:[-.08,-.1,0],ne:[-.05,.05,0],he:[-.12,.05,0],...LG.wide,ra:[-.5,.75,.35],rf:[.1,1,.1],w:[.15,1,.35],la:[.55,-.7,.4],lf:[.3,.1,1],exp:shout,sway:.3,wind:.9}),
 vic:mk({...LG.stand,sp:[0,-.1,0],he:[-.05,.2,0],ra:[-.6,-.7,.2],rf:[-.1,.85,.45],w:[-.25,.8,-.6],la:[.45,-1,-.1],lf:[.05,-1,.3],exp:joy})},
heavy:{idle:mk({hy:-.07,sp:[.06,-.28,0],ch:[.02,-.1,0],ne:[-.04,.2,0],he:[0,.22,0],...LG.wide,ra:[-.78,-.95,.18],rf:[-.02,.05,1],w:[-.80,.78,-.02],two:-.27}),
 wind:mk({hy:-.08,sp:[-.12,-.55,0],ch:[-.1,-.3,0],ne:[0,.4,0],he:[0,.35,0],...LG.back,ra:[-.55,.6,.1],rf:[.45,.9,-.1],w:[-.2,.45,-.9],two:-.14,exp:ang,sway:.05}),
 hit:mk({hy:-.24,sp:[.42,.3,0],ch:[.18,.2,0],ne:[-.3,-.2,0],he:[-.15,-.2,0],...LG.lunge,ra:[-.05,-.6,1],rf:[.35,-.7,.9],w:[.1,-.3,1],two:-.14,exp:shout,sway:.42,wind:1}),
 cast:mk({hy:-.03,sp:[-.1,0,0],he:[-.12,.05,0],...LG.wide,ra:[-.35,.8,.45],rf:[.25,1,.05],w:[.05,1,.12],two:-.14,exp:shout,sway:.3,wind:.9}),
 vic:mk({...LG.stand,he:[-.03,.2,0],ra:[-.6,-.9,0],rf:[.15,.4,1],w:[-.38,.75,-.62],la:[.75,-.7,-.2],lf:[-.6,-.6,.4],exp:joy})},
staff:{idle:mk({sp:[.02,-.12,0],he:[.03,.15,0],...LG.stand,ra:[-.85,-.8,-.05],rf:[-.55,-.05,.75],w:[-.1,1,.0],la:[.35,-1,.15],lf:[-.3,-.1,1]}),
 wind:mk({hy:-.03,sp:[-.06,-.35,0],ne:[0,.2,0],he:[0,.2,0],...LG.back,ra:[-.7,-.4,-.1],rf:[-.1,.3,.9],w:[-.2,.9,-.4],la:[.4,-.5,.7],lf:[-.1,.1,1],exp:ang}),
 hit:mk({hy:-.08,sp:[.18,.3,0],ne:[-.1,-.2,0],he:[-.06,-.15,0],...LG.wide,ra:[-.2,-.2,1],rf:[.1,.05,1],w:[.05,.72,.7],la:[.7,-.6,-.2],lf:[.5,-.1,.4],exp:shout,sway:.28,wind:.8}),
 cast:mk({sp:[-.1,0,0],he:[-.15,0,0],...LG.stand,ra:[-.5,.55,.5],rf:[-.1,1,.3],w:[.02,1,.1],la:[.6,.4,.5],lf:[.3,1,.3],exp:{blink:1},sway:.3,wind:.9}),
 vic:mk({...LG.stand,he:[.04,.15,.12],ra:[-.85,-.8,-.05],rf:[-.55,-.05,.75],w:[-.1,1,.0],la:[.4,-.7,.4],lf:[-.35,.85,.45],exp:joy})},
};
ST.scythe={...ST.heavy,idle:mk({hy:-.03,sp:[.04,-.18,0],he:[0,.18,0],...LG.wide,ra:[-.6,-1,.25],rf:[.05,-.05,1],w:[-.42,.93,-.05],two:-.3,wface:[0,0,1]}),vic:mk({...LG.stand,he:[.03,.2,.08],ra:[-.45,-1,.1],rf:[-.1,-.1,1],w:[-.1,1,-.1],la:[.5,-1,0],lf:[.0,-1,.3],exp:joy})};
LG.hover={L:[[.08,-1,.2],[.03,-1,-.28]],R:[[-.1,-1,.02],[-.05,-1,-.5]]};LG.throne={L:[[.12,-1,.3],[.03,-1,-.55]],R:[[-.1,-1,.1],[-.05,-1,-.55]]};
const vary=(b,o)=>{const q={...b};for(const k in o)q[k]={...b[k],...o[k],rot:{...b[k].rot,...(o[k].rot||{})},v:{...b[k].v,...(o[k].v||{})}};return q};
ST.fan=vary(ST.sword,{idle:{v:{ra:[-.62,-.72,.2],rf:[-.55,-.35,.75],w:[-.75,-.1,.5],la:[.6,-.9,.1],lf:[-.1,.1,1]},two:0,wface:[0,1,0]}});
ST.parasol=vary(ST.sword,{idle:{v:{ra:[-.5,-.95,.15],rf:[.05,.45,1],w:[-.35,.8,-.62],la:[.5,-1,.1],lf:[-.1,-.35,.9]},two:0}});
ST.lantern=vary(ST.staff,{idle:{v:{ra:[-.9,-.7,.05],rf:[-.6,.1,.75],w:[-.2,1,.06]},wface:[-1,0,.35]}});
ST.bow=vary(ST.sword,{idle:{v:{ra:[-.85,-.55,.35],rf:[-.35,-.1,1],w:[-.12,1,.12]},two:0,wface:[-.3,0,1]}});
ST.pole=vary(ST.scythe,{idle:{v:{ra:[-.95,-.65,.1],rf:[-.65,.0,.8],w:[-.16,1,.08],la:[.55,-.95,.05],lf:[.05,-.3,.95]},two:0,wface:[-1,0,.5]}});
// Aldric: planted across the gate, feet wide, chest out, chin down.
// Number Forty-One stands bowed under the arm that is not his, and holds it down with the one that is.
ST.burden=vary(ST.pole,{idle:{hy:-.13,rot:{spine:[.16,-.16,.05],chest:[.16,-.08,.05],neck:[-.10,.10,0],head:[-.06,.12,-.04]},v:{lu:[.42,-1,.34],ll:[.14,-1,-.30],ru:[-.42,-1,.05],rl:[-.16,-1,-.42],ra:[-.70,-1,.16],rf:[-.16,-1,.26],la:[.10,-1,.46],lf:[-1,-.34,.34]},sway:.16,wind:.6,two:0}});
ST.gate=vary(ST.pole,{idle:{hy:-.10,rot:{spine:[-.04,-.14,0],chest:[-.05,-.06,0],neck:[.06,.10,0],head:[.10,.12,0]},v:{lu:[.40,-1,.50],ll:[.10,-1,-.20],ru:[-.50,-1,-.20],rl:[-.18,-1,-.40],la:[.74,-.92,.02],lf:[-.02,-.52,.86]},sway:.16,wind:.6}});
// The highest rank never stands on the ground.
const hov={...LG.hover};
ST.god={...ST.sword,idle:mk({hy:0,sp:[-.06,-.1,0],ch:[-.05,-.05,0],ne:[.03,.1,0],he:[.04,.12,0],...hov,ra:[-.85,-.62,.1],rf:[-.6,-.55,.6],w:[-.55,-.72,.42],la:[.85,-.35,.25],lf:[.35,.55,.75],sway:.26,wind:.75}),wind:{...ST.sword.wind},cast:mk({hy:.03,sp:[-.14,0,0],ch:[-.08,0,0],he:[-.14,.05,0],...LG.hover,ra:[-.85,.45,.3],rf:[-.35,1,.25],w:[-.12,1,.2],la:[.95,.2,.2],lf:[.7,.75,.35],exp:shout,sway:.42,wind:1.2}),vic:mk({...LG.throne,sp:[-.05,-.08,0],he:[0,.18,.06],ra:[-.8,-.6,.2],rf:[-.4,.25,.9],w:[-.35,.9,.2],la:[.6,-.6,.5],lf:[-.25,.7,.7],exp:joy,sway:.2,wind:.6})};
ST.godsun=vary(ST.god,{idle:{v:{ra:[-.9,-.6,.25],rf:[-.45,-.2,.9],w:[-.5,.85,.3],la:[.9,-.45,.2],lf:[.55,.35,.8]},wface:[.8,0,.6]}});
// Hagane never touches his swords: arms crossed, two blades hover and obey. fR/fL = where each blade floats, from the hips.
const FL=(ra,rf,la,lf,fR,w,fL,wl,rot={})=>({rot:{...rot,fR,fL},v:{ra,rf,la,lf,w,wl},two:0}),XA=[[-.12,-1,.42],[1,.16,.16],[.08,-1,.66],[-1,.1,.12]];
ST.goddual=vary(ST.god,{idle:FL(...XA,[-.62,.02,.05],[-.16,1,.05],[.62,.02,.05],[.16,1,.05],{spine:[-.06,-.12,0],head:[.06,.12,0]}),
 wind:FL(...XA,[-.72,.42,-.2],[-.05,.1,1],[.62,.6,-.25],[.05,.12,1],{spine:[-.08,-.3,0],head:[.05,.28,0]}),
 hit:FL([-.3,-.25,1],[.1,.0,1],[.5,-1,.1],[-.5,-.35,.6],[-.26,.36,.95],[.06,-.04,1],[.26,.36,.95],[-.06,-.04,1],{spine:[.1,.3,0],head:[0,-.25,0]}),
 cast:FL([-.75,.45,.35],[-.3,1,.2],[.75,.45,.35],[.3,1,.2],[-.6,.75,.1],[-.12,1,.05],[.6,.75,.1],[.12,1,.05]),
 vic:FL(...XA,[-.58,.3,.0],[-.1,-1,.02],[.58,.3,.0],[.1,-1,.02])});
ST.godheavy={...ST.heavy,idle:mk({hy:0,sp:[-.04,-.16,0],ch:[-.04,-.06,0],he:[.05,.18,0],...LG.hover,ra:[-.75,-.7,-.05],rf:[-.3,.35,.95],w:[-.62,.82,-.15],la:[.8,-.75,.05],lf:[.35,-.35,.9],sway:.26,wind:.75}),cast:ST.god.cast,vic:ST.god.vic};
ST.godcast={...ST.staff,idle:mk({hy:0,sp:[-.05,-.05,0],he:[.05,.08,.03],...LG.throne,ra:[-.85,-.5,.15],rf:[-.4,.15,.9],w:[-.18,1,.08],la:[.75,-.55,.3],lf:[-.1,.6,.85],sway:.24,wind:.7,wface:[-1,0,.3]}),cast:ST.god.cast,vic:ST.god.vic};
ST.godpole={...ST.scythe,idle:mk({hy:0,sp:[-.05,-.15,0],he:[.04,.16,0],...LG.hover,ra:[-.85,-.5,.0],rf:[-.45,.2,.85],w:[-.28,1,-.12],la:[.85,-.4,.2],lf:[.45,.45,.75],sway:.26,wind:.75,wface:[-1,0,.6]}),cast:ST.god.cast,vic:ST.god.vic};
// Gouen plants both feet and keeps a peek-a-boo guard: fists at the cheeks, elbows on the ribs.
ST.forge={...ST.heavy,idle:mk({hy:-.23,sp:[.20,-.45,0],ch:[.12,-.18,0],ne:[-.14,-.1,0],he:[-.10,-.1,0],L:[[.46,-1,.74],[.12,-1,-.42]],R:[[-.56,-1,.0],[-.24,-1,-.70]],two:0,sway:.3,wind:.7,ra:[-0.456, -0.88, 0.286],rf:[0.057, 1, 0.363],w:[0.057, 1, 0.363],la:[-0.157, -0.88, 0.554],lf:[-0.375, 1, 0.073]})};
ST.forge.vic=mk({hy:-.04,sp:[-.08,-.30,0],ch:[-.05,-.10,0],ne:[-.05,0,0],he:[-.12,-.05,0],L:[[.40,-1,.16],[.12,-1,-.06]],R:[[-.42,-1,-.02],[-.14,-1,-.14]],ra:[-.55,.62,.30],rf:[.12,1,.05],w:[.1,1,0],la:[.62,-.85,.10],lf:[-.05,-.55,.80],two:0,exp:shout,sway:.2,wind:.5});
// Toma: low and coiled, blade forward, ready to spring.
ST.bell=vary(ST.sword,{idle:{hy:-.11,rot:{spine:[.14,-.34,0],chest:[.05,-.14,0],neck:[-.08,.20,0],head:[-.06,.22,0]},v:{lu:[.26,-1,.62],ll:[.05,-1,-.30],ru:[-.36,-1,-.30],rl:[-.16,-1,-.62],w:[.02,.60,.80]}}});
// Two blades: one low and drawn back, one held forward as a guard.
// one sword rests over the near shoulder, edge up; the other is held low and level at the hip
ST.wings=vary(ST.sword,{idle:{hy:-.05,rot:{spine:[.02,-.06,0],chest:[-.02,-.04,0],head:[-.08,-.04,0]},v:{lu:[.26,-1,.36],ll:[.04,-1,-.20],ru:[-.34,-1,-.18],rl:[-.16,-1,-.40],ra:[-0.603,-0.779,0.171],rf:[0.815,0.041,0.578],w:[-0.539,0.639,-0.549],la:[.60,-1,.02],lf:[.20,-.92,.56],wl:[.20,.02,.98]},two:0,wface:[0,1,0]}});
ST.twin=vary(ST.sword,{idle:{hy:-.09,rot:{spine:[.12,-.30,0],head:[-.04,.26,0]},v:{lu:[.22,-1,.56],ru:[-.32,-1,-.28],rl:[-.14,-1,-.60],ra:[-.78,-.86,-.10],rf:[-.42,-.42,.72],w:[-.80,-.30,.52],la:[.42,-.82,.52],lf:[-.10,.10,1],wl:[.16,.86,.46]},two:0}});
// Reiha: tall and still, one hand on the anchor that stands beside her, the other on her hip.
ST.admiral=vary(ST.heavy,{idle:{hy:-.04,rot:{spine:[-.03,-.20,.02],chest:[-.05,-.08,0],neck:[.02,.14,0],head:[.02,.16,-.03]},v:{lu:[.26,-1,.46],ll:[.06,-1,-.10],ru:[-.30,-1,-.16],rl:[-.16,-1,-.34],ra:[-.42,-.86,.42],rf:[.10,.52,.80],w:[-.16,.60,-.78],la:[.62,-1,.16],lf:[.12,-.46,.90]},two:0,sway:.10,wind:.55,wface:[0,.7,.7]}});
// Amakaze: feet planted wide, the musket level at her hip, both hands on it, her face lifted to the enemy. gp: where the wrist of the
// stock is, from the shoulder: ahead, up, to the near side.
ST.marksman=vary(ST.heavy,{idle:{hy:-.14,rot:{spine:[-.04,-.22,.02],chest:[-.05,-.12,0],neck:[.02,.16,0],head:[.03,.22,-.04],gp:[.10,-.29,.13]},v:{lu:[.66,-1,.42],ll:[.22,-1,-.10],ru:[-.62,-1,-.20],rl:[-.34,-1,-.42],ra:[-.6,-.9,.1],rf:[.3,.1,1],w:[.62,.07,.78],la:[.4,-.6,.7],lf:[-.2,.2,1]},two:.335,sway:.16,wind:.85,wface:[0,-1,0]}});
// Hoshimi: upright and very still, both hands before her with the threads between them, her blindfolded face a little bowed.
ST.weaver=vary(ST.staff,{idle:{hy:-.01,rot:{spine:[-.03,-.16,.02],chest:[-.03,-.08,0],neck:[.04,.10,0],head:[.06,.10,-.05]},v:{lu:[.12,-1,.16],ll:[.05,-1,-.06],ru:[-.15,-1,-.02],rl:[-.06,-1,-.14],ra:[-.46,-.92,.40],rf:[.16,.42,.90],w:[0,1,0],la:[.42,-.86,.62],lf:[.02,.40,1]},two:0,sway:.06,wind:.46}});
// Bankoku: broad and unhurried, the halberd held out at his side with its foot on the ground, chin up.
ST.warlord=vary(ST.heavy,{idle:{hy:-.13,rot:{spine:[.02,-.22,0],chest:[-.04,-.10,0],neck:[.02,.14,0],head:[.06,.16,0]},v:{lu:[.44,-1,.56],ll:[.10,-1,-.26],ru:[-.56,-1,-.26],rl:[-.20,-1,-.44],ra:[-.88,-.60,.02],rf:[-.74,.28,.62],w:[-.10,1,-.04],la:[.86,-.72,-.22],lf:[-.62,-.50,.52]},two:0,sway:.16,wind:.62,exp:{angry:.28},wface:[.8,0,.6]}});
const hurt=st=>mk({hy:-.06,sp:[-.28,-.1,0],ch:[-.1,0,0],he:[-.22,0,0],...LG.back,ra:[-.7,-.7,.1],rf:[-.3,-.2,.9],w:ST[st].idle.v.w,la:[.7,-.6,.2],lf:[.3,-.1,.9],exp:pain,sway:-.12,wind:-.5});
const kneel=mk({hy:-.5,sp:[.42,0,0],ch:[.2,0,0],ne:[.2,0,0],he:[.25,0,0],...LG.kneel,ra:[-.35,-1,.5],rf:[0,-1,.5],w:[.3,-.45,1],la:[.3,-1,.5],lf:[-.2,-.8,.7],exp:{blink:1,sad:.5},sway:.05,wind:0});
const lp=(a,b,t)=>a+(b-a)*t,la3=(a,b,t)=>a.map((x,i)=>lp(x,b[i],t)),nz=a=>{const l=Math.hypot(...a);return a.map(x=>x/l)};
function mixP(a,b,t){const o={hy:lp(a.hy,b.hy,t),rot:{},v:{},two:t<.5?a.two:b.two,sway:lp(a.sway,b.sway,t),wind:lp(a.wind,b.wind,t),exp:t<.5?a.exp:b.exp,wface:a.wmix&&a.wface&&b.wface?la3(a.wface,b.wface,t):a.wface||b.wface,wmix:a.wmix};for(const k in a.rot)o.rot[k]=la3(a.rot[k],b.rot[k]||a.rot[k],t);for(const k of['fR','fL','gp'])if(!a.rot[k]&&b.rot[k]){o.rot[k]=b.rot[k]}if(!a.v.wl&&b.v.wl)o.v.wl=b.v.wl;for(const k in a.v)o.v[k]=la3(nz(a.v[k]),nz(b.v[k]||a.v[k]),t);return o}
function fin(p){const{fR,fL,gp,...rot}=p.rot;return{hy:p.hy,rot,fR,fL,gp,two:p.two,wdir:p.v.w,wl:p.v.wl,wface:p.wface,aim:[["leftUpperLeg",D,p.v.lu],["leftLowerLeg",D,p.v.ll],["rightUpperLeg",D,p.v.ru],["rightLowerLeg",D,p.v.rl],["rightUpperArm",RA,p.v.ra],["rightLowerArm",RA,p.v.rf],["leftUpperArm",LA,p.v.la],["leftLowerArm",LA,p.v.lf]]}}
const COUNT={idle:12,attack:16,attack2:13,dash:4,leap:3,cast:13,hurt:6,defeat:8,victory:8},MCOUNT={idle:12,attack:14,cast:10,hurt:6,defeat:8,victory:6};
function br(p,t,a=1){const s=Math.sin(t*6.283),c=Math.cos(t*6.283);return{...p,hy:p.hy+s*.010*a,sway:p.sway+c*.045,wind:p.wind+.12*s,rot:{...p.rot,chest:[p.rot.chest[0]-s*.025,p.rot.chest[1],0],head:[p.rot.head[0]+s*.015,...p.rot.head.slice(1)]},v:{...p.v,ra:[p.v.ra[0],p.v.ra[1],p.v.ra[2]+s*.025],w:[p.v.w[0],p.v.w[1]+s*.03,p.v.w[2]]}}}
// Keyframed motion. A track is [time, pose, easing into it]. Cloth follows the body a little late.
const EZ={lin:t=>t,in:t=>t*t,out:t=>1-(1-t)*(1-t)*(1-t),io:t=>t*t*(3-2*t)};
function track(K,t){let i=1;while(i<K.length-1&&t>K[i][0])i++;const A=K[i-1],B=K[i],u=Math.min(1,Math.max(0,(t-A[0])/(B[0]-A[0])));return mixP(A[1],B[1],EZ[B[2]||'io'](u))}
function lag(K,t,d=.07){const p=track(K,t),q=track(K,Math.max(0,t-d));return{...p,sway:q.sway,wind:q.wind}}
const V2=(p,o)=>{const q={...p,rot:{...p.rot},v:{...p.v}};for(const k in o){if(k==='wl'||k in q.v)q.v[k]=o[k];else if(k==='fR'||k==='fL'||k==='gp'||k in q.rot)q.rot[k]=o[k];else q[k]=o[k]}return q};
const MOVES={};
function moves(st){if(MOVES[st])return MOVES[st];const S=ST[st],I=S.idle,W=S.wind,H=S.hit,sf=st==='staff';
 const coil=V2(W,{hy:W.hy-.035,spine:[W.rot.spine[0]-.03,W.rot.spine[1]-.12,0],sway:.0,wind:.1});
 const over=V2(mixP(W,H,.55),{ra:[-.45,.55,.6],rf:[.3,.85,.55],w:[.05,1,.3],exp:shout,sway:-.05,wind:.4});
 const thru=V2(H,{hy:H.hy-.035,spine:[H.rot.spine[0]+.06,H.rot.spine[1]+.28,0],ra:[.1,-.55,.9],rf:[.55,-.6,.55],w:sf?[.45,.5,.75]:[.75,-.55,.35],sway:.5,wind:1.2});
 const low=V2(thru,{hy:thru.hy-.03,spine:[.3,.72,0],chest:[.1,.4,0],w:sf?[.7,.2,.6]:[.9,-.45,-.05],exp:ang,sway:.2,wind:.4});
 const rise=V2(mixP(H,W,.3),{hy:-.12,spine:[.1,.05,0],chest:[0,0,0],ra:[-.25,-.05,1],rf:[.05,.15,1],w:sf?[.05,.8,.6]:[.12,.3,1],la:[.7,-.6,-.3],lf:[.6,-.3,-.3],exp:shout,sway:.35,wind:.9});
 const high=V2(rise,{hy:-.05,spine:[-.1,-.42,0],chest:[-.08,-.25,0],neck:[0,.3,0],head:[.02,.25,0],ra:[-.8,.4,.45],rf:[-.35,.75,.55],w:[-.55,.8,.15],sway:.5,wind:1.1});
 const gather=V2(I,{hy:I.hy-.14,spine:[.3,-.25,0],chest:[.08,-.1,0],head:[.1,.15,0],ra:[-.4,-.85,.35],rf:[.25,-.45,.9],w:sf?[.1,.7,.7]:[.35,-.3,.9],exp:ang,sway:-.08,wind:0});
 const rel=V2(S.cast,{hy:S.cast.hy+.02,sway:.42,wind:1.2}),h=hurt(st),h2=V2(h,{hy:h.hy-.03,spine:[-.36,-.18,0],sway:-.2});
 const run=(L)=>V2(I,{hy:-.17,spine:[.5,-.12,0],chest:[.14,-.05,0],neck:[-.25,.08,0],head:[-.28,.08,0],lu:L[0],ll:L[1],ru:L[2],rl:L[3],ra:[-.45,-.75,-.55],rf:[-.15,-.6,-.35],w:[-.22,sf?.35:.12,-1],la:[.5,-.8,-.5],lf:[.25,-.5,-.7],two:0,exp:ang,sway:.5,wind:1.4});
 const r1=run([[.12,-.55,.95],[.03,-1,-.35],[-.12,-.75,-.75],[-.08,-.35,-1]]),r2=run([[.12,-.8,-.65],[.06,-.4,-1],[-.12,-.6,.9],[-.05,-1,-.3]]);
 const lp0=V2(I,{hy:-.1,spine:[-.1,-.1,0],...{lu:[.14,-.8,.6],ll:[.05,-1,-.35],ru:[-.18,-.85,.2],rl:[-.1,-.9,-.6]},exp:calm,sway:-.16,wind:-.4});
 const all={attack:[[0,I],[.2,W,'out'],[.33,coil,'io'],[.44,over,'in'],[.52,H,'lin'],[.64,thru,'out'],[.74,thru,'lin'],[1,I,'io']],
  attack2:[[0,thru],[.16,low,'out'],[.3,rise,'in'],[.4,high,'out'],[.6,V2(high,{sway:.3,wind:.6}),'lin'],[1,I,'io']],
  dash:[[0,r1],[.5,r2,'io'],[1,r1,'io']],leap:[[0,lp0],[1,V2(lp0,{hy:-.15,sway:-.05}),'io']],
  cast:[[0,I],[.24,gather,'out'],[.42,rel,'in'],[.55,S.cast,'out'],[.75,V2(S.cast,{sway:.34,wind:1}),'lin'],[1,I,'io']],
  hurt:[[0,mixP(I,h,.7)],[.25,h2,'out'],[.5,h,'io'],[1,I,'io']],defeat:[[0,h],[.3,h2,'out'],[.75,V2(kneel,{hy:-.53}),'in'],[1,kneel,'io']]};
 if(st==='goddual')floating(all,S);if(st==='forge')boxing(all,S);if(st==='wings')winged(all,S);if(st==='admiral')hauling(all,S);if(st==='warlord')warring(all,S);if(st==='marksman')shooting(all,S);return MOVES[st]=all}
// He fights with his body: slip under and right cross; a rising kick; and both fists together from above. After each, the guard comes home to the cheeks.
function boxing(m,S){const I=S.idle,G=o=>V2(I,o),leg=(L,R)=>({lu:L[0],ll:L[1],ru:R[0],rl:R[1]}),
 lunge=leg([[.24,-.78,1.0],[.05,-1,-.25]],[[-.34,-1,-.72],[-.16,-.72,-1]]),deep=leg([[.52,-.62,1.0],[.12,-1,-.50]],[[-.60,-.80,.05],[-.24,-.85,-1]]),
 slip=G({hy:-.36,spine:[.40,-.75,.16],chest:[.14,-.30,.08],neck:[-.22,.30,0],head:[-.16,.30,0],...deep,exp:ang,sway:.05,wind:.1}),
 load=G({hy:-.34,spine:[.26,-.95,-.10],chest:[.10,-.40,0],neck:[-.14,.50,0],head:[-.12,.45,0],...deep,ra:[-.80,-.52,-.55],rf:[-.05,.35,1],w:[0,.3,1],exp:ang,sway:-.1,wind:.2}),
 cross=G({hy:-.27,spine:[.30,.55,0],chest:[.10,.38,0],neck:[-.20,-.36,0],head:[-.12,-.40,0],...lunge,ra:[-.02,.04,1],rf:[.16,.03,1],w:[.1,0,1],la:[.42,-.85,.30],lf:[-.30,.98,.30],exp:shout,sway:.45,wind:1.1}),
 past=V2(cross,{hy:-.30,spine:[.38,.80,0],chest:[.12,.48,0],ra:[.22,-.04,1],rf:[.55,-.05,.85],sway:.55,wind:1.3}),
coil=G({hy:-.34,spine:[.34,-.50,0],chest:[.10,-.16,0],neck:[-.18,.26,0],head:[-.12,.26,0],...deep,exp:ang,sway:-.05,wind:.2}),
 knee=G({hy:-.10,spine:[-.10,-.10,0],chest:[0,.05,0],neck:[-.05,.05,0],head:[-.05,.05,0],lu:[.16,-1,.10],ll:[.06,-1,-.22],ru:[-.10,.10,1],rl:[-.04,-.75,.35],exp:ang,sway:.2,wind:.6}),
 kick=G({hy:-.03,spine:[-.40,.22,.06],chest:[-.10,.12,0],neck:[.16,-.10,0],head:[.14,-.12,0],lu:[.16,-1,.06],ll:[.04,-1,-.10],ru:[-.06,.62,1],rl:[-.02,.80,.86],la:[.70,-.72,-.10],lf:[.10,.30,1],ra:[-.80,-.60,-.35],rf:[-.35,-.10,.90],exp:shout,sway:.5,wind:1.2}),
 high=V2(kick,{hy:0,spine:[-.52,.34,.08],ru:[-.02,1,.72],rl:[.02,1,.46],sway:.6,wind:1.4}),
 clasp={ra:[-.34,1,.05],rf:[.52,.82,-.42],w:[0,.8,-.5],la:[.34,1,.05],lf:[-.52,.82,-.42]},air=leg([[.24,-.35,1],[.08,-.8,-.75]],[[-.24,-1,-.15],[-.08,-.45,-1]]),
 over=G({hy:-.02,spine:[-.34,.10,0],chest:[-.18,.05,0],neck:[.05,-.05,0],head:[.10,-.05,0],...air,...clasp,exp:ang,sway:.1,wind:.6}),
 top=V2(over,{spine:[-.46,.10,0],chest:[-.24,.05,0],ra:[-.30,1,-.18],rf:[.46,.70,-.75],la:[.30,1,-.18],lf:[-.46,.70,-.75],exp:shout,wind:.9}),
 down=G({hy:-.44,spine:[.62,.10,0],chest:[.26,.04,0],neck:[-.36,-.05,0],head:[-.30,-.05,0],...deep,ra:[-.26,-.58,.86],rf:[.40,-.86,.50],w:[0,-.7,.7],la:[.26,-.58,.86],lf:[-.40,-.86,.50],exp:shout,sway:.5,wind:1.3}),
 held=V2(down,{hy:-.47,spine:[.70,.10,0],sway:.3,wind:.7});
 m.attack=[[0,I],[.18,slip,'out'],[.34,load,'io'],[.52,cross,'in'],[.62,past,'out'],[.74,past,'lin'],[1,I,'io']];
 m.attack2=[[0,coil],[.14,coil,'lin'],[.23,knee,'io'],[.33,kick,'in'],[.44,high,'out'],[.60,high,'lin'],[.78,knee,'io'],[1,I,'io']];
 m.cast=[[0,I],[.12,coil,'out'],[.24,over,'io'],[.33,top,'out'],[.42,down,'in'],[.50,held,'out'],[.78,held,'lin'],[1,I,'io']];
 const low={ra:I.v.ra,rf:I.v.rf,la:I.v.la,lf:I.v.lf};for(const k of['dash','leap'])m[k]=m[k].map(([t,p,e])=>[t,V2(p,{...low,hy:p.hy-.10}),e]);
 m.hurt=[[0,G({hy:-.14,spine:[-.22,-.62,0],head:[-.22,.10,0],exp:pain,sway:-.1,wind:-.3})],[.25,G({hy:-.18,spine:[-.32,-.72,0],head:[-.30,.10,0],exp:pain,sway:-.2,wind:-.4}),'out'],[.5,G({hy:-.26,spine:[.12,-.5,0],exp:ang}),'io'],[1,I,'io']]}
// The anchor is slung round behind her, over her head and let go; it flies on its chain. Then both hands take the chain and she
// throws her whole weight back. From BARE frames on she holds only the chain, until the anchor comes home into her hand.
const BARE={attack:i=>i>9,attack2:i=>i<10};
function hauling(m,S){const I=S.idle,G=o=>V2(I,o),wide={lu:[.40,-.82,.62],ll:[.10,-1,-.28],ru:[-.46,-.90,-.42],rl:[-.20,-.92,-.60]},lunge={lu:[.26,-.72,.92],ll:[.06,-1,-.22],ru:[-.36,-.95,-.72],rl:[-.16,-.70,-.95]},UP=[0,.5,1],
 low=G({hy:-.20,spine:[.12,-.62,0],chest:[.04,-.26,0],neck:[-.05,.36,0],head:[-.04,.36,0],...wide,ra:[-.72,-.50,-.55],rf:[-.42,-.10,-.90],w:[-.30,.16,-.94],la:[.55,-.45,.75],lf:[.10,-.05,1],exp:ang,sway:-.1,wind:.2}),
 over=G({hy:-.06,spine:[-.20,-.30,0],chest:[-.12,-.10,0],neck:[.02,.18,0],head:[.02,.18,0],...wide,ra:[-.42,.95,-.10],rf:[-.05,1,-.12],w:[.06,.72,-.70],la:[.55,-.10,.85],lf:[.20,.10,1],exp:shout,sway:.1,wind:.6}),
 rel=G({hy:-.20,spine:[.30,.20,0],chest:[.12,.16,0],neck:[-.18,-.16,0],head:[-.12,-.16,0],...lunge,ra:[-.14,.18,1],rf:[.02,.06,1],w:[.02,.04,1],la:[.80,-.62,-.20],lf:[.40,-.50,.72],exp:shout,sway:.45,wind:1.1}),
 out=V2(rel,{hy:-.26,spine:[.40,.42,0],chest:[.14,.26,0],neck:[-.24,-.30,0],head:[-.16,-.28,0],ra:[.0,.06,1],rf:[.10,.10,1],sway:.55,wind:1.3}),
 taut=G({hy:-.24,spine:[-.04,-.10,0],chest:[-.02,-.05,0],neck:[-.02,.08,0],head:[-.04,.08,0],...wide,ra:[-.22,-.18,1],rf:[.10,.04,1],w:[0,0,1],la:[.20,-.42,.95],lf:[-.22,-.02,1],exp:ang,sway:.2,wind:.6}),
 heave=G({hy:-.30,spine:[-.26,-.78,-.06],chest:[-.14,-.34,0],neck:[.02,.50,0],head:[.02,.46,0],lu:[.48,-.66,.85],ll:[.10,-1,.10],ru:[-.50,-.82,.10],rl:[-.22,-.85,-.85],ra:[-.92,.10,-.30],rf:[.10,.45,.85],w:[0,0,1],la:[-.20,-.06,.98],lf:[-.72,.30,.60],exp:shout,sway:-.25,wind:-.3}),
 past=V2(heave,{hy:-.26,spine:[-.32,-.95,-.08],ra:[-.95,.28,-.42],rf:[-.10,.66,.72],la:[-.38,.10,.92],lf:[-.85,.38,.40],sway:-.35,wind:-.5}),
 reach=G({hy:-.10,spine:[-.06,-.30,0],chest:[-.04,-.10,0],head:[-.08,.20,0],ra:[-.40,.55,.75],rf:[-.02,.85,.55],w:[0,.8,.5],wface:UP,exp:calm,sway:.05,wind:.4}),
 caught=G({hy:-.20,spine:[.02,-.46,0],chest:[0,-.16,0],...wide,ra:[-.62,.30,-.05],rf:[-.02,.92,-.10],w:[-.14,.72,-.68],exp:ang,sway:-.2,wind:-.4});
 m.attack=[[0,I],[.16,low,'out'],[.28,low,'lin'],[.40,over,'io'],[.50,rel,'in'],[.62,out,'out'],[1,V2(out,{sway:.25,wind:.7}),'lin']];
 m.attack2=[[0,out],[.10,taut,'out'],[.20,V2(taut,{hy:-.27}),'lin'],[.33,heave,'in'],[.46,past,'out'],[.52,past,'lin'],[.60,reach,'io'],[.68,caught,'out'],[.82,caught,'lin'],[1,I,'io']]}
// Her great skill, picture by picture: 0 raised, 1 driven down, 2 planted, 3 she calls the ship up, a hand on the anchor, 4 swings it to
// her shoulder, 5-7 on the prow, one hand forward, 8 crouched to spring, 9 in the air, 10 falling, 11 the blow, 12 rest.
let VOY=null;function voyage(i){if(!VOY){const I=ST.admiral.idle,G=o=>V2(I,o),wide={lu:[.40,-.82,.62],ll:[.10,-1,-.28],ru:[-.46,-.90,-.42],rl:[-.20,-.92,-.60]},UP=[0,.5,1],FR=[.6,0,.8],
 up=G({hy:.02,spine:[-.26,-.14,0],chest:[-.14,-.06,0],neck:[.02,.10,0],head:[-.02,.10,0],lu:[.18,-1,.22],ll:[.05,-1,-.10],ru:[-.22,-1,-.12],rl:[-.10,-1,-.30],ra:[-.38,.92,.20],rf:[.12,1,.18],w:[.05,1,-.22],two:.20,exp:shout,sway:-.1,wind:.8}),
 down=G({hy:-.30,spine:[.46,.02,0],chest:[.16,.02,0],neck:[-.24,0,0],head:[-.16,0,0],...wide,ra:[-.20,-.30,1],rf:[.16,-.34,.92],w:[.02,-.94,.42],two:-.16,wface:FR,exp:shout,sway:.4,wind:1.2}),
 set=V2(down,{hy:-.34,spine:[.52,.02,0],w:[.02,-1,.30],sway:.1,wind:.6,exp:ang}),
 call=G({hy:-.12,spine:[-.04,-.12,0],chest:[-.08,-.06,0],neck:[-.02,.10,0],head:[-.16,.10,0],lu:[.30,-1,.40],ll:[.06,-1,-.14],ru:[-.36,-1,-.20],rl:[-.16,-1,-.36],ra:[-.24,-.62,.86],rf:[.14,-.30,.95],w:[.02,-1,.26],wface:FR,la:[.62,.78,.34],lf:[.10,1,.22],exp:shout,sway:.25,wind:1.3}),
 ride=G({hy:-.12,spine:[.06,-.22,0],chest:[-.02,-.10,0],neck:[-.02,.14,0],head:[-.06,.14,0],lu:[.30,-.70,.90],ll:[.05,-1,-.30],ru:[-.34,-1,-.34],rl:[-.16,-1,-.52],la:[.22,.10,1],lf:[.02,.12,1],exp:ang,sway:.50,wind:1.3}),
 bend=G({hy:-.36,spine:[.42,-.20,0],chest:[.12,-.08,0],neck:[-.22,.10,0],head:[-.16,.10,0],lu:[.44,-.50,.95],ll:[.08,-1,-.55],ru:[-.48,-.80,.30],rl:[-.20,-.75,-.95],ra:[-.62,-.60,-.40],rf:[-.10,-.20,-.95],w:[-.16,.42,-.90],la:[.60,-.55,-.50],lf:[.40,-.30,-.70],exp:ang,sway:.3,wind:1.1}),
 air={lu:[.30,-.40,1],ll:[.10,-.85,-.70],ru:[-.30,-1,-.10],rl:[-.12,-.55,-1]},
 fly=G({hy:0,spine:[-.34,-.16,0],chest:[-.20,-.06,0],neck:[.02,.08,0],head:[.06,.08,0],...air,ra:[-.30,1,-.30],rf:[.14,.80,-.55],w:[.05,.10,-1],two:.20,exp:ang,sway:.3,wind:1.0}),
 fall=V2(fly,{spine:[.10,.04,0],chest:[.04,.02,0],head:[.12,.02,0],ra:[-.28,.90,.50],rf:[.14,.85,.55],w:[.05,.92,.20],exp:shout,sway:.7,wind:1.5}),
 blow=G({hy:-.44,spine:[.60,.04,0],chest:[.18,.02,0],neck:[-.28,0,0],head:[-.22,0,0],lu:[.50,-.46,.95],ll:[.10,-1,-.42],ru:[-.55,-.72,.10],rl:[-.22,-.62,-1],ra:[-.18,-.22,1],rf:[.16,-.30,.95],w:[.02,-.30,.95],two:-.16,wface:UP,exp:shout,sway:.6,wind:1.4}),
 rest=V2(blow,{hy:-.40,spine:[.50,.02,0],sway:.15,wind:.6,exp:ang});
 VOY=[up,down,set,call,V2(ride,{hy:-.22,spine:[.20,-.40,0],ra:[-.80,-.62,-.10],rf:[-.42,-.40,.40],w:[-.52,-.20,-.85],la:[.40,-.20,.95],lf:[.10,.0,1],sway:.45,wind:1.3}),ride,V2(ride,{sway:.58,wind:1.45,hy:-.13}),V2(ride,{sway:.44,wind:1.2,hy:-.11}),bend,fly,fall,blow,rest]}const p=VOY[i];return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/8}}
// Bankoku runs with the blade dragging behind him, plants his feet, and rips it out of the ground round his side and up over his head.
const WARL={wide:{lu:[.46,-.80,.70],ll:[.10,-1,-.30],ru:[-.56,-.88,-.44],rl:[-.22,-.88,-.72]},deep:{lu:[.62,-.62,.85],ll:[.12,-1,-.36],ru:[-.66,-.76,-.40],rl:[-.26,-.72,-.95]}};
function warring(m,S){const I={...S.idle,wmix:1},G=o=>V2(I,o),{wide,deep}=WARL,
 drag={ra:[-.62,-.80,-.42],rf:[-.40,-.72,-.62],w:[-.36,-.42,-.86],wface:[-.2,-1,.4],la:[.60,-.80,.10],lf:[.20,-.30,.90],two:0},
 coil=G({hy:-.27,spine:[.24,-.62,0],chest:[.08,-.26,0],neck:[-.12,.36,0],head:[-.10,.36,0],...deep,...drag,ra:[-.78,-.62,-.46],w:[-.44,-.36,-.84],two:-.28,exp:ang,sway:-.1,wind:.3}),
 side=G({hy:-.25,spine:[.20,-.05,0],chest:[.08,.02,0],neck:[-.12,.02,0],head:[-.10,.02,0],...deep,ra:[-.86,-.52,.22],rf:[-.66,-.34,.66],w:[-.90,-.26,.34],wface:[.3,.3,1],two:-.28,exp:shout,sway:.1,wind:.8}),
 hit=G({hy:-.18,spine:[.02,.30,0],chest:[0,.16,0],neck:[-.04,-.18,0],head:[-.06,-.20,0],...wide,ra:[-.40,-.06,1],rf:[-.06,.30,1],w:[-.18,.30,1],wface:[0,1,-.3],two:-.28,exp:shout,sway:.45,wind:1.2}),
 up=G({hy:-.08,spine:[-.18,.38,0],chest:[-.10,.18,0],neck:[.02,-.20,0],head:[.02,-.24,0],...wide,ra:[-.34,.62,.74],rf:[.06,.95,.40],w:[.02,.96,.24],wface:[0,.3,-1],two:-.28,exp:shout,sway:.55,wind:1.4}),
 past=V2(up,{hy:-.06,spine:[-.26,.46,0],chest:[-.14,.20,0],ra:[-.40,.86,.34],rf:[.12,1,-.04],w:[.14,.86,-.56],wface:[0,-.5,-1],sway:.5,wind:1.2}),
 chop=G({hy:-.24,spine:[.32,.10,0],chest:[.12,.06,0],neck:[-.20,-.06,0],head:[-.14,-.08,0],...deep,ra:[-.24,-.10,1],rf:[.10,-.06,1],w:[.06,.04,1],wface:[0,-1,0],two:-.28,exp:shout,sway:.5,wind:1.2}),
 low=V2(chop,{hy:-.29,spine:[.46,.16,0],ra:[-.16,-.42,.92],rf:[.16,-.36,.92],w:[.10,-.34,.94],sway:.3,wind:.8});
 m.attack=[[0,G({hy:-.18,spine:[.30,-.40,0],chest:[.10,-.14,0],neck:[-.16,.24,0],head:[-.14,.26,0],...wide,...drag,exp:ang,sway:.3,wind:.9})],[.18,coil,'out'],[.36,coil,'lin'],[.45,side,'in'],[.52,hit,'lin'],[.60,up,'out'],[.70,past,'out'],[.80,past,'lin'],[1,I,'io']];
 m.attack2=[[0,past],[.18,past,'lin'],[.33,chop,'in'],[.44,low,'out'],[.62,low,'lin'],[1,I,'io']];
 m.dash=m.dash.map(([t,p,e])=>[t,V2({...p,wmix:1},{...drag,hy:-.20,lu:[p.v.lu[0]*2.2,...p.v.lu.slice(1)],ru:[p.v.ru[0]*2.2,...p.v.ru.slice(1)]}),e]);
 m.hurt=m.hurt.map(([t,p,e])=>[t,t===1?I:V2(p,{ra:I.v.ra,rf:I.v.rf,w:[-.22,1,-.14],wface:I.wface}),e])}
// His great skill, picture by picture: 0 the glaive goes up, 1 its foot comes down, 2 he gives the order, 3-5 in the saddle, 6 the blade
// swung forward, 7 rises in the stirrups, 8 off the horse, wound up, 9 lands, still wound, 10 the sweep, 11 through, 12 holds it.
let WAR=null;function conquest(i){if(!WAR){const I={...ST.warlord.idle,wmix:1},G=o=>V2(I,o),{wide,deep}=WARL,
 saddle={lu:[.92,-.30,.62],ll:[.16,-1,-.30],ru:[-.92,-.30,.62],rl:[-.16,-1,-.30]},
 up=G({hy:-.02,spine:[-.14,-.14,0],chest:[-.10,-.06,0],neck:[.02,.10,0],head:[-.04,.12,0],lu:[.40,-1,.40],ru:[-.50,-1,-.16],ra:[-.66,.52,.36],rf:[-.16,1,.20],w:[-.06,1,-.12],la:[.78,-.70,.10],lf:[.10,-.50,.85],exp:ang,sway:-.05,wind:.7}),
 slam=G({hy:-.27,spine:[.26,-.06,0],chest:[.10,-.02,0],neck:[-.18,.06,0],head:[-.14,.06,0],...deep,ra:[-.66,-.60,.44],rf:[-.34,-.16,.92],w:[-.03,1,.04],la:[.86,-.50,-.20],lf:[.50,-.55,.65],exp:shout,sway:.4,wind:1.3}),
 order=G({hy:-.17,spine:[-.04,.10,0],chest:[-.06,.08,0],neck:[-.02,-.08,0],head:[-.10,-.08,0],...wide,ra:[-.80,-.58,.16],rf:[-.60,.12,.80],w:[-.06,1,0],la:[.22,.14,1],lf:[.02,.12,1],exp:shout,sway:.3,wind:1.4}),
 ride=G({hy:.02,spine:[.24,-.20,0],chest:[.06,-.08,0],neck:[-.14,.14,0],head:[-.14,.14,0],...saddle,ra:[-.90,-.38,-.22],rf:[-.74,-.16,-.46],w:[-.52,.10,-.86],wface:[-.6,-.6,0],la:[.34,-.50,.80],lf:[-.12,-.10,1],exp:ang,sway:.55,wind:1.4}),
 reap=G({hy:.03,spine:[.30,.16,0],chest:[.10,.10,0],neck:[-.18,-.10,0],head:[-.16,-.10,0],...saddle,ra:[-.74,-.30,.66],rf:[-.40,-.10,.92],w:[-.48,-.08,.88],wface:[.5,.5,.3],la:[.34,-.50,.80],lf:[-.12,-.10,1],exp:shout,sway:.6,wind:1.5}),
 rise=G({hy:-.16,spine:[.36,-.34,0],chest:[.10,-.14,0],neck:[-.20,.22,0],head:[-.14,.22,0],lu:[.62,-.52,.72],ll:[.12,-1,-.50],ru:[-.66,-.62,.36],rl:[-.20,-.88,-.70],ra:[-.88,-.20,-.38],rf:[-.70,.06,-.64],w:[-.52,.22,-.84],wface:[-.7,-.2,.4],exp:ang,sway:.4,wind:1.2}),
 WD={ra:[-.88,.12,-.46],rf:[-.62,.12,-.74],w:[-.62,.16,-.78],wface:[-.7,0,.6],la:[-.10,-.18,.98],lf:[-.92,.10,.10]},
 air=G({hy:0,spine:[-.04,-.62,0],chest:[-.02,-.30,0],neck:[-.06,.38,0],head:[-.08,.38,0],lu:[.40,-.40,.95],ll:[.12,-.80,-.72],ru:[-.50,-.95,-.10],rl:[-.18,-.55,-1],...WD,exp:shout,sway:.5,wind:1.4}),
 land=G({hy:-.36,spine:[.30,-.78,0],chest:[.10,-.34,0],neck:[-.18,.46,0],head:[-.14,.46,0],...deep,...WD,w:[-.74,-.02,-.66],exp:ang,sway:.2,wind:.9}),
 cut=G({hy:-.33,spine:[.24,.26,0],chest:[.08,.16,0],neck:[-.16,-.16,0],head:[-.12,-.18,0],...deep,ra:[-.34,-.16,.96],rf:[.02,-.06,1],w:[-.12,.02,1],wface:[1,0,.1],two:-.28,exp:shout,sway:.6,wind:1.5}),
 thru=V2(cut,{spine:[.18,.72,0],chest:[.06,.36,0],neck:[-.12,-.46,0],head:[-.10,-.46,0],ra:[.16,-.06,1],rf:[.70,.04,.70],w:[.86,.12,.44],wface:[.4,0,-1],sway:.55,wind:1.3});
 WAR=[up,slam,order,ride,V2(ride,{hy:.05,sway:.62,wind:1.5}),V2(ride,{hy:-.01,sway:.48,wind:1.3}),reap,rise,air,land,cut,thru,V2(thru,{hy:-.30,sway:.2,wind:.7,exp:ang})]}
 const p=WAR[i];return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/8,...(i>2?{away:1}:{})}}
// Amakaze does not run. The musket comes up from the hip to the shoulder, everything in her goes still, and she fires; the kick lifts the
// barrel and pushes her back over her rear foot. gp is where the wrist of the stock is held, so both hands are always on it.
const GUN={wide:{lu:[.42,-.95,.52],ll:[.10,-1,-.18],ru:[-.50,-.95,-.34],rl:[-.22,-.95,-.50]},deep:{lu:[.50,-.75,.80],ll:[.10,-1,-.30],ru:[-.58,-.85,-.44],rl:[-.24,-.80,-.80]}};
function shooting(m,S){const I=S.idle,G=o=>V2(I,o),{wide,deep}=GUN,
 up=G({hy:-.12,spine:[.06,-.30,0],chest:[.02,-.16,0],neck:[.02,.20,0],head:[.04,.22,-.06],...wide,gp:[.18,-.19,.08],w:[.44,.20,.88],exp:ang,sway:.18,wind:.8}),
 aim=G({hy:-.17,spine:[.12,-.36,0],chest:[.05,-.18,0],neck:[.04,.24,0],head:[.0,.24,-.13],...deep,gp:[.235,-.085,.045],w:[.38,.0,.92],two:.32,exp:ang,sway:.22,wind:.8}),
 held=V2(aim,{hy:-.185,wind:.72,sway:.20}),
 kick=V2(aim,{hy:-.15,spine:[-.10,-.44,.02],chest:[-.06,-.22,0],neck:[.02,.28,0],head:[-.04,.28,-.06],gp:[.165,-.07,.06],w:[.34,.34,.87],exp:shout,sway:.45,wind:1.4}),
 top=V2(kick,{hy:-.14,spine:[-.16,-.46,.03],gp:[.17,-.04,.07],w:[.30,.52,.80],sway:.55,wind:1.5}),
 down=V2(aim,{hy:-.15,spine:[.04,-.32,0],gp:[.20,-.15,.07],w:[.40,.12,.91],exp:calm,sway:.2,wind:.8});
 m.attack=[[0,I],[.14,up,'out'],[.26,aim,'io'],[.34,held,'lin'],[.505,held,'lin'],[.525,kick,'lin'],[.62,top,'out'],[.80,down,'io'],[1,I,'io']];
 m.attack2=[[0,aim],[.12,held,'out'],[.30,held,'lin'],[.33,kick,'lin'],[.44,top,'out'],[.72,down,'io'],[1,I,'io']];
 const two={gp:I.rot.gp,w:I.v.w,two:I.two,wface:I.wface};
 m.dash=m.dash.map(([t,p,e])=>[t,V2(p,{...two,gp:[.12,-.24,.12],w:[.50,.30,.80]}),e]);m.leap=m.leap.map(([t,p,e])=>[t,V2(p,{...two,gp:[.14,-.22,.12],w:[.46,.42,.78]}),e]);
 m.hurt=m.hurt.map(([t,p,e])=>[t,t===1?I:V2(p,{...two,gp:[.08,-.24,.13],w:[.50,.52,.68],wind:.75,sway:.2}),e]);
 m.defeat=m.defeat.map(([t,p,e])=>[t,t>.5?V2(p,{gp:[.16,-.34,.10],w:[.42,-.30,.86],two:.33,wface:[0,-1,0],wind:.8,sway:.25}):V2(p,{...two,gp:[.08,-.26,.13],w:[.50,.36,.78],wind:.75,sway:.2}),e])}
// Her great skill, picture by picture: 0 sinks down, 1 springs, 2 the musket swings over, 3-5 hangs in the air aiming straight down at them,
// 6 the shot, 7 thrown back by it, 8 lands sliding, 9-10 low, a hand on the brim of her hat against the blast, 11 stands, musket on her shoulder, 12 the same.
let LAST=null;function lastword(i){if(!LAST){const I=ST.marksman.idle,G=o=>V2(I,o),{deep}=GUN,air={lu:[.36,-.30,1],ll:[.12,-.90,-.62],ru:[-.36,-1,-.25],rl:[-.14,-.55,-1]},
 sink=G({hy:-.36,spine:[.34,-.24,0],chest:[.10,-.10,0],neck:[-.18,.18,0],head:[-.16,.20,0],...deep,lu:[.56,-.50,.90],rl:[-.24,-.62,-1],gp:[.10,-.26,.13],w:[.52,.30,.80],exp:ang,sway:.2,wind:.8}),
 leap=G({hy:.02,spine:[-.06,-.22,0],chest:[-.06,-.10,0],neck:[-.06,.14,0],head:[-.06,.16,0],lu:[.20,-.55,.85],ll:[.06,-1,-.45],ru:[-.18,-1,-.30],rl:[-.08,-1,-.55],gp:[.16,-.16,.12],w:[.40,.66,.64],exp:shout,sway:.25,wind:.75}),
 over=G({hy:0,spine:[.16,-.30,0],chest:[.08,-.15,0],neck:[-.04,.20,0],head:[-.06,.20,-.06],...air,gp:[.22,-.12,.07],w:[.42,-.12,.90],exp:ang,sway:.2,wind:.8}),
 aim=G({hy:0,spine:[.34,-.36,0],chest:[.14,-.18,0],neck:[-.10,.24,0],head:[-.14,.24,-.10],...air,gp:[.225,-.13,.05],w:[.33,-.58,.74],two:.32,exp:ang,sway:.25,wind:1.1}),
 shot=G({hy:0,spine:[-.18,-.40,.03],chest:[-.10,-.20,0],neck:[.10,.26,0],head:[.16,.26,-.04],lu:[.40,.05,1],ll:[.14,-.55,.70],ru:[-.36,-.62,.75],rl:[-.14,-.90,.20],gp:[.17,-.06,.08],w:[.36,-.10,.93],exp:shout,sway:.7,wind:1.5}),
 thrown=V2(shot,{spine:[-.06,-.34,.03],gp:[.16,-.14,.10],w:[.42,.24,.86],lu:[.34,-.40,.90],ll:[.10,-1,.10],ru:[-.36,-.90,.30],rl:[-.14,-.95,-.40],sway:.6,wind:1.3}),
 land=G({hy:-.44,spine:[.46,-.26,0],chest:[.14,-.10,0],neck:[-.24,.20,0],head:[-.20,.20,0],lu:[.62,-.42,.95],ll:[.12,-1,-.30],ru:[-.60,-.72,-.20],rl:[-.24,-.52,-1],gp:[.10,-.26,.15],w:[.55,.16,.80],exp:ang,sway:.5,wind:1.2}),
 brace=V2(land,{hy:-.38,spine:[.34,-.24,0],head:[.10,.16,0],two:0,la:[.62,.30,.72],lf:[-.50,.86,-.10],gp:[.06,-.30,.16],w:[.60,-.02,.78],sway:.35,wind:.9}),
 stand=G({hy:-.07,spine:[-.04,-.10,0],chest:[-.05,-.04,0],neck:[-.02,.08,0],head:[-.04,.10,0],lu:[.26,-1,.24],ll:[.06,-1,-.12],ru:[-.34,-1,-.12],rl:[-.14,-1,-.26],two:0,la:[.62,-.78,.10],lf:[-.10,-.40,.90],gp:[.20,-.20,.10],w:[-.10,.72,-.66],wface:[0,-.6,-.7],exp:calm,sway:.5,wind:1.4});
 LAST=[sink,leap,over,aim,V2(aim,{hy:.012,sway:.32,wind:1.25}),V2(aim,{hy:-.01,spine:[.38,-.37,0],sway:.18,wind:.7}),shot,thrown,land,brace,V2(brace,{hy:-.39,sway:.7,wind:1.6,exp:ang}),stand,V2(stand,{sway:.3,wind:1})]}
 const p=LAST[i];return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/8}}
// Hoshimi hardly moves her feet; her hands do everything. nd is where her needle floats: how far behind her, how high over the chest, and how far it
// has swung round (.42 tip down behind her, 4.8 over her head with its tip at the enemy). away: it has left; both hands are then on the thread.
// Basic: 0-2 the needle swings up over her, 3-4 it takes aim, 5-6 she sends it, 7-8 the thread runs out through her fingers, 9 both hands close on it,
// 10 she pulls, 11-12 it is tight, 13-15 she lets it go.
// Great skill: 0 gathers, 1-2 raises everything into the sky, 3 takes the threads as they fall, 4 and 5 plays them left and right, 6 throws them high,
// 7 draws them together, 8 holds them all in one hand, 9 cuts, 10-11 lets the ends go, 12 folds her hands.
let WEAVE=null;function weave(an,i){if(!WEAVE){const I=ST.weaver.idle,G=o=>V2(I,o),N0=[.40,.22,.42],step={lu:[.20,-1,.42],ll:[.06,-1,-.10],ru:[-.22,-1,-.22],rl:[-.10,-1,-.42]},f=(p,nd)=>({p,nd}),mid=(a,b,k)=>({p:mixP(a.p,b.p,k),nd:a.nd&&b.nd?a.nd.map((x,j)=>x+(b.nd[j]-x)*k):null});
 const rest=f(I,N0),coil=f(G({hy:-.05,spine:[-.04,-.36,0],chest:[-.04,-.18,0],neck:[.04,.24,0],head:[.04,.24,-.06],...step,ra:[-.80,.10,-.30],rf:[-.10,.95,.20],la:[.40,-.50,.80],lf:[-.05,.20,1],exp:calm,sway:.10,wind:.5}),[.20,.62,2.55]),
 aim=f(V2(coil.p,{hy:-.06,ra:[-.50,.62,-.10],rf:[-.02,.92,.50],la:[.26,-.12,1],lf:[.02,.12,1],wind:.6}),[.02,.86,4.88]),
 send=f(G({hy:-.12,spine:[.20,.20,0],chest:[.08,.12,0],neck:[-.10,-.10,0],head:[-.06,-.10,0],lu:[.18,-.90,.70],ll:[.06,-1,-.20],ru:[-.20,-.95,-.42],rl:[-.10,-.90,-.62],ra:[-.16,-.02,1],rf:[.06,.10,1],la:[.72,-.70,-.10],lf:[.40,-.50,.40],exp:ang,sway:.42,wind:1.0}),null),
 run=f(V2(send.p,{hy:-.10,spine:[.14,.12,0],ra:[-.18,.06,1],rf:[.02,.18,1],la:[.50,-.62,.50],lf:[.05,-.05,1],exp:calm,sway:.3,wind:.8}),null),
 close=f(V2(run.p,{hy:-.11,spine:[.18,.04,0],ra:[-.20,-.16,1],rf:[.20,.06,1],la:[.22,-.16,1],lf:[-.16,.04,1],sway:.24}),null),
 yank=f(G({hy:-.16,spine:[-.20,-.34,0],chest:[-.10,-.16,0],neck:[.10,.22,0],head:[.08,.22,0],lu:[.24,-.80,.85],ll:[.08,-1,.05],ru:[-.24,-.85,-.30],rl:[-.10,-.95,-.55],ra:[-.74,-.30,-.36],rf:[-.02,.30,.95],la:[.46,-.40,.46],lf:[-.30,.36,.86],exp:shout,sway:-.10,wind:.4}),null),
 hold=f(V2(yank.p,{hy:-.14,spine:[-.16,-.30,0],exp:ang,sway:.05,wind:.55}),null),open=f(G({spine:[-.03,-.10,0],ra:[-.72,-.50,.46],rf:[-.42,.42,.80],la:[.66,-.52,.50],lf:[.30,.46,.84],exp:calm,sway:.12,wind:.55}),null);
 const back={...open,nd:N0};
 const gather=f(G({hy:-.10,spine:[.18,-.10,0],chest:[.08,-.05,0],neck:[.06,.05,0],head:[.12,.05,0],...step,ra:[-.34,-1,.40],rf:[.42,-.60,.80],la:[.34,-1,.44],lf:[-.42,-.60,.80],sway:.04,wind:.3}),[.40,.10,.20]),
 rise=f(G({hy:.0,spine:[-.10,-.08,0],chest:[-.10,-.04,0],neck:[-.10,.04,0],head:[-.16,.04,0],ra:[-.62,.40,.60],rf:[-.22,.92,.30],la:[.62,.40,.62],lf:[.22,.92,.30],sway:.16,wind:1.2}),null),
 high=f(V2(rise.p,{spine:[-.16,-.06,0],chest:[-.14,-.03,0],head:[-.26,.03,0],ra:[-.46,.86,.24],rf:[-.18,1,.05],la:[.46,.86,.26],lf:[.18,1,.05],wind:1.5,sway:.22}),null),
 take=f(G({hy:-.05,spine:[.10,-.06,0],chest:[.04,-.03,0],neck:[.02,.04,0],head:[.02,.04,0],...step,ra:[-.62,-.14,.76],rf:[-.16,.52,.84],la:[.62,-.14,.78],lf:[.16,.52,.84],exp:calm,sway:.3,wind:1}),null),
 left=f(V2(take.p,{hy:-.09,spine:[.06,.26,.14],chest:[.02,.14,.08],head:[.04,-.10,-.10],ra:[-.40,.62,.70],rf:[.10,.92,.40],la:[.80,-.50,.36],lf:[.50,-.20,.84],exp:ang,sway:.45,wind:1.2}),null),
 right=f(V2(take.p,{hy:-.09,spine:[.06,-.40,-.14],chest:[.02,-.20,-.08],head:[.04,.20,.10],ra:[-.92,-.42,.22],rf:[-.62,-.10,.78],la:[.34,.66,.70],lf:[-.12,.92,.40],exp:ang,sway:-.05,wind:1.2}),null),
 toss=f(V2(high.p,{hy:.01,spine:[-.20,-.10,0],ra:[-.66,.76,.30],rf:[-.50,.90,.10],la:[.66,.76,.32],lf:[.50,.90,.10],exp:shout,sway:.4,wind:1.6}),null),
 draw=f(G({hy:-.13,spine:[.16,-.14,0],chest:[.08,-.06,0],neck:[.02,.08,0],head:[.06,.08,0],...step,ra:[-.62,-.44,.60],rf:[.72,.50,.56],la:[.62,-.44,.62],lf:[-.72,.46,.60],exp:shout,sway:.02,wind:.6}),null),
 taut=f(G({hy:-.06,spine:[-.06,-.30,.04],chest:[-.05,-.14,0],neck:[-.02,.18,0],head:[-.08,.18,0],...step,ra:[-.50,.80,.10],rf:[.05,1,.22],la:[.34,.10,1],lf:[.05,.45,.90],exp:calm,sway:.08,wind:.5}),null),
 cut=f(G({hy:-.15,spine:[.22,.22,0],chest:[.10,.12,0],neck:[-.08,-.12,0],head:[-.02,-.12,0],...step,ra:[-.10,-.30,1],rf:[.36,-.30,.90],la:[.88,-.20,-.10],lf:[.70,.10,.30],exp:shout,sway:.6,wind:1.6}),null),
 after=f(G({hy:-.08,spine:[.06,.02,0],chest:[.02,0,0],head:[.12,.02,0],...step,ra:[-.80,-.60,.30],rf:[-.55,-.10,.80],la:[.80,-.60,.30],lf:[.55,-.10,.80],exp:calm,sway:.7,wind:1.8}),null),fold=f(V2(I,{head:[.16,.06,-.04],sway:.3,wind:1.0}),null);
 WEAVE={attack:[mid(rest,coil,.5),mid(rest,coil,.92),mid(coil,aim,.45),mid(coil,aim,.93),aim,mid(aim,send,.7),send,mid(send,run,.6),run,close,mid(close,yank,.75),yank,hold,mid(hold,open,.7),open,mid(back,rest,.6)],
  cast:[gather,rise,high,take,left,right,toss,draw,taut,cut,after,mid(after,fold,.65),fold]};for(const k of[5])WEAVE.attack[k].nd=null;WEAVE.attack[15].nd=N0}
 const{p,nd}=WEAVE[an][i];return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/8,...(nd?{nd}:{away:1,...(an==='cast'?{gone:1}:{})})}}
// Two swords: the low one rips upwards, the blow carries him round, and the one on the shoulder strikes out of the turn. For the great skill he lies in the air, head towards us, and spins like a wheel.
function winged(m,S){const I=S.idle,G=o=>V2(I,o),deep={lu:[.34,-.80,.80],ll:[.08,-1,-.35],ru:[-.44,-.95,-.45],rl:[-.18,-.85,-.85]},UP=[0,.5,1],
 load=G({hy:-.24,spine:[.26,.36,0],chest:[.10,.18,0],neck:[-.10,-.22,0],head:[-.10,-.20,0],...deep,la:[.66,-.80,-.42],lf:[.34,-.92,-.18],wl:[.34,-.66,-.62],exp:ang,sway:-.1,wind:.2}),
 over=G({hy:-.22,spine:[.24,.14,0],chest:[.10,.06,0],neck:[-.12,-.08,0],head:[-.10,-.08,0],...deep,la:[.36,-.72,.62],lf:[.08,-.72,.72],wl:[.06,-.74,.68],exp:shout,sway:.1,wind:.6}),
 cut=G({hy:-.15,spine:[.06,-.20,0],chest:[.02,-.10,0],neck:[-.08,.12,0],head:[-.08,.12,0],...deep,la:[.12,.06,1],lf:[-.02,.30,1],wl:[.02,.26,1],exp:shout,sway:.4,wind:1.1}),
 thru=V2(cut,{hy:-.07,spine:[-.12,-.40,0],chest:[-.08,-.20,0],neck:[.02,.22,0],head:[0,.20,0],la:[.12,.80,.62],lf:[-.06,1,.18],wl:[-.10,.92,-.30],sway:.5,wind:1.2}),
 // the slash carries him round: heroFrame turns the whole body once while these play
 open=G({hy:-.16,spine:[.10,-.20,0],chest:[.04,-.10,0],neck:[0,.10,0],head:[0,.12,0],...deep,ra:[-1,-.12,.10],rf:[-1,.02,.12],w:[-.96,.12,-.20],la:[.62,-.78,.10],lf:[.30,-.80,.40],wl:[.70,-.55,.10],wface:[0,-1,0],exp:ang,sway:.4,wind:1.2}),
 back=V2(open,{spine:[.14,.30,0],chest:[.06,.16,0],ra:[.02,-.10,1],rf:[.60,-.06,.80],w:[.80,.06,.55],wface:[-1,0,0]}),
 hit2=V2(open,{hy:-.20,spine:[.20,.04,0],chest:[.08,.02,0],neck:[-.10,0,0],head:[-.08,0,0],ra:[-.30,-.06,1],rf:[-.06,-.04,1],w:[.05,.02,1],wface:[-1,0,0],exp:shout,sway:.5,wind:1.3}),
 past=V2(hit2,{hy:-.18,spine:[.14,-.34,0],chest:[.05,-.16,0],neck:[-.05,.20,0],head:[-.06,.20,0],ra:[-.85,.02,.50],rf:[-.80,.14,.55],w:[-.62,.22,.75],sway:.45,wind:1}),
 lift=G({hy:-.08,ra:[-.80,-.30,.45],rf:[-.10,.70,.60],w:[-.40,.85,.10],wface:UP});
 m.attack=[[0,I],[.20,load,'out'],[.33,load,'lin'],[.44,over,'in'],[.52,cut,'lin'],[.64,thru,'out'],[.74,thru,'lin'],[1,I,'io']];
 m.attack2=[[0,thru],[.10,open,'io'],[.20,open,'lin'],[.28,back,'io'],[.33,hit2,'lin'],[.42,past,'out'],[.60,past,'lin'],[.82,lift,'io'],[1,I,'io']];
 for(const k of['hurt','defeat','dash','leap'])m[k]=m[k].map(([t,p,e])=>[t,p===I||t===1&&k==='hurt'?p:V2(p,{wface:null,wl:k==='defeat'&&t>.5?[.55,-.30,.80]:[.45,-.25,.85]}),e])}
// both blades are drawn back to the same side, wound up, and stay there through the whole turn; they come round only when he lands
const BOTH={ra:[-.96,-.30,-.22],rf:[-.86,-.10,-.42],w:[-.84,.10,-.56],la:[-.10,-.34,.98],lf:[-.98,-.12,.16],wl:[-.94,-.16,-.30],wface:[0,-1,0]};
const SPIN=[V2(mk({hy:-.28,sp:[.34,-.62,0],ch:[.12,-.34,0],ne:[-.10,.36,0],he:[-.14,.38,0],L:[[.36,-.75,.85],[.10,-1,-.55]],R:[[-.40,-.85,.25],[-.16,-.75,-.95]],ra:[-1,0,0],rf:[-1,0,0],w:[-1,0,0],exp:ang,sway:0,wind:.2}),BOTH),
 V2(mk({hy:0,sp:[-.06,-.56,0],ch:[-.06,-.30,0],ne:[-.18,.30,0],he:[-.36,.30,0],L:[[.42,-1,.20],[.20,-1,-.45]],R:[[-.46,-1,-.25],[-.20,-.85,-.75]],ra:[-1,0,0],rf:[-1,0,0],w:[-1,0,0],exp:shout,sway:.4,wind:1.2}),BOTH),
 // out of the turn: he drops feet first with both swords still drawn back on the same side, then swings them straight through
 V2(mk({hy:-.20,sp:[.26,-.46,.06],ch:[.10,-.26,0],ne:[-.14,.30,0],he:[-.20,.32,0],L:[[.75,-.75,.75],[.25,-1,-.45]],R:[[-.62,-.85,.10],[-.20,-.70,-.95]],ra:[-1,0,0],rf:[-1,0,0],w:[-1,0,0],exp:shout,sway:.6,wind:1.4}),{ra:[-.98,-.16,-.12],rf:[-.90,.06,-.36],w:[-.86,.28,-.42],la:[-.16,-.26,1],lf:[-.98,.02,.20],wl:[-.95,.08,-.26],wface:[0,-1,0]}),
 V2(mk({hy:-.38,sp:[.30,.46,-.14],ch:[.12,.24,-.06],ne:[-.12,-.20,0],he:[-.14,-.16,0],L:[[.95,-.75,.40],[.10,-1,-.18]],R:[[-.70,-.85,.42],[-.34,-.80,-.80]],ra:[-1,0,0],rf:[-1,0,0],w:[-1,0,0],exp:shout,sway:.6,wind:1.4}),{ra:[.02,-.42,1],rf:[.92,-.34,.42],w:[.90,-.22,.30],la:[.86,-.45,.42],lf:[.94,-.40,.20],wl:[.92,-.34,.10],wface:[0,-1,0]})];
function spinFrame(I,i){const s=i>2&&i<11,p=i<1?mixP(I,SPIN[0],.55):i<2?SPIN[0]:i<3?mixP(SPIN[0],SPIN[1],.6):s?SPIN[1]:SPIN[i-9];return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/8,tilt:s?74:i===2?30:i===11?38:0,turn:s?(i-3)*-45:i===2?-26:i===11?-14:i===12?-30:0}}
// Blades that fly by themselves: they lunge at the enemy, then scissor across. The arms stay crossed for the second blow.
function floating(m,S){const I=S.idle,W=S.wind,H=S.hit,F=(p,fR,w,fL,wl,o={})=>V2(p,{fR,w,fL,wl,...o}),coil=F(W,[-.74,.42,-.5],[-.05,.1,1],[.52,.66,-.5],[.05,.1,1]),
 thru=F(H,[-.12,.3,1.25],[.14,-.06,1],[.12,.3,1.25],[-.14,-.06,1]),op=F(W,[-.75,.7,.55],[-.9,.75,.5],[.75,.7,.55],[.9,.75,.5],{sway:.3}),x=F(W,[-.1,.35,1.0],[.85,-.5,.5],[.1,.5,1.0],[-.85,-.5,.5],{spine:[.06,.1,0],exp:shout,sway:.4,wind:1}),x2=F(x,[.15,.15,.95],[1,-.75,.2],[-.15,.3,.95],[-1,-.75,.2]);
 m.attack=[[0,I],[.2,W,'out'],[.36,coil,'io'],[.52,H,'in'],[.62,thru,'out'],[.76,thru,'lin'],[1,I,'io']];m.attack2=[[0,thru],[.16,op,'out'],[.34,x,'in'],[.44,x2,'out'],[.6,x2,'lin'],[1,I,'io']];
 for(const k of['hurt','defeat'])m[k]=m[k].map(([t,p,e],i)=>{const d=k==='defeat',f=d?Math.min(1,i/2):0,y=.02*(1-f)+.42*f;return[t,V2(p,{fR:[-.62,y,.05],fL:[.62,y,.05],w:d&&i>1?[-.1,-1,.05]:[-.3,1,-.1],wl:d&&i>1?[.1,-1,.05]:[.3,1,-.1]}),e]})}
// When each frame is taken. Frames crowd into the strike, where the eye needs them; HIT is the frame that lands.
const AT={attack:[0,.07,.14,.22,.33,.375,.41,.44,.467,.493,.52,.57,.66,.8,.9,1],attack2:[0,.1,.17,.2,.23,.26,.29,.33,.38,.46,.62,.8,1],cast:[0,.1,.2,.26,.32,.37,.42,.47,.55,.68,.8,.9,1]};
const HIT={attack:10,attack2:7,cast:6},MHIT={attack:7,attack2:7,cast:4};
const at=(A,i)=>{const k=Math.min(A.length-2,Math.floor(i));return lp(A[k],A[k+1],i-k)};
// The great bosses move in more, finer steps than there are poses written down: i may lie between two frames.
const FINE={mon:{attack:24,cast:24},boss:{attack:24,attack2:20,cast:24}};
// Guarding: the weapon goes up across the body, the knees give, the back foot digs in. Six pictures: 0 and 1 on the way there, 2 holds; 3 and 4 take a blow on it, 5 pushes back up.
const GUARDS={};function guard(st,i,how='guard'){if(how==='fall')return fall(st,i);const key=st+how;if(!GUARDS[key]){const I=ST[st].idle,air=/^god/.test(st),up=/^(pole|scythe|staff|lantern|godpole|godcast|warlord|admiral)$/.test(st),
 legs=air?{lu:[.20,-.70,.75],ll:[.06,-1,-.55],ru:[-.22,-1,-.10],rl:[-.10,-.75,-.95]}:{lu:[.34,-.80,.80],ll:[.08,-1,-.34],ru:[-.38,-.95,-.55],rl:[-.18,-.85,-.85]},
 low=air?{lu:[.24,-.35,1],ll:[.08,-1,-.60],ru:[-.26,-.90,.15],rl:[-.12,-.50,-1]}:{lu:[.46,-.50,.95],ll:[.10,-1,-.45],ru:[-.48,-.80,-.25],rl:[-.20,-.62,-1]},
 h=air?-.02:-.17,d=air?-.10:-.33,G=o=>V2(I,o),
 stand={hy:h,spine:[.10,-.10,0],chest:[-.02,-.06,0],neck:[-.04,.08,0],head:[-.16,.10,0],...legs,exp:{angry:.8},sway:-.12,wind:-.3},
 sunk={hy:d,spine:[.34,-.12,0],chest:[.08,-.06,0],neck:[-.10,.08,0],head:[-.02,.10,.06],...low,exp:{angry:.7,blink:.8},sway:-.32,wind:-.9};
 let a,b;
 const cross={ra:[-.42,.02,.92],rf:[.62,.72,.30],la:[.42,-.06,.95],lf:[-.62,.74,.36],two:0},crossed={ra:[-.44,-.18,.90],rf:[.70,.66,.05],la:[.44,-.26,.92],lf:[-.70,.68,.10],two:0},
 bar=(w,two,o={})=>({ra:[-.60,.66,.62],rf:[-.02,.86,.62],w,two,...o}),pressed=(w,two,o={})=>({ra:[-.70,.36,.66],rf:[-.06,.92,.48],w,two,...o});
 if(st==='goddual'){a={...stand,ra:I.v.ra,fR:[-.24,.42,.62],w:[.62,.78,.06],fL:[.24,.42,.66],wl:[-.62,.78,.06]};b={...sunk,fR:[-.28,.26,.42],w:[.78,.60,-.06],fL:[.28,.26,.46],wl:[-.78,.60,-.06]}}
 else if(st==='forge'){a={...stand,ra:[-.40,-.40,.82],rf:[.16,1,.12],w:[.1,1,.1],la:[.36,-.40,.86],lf:[-.18,1,.16]};b={...sunk,ra:[-.40,-.62,.70],rf:[.22,1,-.02],w:[.1,1,0],la:[.36,-.62,.74],lf:[-.24,1,.02]}}
 else if(st==='twin'||st==='wings'){a={...stand,ra:[-.44,.06,.90],rf:[.22,.72,.66],w:[.74,.66,.10],la:[.44,.0,.92],lf:[-.22,.72,.70],two:0,wl:[-.74,.66,.10]};b={...sunk,ra:[-.50,-.20,.84],rf:[.24,.86,.40],w:[.86,.50,.0],la:[.50,-.26,.86],lf:[-.24,.86,.44],two:0,wl:[-.86,.50,.0]}}
 else if(st==='weaver'){a={...stand,ra:[-.40,.52,.80],rf:[-.02,.90,.45],la:[.44,.48,.84],lf:[.06,.92,.45]};b={...sunk,ra:[-.48,.24,.80],rf:[-.02,.94,.34],la:[.50,.20,.84],lf:[.04,.94,.34]}} // the needle comes round and bars the way over her hands
 else if(st==='fan'){a={...stand,...cross,w:[.20,.95,.25]};b={...sunk,...crossed,w:[.35,.92,.0]}}
 else if(st==='parasol'){a={...stand,ra:[-.50,.42,.80],rf:[-.02,.80,.55],w:[.16,.90,.44],la:[.40,-.30,.86],lf:[-.34,.34,.88],two:0};b={...sunk,ra:[-.58,.12,.74],rf:[-.04,.88,.45],w:[.14,.96,.28],la:[.42,-.46,.74],lf:[-.36,.46,.80],two:0}}
 else if(st==='marksman'){a={...stand,head:[-.10,.10,0],gp:[-.10,.45,.20],w:[.86,.12,.48],two:.335,wface:[0,-1,-.2]};b={...sunk,spine:[.22,-.12,0],chest:[.04,-.06,0],neck:[-.08,.08,0],head:[-.12,.10,.04],gp:[-.12,.36,.24],w:[.86,-.06,.48],two:.335,wface:[0,-1,-.2]}} // overhead in both hands, lock and stock in front of her hat
 else{const n=up?.46:st==='bow'?.30:.34;a={...stand,...bar([.96,.24,.12],n)};b={...sunk,...pressed([.98,.12,.04],n)}}
 if(how==='brace')[a,b]=braced(st,stand,sunk);if(how==='root')[a,b]=rooted(st,stand,sunk,air);
 const A=G(a),B=G(b);GUARDS[key]=[mixP(I,A,.38),mixP(I,A,.84),A,mixP(A,B,.75),B,mixP(A,B,.35)]}return GUARDS[key][i]}
// Against what comes straight at them: the weapon stands upright before the body, the free hand behind it, all their weight leaning in.
function braced(st,stand,sunk){const s={...stand,spine:[.20,-.16,0],neck:[-.08,.10,0],head:[-.06,.12,0],sway:-.22,wind:-.7},k={...sunk,hy:sunk.hy+.05,spine:[.34,-.10,0],head:[.06,.08,.04],sway:-.42,wind:-1.3},
 bar=(w,two,o)=>[{...s,ra:[-.46,-.42,.88],rf:[.34,.16,.98],w,two,...o},{...k,ra:[-.52,-.56,.70],rf:[.42,.34,.72],w:[w[0]+.10,w[1],w[2]-.22],two,...o}];
 if(st==='goddual')return[{...s,fR:[-.16,.10,.62],w:[.52,.86,.04],fL:[.16,.10,.68],wl:[-.52,.86,.04]},{...k,fR:[-.16,.06,.46],w:[.60,.80,-.08],fL:[.16,.06,.50],wl:[-.60,.80,-.08]}];
 if(st==='forge')return[{...s,ra:[-.34,-.62,.80],rf:[.20,.98,.30],w:[.1,1,.1],la:[.30,-.62,.84],lf:[-.22,.98,.34]},{...k,ra:[-.34,-.76,.62],rf:[.24,1,.12],w:[.1,1,0],la:[.30,-.76,.66],lf:[-.26,1,.14]}];
 if(st==='twin'||st==='wings')return[{...s,ra:[-.42,-.40,.90],rf:[.30,.30,.92],w:[.50,.86,.10],la:[.42,-.44,.92],lf:[-.30,.30,.96],two:0,wl:[-.50,.86,.10]},{...k,ra:[-.48,-.56,.74],rf:[.32,.46,.72],w:[.60,.80,-.04],la:[.48,-.60,.76],lf:[-.32,.46,.76],two:0,wl:[-.60,.80,-.04]}];
 if(st==='fan')return[{...s,ra:[-.40,-.34,.92],rf:[.20,.10,1],w:[.10,.80,.60],la:[.40,-.40,.90],lf:[-.44,.20,.90],two:0},{...k,ra:[-.46,-.50,.74],rf:[.24,.30,.82],w:[.12,.92,.36],la:[.44,-.54,.74],lf:[-.46,.36,.72],two:0}];
 if(st==='parasol')return[{...s,ra:[-.46,-.30,.92],rf:[.06,.10,1],w:[.10,.10,1],la:[.42,-.44,.86],lf:[-.36,.16,.92],two:0},{...k,ra:[-.52,-.46,.72],rf:[.02,.26,.88],w:[.08,.26,.96],la:[.44,-.58,.70],lf:[-.38,.34,.78],two:0}];
 if(st==='marksman')return[{...s,gp:[-.05,-.16,.26],w:[.44,.86,.24],two:.335,wface:[0,-1,.2]},{...k,gp:[-.08,-.20,.22],w:[.52,.84,.08],two:.335,wface:[0,-1,.2]}];
 if(st==='weaver')return[{...s,ra:[-.42,-.30,.92],rf:[.06,.70,.72],la:[.42,-.34,.94],lf:[-.02,.72,.72]},{...k,ra:[-.46,-.44,.74],rf:[.08,.80,.50],la:[.46,-.48,.76],lf:[-.04,.82,.50]}];
 const long=/^(pole|scythe|staff|lantern|godpole|godcast|warlord|admiral)$/.test(st);return long?bar([.30,.94,.12],.44,{}):bar([.26,.95,.16],st==='bow'?.28:.36,{})}
// Against what comes through the ground, or from every side at once: down on one knee, the weapon set hard on the floor, head low.
function rooted(st,stand,sunk,air){const L=air?{lu:[.26,-.42,1],ll:[.06,-1,-.30],ru:[-.22,-.95,.20],rl:[-.12,-.30,-1]}:{lu:[.30,-.34,1],ll:[.06,-1,-.24],ru:[-.26,-1,.06],rl:[-.12,-.22,-1]},
 s={...stand,...L,hy:-.42,spine:[.26,-.12,0],chest:[.10,-.06,0],neck:[-.06,.08,0],head:[.02,.10,0],sway:.10,wind:.2},k={...s,hy:-.47,spine:[.46,-.10,0],chest:[.16,-.04,0],head:[.20,.06,.04],exp:sunk.exp,sway:-.30,wind:-.8},
 pair=(o,q)=>[{...s,...o},{...k,...q}];
 if(st==='goddual')return pair({fR:[-.24,-.04,.60],w:[.10,-1,.06],fL:[.26,-.04,.64],wl:[-.10,-1,.06]},{fR:[-.24,-.10,.56],w:[.16,-1,.02],fL:[.26,-.10,.60],wl:[-.16,-1,.02]});
 if(st==='forge')return pair({ra:[-.30,-.80,.62],rf:[.02,-1,.34],w:[0,-1,.2],la:[.40,-.30,.84],lf:[-.40,.80,.40]},{ra:[-.26,-.90,.50],rf:[.02,-1,.20],w:[0,-1,.1],la:[.38,-.46,.74],lf:[-.44,.80,.24]});
 if(st==='twin'||st==='wings')return pair({ra:[-.40,-.50,.80],rf:[.02,-.30,.95],w:[-.05,-.78,.64],la:[.40,-.50,.80],lf:[-.02,-.30,.95],wl:[.10,-.78,.64],two:0},{ra:[-.40,-.62,.66],rf:[.02,-.40,.88],w:[-.05,-.82,.58],la:[.40,-.62,.66],lf:[-.02,-.40,.88],wl:[.10,-.82,.58],two:0});
 if(st==='fan')return pair({ra:[-.36,-.40,.86],rf:[.10,-.20,1],w:[.10,.30,.95],la:[.34,-1,.40],lf:[.02,-1,.30],two:0},{ra:[-.40,-.52,.72],rf:[.10,-.10,.90],w:[.10,.56,.82],la:[.32,-1,.44],lf:[0,-1,.26],two:0});
 if(st==='parasol')return pair({ra:[-.40,-.44,.84],rf:[.06,-.16,1],w:[.06,-.10,1],la:[.34,-1,.40],lf:[.02,-1,.30],two:0},{ra:[-.44,-.56,.70],rf:[.04,-.04,.90],w:[.05,.06,1],la:[.32,-1,.44],lf:[0,-1,.26],two:0});
 if(st==='marksman')return pair({gp:[.0,-.24,.24],w:[.16,.97,.14],two:.335,wface:[0,-.2,1]},{gp:[-.02,-.26,.22],w:[.24,.96,.02],two:.335,wface:[0,-.2,1]});
 if(st==='weaver')return pair({ra:[-.36,-.60,.80],rf:[.06,-.10,1],la:[.36,-.60,.82],lf:[-.02,-.10,1]},{ra:[-.36,-.74,.66],rf:[.06,-.16,.90],la:[.36,-.74,.68],lf:[-.02,-.16,.90]});
 if(/^(pole|scythe|staff|lantern|godpole|godcast|warlord|admiral)$/.test(st))return pair({ra:[-.44,-.16,.92],rf:[.16,.24,.98],w:[.06,1,.10],two:-.26,wface:[-1,0,.4]},{ra:[-.46,-.34,.78],rf:[.18,.30,.86],w:[.12,.99,.0],two:-.26,wface:[-1,0,.4]});
 return pair({ra:[-.30,-.34,.92],rf:[.28,-.16,.98],w:[.04,-.80,.62],two:-.12},{ra:[-.30,-.48,.78],rf:[.28,-.26,.90],w:[.04,-.84,.55],two:-.12})}
// Knocked off their feet: 0 the blow, 1 and 2 through the air, 3 the back strikes the ground, 4 the legs come down after it, 5 lying. Then 6 the knees
// draw up, 7 they rock forward to sit on one hand, 8 over onto a knee, 9 the weapon set down, 10 up, 11 back on guard.
// Whoever wears wings or a halo never lies down: they are flung back, catch themselves, and come to a stop on one knee and one hand.
const FALLS={};function fall(st,i,hung){const key=st+(hung?'+':'');if(!FALLS[key]){const I=ST[st].idle,G=o=>V2(I,o),P=(o,roll=0,rise=0)=>({p:G({...arm,...o}),roll,rise}),arm={},
 own=st==='goddual'?{fR:[-.34,-.10,.10],w:[.10,-1,.12],fL:[.36,-.10,.10],wl:[-.10,-1,.12]}:st==='marksman'?{gp:[.0,-.40,.16],w:[.30,-.90,.24],two:0}:{two:0};
 const down={w:[.06,-1,.18],wl:[.10,-1,.22]},K={lu:[.24,-.42,1],ll:[.06,-1,-.24],ru:[-.24,-1,.02],rl:[-.12,-.26,-1]},hurtF={sad:.4,blink:1,oh:.5},grim={angry:.7},shut={blink:1,sad:.3},
 F=(o,roll,rise)=>P({...own,...o},roll,rise),
 hitP=F({hy:-.10,spine:[.34,-.06,0],chest:[.18,0,0],neck:[.10,0,0],head:[.26,.04,0],lu:[.18,-.80,.62],ll:[.06,-1,.10],ru:[-.20,-.95,.36],rl:[-.10,-1,-.10],ra:[-.56,-.40,.80],rf:[-.20,.02,1],la:[.56,-.36,.82],lf:[.20,.10,1],w:[-.30,.10,.95],wl:[.30,.10,.95],...(st==='goddual'?{fR:[-.40,.10,.30],fL:[.40,.16,.30]}:{}),exp:hurtF,sway:.36,wind:1.2},6,.03),
 air1=F({hy:-.04,spine:[.24,-.04,0],chest:[.10,0,0],neck:[.04,0,0],head:[.10,.04,0],lu:[.20,-.60,.86],ll:[.08,-.80,.50],ru:[-.22,-.80,.62],rl:[-.10,-.95,.10],ra:[-.80,.10,.70],rf:[-.40,.30,.90],la:[.80,.20,.66],lf:[.40,.44,.84],w:[-.40,.20,.90],wl:[.40,.20,.90],exp:hurtF,sway:.5,wind:1.5},32,.10),
 air2=F({hy:-.02,spine:[-.06,-.04,0],chest:[-.06,0,0],neck:[-.06,0,0],head:[-.16,.04,0],lu:[.20,-.62,.80],ll:[.08,-.96,.10],ru:[-.24,-.86,.50],rl:[-.12,-.90,-.40],ra:[-.95,.20,.40],rf:[-.70,.10,.70],la:[.92,.36,.40],lf:[.60,.30,.72],w:[-.50,-.50,.70],wl:[.50,-.50,.70],exp:hurtF,sway:.5,wind:1.4},66,.10),
 slam=F({hy:-.02,spine:[.14,0,0],chest:[.06,0,0],neck:[.10,0,0],head:[.20,.04,0],lu:[.22,-.34,.94],ll:[.08,-.66,.74],ru:[-.24,-.62,.78],rl:[-.12,-.90,.30],ra:[-.92,.10,.20],rf:[-.80,.06,.50],la:[.90,.30,.42],lf:[.70,.44,.56],...down,exp:hurtF,sway:.02,wind:.6},88,0),
 bounce=F({hy:0,spine:[-.04,0,0],chest:[-.04,0,0],head:[-.06,.06,0],lu:[.20,-.86,.46],ll:[.06,-1,-.06],ru:[-.22,-.98,.20],rl:[-.10,-.94,-.26],ra:[-.92,-.30,.06],rf:[-.80,-.30,.16],la:[.86,-.10,.16],lf:[.70,.02,.30],...down,exp:shut,sway:.1,wind:.2},90,.05),
 lying=F({hy:0,spine:[0,0,.03],chest:[0,0,0],neck:[.06,.10,0],head:[.06,.26,0],lu:[.22,-.92,.44],ll:[.08,-.92,-.42],ru:[-.18,-1,.02],rl:[-.10,-1,-.02],ra:[-.80,-.66,-.04],rf:[-.60,-.80,.06],la:[.80,-.50,-.02],lf:[.20,-.80,.36],...down,exp:shut,sway:.02,wind:0},90,0),
 curl=F({hy:0,spine:[.44,-.04,0],chest:[.24,0,0],neck:[.16,0,0],head:[.16,.06,0],lu:[.22,-.10,1],ll:[.08,-1,-.30],ru:[-.22,-.30,1],rl:[-.10,-1,-.36],ra:[-.70,-.66,-.10],rf:[-.40,-.90,.10],la:[.56,-.40,.60],lf:[.10,-.20,.95],...down,exp:grim,sway:.05,wind:.1},72,0),
 sit=F({hy:-.02,spine:[.52,.10,0],chest:[.20,.06,0],neck:[-.10,0,0],head:[-.06,.06,0],lu:[.24,.06,1],ll:[.08,-1,-.10],ru:[-.30,-.40,.90],rl:[-.10,-.80,-.80],ra:[-.60,-.80,-.24],rf:[-.40,-1,-.10],la:[.40,-.30,.90],lf:[-.10,-.10,1],w:[-.20,-.10,1],wl:[.2,-.2,1],exp:grim,sway:.10,wind:.2},26,-.22),
 knee=F({hy:-.50,spine:[.50,-.10,0],chest:[.18,0,0],neck:[-.10,.04,0],head:[-.04,.08,0],...K,ra:[-.44,-.80,.46],rf:[-.10,-.76,.70],la:[.36,-.90,.40],lf:[.0,-1,.30],w:[.10,-.20,1],wl:[.10,-.30,1],exp:grim,sway:.16,wind:.4},0,0),
 plant=F({hy:-.38,spine:[.34,-.14,0],chest:[.10,-.04,0],neck:[-.14,.08,0],head:[-.16,.12,0],...K,lu:[.28,-.56,.95],ru:[-.28,-.95,-.10],rl:[-.14,-.50,-.95],ra:[-.40,-.60,.76],rf:[.10,-.20,1],la:[.50,-.80,.50],lf:[.0,-.60,.90],w:[.16,.20,.97],wl:[.10,.10,1],exp:grim,sway:.26,wind:.7},0,0),
 up={p:mixP(plant.p,I,.62),roll:0,rise:0},end={p:mixP(plant.p,I,.90),roll:0,rise:0};
 let L=[hitP,air1,air2,slam,bounce,lying,curl,sit,knee,plant,up,end];
 if(hung){const fl1=F({hy:-.06,spine:[-.20,-.20,0],chest:[-.10,-.10,0],neck:[.10,.14,0],head:[.14,.16,0],lu:[.22,-.62,.84],ll:[.08,-.96,-.10],ru:[-.24,-.90,.10],rl:[-.12,-.60,-.85],ra:[-.86,.10,.44],rf:[-.60,.34,.72],la:[.86,.26,.40],lf:[.54,.50,.66],w:[-.50,.10,.80],wl:[.5,.1,.8],exp:hurtF,sway:.46,wind:1.5},24,.16),
  fl2=F({hy:-.24,spine:[.30,-.20,0],chest:[.12,-.06,0],neck:[-.06,.10,0],head:[-.04,.14,0],lu:[.28,-.50,.95],ll:[.08,-1,-.30],ru:[-.28,-.90,-.10],rl:[-.14,-.30,-1],ra:[-.86,-.10,-.40],rf:[-.70,.10,-.50],la:[.40,-.90,.50],lf:[.10,-1,.40],w:[-.60,.10,-.80],wl:[.5,-.4,.8],exp:grim,sway:.50,wind:1.4},12,.10),
  skid=F({hy:-.52,spine:[.56,-.14,0],chest:[.20,-.04,0],neck:[-.16,.06,0],head:[-.18,.12,0],lu:[.34,-.24,1],ll:[.08,-1,-.10],ru:[-.36,-.90,-.40],rl:[-.16,-.20,-1],ra:[-.88,-.20,-.36],rf:[-.76,.12,-.40],la:[.30,-1,.46],lf:[.02,-1,.20],w:[-.70,.16,-.70],wl:[.4,-.6,.7],exp:grim,sway:.44,wind:1.5},0,0),
  held={p:V2(skid.p,{hy:-.54,spine:[.62,-.10,0],head:[-.06,.10,0],sway:.26,wind:.8}),roll:0,rise:0},low={p:V2(skid.p,{hy:-.54,spine:[.66,-.08,0],neck:[.06,.04,0],head:[.16,.06,0],ra:[-.60,-.70,-.10],rf:[-.40,-.80,.30],w:[-.30,-.30,.90],exp:shut,sway:.08,wind:.2}),roll:0,rise:0},
  look={p:V2(low.p,{spine:[.54,-.12,0],neck:[-.14,.08,0],head:[-.20,.12,0],exp:grim,sway:.10,wind:.4}),roll:0,rise:0};
  L=[hitP,fl1,fl2,skid,held,low,look,{p:mixP(look.p,plant.p,.45),roll:0,rise:0},{p:mixP(look.p,plant.p,.85),roll:0,rise:0},plant,up,end]}
 // twenty pictures: the twelve above, with one between wherever the body travels far
 const mid=(a,b,k,rise)=>{const A=L[a],B=L[b];return{p:mixP(A.p,B.p,k),roll:A.roll+(B.roll-A.roll)*k,rise:rise??A.rise+(B.rise-A.rise)*k}};
 FALLS[key]=hung?[L[0],mid(0,1,.5),L[1],mid(1,2,.5),L[2],mid(2,3,.55,-.16),L[3],mid(3,4,.6),L[4],L[5],mid(5,6,.6),L[6],mid(6,7,.5),L[7],mid(7,8,.5),L[8],mid(8,9,.6),L[9],L[10],L[11]]
  :[L[0],mid(0,1,.5),L[1],mid(1,2,.5),L[2],mid(2,3,.5),L[3],L[4],mid(4,5,.6),L[5],mid(5,6,.5),L[6],mid(6,7,.5,-.06),L[7],mid(7,8,.5,-.17),L[8],mid(8,9,.5),L[9],L[10],L[11]]}return FALLS[key][i]}
// Great attacks of enemies who are people, on pages of their own (_big). n pictures; f(st,i) is one of them.
// Severin: he sinks and the axe goes down behind him (0-7); he runs, low, dragging it through the ground (8-19, over and over); the front foot plants (20);
// the axe is torn up through them and on over his head (21-29); it turns in his hands (29-33); it comes down with the whole body behind it (34-38);
// it stays where it struck (39-46) and is wrenched out again (47-57).
const OT=Math.PI*2;
const OWN={severin:{n:58,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},ease=t=>t*t*(3-2*t);
 const P=(o)=>({...mk({exp:ang,sway:.15,wind:.4,...LG.stand,...o}),wmix:1});
 const run=k=>{const s=Math.sin(k*OT),c=Math.cos(k*OT),shin=(s,c)=>.10+.95*s-1.5*Math.max(0,c);return{L:[[.10,-1,.25+.95*s],[.04,-1,shin(s,c)]],R:[[-.12,-1,.25-.95*s],[-.05,-1,shin(-s,-c)]],hy:-.20+.05*Math.abs(c)}};
 const drag={ra:[.10,-.95,.42],rf:[.80,-.50,.18],w:[.86,-.34,-.52],wface:[0,-1,.1],two:.30};
 const low=P({...drag,hy:-.38,sp:[.62,.34,0],ch:[.24,.22,0],ne:[-.40,-.26,0],he:[-.30,-.22,0],L:[[.16,-.70,1],[.05,-1,-.24]],R:[[-.22,-1,-.60],[-.12,-.62,-1]],sway:.25,wind:.5});
 const gait=k=>P({...drag,...run(k),sp:[.78,.30+.10*Math.sin(k*OT),0],ch:[.26,.18,0],ne:[-.46,-.22,0],he:[-.36,-.20,0],sway:.45,wind:1.1});
 const plant=P({...drag,hy:-.44,sp:[.62,.62,0],ch:[.22,.34,0],ne:[-.38,-.48,0],he:[-.30,-.38,0],L:[[.18,-.50,1],[.05,-1,-.04]],R:[[-.22,-1,-.78],[-.12,-.50,-1]],sway:.2,wind:.5});
 const legsUp={L:[[.15,-1,.62],[.05,-1,-.10]],R:[[-.20,-1,-.50],[-.10,-1,-.72]]};
 const side=P({hy:-.38,sp:[.50,.22,0],ch:[.16,.12,0],ne:[-.30,-.18,0],he:[-.24,-.16,0],L:[[.18,-.56,1],[.05,-1,-.06]],R:[[-.22,-1,-.74],[-.12,-.60,-1]],ra:[-.10,-.80,.70],rf:[.35,-.55,.80],w:[.42,-.50,.80],wface:[-.5,.2,.6],two:.30,sway:.3,wind:.8,exp:shout});
 const fore=P({hy:-.16,sp:[.0,-.16,0],ch:[-.06,-.10,0],ne:[.02,.10,0],he:[-.04,.10,0],...legsUp,ra:[-.30,-.05,1],rf:[-.05,.35,1],w:[-.22,.30,1],wface:[0,1,-.20],two:.30,sway:.4,wind:1,exp:shout});
 const up=P({hy:-.02,sp:[-.14,.10,0],ch:[-.12,.06,0],ne:[.02,-.04,0],he:[-.12,-.04,0],...legsUp,ra:[-.34,1,.40],rf:[.16,1,.16],w:[-.04,1,.10],wface:[0,.10,-1],two:-.34,sway:.4,wind:.9,exp:shout});
 const over=P({hy:.03,sp:[-.52,.0,0],ch:[-.30,0,0],ne:[.26,0,0],he:[.22,0,0],L:[[.15,-1,.42],[.05,-1,-.02]],R:[[-.19,-1,-.36],[-.10,-1,-.62]],ra:[-.40,1,-.08],rf:[.22,.92,-.46],w:[.04,.52,-1],wface:[.5,-.55,-.4],two:-.34,sway:.25,wind:.5});
 const over2={...over,wface:[0,.9,.45]};
 const top=P({hy:-.04,sp:[-.06,.04,0],ch:[.0,.02,0],ne:[.04,0,0],he:[.06,0,0],L:[[.16,-1,.74],[.05,-1,-.10]],R:[[-.19,-1,-.46],[-.10,-1,-.80]],ra:[-.34,1,.34],rf:[.16,.94,.40],w:[.0,1,.30],wface:[0,-.25,1],two:-.34,sway:.4,wind:.9,exp:shout});
 const down=P({hy:-.30,sp:[.62,.06,0],ch:[.22,.04,0],ne:[-.24,0,0],he:[-.16,0,0],L:[[.17,-.80,.98],[.05,-1,-.12]],R:[[-.21,-1,-.62],[-.12,-.90,-.95]],ra:[-.26,.12,1],rf:[.12,.0,1],w:[.0,.18,1],wface:[0,-1,.18],two:-.34,sway:.5,wind:1.2,exp:shout});
 const deep=P({hy:-.56,sp:[1.06,.06,0],ch:[.36,.04,0],ne:[-.58,0,0],he:[-.46,0,0],L:[[.20,-.30,1],[.05,-1,.02]],R:[[-.24,-.92,-1],[-.12,-.30,-1]],ra:[-.24,-.50,1],rf:[.12,-.42,1],w:[.0,-.36,1],wface:[0,-1,-.36],two:-.34,sway:.5,wind:1.3,exp:shout});
 const rest={...deep,sway:.18,wind:.4,exp:ang};
 const pull=P({hy:-.24,sp:[.18,-.20,0],ch:[.06,-.10,0],ne:[-.08,.14,0],he:[-.08,.12,0],L:[[.16,-.90,.72],[.05,-1,-.06]],R:[[-.21,-1,-.58],[-.12,-.92,-.92]],ra:[-.52,-.50,.40],rf:[-.10,.10,1],w:[-.16,.34,1],wface:[0,-1,.34],two:.30,sway:.3,wind:.5});
 const K=[[0,G],[7,low],[8,null],[19,null],[20,plant],[21.4,mixP(plant,side,.55)],[22.8,side],[24.4,fore],[26.2,up],[29,over],[31,{...over,wface:[1,.1,0]}],[33,over2],[34.4,top],[35.6,down],[36.8,deep],[38,mixP(deep,rest,.5)],[40,rest],[46,rest],[51,pull],[57,G]];
 let p;if(i>7&&i<20)p=gait((i-8)/12);else{let k=0;while(K[k+1][0]<i)k++;const[a,A]=K[k],[b,B]=K[k+1],u=(i-a)/(b-a);p=mixP(A||plant,B||plant,b-a>2?ease(u):u);p.exp=(u<.5?A||plant:B).exp}
 if(i===37)p.hy-=.02;
 const pose=fin(p);pose.flat=1;const c=[.74,.12,.67],f=pose.wface,q=.88*(f[0]*c[0]+f[1]*c[1]+f[2]*c[2]);pose.wface=f.map((x,j)=>x-q*c[j]); // the broad of the axe stays towards us
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,ground:1}}},
// King Osric: he takes the sword off his shoulder and lets it hang (0-8); he walks (9-24, which repeats); one backhand, with one hand (25-40);
// both hands, up over the shoulder (41-57), one stroke from shoulder to hip (58-68). He straightens, turns his back on them (69-80) and walks (81-96, repeats);
// he stands, and sets the point on the stone (97-103); at home he turns round (104-114).
orderking:{n:115,cut:58,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},rad=Math.PI/180,S=Math.sin,C=Math.cos;
 const B=x=>{const R=[-.67,0,.74],U=[-.12,.98,-.11*x],K=[.73*x,.16,.66*x],on=(r,u,c)=>nz([0,1,2].map(k=>R[k]*r+U[k]*u+K[k]*c));return{S:(a,c=0)=>on(C(a*rad),S(a*rad),c),H:(a,u=0)=>on(C(a*rad),u,S(a*rad))}}; // as for Kael
 const{S:Z,H}=B(1),{S:Y}=B(-1); // out: he faces them; Y: with his back to them, where 0 is away from them
 const P=o=>({...mk({exp:calm,sway:.12,wind:.35,two:0,...LG.stand,...o}),wmix:1}),T=(p,turn)=>({...p,turn});
 const step={L:[[.16,-.66,.96],[.05,-1,-.10]],R:[[-.22,-1,-.62],[-.12,-.84,-.92]]},deep={L:[[.20,-.36,1],[.06,-1,0]],R:[[-.26,-.84,-1],[-.12,-.38,-1]]};
 const hang={ra:[-.52,-1,.10],rf:[-.26,-.92,.42],w:[-.18,-.62,.80],la:[.42,-1,-.08],lf:[.20,-1,.30]};
 const low=P({...hang,hy:-.02,sp:[-.04,.02,0],ch:[-.06,.02,0],ne:[.03,-.02,0],he:[.06,-.03,0]});
 // a king's walk: upright, slow, the whole foot at once
 const stride=(k,q=1)=>{const s=S(k*OT),c=C(k*OT),shin=(s,c)=>-.04+.52*s-1.05*Math.max(0,c);return{L:[[.09,-1,.08+.58*s],[.04,-1,shin(s,c)]],R:[[-.10,-1,.08-.58*s],[-.05,-1,shin(-s,-c)]],hy:-.045+.035*Math.abs(c)}};
 const walk=k=>{const s=S(k*OT),c=C(k*OT);return P({...hang,...stride(k),sp:[-.02,.07*s,.02*c],ch:[-.05,.06*s,0],ne:[.03,-.05*s,0],he:[.07,-.06*s,0],ra:[-.52,-1,.10-.12*s],rf:[-.26,-.92,.42-.08*s],la:[.42,-1,-.06+.30*s],lf:[.20,-1,.30+.26*s],sway:.28,wind:.6})};
 const away=k=>{const s=S(k*OT),c=C(k*OT);return T(P({...stride(k),sp:[-.02,.07*s,.02*c],ch:[-.05,.06*s,0],ne:[.03,-.05*s,0],he:[.05,-.06*s,0],ra:Y(-100,-.34),rf:Y(-84,-.10),w:Y(-34,.10),la:[.42,-1,-.06+.30*s],lf:[.20,-1,.30+.26*s],sway:.28,wind:.6}),180)};
 // the back of his hand: from his near hip, out across them and away
 const a0=P({hy:-.14,sp:[.12,.52,0],ch:[.06,.30,0],ne:[-.06,-.40,0],he:[.0,-.32,0],...step,ra:H(52,-.62),rf:H(96,-.34),w:H(142,-.18),la:[.70,-.90,-.30],lf:[.40,-.90,.0],sway:.2,wind:.6});
 const a1=P({hy:-.17,sp:[.14,.16,0],ch:[.05,.10,0],ne:[-.08,-.12,0],he:[-.02,-.10,0],...step,ra:H(16,-.26),rf:H(26,-.08),w:H(48,.0),la:[.76,-.84,-.40],lf:[.50,-.80,-.20],sway:.5,wind:1.3,exp:ang});
 const a2=P({hy:-.17,sp:[.10,-.18,0],ch:[.02,-.12,0],ne:[-.04,.16,0],he:[-.02,.12,0],...step,ra:H(-22,.06),rf:H(-12,.16),w:H(-4,.22),la:[.80,-.80,-.46],lf:[.56,-.76,-.30],sway:.5,wind:1.4,exp:ang});
 const a3=P({hy:-.15,sp:[.02,-.48,0],ch:[-.04,-.28,0],ne:[.02,.40,0],he:[.0,.30,0],...step,ra:H(-62,.22),rf:H(-58,.40),w:H(-58,.62),la:[.80,-.86,-.36],lf:[.54,-.80,-.20],sway:.3,wind:.9,exp:ang});
 // both hands
 const u0=P({hy:-.08,sp:[-.04,-.30,0],ch:[-.06,-.18,0],ne:[.04,.24,0],he:[.02,.20,0],...LG.wide,ra:Z(58,-.24),rf:Z(76,-.04),w:Z(104,-.10),two:-.27,exp:ang,sway:.2,wind:.6});
 const u1=P({hy:.03,sp:[-.18,-.40,0],ch:[-.14,-.24,0],ne:[.14,.32,0],he:[.16,.28,0],...LG.stand,ra:Z(96,-.26),rf:Z(92,-.02),w:Z(128,-.22),two:-.27,exp:ang,sway:.14,wind:.5});
 const u2=P({hy:.045,sp:[-.22,-.42,0],ch:[-.17,-.25,0],ne:[.17,.33,0],he:[.18,.29,0],...LG.stand,ra:Z(99,-.26),rf:Z(95,-.02),w:Z(134,-.22),two:-.27,exp:ang,sway:.10,wind:.4});
 const s1=P({hy:-.08,sp:[.08,-.14,0],ch:[.02,-.08,0],ne:[-.02,.12,0],he:[-.02,.10,0],...step,ra:Z(62,-.14),rf:Z(48,.02),w:Z(70,-.06),two:-.27,exp:shout,sway:.5,wind:1.3});
 const s2=P({hy:-.24,sp:[.40,.22,0],ch:[.14,.14,0],ne:[-.22,-.16,0],he:[-.16,-.14,0],...deep,ra:Z(8,.06),rf:Z(-8,.12),w:Z(4,.12),two:-.27,exp:shout,sway:.6,wind:1.5});
 const s3=P({hy:-.34,sp:[.56,.48,0],ch:[.18,.28,0],ne:[-.32,-.36,0],he:[-.24,-.26,0],...deep,ra:Z(-46,.24),rf:Z(-66,.34),w:Z(-58,.44),two:-.27,exp:shout,sway:.5,wind:1.3});
 const s4=P({hy:-.36,sp:[.58,.54,0],ch:[.19,.32,0],ne:[-.33,-.40,0],he:[-.24,-.30,0],...deep,ra:Z(-58,.28),rf:Z(-86,.38),w:Z(-88,.48),two:-.27,exp:ang,sway:.3,wind:.8});
 const s5={...s4,exp:calm,sway:.10,wind:.3};
 const r1=T(P({hy:-.14,sp:[.12,.14,0],ch:[.02,.08,0],ne:[-.04,-.08,0],he:[.02,-.08,0],...LG.wide,...hang,sway:.2,wind:.5}),0);
 const r2=T(P({hy:-.05,sp:[.0,-.16,0],ch:[-.04,-.10,0],ne:[.02,.12,0],he:[.05,.12,0],L:[[.14,-1,.26],[.05,-1,-.10]],R:[[-.15,-1,-.10],[-.06,-1,-.24]],ra:[-.52,-1,.16],rf:[-.22,-.92,.40],w:[-.10,-.70,.70],sway:.4,wind:.8}),92);
 const st0=T(P({hy:-.01,sp:[-.04,.0,0],ch:[-.06,.0,0],ne:[.03,0,0],he:[.06,0,0],ra:Y(-72,-.36),rf:Y(-26,-.12),w:Y(-62,.10),exp:{blink:1},sway:.28,wind:.6}),180);
 const st1=T(P({hy:-.02,sp:[-.02,.0,0],ch:[-.05,.0,0],ne:[.05,0,0],he:[.10,0,0],ra:Y(-74,-.34),rf:Y(-34,-.10),w:Y(-88,.04),exp:{blink:1},sway:.30,wind:.62}),180);
 const K=[[0,G],[8,low,'io'],[9,walk(0),'lin'],[24,walk(.94)],[31,a0,'io'],[32,a0],[34,a1,'in'],[36,a2,'lin'],[39,a3,'out'],[41,a3],[46,u0,'io'],[52,u1,'out'],[57,u2,'io'],[59.4,s1,'in'],[61.4,s2,'lin'],[63.2,s3,'lin'],[65,s4,'out'],[68,s5],[73,r1,'io'],[77,r2,'in'],[80.9,away(0),'lin'],[96,away(.94)],[100,st0,'io'],[102,st1,'in'],[103,st1],[109,T(low,86),'in'],[114,G,'out']];
 let p,turn=0;if(i>9&&i<25)p=walk((i-9)/16);else if(i>80&&i<97){p=away((i-81)/16);turn=180}else{p=track(K,i);let n=1;while(n<K.length-1&&i>K[n][0])n++;const A=K[n-1],D=K[n],u=Math.min(1,Math.max(0,(i-A[0])/(D[0]-A[0])));turn=lp(A[1].turn||0,D[1].turn||0,EZ[D[2]||'io'](u))}
 const pose=fin(p);pose.flat=1;const w=pose.wdir,a=(48-turn)*rad,q=nz([S(a),.16,C(a)]),f=nz([q[1]*w[2]-q[2]*w[1],q[2]*w[0]-q[0]*w[2],q[0]*w[1]-q[1]*w[0]]);pose.wface=i<3||i>112?p.wface||f:f;
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,turn,ground:1}}},
// Number Forty-One: the arm wakes and wrenches at him, he holds on, it breaks loose (0-17); it drags him in, half running (18-29);
// it rips across (30-41), it rips back up and nearly takes him off his feet (42-53); it hauls him up by the shoulder (54-68) and comes down (69-76).
// It heaves in the floor, wanting more; he throws his other hand on it and forces it down (77-100), shaking; he gets up, still holding it (101-113).
failed:{n:114,cut:54,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},rad=Math.PI/180,S=Math.sin,C=Math.cos,R=[-.67,0,.74],U=[-.12,.98,-.11],Cc=[.73,.16,.66];
 const Z=(a,c=0)=>nz([0,1,2].map(k=>R[k]*C(a*rad)+U[k]*S(a*rad)+Cc[k]*c)),H=(a,u=0)=>nz([0,1,2].map(k=>R[k]*C(a*rad)+Cc[k]*S(a*rad)+U[k]*u)); // Z: 0 ahead, 90 up, 180 behind; H: 0 ahead, 90 towards us
 const P=o=>({...mk({exp:ang,sway:.2,wind:.6,two:0,...LG.wide,w:o.rf,...o}),wmix:1});
 const step={L:[[.16,-.62,1],[.05,-1,-.10]],R:[[-.22,-1,-.66],[-.12,-.80,-.95]]},deep={L:[[.24,-.30,1],[.08,-1,.02]],R:[[-.30,-.80,-1],[-.14,-.34,-1]]},stepR={R:[[-.16,-.62,1],[-.05,-1,-.10]],L:[[.22,-1,-.66],[.12,-.80,-.95]]},toes={L:[[.13,-1,.20],[.05,-1,-.14]],R:[[-.15,-1,-.18],[-.07,-1,-.34]]},kneel={L:[[.26,-.16,1],[.10,-1,.10]],R:[[-.20,-1,.10],[-.12,-.10,-1]]};
 const grip={la:[-.10,-.62,.80],lf:[-1,.10,.40]};
 // it wakes
 const w1=P({hy:-.10,sp:[-.06,.24,-.10],ch:[-.04,.16,-.06],ne:[.04,-.10,.08],he:[-.16,-.16,.10],...step,ra:[-.80,-.30,.60],rf:[-.40,.40,1],...grip,lf:[-1,.40,.30],sway:.3,wind:.8});
 const w2=P({hy:-.26,sp:[.44,-.06,.10],ch:[.24,-.04,.08],ne:[-.10,.04,0],he:[.10,.06,-.10],...step,ra:[-.60,-1,.36],rf:[-.10,-.86,.60],...grip,la:[.0,-.86,.62],lf:[-1,-.20,.40],sway:.2,wind:.5});
 const w3=P({hy:-.02,sp:[-.30,.44,-.12],ch:[-.18,.26,-.08],ne:[.10,-.24,0],he:[-.26,-.24,.10],...step,ra:[-1,.34,.30],rf:[-.44,1,.36],la:[.92,-.40,.20],lf:[.80,.10,.70],exp:shout,sway:.4,wind:1.2});
 // it runs, and he goes with it
 const gait=k=>{const s=S(k*OT),c=C(k*OT),shin=(s,c)=>.10+.95*s-1.7*Math.max(0,c);return P({L:[[.12,-.9,.20+1.05*s],[.05,-1,shin(s,c)]],R:[[-.14,-.9,.20-1.05*s],[-.06,-1,shin(-s,-c)]],hy:-.26+.06*Math.abs(c),sp:[.74,.40+.08*s,-.10],ch:[.24,.24,-.08],ne:[-.50,-.26,.06],he:[-.34,-.22,.10+.05*c],ra:[-.52,-.44+.10*c,1],rf:[-.16,-.34+.12*s,1],la:[.66,-.52,-.70+.30*s],lf:[.50,-.46,-.40+.4*s],sway:.5,wind:1.6,exp:shout})};
 // across, from his far side to ours
 const a0=P({hy:-.24,sp:[.16,-.62,.10],ch:[.04,-.40,.06],ne:[-.06,.50,0],he:[-.12,.42,0],...stepR,ra:H(-128,.34),rf:H(-150,.50),la:[.60,-.30,.80],lf:[.30,.10,1],exp:shout,sway:.4,wind:1.2});
 const a1=P({hy:-.32,sp:[.44,-.12,0],ch:[.14,-.06,0],ne:[-.26,.10,0],he:[-.20,.10,0],...step,ra:H(-44,-.02),rf:H(-34,.02),la:[.80,-.40,.10],lf:[.70,.0,.60],exp:shout,sway:.55,wind:1.6});
 const a2=P({hy:-.40,sp:[.56,.34,0],ch:[.18,.20,0],ne:[-.32,-.24,0],he:[-.26,-.18,0],...deep,ra:H(10,-.26),rf:H(24,-.24),la:[.90,-.30,-.40],lf:[.80,-.10,-.10],exp:shout,sway:.6,wind:1.7});
 const a3=P({hy:-.44,sp:[.60,.72,.08],ch:[.20,.40,.06],ne:[-.32,-.50,0],he:[-.28,-.40,0],...deep,ra:H(48,-.50),rf:H(92,-.42),la:[.84,-.20,-.70],lf:[.70,-.10,-.70],exp:shout,sway:.45,wind:1.3});
 // and back, upwards: his heels leave the floor behind it
 const b1=P({hy:-.36,sp:[.40,.30,0],ch:[.14,.18,0],ne:[-.24,-.20,0],he:[-.24,-.16,0],...step,ra:H(22,-.36),rf:H(30,-.44),la:[.90,-.40,-.30],lf:[.70,-.10,.10],exp:shout,sway:.6,wind:1.6});
 const b2=P({hy:-.14,sp:[.0,-.20,.08],ch:[-.06,-.14,.04],ne:[.0,.16,0],he:[-.10,.14,0],...stepR,ra:H(-22,.34),rf:H(-14,.52),la:[.80,-.60,.30],lf:[.60,-.20,.70],exp:shout,sway:.6,wind:1.6});
 const b3=P({hy:.02,sp:[-.34,-.56,.14],ch:[-.24,-.34,.08],ne:[.10,.40,0],he:[.0,.34,-.06],L:[[.14,-1,.54],[.05,-1,-.16]],R:[[-.20,-1,-.40],[-.10,-.80,-.90]],ra:H(-92,.80),rf:H(-128,1.0),la:[.86,-.46,.44],lf:[.60,.20,.80],exp:shout,sway:.45,wind:1.2});
 // it hangs him from his own shoulder
 const c1=P({hy:-.18,sp:[.16,-.10,.06],ch:[.06,-.06,.04],ne:[-.04,.08,0],he:[-.02,.08,-.06],...step,ra:Z(142,-.30),rf:Z(158,-.20),la:[.70,-.80,.30],lf:[.40,-.60,.50],sway:.25,wind:.7});
 const c2=P({hy:.08,sp:[-.42,.06,-.18],ch:[-.30,.04,-.14],ne:[.20,0,.10],he:[.16,-.04,.16],...toes,ra:Z(100,-.16),rf:Z(94,-.08),la:[.66,-1,-.20],lf:[.34,-1,.10],exp:shout,sway:.3,wind:.7});
 const c3=P({hy:.11,sp:[-.54,.08,-.20],ch:[-.36,.06,-.16],ne:[.26,0,.12],he:[.22,-.04,.18],...toes,ra:Z(110,-.16),rf:Z(116,-.08),la:[.70,-1,-.30],lf:[.40,-1,-.10],exp:shout,sway:.25,wind:.6});
 const d1=P({hy:-.10,sp:[.10,.10,-.06],ch:[.04,.06,-.04],ne:[-.02,-.04,0],he:[-.06,-.04,0],...step,ra:Z(64,-.10),rf:Z(56,-.04),la:[.90,-.10,-.40],lf:[.80,.20,-.30],exp:shout,sway:.6,wind:1.6});
 const d2=P({hy:-.46,sp:[.86,.22,0],ch:[.30,.14,0],ne:[-.46,-.14,0],he:[-.34,-.12,0],...deep,ra:Z(-14,.02),rf:Z(-30,.04),la:[.80,.20,-.80],lf:[.70,.10,-.80],exp:shout,sway:.65,wind:1.8});
 const d3=P({hy:-.58,sp:[1.02,.26,0],ch:[.34,.16,0],ne:[-.54,-.16,0],he:[-.42,-.14,0],...deep,ra:Z(-34,.04),rf:Z(-52,.06),la:[.80,.0,-.80],lf:[.70,-.10,-.70],exp:shout,sway:.5,wind:1.4});
 // it heaves; his other hand comes down on it
 const e1=P({hy:-.44,sp:[.60,.02,-.08],ch:[.20,.02,-.06],ne:[-.30,.0,0],he:[-.30,.0,0],...deep,ra:Z(-14,.02),rf:Z(-20,.04),la:[.60,-.20,.70],lf:[.0,.30,1],exp:shout,sway:.3,wind:.8});
 const e2=P({hy:-.66,sp:[.84,-.10,.06],ch:[.34,-.06,.04],ne:[-.20,.06,0],he:[.10,.08,-.06],...kneel,ra:[-.46,-.90,.66],rf:[-.10,-1,.60],la:[-.06,-.64,.90],lf:[-.90,-.50,.46],sway:.2,wind:.5});
 const e3=P({hy:-.68,sp:[.92,-.06,.08],ch:[.38,-.04,.04],ne:[-.10,.04,0],he:[.30,.10,-.08],...kneel,ra:[-.46,-.96,.58],rf:[-.10,-1,.50],la:[-.06,-.70,.84],lf:[-.90,-.56,.40],exp:{blink:1},sway:.12,wind:.3});
 const e4=P({hy:-.66,sp:[.66,.04,.04],ch:[.24,.04,.02],ne:[-.16,-.06,0],he:[-.26,-.10,.06],...kneel,ra:[-.48,-.96,.52],rf:[-.12,-1,.46],la:[-.04,-.72,.80],lf:[-.92,-.52,.40],exp:calm,sway:.12,wind:.3});
 const up=P({hy:-.30,sp:[.34,-.08,.06],ch:[.20,-.06,.05],ne:[-.10,.08,0],he:[-.02,.10,-.04],L:[[.24,-.80,.72],[.08,-1,-.16]],R:[[-.26,-1,-.30],[-.14,-.80,-.76]],ra:[-.66,-1,.26],rf:[-.16,-1,.36],la:[.06,-.90,.56],lf:[-1,-.34,.36],exp:calm,sway:.2,wind:.5});
 const K=[[0,G],[4,w1,'in'],[6,w1],[11,w2,'io'],[12.5,w2],[16,w3,'in'],[17,w3],[18,gait(0),'lin'],[29,gait(.92)],[32,a0,'out'],[33,a0],[35,a1,'in'],[37,a2,'lin'],[39.5,a3,'out'],[41.5,a3],[44,b1,'in'],[46.5,b2,'lin'],[50,b3,'out'],[53,b3],[58,c1,'io'],[63,c2,'io'],[68.5,c3,'io'],[70.5,d1,'in'],[72.5,d2,'lin'],[74,d3,'lin'],[77,d3],[80,e1,'io'],[84,e2,'in'],[87,e2],[92,e3,'io'],[96,e3],[100,e4,'io'],[103,e4],[108,up,'io'],[113,G,'io']];
 let p=i>18&&i<29?gait((i-18)/12):track(K,i);
 const q=i>6&&i<14?1:i>=63&&i<69?.6:i>84&&i<96?1:0;if(q){const j=i%2?1:-1;p={...p,rot:{...p.rot,chest:[p.rot.chest[0],p.rot.chest[1]+.030*j*q,p.rot.chest[2]+.018*j*q]},v:{...p.v,ra:nz([p.v.ra[0],p.v.ra[1],p.v.ra[2]+.07*j*q]),rf:nz([p.v.rf[0]+.05*j*q,p.v.rf[1],p.v.rf[2]])}}}
 // the hand: where it reaches, which way the claws bend, how much it does as it likes
 const Q=[[0,Z(-20),Z(-80),0],[4,Z(24),Z(-66,-.9),1],[11,Z(-56),Z(-150,-.9),.8],[16,Z(62),Z(-28,-.9),1],[19,Z(-8),Z(-84,-.8),1],[29,Z(-8),Z(-84,-.8),1],[32,H(-150,.4),H(-60,-.2),1],[35,H(-30,0),H(60,-.3),1],[37,H(26,-.2),H(116,-.3),1],[40,H(70,-.4),H(160,-.4),1],[42,H(66,-.5),H(-10,.1),1],[44,H(30,-.2),H(-50,.5),1],[46.5,H(-14,.4),H(-110,.5),1],[50,H(-96,.9),H(-170,.4),1],[53,H(-100,.9),H(-170,.4),1],[58,Z(150),Z(70,-.8),1],[63,Z(96),Z(8,-.9),1],[68.5,Z(122),Z(34,-.9),1],[70.5,Z(62),Z(-28,-.9),1],[72.5,Z(-12),Z(-98,-.9),1],[74,Z(-22),Z(-104,-.9),1],[80,Z(0),Z(-80,-.9),1],[84,Z(-16),Z(-100,-.9),1],[103,Z(-16),Z(-100,-.9),1],[108,Z(-40),Z(-120,-.6),.6],[113,Z(-20),Z(-80),0]];
 let n=1;while(n<Q.length-1&&i>Q[n][0])n++;const A=Q[n-1],B=Q[n],u=Math.max(0,Math.min(1,(i-A[0])/(B[0]-A[0]))),claw=[nz(la3(A[1],B[1],u)),nz(la3(A[2],B[2],u)),lp(A[3],B[3],u)];
 const pose=fin(p);pose.flat=1;return{pose,claw,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,ground:1}}},
// Captain Aldric: he lowers the halberd (0-8), runs (9-20), the point goes in (21-26), he drives them before him (27-38), plants his foot (39-43),
// tears it free and coils (44-52), one wide low sweep (53-68), it runs out (69-75), he rises and grounds the shaft (76-87).
goldcaptain:{n:88,cut:44,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},ease=t=>t*t*(3-2*t),S=Math.sin,C=Math.cos,rad=Math.PI/180;
 const P=o=>({...mk({exp:ang,sway:.2,wind:.6,...LG.stand,...o}),wmix:1});
 const level={ra:[-.62,-.80,-.42],rf:[.10,-.30,1],w:[.10,-.03,1],wface:[0,-1,0],two:.40};
 const low=P({...level,hy:-.24,sp:[.20,-.42,0],ch:[.08,-.18,0],ne:[-.10,.34,0],he:[-.10,.24,0],L:[[.17,-.80,.86],[.05,-1,-.12]],R:[[-.24,-1,-.56],[-.12,-.92,-.80]]});
 const run=k=>{const s=S(k*OT),c=C(k*OT),shin=(s,c)=>.10+.95*s-1.6*Math.max(0,c);return P({...level,L:[[.10,-1,.22+.98*s],[.04,-1,shin(s,c)]],R:[[-.12,-1,.22-.98*s],[-.05,-1,shin(-s,-c)]],hy:-.19+.05*Math.abs(c),sp:[.44,-.36+.06*s,0],ch:[.14,-.14,0],ne:[-.26,.30,0],he:[-.22,.20,0],sway:.5,wind:1.2})};
 const thrust=P({hy:-.34,sp:[.52,.30,0],ch:[.18,.20,0],ne:[-.32,-.26,0],he:[-.24,-.18,0],L:[[.16,-.46,1],[.05,-1,-.08]],R:[[-.20,-.96,-1],[-.10,-.56,-1]],ra:[-.20,-.52,.92],rf:[.10,-.12,1],w:[.06,.02,1],wface:[0,-1,0],two:.34,sway:.5,wind:1.2,exp:shout});
 const brunt={...thrust,hy:-.36,rot:{spine:[.60,.10,0],chest:[.20,.06,0],neck:[-.38,-.08,0],head:[-.28,-.06,0]},v:{...thrust.v,ra:nz([-.40,-.80,.40]),rf:nz([.14,-.12,1])}};
 const drive=k=>{const s=S(k*OT),c=C(k*OT);return P({hy:-.43+.04*Math.abs(c),sp:[.86,.10+.12*s,0],ch:[.26,.06,0],ne:[-.56,-.10,0],he:[-.40,-.06,0],L:[[.14,-.86,-.02+.66*s],[.05,-1,-.62+.40*s-.6*Math.max(0,c)]],R:[[-.17,-.86,-.02-.66*s],[-.06,-1,-.62-.40*s-.6*Math.max(0,-c)]],ra:[-.36,-.62,.72+.06*c],rf:[.13,.02,1],w:[.06,.06,1],wface:[0,-1,0],two:.34,sway:.35,wind:.7,exp:shout})};
 const plant=P({hy:-.44,sp:[.56,.26,0],ch:[.18,.16,0],ne:[-.34,-.22,0],he:[-.26,-.16,0],L:[[.20,-.34,1],[.05,-1,.02]],R:[[-.24,-.86,-1],[-.12,-.46,-1]],ra:[-.22,-.50,.92],rf:[.10,-.10,1],w:[.06,.04,1],wface:[0,-1,0],two:.34,sway:.2,wind:.4,exp:shout});
 const free=P({hy:-.28,sp:[.02,-.40,0],ch:[-.04,-.20,0],ne:[.0,.34,0],he:[-.06,.22,0],L:[[.18,-.78,.84],[.05,-1,-.04]],R:[[-.24,-.96,-.66],[-.12,-.70,-.90]],ra:[-.70,-.60,-.40],rf:[-.10,-.14,1],w:[-.12,.10,1],wface:[-.4,-1,0],two:.20,sway:.4,wind:.9});
 // a: where the axe points: from behind him on his left (130), where we see it, through in front (0) to his right (-105)
 const cut=(a,o={})=>{const r=a*rad,q=Math.max(-1,Math.min(1,a/115));return P({hy:-.52-.08*(1-q*q),sp:[.50+.20*(1-q*q),.74*q,0],ch:[.12,.40*q,0],ne:[-.32,-.44*q,0],he:[-.24,-.34*q,0],L:[[.50,-.30-.12*q,.90],[.14,-1,.16]],R:[[-.60,-.62+.16*q,-.55-.10*q],[-.26,-.62,-.95]],ra:[S(r*.62)-.22,-.62,C(r*.62)*.9],rf:[S(r*.92),-.34,C(r*.92)],w:[S(r),-.33,C(r)],wface:[-C(r),-.10,S(r)],two:-.32,sway:.5,wind:1.3,exp:shout,...o})};
 const coil=cut(134,{sway:.2,wind:.6,exp:ang});
 const done=cut(-100,{sway:.35,wind:.7}),rise=P({hy:-.12,sp:[.10,-.24,0],ch:[.04,-.10,0],ne:[-.06,.16,0],he:[-.06,.10,0],L:[[.24,-1,.40],[.08,-1,-.06]],R:[[-.30,-1,-.24],[-.14,-1,-.44]],ra:[-.80,-.60,.20],rf:[-.50,.0,.86],w:[-.50,.62,.60],wface:[-.4,0,1],two:-.20,sway:.25,wind:.5});
 const seq=(K,x)=>{let k=0;while(k<K.length-2&&K[k+1][0]<=x)k++;const[a,A]=K[k],[b,B]=K[k+1],u=Math.max(0,Math.min(1,(x-a)/(b-a))),e=b-a>2?ease(u):u,p=mixP(A,B,e);p.two=lp(A.two,B.two,e);p.exp=(u<.5?A:B).exp;return p};
 let p;
 if(i<9)p=seq([[0,G],[6,low],[8,{...low,hy:-.29}]],i);
 else if(i<21)p=run((i-9)/12);
 else if(i<27)p=seq([[20,run(0)],[22,thrust],[23,thrust],[26,brunt]],i);
 else if(i<39)p=drive((i-27)/12);
 else if(i<53)p=seq([[38,drive(0)],[41,plant],[43,plant],[47,free],[52,coil]],i);
 else if(i<69){const u=(i-52)/16;p=cut(134-234*(u<.5?2*u*u*.9+.1*u:1-(1-u)*(1-u)*1.8-.1*(1-u)))}
 else p=seq([[68,done],[75,cut(-108,{sway:.12,wind:.4,exp:ang})],[81,rise],[87,G]],i);
 const pose=fin(p);pose.flat=1;const c=[.74,.12,.67],f=pose.wface,q=.88*(f[0]*c[0]+f[1]*c[1]+f[2]*c[2]);pose.wface=f.map((x,j)=>x-q*c[j]);
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,ground:1}}},
// The Lamp Carrier: he lifts the lantern high and it brightens (0-9); slowly he draws it down to himself (10-40);
// his hand closes over it, and every candle goes out (41-46); he straightens in the dark, and the lights come back (47-57).
warden:{n:58,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[-.67,0,.74]},ease=t=>t*t*(3-2*t),PI=Math.PI;
 const P=o=>({...mk({exp:calm,sway:.12,wind:.25,...LG.stand,...o}),wmix:1});
 const hold=(s,o={})=>P({hy:.02-.05*Math.abs(s),sp:[-.10,.10*s,-.10*s],ch:[-.06,.08*s,-.06*s],ne:[.02,-.10*s,.06*s],he:[-.10,-.10*s,.06*s],L:[[.15,-1,.24+.10*s],[.05,-1,-.02]],R:[[-.17,-1,-.20+.10*s],[-.08,-1,-.36]],ra:[-.42-.30*s,.62,.62+.30*s],rf:[-.10-.42*s,1,.30+.46*s],w:[-.10-.42*s,1,.12+.44*s],wface:[-.67,0,.74],two:-.40,sway:.12+.25*Math.abs(s),wind:.35,...o});
 const drawn=P({hy:-.16,sp:[.16,-.14,0],ch:[.08,-.08,0],ne:[-.06,.12,0],he:[-.02,.12,0],L:[[.15,-1,.50],[.05,-1,-.10]],R:[[-.19,-1,-.40],[-.10,-1,-.62]],ra:[-.80,-.80,-.20],rf:[-.40,-.66,.50],w:[-.02,1,.14],wface:[-.60,0,.80],two:0,la:[.20,-.20,1],lf:[-.62,.50,.80],sway:.2,wind:.5});
 const shut={...drawn,hy:-.24,rot:{...drawn.rot,spine:[.26,-.20,0],chest:[.14,-.12,0],neck:[-.12,.16,0],head:[-.04,.14,0]},v:{...drawn.v,la:nz([-.14,.04,1]),lf:nz([-.74,.40,.72])}};
 const a=(x,x0,x1)=>Math.max(0,Math.min(1,(x-x0)/(x1-x0)));
 let p,h,lamp=1;
 if(i<10){p=mixP(G,hold(0),ease(i/9));h=.30*Math.sin(i/9*PI)*(i<9?1:0);lamp=1+.45*ease(i/9)}
 else if(i<41){const q=(i-9)/31;p=mixP(hold(0),drawn,ease(q));h=.16*Math.sin(q*9.4)*(1-q);lamp=1.45+.15*q}
 else if(i<47){p=mixP(drawn,shut,ease(a(i,41,44)));h=0;lamp=Math.max(.07,1.6*(1-a(i,41,43.5)))}
 else{const q=ease((i-47)/10);p=mixP(shut,G,q);h=.10*Math.sin(q*PI);lamp=lp(.07,1,ease(a(i,50,57)))}
 const pose=fin(p);pose.flat=1;return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,ground:1,hang:[-.67*h,-1,.74*h],lamp,snuff:i>42&&i<52?1:0}}},
// Kael: he sinks (0-9), runs (10-21), one long level cut through all of them (22-41), skids round low on the far side (42-55);
// winds up (56-60), one falling cut back through them (61-78), slides to a stand with his back to them (79-86), rises (87-92), lowers the blade (93-98), turns round (99-108).
kael:{n:109,cut:56,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},rad=Math.PI/180;
 const B=(x,z)=>{const R=[.67*x,0,.74],U=[.12*x,.98,-.11],C=[-.73*x,.16,.66],on=(r,u,c)=>nz([0,1,2].map(k=>R[k]*r+U[k]*u+C[k]*c));return{S:(a,c=0)=>on(Math.cos(a*rad),Math.sin(a*rad),c),H:(a,u=0)=>on(Math.cos(a*rad),u,Math.sin(a*rad))}}; // as we see him, going out (1) and coming back (-1): S an upright circle, H a level one; 0 ahead, 90 up or towards us, 180 behind
 const{S,H}=B(1),{S:Z,H:Y}=B(-1);
 const P=o=>({...mk({exp:ang,sway:.3,wind:1.1,...LG.stand,...o}),wmix:1}),T=(p,turn)=>({...p,turn});
 const lunge={L:[[.14,-.50,1],[.05,-1,-.10]],R:[[-.18,-.90,-.95],[-.10,-.45,-1]]},lungeR={L:[[.16,-.90,-.90],[.08,-.45,-1]],R:[[-.14,-.50,1],[-.05,-1,-.10]]},deep={L:[[.16,-.24,1],[.05,-1,.06]],R:[[-.20,-.55,-1],[-.12,-.16,-1]]},deepR={R:[[-.16,-.24,1],[-.05,-1,.06]],L:[[.20,-.55,-1],[.12,-.16,-1]]};
 const bound={L:[[.12,-.34,1],[.05,-.80,.30]],R:[[-.16,-.42,-1],[-.10,-.30,-1]]},boundR={R:[[-.12,-.34,1],[-.05,-.80,.30]],L:[[.16,-.42,-1],[.10,-.30,-1]]},low={L:[[.95,-.42,.40],[.30,-1,-.10]],R:[[-.95,-.62,.10],[-.55,-1,-.20]]};
 const run=k=>{const s=Math.sin(k*OT),c=Math.cos(k*OT),shin=(s,c)=>.10+.95*s-1.7*Math.max(0,c);return{L:[[.10,-.9,.20+1.05*s],[.04,-1,shin(s,c)]],R:[[-.12,-.9,.20-1.05*s],[-.05,-1,shin(-s,-c)]],hy:-.24+.05*Math.abs(c)}};
 const back={ra:S(212,.25),rf:S(200,.10),w:S(186,.06),la:S(330,-.45),lf:S(10,-.30)};
 const sink=P({hy:-.40,sp:[.66,-.40,0],ch:[.22,-.22,0],ne:[-.42,.32,0],he:[-.32,.26,0],...lunge,...back,sway:.15,wind:.4});
 const gait=k=>P({...run(k),sp:[.84,-.24+.10*Math.sin(k*OT),0],ch:[.26,-.12,0],ne:[-.52,.16,0],he:[-.38,.14,0],...back,la:S(262+34*Math.sin(k*OT),-.4),lf:S(300+30*Math.sin(k*OT),-.3),sway:.5,wind:1.7});
 // out: the blade comes round from behind him, level, past us, ahead, and away over his far shoulder
 const a0=P({hy:-.34,sp:[.70,-.72,0],ch:[.20,-.46,0],ne:[-.40,.56,0],he:[-.32,.50,0],...lunge,ra:H(196,-.10),rf:H(190,-.02),w:H(188,.02),la:S(4,-.30),lf:S(20,-.30),sway:.45,wind:1.5});
 const a1=P({hy:-.20,sp:[.54,-.50,0],ch:[.16,-.30,0],ne:[-.32,.38,0],he:[-.26,.34,0],...boundR,ra:H(146,-.22),rf:H(136,-.12),w:H(150,-.04),la:S(340,-.5),lf:S(10,-.4),exp:shout,sway:.5,wind:1.6});
 const a2=P({hy:-.18,sp:[.46,-.06,0],ch:[.14,-.04,0],ne:[-.28,.05,0],he:[-.22,.05,0],...bound,ra:H(84,-.18),rf:H(72,-.08),w:H(78,.0),la:S(230,-.6),lf:S(210,-.5),exp:shout,sway:.55,wind:1.7});
 const a3=P({hy:-.30,sp:[.50,.44,0],ch:[.16,.28,0],ne:[-.28,-.30,0],he:[-.22,-.28,0],...bound,ra:H(26,-.10),rf:H(10,.0),w:H(4,.06),la:S(200,-.6),lf:S(176,-.5),exp:shout,sway:.55,wind:1.7});
 const a4=P({hy:-.52,sp:[.56,.80,0],ch:[.18,.46,0],ne:[-.28,-.58,0],he:[-.22,-.50,0],...deep,ra:H(-22,.10),rf:H(-44,.26),w:H(-74,.40),la:S(196,-.6),lf:S(168,-.5),exp:shout,sway:.5,wind:1.5});
 const a5=P({hy:-.58,sp:[.62,.90,0],ch:[.20,.50,0],ne:[-.30,-.66,0],he:[-.24,-.54,0],...deep,ra:H(-34,.24),rf:H(-70,.50),w:H(-126,.72),la:S(200,-.6),lf:S(180,-.5),sway:.45,wind:1.3});
 // he skids sideways, low, one hand by the ground, and the blade goes over his head
 const t1=T(P({hy:-.62,sp:[.74,.20,-.10],ch:[.24,.10,0],ne:[-.44,-.16,0],he:[-.38,-.20,0],...low,ra:[-.62,.62,.46],rf:[.22,1,.10],w:[.80,.46,-.40],la:[.50,-1,.42],lf:[.10,-1,.34],sway:-.35,wind:1.2}),-44);
 const t2=T(P({hy:-.54,sp:[.52,-.34,0],ch:[.18,-.22,0],ne:[-.32,.30,0],he:[-.28,.26,0],...lunge,ra:Z(140,-.30),rf:Z(92,-.24),w:Z(128,-.10),la:Z(2,.30),lf:Z(20,.34),sway:-.10,wind:.8}),-96);
 const b0=T(P({hy:-.56,sp:[.56,-.62,0],ch:[.16,-.36,0],ne:[-.32,.48,0],he:[-.28,.42,0],...lunge,ra:Z(150,-.30),rf:Z(104,-.24),w:Z(158,-.10),la:Z(4,.30),lf:Z(14,.30),sway:.1,wind:.6}),-96);
 // back: over his head and down through all of them, past his near side, away behind
 const b1=T(P({hy:-.18,sp:[.18,-.46,0],ch:[.02,-.28,0],ne:[-.10,.36,0],he:[-.10,.32,0],...boundR,ra:Z(118,-.22),rf:Z(100,-.16),w:Z(132,-.06),la:Z(350,.45),lf:Z(20,.40),exp:shout,sway:.5,wind:1.5}),-96);
 const b2=T(P({hy:-.06,sp:[.10,-.10,0],ch:[.0,-.06,0],ne:[-.06,.08,0],he:[-.10,.08,0],...bound,ra:Z(84,-.12),rf:Z(74,-.04),w:Z(76,.02),la:Z(250,.55),lf:Z(230,.45),exp:shout,sway:.55,wind:1.7}),-96);
 const b3=T(P({hy:-.24,sp:[.48,.36,0],ch:[.18,.22,0],ne:[-.28,-.24,0],he:[-.24,-.22,0],...bound,ra:Z(30,.06),rf:Z(14,.12),w:Z(2,.12),la:Z(222,.6),lf:Z(200,.5),exp:shout,sway:.6,wind:1.8}),-96);
 const b4=T(P({hy:-.50,sp:[.84,.66,0],ch:[.26,.36,0],ne:[-.46,-.42,0],he:[-.36,-.40,0],...deep,ra:Z(-46,.44),rf:Z(-66,.50),w:Z(-52,.40),la:Z(206,.5),lf:Z(186,.4),exp:shout,sway:.55,wind:1.7}),-96);
 const b5=T(P({hy:-.60,sp:[.90,.78,0],ch:[.28,.42,0],ne:[-.50,-.50,0],he:[-.40,-.46,0],...deep,ra:Z(-92,.56),rf:Z(-128,.56),w:Z(-162,.34),la:Z(196,-.1),lf:Z(180,-.1),sway:.5,wind:1.5}),-96);
 const held=T(P({hy:-.54,sp:[.78,.70,0],ch:[.24,.38,0],ne:[-.36,-.44,0],he:[-.20,-.40,0],...deep,ra:Z(-94,.56),rf:Z(-130,.56),w:Z(-166,.34),la:Z(230,-.1),lf:Z(214,-.1),sway:.15,wind:.5}),-96);
 const stand=T(P({hy:-.02,sp:[.02,.06,0],ch:[-.02,.04,0],ne:[.10,-.04,0],he:[.18,-.06,0],L:[[.12,-1,.16],[.04,-1,-.06]],R:[[-.13,-1,-.12],[-.05,-1,-.20]],ra:Z(-46,-.30),rf:Z(-6,-.10),w:Z(10,-.04),la:Z(262,.35),lf:Z(278,.3),exp:{blink:1},sway:.12,wind:.35}),-96);
 const down=T({...stand,v:{...stand.v,ra:Z(-86,-.22),rf:Z(-72,-.14),w:Z(-62,-.06)}},-96);
 const half=T(P({hy:-.16,sp:[.16,-.10,0],ch:[.04,-.06,0],ne:[-.06,.10,0],he:[-.04,.10,0],...LG.wide,ra:[-.42,-1,.20],rf:[.10,-.70,.80],w:[.20,-.62,.74],sway:.3,wind:.7}),-46);
 const K=[[0,G],[8,sink,'io'],[9,sink],[21,gait(1)],[22,a0,'lin'],[24.5,a0],[28,a1,'in'],[31.5,a2,'lin'],[34.5,a3,'lin'],[37.5,a4,'lin'],[41,a5,'out'],[47,t1,'io'],[53,t2,'io'],[57,b0,'out'],[60,b0],[63.5,b1,'in'],[66.5,b2,'lin'],[69.5,b3,'lin'],[72.5,b4,'lin'],[76,b5,'out'],[78,b5],[84,held,'io'],[86,held],[92,stand,'io'],[93,stand],[98,down,'in'],[99,down],[103.5,half,'in'],[108,G,'out']];
 let p,turn=0;if(i>9&&i<21)p=gait((i-9)/12);else{p=track(K,i);let n=1;while(n<K.length-1&&i>K[n][0])n++;const A=K[n-1],B=K[n],u=Math.min(1,Math.max(0,(i-A[0])/(B[0]-A[0])));turn=lp(A[1].turn||0,B[1].turn||0,EZ[B[2]||'io'](u))}
 const pose=fin(p);pose.flat=1;const w=pose.wdir,a=(-48-turn)*rad,q=nz([Math.sin(a),.16,Math.cos(a)]),f=nz([q[1]*w[2]-q[2]*w[1],q[2]*w[0]-q[0]*w[2],q[0]*w[1]-q[1]*w[0]]);pose.wface=i<8||i>104?p.wface||f:f; // the broad of the blade towards us
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,turn,ground:1}}},
// The Judge of the Dead: one blow. He lets the gavel off his shoulder and swings it back, all the way round (0-24), stands there with it high over his head (25-35),
// and strikes the air in front of him (36-40), where it stops as if at a door. He leans into it while the wind tears at his robe (47-62, which repeats); then he takes it back on his shoulder (63-77).
judge:{n:78,cut:40,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},rad=Math.PI/180,R=[-.67,0,.74],U=[-.12,.98,-.11],C=[.73,.16,.66];
 const Z=(a,c=0)=>nz([0,1,2].map(k=>R[k]*Math.cos(a*rad)+U[k]*Math.sin(a*rad)+C[k]*c)); // 0 ahead, 90 up, 180 behind; c: towards us
 const P=o=>({...mk({exp:ang,sway:.14,wind:.35,two:-.27,...LG.wide,...o}),wmix:1});
 const step={L:[[.16,-.72,.92],[.05,-1,-.10]],R:[[-.22,-1,-.62],[-.12,-.86,-.90]]},deep={L:[[.18,-.36,1],[.05,-1,0]],R:[[-.24,-.86,-1],[-.12,-.34,-1]]};
 const bk1=P({hy:-.18,sp:[.24,-.34,0],ch:[.08,-.20,0],ne:[-.10,.26,0],he:[-.08,.24,0],...step,ra:Z(-84,.30),rf:Z(-96,.40),w:Z(-112,.30),sway:-.15,wind:.6});
 const bk2=P({hy:-.10,sp:[.0,-.62,0],ch:[-.04,-.36,0],ne:[.04,.46,0],he:[.04,.42,0],ra:Z(-140,.20),rf:Z(-168,.30),w:Z(-178,.20),sway:.2,wind:.8});
 const bk3=P({hy:-.02,sp:[-.18,-.40,0],ch:[-.12,-.24,0],ne:[.12,.32,0],he:[.14,.30,0],ra:Z(148,.0),rf:Z(112,.08),w:Z(142,.05),sway:.35,wind:.8});
 const top=P({hy:.02,sp:[-.24,-.06,0],ch:[-.18,-.04,0],ne:[.24,.05,0],he:[.22,.05,0],...LG.stand,ra:Z(100,.0),rf:Z(88,.05),w:Z(99,.03),sway:.12,wind:.4});
 const top2=P({hy:.05,sp:[-.32,-.06,0],ch:[-.22,-.04,0],ne:[.28,.05,0],he:[.26,.05,0],...LG.stand,ra:Z(106,.0),rf:Z(98,.05),w:Z(116,.03),sway:.12,wind:.4});
 const dip=P({hy:-.14,sp:[.20,-.16,0],ch:[.08,-.10,0],ne:[-.10,.12,0],he:[-.06,.12,0],ra:Z(-40,.16),rf:Z(6,.20),w:Z(20,.16)});
 const fal=P({hy:-.10,sp:[.10,-.05,0],ch:[.04,-.02,0],ne:[-.02,.04,0],he:[-.04,.04,0],...step,ra:Z(76,.02),rf:Z(66,.06),w:Z(86,.04),exp:shout,sway:.5,wind:1.2});
 const hit=P({hy:-.32,sp:[.52,.10,0],ch:[.18,.06,0],ne:[-.26,-.08,0],he:[-.20,-.06,0],...deep,ra:Z(24,.06),rf:Z(18,.08),w:Z(34,.05),exp:shout,sway:.6,wind:1.4});
 const push=P({hy:-.36,sp:[.60,.12,0],ch:[.20,.08,0],ne:[-.32,-.10,0],he:[-.24,-.08,0],...deep,ra:Z(20,.06),rf:Z(14,.08),w:Z(30,.05),exp:shout,sway:.55,wind:1.5});
 const push2=P({hy:-.33,sp:[.56,.10,0],ch:[.19,.07,0],ne:[-.30,-.08,0],he:[-.22,-.07,0],...deep,ra:Z(22,.06),rf:Z(16,.08),w:Z(32,.05),exp:shout,sway:.72,wind:1.9});
 const off=P({hy:-.16,sp:[.20,-.06,0],ch:[.06,-.04,0],ne:[-.08,.06,0],he:[-.04,.06,0],...step,ra:Z(4,.12),rf:Z(48,.12),w:Z(70,.10),sway:.2,wind:.5});
 const K=[[0,G],[6,dip,'io'],[12,bk1,'in'],[16,bk2,'lin'],[20,bk3,'lin'],[26,top,'out'],[35,top2,'io'],[37.4,fal,'in'],[40,hit,'lin'],[46,push,'out'],[47,push],[55,push2,'io'],[63,push,'io'],[70,off,'io'],[77,G,'out']];
 const p=track(K,i);
 const pose=fin(p);pose.flat=1;const w=pose.wdir,f=nz([C[1]*w[2]-C[2]*w[1],C[2]*w[0]-C[0]*w[2],C[0]*w[1]-C[1]*w[0]]);pose.wface=i<3||i>74?p.wface||f:f;
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:i>46&&i<63?((i-47)%8)/8:(i%24)/24,ground:1}}}};
const HUNG=new Set(['halo','wings','tails','tail','peacock','dragon','arms','lotus','cloud','orbit']);
function hungBy(C){return/^(god|wings)/.test(C.st)||!!C.saint?.wings||!!C.hung||!!C.warlord?.molten||(C.x||[]).some(e=>HUNG.has(e.t||e))}
function heroFrame(st,an,i,hung){const S=ST[st];if(an==='fall'){const{p,roll,rise}=fall(st,i,hung);return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,t:i/20,roll,rise,ground:roll||rise?0:1,air:roll>0||rise>0?1:0}}if(st==='admiral'&&an==='cast')return voyage(i);if(st==='warlord'&&an==='cast')return conquest(i);if(st==='marksman'&&an==='cast')return lastword(i);if(st==='weaver'&&(an==='cast'||an==='attack'))return weave(an,i);if(st==='wings'&&an==='cast')return spinFrame(S.idle,i);const turn=st==='wings'&&an==='attack2'?[0,-48,-104,-160,-214,-266,-316][i]||0:0;let p;if(an==='guard'||an==='brace'||an==='root')p=guard(st,i,an);else if(an==='idle')p=br(S.idle,i/COUNT.idle);else if(an==='victory')p=br(S.vic,i/COUNT.victory);else{const n=COUNT[an];p=lag(moves(st)[an],an==='dash'?i/n:(AT[an]?at(AT[an],i):i/(n-1)),an==='dash'?0:.07)}
 const g=/^(god|forge)/.test(st),u=COUNT[an]===undefined?i/5:i/(COUNT[an]-1);return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp,...(st==='weaver'&&an==='brace'?{nd:[[.20,.28,-.80],[-.20,.24,-2.4],[-.40,.20,-2.90],[-.34,.18,-3.10],[-.30,.16,-3.20],[-.36,.18,-3.0]][i]}:st==='weaver'&&an==='root'?{nd:[[.26,.20,.20],[-.20,.10,.08],[-.42,.02,.0],[-.42,-.04,.06],[-.42,-.08,.10],[-.42,-.02,.04]][i]}:st==='weaver'&&an==='guard'?{nd:[[.26,.36,-.50],[.0,.58,-1.75],[-.16,.66,-1.95],[-.14,.58,-1.88],[-.12,.54,-1.82],[-.15,.62,-1.91]][i]}:{}),...(turn?{turn}:{}),...(st==='admiral'&&BARE[an]?.(i)?{bare:1}:{}),...(st==='forge'&&(an==='leap'||an==='dash'||an==='cast'&&i>1&&i<6)?{air:1}:{}),t:an==='idle'||an==='victory'||an==='dash'?i/COUNT[an]:u,...(COUNT[an]===undefined?{ground:1}:{}),...(g?{pow:an==='cast'||/^attack/.test(an)?Math.pow(Math.sin(Math.PI*u),.8):an==='victory'?.35:0,...(an==='defeat'&&st!=='forge'?{lift:.28*Math.max(0,1-u*1.6)}:{})}:{})}}
const MM={attack:[[0,{}],[.3,{lunge:-.5,open:.6},'out'],[.4,{lunge:-.55,open:.75}],[.55,{lunge:1,open:1},'in'],[.68,{lunge:.95,open:.35},'out'],[1,{}]],cast:[[0,{}],[.4,{open:1,lunge:-.15},'out'],[.7,{open:1.12,lunge:.1}],[1,{}]],hurt:[[0,{hurt:.7}],[.25,{hurt:1.1},'out'],[1,{}]],defeat:[[0,{hurt:.9}],[.8,{hurt:.1,down:1},'in'],[1,{down:.96}]]};
// Bosses with a long blow of their own (big.js): seconds, drawn at 24 pictures a second.
// Vorgath: the fire in his chest goes down his arm into the blade (0-23); two heavy strides (24-43); the blade goes up (44-52) and comes down
// flat among them (53-57); it bites and holds (58-63); he saws it back with his whole body, teeth first (64-73); he settles (74-87).
OWN.dragonfather={n:88,f(st,i){
 const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},ease=t=>t*t*(3-2*t);
 const P=o=>({...mk({exp:ang,sway:.2,wind:.5,...LG.stand,...o}),wmix:1});
 const hug=(k,o={})=>P({hy:-.14-.03*k,sp:[.30+.08*k,-.10,0],ch:[.18+.08*k,-.06,0],ne:[.14,.06,0],he:[.22,.06,0],L:[[.18,-1,.34],[.06,-1,-.10]],R:[[-.24,-1,-.30],[-.12,-1,-.52]],ra:[-.62,-.72,.30],rf:[.30,-.34,.90],w:[.62,-.62,.48],wface:[0,0,1],two:0,la:[.34,-.82,.42],lf:[-.86,.22,.46],sway:.10,wind:.3,...o});
 const feed=hug(.4,{ra:[-.50,-.50,.70],rf:[.16,.02,1],w:[.50,.28,.82],la:[.10,-.45,.90],lf:[-.62,.10,.78],he:[.06,.04,0],ne:[.04,.04,0],exp:shout,wind:.8});
 const trail={ra:[-.62,-.74,-.26],rf:[-.16,-.62,.76],w:[-.46,-.42,-.78],wface:[0,-1,0],two:0};
 const step=(front,low)=>P({...trail,hy:low?-.30:-.16,sp:[.40,-.30,0],ch:[.12,-.16,0],ne:[-.22,.24,0],he:[-.18,.18,0],L:front?[[.16,-.62,.96],[.05,-1,-.14]]:[[.14,-1,-.46],[.05,-.80,-.86]],R:front?[[-.18,-.98,-.56],[-.10,-.74,-.90]]:[[-.18,-.66,.88],[-.06,-1,-.10]],la:[.66,-.70,-.26],lf:[.40,-.70,.34],sway:.35,wind:.9});
 const plant=P({...trail,hy:-.36,sp:[.30,-.52,0],ch:[.08,-.30,0],ne:[-.14,.42,0],he:[-.12,.32,0],L:[[.22,-.56,.94],[.06,-1,-.06]],R:[[-.30,-.92,-.80],[-.16,-.62,-1]],exp:shout,la:[.62,-.48,.56],lf:[-.20,-.20,1]});
 const up=P({hy:-.06,sp:[-.34,-.22,0],ch:[-.24,-.12,0],ne:[.14,.14,0],he:[.10,.12,0],L:[[.20,-.82,.70],[.06,-1,-.08]],R:[[-.26,-1,-.62],[-.14,-.80,-.90]],ra:[-.40,.96,-.12],rf:[.20,.88,-.40],w:[-.06,.42,-1],wface:[.6,-.5,-.3],two:-.30,sway:.3,wind:.7,exp:shout});
 const top={...up,hy:.0,rot:{...up.rot,spine:[-.42,-.18,0]},wface:[0,.9,.4]};
 const bite=P({hy:-.52,sp:[.86,.16,0],ch:[.30,.10,0],ne:[-.46,-.10,0],he:[-.34,-.08,0],L:[[.22,-.34,1],[.06,-1,.04]],R:[[-.28,-.86,-.96],[-.14,-.40,-1]],ra:[-.26,-.30,.92],rf:[.12,-.34,.94],w:[.08,-.24,.97],wface:[1,0,0],two:-.30,sway:.5,wind:1.3,exp:shout});
 const sink={...bite,hy:-.56,rot:{...bite.rot,spine:[.94,.16,0]},sway:.2,wind:.5};
 const half=P({hy:-.40,sp:[.30,-.14,0],ch:[.08,-.10,0],ne:[-.14,.10,0],he:[-.10,.08,0],L:[[.20,-.56,.92],[.06,-1,.02]],R:[[-.26,-.90,-.90],[-.14,-.50,-1]],ra:[-.52,-.72,.46],rf:[.20,-.28,.94],w:[.12,-.16,.98],wface:[1,0,0],two:-.30,sway:.45,wind:1.1,exp:shout});
 const torn=P({hy:-.20,sp:[-.30,-.60,0],ch:[-.18,-.36,0],ne:[.12,.46,0],he:[.02,.36,0],L:[[.20,-.86,.66],[.06,-1,-.02]],R:[[-.28,-1,-.56],[-.16,-.80,-.84]],ra:[-.70,-.72,-.52],rf:[-.34,-.30,-.04],w:[-.26,-.04,.96],wface:[1,0,.2],two:-.24,sway:.6,wind:1.4,exp:shout});
 const spent=P({hy:-.18,sp:[.22,-.24,0],ch:[.12,-.14,0],ne:[.10,.18,0],he:[.16,.14,0],L:[[.18,-1,.36],[.06,-1,-.08]],R:[[-.26,-1,-.34],[-.14,-.96,-.56]],ra:[-.60,-.80,.14],rf:[-.06,-.66,.74],w:[-.20,-.46,.86],wface:[1,0,0],two:0,la:[.56,-.82,.10],lf:[.20,-.90,.38],sway:.18,wind:.35});
 const K=[[0,G],[8,hug(0)],[12,hug(1)],[15,hug(.2)],[19,hug(1)],[24,feed],[28,step(true,true)],[31,step(true,false)],[35,step(false,true)],[38,step(false,false)],[43,plant],[50,up],[53,top],[56,bite],[58,sink],[63,sink],[67,half],[71,torn],[76,torn],[81,spent],[87,G]];
 let k=0;while(k<K.length-2&&K[k+1][0]<=i)k++;const[a,A]=K[k],[b,B]=K[k+1],u=Math.max(0,Math.min(1,(i-a)/(b-a))),e=(b<=58&&a>=53)?u*u:ease(u),p=mixP(A,B,e);p.two=lp(A.two||0,B.two||0,e);p.exp=(u<.5?A:B).exp;
 const pose=fin(p);pose.flat=1;const c=[.74,.12,.67],f=pose.wface,q=.88*(f[0]*c[0]+f[1]*c[1]+f[2]*c[2]);pose.wface=f.map((x,j)=>x-q*c[j]); // the broad of the blade stays towards us
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,ground:1}}};
// What the later great attacks share: directions as one sees them (R ahead on the screen, U up, K towards us), a pose, and the broad of the blade turned to us.
const AIM=(m=1)=>{const rad=Math.PI/180,C=a=>Math.cos(a*rad),S=a=>Math.sin(a*rad),R=[-.67*m,0,.74],U=[-.12*m,.98,-.11],K=[.73*m,.16,.66],on=(r,u,c)=>nz([0,1,2].map(k=>R[k]*r+U[k]*u+K[k]*c));return{Z:(a,c=0)=>on(C(a),S(a),c),H:(a,u=0)=>on(C(a),u,S(a))}}; // Z: 0 ahead, 90 up; H: 0 ahead, 90 towards us
const POSE=o=>({...mk({exp:ang,sway:.2,wind:.6,two:0,...LG.stand,...o}),wmix:1,...(o.flap!==undefined?{flap:o.flap}:{}),...(o.roll!==undefined?{roll:o.roll}:{}),...(o.rings!==undefined?{rings:o.rings-1}:{})}); // rings: how large his are, 1 as always
function playOwn(K,i,free=[],m=1){let n=1;while(n<K.length-1&&i>K[n][0])n++;const A=K[n-1],D=K[n],u=EZ[D[2]||'io'](Math.min(1,Math.max(0,(i-A[0])/(D[0]-A[0])))),p=track(K,i),of=k=>lp(A[1][k]||0,D[1][k]||0,u),turn=of('turn');
 const pose=fin(p);pose.flat=1;const w=pose.wdir,a=(48-turn)*Math.PI/180,q=nz([m*Math.sin(a),.16,Math.cos(a)]),f=nz([q[1]*w[2]-q[2]*w[1],q[2]*w[0]-q[0]*w[2],q[0]*w[1]-q[1]*w[0]]);pose.wface=i<3||i>K[K.length-1][0]-3||free.some(([x,y])=>i>=x&&i<=y)?p.wface||f:f;
 return{pose,sway:p.sway,wind:p.wind,exp:p.exp,t:(i%24)/24,turn,flap:of('flap'),roll:of('roll'),rings:of('rings')+1,ground:1}}
// Ysolde: a knight's salute, the sword upright before her face (0-17); down to the hip, and in (18-27); two thrusts from the shoulder (28-33, 37-42);
// she draws back as far as she goes, the hilt beside her cheek, the point on them (43-66); the third, with all of her behind it (67-72), and she holds it (-86).
OWN["second"]={n:108,cut:54,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE;
 const step={L:[[.16,-.62,1],[.05,-1,-.10]],R:[[-.22,-1,-.66],[-.12,-.80,-.95]]},lunge={L:[[.20,-.30,1],[.06,-1,.0]],R:[[-.26,-.62,-1],[-.12,-.42,-1]]},coil={L:[[.16,-1,.62],[.06,-1,.16]],R:[[-.26,-.62,-.52],[-.12,-1,-.20]]};
 const sal=P({hy:0,sp:[-.05,.04,0],ch:[-.05,.02,0],ne:[.06,-.02,0],he:[.12,-.02,0],ra:[-.30,-.90,.55],rf:[.34,.62,.62],w:[.02,1,.04],two:-.115,exp:{blink:1},sway:.10,wind:.3});
 const sal2={...sal,exp:calm,sway:.14,wind:.4};
 const hip=P({hy:-.20,sp:[.20,-.44,0],ch:[.08,-.26,0],ne:[-.12,.34,0],he:[-.06,.28,0],...step,ra:Z(212,.10),rf:Z(-10,.25),w:Z(3,.05),two:-.115,sway:.3,wind:.9});
 const go=P({hy:-.26,sp:[.52,-.20,0],ch:[.16,-.12,0],ne:[-.30,.16,0],he:[-.22,.14,0],L:[[.14,-.30,1],[.05,-1,-.50]],R:[[-.18,-1,-.90],[-.08,-.50,-1]],ra:Z(216,.10),rf:Z(-6,.20),w:Z(2,.03),two:-.115,sway:.6,wind:1.5});
 const thr=(y,k=0)=>P({hy:-.32-.05*k,sp:[.50+.08*k,.34+.12*k,0],ch:[.16,.24+.06*k,0],ne:[-.32,-.30,0],he:[-.22,-.24,0],...lunge,ra:Z(y+3,-.04),rf:Z(y+1,.0),w:Z(y,.0),la:Z(196,.40),lf:Z(172,.30),two:0,exp:shout,sway:.6,wind:1.6});
 const back=P({hy:-.18,sp:[.18,-.40,0],ch:[.06,-.24,0],ne:[-.10,.32,0],he:[-.06,.26,0],...step,ra:Z(200,.12),rf:Z(6,.24),w:Z(6,.04),two:-.115,sway:.4,wind:1});
 const ox0=P({hy:-.14,sp:[.02,-.46,0],ch:[-.04,-.28,0],ne:[.04,.38,0],he:[.02,.30,0],...coil,ra:Z(140,-.30),rf:Z(28,.42),w:Z(2,.06),two:-.115,sway:.3,wind:.8});
 const ox1=P({hy:-.30,sp:[.0,-.56,0],ch:[-.06,-.34,0],ne:[.06,.46,0],he:[.04,.36,0],...coil,ra:Z(146,-.30),rf:Z(26,.40),w:Z(-2,.05),two:-.115,sway:.2,wind:1.1});
 const ox2={...ox1,hy:-.33,sway:.14,wind:1.3};
 const held={...thr(-1,1.5),exp:ang,sway:.24,wind:.6},low=P({hy:-.10,sp:[.10,-.06,0],ch:[.04,-.04,0],ne:[.10,.10,0],he:[.16,.12,0],...LG.wide,ra:[-.46,-1,.24],rf:[-.16,-.94,.42],w:[-.10,-.66,.76],exp:{blink:1},sway:.14,wind:.35});
 return playOwn([[0,G],[9,sal,'io'],[15,sal2],[18,sal2],[22,hip,'io'],[24,go,'in'],[27,go,'lin'],[29,thr(0),'in'],[32,thr(0)],[37,back,'io'],[39,thr(4),'in'],[42,thr(4)],[50,ox0,'io'],[58,ox1,'out'],[66,ox2,'io'],[69,thr(-1,1.5),'in'],[73,thr(-1,1.7),'out'],[86,held],[95,low,'io'],[108,G]],i)}};
// The Last Angel: one beat of the wings and it is on them, low, the halberd round from its far side (0-29); round again the other way (30-43);
// it gathers its wings and goes straight up (44-60). It falls point first (61-76), stays down on its spear with the wings over it (77-98), and gets up (-122).
OWN["lastangel"]={n:122,cut:60,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE;
 const step={L:[[.16,-.62,1],[.05,-1,-.10]],R:[[-.22,-1,-.66],[-.12,-.80,-.95]]},fly={L:[[.12,-.80,-.10],[.05,-1,-.60]],R:[[-.16,-1,-.70],[-.08,-.80,-1]]},deep={L:[[.24,-.20,1],[.08,-1,.04]],R:[[-.26,-.90,-.90],[-.12,-.16,-1]]};
 const cr=P({hy:-.24,sp:[.34,-.50,0],ch:[.12,-.30,0],ne:[-.20,.40,0],he:[-.10,.34,0],...step,ra:H(-150,-.30),rf:H(-120,.10),w:H(-150,.20),two:-.34,flap:1.15,sway:.2,wind:.5});
 const gl=P({hy:-.06,sp:[.62,-.56,0],ch:[.20,-.32,0],ne:[-.40,.44,0],he:[-.30,.36,0],...fly,ra:H(-150,-.10),rf:H(-130,.10),w:H(-160,.12),two:-.34,flap:-.75,sway:.6,wind:1.6,exp:shout});
 const s0=P({hy:-.16,sp:[.46,-.20,0],ch:[.14,-.10,0],ne:[-.28,.14,0],he:[-.20,.12,0],...step,ra:H(-60,-.12),rf:H(-40,-.04),w:H(-62,.0),two:-.34,flap:-.3,sway:.6,wind:1.6,exp:shout});
 const s1=P({hy:-.24,sp:[.46,.26,0],ch:[.14,.16,0],ne:[-.28,-.20,0],he:[-.20,-.16,0],...step,ra:H(0,-.16),rf:H(14,-.10),w:H(10,-.04),two:-.34,flap:.1,sway:.6,wind:1.7,exp:shout});
 const s2=P({hy:-.26,sp:[.40,.66,0],ch:[.12,.40,0],ne:[-.22,-.50,0],he:[-.16,-.40,0],...step,ra:H(50,-.30),rf:H(80,-.18),w:H(112,-.02),two:-.34,flap:.5,sway:.5,wind:1.4});
 const r1=P({hy:-.24,sp:[.38,.24,0],ch:[.12,.14,0],ne:[-.22,-.18,0],he:[-.16,-.14,0],...step,ra:H(20,-.16),rf:H(20,-.02),w:H(24,.10),two:-.34,flap:.2,sway:.6,wind:1.7,exp:shout});
 const r2=P({hy:-.10,sp:[.08,-.30,0],ch:[.0,-.20,0],ne:[-.02,.24,0],he:[-.04,.20,0],...step,ra:H(-40,.20),rf:H(-44,.42),w:H(-60,.40),two:-.34,flap:.4,sway:.6,wind:1.6,exp:shout});
 const r3=P({hy:-.06,sp:[-.06,-.56,0],ch:[-.08,-.34,0],ne:[.06,.46,0],he:[.02,.36,0],...step,ra:H(-90,.40),rf:H(-100,.70),w:H(-120,.80),two:-.34,flap:.5,sway:.4,wind:1.1});
 const gat=P({hy:-.44,sp:[.50,-.04,0],ch:[.20,-.02,0],ne:[-.10,.04,0],he:[.10,.04,0],...deep,ra:[-.50,-.90,.30],rf:[-.10,-.10,1],w:Z(84,.0),two:.30,flap:1.3,sway:.2,wind:.5});
 const up=P({hy:.10,sp:[-.24,0,0],ch:[-.18,0,0],ne:[-.10,0,0],he:[-.34,0,0],...fly,ra:Z(84,-.30),rf:Z(90,-.06),w:Z(91,.0),two:-.34,flap:-1.0,sway:.6,wind:1.9,exp:shout});
 const fall=P({hy:0,sp:[.84,.10,0],ch:[.28,.06,0],ne:[-.50,-.04,0],he:[-.40,-.04,0],L:[[.10,-.80,-.90],[.05,-.70,-1]],R:[[-.12,-.90,-.70],[-.06,-.50,-1]],ra:Z(-44,-.16),rf:Z(-58,.04),w:Z(-62,.0),two:-.34,flap:1.35,sway:.6,wind:2,exp:shout});
 const hit=P({hy:-.54,sp:[.86,.10,0],ch:[.28,.06,0],ne:[-.40,-.06,0],he:[-.30,-.04,0],...deep,ra:Z(-36,-.10),rf:Z(-50,.04),w:Z(-54,.0),two:-.34,flap:.9,sway:.6,wind:1.8,exp:shout});
 const down=P({hy:-.58,sp:[.82,.10,0],ch:[.26,.06,0],ne:[-.22,-.02,0],he:[-.02,-.02,0],...deep,ra:Z(-30,-.10),rf:Z(-48,.04),w:Z(-52,.0),two:-.34,flap:-.55,sway:.2,wind:.5});
 const rise=P({hy:-.16,sp:[.10,-.06,0],ch:[.02,-.04,0],ne:[.06,.06,0],he:[.12,.08,0],...step,ra:[-.70,-.80,.30],rf:[-.30,-.30,.90],w:[-.10,.90,.40],flap:-.3,sway:.25,wind:.5});
 return playOwn([[0,G],[10,cr,'io'],[14,cr],[18,gl,'in'],[25,gl,'lin'],[27,s0,'in'],[29,s1,'lin'],[32,s2,'out'],[36,s2],[39,r1,'in'],[41,r2,'lin'],[44,r3,'out'],[51,gat,'io'],[54,gat],[57,up,'in'],[62,up],[66,fall,'io'],[75,fall],[77,hit,'in'],[82,down,'out'],[97,down],[110,rise,'io'],[122,G]],i)}};
// Azrael: he draws the broken sword back, low (0-17), and throws the broken end of it at them (18-24); the arm stays out while it is away (-41);
// he tears it back to him (42-48); whole again it goes up as he comes (49-68), and falls once (69-73). He looks at what he has done (-90).
OWN['azrael_2']={n:112,cut:56,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(-1),P=POSE;
 const step={L:[[.16,-.62,1],[.05,-1,-.10]],R:[[-.22,-1,-.66],[-.12,-.80,-.95]]},deep={L:[[.20,-.32,1],[.06,-1,0]],R:[[-.26,-.84,-1],[-.12,-.38,-1]]};
 const w0=P({hy:-.18,sp:[.26,-.52,0],ch:[.08,-.32,0],ne:[-.16,.42,0],he:[-.10,.34,0],...step,ra:H(-150,-.80),rf:H(-140,-.50),w:H(-160,-.30),la:Z(20,.30),lf:Z(30,.30),flap:-.3,sway:.25,wind:.7});
 const w1={...w0,hy:-.24,flap:-.5};
 const t0=P({hy:-.22,sp:[.34,-.10,0],ch:[.10,-.06,0],ne:[-.20,.08,0],he:[-.14,.08,0],...step,ra:Z(-70,.10),rf:Z(-40,.10),w:Z(-40,.05),la:Z(150,.50),lf:Z(170,.40),flap:.1,exp:shout,sway:.6,wind:1.6});
 const t1=P({hy:-.14,sp:[.12,.36,0],ch:[.02,.22,0],ne:[-.06,-.28,0],he:[-.06,-.22,0],...step,ra:Z(26,.06),rf:Z(30,.04),w:Z(34,.0),la:Z(200,.40),lf:Z(190,.40),flap:.6,exp:shout,sway:.6,wind:1.6});
 const out=P({hy:-.16,sp:[.10,.38,0],ch:[.02,.22,0],ne:[-.04,-.30,0],he:[-.04,-.24,0],...step,ra:Z(20,.06),rf:Z(18,.04),w:Z(22,.0),la:Z(210,.40),lf:Z(200,.40),flap:.3,exp:calm,sway:.2,wind:.6});
 const y1=P({hy:-.28,sp:[.12,-.56,0],ch:[.02,-.34,0],ne:[-.04,.46,0],he:[-.02,.36,0],...step,ra:H(-140,-.50),rf:H(-60,-.10),w:Z(12,.10),la:Z(10,.50),lf:Z(20,.40),flap:-.4,exp:ang,sway:.6,wind:1.4});
 const go=P({hy:-.10,sp:[.10,-.34,0],ch:[.0,-.20,0],ne:[.0,.28,0],he:[.02,.22,0],...LG.wide,ra:Z(130,-.20),rf:Z(76,.0),w:Z(64,.0),two:-.24,flap:.2,exp:calm,sway:.4,wind:1});
 const hi=P({hy:.02,sp:[-.20,-.30,0],ch:[-.16,-.20,0],ne:[.14,.26,0],he:[.16,.20,0],...LG.wide,ra:Z(102,-.20),rf:Z(96,-.02),w:Z(112,-.10),two:-.24,flap:.8,exp:calm,sway:.16,wind:.6});
 const c0=P({hy:-.10,sp:[.10,-.04,0],ch:[.02,-.02,0],ne:[-.04,.04,0],he:[-.02,.04,0],...step,ra:Z(56,-.10),rf:Z(44,.02),w:Z(60,-.04),two:-.24,flap:.3,exp:ang,sway:.6,wind:1.5});
 const c1=P({hy:-.36,sp:[.56,.36,0],ch:[.18,.22,0],ne:[-.32,-.28,0],he:[-.24,-.22,0],...deep,ra:Z(-38,.14),rf:Z(-48,.18),w:Z(-34,.20),two:-.24,flap:-.6,exp:ang,sway:.6,wind:1.6});
 const c2={...c1,hy:-.38,exp:{blink:1},sway:.12,wind:.4,flap:-.7};
 const low=P({hy:-.06,sp:[.04,.02,0],ch:[.02,.0,0],ne:[.10,.04,0],he:[.16,.06,0],...LG.wide,ra:Z(-100,.10),rf:Z(-80,.10),w:Z(-64,.10),flap:-.3,exp:calm,sway:.14,wind:.35});
 return playOwn([[0,G],[11,w0,'io'],[17,w1],[20.5,t0,'in'],[24,t1,'lin'],[30,out,'out'],[41,out],[47,y1,'in'],[51,y1],[59,go,'io'],[65,hi,'out'],[68.5,hi],[70,c0,'in'],[72,c1,'lin'],[77,c2,'out'],[90,c2],[99,low,'io'],[112,G]],i,[],-1)}};
// Vaelthar: his hands open and his rings widen (0-13); he gives them away (14-22); one hand closes the first on them (30-38), the other the second (42-50);
// both hands wide, and everything stands still (52-64); one fist, drawn in to his breast (65-70). He opens it: there is nothing in it (-88). The rings come home.
OWN['vaelthar']={n:116,cut:58,f(st,i){const G={...ST[st].idle,wmix:1,rings:0,wface:[0,-1,.2]},{Z,H}=AIM(-1),P=o=>({...POSE({w:[0,1,.1],...o}),wface:G.wface});G.rings=0;G.v={w:[0,1,.1],...G.v};
 const fl={L:LG.stand.L,R:LG.stand.R},open=P({hy:.02,sp:[-.08,0,0],ch:[-.08,0,0],ne:[.02,0,0],he:[-.06,0,0],...fl,ra:Z(200,.10),rf:Z(130,.10),la:Z(-10,.30),lf:Z(60,.30),rings:1.35,exp:calm,sway:.4,wind:.9});
 const give=P({hy:-.06,sp:[.16,.0,0],ch:[.06,0,0],ne:[-.06,0,0],he:[-.02,0,0],...LG.wide,ra:Z(6,-.50),rf:Z(16,-.12),la:Z(4,.40),lf:Z(14,.12),rings:.02,exp:calm,sway:.6,wind:1.3});
 const pre=P({hy:-.02,sp:[.0,-.30,0],ch:[-.02,-.18,0],ne:[.02,.24,0],he:[.02,.18,0],...LG.wide,ra:Z(120,-.10),rf:Z(70,.10),la:Z(0,.36),lf:Z(6,.12),rings:.02,exp:calm,sway:.3,wind:.7});
 const one=P({hy:-.10,sp:[.18,.26,0],ch:[.06,.16,0],ne:[-.08,-.20,0],he:[-.04,-.16,0],...LG.wide,ra:Z(-22,.06),rf:Z(-6,.20),la:Z(200,.40),lf:Z(160,.40),rings:.02,exp:ang,sway:.6,wind:1.4});
 const pr2=P({hy:-.04,sp:[.02,.38,0],ch:[.0,.22,0],ne:[.0,-.30,0],he:[.02,-.22,0],...LG.wide,ra:Z(-40,.0),rf:Z(-10,.10),la:Z(130,.40),lf:Z(80,.20),rings:.02,exp:calm,sway:.3,wind:.7});
 const two=P({hy:-.12,sp:[.18,-.28,0],ch:[.06,-.18,0],ne:[-.08,.22,0],he:[-.04,.18,0],...LG.wide,ra:Z(196,-.10),rf:Z(150,.0),la:Z(-20,.20),lf:Z(-4,.0),rings:.02,exp:ang,sway:.6,wind:1.4});
 const wide=P({hy:.02,sp:[-.14,0,0],ch:[-.12,0,0],ne:[.06,0,0],he:[.0,0,0],...fl,ra:Z(172,.10),rf:Z(150,.20),la:Z(16,.40),lf:Z(34,.40),rings:.02,exp:calm,sway:.25,wind:.8});
 const reach=P({hy:-.06,sp:[.10,.24,0],ch:[.04,.14,0],ne:[-.04,-.18,0],he:[.0,-.14,0],...LG.wide,ra:Z(10,.0),rf:Z(14,.0),la:Z(210,.40),lf:Z(190,.40),rings:.02,exp:calm,sway:.3,wind:.8});
 const fist=P({hy:-.12,sp:[.14,-.16,0],ch:[.08,-.10,0],ne:[-.02,.12,0],he:[.06,.10,0],...LG.wide,ra:Z(-96,.30),rf:Z(48,.40),la:Z(220,.40),lf:Z(200,.40),rings:.02,exp:ang,sway:.6,wind:1.5});
 const see=P({hy:-.04,sp:[.02,-.10,0],ch:[.02,-.06,0],ne:[.08,.08,0],he:[.16,.08,0],...fl,ra:Z(-76,.20),rf:Z(16,.30),la:[.45,-1,.05],lf:[.10,-1,.25],rings:.02,exp:calm,sway:.14,wind:.4});
 return playOwn([[0,G],[11,open,'io'],[14,open],[20,give,'in'],[26,give],[33,pre,'io'],[37.5,one,'in'],[41,one],[45,pr2,'io'],[49.5,two,'in'],[52,two],[59,wide,'io'],[63,wide],[66,reach,'in'],[67.5,reach],[70,fist,'in'],[79,fist],[86,see,'io'],[96,see],[116,G,'io']],i,[],-1)}};
const STEP={L:[[.16,-.62,1],[.05,-1,-.10]],R:[[-.22,-1,-.66],[-.12,-.80,-.95]]},DEEP={L:[[.22,-.30,1],[.07,-1,.02]],R:[[-.28,-.82,-1],[-.13,-.36,-1]]},LOW={L:[[.34,-.42,.90],[.12,-1,-.16]],R:[[-.40,-.60,-.40],[-.16,-.90,-.70]]};
const gaitOf=(k,o={},q=1)=>{const s=Math.sin(k*OT),c=Math.cos(k*OT),shin=(s,c)=>-.04+.62*q*s-1.15*q*Math.max(0,c);return POSE({L:[[.11,-1,.10+.68*q*s],[.04,-1,shin(s,c)]],R:[[-.12,-1,.10-.68*q*s],[-.05,-1,shin(-s,-c)]],...o,hy:(o.hy||0)-.06+.04*Math.abs(c)})};
// Commander Skarn fells them as one fells a tree: he walks up (-21), one stroke into it from our side (22-32), one from the other (33-47), into the same place;
// he sets his feet, takes it back as far as it goes (48-65), and goes through (66-72). The axe stays out (-84).
OWN['ashcommander']={n:112,cut:56,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE,two=-.27;
 const car={ra:Z(150,.30),rf:Z(70,.20),w:Z(112,.20),two,sp:[.12,-.16,0],ch:[.04,-.08,0],ne:[-.06,.12,0],he:[-.04,.10,0],sway:.3,wind:.7};
 const a0=P({hy:-.04,sp:[-.12,-.40,.0],ch:[-.10,-.24,0],ne:[.08,.34,0],he:[.06,.26,0],...STEP,ra:Z(110,.40),rf:Z(112,.40),w:Z(142,.55),two,exp:shout,sway:.3,wind:.8});
 const a1=P({hy:-.18,sp:[.30,.05,0],ch:[.10,.04,0],ne:[-.18,-.02,0],he:[-.12,-.02,0],...STEP,ra:Z(36,.14),rf:Z(18,.18),w:Z(36,.34),two,exp:shout,sway:.6,wind:1.6});
 const a2=P({hy:-.32,sp:[.52,.30,0],ch:[.16,.18,0],ne:[-.32,-.22,0],he:[-.22,-.18,0],...DEEP,ra:Z(-26,.12),rf:Z(-34,.10),w:Z(-22,.04),two,exp:shout,sway:.6,wind:1.5});
 const b0=P({hy:-.06,sp:[-.08,.46,0],ch:[-.08,.28,0],ne:[.06,-.38,0],he:[.04,-.28,0],...STEP,ra:Z(100,-.46),rf:Z(108,-.40),w:Z(140,-.62),two,exp:shout,sway:.4,wind:1.0});
 const b1=P({hy:-.18,sp:[.30,.16,0],ch:[.10,.10,0],ne:[-.18,-.12,0],he:[-.12,-.10,0],...STEP,ra:Z(40,-.20),rf:Z(20,-.12),w:Z(36,-.36),two,exp:shout,sway:.6,wind:1.6});
 const b2=P({hy:-.32,sp:[.52,-.06,0],ch:[.16,-.04,0],ne:[-.32,.06,0],he:[-.22,.04,0],...DEEP,ra:Z(-24,-.04),rf:Z(-32,.0),w:Z(-20,-.08),two,exp:shout,sway:.6,wind:1.5});
 const c0=P({hy:-.26,sp:[.16,-.70,0],ch:[.04,-.42,0],ne:[-.04,.56,0],he:[-.02,.42,0],...LOW,ra:H(140,-.24),rf:H(150,-.02),w:H(176,.10),two,exp:ang,sway:.2,wind:.8});
 const c1={...c0,hy:-.31,rot:{...c0.rot,spine:[.18,-.78,0]}};
 const d0=P({hy:-.26,sp:[.28,-.20,0],ch:[.08,-.12,0],ne:[-.16,.16,0],he:[-.10,.12,0],...DEEP,ra:H(74,-.22),rf:H(64,-.10),w:H(84,-.04),two,exp:shout,sway:.6,wind:1.6});
 const d1=P({hy:-.28,sp:[.34,.26,0],ch:[.10,.16,0],ne:[-.22,-.18,0],he:[-.14,-.14,0],...DEEP,ra:H(12,-.16),rf:H(4,-.08),w:H(-2,-.04),two,exp:shout,sway:.6,wind:1.8});
 const d2=P({hy:-.24,sp:[.22,.74,0],ch:[.06,.44,0],ne:[-.10,-.56,0],he:[-.06,-.44,0],...DEEP,ra:H(-50,.0),rf:H(-74,.08),w:H(-96,.14),two,exp:shout,sway:.5,wind:1.3});
 const d3={...d2,exp:ang,sway:.12,wind:.4};
 if(i>5&&i<21)return playOwn([[0,gaitOf((i-6)/14,car)],[112,gaitOf((i-6)/14,car)]],i);
 return playOwn([[0,G],[6,gaitOf(0,car),'io'],[21,gaitOf(1,car)],[26,a0,'io'],[28,a0],[29.6,a1,'in'],[31,a2,'lin'],[35,a2],[42,b0,'io'],[44,b0],[45.6,b1,'in'],[47,b2,'lin'],[51,b2],[59,c0,'io'],[66,c1,'out'],[68,d0,'in'],[69.6,d1,'lin'],[73,d2,'out'],[84,d3],[112,G,'io']],i)}};
// Varr the Hunter: down on one knee, a trap from his belt (-12), sent along the floor (13-20); he waits, and pulls the chain (30-35). Then he has time:
// he gets up, turns the spear over (-50), aims (-62), three steps (63-69), and lets it go (70-73). His hand stays open. The chain brings it back (96-106).
OWN['hunter']={n:122,cut:60,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE;
 const kn={L:[[.30,-.30,.95],[.10,-1,.0]],R:[[-.26,-1,-.10],[-.12,-.30,-1]]};
 const k0=P({hy:-.42,sp:[.44,.10,0],ch:[.16,.06,0],ne:[-.30,-.06,0],he:[-.20,-.04,0],...kn,ra:Z(200,-.10),rf:Z(150,.0),w:Z(60,-.20),la:[.30,-.90,-.30],lf:[-.10,-1,.10],sway:.2,wind:.4});
 const k1=P({hy:-.44,sp:[.52,-.26,0],ch:[.18,-.16,0],ne:[-.34,.20,0],he:[-.22,.16,0],...kn,ra:Z(200,-.10),rf:Z(150,.0),w:Z(56,-.20),la:Z(-20,.30),lf:Z(-4,.20),exp:ang,sway:.4,wind:1});
 const k2=P({hy:-.44,sp:[.38,-.10,0],ch:[.14,-.06,0],ne:[-.26,.08,0],he:[-.20,.06,0],...kn,ra:Z(200,-.10),rf:Z(150,.0),w:Z(60,-.20),la:Z(-40,.36),lf:Z(6,.20),exp:calm,sway:.12,wind:.3});
 const k3=P({hy:-.38,sp:[.10,.34,0],ch:[.04,.20,0],ne:[-.10,-.26,0],he:[-.10,-.20,0],...kn,ra:Z(200,-.10),rf:Z(150,.0),w:Z(66,-.20),la:Z(200,.60),lf:Z(120,.40),exp:ang,sway:.5,wind:1.2});
 const aim=P({hy:-.12,sp:[-.06,-.54,.0],ch:[-.06,-.34,0],ne:[.06,.46,0],he:[.0,.36,0],...STEP,ra:Z(168,-.20),rf:Z(96,-.10),w:Z(2,.0),la:Z(4,.30),lf:Z(8,.10),exp:ang,sway:.2,wind:.6});
 const aim2={...aim,hy:-.16,rot:{...aim.rot,spine:[-.10,-.60,0]},sway:.12};
 const run=k=>({...gaitOf(k,{sp:[.10,-.50,0],ch:[.02,-.32,0],ne:[-.06,.44,0],he:[-.04,.34,0],ra:Z(170,-.20),rf:Z(98,-.10),w:Z(3,.0),la:Z(4,.30),lf:Z(8,.10),exp:ang,sway:.5,wind:1.4},1.3)});
 const rel=P({hy:-.18,sp:[.26,.10,0],ch:[.10,.06,0],ne:[-.18,-.06,0],he:[-.12,-.06,0],...DEEP,ra:Z(70,-.06),rf:Z(38,.0),w:Z(4,.0),la:Z(200,.40),lf:Z(230,.30),exp:shout,sway:.6,wind:1.7});
 const fol=P({hy:-.30,sp:[.56,.44,0],ch:[.18,.28,0],ne:[-.34,-.36,0],he:[-.24,-.28,0],...DEEP,ra:Z(-20,.14),rf:Z(-36,.14),w:Z(-20,.0),la:Z(196,.50),lf:Z(180,.40),exp:shout,sway:.6,wind:1.6});
 const st2=P({hy:-.06,sp:[.06,.10,0],ch:[.02,.06,0],ne:[.0,-.06,0],he:[.04,-.06,0],...LG.wide,ra:[-.50,-1,.20],rf:[-.20,-.90,.50],w:[-.1,-.5,.9],la:Z(-30,.40),lf:Z(20,.20),exp:calm,sway:.14,wind:.4});
 const pul=P({hy:-.10,sp:[-.06,.30,0],ch:[-.04,.18,0],ne:[.04,-.22,0],he:[.02,-.18,0],...STEP,ra:Z(10,-.10),rf:Z(60,.0),w:Z(80,.0),la:Z(210,.50),lf:Z(140,.40),exp:calm,sway:.4,wind:.9});
 let q;if(i>62&&i<70)q=playOwn([[0,run((i-62)/8)],[122,run((i-62)/8)]],i);else q=playOwn([[0,G],[9,k0,'io'],[12,k0],[16,k1,'in'],[23,k2,'out'],[30,k2],[34,k3,'in'],[38,k3],[49,aim,'io'],[62,aim2,'out'],[69.5,run(.9)],[71,rel,'in'],[74,fol,'out'],[82,fol],[92,st2,'io'],[96,st2],[101,pul,'in'],[106,pul],[122,G,'io']],i);
 return i>=71&&i<101?{...q,bare:1}:q}};
// Tethis: he turns the trident over (-14) and drives it into the stone (15-20); three times he leans on it and turns it, like the key of something very old (21-62);
// he takes hold low (-66) and tears it out, up (67-71), and what was locked in comes with it.
OWN['champion']={n:118,cut:58,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE,two=.30;
 const up=P({hy:.02,sp:[-.14,-.10,0],ch:[-.12,-.06,0],ne:[.06,.08,0],he:[.06,.06,0],...LG.wide,ra:Z(76,-.20),rf:Z(80,.0),w:Z(-84,.0),two:-.15,sway:.2,wind:.6});
 const inn=P({hy:-.34,sp:[.42,.0,0],ch:[.14,0,0],ne:[-.26,0,0],he:[-.12,0,0],...DEEP,ra:Z(-8,-.10),rf:Z(-16,.04),w:Z(-84,.0),two:-.15,exp:shout,sway:.6,wind:1.5});
 const tu=(s,h=0)=>P({hy:-.28-h,sp:[.34,.52*s,.06*s],ch:[.12,.32*s,0],ne:[-.20,-.40*s,0],he:[-.10,-.28*s,0],...(s>0?DEEP:STEP),ra:Z(s<0?-16:-2,-.24*s),rf:Z(s<0?-22:-12,-.30*s),w:Z(-84,.10*s),two:-.15,exp:ang,sway:.6,wind:1.2});
 const grip=P({hy:-.46,sp:[.62,-.10,0],ch:[.20,-.06,0],ne:[-.30,.08,0],he:[-.16,.06,0],...DEEP,ra:Z(-46,-.10),rf:Z(-34,.04),w:Z(-84,.0),two:-.15,exp:ang,sway:.2,wind:.6});
 const out=P({hy:-.02,sp:[-.20,.16,0],ch:[-.16,.10,0],ne:[.0,-.12,0],he:[-.10,-.10,0],...STEP,ra:Z(54,.0),rf:Z(74,.04),w:Z(58,.0),two:-.15,exp:shout,sway:.6,wind:1.7});
 const out2=P({hy:.02,sp:[-.26,.10,0],ch:[-.20,.06,0],ne:[-.02,-.08,0],he:[-.14,-.06,0],...STEP,ra:Z(78,-.10),rf:Z(86,.0),w:Z(86,.0),two:-.15,exp:shout,sway:.4,wind:1.2});
 return playOwn([[0,G],[12,up,'io'],[15,up],[19,inn,'in'],[23,inn],[28,tu(-1),'io'],[33,tu(1),'io'],[38,tu(-1),'io'],[43.5,tu(1,.03),'io'],[48.5,tu(-1,.03),'io'],[54,tu(1,.06),'io'],[62,grip,'io'],[66,grip],[69,out,'in'],[72,out2,'out'],[86,out2],[118,G,'io']],i)}};
// The Inquisitor: the bell of his staff goes along the floor (12-30), out on our side of them, and back on the other (31-47), and draws the line;
// he lifts it over them (48-66) while it swings, and brings it down (67-71).
OWN['inquisitor']={n:120,cut:58,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE,two=-.36;
 const w0=P({hy:-.24,sp:[.36,-.50,0],ch:[.12,-.30,0],ne:[-.22,.40,0],he:[-.12,.30,0],...STEP,ra:H(120,-.40),rf:H(110,-.34),w:H(120,-.34),two,sway:.3,wind:.7});
 const w1=P({hy:-.28,sp:[.46,.0,0],ch:[.14,0,0],ne:[-.28,0,0],he:[-.18,0,0],...DEEP,ra:H(46,-.40),rf:H(40,-.36),w:H(48,-.32),two,exp:ang,sway:.5,wind:1.3});
 const w2=P({hy:-.30,sp:[.48,.34,0],ch:[.15,.20,0],ne:[-.30,-.26,0],he:[-.20,-.20,0],...DEEP,ra:H(-4,-.34),rf:H(-10,-.30),w:H(0,-.26),two,exp:ang,sway:.6,wind:1.4});
 const v1=P({hy:-.24,sp:[.38,.62,0],ch:[.12,.38,0],ne:[-.22,-.48,0],he:[-.14,-.36,0],...STEP,ra:H(-60,-.30),rf:H(-64,-.24),w:H(-62,-.24),two,exp:ang,sway:.6,wind:1.4});
 const v2=P({hy:-.16,sp:[.18,.76,0],ch:[.04,.46,0],ne:[-.08,-.60,0],he:[-.04,-.46,0],...STEP,ra:H(-108,-.16),rf:H(-120,-.04),w:H(-124,-.14),two,exp:ang,sway:.5,wind:1.1});
 const hi=P({hy:.04,sp:[-.20,.10,0],ch:[-.16,.06,0],ne:[.10,-.08,0],he:[.12,-.06,0],...LG.stand,ra:Z(92,-.24),rf:Z(94,-.04),w:Z(98,-.10),two,exp:calm,sway:.3,wind:.7});
 const hi2=P({hy:.06,sp:[-.26,.08,0],ch:[-.20,.04,0],ne:[.12,-.06,0],he:[.14,-.04,0],...LG.stand,ra:Z(100,-.24),rf:Z(104,-.04),w:Z(118,-.10),two,exp:shout,sway:.25,wind:.6});
 const d0=P({hy:-.10,sp:[.16,.04,0],ch:[.04,.02,0],ne:[-.08,-.02,0],he:[-.04,-.02,0],...STEP,ra:Z(50,-.10),rf:Z(34,.0),w:Z(44,.0),two,exp:shout,sway:.6,wind:1.6});
 const d1=P({hy:-.40,sp:[.66,.10,0],ch:[.22,.06,0],ne:[-.40,-.08,0],he:[-.26,-.06,0],...DEEP,ra:Z(-30,.04),rf:Z(-34,.08),w:Z(-24,.0),two,exp:shout,sway:.6,wind:1.7});
 const d2={...d1,hy:-.42,exp:calm,sway:.14,wind:.5};
 return playOwn([[0,G],[11,w0,'io'],[14,w0],[21,w1,'in'],[27,w2,'out'],[31,w2],[38,v1,'in'],[44,v2,'out'],[47,v2],[56,hi,'io'],[65,hi2,'out'],[67,hi2],[69.2,d0,'in'],[71,d1,'lin'],[75,d2,'out'],[90,d2],[120,G,'io']],i)}};
// The Namekeeper: his free hand lets the pages go (0-14), and he looks for theirs (-28); a stroke of the staff, as of a pen (29-36), and one across it (45-52);
// then he drives the staff into the place where they cross (54-63), levers it open over his head (63-83), and brings it down (84-86).
OWN['namekeeper']={n:130,cut:65,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE;
 const g0=P({hy:.0,sp:[-.06,-.24,0],ch:[-.05,-.14,0],ne:[.02,.20,0],he:[-.04,.16,0],...LG.stand,ra:[-.85,-.75,.0],rf:[-.55,.05,.75],w:[-.10,1,.05],la:Z(20,.40),lf:Z(44,.20),exp:calm,sway:.4,wind:1});
 const rd=P({hy:-.02,sp:[.04,-.06,0],ch:[.03,-.04,0],ne:[.06,.06,0],he:[.14,.04,.05],...LG.stand,ra:[-.85,-.75,.0],rf:[-.55,.05,.75],w:[-.10,1,.05],la:Z(-20,.50),lf:Z(48,.10),exp:calm,sway:.16,wind:.4});
 const p0=P({hy:-.04,sp:[-.10,-.44,0],ch:[-.08,-.26,0],ne:[.06,.36,0],he:[.04,.28,0],...STEP,ra:Z(124,.10),rf:Z(100,.10),w:Z(112,.24),la:Z(10,.50),lf:Z(20,.30),exp:ang,sway:.3,wind:.8});
 const p1=P({hy:-.16,sp:[.28,-.04,0],ch:[.08,-.02,0],ne:[-.16,.04,0],he:[-.10,.04,0],...STEP,ra:Z(44,.0),rf:Z(26,.04),w:Z(30,.06),la:Z(190,.50),lf:Z(170,.40),exp:ang,sway:.6,wind:1.5});
 const p2=P({hy:-.22,sp:[.38,.40,0],ch:[.12,.24,0],ne:[-.22,-.32,0],he:[-.14,-.24,0],...STEP,ra:Z(-30,.10),rf:Z(-30,.08),w:Z(-24,.0),la:Z(200,.50),lf:Z(190,.40),exp:ang,sway:.5,wind:1.4});
 const q0=P({hy:-.08,sp:[.10,.60,0],ch:[.02,.36,0],ne:[-.02,-.46,0],he:[.0,-.36,0],...STEP,ra:H(-90,.10),rf:H(-104,.16),w:H(-128,.10),la:Z(200,.50),lf:Z(190,.40),exp:ang,sway:.3,wind:.8});
 const q1=P({hy:-.18,sp:[.24,.16,0],ch:[.07,.10,0],ne:[-.14,-.12,0],he:[-.08,-.10,0],...STEP,ra:H(-20,.0),rf:H(-6,.02),w:H(-4,.04),la:Z(200,.50),lf:Z(190,.40),exp:ang,sway:.6,wind:1.6});
 const q2=P({hy:-.16,sp:[.16,-.44,0],ch:[.04,-.26,0],ne:[-.06,.36,0],he:[-.02,.28,0],...STEP,ra:H(66,-.10),rf:H(82,.0),w:H(104,.04),la:Z(180,.50),lf:Z(170,.40),exp:ang,sway:.5,wind:1.2});
 const h0=P({hy:-.20,sp:[.34,-.34,0],ch:[.12,-.20,0],ne:[-.18,.30,0],he:[-.08,.22,0],...DEEP,ra:H(14,-.10),rf:H(10,-.02),w:H(6,.10),two:-.30,exp:ang,sway:.4,wind:1.1});
 const h1=P({hy:-.28,sp:[.46,-.20,0],ch:[.16,-.12,0],ne:[-.24,.20,0],he:[-.14,.14,0],...DEEP,ra:H(8,-.06),rf:H(4,.0),w:H(0,.12),two:-.30,exp:shout,sway:.3,wind:.9});
 const l1=P({hy:-.26,sp:[.32,-.12,0],ch:[.12,-.08,0],ne:[-.16,.12,0],he:[-.08,.10,0],...DEEP,ra:Z(22,-.10),rf:Z(30,.0),w:Z(34,.06),two:-.30,exp:shout,sway:.3,wind:1.1});
 const l2=P({hy:-.06,sp:[-.10,.04,0],ch:[-.08,.02,0],ne:[.06,-.04,0],he:[.06,-.03,0],...STEP,ra:Z(80,-.20),rf:Z(84,-.04),w:Z(92,.0),two:-.30,exp:shout,sway:.6,wind:1.6});
 const l3=P({hy:-.02,sp:[-.24,.08,0],ch:[-.18,.05,0],ne:[.12,-.06,0],he:[.12,-.04,0],...STEP,ra:Z(94,-.22),rf:Z(98,-.04),w:Z(112,.0),two:-.30,exp:ang,sway:.5,wind:1.7});
 const l4=P({hy:.02,sp:[-.30,.10,0],ch:[-.22,.06,0],ne:[.14,-.08,0],he:[.16,-.06,0],...STEP,ra:Z(100,-.22),rf:Z(108,-.04),w:Z(124,.0),two:-.30,exp:shout,sway:.6,wind:1.9});
 const d0=P({hy:-.12,sp:[.18,.04,0],ch:[.05,.02,0],ne:[-.10,-.02,0],he:[-.05,-.02,0],...STEP,ra:Z(48,-.10),rf:Z(32,.0),w:Z(40,.0),two:-.30,exp:shout,sway:.6,wind:1.7});
 const d1=P({hy:-.42,sp:[.66,.10,0],ch:[.22,.06,0],ne:[-.40,-.08,0],he:[-.26,-.06,0],...DEEP,ra:Z(-30,.04),rf:Z(-34,.08),w:Z(-22,.0),two:-.30,exp:shout,sway:.6,wind:1.8});
 const d2={...d1,exp:calm,sway:.14,wind:.5};
 return playOwn([[0,G],[10,g0,'io'],[14,g0],[20,rd,'io'],[25,rd],[31,p0,'io'],[33,p1,'in'],[36,p2,'out'],[39,p2],[47,q0,'io'],[49.4,q1,'in'],[53,q2,'out'],[54.5,q2],[59,h0,'io'],[61,h1,'in'],[63,h1],[66,l1,'io'],[71,l2,'io'],[76,l3,'out'],[83,l4,'io'],[84.4,d0,'in'],[86.4,d1,'lin'],[100,d2],[130,G,'io']],i)}};
// The Mapmaker walks up with the wheel of his staff dragging behind him (6-24), rips it up through them (28-33), lets it go round over his head and brings it back flat (43-49);
// then he turns the staff over, goes up on his toes with it (56-66), and drives the spear into the floor (67-69) and holds it there while the floor bursts (77-96).
OWN['mapmaker']={n:128,cut:64,f(st,i){const G={...ST[st].idle,wmix:1,wface:[0,-1,.2]},{Z,H}=AIM(),P=POSE;
 const car={ra:H(128,-.62),rf:H(150,-.50),w:H(168,-.40),la:Z(-50,.30),lf:Z(0,.20),sp:[.34,-.34,0],ch:[.12,-.20,0],ne:[-.20,.28,0],he:[-.12,.22,0],exp:ang,sway:.5,wind:0.68};
 const u0=P({hy:-.30,sp:[.30,-.80,0],ch:[.08,-.46,0],ne:[-.14,.62,0],he:[-.08,.48,0],...STEP,ra:H(132,-.50),rf:H(150,-.44),w:H(172,-.34),two:-.27,exp:ang,sway:.4,wind:1});
 const u1=P({hy:-.34,sp:[.44,-.26,0],ch:[.14,-.16,0],ne:[-.24,.22,0],he:[-.14,.16,0],...DEEP,ra:H(70,-.62),rf:H(56,-.48),w:H(62,-.30),two:-.27,exp:shout,sway:.6,wind:0.77});
 const u2=P({hy:-.24,sp:[.22,.10,0],ch:[.06,.06,0],ne:[-.10,-.08,0],he:[-.04,-.06,0],...DEEP,ra:Z(-4,.10),rf:Z(8,.08),w:Z(8,.04),two:-.27,exp:shout,sway:.6,wind:0.82});
 const u3=P({hy:-.02,sp:[-.14,.30,0],ch:[-.10,.18,0],ne:[.06,-.24,0],he:[.06,-.18,0],...STEP,ra:Z(70,-.10),rf:Z(84,.0),w:Z(92,.0),two:-.27,exp:shout,sway:.6,wind:0.75});
 const u4=P({hy:.02,sp:[-.24,.16,0],ch:[-.18,.10,0],ne:[.12,-.14,0],he:[.12,-.10,0],...STEP,ra:Z(92,-.16),rf:Z(108,-.04),w:Z(138,.10),two:-.27,exp:ang,sway:.4,wind:0.62});
 const s0=P({hy:-.20,sp:[.10,-.74,0],ch:[.02,-.44,0],ne:[-.02,.58,0],he:[.0,.44,0],...LOW,ra:H(118,.10),rf:H(126,.16),w:H(158,.24),two:-.27,exp:ang,sway:.35,wind:.9});
 const s1=P({hy:-.28,sp:[.28,-.24,0],ch:[.08,-.14,0],ne:[-.16,.20,0],he:[-.10,.14,0],...DEEP,ra:H(66,-.16),rf:H(56,-.08),w:H(66,-.02),two:-.27,exp:shout,sway:.6,wind:0.80});
 const s2=P({hy:-.30,sp:[.32,.26,0],ch:[.10,.16,0],ne:[-.20,-.18,0],he:[-.14,-.14,0],...DEEP,ra:H(8,-.16),rf:H(0,-.08),w:H(-8,-.02),two:-.27,exp:shout,sway:.6,wind:0.85});
 const s3=P({hy:-.26,sp:[.22,.76,0],ch:[.06,.46,0],ne:[-.10,-.58,0],he:[-.06,-.46,0],...DEEP,ra:H(-54,.0),rf:H(-78,.06),w:H(-104,.10),two:-.27,exp:shout,sway:.6,wind:0.72});
 const t0=P({hy:-.04,sp:[-.06,.20,0],ch:[-.06,.12,0],ne:[.04,-.16,0],he:[.02,-.12,0],...STEP,ra:Z(46,-.20),rf:Z(74,-.10),w:Z(96,-.06),two:-.27,exp:ang,sway:.4,wind:0.62});
 const t1=P({hy:.05,sp:[-.24,.06,0],ch:[-.20,.04,0],ne:[.16,-.04,0],he:[.16,-.02,0],...STEP,ra:Z(76,-.24),rf:Z(92,-.14),w:Z(92,-.02),two:-.27,exp:shout,sway:.3,wind:.9});
 const k0=P({hy:-.18,sp:[.24,.02,0],ch:[.08,.0,0],ne:[-.12,.0,0],he:[-.06,.0,0],...DEEP,ra:Z(22,-.20),rf:Z(34,-.12),w:Z(90,-.02),two:-.27,exp:shout,sway:.6,wind:0.82});
 const k1=P({hy:-.52,sp:[.58,.02,0],ch:[.20,.0,0],ne:[-.34,.0,0],he:[-.24,.0,0],...DEEP,ra:Z(-22,-.20),rf:Z(0,-.14),w:Z(88,-.02),two:-.27,exp:shout,sway:.5,wind:1.0});
 const k2=P({hy:-.49,sp:[.52,.0,0],ch:[.18,.0,0],ne:[-.20,.0,0],he:[-.06,.0,0],...DEEP,ra:Z(-18,-.20),rf:Z(4,-.14),w:Z(88,-.02),two:-.27,exp:shout,sway:.5,wind:.9});
 const k3={...k1,exp:calm,sway:.3,wind:1};
 if(i>5&&i<24)return playOwn([[0,gaitOf((i-6)/12,car,1.25)],[128,gaitOf((i-6)/12,car,1.25)]],i);
 return playOwn([[0,G],[6,gaitOf(0,car,1.25),'io'],[24,gaitOf(1.5,car,1.25)],[27,u0,'io'],[28,u0],[29.6,u1,'in'],[30.8,u2,'lin'],[33,u3,'out'],[38,u4,'out'],[41.5,s0,'io'],[43,s0],[44.6,s1,'in'],[46,s2,'lin'],[49,s3,'out'],[53,s3],[59,t0,'io'],[64,t1,'out'],[66.5,t1],[67.6,k0,'in'],[68.8,k1,'lin'],[75,k1],[77.5,k2,'out'],[92,k2],[100,k3,'io'],[106,G,'io'],[128,G]],i)}};
const BIGS={devourer:7.9,belfry:6.1,colossus:3.75,harvester:3.4,swallower:4.1,forgedragon:7.8,guardian:5.5,pageeater:7.0,rootgate:4.8,seer:5.0,prisoner:5.2,schism:4.6,lastwall:5.2,authority:5.4,starwave:5.0,deeplantern:5.0,first:6.0,devourer_foe:5.0};
const BIGT={};function monFrame(an,i,id){if(an==='big')return{t:0,a:{big:BIGT[id]?BIGT[id][i]:i/24}};const n=MCOUNT[an];if(an==='idle')return{t:i/n,a:{}};if(an==='victory')return{t:i/n,a:{open:.5+.12*Math.sin(i/n*6.283)}};const K=MM[an],t=i/(n-1);let k=1;while(k<K.length-1&&t>K[k][0])k++;const A=K[k-1],B=K[k],u=EZ[B[2]||'io']((t-A[0])/(B[0]-A[0])),a={};for(const q of['lunge','open','hurt','down'])a[q]=lp(A[1][q]||0,B[1][q]||0,u);return{t:0,a}}
function walkFrame(i,weap){const t=i/8*6.283,s=Math.sin(t),c=Math.cos(t);const leg=(q)=>{const S=Math.sin(q),b=Math.max(0,Math.cos(q));return[[0,-1,S*.62],[0,-1,S*.62-b*1.1-.12]]};const A=leg(t),B=leg(t+3.1416);
 const p={hy:-.03+Math.abs(c)*.035,rot:{spine:[.1,s*.12,0],chest:[.03,s*.1,0],neck:[-.05,-s*.1,0],head:[-.03,-s*.1,0]},v:{lu:[.07,...A[0].slice(1)],ll:[.03,...A[1].slice(1)],ru:[-.07,...B[0].slice(1)],rl:[-.03,...B[1].slice(1)],ra:[-.3,-1,s*.35],rf:[-.15,-1,.35+s*.35],la:[.3,-1,-s*.35],lf:[.1,-1,.35-s*.35],w:[-.2,-.5,-1]},two:0};return{pose:fin(p),sway:.24,wind:.6,exp:{}}}
function restFrame(i,st){const p=br({...ST.sword.vic,exp:{},v:{...ST.sword.vic.v,ra:[-.36,-1,.05],rf:[-.2,-1,.28],la:[.36,-1,.05],lf:[.12,-1,.35],w:[-.18,-.62,-.8]},...(st==='staff'||st==='scythe'?{}:{})},i/4);if(st==='staff'||st==='scythe'){const q=br(ST.staff.idle,i/4);q.wface=[0,0,-1];return{pose:fin(q),sway:q.sway,wind:.2,exp:{}}}return{pose:fin(p),sway:.06,wind:.2,exp:{}}}
