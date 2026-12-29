// The great blows of the carved bosses, written pose by pose. BIG.name: s seconds long; keys [when, {bone:[x,y,z,[shift]]}, easing]. A bone that a pose leaves out keeps what it had.
// foot_r / foot_l say where a foot stands, [across, up, forward, heel up]: hip and knee follow, so a planted foot stays planted while the body moves.
// fire: how hard the furnace burns. edge: the part of the body that cuts, [bone, inner, tip], for the trail it leaves.
export const BIG={};
const E={io:u=>u*u*(3-2*u),in:u=>u*u*u,out:u=>1-(1-u)**3,lin:u=>u,back:u=>1+2.2*(u-1)**3+1.2*(u-1)**2};
// Limbs follow the body a moment late: the further from the middle, the later.
const LATE={hips:0,waist:.01,chest:.025,neck:.05,head:.06,jaw:.03,up_r:.02,fo_r:.04,ha_r:.055,up_l:.035,fo_l:.055,ha_l:.075};
const at=(K,b,t)=>{let A=null,B=null;for(const k of K){if(!(b in k[1]))continue;if(k[0]<=t)A=k;else{B=k;break}}const v=k=>{const q=k[1][b];return typeof q==='number'?[q]:[...q.slice(0,3),...(/^(foot|paw)/.test(b)?[q[3]||0]:q[3]||[0,0,0])]};if(!A)return B?v(B):null;if(!B)return v(A);const u=E[B[2]||'io']((t-A[0])/(B[0]-A[0])),x=v(A),y=v(B);return x.map((q,i)=>q+(y[i]-q)*u)};
export function bigPose(n,t){const K=BIG[n].keys,o={};for(const b of new Set(K.flatMap(k=>Object.keys(k[1]))))o[b]=at(K,b,/^(foot|paw|fire|dig)/.test(b)?t:Math.max(0,t-(LATE[b]||0)));BIG[n].add?.(t,o);return o}
const REST={hips:[0,0,0],waist:[0,0,0],chest:[0,0,0],neck:[0,0,0],head:[0,0,0],jaw:[.05,0,0],up_r:[0,0,0],fo_r:[0,0,0],ha_r:[0,0,0],up_l:[0,0,0],fo_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0],fire:0};
// The statue walks in, cuts across, cuts back, lifts everything it has, and brings it down. Then it tears the sword out of the ground again.
BIG.colossus={s:3.75,edge:['ha_r',[-1.06,1.66,1.35],[-.90,2.12,4.05]],keys:[
 [0,REST],
 [.34,{hips:[.10,-.18,0,[0,-.26,-.16]],waist:[.16,-.18,0],chest:[.12,-.16,0],neck:[-.20,.30,0],head:[-.10,.12,0],up_r:[.62,0,-.45],fo_r:[-.25,0,0],ha_r:[.10,0,0],up_l:[-.45,0,-.05],fo_l:[-.30,0,0],jaw:[.10,0,0],foot_l:[0,0,0],foot_r:[0,0,0],fire:.4},'out'],
 [.50,{foot_r:[-.05,.34,.30,.25],hips:[.06,-.10,0,[0,-.10,.10]]}],
 [.64,{foot_r:[-.05,0,.55],hips:[.16,-.06,0,[0,-.24,.26]],jaw:[.35,0,0]},'in'],
 [.80,{foot_l:[.05,.34,.40,.25],hips:[.08,-.16,0,[0,-.08,.34]],waist:[.10,-.28,0],chest:[.05,-.22,0],up_r:[-.45,0,-.95],fo_r:[-.35,0,0],ha_r:[-.75,0,0],neck:[-.12,.36,0]}],
 [.94,{foot_l:[.05,0,.80],hips:[.14,-.18,0,[0,-.26,.42]],waist:[.12,-.34,0],chest:[.06,-.28,0],neck:[-.12,.44,0],up_r:[-.80,0,-1.15],fo_r:[-.45,0,0],ha_r:[-1.15,0,0],fire:.7},'in'],
 // across
 [1.10,{hips:[.18,.16,0,[0,-.32,.52]],waist:[.20,.28,0],chest:[.12,.26,0],neck:[-.10,-.30,0],up_r:[-1.10,0,.12],fo_r:[.30,0,0],ha_r:[.42,0,0],up_l:[.35,0,.35],fo_l:[-.55,0,0],jaw:[.75,0,0],fire:1},'in'],
 [1.24,{hips:[.18,.24,0,[0,-.36,.54]],waist:[.22,.38,0],chest:[.14,.34,0],up_r:[-1.02,0,.40],neck:[-.10,-.45,0]},'out'],
 // and back, rising
 [1.38,{hips:[.14,.22,0,[0,-.38,.52]],up_r:[-.72,0,.48],fo_r:[.05,0,0],jaw:[.30,0,0]}],
 [1.54,{hips:[.02,-.12,0,[0,-.12,.50]],waist:[-.02,-.26,0],chest:[-.04,-.24,0],neck:[.0,.30,0],up_r:[-1.65,0,-.85],fo_r:[.15,0,0],ha_r:[.15,0,0],up_l:[-.40,0,.35],jaw:[.70,0,0]},'in'],
 [1.62,{up_r:[-1.85,0,-.98],waist:[-.04,-.30,0]},'out'],
 // everything it has
 [1.88,{foot_r:[-.05,0,.55],hips:[-.05,-.08,0,[0,.02,.26]],waist:[-.10,-.12,0],chest:[-.12,-.06,0],neck:[-.05,.14,0],head:[-.18,0,0],up_r:[-2.45,0,.02],fo_r:[-.15,0,0],ha_r:[-.30,0,0],up_l:[-1.95,0,.30],fo_l:[-.35,0,0],jaw:[.95,0,0],fire:1.4},'out'],
 [2.10,{hips:[-.07,-.08,0,[0,.05,.20]],waist:[-.13,-.12,0],chest:[-.15,-.04,0],up_r:[-2.62,0,.04],ha_r:[-.45,0,0],jaw:[1.0,0,0],fire:1.9},'lin'],
 [2.22,{foot_l:[.05,0,1.05],hips:[.22,.02,0,[0,-.36,.70]],waist:[.30,.06,0],chest:[.26,.04,0],neck:[-.34,0,0],head:[-.12,0,0],up_r:[-1.72,0,.06],fo_r:[.46,0,0],ha_r:[.80,0,0],up_l:[-.40,0,.45],fo_l:[-.25,0,0],jaw:[.55,0,0],fire:1.2},'in'],
 [2.30,{hips:[.27,.02,0,[0,-.46,.72]],waist:[.35,.06,0],chest:[.30,.04,0]},'out'],
 [2.52,{hips:[.24,.02,0,[0,-.41,.70]],waist:[.32,.02,0],chest:[.27,0,0],jaw:[.25,0,0],fire:.9}],
 // it leans on the blade, and turns it
 [2.70,{hips:[.28,.12,0,[0,-.48,.66]],waist:[.36,.20,0],chest:[.30,.14,0],neck:[-.36,-.25,0],ha_r:[.80,.30,0],fire:1.7}],
 [2.84,{hips:[-.02,-.16,0,[0,-.12,.46]],waist:[-.08,-.28,0],chest:[-.10,-.22,0],neck:[.05,.30,0],up_r:[-2.05,0,-.75],fo_r:[-.05,0,0],ha_r:[-.10,0,0],up_l:[.10,0,.55],fo_l:[-.30,0,0],jaw:[1.0,0,0],fire:1.6},'in'],
 [3.00,{hips:[-.04,-.18,0,[0,-.08,.40]],waist:[-.10,-.32,0],up_r:[-2.20,0,-.88],jaw:[.85,0,0]},'out'],
 [3.20,{foot_l:[0,.22,.45,.2],hips:[.06,-.12,0,[0,-.16,.14]],waist:[.08,-.16,0],chest:[.06,-.12,0],neck:[-.05,.14,0],head:[0,0,0],up_r:[-.80,0,-.40],fo_r:[-.05,0,0],ha_r:[.20,0,0],up_l:[-.25,0,.10],jaw:[.25,0,0],fire:.7}],
 [3.34,{foot_l:[0,0,0],hips:[.08,-.06,0,[0,-.20,.08]]},'in'],
 [3.48,{foot_r:[0,.16,.25,.2],up_r:[-.2,0,-.12]}],
 [3.75,REST]]};
