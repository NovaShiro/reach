// The great blows of the carved bosses, written pose by pose. BIG.name: s seconds long; keys [when, {bone:[x,y,z,[shift]]}, easing]. A bone that a pose leaves out keeps what it had.
// foot_r / foot_l say where a foot stands, [across, up, forward, heel up]: hip and knee follow, so a planted foot stays planted while the body moves.
// fire: how hard the furnace burns. edge: the part of the body that cuts, [bone, inner, tip], for the trail it leaves.
export const BIG={};
const E={io:u=>u*u*(3-2*u),in:u=>u*u*u,out:u=>1-(1-u)**3,lin:u=>u,back:u=>1+2.2*(u-1)**3+1.2*(u-1)**2};
// Limbs follow the body a moment late: the further from the middle, the later.
const LATE={hips:0,waist:.01,chest:.025,neck:.05,head:.06,jaw:.03,up_r:.02,fo_r:.04,ha_r:.055,up_l:.035,fo_l:.055,ha_l:.075,neck2:.055,wf_r:.05,wf_l:.05,ta0:.03,ta1:.07,ta2:.11,ta3:.15};
const at=(K,b,t)=>{let A=null,B=null;for(const k of K){if(!(b in k[1]))continue;if(k[0]<=t)A=k;else{B=k;break}}const v=k=>{const q=k[1][b];return typeof q==='number'?[q]:[...q.slice(0,3),...(/^(foot|paw|bah)/.test(b)?[q[3]||0,q[4]||0,q[5]||0]:q[3]||[0,0,0])]};if(!A)return B?v(B):null;if(!B)return v(A);const u=E[B[2]||'io']((t-A[0])/(B[0]-A[0])),x=v(A),y=v(B);return x.map((q,i)=>q+(y[i]-q)*u)};
export function bigPose(n,t){const K=BIG[n].keys,o={};for(const b of new Set(K.flatMap(k=>Object.keys(k[1]))))o[b]=at(K,b,/^(foot|paw|bah|fire|dig|iron|rock)/.test(b)?t:Math.max(0,t-(LATE[b]||0)));BIG[n].add?.(t,o);return o}
const REST={hips:[0,0,0],waist:[0,0,0],chest:[0,0,0],neck:[0,0,0],head:[0,0,0],jaw:[.05,0,0],up_r:[0,0,0],fo_r:[0,0,0],ha_r:[0,0,0],up_l:[0,0,0],fo_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0],fire:0};
// The statue walks in, cuts across, cuts back, lifts everything it has, and brings it down. Then it tears the sword out of the ground again.
BIG.colossus={s:3.75,edge:['ha_r',[-1.06,1.66,1.35],[-.90,2.12,4.05]],keys:[
 [0,REST],
 [.34,{hips:[.10,-.18,0,[0,-.26,-.16]],waist:[.16,-.18,0],chest:[.12,-.16,0],neck:[-.20,.30,0],head:[-.10,.12,0],up_r:[.62,0,-.45],fo_r:[-.25,0,0],ha_r:[.10,0,0],up_l:[-.45,0,-.05],fo_l:[-.30,0,0],jaw:[.10,0,0],foot_l:[0,0,0],foot_r:[0,0,0],fire:.4},'out'],
 [.50,{foot_r:[-.05,.34,.30,.25],hips:[.06,-.10,0,[0,-.10,.10]]}],
 [.64,{foot_r:[-.05,0,.55],hips:[.16,-.06,0,[0,-.24,.26]],jaw:[.35,0,0]},'in'],
 [.80,{foot_l:[.05,.34,.40,.25],hips:[.08,-.16,0,[0,-.08,.34]],waist:[.10,-.28,0],chest:[.05,-.22,0],up_r:[-.45,0,-.95],fo_r:[-.35,0,0],ha_r:[-.75,0,0],neck:[-.12,.36,0]}],
 [.94,{foot_l:[.05,0,.80],hips:[.14,-.18,0,[0,-.26,.42]],waist:[.12,-.34,0],chest:[.06,-.28,0],neck:[-.12,.44,0],up_r:[-.80,0,-1.15],fo_r:[-.45,0,0],ha_r:[-1.15,0,0],fire:.7},'lin'],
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
// The Forged Dragon does one thing, and takes its time over it. A spark lights on its nose; it breathes the fire of the whole hall into it, four long pulls
// with its whole body behind them; it reaches up as it shrinks and shuts its jaws round it, tucks its head between its legs; and lets it go, and then gives it the rest.
const wings=(o,f,h,g)=>{for(const[a,e]of[['r',-1],['l',1]]){more(o,'wi_'+a,[0,e*.14*f*g,-e*(.66*f+.04)*g]);more(o,'wf_'+a,[0,0,-e*.52*h*g])}};
const wi=(y,z,w=0)=>({wi_r:[0,y,-z],wi_l:[0,-y,z],wf_r:[0,0,-w],wf_l:[0,0,w]}); // both wings alike: y forward, z up, w the hand
BIG.forgedragon={s:7.8,fine:284,slow:27,edge:['head',[0,3.62,1.55],[0,3.62,2.15]],edge2:['ha_l',[.92,.62,.45],[.92,.10,1.05]],edge3:['chest',[0,2.0,.75],[0,2.72,.80]],add(t,o){
  const both=(n,q)=>{for(const[a,e]of[['r',-1],['l',1]])more(o,n+a,[q[0],e*q[1],e*q[2]])};
  // one long breath: the breast fills slowly, the wings open with it, and nothing goes back until he stretches up
  const pull=.85*ramp(.70,2.95,t)*(1-ramp(3.10,3.50,t)),fan=.75*ramp(.85,3.00,t)*(1-ramp(3.10,3.55,t));
  more(o,'waist',[-.05*pull,0,0,0,.03*pull,-.10*pull]);more(o,'chest',[-.13*pull,0,0]);more(o,'neck',[-.22*pull,.05*S(t*1.7)*Math.min(1,fan+pull)*.6,0]);more(o,'neck2',[-.12*pull,0,0]);more(o,'head',[.44*pull,0,.05*S(t*1.7+1)*Math.min(1,pull+fan)*.6]);
  both('wi_',[0,-.62*fan,-.34*fan]);both('wf_',[0,-.20*fan,.42*fan]);
  for(const a of['r','l'])for(let i=0;i<5;i++)more(o,'f'+i+'_'+a,[.22*pull,0,0]);
  // the tail winds up with every pull and lashes when it lets go
  const w=span(.05,.4,7.2,7.7,t),hard=1+.9*span(5.0,5.2,6.6,7.0,t)+.4*pull;for(let i=0;i<4;i++)more(o,'ta'+i,[(.07*S(t*2.5-i*.9)+.08*pull)*w,(.13+.05*i)*w*hard*S(t*4.2-i*.85),0]);
  // the pull shakes it, what it holds in its mouth shakes it harder, the beam hardest of all
  const tr=.35*span(1.8,2.9,3.1,3.25,t)+.75*span(4.10,4.80,4.94,5.02,t)+span(5.08,5.16,6.60,6.90,t);
  if(tr>0){const q=S(t*61),u=S(t*47+1);more(o,'waist',[0,0,.008*tr*u,0,.012*tr*q,0]);more(o,'chest',[.018*tr*q,.014*tr*u,0]);more(o,'neck2',[.020*tr*u,.016*tr*q,0]);more(o,'head',[.018*tr*q,.018*tr*u,0]);more(o,'jaw',[.05*tr*u,0,0]);both('wf_',[0,.05*tr*q,.10*tr*u])}
  // spent, it heaves for breath
  const br=span(6.95,7.1,7.3,7.75,t)*S((t-6.95)*2*PI*1.7);more(o,'chest',[-.05*br,0,0]);more(o,'neck',[.07*br,0,0]);more(o,'waist',[0,0,0,0,.05*br,0]);
  o.jaw[0]=Math.max(-.03,Math.min(.98,o.jaw[0]))-.04-.42*Math.min(1.9,o.fire[0]); // a key says how far the jaws stand open, whatever the fire does: 0 shut, .52 wide, .98 as far as they go
  o.swell=[0,0,.12*pull];
 },keys:whole(7.8,[
 // it goes still and lowers its nose: something has caught light there
 [.45,{waist:[.0,0,0,[0,-.03,-.01]],chest:[.0,0,0],neck:[.04,0,0],neck2:[.01,0,0],head:[-.01,0,0],jaw:[.06,0,0],paw_r:[-.10,0,.20],paw_l:[.12,0,.06],foot_r:[-.06,0,-.05],foot_l:[.06,0,-.12],...wi(.05,.20,.05),fire:.6}],
 // the jaws open, and it breathes in; as the ball grows and drifts away from it, it leans back
 [.90,{waist:[-.03,0,0,[0,-.05,-.04]],chest:[-.03,0,0],neck:[.02,0,0],neck2:[.0,0,0],head:[.05,0,0],jaw:[.52,0,0],...wi(-.08,.52,.2),fire:1.2}],
 [1.90,{waist:[-.10,.03,0,[0,-.08,-.14]],chest:[-.09,.02,0],neck:[-.04,-.03,0],head:[.16,-.02,0],jaw:[.56,0,0],...wi(-.12,.70,.3),fire:1.5}],
 [2.98,{waist:[-.18,0,0,[0,-.10,-.28]],chest:[-.14,0,0],neck:[-.16,0,0],head:[.30,0,0],...wi(-.15,.86,.35),fire:1.8}],
 // a last breath, right back on its haunches
 [3.14,{waist:[-.22,0,0,[0,-.11,-.34]],chest:[-.17,0,0],neck:[-.24,0,0],neck2:[-.05,0,0],head:[.34,0,0],jaw:[.52,0,0],...wi(-.18,.92,.38)},'out'],
 // and as the ball shrinks it stretches up and out to it, the wings closing round, the jaws opening on either side of it
 [3.70,{waist:[-.46,0,0,[0,.42,.72]],chest:[-.18,0,0],neck:[.16,0,0],neck2:[.10,0,0],head:[-.62,0,0],jaw:[.98,0,0],paw_l:[.12,.55,.95,-.35],...wi(.80,.50,-.10)},'io'],
 [3.82,{waist:[-.48,0,0,[0,.46,.82]],neck:[.20,0,0],head:[-.66,0,0],jaw:[.98,0,0],paw_l:[.12,.62,1.05,-.4],...wi(1.05,.42,-.25)},'out'],
 // shut
 [3.90,{waist:[-.44,0,0,[0,.42,.86]],neck:[.24,0,0],head:[-.56,0,0],jaw:[-.02,0,0],fire:.9},'in'],
 [4.02,{waist:[-.34,0,0,[0,.28,.66]],neck:[.18,0,0],head:[-.40,0,0],jaw:[-.02,0,0],paw_l:[.12,.40,.70,-.3],...wi(.5,.5,0)},'out'],
 [4.24,{waist:[-.04,0,0,[0,-.12,.16]],chest:[.04,0,0],neck:[.56,0,0],neck2:[.26,0,0],head:[-.10,0,0],paw_l:[.12,0,.10],...wi(.2,.6,.2)},'in'],
 // it tucks its head down between its forelegs, with that in its mouth
 [4.50,{waist:[.10,0,0,[0,-.06,-.26]],chest:[.24,0,0],neck:[.94,0,0],neck2:[.46,0,0],head:[.26,0,0],jaw:[.02,0,0],...wi(.10,.88,.35),fire:1.7},'io'],
 [4.86,{waist:[.12,0,0,[0,-.02,-.38]],chest:[.28,0,0],neck:[1.02,0,0],neck2:[.50,0,0],head:[.36,0,0],jaw:[.08,0,0],...wi(.05,1.0,.42)},'lin'],
 // out
 [5.05,{waist:[.18,0,0,[0,-.54,.52]],chest:[.16,0,0],neck:[.56,0,0],neck2:[.26,0,0],head:[-1.00,0,0],jaw:[.70,0,0],...wi(-.25,-.22,-.25),fire:1.9},'in'],
 [5.45,{waist:[.12,0,0,[0,-.46,.20]],neck:[.46,.04,0],neck2:[.22,0,0],head:[-.74,0,0],...wi(-.10,.42,.2)},'out'],
 // it draws itself together under the beam, and gives it the rest
 [5.92,{waist:[.0,0,0,[0,-.32,-.12]],chest:[.04,0,0],neck:[.26,0,0],neck2:[.14,0,0],head:[-.26,0,0],...wi(.05,.80,.3)}],
 [6.06,{waist:[.17,0,0,[0,-.50,.48]],chest:[.14,0,0],neck:[.46,0,0],neck2:[.24,0,0],head:[-.92,0,0],...wi(-.28,-.26,-.25)},'in'],
 [6.72,{waist:[.09,0,0,[0,-.44,.12]],chest:[.12,0,0],neck:[.42,0,0],neck2:[.20,0,0],head:[-.62,0,0],jaw:[.56,0,0],...wi(-.08,.36,.2),fire:1.6}],
 // spent
 [7.04,{waist:[.12,0,0,[0,-.46,.04]],chest:[.08,0,0],neck:[.68,.05,0],neck2:[.20,0,0],head:[-.26,0,0],jaw:[.42,0,0],...wi(0,-.22,-.25),fire:.35},'out'],
 [7.40,{waist:[.08,0,0,[0,-.30,.02]],neck:[.46,-.05,0],head:[-.26,.05,.03],jaw:[.25,0,0],paw_r:[-.18,0,.42],paw_l:[.18,0,.12]}]])};
// The Great Hart paws the ground, runs at them, heaves the whole line up on its antlers, wheels and kicks them out of the air with both hind legs.
// Then it turns, stands to its full height and calls; and when its hooves come down the dead herd answers.
BIG.guardian={s:5.5,fine:176,edge:['head',[-.86,4.62,1.08],[-.95,5.1,1.2]],edge2:['head',[.86,4.62,1.08],[.95,5.1,1.2]],add(t,o){
  // scraping the ground, twice
  for(const a of[.10,.38]){const u=(t-a)/.27;if(u>0&&u<1){const q=u<.42?[.55*S(PI*u/.42/2+0),.42*(u/.42)]:[.55*Math.max(0,1-(u-.42)/.14),.42-1.0*Math.min(1,(u-.50)/.40)*(u>.5?1:0)];const k=u>.88?(1-u)/.12:1;more(o,'paw_r',[0,q[0]*k,q[1]*k,.5*q[0]*k]);more(o,'waist',[0,0,0,0,-.05*S(PI*u),.06*S(2*PI*u)]);more(o,'neck',[.10*S(2*PI*u),0,0]);more(o,'head',[0,.10*S(4*PI*u),.08*S(4*PI*u)])}}
  // the gallop: gathered, stretched, and once in every stride clear of the ground
  const g=span(.80,.90,1.42,1.54,t);if(g>0){const hz=2.9,p=(t-.80)*hz,c=2*PI*p;more(o,'waist',[-.22*g*S(c),0,0,0,.26*g*(.5+.5*S(c-.9)),0]);more(o,'chest',[.14*g*S(c-.5),0,0]);more(o,'neck',[.24*g*S(c-.6),0,0]);more(o,'head',[-.10*g*S(c-.8),0,0]);more(o,'ta0',[.45*g+.25*g*S(c),0,0]);more(o,'ta1',[.3*g*S(c-.9),0,0]);
   for(const[n,q]of[['foot_l',.52],['foot_r',.42],['paw_l',.06],['paw_r',-.06]]){const w=step(p+q,2.7,.80,.52);more(o,n,[0,w[1]*g,w[2]*g,w[1]*g*(n[0]==='f'?1.1:1.0)])}}
  // short steps: turning on the spot, twice, and walking home backwards
  for(const[a,b,hz,l,h]of[[1.96,2.24,3.6,.25,.34],[2.72,3.06,3.4,.25,.34],[4.42,5.36,2.1,-.55,.30]]){const w=span(a,a+.06,b-.08,b,t);if(w>0)for(const[n,q]of[['paw_r',0],['foot_l',.06],['paw_l',.5],['foot_r',.56]]){const e=step((t-a)*hz+q,l,h);more(o,n,[0,e[1]*w,e[2]*w,e[1]*w*.8]);}if(w>0)more(o,'waist',[0,0,.03*w*S((t-a)*hz*2*PI),0,.05*w*Math.abs(S((t-a)*hz*2*PI)),0])}
  // hooves beat the air
  const r=span(3.20,3.28,3.44,3.52,t);if(r>0)for(const[n,q]of[['paw_r',0],['paw_l',.5]])more(o,n,[0,.30*r*S(2*PI*((t-3.2)*3.6+q)),.34*r*S(2*PI*((t-3.2)*3.6+q)+1.4)]);
  // while the herd goes by it tosses its head to them
  const n=span(3.72,3.82,4.30,4.42,t);if(n>0){const c=(t-3.72)*2*PI*2.6;more(o,'neck',[.17*n*S(c),.05*n*S(c*.5),0]);more(o,'head',[-.12*n*S(c-.6),0,.06*n*S(c*.5)]);more(o,'waist',[.03*n*S(c-.4),0,0,0,.05*n*S(c),0]);more(o,'ta0',[.2*n*S(c),.2*n*S(c*.5),0])}
 },keys:whole(5.5,[
 [.14,{waist:[.04,0,0,[0,-.10,-.10]],chest:[.06,0,0],neck:[.45,.10,0],head:[.10,0,0],jaw:[.15,0,0],paw_r:[0,0,0],paw_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0],root:[0,0,0],fire:.5}],
 [.40,{neck:[.62,-.10,0],jaw:[.35,0,0],fire:.7}],
 [.64,{neck:[.40,0,0],jaw:[.1,0,0]}],
 // it sinks back on its haunches and goes
 [.76,{waist:[-.12,0,0,[0,-.42,-.42]],chest:[-.04,0,0],neck:[.02,0,0],head:[.18,0,0],paw_r:[0,0,-.10],paw_l:[0,0,.05],foot_r:[0,0,.25],foot_l:[0,0,.12],fire:.9},'out'],
 [.90,{waist:[.06,0,0,[0,-.10,.18]],chest:[.06,0,0],neck:[.42,0,0],head:[.10,0,0],jaw:[.35,0,0],paw_r:[0,0,0],paw_l:[0,0,0],foot_r:[0,0,0],foot_l:[0,0,0],fire:1.1},'in'],
 [1.40,{waist:[.08,0,0,[0,-.12,.18]],neck:[.62,0,0],head:[.12,0,0]}],
 // forelegs planted, head under them
 [1.56,{waist:[.18,0,0,[0,-.48,.15]],chest:[.24,0,0],neck:[1.10,0,0],head:[.28,0,0],jaw:[.05,0,0],paw_r:[0,0,.75,-.2],paw_l:[0,0,.60,-.2],foot_r:[0,0,.40],foot_l:[0,0,.25]},'in'],
 [1.62,{neck:[1.18,.05,0]}],
 // up
 [1.76,{waist:[-.46,0,0,[0,.22,.35]],chest:[-.32,0,0],neck:[-.55,0,0],head:[-.38,0,0],jaw:[.75,0,0],paw_r:[0,.95,.60,.9],paw_l:[0,.70,.65,.8],foot_r:[0,0,.35],foot_l:[0,0,.10],ta0:[-.35,0,0],fire:1.6},'in'],
 [1.86,{root:[0,0,0],waist:[-.52,0,0,[0,.26,.35]],neck:[-.62,-.12,.10],paw_r:[0,1.10,.45,1.0]},'out'],
 // it wheels
 [2.00,{waist:[-.10,0,0,[0,0,.05]],chest:[-.05,.10,0],neck:[.10,.40,0],head:[0,.15,0],jaw:[.3,0,0],paw_r:[0,.1,.1,.2],paw_l:[0,.1,.1,.2],foot_r:[0,0,0],foot_l:[0,0,0],root:[0,.55,0],ta0:[0,.3,0]}],
 [2.20,{root:[0,1.78,0],waist:[.10,0,0,[0,-.25,.10]],chest:[.05,-.05,0],neck:[.45,-.15,0],head:[.1,0,0],paw_r:[0,0,.10],paw_l:[0,0,.05],foot_r:[0,0,.35],foot_l:[0,0,.35],ta0:[0,0,0]}],
 // both hind legs
 [2.33,{waist:[.52,0,0,[0,.10,.15]],chest:[-.10,0,0],neck:[.50,0,0],head:[.2,0,0],foot_r:[0,1.15,.55,.6],foot_l:[0,1.05,.55,.6],ta0:[-.5,0,0]},'out'],
 [2.43,{waist:[.78,0,0,[0,.42,.05]],chest:[-.20,0,0],neck:[.75,0,0],foot_r:[0,1.75,-1.55,1.5],foot_l:[0,1.60,-1.60,1.5],jaw:[.7,0,0],paw_r:[0,0,0],paw_l:[0,0,0],fire:1.5},'in'],
 [2.53,{waist:[.74,0,0,[0,.38,.05]],foot_r:[0,1.65,-1.45,1.4],foot_l:[0,1.50,-1.50,1.4]}],
 [2.72,{waist:[.04,0,0,[0,-.28,-.05]],chest:[.05,0,0],neck:[.20,-.10,0],head:[0,0,0],jaw:[.2,0,0],foot_r:[0,0,.10],foot_l:[0,0,0],root:[0,1.70,0],ta0:[.1,0,0],fire:.9},'in'],
 // and turns to face them
 [3.02,{root:[0,0,0],waist:[-.10,0,0,[0,-.36,-.30]],chest:[-.05,0,0],neck:[.15,0,0],paw_r:[0,0,-.1],paw_l:[0,0,0],foot_r:[0,0,.35],foot_l:[0,0,.15]}],
 // its full height, and the call
 [3.26,{waist:[-.92,0,0,[0,.18,-.05]],chest:[-.14,0,0],neck:[.10,0,0],head:[-.20,0,0],jaw:[.85,0,0],paw_r:[0,1.80,-.20,1.1],paw_l:[0,1.62,-.05,1.0],foot_r:[0,0,.30],foot_l:[0,0,.05],ta0:[-.45,0,0],fire:1.6},'out'],
 [3.46,{waist:[-.98,0,0,[0,.22,-.05]],neck:[.0,.05,0],head:[-.28,0,0],jaw:[1.0,0,0],fire:2.0}],
 // down
 [3.60,{waist:[.14,0,0,[0,-.46,.30]],chest:[.16,0,0],neck:[.55,0,0],head:[-.12,0,0],jaw:[.4,0,0],paw_r:[0,0,.35],paw_l:[0,0,.45],foot_r:[0,0,.10],foot_l:[0,0,-.05],ta0:[.1,0,0],fire:1.9},'in'],
 [3.70,{waist:[.16,0,0,[0,-.54,.32]],neck:[.62,0,0]},'out'],
 [3.86,{waist:[.08,0,0,[0,-.24,.20]],chest:[.06,0,0],neck:[.22,0,0],jaw:[.6,0,0]}],
 [4.36,{waist:[.04,0,0,[0,-.14,.10]],neck:[.15,0,0],paw_r:[0,0,.2],paw_l:[0,0,.25],foot_r:[0,0,0],foot_l:[0,0,0],jaw:[.4,0,0],fire:1.2}],
 [4.60,{waist:[0,0,0,[0,-.05,0]],chest:[0,0,0],neck:[.10,0,0],head:[0,0,0],jaw:[.1,0,0],paw_r:[0,0,0],paw_l:[0,0,0],fire:.6}],
 [5.20,{neck:[.05,0,0],fire:.2}]])};
// When each frame is drawn: often where the body is fast, seldom where it rests. BIG.name.fine: how many frames in all.
const ARM={waist:2.6,root:2.6,hips:2.6,chest:2.0,neck:1.4,neck2:1.0,head:.7,wi_r:2.2,wi_l:2.2,wf_r:1.2,wf_l:1.2,up_r:1.2,up_l:1.2,fo_r:.8,fo_l:.8,ta0:1.0,ta1:.7};
// Both hands, and both fore feet, mirrored: [out, up, forward].
const pw=q=>({paw_r:[-q[0],q[1],q[2]],paw_l:[q[0],q[1],q[2]]}),ft=q=>({foot_0r:[-q[0],q[1],q[2]],foot_0l:[q[0],q[1],q[2]]});
// The Great Devourer: it opens its jaws and swallows: light, stars and all, down its throat in one long pull, until its belly is full. It shuts its mouth, gulps, and holds it for a moment.
// Then the mouth in its breast bursts open, and everything comes out again.
const hands=(r,l)=>({paw_r:r,paw_l:l});
BIG.devourer={s:7.9,fine:250,slow:27,edge:['chest',[0,2.05,.62],[0,3.05,.62]],edge2:['head',[0,3.10,1.12],[0,2.94,1.95]],add(t,o){
  const w=span(.1,.6,7.2,7.8,t),inh=span(.95,1.35,3.20,3.34,t),out=span(4.12,4.18,4.85,5.05,t);
  for(let i=0;i<4;i++)more(o,'ta'+i,[.06*w*S(t*2.4-i*.9)*(1+out),(.12+.05*i)*w*(1+out)*S(t*2.2-i*.85),0]);
  // what it swallows goes down its neck, mouthful after mouthful, and the last one is the largest
  let g=0;for(const[a,k]of[[1.30,.5],[1.68,.6],[2.04,.7],[2.38,.8],[2.70,.9],[3.00,1],[3.40,1.7]])g+=k*span(a,a+.12,a+.14,a+.32,t);
  const full=ramp(1.3,3.7,t)*(1-ramp(4.14,4.95,t)),beat=span(3.70,3.76,3.78,3.90,t)*.7+span(3.92,3.98,4.0,4.12,t);
  o.swell=[0,.26*g,.30*full+.10*beat];
  o.fire[0]+=.9*full+.9*beat;// its belly shines between the plates
  more(o,'head',[.02*inh*S(t*1.9),.05*inh*S(t*1.5),.03*inh*S(t*1.3)]);more(o,'neck',[0,.04*inh*S(t*1.5+.5),0]);
  const tr=.16*inh+.8*span(3.75,4.0,4.04,4.12,t)+1.1*out;if(tr>0){const q=S(t*61),u=S(t*47+1);more(o,'waist',[0,0,.008*tr*u,0,.010*tr*q,0]);more(o,'chest',[.016*tr*q,.012*tr*u,0]);more(o,'neck',[.018*tr*u,.014*tr*q,0]);more(o,'head',[.016*tr*q,.016*tr*u,0]);more(o,'jaw',[.05*tr*u,0,0])}
 },keys:whole(7.9,[
 [.30,{waist:[.0,0,0,[0,-.05,-.04]],neck:[-.06,0,0],head:[.04,0,0],jaw:[.05,0,0],...hands([0,0,0],[0,0,0]),fire:0}],
 // the jaws open, and from here on its head only ever goes up, slowly, as it fills
 [.95,{waist:[-.10,0,0,[0,.03,.04]],chest:[-.06,0,0],neck:[.14,0,0,[0,.04,.18]],head:[-.40,0,0,[0,.04,.10]],jaw:[.30,0,0],fire:.0},'lin'],
 [3.12,{waist:[-.24,0,0,[0,.10,.10]],chest:[-.20,0,0],neck:[-.24,0,0,[0,.18,.20]],head:[-.56,0,0,[0,.03,.10]],jaw:[.40,0,0]},'lin'],
 // it shuts on the last of it, still rising
 [3.32,{waist:[-.25,0,0,[0,.11,.09]],chest:[-.21,0,0],neck:[-.28,0,0,[0,.20,.17]],head:[-.59,0,0,[0,.02,.06]],jaw:[-.56,0,0]},'lin'],
 // full, at its tallest
 [4.06,{waist:[-.32,0,0,[0,.08,.10]],chest:[-.30,0,0],neck:[-.50,0,0,[0,.26,.12]],head:[-.64,0,0,[0,.0,.02]],jaw:[-.56,0,0]},'lin'],
 // and up it all goes. It never looks down for this
 [4.17,{waist:[-.30,0,0,[0,.02,.06]],chest:[-.28,0,0],neck:[-.50,0,0,[0,.20,.12]],head:[-.70,0,0,[0,.04,.04]],jaw:[.34,0,0],fire:1.0},'in'],
 [4.88,{waist:[-.31,0,0,[0,.04,.07]],chest:[-.29,0,0],neck:[-.52,0,0,[0,.24,.12]],head:[-.72,0,0,[0,.04,.04]],jaw:[.36,0,0],fire:.8},'lin'],
 // empty. It watches them go
 [5.20,{waist:[-.28,0,0,[0,.04,.06]],chest:[-.24,0,0],neck:[-.46,0,0,[0,.20,.12]],head:[-.62,0,0,[0,.02,.04]],jaw:[-.36,0,0],fire:.3},'io'],
 // and then looks at the ones they are coming down on
 [6.20,{waist:[-.06,0,0,[0,.0,.06]],chest:[.0,0,0],neck:[.06,0,0,[0,.04,.10]],head:[-.02,0,0,[0,0,.03]],jaw:[-.20,0,0],fire:.1},'io'],
 [7.20,{waist:[-.03,0,0,[0,.0,.04]],chest:[.02,0,0],neck:[.08,0,0,[0,.02,.06]],head:[.02,0,0,[0,0,.0]],jaw:[.05,0,0]},'io']])};
// The Bell That Walks: it stands up on its hind legs, throws its roof back like a jaw and rocks its whole tower until the bell inside it speaks, louder each time.
// Then it whips the bell out over its own teeth on the chain, down on its mouth in front of them all, and drags it home again.
BIG.belfry={s:6.1,fine:236,slow:27,edge:['bell',[0,3.38,.05],[0,4.21,.05]],edge2:['chest',[0,1.75,1.0],[0,3.2,1.0]],add(t,o){
  const sw=span(.55,.9,3.45,3.7,t);for(const[a,e]of[['r',-1],['l',1]]){for(let i=0;i<5;i++)more(o,'f'+i+'_'+a,[.18*S(t*5+i*.8+e)*sw,0,0]);// lifted feet never hang still
    more(o,'foot_0'+a,[.05*e*S(t*4.1+e),.10*S(t*5.3+e*1.3)*sw,.08*S(t*4.7+e)*sw])}
  // every toll runs through the whole tower
  for(const[at,k]of[[1.50,.5],[2.30,.75],[3.10,1.05],[4.12,1.5]]){const u=t-at;if(u>0&&u<.75){const q=k*Math.exp(-u*6.5);more(o,'waist',[.020*q*S(u*52),0,.030*q*S(u*61)]);more(o,'chest',[.022*q*S(u*57+1),0,.026*q*S(u*49)]);more(o,'head',[.10*q*S(u*40),0,.05*q*S(u*55)]);if(t<3.6)more(o,'bell',[0,0,.10*q*S(u*46)])}}
  // the chain lies quiet, then strains
  const st=span(4.72,4.86,4.92,5.04,t);if(st>0){more(o,'waist',[.012*st*S(t*63),0,.014*st*S(t*51)]);more(o,'chest',[.014*st*S(t*58),0,0])}
 },keys:whole(6.1,[
 // it gathers itself, the roof pressed down on the bell
 [.42,{waist:[.12,0,0,[0,-.42,.08]],chest:[.05,0,0],head:[.04,0,0],bell:[.05,0,0],jaw:[.2,0,0],fire:.3,...pw([.0,0,.05]),...ft([0,0,0]),loose:0,drop:[0,0,0,[0,4,.05]]},'out'],
 // up, and the roof goes back
 [.92,{waist:[-.30,0,0,[0,.42,-.42]],chest:[-.10,0,0],head:[-.62,0,0],bell:[.34,0,0],jaw:[-.3,0,0],fire:1.0,...pw([.10,2.1,-.35]),...ft([.05,1.25,.55])},'io'],
 [1.14,{waist:[-.36,0,0,[0,.46,-.50]],chest:[-.14,0,0],head:[-.74,0,0],bell:[.62,0,0],...pw([.10,2.35,-.45]),...ft([.05,1.40,.50])},'out'],
 // one
 [1.44,{waist:[-.10,0,0,[0,.34,-.12]],chest:[.02,0,0],head:[-.66,0,0],bell:[.10,0,0]},'in'],
 [1.60,{waist:[-.05,0,0,[0,.30,-.06]],chest:[.05,0,0],head:[-.60,0,0],bell:[-.72,0,0],jaw:[-.6,0,0],fire:1.2,...pw([.15,1.9,.10]),...ft([.05,1.15,.70])},'out'],
 // two
 [1.98,{waist:[-.42,0,0,[0,.48,-.58]],chest:[-.18,0,0],head:[-.86,0,0],bell:[.95,0,0],jaw:[.5,0,0],...pw([.15,2.6,-.50]),...ft([.08,1.55,.45])},'io'],
 [2.24,{waist:[-.02,0,0,[0,.28,-.02]],chest:[.08,0,0],head:[-.70,0,0],bell:[.10,0,0]},'in'],
 [2.40,{waist:[.04,0,0,[0,.22,.06]],chest:[.12,0,0],head:[-.62,0,0],bell:[-1.00,0,0],jaw:[-.8,0,0],fire:1.5,...pw([.15,1.8,.25]),...ft([.05,1.0,.80])},'out'],
 // three
 [2.78,{waist:[-.50,0,0,[0,.52,-.68]],chest:[-.24,0,0],head:[-.98,0,0],bell:[1.25,0,0],jaw:[.7,0,0],...pw([.20,2.9,-.55]),...ft([.10,1.70,.40])},'io'],
 [3.04,{waist:[.06,0,0,[0,.20,.06]],chest:[.14,0,0],head:[-.76,0,0],bell:[.10,0,0]},'in'],
 [3.20,{waist:[.13,0,0,[0,.12,.16]],chest:[.18,0,0],head:[-.66,0,0],bell:[-1.25,0,0],jaw:[-1,0,0],fire:1.8,...pw([.15,1.7,.40]),...ft([.05,.85,.90])},'out'],
 // right back, the bell behind its shoulders
 [3.66,{waist:[-.60,0,0,[0,.52,-.80]],chest:[-.34,0,0],head:[-1.12,0,0],bell:[1.45,0,0,[0,.35,-.10]],jaw:[.8,0,0],...pw([.25,3.2,-.65]),...ft([.12,1.85,.35]),loose:0,grow:0,drop:[1.2,0,0,[0,6.0,-1.6]]},'io'],
 [3.78,{waist:[-.63,0,0,[0,.54,-.84]],chest:[-.37,0,0],head:[-1.16,0,0],fire:1.9},'out'],
 // over its teeth
 [3.90,{waist:[-.20,0,0,[0,.40,-.20]],chest:[-.05,0,0],loose:1,grow:.5,drop:[.5,0,0,[0,6.6,.9]]},'in'],
 [4.02,{waist:[.26,0,0,[0,-.10,.35]],chest:[.24,0,0],head:[-.60,0,0],grow:1,drop:[-.75,0,0,[0,4.45,3.45]],...pw([.35,.9,.45]),...ft([.05,.25,.35])},'lin'],
 // and down
 [4.10,{waist:[.40,0,0,[0,-.42,.48]],chest:[.30,0,0],head:[-.40,0,0],drop:[0,0,0,[0,1.09,3.95]],jaw:[0,0,0],...pw([.22,0,.35]),...ft([.05,0,.25]),fire:1.4},'in'],
 [4.20,{waist:[.44,0,0,[0,-.52,.50]],chest:[.34,0,0],head:[-.34,0,0],drop:[0,0,0,[0,1.09,3.95]]},'out'],
 [4.66,{waist:[.36,0,0,[0,-.44,.40]],chest:[.26,0,0],head:[-.62,0,0],fire:1.0,drop:[0,0,0,[0,1.09,3.95]]},'io'],
 // it hauls it in
 [4.90,{waist:[.14,0,0,[0,-.40,-.20]],chest:[.04,0,0],head:[-.80,0,0],drop:[-.10,0,0,[0,1.0,3.85]],...ft([.05,0,.15])},'io'],
 [5.12,{waist:[-.28,0,0,[0,-.05,-.55]],chest:[-.16,0,0],head:[-.98,0,0],grow:.75,drop:[-.95,0,0,[0,4.3,2.7]],...pw([.10,.35,-.05]),...ft([.05,.20,0])},'in'],
 [5.30,{waist:[-.16,0,0,[0,.02,-.30]],chest:[-.08,0,0],head:[-.90,0,0],loose:1,grow:.1,drop:[.1,0,0,[0,4.95,.35]]},'out'],
 // and shuts its mouth on it
 [5.46,{waist:[.06,0,0,[0,-.16,.0]],chest:[.04,0,0],head:[.07,0,0],bell:[.45,0,0],loose:0,grow:0,...pw([0,0,0]),...ft([0,0,0]),fire:.4,drop:[0,0,0,[0,4,.05]]},'in'],
 [5.66,{waist:[.03,0,0,[0,-.08,0]],head:[-.02,0,0],bell:[-.25,0,0],fire:.2},'out'],
 [5.88,{bell:[.10,0,0],head:[0,0,0]}]])};
// The same, measured outwards from the body on either side.
const both=(r,l)=>hands([-r[0],r[1],r[2]],l);
// The Page Eater goes through the world as a bookworm goes through a book: head first into the floor, along under it, and up through the page they stand on.
// It tears the page out with them on it, crushes it to a ball round them, bites into it, shakes it, dashes it on the ground, and goes back down.
// Its lesser arms are not here: the six that hold them are drawn on their own (tools/crawler.mjs grip).
BIG.pageeater={s:7.0,fine:206,slow:20,edge:['head',[0,2.60,1.30],[0,2.86,1.42]],edge2:['ha_r',[-.75,2.40,1.05],[-.75,2.40,1.35]],edge3:['ha_l',[.75,2.40,1.05],[.75,2.40,1.35]],add(t,o){
  const w=span(.05,.3,6.6,6.95,t),tug=span(3.42,3.48,3.70,3.76,t),press=span(4.40,4.46,4.62,4.70,t),eat=span(4.95,5.00,5.32,5.42,t);
  for(let i=0;i<3;i++)more(o,'ta'+i,[0,.10*w*S(t*4.2-i*.9),0]);
  if(tug>0){const q=S(t*50),u=S(t*41+1);more(o,'waist',[.012*tug*u,0,.010*tug*q]);more(o,'chest',[.016*tug*q,.014*tug*u,0]);more(o,'neck',[.020*tug*u,.018*tug*q,0])}
  if(press>0){const q=S(t*58);more(o,'chest',[.018*press*q,0,0]);for(const k of['r','l'])more(o,'ha_'+k,[.03*press*q,0,.02*press*q])}
  // it shakes them as a dog shakes a rat
  if(eat>0){const c=S((t-4.95)*2*PI*4.8);more(o,'neck',[.03*eat*c,.26*eat*c,0]);more(o,'head',[.05*eat*c,.34*eat*S((t-4.95)*2*PI*4.8-.6),.16*eat*c]);more(o,'chest',[0,.12*eat*c,0]);more(o,'jaw',[-.03*eat*Math.abs(c),0,0])}
 },keys:whole(7.0,[
 // it draws back, arms wide, like something about to dive
 [.34,{dig:0,root:[-.10,0,0,[0,0,-.18]],waist:[-.16,0,0],chest:[-.20,0,0],neck:[-.10,0,0],head:[-.20,0,0],jaw:[.30,0,0],...both([.35,.62,-.30],[.35,.62,-.30]),fire:.4},'out'],
 [.40,{dig:1}],
 // up and over: the head goes in first and the rest follows it down the same hole
 [.58,{root:[.10,0,0,[0,.50,.25]],waist:[.30,0,0],chest:[.34,0,0],neck:[.34,0,0],head:[.40,0,0],jaw:[-.10,0,0],...both([0,.40,.45],[0,.40,.45]),ta0:[.2,0,0],ta1:[.1,0,0]},'in'],
 [.80,{root:[.62,0,0,[0,-.55,.55]],waist:[.52,0,0],chest:[.46,0,0],neck:[.30,0,0],head:[.20,0,0],...both([-.1,.2,.5],[-.1,.2,.5]),ta0:[.4,0,0]},'lin'],
 [1.04,{root:[1.35,0,0,[0,-3.1,.35]],waist:[.46,0,0],chest:[.30,0,0],ta0:[.5,0,0],ta1:[.3,0,0]},'lin'],
 [1.16,{root:[1.40,0,0,[0,-5.4,.2]]},'lin'],
 [1.20,{root:[-.30,0,0,[0,-5.6,0]],waist:[-.05,0,0],chest:[-.06,0,0],neck:[-.10,0,0],head:[-.50,0,0],jaw:[.45,0,0],...both([-.30,1.0,-.35],[-.30,1.0,-.35]),ta0:[0,0,0],ta1:[0,0,0],fire:.2},'lin'],
 [2.60,{root:[-.30,0,0,[0,-5.6,0]]},'lin'],
 // up through the page, hands first
 [2.80,{root:[-.34,0,0,[0,-.55,0]],chest:[-.14,0,0],...both([.10,1.05,-.45],[.10,1.05,-.45]),fire:1.4},'out'],
 [2.92,{root:[-.30,0,0,[0,-.80,0]],chest:[-.10,0,0],neck:[.0,0,0],head:[-.34,0,0],jaw:[.62,0,0],...both([.55,.70,-.10],[.55,.70,-.10]),fire:1.7},'io'],
 [3.14,{root:[-.28,0,0,[0,-.84,0]],head:[-.30,.10,0],jaw:[.66,0,0],...both([.60,.62,-.05],[.60,.62,-.05])},'lin'],
 // down on the edge of the page with both hands
 [3.36,{root:[-.10,0,0,[0,-1.25,.05]],waist:[.22,0,0],chest:[.42,0,0],neck:[-.05,0,0],head:[-.10,0,0],jaw:[.10,0,0],...both([.18,-1.42,.62],[.18,-1.42,.62]),fire:.8},'in'],
 [3.74,{root:[-.12,0,0,[0,-1.22,-.02]],chest:[.38,0,0],...both([.18,-1.38,.52],[.18,-1.38,.52]),jaw:[.20,0,0]},'lin'],
 // and out with it
 [3.94,{root:[-.36,0,0,[0,-.62,-.05]],waist:[-.08,0,0],chest:[-.22,0,0],neck:[-.06,0,0],head:[-.36,0,0],jaw:[.55,0,0],...both([.30,.85,-.05],[.30,.85,-.05]),fire:1.5},'out'],
 [4.12,{root:[-.36,0,0,[0,-.66,-.05]],...both([.26,.80,-.02],[.26,.80,-.02]),jaw:[.72,0,0]},'lin'],
 // the page is gathered up round them and pressed together between its hands
 [4.28,{root:[-.22,0,0,[0,-.74,.05]],waist:[0,0,0],chest:[.02,0,0],neck:[.10,0,0],head:[.02,0,0],jaw:[.25,0,0],...both([-.10,.62,.10],[-.10,.62,.10])},'io'],
 [4.42,{root:[-.18,0,0,[0,-.84,.05]],chest:[.12,0,0],head:[.12,0,0],...both([-.50,.20,.34],[-.50,.20,.34]),jaw:[.05,0,0],fire:1.7},'in'],
 [4.66,{...both([-.54,.16,.36],[-.54,.16,.36])},'lin'],
 // it opens wide over it
 [4.84,{root:[-.30,0,0,[0,-.70,-.05]],chest:[-.14,0,0],neck:[-.10,0,0],head:[-.42,0,0],jaw:[.78,0,0],...both([-.40,.34,.36],[-.40,.34,.36]),fire:1.5},'io'],
 // and bites
 [4.94,{root:[-.16,0,0,[0,-.80,.14]],chest:[.12,0,0],neck:[.22,0,0],head:[.06,0,0],jaw:[.34,0,0],...both([-.20,.20,.30],[-.20,.20,.30]),fire:2},'in'],
 [5.36,{root:[-.18,0,0,[0,-.78,.12]],...both([.30,.10,-.05],[.30,.10,-.05])},'io'],
 // up with it, as far as it reaches
 [5.60,{root:[-.40,0,0,[0,-.48,-.22]],waist:[-.12,0,0],chest:[-.26,0,0],neck:[-.16,0,0],head:[-.34,0,0],...both([.45,.75,-.25],[.45,.75,-.25])},'out'],
 // and down, with all of its weight behind it
 [5.72,{root:[.10,0,0,[0,-1.20,.40]],waist:[.36,0,0],chest:[.50,0,0],neck:[.20,0,0],head:[.16,0,0],jaw:[.62,0,0],...both([.30,-1.10,.30],[.30,-1.10,.30]),fire:1.2},'in'],
 [5.80,{root:[.08,0,0,[0,-1.26,.38]],chest:[.46,0,0]},'out'],
 [6.02,{root:[.04,0,0,[0,-1.20,.34]],chest:[.40,0,0],neck:[.10,0,0],head:[-.10,0,0],jaw:[.40,0,0]},'io'],
 // down again
 [6.26,{root:[-.05,0,0,[0,-5.4,0]],neck:[.2,0,0],head:[.1,0,0],...both([.10,.9,-.3],[.10,.9,-.3]),fire:.3},'in'],
 // and home
 [6.34,{root:[0,0,0,[0,-4.8,0]],waist:[0,0,0],chest:[-.05,0,0],neck:[0,0,0],head:[-.20,0,0],jaw:[.2,0,0],...both([0,.5,-.2],[0,.5,-.2])},'lin'],
 [6.66,{root:[0,0,0,[0,.10,0]],chest:[-.10,0,0],...both([.1,.4,-.1],[.1,.4,-.1])},'out'],
 [6.84,{root:[0,0,0,[0,0,0]],dig:1,chest:[.04,0,0],head:[.05,0,0],jaw:[.05,0,0]},'io'],[6.85,{dig:0}]])};
// The Gatekeeper of Roots cannot walk, so it makes them come to it. Both hands go into the ground up to the wrist, and it feels for them down there;
// it rips its hands out again with everything it has hold of, leans back, and hauls. Then its arms stand open like the two leaves of a gate, and the gate shuts.
const curl=c=>Object.fromEntries([0,1,2,3,4].flatMap(i=>['r','l'].map(k=>['f'+i+'_'+k,[i?c:c*.6,0,0]])));
// Where its hands are: across, up and forward from the middle of the trunk, seen the way its upper body is turned (a).
// t: how the hands are turned, [fingers up, inwards, palms towards each other].
const reach=(a,r,t=[0,0,0],l=r)=>{const f=(q,e,z)=>{const x=e*q[0],y=q[2],c=Math.cos(a),n=Math.sin(a);return[x*c+y*n-e*1.5,q[1]-.95,-x*n+y*c-z,-t[0],a-e*t[1],-e*t[2]]};return{paw_r:f(r,-1,.65),paw_l:f(l,1,.5)}};
BIG.rootgate={s:4.8,fine:186,slow:18,edge:['ha_r',[-1.5,.80,.98],[-1.5,.40,1.30]],edge2:['ha_l',[1.5,.80,.83],[1.5,.40,1.15]],edge3:['up_l',[.92,2.62,-.10],[1.62,1.95,-.10]],add(t,o){
  const feel=span(.86,.98,1.34,1.44,t),pull=span(1.70,1.80,2.52,2.66,t),shut=span(3.17,3.20,3.40,3.50,t),q=S(t*46),u=S(t*39+1);
  more(o,'neck',[.03*S(t*3.1)*span(.1,.5,4.2,4.7,t),0,.035*S(t*2.6)*span(.1,.5,4.2,4.7,t)]);
  if(feel>0){more(o,'chest',[.010*feel*q,.008*feel*u,0]);more(o,'neck',[.02*feel*u,0,.03*feel*q])}
  if(pull>0){more(o,'waist',[.010*pull*q,0,.008*pull*u]);more(o,'neck',[.03*pull*u,0,.04*pull*q]);more(o,'jaw',[.02*pull*q,0,0])}
  if(shut>0){for(const[k,e]of[['r',1],['l',-1]])more(o,'paw_'+k,[e*.02*shut*q,.012*shut*u,0]);more(o,'neck',[.04*shut*u,0,.05*shut*q])}
 },keys:whole(4.8,[
 // it rears up, both arms over its head
 [.44,{waist:[-.20,-.15,0],chest:[-.14,0,0],neck:[-.10,0,0],head:[-.16,0,0],jaw:[.42,0,0],...reach(-.15,[1.55,3.7,.7],[1.3,0,.2]),...curl(-.25),fire:.6},'out'],
 [.58,{waist:[-.25,-.2,0],chest:[-.18,0,0],...reach(-.2,[1.45,3.9,.5],[1.5,0,.2]),jaw:[.55,0,0]},'io'],
 // and down, into the ground
 [.74,{waist:[.40,-.35,0],chest:[.24,0,0],neck:[.12,0,0],head:[-.14,0,0],jaw:[.12,0,0],...reach(-.4,[.95,.40,1.95],[-.35,0,0]),...curl(.05),fire:.3},'in'],
 [.84,{waist:[.46,-.36,0],chest:[.28,0,0],neck:[.02,0,0],...reach(-.4,[.95,.24,1.95],[-.35,0,0])},'out'],
 // it feels for them
 [1.34,{waist:[.48,-.32,0],chest:[.29,0,0],head:[-.20,0,0],jaw:[.20,0,0],fire:1.0},'io'],
 [1.46,{waist:[.38,-.35,0],chest:[.22,0,0],neck:[-.10,0,0],head:[-.26,0,0],jaw:[.55,0,0],...reach(-.4,[.98,.34,1.90],[-.3,0,0]),fire:1.5},'out'],
 [1.72,{waist:[.46,-.35,0],chest:[.28,0,0],...reach(-.4,[.98,.26,1.95],[-.35,0,0]),jaw:[.25,0,0]},'io'],
 // it hauls: once, and again
 [2.02,{waist:[.12,-.3,0],chest:[.06,0,0],neck:[-.06,0,0],head:[-.14,0,0],jaw:[.50,0,0],...reach(-.35,[1.0,.95,1.75],[.2,.1,.2]),...curl(.6),fire:1.2},'io'],
 [2.16,{waist:[.18,-.3,0],chest:[.10,0,0],...reach(-.35,[1.0,.86,1.85],[.2,.1,.2])},'io'],
 [2.54,{waist:[-.26,-.15,0],chest:[-.20,0,0],neck:[-.10,0,0],head:[-.20,0,0],jaw:[.62,0,0],...reach(-.2,[1.35,1.75,.85],[.8,.1,.6]),fire:1.6},'io'],
 // the gate stands open
 [2.86,{waist:[-.20,-.25,0],chest:[-.14,0,0],head:[-.10,0,0],jaw:[.80,0,0],...reach(-.25,[2.45,2.45,1.0],[2.1,-.2,.5]),...curl(-.15),fire:1.9},'io'],
 [3.02,{...reach(-.25,[2.55,2.55,.8],[2.3,-.3,.5]),jaw:[.86,0,0]},'io'],
 // and shuts
 [3.17,{waist:[.34,-.40,0],chest:[.20,0,0],neck:[.10,0,0],head:[-.04,0,0],jaw:[-.02,0,0],...reach(-.45,[.34,1.0,2.15],[1.05,.1,1.35]),...curl(.25),fire:1.5},'in'],
 [3.44,{waist:[.38,-.40,0],chest:[.22,0,0],...reach(-.45,[.28,.96,2.15],[1.05,.1,1.4])},'io'],
 // it lets go
 [3.64,{waist:[.02,-.2,0],chest:[0,0,0],neck:[-.04,0,0],head:[-.08,0,0],jaw:[.40,0,0],...reach(-.25,[1.9,1.5,1.3],[1.2,-.2,.5]),...curl(-.15),fire:.9},'out'],
 [4.02,{waist:[.05,-.1,0],...reach(-.1,[1.75,1.25,1.0],[.4,0,.2]),jaw:[.15,0,0],fire:.4},'io']])};
// Hands by where they are: {r:[[out, up, forward],[fingers up, inwards, palms together]]}. R: where they are at rest; a: which way the upper body is turned.
const HAND=(R,n='paw_')=>(a,o)=>Object.fromEntries(Object.entries(o).map(([k,[q,t=[0,0,0]]])=>{const e=k[0]==='r'?-1:1,z=R[k],x=e*q[0],c=Math.cos(a),n2=Math.sin(a);return[n+k,[x*c+q[2]*n2-z[0],q[1]-z[1],-x*n2+q[2]*c-z[2],-t[0],a-e*t[1],-e*t[2]]]}));
// The Eater of Futures: a serpent with four arms. It has already seen where they will jump to. It rises and sways, comes at them along the ground,
// takes their feet away with its tail, rakes them out of the air with one pair of claws and then the other, and falls on them like a cobra.
const eat=HAND({r:[-.92,1.70,.62],l:[.92,1.70,.62],rb:[-.66,1.32,.52],lb:[.66,1.32,.52]});
BIG.seer={s:5.0,fine:210,slow:17,edge:['ha_r',[-.92,1.66,.95],[-.92,1.60,1.35]],edge2:['ha_l',[.92,1.66,.95],[.92,1.60,1.35]],edge3:['head',[0,2.9,.45],[0,3.12,.40]],add(t,o){
  const go=span(.95,1.10,1.28,1.42,t)+span(3.75,3.9,4.55,4.75,t),up=span(.3,.6,.95,1.05,t),q=S(t*48),sh=span(2.72,2.80,2.98,3.04,t);
  more(o,'waist',[0,.06*go*S(t*15),.10*go*S(t*15-.6)]);more(o,'chest',[0,0,-.10*go*S(t*15-1.2)]);
  for(let i=0;i<3;i++)more(o,'ta'+i,[0,.09*go*S(t*15-i*1.3),0]);
  more(o,'halo',[0,0,.03*S(t*2.2)]);if(sh>0){more(o,'chest',[.012*sh*q,0,0]);more(o,'halo',[0,0,.05*sh*q])}
  if(up>0)more(o,'neck',[.02*up*S(t*6),.05*up*S(t*4.2),0])
 },keys:whole(5.0,[
 // it rises
 [.42,{waist:[-.10,0,0,[0.00,0.09,-0.02]],chest:[-.16,0,0],neck:[-.10,0,0],head:[.24,0,0],jaw:[.12,0,0],...eat(0,{r:[[1.30,1.75,.35],[.5,.1,.3]],l:[[1.30,1.75,.35],[.5,.1,.3]],rb:[[1.05,1.15,.45],[.2,.1,.2]],lb:[[1.05,1.15,.45],[.2,.1,.2]]}),fire:.5},'out'],
 // and looks: this one, and that one
 [.64,{waist:[-.10,-.22,.10,[0.00,0.10,-0.02]],chest:[-.14,-.18,.05],neck:[-.05,-.15,0],head:[.26,-.10,0]},'io'],
 [.88,{waist:[-.12,.12,-.10,[0.00,0.10,-0.03]],chest:[-.16,.10,-.05],neck:[-.08,.10,0],head:[.26,.08,0],jaw:[.30,0,0],fire:1},'io'],
 // along the ground
 [1.10,{waist:[.42,-.25,0,[0.00,-0.04,0.08]],chest:[.22,-.05,0],neck:[-.42,0,0],head:[-.12,0,0],jaw:[.42,0,0],...eat(-.2,{r:[[1.15,1.35,-.35],[-.4,0,.2]],l:[[1.15,1.35,-.35],[-.4,0,.2]],rb:[[1.0,.95,-.20],[-.4,0,.2]],lb:[[1.0,.95,-.20],[-.4,0,.2]]})},'io'],
 [1.30,{waist:[.40,-.05,0,[0.00,-0.03,0.08]]},'lin'],
 // out of its coils, with one pair of claws
 [1.44,{waist:[-.06,-.42,.05],chest:[-.10,-.32,0],neck:[0,.40,0],head:[-.10,.1,0],jaw:[.30,0,0],...eat(-.2,{r:[[1.55,2.75,-.25],[1.2,0,.4]],rb:[[1.35,2.25,-.35],[1.0,0,.4]],l:[[.80,1.55,.75],[.2,.2,.3]],lb:[[.70,1.15,.65],[0,.2,.3]]})},'io'],
 [1.56,{waist:[.34,.02,0,[0,0,.10]],chest:[.24,.06,0],neck:[-.15,-.08,0],jaw:[.72,0,0],...eat(.05,{r:[[-.50,1.05,1.65],[-.2,.5,.5]],rb:[[-.40,.70,1.50],[-.3,.5,.5]],l:[[1.40,2.30,-.20],[.9,0,.4]],lb:[[1.25,1.85,-.30],[.7,0,.4]]}),fire:1.4},'in'],
 [1.68,{waist:[.36,.08,0,[0,0,.10]]},'out'],
 // back, and with the other
 [1.94,{waist:[-.10,.30,-.05],chest:[-.12,.22,0],neck:[0,-.24,0],head:[-.05,0,0],jaw:[.28,0,0],...eat(.15,{l:[[1.50,2.80,-.20],[1.2,0,.4]],lb:[[1.35,2.25,-.30],[1.0,0,.4]],r:[[.95,1.60,.70],[.2,.2,.3]],rb:[[.80,1.20,.60],[0,.2,.3]]})},'io'],
 [2.08,{waist:[.36,-.42,0,[0,0,.10]],chest:[.26,-.36,0],neck:[-.15,.38,0],jaw:[.76,0,0],...eat(-.15,{l:[[-.50,1.05,1.65],[-.2,.5,.5]],lb:[[-.40,.70,1.50],[-.3,.5,.5]],r:[[1.35,1.95,.05],[.6,0,.3]],rb:[[1.15,1.50,.05],[.4,0,.3]]}),fire:1.5},'in'],
 [2.20,{waist:[.38,-.50,0,[0,0,.10]]},'out'],
 // as high as it goes, and everything it has
 [2.66,{waist:[-.30,-.12,0,[0.00,0.10,-0.05]],chest:[-.34,0,0],neck:[-.24,0,0],head:[.10,0,0],jaw:[.85,0,0],...eat(0,{r:[[1.10,3.55,-.05],[1.9,0,.2]],l:[[1.10,3.55,-.05],[1.9,0,.2]],rb:[[1.45,2.70,.05],[1.5,0,.2]],lb:[[1.45,2.70,.05],[1.5,0,.2]]}),fire:1.9},'io'],
 [2.92,{waist:[-.34,-.12,0,[0.00,0.10,-0.06]],chest:[-.38,0,0]},'io'],
 [3.10,{waist:[.72,-.18,0,[0.00,-0.05,0.10]],chest:[.55,0,0],neck:[.05,0,0],head:[-.20,0,0],jaw:[.20,0,0],...eat(-.15,{r:[[.75,.30,2.05],[-.1,.1,.1]],l:[[.75,.30,2.05],[-.1,.1,.1]],rb:[[.38,.34,1.75],[-.1,.1,.1]],lb:[[.38,.34,1.75],[-.1,.1,.1]]}),fire:1.5},'in'],
 [3.40,{waist:[.74,-.18,0,[0.00,-0.06,0.10]],chest:[.58,0,0]},'out'],
 // it lets them lie
 [3.80,{waist:[.05,-.05,0,[0.00,0.04,0.02]],chest:[-.05,0,0],neck:[-.08,0,0],head:[.12,0,0],jaw:[.10,0,0],...eat(0,{r:[[1.15,1.75,.45],[.2,.1,.2]],l:[[1.15,1.75,.45],[.2,.1,.2]],rb:[[.90,1.25,.45],[.1,.1,.1]],lb:[[.90,1.25,.45],[.1,.1,.1]]}),fire:.5},'io'],
 [4.5,{waist:[.03,0,0,[0.00,0.02,0.00]],fire:.2},'io']])};
// The Prisoner: its hands are chained to the floor. It pulls until the floor gives, one side and then the other, and has a block of it on each chain:
// the right one over its head and down on them, the left one after it, and then both.
const free=HAND({r:[-1.42,1.20,.82],l:[1.42,1.20,.82]});
// where the block is: [out, up, forward]
const ball=o=>Object.fromEntries(Object.entries(o).map(([k,q])=>{const e=k==='r'?-1:1;return['iron_'+k,[e*(q[0]-1.95),q[1]-.03,q[2]-.05]]}));
BIG.prisoner={s:5.2,fine:218,slow:18,edge:['iron_r',[-1.95,.03,.05],[-1.95,.35,.05]],edge2:['iron_l',[1.95,.03,.05],[1.95,.35,.05]],edge3:['chest',[0,2.30,.10],[0,2.30,.60]],add(t,o){
  const st=span(.45,.70,.98,1.02,t)+.7*span(1.66,1.74,1.84,1.88,t)+span(2.72,2.90,3.06,3.10,t),q=S(t*52),q2=S(t*41+1);
  if(st>0){more(o,'waist',[0,0,.010*st*q]);more(o,'chest',[.012*st*q2,0,0]);more(o,'neck',[.03*st*q,0,0])}
  more(o,'waist',[0,0,.02*S(t*2)]);more(o,'neck',[0,.03*S(t*2.6),0])
 },keys:whole(5.2,[
 // it takes the strain
 [.40,{waist:[.20,-.20,.06,[0,-.04,.05]],chest:[.16,-.16,0],neck:[-.10,.15,0],head:[.10,0,0],jaw:[.15,0,0],...free(0,{r:[[1.62,.86,.62],[-.2,0,.2]],l:[[1.42,1.25,.85]]}),...ball({r:[1.95,.03,.05]}),rock_r:0,rock_l:0,fire:.6},'io'],
 [.74,{waist:[-.04,-.30,.12],chest:[-.06,-.26,.04],neck:[-.10,.30,0],head:[-.05,.1,0],jaw:[.60,0,0],...free(0,{r:[[1.78,1.62,.10],[-.3,0,.3]]}),fire:1},'out'],
 [.98,{waist:[-.10,-.36,.16],chest:[-.10,-.32,.06],...free(0,{r:[[1.82,1.86,.0],[-.3,0,.3]]}),...ball({r:[1.95,.03,.05]}),rock_r:0,fire:1.4},'io'],
 // it gives
 [1.04,{rock_r:1,...ball({r:[1.98,.55,-.15]})},'out'],
 [1.34,{waist:[-.16,-.46,.10],chest:[-.18,-.44,0],neck:[0,.55,0],head:[-.05,.1,0],jaw:[.45,0,0],...free(-.3,{r:[[1.05,3.75,-.20],[1.6,0,.3]],l:[[1.30,1.30,.95],[.2,.2,.2]]}),...ball({r:[1.35,3.55,-1.75]})},'out'],
 [1.46,{waist:[.06,-.10,.02],chest:[.04,-.08,0],...free(0,{r:[[.70,3.55,1.10],[1.0,0,.2]]}),...ball({r:[.60,4.45,.60]})},'in'],
 [1.58,{waist:[.40,.16,0,[0,0,.08]],chest:[.36,.18,0],neck:[-.24,-.15,0],jaw:[.80,0,0],...free(.1,{r:[[.55,1.30,1.95],[-.3,.1,0]]}),...ball({r:[.15,.45,3.75]}),fire:1.5},'lin'],
 [1.68,{waist:[.42,.18,0,[0,0,.08]],...ball({r:[.15,.45,3.75]})},'out'],
 // the other side, all in one pull
 [1.86,{waist:[.10,.32,-.08],chest:[.06,.28,0],neck:[0,-.3,0],jaw:[.40,0,0],...free(.1,{l:[[1.80,1.80,.05],[-.3,0,.3]],r:[[.80,1.30,1.55],[-.2,.1,0]]}),...ball({l:[1.95,.03,.05],r:[.45,.42,3.35]}),rock_l:0},'io'],
 [1.92,{rock_l:1,...ball({l:[1.98,.65,-.15]})},'out'],
 [2.12,{waist:[-.14,.42,-.08],chest:[-.16,.40,0],neck:[0,-.5,0],...free(.3,{l:[[1.05,3.75,-.20],[1.6,0,.3]],r:[[1.15,1.35,1.10],[0,.1,0]]}),...ball({l:[1.35,3.55,-1.75],r:[1.30,.42,2.35]})},'out'],
 [2.23,{waist:[.06,.08,-.02],chest:[.04,.06,0],...free(0,{l:[[.70,3.55,1.10],[1.0,0,.2]]}),...ball({l:[.60,4.45,.60]})},'in'],
 [2.34,{waist:[.40,-.18,0,[0,0,.08]],chest:[.36,-.20,0],neck:[-.24,.15,0],jaw:[.85,0,0],...free(-.1,{l:[[.55,1.30,1.95],[-.3,.1,0]],r:[[1.40,1.25,.85]]}),...ball({l:[.15,.45,3.75],r:[1.75,.25,1.6]}),fire:1.7},'lin'],
 [2.46,{waist:[.42,-.20,0,[0,0,.08]],...ball({l:[.15,.45,3.75],r:[1.80,.25,1.4]})},'out'],
 // both: as far back as it goes
 [2.76,{waist:[.0,0,0],chest:[-.04,0,0],neck:[-.05,0,0],jaw:[.5,0,0],...free(0,{r:[[1.75,2.30,.0],[.2,0,.4]],l:[[1.75,2.30,.0],[.2,0,.4]]}),...ball({r:[2.35,.9,-.6],l:[2.35,.9,-.6]})},'io'],
 [2.98,{waist:[-.24,0,0],chest:[-.36,0,0],neck:[-.20,0,0],head:[-.05,0,0],jaw:[1.0,0,0],...free(0,{r:[[1.00,4.00,-.35],[1.7,0,.2]],l:[[1.00,4.00,-.35],[1.7,0,.2]]}),...ball({r:[1.25,3.95,-1.9],l:[1.25,3.95,-1.9]}),fire:3.0},'out'],
 [3.08,{waist:[-.27,0,0],chest:[-.38,0,0],...ball({r:[1.20,3.7,-2.0],l:[1.20,3.7,-2.0]}),fire:3.4},'io'],
 [3.20,{waist:[.0,0,0],chest:[-.02,0,0],...free(0,{r:[[.75,3.90,1.10],[1.0,0,.2]],l:[[.75,3.90,1.10],[1.0,0,.2]]}),...ball({r:[.85,4.5,.70],l:[.85,4.5,.70]})},'in'],
 [3.32,{waist:[.56,0,0,[0,-.06,.10]],chest:[.48,0,0],neck:[-.30,0,0],head:[-.10,0,0],jaw:[.85,0,0],...free(0,{r:[[.75,.85,2.05],[-.3,.1,0]],l:[[.75,.85,2.05],[-.3,.1,0]]}),...ball({r:[.78,.42,3.95],l:[.78,.42,3.95]}),fire:3.4},'lin'],
 [3.80,{waist:[.58,0,0,[0,-.07,.10]],chest:[.50,0,0],fire:1.4,...ball({r:[.78,.42,3.95],l:[.78,.42,3.95]})},'out'],
 // it lets them drag; the floor takes them back
 [4.35,{waist:[.14,0,0],chest:[.14,0,0],neck:[.10,0,0],head:[.16,0,0],jaw:[.2,0,0],...free(0,{r:[[1.42,1.15,.85]],l:[[1.42,1.15,.85]]}),...ball({r:[1.75,.16,1.35],l:[1.75,.16,1.35]}),rock_r:1,rock_l:1,fire:.4},'io'],
 [4.75,{...ball({r:[1.95,-.12,.05],l:[1.95,-.12,.05]}),rock_r:.75,rock_l:.75,waist:[.05,0,0],chest:[.05,0,0],fire:.2},'io'],
 [4.95,{...ball({r:[1.95,-.02,.05],l:[1.95,-.02,.05]}),rock_r:0,rock_l:0},'io']])};
// The Schism: six stolen swords in six hands that have never agreed on anything. They cut one after the other, each before the last is through, as a mill does;
// and then for once all seven want the same.
const six=HAND({r:[-1.16,1.74,.67],l:[1.16,1.74,.62],rb:[-1.08,1.47,.72],lb:[1.08,1.47,.69],rc:[-1.19,3.10,.03],lc:[1.19,3.10,.01]});
const MILL=[['rc',1.26],['lc',1.43],['r',1.59],['l',1.74],['rb',1.88],['lb',2.01]];
BIG.schism={s:4.6,fine:194,slow:17,edge:['ha_r',[-1.10,1.80,.95],[-1.00,2.30,1.75]],edge2:['ha_l',[1.10,1.80,.95],[1.05,2.15,1.75]],edge3:['h0',[0,3.72,.42],[0,3.60,.95]],add(t,o){
  const go=span(.95,1.15,2.0,2.2,t),cry=span(2.45,2.62,2.80,2.88,t)+.6*span(.45,.6,.85,1.0,t),q=S(t*50);
  for(let i=0;i<7;i++){const b=S(t*3.1+i*.9);more(o,'n'+i,[.05*b,.06*S(t*2.3+i*1.7),.05*S(t*2.9+i*2.3)]);more(o,'h'+i,[.05*S(t*3.7+i),.08*S(t*2.7+i*2.1),0]);more(o,'j'+i,[.10*Math.max(0,S(t*9+i*2.2))*(1-cry)+cry*(.42+.05*S(t*47+i)),0,0])}
  MILL.forEach(([a,T],k)=>{const w=span(T-.10,T,T+.03,T+.22,t),i=[5,6,1,2,3,4][k];more(o,'n'+i,[.42*w,0,0]);more(o,'h'+i,[-.18*w,0,0]);more(o,'j'+i,[.45*w,0,0])});
  if(cry>0)more(o,'chest',[.010*cry*q,0,0]);more(o,'root',[0,0,.02*go*S(t*19)])
 },keys:whole(4.6,[
 // seven roars, six swords
 [.46,{waist:[-.10,0,0],chest:[-.14,0,0],...six(0,{r:[[1.55,1.95,.35],[.5,.2,.2]],l:[[1.55,1.95,.35],[.5,.2,.2]],rb:[[1.45,1.30,.45],[.2,.2,.2]],lb:[[1.45,1.30,.45],[.2,.2,.2]],rc:[[1.40,3.35,-.10],[.4,0,.2]],lc:[[1.40,3.35,-.10],[.4,0,.2]]}),n0:[-.16,0,0],h0:[.10,0,0],fire:1},'out'],
 [.86,{waist:[-.12,0,0],chest:[-.16,0,0],n0:[-.18,0,0]},'io'],
 // the mill
 [1.12,{waist:[.06,-.26,0],chest:[.02,-.24,0],...six(-.2,{rc:[[1.05,3.75,-.45],[1.3,0,.2]],lc:[[1.30,3.40,-.20],[.8,0,.2]],r:[[1.55,2.10,.10],[.6,0,.3]]}),n0:[.05,.1,0]},'io'],
 [1.26,{waist:[.20,.16,0],chest:[.18,.18,0],...six(.1,{rc:[[.20,1.90,1.65],[-1.0,.5,0]],lc:[[1.05,3.75,-.45],[1.3,0,.2]]})},'in'],
 [1.43,{waist:[.20,-.20,0],chest:[.18,-.22,0],...six(-.1,{lc:[[.20,1.90,1.65],[-1.0,.5,0]],r:[[1.35,2.70,-.35],[1.2,0,.4]],l:[[1.60,2.10,.0],[.7,0,.4]]})},'in'],
 [1.59,{waist:[.22,.22,0],chest:[.20,.24,0],...six(.1,{r:[[-.10,1.25,1.75],[-.6,.7,.4]],l:[[1.35,2.70,-.35],[1.2,0,.4]],rb:[[1.55,1.70,-.10],[.5,0,.5]],rc:[[1.05,2.75,.35],[.3,.1,.1]]})},'in'],
 [1.74,{waist:[.22,-.24,0],chest:[.20,-.26,0],...six(-.1,{l:[[-.10,1.25,1.75],[-.6,.7,.4]],rb:[[1.45,1.45,-.35],[.3,-.3,.9]],lb:[[1.55,1.70,-.10],[.5,0,.5]],lc:[[1.05,2.75,.35],[.3,.1,.1]]})},'in'],
 [1.88,{waist:[.24,.24,0],chest:[.20,.24,0],...six(.1,{rb:[[-.20,1.35,1.70],[-.1,.9,1.0]],lb:[[1.45,1.45,-.35],[.3,-.3,.9]],r:[[1.15,1.70,.60],[0,.1,.2]]})},'in'],
 [2.01,{waist:[.24,-.24,0],chest:[.20,-.24,0],...six(-.1,{lb:[[-.20,1.35,1.70],[-.1,.9,1.0]],l:[[1.15,1.70,.60],[0,.1,.2]]})},'in'],
 [2.10,{waist:[.25,-.30,0],chest:[.21,-.28,0]},'out'],
 // all at once
 [2.52,{waist:[-.18,0,0],chest:[-.26,0,0],...six(0,{r:[[1.55,3.10,-.25],[1.4,0,.5]],l:[[1.55,3.10,-.25],[1.4,0,.5]],rb:[[1.75,2.35,-.05],[1.0,0,.8]],lb:[[1.75,2.35,-.05],[1.0,0,.8]],rc:[[.80,4.00,-.45],[1.6,0,.2]],lc:[[.80,4.00,-.45],[1.6,0,.2]]}),n0:[-.22,0,0],n1:[-.12,0,0],n2:[-.12,0,0],n5:[-.2,0,0],n6:[-.2,0,0],fire:2.4},'io'],
 [2.76,{waist:[-.21,0,0],chest:[-.29,0,0],fire:2.8},'io'],
 [2.90,{waist:[.42,0,0],chest:[.38,0,0],...six(0,{r:[[.10,1.05,1.95],[-.8,.5,.2]],l:[[.10,1.05,1.95],[-.8,.5,.2]],rb:[[-.15,.95,1.65],[-.3,.8,.7]],lb:[[-.15,.95,1.65],[-.3,.8,.7]],rc:[[.40,1.55,2.05],[-1.2,.2,0]],lc:[[.40,1.55,2.05],[-1.2,.2,0]]}),n0:[.35,0,0],n1:[.25,0,0],n2:[.25,0,0],n5:[.2,0,0],n6:[.2,0,0],fire:2.0},'in'],
 [3.25,{waist:[.45,0,0],chest:[.40,0,0],fire:1},'out'],
 // and it is over; the arms go their own ways again
 [3.75,{waist:[.05,.06,0],chest:[.05,.05,0],...six(0,{r:[[1.25,1.95,.45],[.2,.1,.1]],rb:[[1.10,1.50,.70]],rc:[[1.20,3.0,.10]]}),n0:[.02,0,0],n1:[0,0,0],n2:[0,0,0],n5:[0,0,0],n6:[0,0,0],fire:.4},'io'],
 [3.95,{...six(0,{l:[[1.25,1.85,.50],[.1,.1,.1]],lb:[[1.10,1.50,.65]],lc:[[1.20,3.0,.05]]})},'io'],
 [4.25,{waist:[.02,0,0],chest:[.02,0,0],fire:.1},'io']])};
// The Last Wall: it beats on the floor with one fist and with the other; then it draws itself up, course by course, and does the only thing a wall can do. It falls on them.
const fist=HAND({r:[-1.62,.92,.90],l:[1.62,.92,.70]});
BIG.lastwall={s:5.2,fine:208,slow:18,edge:['ha_r',[-1.62,.80,1.20],[-1.55,.70,1.55]],edge2:['ha_l',[1.62,.80,1.0],[1.55,.70,1.35]],edge3:['chest',[0,1.4,.75],[0,4.1,.45]],add(t,o){
  const g=span(1.95,2.2,2.75,2.95,t),q=S(t*46),q2=S(t*37+1),dn=span(3.21,3.23,3.30,3.45,t),up=span(3.60,3.70,4.4,4.6,t);
  more(o,'waist',[0,0,.008*(g+up*.8)*q,.012*(g+up)*q2,0,0]);more(o,'chest',[0,.006*(g+up)*q2,0]);if(dn>0)more(o,'waist',[-.02*dn*S(t*70),0,0]);more(o,'jaw',[0,0,0,0,.02*S(t*2.2),0])
 },keys:whole(5.2,[
 // right fist
 [.46,{waist:[-.07,-.16,.03],chest:[-.05,-.08,.02],...fist(0,{r:[[1.45,3.95,.10],[1.4,0,.2]],l:[[1.65,1.0,.95],[.1,.1,0]]}),jaw:[0,0,0,[0,-.12,0]],head:[0,0,0,[0,.04,0]],fire:.8},'io'],
 [.66,{waist:[-.09,-.19,.04],chest:[-.06,-.10,.02],...fist(0,{r:[[1.40,3.95,.05],[1.5,0,.2]]})},'io'],
 [.82,{waist:[.17,.16,-.02],chest:[.10,.14,0],...fist(0,{r:[[1.05,.32,1.85],[-.5,.1,0]]}),jaw:[0,0,0,[0,.10,0]]},'in'],
 [.98,{waist:[.18,.17,-.02],chest:[.10,.14,0]},'out'],
 // left fist, harder
 [1.30,{waist:[-.09,.18,-.04],chest:[-.06,.09,-.02],...fist(0,{l:[[1.40,3.85,.10],[1.5,0,.2]],r:[[1.55,1.05,1.05],[.1,.1,0]]}),jaw:[0,0,0,[0,-.14,0]]},'io'],
 [1.46,{waist:[-.10,.20,-.04],chest:[-.07,.10,-.02]},'io'],
 [1.62,{waist:[.19,-.16,.02],chest:[.11,-.14,0],...fist(0,{l:[[1.05,.32,1.80],[-.5,.1,0]]}),jaw:[0,0,0,[0,.12,0]],fire:1.2},'in'],
 [1.80,{waist:[.20,-.17,.02],chest:[.11,-.14,0]},'out'],
 // it draws itself up; the gate shuts
 [2.28,{waist:[-.10,0,0,[0,.30,-.05]],chest:[-.08,0,0,[0,.22,0]],...fist(0,{r:[[1.75,1.55,.10],[.1,0,.3]],l:[[1.75,1.55,.10],[.1,0,.3]]}),jaw:[0,0,0,[0,-.16,0]],head:[0,0,0,[0,.06,0]],fire:2},'io'],
 [2.62,{waist:[-.15,0,0,[0,.36,-.08]],chest:[-.10,0,0,[0,.26,0]],...fist(0,{r:[[1.95,2.60,-.10],[.6,0,.6]],l:[[1.95,2.60,-.10],[.6,0,.6]]})},'io'],
 // past the point where it could stand
 [2.92,{waist:[.12,0,0,[0,.30,.05]],chest:[.02,0,0,[0,.20,0]],...fist(0,{r:[[1.90,3.05,.70],[.7,0,.5]],l:[[1.90,3.05,.70],[.7,0,.5]]})},'in'],
 [3.22,{waist:[1.30,0,0,[0,.02,.55]],chest:[.12,0,0,[0,.05,0]],...fist(0,{r:[[1.70,.45,3.35],[.0,.1,0]],l:[[1.70,.45,3.35],[.0,.1,0]]}),jaw:[0,0,0,[0,.10,0]],fire:2.4},'in'],
 [3.58,{waist:[1.32,0,0,[0,.0,.55]],chest:[.12,0,0,[0,.04,0]],fire:.8},'out'],
 // it pushes itself up again on its fists
 [3.98,{waist:[.85,0,0,[0,.0,.35]],chest:[.14,0,0],...fist(0,{r:[[1.72,.42,2.65],[-.2,.1,0]],l:[[1.72,.42,2.65],[-.2,.1,0]]})},'io'],
 [4.46,{waist:[.12,0,0,[0,.02,.05]],chest:[.06,0,0],...fist(0,{r:[[1.66,.80,1.25],[-.1,.1,0]],l:[[1.66,.80,1.10],[-.1,.1,0]]}),jaw:[0,0,0,[0,0,0]],head:[0,0,0],fire:.3},'io'],
 [4.82,{waist:[-.03,0,0],chest:[-.02,0,0]},'io']])};
// The Celestial Authority: its wheels turn into one another until they are one wheel, it lies down in it, and the wheel goes over whoever is in its way. The face never turns.
BIG.authority={s:5.4,fine:226,slow:18,edge:['root',[0,2.55,-.4],[0,.35,-.4]],edge2:['ring3',[0,2.55,-.32],[0,4.6,-.32]],edge3:['head',[0,2.5,.3],[0,2.5,.6]],add(t,o){
  const pi=Math.PI,k=Math.min(1,Math.max(0,(t-.35)/.85)),m=1-Math.min(1,Math.max(0,(t-4.35)/.75)),e=k*k*(3-2*k)*m*m*(3-2*m);
  // rolling: slowly at first, fast through them, and back
  const roll=t<1.15?1.4*Math.pow(Math.max(0,(t-.45)/.7),2)*.7:t<2.0?.98+9.5*(t-1.15):t<2.35?9.05+9.5*(t-2.0)*(1-(t-2.0)/.7):t<3.2?11.54-12*Math.pow((t-2.35)/.85,1.6)*.85:1.34*Math.max(0,1-(t-3.2)/1.4);
  o.wheel=[e,roll,t]; // see sculpted.js: the three turn into one plane, the way it goes
  more(o,'root',[0,0,0,0,.04*S(t*2)*(1-e),0]);
  for(let i=0;i<6;i++){const s=i%2?1:-1;more(o,'w'+i,[0,s*(-.30*e),s*(.06*S(t*4-(i>>1)*.8)-.25*span(2.6,2.95,3.25,3.4,t))])}
 },keys:whole(5.4,[
 [.40,{root:[-.08,0,0,[0,.18,-.10]],head:[-.10,0,0],jaw:[0,.12,0,[.10,0,.12]],fire:1},'io'],
 [1.10,{root:[-.10,.10,0,[0,.10,-.20]],head:[.05,-.1,0],jaw:[0,.03,0,[.02,0,.02]],fire:1.4},'io'],
 [2.0,{root:[.06,.10,0,[0,0,0]],head:[.05,-.1,0]},'io'],
 [2.55,{root:[-.04,0,0,[0,.10,-.05]],head:[0,0,0],fire:1.6},'io'],
 [3.0,{root:[-.10,0,0,[0,.55,-.10]],head:[-.10,0,0],jaw:[0,.16,0,[.14,0,.16]],fire:2.4},'io'],
 [3.18,{root:[-.12,0,0,[0,.62,-.12]]},'io'],
 [3.32,{root:[.10,0,0,[0,-.10,.25]],head:[.20,0,0],jaw:[0,.03,0,[.02,0,.02]],fire:2},'in'],
 [3.80,{root:[.12,0,0,[0,-.12,.22]],head:[.18,0,0]},'out'],
 [4.6,{root:[0,0,0,[0,.05,0]],head:[0,0,0],jaw:[0,0,0],fire:.4},'io']])};
// The Wave That Eats the Stars: the sea goes out before it comes in. It draws back and up, higher than it ever stands, hangs there, and breaks over them.
const surf=HAND({r:[-1.08,.42,.80],l:[1.08,.42,.80]});
BIG.starwave={s:5.0,fine:206,slow:18,edge:['lip',[0,3.9,.9],[0,3.5,1.5]],edge2:['crest',[0,4.2,-.6],[0,4.4,.2]],edge3:['head',[0,1.7,1.2],[0,1.7,1.6]],add(t,o){
  const g=span(.6,1.2,1.9,2.1,t),q=S(t*40);more(o,'crest',[.03*S(t*3.1)+.006*g*q,0,.02*S(t*2.2)]);more(o,'lip',[.05*S(t*3.1-.9)+.012*g*q,0,.03*S(t*2.2-.7)]);more(o,'neck',[0,.04*S(t*2.7),0])
 },keys:whole(5.0,[
 // out
 [.45,{root:[0,0,0,[0,0,-.35]],waist:[-.10,0,0],crest:[-.12,0,0],lip:[-.20,0,0],chest:[.10,0,0],neck:[.05,0,0],jaw:[.15,0,0],...surf(0,{r:[[1.20,.30,1.35],[-.2,.1,.1]],l:[[1.20,.30,1.35],[-.2,.1,.1]]}),fire:.7},'io'],
 [1.05,{root:[0,0,0,[0,0,-.95]],waist:[-.20,0,0],crest:[-.24,0,0],lip:[-.38,0,0],chest:[-.05,0,0],neck:[-.10,0,0],jaw:[.35,0,0],...surf(0,{r:[[1.35,.55,.55],[.1,.1,.2]],l:[[1.35,.55,.55],[.1,.1,.2]]}),fire:1.4},'io'],
 // up
 [1.60,{root:[0,0,0,[0,.10,-1.05]],waist:[-.28,0,0],crest:[-.36,0,0],lip:[-.56,0,0],chest:[-.12,0,0],neck:[-.22,0,0],head:[-.05,0,0],jaw:[.70,0,0],...surf(0,{r:[[1.65,2.10,.30],[1.0,0,.4]],l:[[1.65,2.10,.30],[1.0,0,.4]]}),fire:2.4},'io'],
 [1.84,{root:[0,0,0,[0,.14,-1.05]],waist:[-.29,0,0],crest:[-.38,0,0],lip:[-.60,0,0]},'io'],
 // and over
 [2.12,{root:[0,0,0,[0,.10,.35]],waist:[.02,0,0],crest:[.10,0,0],lip:[.25,0,0],chest:[.10,0,0],...surf(0,{r:[[1.30,2.20,1.55],[.6,0,.2]],l:[[1.30,2.20,1.55],[.6,0,.2]]})},'in'],
 [2.36,{root:[0,0,0,[0,-.05,1.55]],waist:[.20,0,0],crest:[.44,0,0],lip:[.38,0,0],chest:[.22,0,0],neck:[-.15,0,0],jaw:[1.0,0,0],...surf(0,{r:[[1.10,.45,2.20],[-.3,.1,0]],l:[[1.10,.45,2.20],[-.3,.1,0]]}),fire:2.0},'lin'],
 [2.62,{root:[0,0,0,[0,-.22,2.0]],waist:[.24,0,0],crest:[.54,0,0],lip:[.50,0,0],jaw:[.05,0,0]},'out'],
 // the pull back out
 [3.00,{root:[0,0,0,[0,-.12,1.75]],waist:[.10,0,0],crest:[.30,0,0],lip:[.30,0,0],...surf(0,{r:[[1.15,.32,1.85],[-.3,.1,0]],l:[[1.15,.32,1.85],[-.3,.1,0]]}),fire:1.2},'io'],
 [3.70,{root:[0,0,0,[0,0,.10]],waist:[-.05,0,0],crest:[-.08,0,0],lip:[-.10,0,0],chest:[0,0,0],neck:[0,0,0],...surf(0,{r:[[1.10,.40,1.0]],l:[[1.10,.40,1.0]]}),fire:.5},'io'],
 [4.4,{waist:[.02,0,0],crest:[.03,0,0],lip:[.03,0,0],fire:.2},'io']])};
// The Deep Lantern: every arm it has goes out at once.
BIG.deeplantern={s:5.0,fine:206,slow:18,edge:['head',[0,1.70,.55],[0,2.35,.85]],edge2:['u13',[-.55,.35,1.0],[-.6,.1,1.1]],edge3:['u0',[.55,.35,1.0],[.6,.1,1.1]],add(t,o){
  // each arm: how far out, how far up, curled; front ones reach furthest
  const K=(t,...p)=>{for(let i=1;i<p.length;i++)if(t<=p[i][0]){const a=p[i-1],b=p[i],u=(t-a[0])/(b[0]-a[0]),e=u*u*(3-2*u);return a[1]+(b[1]-a[1])*e}return p[p.length-1][1]};
  for(let i=0;i<14;i++){const a=.62+i/13*5.043,c=Math.cos(a),s=S(a),t2=t-.02*(i%5),fr=Math.max(0,c);
   const out=K(t2,[0,0],[.55,-.42],[.80,-.50],[1.02,.95],[1.35,.85],[1.75,1.25],[2.25,1.45],[2.62,1.60],[2.80,.30],[3.3,.25],[4.2,.05],[5,0]),tip=K(t2,[0,0],[.55,.75],[.80,.90],[1.06,-.35],[1.35,.20],[1.75,-.55],[2.62,-.70],[2.82,.25],[3.3,.15],[4.2,0],[5,0]),fw=K(t2,[0,0],[.80,.15],[1.02,-.55],[1.75,-.45],[2.62,.10],[2.80,-.85],[3.3,-.7],[4.2,-.1],[5,0]);
   const w=.10*S(t*2.6+i*.9),x=out+w;more(o,'t'+i,[-c*x*(.55+.45*Math.abs(c))+fw*(.35+fr*.65),0,s*x]);more(o,'u'+i,[-c*(tip+w*1.3),0,s*(tip+w*1.3)])}
  const cry=span(1.75,1.95,2.45,2.62,t);more(o,'head',[.012*cry*S(t*50),0,.012*cry*S(t*43)])
 },keys:whole(5.0,[
 [.55,{root:[0,0,0,[0,.35,-.30]],head:[-.22,0,0],jaw:[.10,0,0],fire:.8},'io'],
 [.82,{root:[0,0,0,[0,.42,-.40]],head:[-.28,0,0],fire:1.2},'io'],
 [1.02,{root:[0,0,0,[0,.10,.65]],head:[.38,0,0],jaw:[.45,0,0]},'in'],
 [1.30,{root:[0,0,0,[0,.05,.70]],head:[.34,0,0]},'out'],
 [1.78,{root:[0,0,0,[0,.85,.20]],head:[-.05,0,0],jaw:[.25,0,0],fire:1.8},'io'],
 [1.95,{root:[0,0,0,[0,1.0,.15]],head:[-.10,0,0],jaw:[.95,0,0],fire:3.2},'out'],
 [2.60,{root:[0,0,0,[0,1.20,.0]],head:[-.20,0,0],jaw:[1.0,0,0],fire:3.0},'io'],
 [2.80,{root:[0,0,0,[0,-.10,.75]],head:[.46,0,0],jaw:[.30,0,0],fire:1.6},'in'],
 [3.20,{root:[0,0,0,[0,-.14,.75]],head:[.48,0,0]},'out'],
 [4.1,{root:[0,0,0,[0,.10,0]],head:[0,0,0],jaw:[0,0,0],fire:.3},'io']])};
// The First Existence: it raises one hand, and lowers it. That is all it does. The weight comes down in three steps, as if it were asking each time whether that is enough.
const calm=HAND({r:[-.74,2.13,.82],l:[.74,2.12,.72],rb:[-.92,1.22,.34],lb:[.92,1.22,.34]});
BIG.first={s:6.0,fine:230,slow:20,edge:['ha_r',[-.74,2.05,1.02],[-.70,1.95,1.45]],edge2:['ha_l',[.74,2.05,.92],[.70,1.95,1.35]],edge3:['halo',[0,3.0,-.55],[0,4.2,-.55]],add(t,o){
  const g=span(1.5,1.9,3.3,3.45,t),k=span(.2,1.2,4.6,5.8,t);more(o,'halo',[0,0,.10*t*k+.55*Math.max(0,Math.min(1,(t-1.2)/2.2)),0,.03*S(t*1.3)]);more(o,'neck',[.015*S(t*1.7),.03*S(t*1.1),.02*S(t*1.4)]);more(o,'ha_r',[.010*g*S(t*31),0,0]);more(o,'chest',[.004*g*S(t*37),0,0])
 },keys:whole(6.0,[
 [.60,{waist:[-.03,.04,0],chest:[-.05,.04,0],neck:[-.10,0,0],head:[-.06,0,.06],...calm(0,{r:[[.60,1.75,1.05],[.5,.2,-.6]],l:[[.60,1.75,1.05],[.5,.2,-.6]],rb:[[.85,1.05,.60],[.4,.2,-.6]],lb:[[.85,1.05,.60],[.4,.2,-.6]]}),fire:.5},'io'],
 // it raises its hand
 [1.45,{waist:[-.08,-.16,.04],chest:[-.12,-.14,.06],neck:[-.10,.18,0],head:[.02,.10,.10],...calm(-.1,{r:[[.62,4.15,.95],[.75,.05,0]],l:[[1.30,1.95,.45],[.2,-.2,.5]],rb:[[1.25,1.35,.20],[.1,-.3,.5]],lb:[[1.25,1.35,.20],[.1,-.3,.5]]}),jaw_l:[0,.25,.06,[.03,0,0]],jaw_r:[0,-.25,-.06,[-.03,0,0]],fire:1.4},'io'],
 [1.72,{waist:[-.08,-.17,.04],chest:[-.12,-.15,.06]},'io'],
 // once
 [2.00,{waist:[.02,-.04,.02],chest:[.02,-.03,.02],neck:[.06,.05,0],head:[.10,.03,.04],...calm(0,{r:[[.55,3.10,1.55],[.05,.05,0]]}),fire:1.8},'in'],
 [2.52,{waist:[.03,-.03,.02],chest:[.03,-.02,.02],...calm(0,{r:[[.55,3.02,1.57],[.05,.05,0]]})},'io'],
 // twice
 [2.74,{waist:[.09,.04,0],chest:[.10,.05,0],neck:[.10,0,0],head:[.14,0,0],...calm(0,{r:[[.50,2.30,1.75],[-.02,.05,0]]}),jaw_l:[0,.45,.10,[.05,0,0]],jaw_r:[0,-.45,-.10,[-.05,0,0]],fire:2.4},'in'],
 [3.28,{waist:[.10,.05,0],chest:[.11,.06,0],...calm(0,{r:[[.50,2.36,1.75],[.05,.05,0]]})},'io'],
 // and down
 [3.46,{waist:[.34,.12,0],chest:[.32,.12,0],neck:[.20,0,0],head:[.18,0,0],...calm(.1,{r:[[.45,.75,2.05],[-.08,.05,0]],l:[[1.40,1.60,.10],[.1,-.2,.6]],rb:[[1.30,1.05,.05],[0,-.2,.5]],lb:[[1.30,1.05,.05],[0,-.2,.5]]}),jaw_l:[0,.95,.20,[.10,0,0]],jaw_r:[0,-.95,-.20,[-.10,0,0]],fire:3.2},'in'],
 [4.15,{waist:[.36,.12,0],chest:[.34,.12,0],...calm(.1,{r:[[.45,.66,2.05],[-.08,.05,0]]}),fire:2.0},'out'],
 // it takes its hand away
 [5.05,{waist:[.02,0,0],chest:[.02,0,0],neck:[0,0,0],head:[.04,0,.05],jaw_l:[0,.1,.02],jaw_r:[0,-.1,-.02],...calm(0,{r:[[.78,2.30,.90],[.3,.1,0]],l:[[.78,2.15,.75]],rb:[[.95,1.25,.36]],lb:[[.95,1.25,.36]]}),fire:.4},'io']])};
// The Great Devourer, remembered: the beast it was before it was anything's end. It sinks on its haunches (-1.05), leaps (-1.45), and has them under both fore feet;
// it bites, and shakes what it holds as a dog does a rat; then it tears itself loose, upwards, and stands over what is left.
BIG.devourer_foe={s:5.0,fine:230,slow:20,edge:['ha_r',[-.80,.30,1.25],[-.80,.10,1.75]],edge2:['head',[0,3.10,1.12],[0,2.94,1.95]],edge3:['ha_l',[.80,.30,1.25],[.80,.10,1.75]],add(t,o){
  const w=span(.1,.6,4.4,4.9,t),sh=span(1.98,2.06,2.62,2.72,t),q=S((t-1.98)*21);
  for(let i=0;i<4;i++)more(o,'ta'+i,[.06*w*S(t*2.4-i*.9),(.12+.05*i)*w*S(t*3.0-i*.85),0,0,0,0]);
  if(sh>0){more(o,'head',[0,.34*sh*q,.30*sh*S((t-1.98)*21-.5),0,0,0]);more(o,'neck',[0,.24*sh*q,.08*sh*q,.10*sh*q,0,0]);more(o,'chest',[0,.10*sh*S((t-1.98)*21+.5),0,0,0,0])}
  const g=span(.45,.8,.98,1.08,t);if(g>0)more(o,'jaw',[.05*g*S(t*57),0,0,0,0,0])
 },keys:whole(5.0,[
 // down on its haunches, the head low, growling
 [.55,{waist:[.10,0,0,[0,-.16,-.10]],chest:[.12,0,0],neck:[.26,0,0,[0,-.06,.06]],head:[-.24,0,0],jaw:[-.10,0,0],...hands([0,0,-.10],[0,0,.04]),fire:.5},'io'],
 [1.02,{waist:[.16,0,0,[0,-.30,-.26]],chest:[.14,0,0],neck:[.22,0,0,[0,-.10,-.10]],head:[-.26,0,0],jaw:[-.20,0,0],...hands([0,0,-.24],[0,0,-.16]),fire:1.0},'io'],
 // it leaps: long, both fore feet before it, everything open
 [1.18,{waist:[-.26,0,0,[0,.16,.10]],chest:[-.18,0,0],neck:[.02,0,0,[0,.06,.16]],head:[-.30,0,0],jaw:[.30,0,0],...hands([.10,1.30,.55],[-.10,1.42,.50]),fire:1.4},'out'],
 [1.34,{waist:[-.10,0,0,[0,.14,.16]],chest:[-.04,0,0],neck:[.10,0,0,[0,.04,.22]],head:[-.30,0,0],jaw:[.40,0,0],...hands([.12,1.10,.85],[-.12,1.20,.80])},'lin'],
 // and is on them
 [1.46,{waist:[.24,0,0,[0,-.20,.20]],chest:[.16,0,0],neck:[.16,0,0,[0,-.02,.20]],head:[-.24,0,0],jaw:[.40,0,0],...hands([.20,.02,.60],[-.20,.02,.60]),fire:1.6},'in'],
 [1.62,{waist:[.20,0,0,[0,-.14,.18]],chest:[.12,0,0],neck:[.0,0,0,[0,.10,.10]],head:[-.34,0,0],jaw:[.44,0,0]},'out'],
 // the jaws
 [1.82,{waist:[.18,0,0,[0,-.08,.12]],chest:[.06,0,0],neck:[-.22,0,0,[0,.20,.04]],head:[-.30,0,0],jaw:[.50,0,0],...hands([.20,.0,.60],[-.20,.0,.60])},'io'],
 [1.94,{waist:[.34,0,0,[0,-.20,.22]],chest:[.28,0,0],neck:[.52,0,0,[0,-.10,.30]],head:[.10,0,0,[0,0,.10]],jaw:[-.50,0,0],fire:1.4},'in'],
 [2.66,{waist:[.34,0,0,[0,-.20,.20]],chest:[.28,0,0],neck:[.54,0,0,[0,-.10,.28]],head:[.12,0,0,[0,0,.10]],jaw:[-.52,0,0],...hands([.20,.0,.60],[-.20,.0,.60])},'lin'],
 [2.80,{waist:[.38,0,0,[0,-.26,.14]],chest:[.32,0,0],neck:[.60,0,0,[0,-.12,.18]],head:[.16,0,0,[0,0,.06]],jaw:[-.52,0,0]},'io'],
 // up, with all of it
 [2.96,{waist:[-.30,0,0,[0,.14,.0]],chest:[-.26,0,0],neck:[-.30,.10,0,[0,.24,.10]],head:[-.50,.16,.10,[0,.04,.06]],jaw:[.30,0,0],...hands([.10,.30,.50],[-.16,.05,.60]),fire:2.2},'in'],
 [3.30,{waist:[-.34,0,0,[0,.16,-.04]],chest:[-.30,0,0],neck:[-.40,.06,0,[0,.24,.10]],head:[-.60,.10,.06,[0,.04,.04]],jaw:[.44,0,0],...hands([.10,.10,.40],[-.10,.0,.44]),fire:2.4},'out'],
 [3.90,{waist:[-.20,0,0,[0,.08,.0]],chest:[-.16,0,0],neck:[-.10,0,0,[0,.14,.08]],head:[-.30,0,0],jaw:[.10,0,0],...hands([.0,0,.16],[0,0,.20]),fire:1.0},'io'],
 [4.45,{waist:[-.02,0,0,[0,.0,.02]],chest:[.0,0,0],neck:[.06,0,0],head:[-.06,0,0],jaw:[-.12,0,0],...hands([0,0,0],[0,0,0]),fire:.2},'io']])};
export function bigTimes(n){const B=BIG[n],H=240,N=Math.round(B.s*H),P=[];if(!B?.fine)return null;for(let i=0;i<=N;i++)P.push(bigPose(n,i/H));const v=[];for(let i=0;i<N;i++){let m=0;for(const b in P[i]){if(b==='fire'||b==='dig'||/^rock/.test(b)||b==='swell'||b==='loose'||b==='grow')continue;const p=P[i][b],q=P[i+1][b]||p,f=/^(foot|paw|bah|iron)/.test(b),w=f?.6:ARM[b]??.35;m+=Math.hypot(...[0,1,2].map(k=>(q[k]||0)-(p[k]||0)))*w+(f?0:Math.hypot(...[3,4,5].map(k=>(q[k]||0)-(p[k]||0))))}v.push(m*H)}
 const sm=v.map((_,i)=>{let a=0,c=0;for(let j=Math.max(0,i-7);j<=Math.min(N-1,i+7);j++){a+=v[j];c++}return a/c});
 const make=k=>{const T=[0];let c=0;for(let i=0;i<N;i++){c+=Math.min(60,Math.max(B.slow||15,k*sm[i]))/H;if(c>=1){c-=1;T.push((i+1)/H)}}if(B.s-T[T.length-1]<.012)T.pop();T.push(B.s);return T};let a=.1,b=60;for(let i=0;i<30;i++){const m=(a+b)/2;if(make(m).length>B.fine)b=m;else a=m}return make(a).map(x=>Math.round(x*1000)/1000)}
