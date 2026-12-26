const D=[0,-1,0],RA=[-1,0,0],LA=[1,0,0];
const mk=(p)=>({hy:p.hy||0,rot:{spine:p.sp||[0,0,0],chest:p.ch||[0,0,0],neck:p.ne||[0,0,0],head:p.he||[0,0,0]},v:{lu:p.L[0],ll:p.L[1],ru:p.R[0],rl:p.R[1],ra:p.ra,rf:p.rf,la:p.la||[.5,-1,.1],lf:p.lf||[.1,-1,.4],w:p.w},two:p.two||0,sway:p.sway??.12,wind:p.wind??.25,exp:p.exp||{},wface:p.wface});
const LG={wide:{L:[[.14,-1,.46],[.04,-1,-.12]],R:[[-.24,-1,-.26],[-.12,-1,-.6]]},lunge:{L:[[.12,-.72,.9],[.03,-1,-.1]],R:[[-.16,-1,-.6],[-.1,-.75,-.8]]},stand:{L:[[.12,-1,.12],[.04,-1,-.03]],R:[[-.13,-1,-.05],[-.05,-1,-.1]]},back:{L:[[.14,-1,.25],[.04,-1,.0]],R:[[-.2,-1,-.1],[-.1,-1,-.75]]},kneel:{L:[[.16,-.25,1],[.05,-1,-.05]],R:[[-.14,-1,.1],[-.08,-.12,-1]]}};
const ang={angry:.85},shout={angry:.9,aa:.6},joy={happy:.9},pain={sad:.7,blink:1,oh:.4},calm={};
const ST={
sword:{idle:mk({hy:-.05,sp:[.08,-.2,0],ch:[.02,-.12,0],ne:[-.04,.15,0],he:[-.02,.15,0],...LG.wide,ra:[-.34,-1,.15],rf:[.42,-.12,1],w:[-.12,.62,.78],two:-.1}),
 wind:mk({hy:-.09,sp:[-.02,-.5,0],ch:[-.05,-.3,0],ne:[0,.35,0],he:[0,.35,0],...LG.back,ra:[-.75,.25,.1],rf:[.45,.9,.15],w:[-.35,.6,-.75],two:-.1,exp:ang,sway:.05}),
 hit:mk({hy:-.2,sp:[.3,.4,0],ch:[.12,.3,0],ne:[-.2,-.3,0],he:[-.12,-.3,0],...LG.lunge,ra:[-.15,-.25,1],rf:[.25,-.5,1],w:[.35,-.18,1],la:[.8,-.45,-.6],lf:[.5,-.4,-.8],exp:shout,sway:.42,wind:1}),
 cast:mk({hy:-.03,sp:[-.08,-.1,0],ne:[-.05,.05,0],he:[-.12,.05,0],...LG.wide,ra:[-.5,.75,.35],rf:[.1,1,.1],w:[.15,1,.35],la:[.55,-.7,.4],lf:[.3,.1,1],exp:shout,sway:.3,wind:.9}),
 vic:mk({...LG.stand,sp:[0,-.1,0],he:[-.05,.2,0],ra:[-.6,-.7,.2],rf:[-.1,.85,.45],w:[-.25,.8,-.6],la:[.45,-1,-.1],lf:[.05,-1,.3],exp:joy})},
heavy:{idle:mk({hy:-.05,sp:[.06,-.15,0],ne:[-.04,.1,0],he:[0,.15,0],...LG.wide,ra:[-.5,-1,-.05],rf:[.2,.35,1],w:[-.38,.75,-.62],la:[.5,-1,.15],lf:[.05,-.5,.8]}),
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
ST.scythe={...ST.heavy,idle:mk({hy:-.03,sp:[.04,-.18,0],he:[0,.18,0],...LG.wide,ra:[-.45,-1,.2],rf:[.3,-.25,1],w:[-.3,.93,-.2],two:-.3,wface:[0,0,1]}),vic:mk({...LG.stand,he:[.03,.2,.08],ra:[-.45,-1,.1],rf:[-.1,-.1,1],w:[-.1,1,-.1],la:[.5,-1,0],lf:[.0,-1,.3],exp:joy})};
const hurt=st=>mk({hy:-.06,sp:[-.28,-.1,0],ch:[-.1,0,0],he:[-.22,0,0],...LG.back,ra:[-.7,-.7,.1],rf:[-.3,-.2,.9],w:ST[st].idle.v.w,la:[.7,-.6,.2],lf:[.3,-.1,.9],exp:pain,sway:-.12,wind:-.5});
const kneel=mk({hy:-.5,sp:[.42,0,0],ch:[.2,0,0],ne:[.2,0,0],he:[.25,0,0],...LG.kneel,ra:[-.35,-1,.5],rf:[0,-1,.5],w:[.3,-.45,1],la:[.3,-1,.5],lf:[-.2,-.8,.7],exp:{blink:1,sad:.5},sway:.05,wind:0});
const lp=(a,b,t)=>a+(b-a)*t,la3=(a,b,t)=>a.map((x,i)=>lp(x,b[i],t)),nz=a=>{const l=Math.hypot(...a);return a.map(x=>x/l)};
function mixP(a,b,t){const o={hy:lp(a.hy,b.hy,t),rot:{},v:{},two:t<.5?a.two:b.two,sway:lp(a.sway,b.sway,t),wind:lp(a.wind,b.wind,t),exp:t<.5?a.exp:b.exp,wface:a.wface||b.wface};for(const k in a.rot)o.rot[k]=la3(a.rot[k],b.rot[k],t);for(const k in a.v)o.v[k]=la3(nz(a.v[k]),nz(b.v[k]),t);return o}
function fin(p){return{hy:p.hy,rot:p.rot,two:p.two,wdir:p.v.w,wface:p.wface,aim:[["leftUpperLeg",D,p.v.lu],["leftLowerLeg",D,p.v.ll],["rightUpperLeg",D,p.v.ru],["rightLowerLeg",D,p.v.rl],["rightUpperArm",RA,p.v.ra],["rightLowerArm",RA,p.v.rf],["leftUpperArm",LA,p.v.la],["leftLowerArm",LA,p.v.lf]]}}
const COUNT={idle:8,attack:7,cast:5,hurt:2,defeat:2,victory:4},MCOUNT={idle:8,attack:6,cast:4,hurt:2,defeat:2,victory:2};
function br(p,t,a=1){const s=Math.sin(t*6.283),c=Math.cos(t*6.283);return{...p,hy:p.hy+s*.010*a,sway:p.sway+c*.045,wind:p.wind+.12*s,rot:{...p.rot,chest:[p.rot.chest[0]-s*.025,p.rot.chest[1],0],head:[p.rot.head[0]+s*.015,...p.rot.head.slice(1)]},v:{...p.v,ra:[p.v.ra[0],p.v.ra[1],p.v.ra[2]+s*.025],w:[p.v.w[0],p.v.w[1]+s*.03,p.v.w[2]]}}}
function heroFrame(st,an,i){const S=ST[st],I=S.idle;let p;
 if(an==='idle')p=br(I,i/8);if(an==='attack')p=[mixP(I,S.wind,.55),S.wind,mixP(S.wind,S.hit,.5),S.hit,{...S.hit,hy:S.hit.hy-.02,sway:.3},mixP(S.hit,I,.45),mixP(S.hit,I,.8)][i];
 if(an==='cast')p=[mixP(I,S.cast,.45),S.cast,{...S.cast,sway:.38,hy:S.cast.hy+.015},{...S.cast,sway:.26},mixP(S.cast,I,.6)][i];
 if(an==='hurt')p=[hurt(st),mixP(hurt(st),I,.45)][i];if(an==='defeat')p=[mixP(hurt(st),kneel,.6),kneel][i];if(an==='victory')p=br(S.vic,i/4);
 return{pose:fin(p),sway:p.sway,wind:p.wind,exp:p.exp}}
function monFrame(an,i){const n=MCOUNT[an],t=i/n;if(an==='idle')return{t,a:{}};if(an==='attack')return{t:0,a:[{lunge:-.3,open:.3},{lunge:-.5,open:.6},{lunge:.5,open:1},{lunge:1,open:.4},{lunge:.7,open:.1},{lunge:.25}][i]};if(an==='cast')return{t:0,a:[{open:.5},{open:1},{open:1.1},{open:.4}][i]};if(an==='hurt')return{t:0,a:[{hurt:1},{hurt:.4}][i]};if(an==='defeat')return{t:0,a:[{hurt:.6,down:.5},{down:1}][i]};return{t:i/2,a:{open:.5}}}
function walkFrame(i,weap){const t=i/8*6.283,s=Math.sin(t),c=Math.cos(t);const leg=(q)=>{const S=Math.sin(q),b=Math.max(0,Math.cos(q));return[[0,-1,S*.62],[0,-1,S*.62-b*1.1-.12]]};const A=leg(t),B=leg(t+3.1416);
 const p={hy:-.03+Math.abs(c)*.035,rot:{spine:[.1,s*.12,0],chest:[.03,s*.1,0],neck:[-.05,-s*.1,0],head:[-.03,-s*.1,0]},v:{lu:[.07,...A[0].slice(1)],ll:[.03,...A[1].slice(1)],ru:[-.07,...B[0].slice(1)],rl:[-.03,...B[1].slice(1)],ra:[-.3,-1,s*.35],rf:[-.15,-1,.35+s*.35],la:[.3,-1,-s*.35],lf:[.1,-1,.35-s*.35],w:[-.2,-.5,-1]},two:0};return{pose:fin(p),sway:.24,wind:.6,exp:{}}}
function restFrame(i,st){const p=br({...ST.sword.vic,exp:{},v:{...ST.sword.vic.v,ra:[-.36,-1,.05],rf:[-.2,-1,.28],la:[.36,-1,.05],lf:[.12,-1,.35],w:[-.18,-.62,-.8]},...(st==='staff'||st==='scythe'?{}:{})},i/4);if(st==='staff'||st==='scythe'){const q=br(ST.staff.idle,i/4);q.wface=[0,0,-1];return{pose:fin(q),sway:q.sway,wind:.2,exp:{}}}return{pose:fin(p),sway:.06,wind:.2,exp:{}}}