// Everything a creature moves begins and ends where it stands when idle.
const whole=(s,K)=>{const z={};for(const k of K)for(const b in k[1])z[b]=typeof k[1][b]==='number'?0:[0,0,0];return[[0,z],...K,[s,z]]};
const S=Math.sin,PI=Math.PI,ramp=(a,b,t)=>{const u=Math.min(1,Math.max(0,(t-a)/(b-a)));return u*u*(3-2*u)},span=(a,b,c,d,t)=>ramp(a,b,t)*(1-ramp(c,d,t));
const more=(o,b,q)=>{const v=o[b]||[0,0,0,0,0,0];o[b]=v.map((x,i)=>x+(q[i]||0))};
// One step of a foot: p its place in the round (0..1), long and high how far it goes. It swings forward for the first part and is carried back for the rest.
const step=(p,long,high,air=.45)=>{p-=Math.floor(p);return p<air?[0,high*S(PI*p/air),long*(p/air-.5)]:[0,0,long*(.5-(p-air)/(1-air))]};
// The Harvester: a spider's rush, four quick cuts with either arm, then both blades shut on the whole field like shears.
BIG.harvester={s:3.4,edge:['ha_r',[-1.18,2.24,1.70],[-1.06,.85,2.15]],edge2:['ha_l',[1.18,2.24,1.70],[1.06,.85,2.15]],add(t,o){
  for(const[a,b,hz,l]of[[.26,.60,6.2,.75],[.70,1.42,4.4,.45],[2.55,3.25,5.2,-.70]]){const w=span(a,a+.06,b-.06,b,t);if(w<=0)continue;for(const[n,p]of[['fr',0],['bl',.08],['fl',.5],['br',.58]]){const q=step((t-a)*hz+p,l*w,.42*w);more(o,'foot_'+n,q)}more(o,'waist',[.03*w*S(t*hz*4*PI),0,.05*w*S(t*hz*2*PI),0,.05*w*Math.abs(S(t*hz*2*PI)),0])}},keys:whole(3.4,[
 [.26,{waist:[-.10,-.10,0,[0,-.42,-.30]],chest:[-.10,0,0],neck:[-.10,0,0],jaw:[.25,0,0],up_r:[-1.5,-.35,-.25],fo_r:[-.5,0,0],ha_r:[-.2,0,0],up_l:[-1.3,.35,.25],fo_l:[-.5,0,0],ha_l:[-.2,0,0],fire:.4,foot_fr:[0,0,0],foot_fl:[0,0,0],foot_br:[0,0,0],foot_bl:[0,0,0]},'out'],
 [.52,{waist:[.22,-.30,0,[0,-.35,.30]],chest:[.10,-.30,0],up_r:[-2.1,-.75,-.40],ha_r:[-.5,0,0]}],
 [.64,{waist:[.28,.36,0,[0,-.40,.55]],chest:[.16,.34,0],neck:[-.1,-.4,0],up_r:[-.55,.85,.15],fo_r:[.30,0,0],ha_r:[.55,0,0],up_l:[-1.6,.70,.55],fo_l:[-.6,0,0],jaw:[.5,0,0]},'in'],
 [.78,{up_l:[-2.1,.85,.50],ha_l:[-.5,0,0]}],
 [.88,{waist:[.28,-.36,0,[0,-.40,.55]],chest:[.16,-.36,0],neck:[-.1,.4,0],up_l:[-.55,-.85,-.15],fo_l:[.30,0,0],ha_l:[.55,0,0],up_r:[-.30,-.75,-.35],fo_r:[.1,0,0],ha_r:[.2,0,0]},'in'],
 [1.00,{waist:[.30,-.40,0,[0,-.55,.60]],up_r:[.10,-1.0,-.35]}],
 [1.10,{waist:[.02,.38,0,[0,-.05,.55]],chest:[-.05,.36,0],neck:[0,-.35,0],up_r:[-2.2,.65,.0],fo_r:[-.2,0,0],ha_r:[.1,0,0],up_l:[.05,.95,.35],fo_l:[.1,0,0],ha_l:[.1,0,0],jaw:[.7,0,0]},'in'],
 [1.20,{up_r:[-2.4,.55,-.1]}],
 [1.32,{waist:[-.02,-.36,0,[0,.0,.55]],chest:[-.08,-.34,0],neck:[0,.35,0],up_l:[-2.2,-.65,0],fo_l:[-.2,0,0],up_r:[-1.9,-.3,-.4]},'in'],
 [1.62,{waist:[-.36,0,0,[0,.42,.05]],chest:[-.24,0,0],neck:[-.05,0,0],head:[-.15,0,0],jaw:[.85,0,0],up_r:[-1.70,-.25,-.75],fo_r:[-.25,0,0],ha_r:[-.25,0,0],up_l:[-1.65,.75,.75],fo_l:[-.25,0,0],ha_l:[-.35,0,0],foot_fr:[-.25,1.7,.75],foot_fl:[.25,1.4,.85],fire:1.5},'out'],
 [1.80,{waist:[-.40,0,0,[0,.46,.0]],up_r:[-1.85,-.35,-.85],up_l:[-1.75,.90,.80],foot_fr:[-.25,1.95,.85],foot_fl:[.25,1.6,.95],fire:1.9},'lin'],
 [1.93,{waist:[.40,0,0,[0,-.55,.75]],chest:[.30,0,0],neck:[-.30,0,0],head:[-.1,0,0],up_r:[-.85,1.0,.25],fo_r:[.20,0,0],ha_r:[.35,0,0],up_l:[-.95,-1.0,-.25],fo_l:[.20,0,0],ha_l:[.35,0,0],foot_fr:[0,0,.70],foot_fl:[0,0,.70],jaw:[.3,0,0],fire:1.0},'in'],
 [2.06,{waist:[.44,.10,0,[0,-.62,.78]]}],[2.16,{waist:[.44,-.10,0,[0,-.62,.78]]}],
 [2.30,{waist:[-.16,0,0,[0,-.05,.45]],chest:[-.16,0,0],neck:[0,0,0],head:[-.2,0,0],jaw:[.95,0,0],up_r:[-.75,-1.15,-.65],fo_r:[-.05,0,0],ha_r:[0,0,0],up_l:[-.75,1.15,.65],fo_l:[-.05,0,0],ha_l:[0,0,0],fire:1.6},'in'],
 [2.50,{up_r:[-.65,-1.25,-.70],up_l:[-.65,1.25,.70],foot_fr:[0,0,.35],foot_fl:[0,0,.35],waist:[-.18,0,0,[0,-.1,.35]]},'out'],
 [2.80,{waist:[.06,0,0,[0,-.25,.10]],chest:[0,0,0],jaw:[.3,0,0],up_r:[-.35,-.1,-.1],up_l:[-.35,.1,.1],foot_fr:[0,0,0],foot_fl:[0,0,0],fire:.4}]])};
// The Harbour-Eater never walks: it goes down through the floor, only its masts still showing, comes up mouth first beneath them, and spits them out again.
BIG.swallower={s:4.1,edge:['head',[0,1.0,1.0],[0,1.0,2.0]],add(t,o){const g=span(2.14,2.2,2.42,2.5,t);if(g>0)more(o,'root',[0,0,.06*g*S(t*52),.05*g*S(t*47),0,0])},keys:whole(4.1,[
 [.42,{dig:0,root:[-.12,0,0,[0,.05,-.45]],chest:[-.10,0,0],head:[-.34,0,0],jaw:[.40,0,0],lure:[-.5,0,0],up_r:[-1.3,0,-.7],fo_r:[-.3,0,0],up_l:[-1.3,0,.7],fo_l:[-.3,0,0],ta0:[.06,0,0],ta1:[.35,0,0],fire:.8},'out'],
 [.44,{dig:1}],
 [.62,{root:[.10,0,0,[0,1.15,.35]],chest:[.05,0,0],head:[-.10,0,0],jaw:[-.02,0,0],ta0:[-.07,0,0],ta1:[-.3,0,0],up_r:[-.4,0,-.8],up_l:[-.4,0,.8]},'out'],
 [.92,{root:[1.05,0,0,[0,-1.7,.55]],head:[.10,0,0],jaw:[-.05,0,0],lure:[.5,0,0],ta0:[-.08,.05,0],ta1:[-.5,.4,0],up_r:[.7,0,-.3],up_l:[.7,0,.3],fire:.2},'in'],
 [1.08,{root:[.85,0,0,[0,-4.6,.4]]},'lin'],
 [1.10,{root:[0,0,0,[0,-4.9,0]],head:[0,0,0],lure:[0,0,0]},'lin'],
 [1.26,{root:[-.06,0,0,[0,-2.75,0]]},'out'],
 [1.56,{root:[.02,0,0,[0,-2.70,0]]}],
 [1.72,{root:[.10,0,0,[0,-4.9,0]],jaw:[0,0,0],up_r:[0,0,0],up_l:[0,0,0]},'in'],
 [1.74,{root:[-1.30,0,0,[0,-4.9,.2]],chest:[0,0,0],head:[-.38,0,0],jaw:[.62,0,0],ta0:[.05,0,0],ta1:[.2,0,0],up_r:[-.5,0,-1.0],up_l:[-.5,0,1.0]},'lin'],
 [1.98,{root:[-1.34,0,0,[0,1.55,.5]],fire:1.8},'out'],
 [2.06,{root:[-1.36,0,0,[0,1.85,.5]]}],
 [2.14,{head:[.20,0,0],jaw:[-.40,0,0],root:[-1.34,0,0,[0,1.70,.5]],fire:.6},'in'],
 [2.46,{root:[-1.38,0,0,[0,1.45,.5]],up_r:[-.9,0,-.5],up_l:[-.9,0,.5]}],
 [2.86,{head:[.18,0,0],jaw:[-.36,0,0],root:[-.55,0,0,[0,1.35,.1]],chest:[-.05,0,0],up_r:[-1.2,0,-.9],up_l:[-1.2,0,.9],ta0:[.08,0,0],ta1:[.4,0,0]},'in'],
 [3.00,{root:[.05,0,0,[0,-.10,0]],chest:[.08,0,0],head:[.05,0,0],jaw:[-.25,0,0],up_r:[.1,0,-.3],up_l:[.1,0,.3],ta0:[0,0,0],ta1:[-.25,0,0],lure:[.4,0,0],dig:0,fire:1},'in'],
 [3.12,{head:[-.36,0,0],jaw:[.60,0,0],root:[-.08,0,0,[0,.08,-.10]],lure:[-.3,0,0],fire:1.9},'out'],
 [3.42,{head:[-.30,0,0],jaw:[.55,0,0],root:[-.02,0,0,[0,.0,.25]],fire:1.5}],
 [3.70,{head:[.08,0,0],jaw:[-.02,0,0],lure:[.15,0,0],fire:.3}]])};
// The Forged Dragon takes to the air, rakes the field with one long breath from one end to the other, and lands on what is left burning.
BIG.forgedragon={s:4.2,edge:['head',[0,3.62,1.55],[0,3.62,2.15]],add(t,o){const g=span(.48,.62,2.62,2.78,t);if(g>0){const f=S((t-.62)*2*PI*1.75),h=S((t-.62)*2*PI*1.75-.8);for(const[a,e]of[['r',-1],['l',1]]){more(o,'wi_'+a,[0,e*.12*f*g,-e*(.62*f+.05)*g]);more(o,'wf_'+a,[0,0,-e*.45*h*g])}more(o,'waist',[0,0,0,0,-.10*f*g,0]);for(let i=0;i<4;i++)more(o,'ta'+i,[.10*g*S(t*7-i*.8),.16*g*S(t*5-i*.9),0]);for(const a of['r','l'])more(o,'foot_'+a,[0,.07*g*S(t*8+(a==='r'?1:0)),.06*g*h])}},keys:whole(4.2,[
 [.38,{waist:[.06,0,0,[0,-.50,-.15]],chest:[.10,0,0],neck:[.15,0,0],neck2:[-.1,0,0],head:[-.05,0,0],jaw:[.1,0,0],wi_r:[0,.2,-.75],wi_l:[0,-.2,.75],wf_r:[0,0,-.3],wf_l:[0,0,.3],up_r:[.3,0,-.1],fo_r:[-.7,0,0],ha_r:[.4,0,0],up_l:[.3,0,.1],fo_l:[-.7,0,0],ha_l:[.4,0,0],foot_r:[0,0,0],foot_l:[0,0,0],fire:.3},'out'],
 [.56,{waist:[-.50,0,0,[0,.45,.10]],chest:[-.15,0,0],neck:[-.05,0,0],wi_r:[0,-.1,.55],wi_l:[0,.1,-.55],wf_r:[0,0,.25],wf_l:[0,0,-.25],up_r:[-.2,0,0],fo_r:[-.2,0,0],up_l:[-.2,0,0],fo_l:[-.2,0,0],foot_r:[0,.05,0,.5],foot_l:[0,.05,0,.5]},'in'],
 [.85,{waist:[-.30,0,0,[0,.35,0]],chest:[-.05,0,0],neck:[.10,0,0],wi_r:[0,0,0],wi_l:[0,0,0],wf_r:[0,0,0],wf_l:[0,0,0],up_r:[.55,0,-.1],fo_r:[-1.0,0,0],ha_r:[.7,0,0],up_l:[.45,0,.1],fo_l:[-.9,0,0],ha_l:[.7,0,0],foot_r:[0,.70,-.85,1.1],foot_l:[0,.55,-1.0,1.1]}],
 [1.25,{waist:[-.40,0,0,[0,.40,-.10]],chest:[-.20,0,0],neck:[-.50,-.15,0],neck2:[-.30,0,0],head:[.45,0,0],jaw:[0,0,0],fire:1.6},'out'],
 [1.38,{neck:[-.55,-.2,0],fire:2.0},'lin'],
 [1.50,{waist:[-.10,-.10,0,[0,.35,.15]],chest:[.10,-.05,0],neck:[.35,-.25,0],neck2:[.40,-.1,0],head:[.0,0,0],jaw:[.50,0,0]},'in'],
 [2.40,{waist:[-.22,.12,0,[0,.40,.0]],chest:[0,.08,0],neck:[.12,.20,0],neck2:[.05,.1,0],head:[-.12,0,0],jaw:[.55,0,0],fire:1.6},'lin'],
 [2.62,{waist:[-.45,0,0,[0,.55,-.10]],chest:[-.15,0,0],neck:[-.25,0,0],neck2:[-.1,0,0],head:[.1,0,0],jaw:[.1,0,0],up_r:[-1.2,0,-.2],fo_r:[-.1,0,0],ha_r:[-.2,0,0],up_l:[-1.1,0,.2],fo_l:[-.1,0,0],ha_l:[-.2,0,0],wi_r:[0,.2,-.6],wi_l:[0,-.2,.6]},'out'],
 [2.82,{waist:[.14,0,0,[0,-.55,.30]],chest:[.16,0,0],neck:[.35,0,0],neck2:[-.1,0,0],head:[-.35,0,0],up_r:[-.35,0,-.1],fo_r:[-.2,0,0],ha_r:[.4,0,0],up_l:[-.35,0,.1],fo_l:[-.2,0,0],ha_l:[.4,0,0],foot_r:[0,0,0],foot_l:[0,0,0],wi_r:[0,-.2,.25],wi_l:[0,.2,-.25],jaw:[.2,0,0],fire:1.0},'in'],
 [3.02,{waist:[.10,0,0,[0,-.40,.25]]}],
 [3.20,{waist:[-.14,0,0,[0,.05,-.05]],chest:[-.12,0,0],neck:[-.25,0,0],neck2:[-.05,0,0],head:[-.1,0,0],jaw:[.70,0,0],up_r:[0,0,0],fo_r:[0,0,0],ha_r:[0,0,0],up_l:[0,0,0],fo_l:[0,0,0],ha_l:[0,0,0],wi_r:[0,.25,-.55],wi_l:[0,-.25,.55],wf_r:[0,0,-.3],wf_l:[0,0,.3],fire:1.8},'out'],
 [3.62,{neck:[-.20,.15,0],jaw:[.65,0,0],wi_r:[0,.25,-.50],wi_l:[0,-.25,.50],fire:1.3}]])};
// The Hollow Hart rears, runs through them and out of sight, and comes back the other way with its head down. One hoof on the ground, afterwards, and it is over.
BIG.guardian={s:4.3,edge:['head',[-.75,4.2,1.0],[-.95,5.1,1.2]],edge2:['head',[.75,4.2,1.0],[.95,5.1,1.2]],add(t,o){const g=span(.70,.80,2.40,2.62,t);if(g>0){const hz=2.75,p=(t-.72)*hz,c=2*PI*p;more(o,'waist',[-.20*g*S(c),0,0,0,.20*g*(.5+.5*S(c-.9)),0]);more(o,'chest',[.10*g*S(c-.5),0,0]);more(o,'neck',[.20*g*S(c-.6),0,0]);more(o,'ta0',[.35*g+.2*g*S(c),0,0]);more(o,'ta1',[.2*g*S(c-.9),0,0]);
  for(const[n,q]of[['foot_l',.52],['foot_r',.42],['paw_l',.06],['paw_r',-.06]]){const w=step(p+q,2.5,.70,.52);more(o,n,[0,w[1]*g,w[2]*g,w[1]*g*(n[0]==='f'?1.1:1.0)])}}
  const w=span(.22,.32,.50,.60,t);if(w>0)for(const[n,q]of[['paw_r',0],['paw_l',.5]])more(o,n,[0,.22*w*S(2*PI*(t*3.4+q)),.25*w*S(2*PI*(t*3.4+q)+1.4)])},keys:whole(4.3,[
 [.12,{waist:[.05,0,0,[0,-.18,-.10]],chest:[.08,0,0],neck:[.20,0,0],head:[.1,0,0],jaw:[0,0,0],paw_r:[0,0,0],paw_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0],root:[0,0,0],fire:.4}],
 [.40,{waist:[-.86,0,0,[0,.10,-.05]],chest:[-.12,0,0],neck:[.35,0,0],head:[.15,0,0],jaw:[.55,0,0],paw_r:[0,1.75,-.25,1.1],paw_l:[0,1.55,-.10,1.0],foot_r:[0,0,.12],foot_l:[0,0,-.05],ta0:[-.4,0,0],fire:1.4},'out'],
 [.54,{waist:[-.90,0,0,[0,.12,-.05]],jaw:[.65,0,0]}],
 [.74,{waist:[.06,0,0,[0,-.10,.30]],chest:[.08,0,0],neck:[.35,0,0],head:[.05,0,0],jaw:[.3,0,0],paw_r:[0,0,.2],paw_l:[0,0,.3],foot_r:[0,0,-.2],foot_l:[0,0,-.1],ta0:[0,0,0],fire:1.0},'in'],
 [1.00,{waist:[.05,0,0,[0,-.12,.05]],neck:[.45,0,0],paw_r:[0,0,0],paw_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0]}],
 [1.58,{root:[0,0,0]},'lin'],[1.60,{root:[0,1.676,0],neck:[.45,0,0]},'lin'],
 [1.72,{waist:[.12,0,0,[0,-.05,.1]],neck:[.95,0,0],head:[.10,0,0]}],
 [2.10,{neck:[.75,.25,.15],fire:1.4}],[2.24,{neck:[.35,-.1,-.1],head:[-.1,0,0]},'in'],
 [2.62,{waist:[-.20,0,0,[0,-.42,-.35]],chest:[-.05,0,0],neck:[-.15,0,0],head:[0,0,0],paw_r:[0,0,.45,-.2],paw_l:[0,0,.30,-.2],foot_r:[0,0,.40],foot_l:[0,0,.30],root:[0,1.676,0],fire:.8},'out'],
 [2.95,{root:[0,.55,0],waist:[-.05,-.15,0,[0,0,0]],neck:[-.10,-.35,0],paw_r:[0,.35,.10,.3],paw_l:[0,0,0],foot_r:[0,.2,0,.2],foot_l:[0,0,0]}],
 [3.14,{root:[0,0,0],waist:[-.12,0,0,[0,0,-.05]],chest:[-.05,0,0],neck:[-.25,0,0],head:[-.05,0,0],jaw:[.05,0,0],paw_r:[0,.95,.25,.9],foot_r:[0,0,0],fire:.3}],
 [3.34,{waist:[-.14,0,0,[0,.02,-.08]],paw_r:[0,1.05,.30,1.0],neck:[-.28,0,0]}],
 [3.42,{waist:[.10,0,0,[0,-.16,.12]],chest:[.08,0,0],neck:[.35,0,0],head:[-.2,0,0],jaw:[.75,0,0],paw_r:[0,0,.25],fire:1.9},'in'],
 [3.85,{waist:[.06,0,0,[0,-.10,.08]],neck:[.05,0,0],jaw:[.5,0,0],paw_r:[0,0,.2],fire:1.0}]])};
