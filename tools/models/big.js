// The great blows of the carved bosses, written pose by pose. BIG.name: s seconds long; keys [when, {bone:[x,y,z,[shift]]}, easing]. A bone that a pose leaves out keeps what it had.
// foot_r / foot_l say where a foot stands, [across, up, forward, heel up]: hip and knee follow, so a planted foot stays planted while the body moves.
// fire: how hard the furnace burns. edge: the part of the body that cuts, [bone, inner, tip], for the trail it leaves.
export const BIG={};
const E={io:u=>u*u*(3-2*u),in:u=>u*u*u,out:u=>1-(1-u)**3,lin:u=>u,back:u=>1+2.2*(u-1)**3+1.2*(u-1)**2};
// Limbs follow the body a moment late: the further from the middle, the later.
const LATE={hips:0,waist:.01,chest:.025,neck:.05,head:.06,jaw:.03,up_r:.02,fo_r:.04,ha_r:.055,up_l:.035,fo_l:.055,ha_l:.075,neck2:.055,wf_r:.05,wf_l:.05,ta0:.03,ta1:.07,ta2:.11,ta3:.15};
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
  // the pulls: each one deeper than the last. First the breast fills and the neck is drawn back, then the wings follow and press the air in
  let pull=0,fan=0;for(let i=0;i<4;i++){const s=.80+i*.56,k=.55+.15*i;pull+=k*span(s,s+.25,s+.30,s+.58,t);fan+=k*span(s+.08,s+.34,s+.38,s+.64,t)}
  more(o,'waist',[-.07*pull,0,0,0,.09*pull,-.16*pull]);more(o,'chest',[-.13*pull,0,0]);more(o,'neck',[-.22*pull,.05*S(t*3.6)*Math.min(1,fan+pull),0]);more(o,'neck2',[-.12*pull,0,0]);more(o,'head',[.44*pull,0,.05*S(t*3.6+1)*Math.min(1,pull+fan)]);
  both('wi_',[0,-.62*fan,-.34*fan]);both('wf_',[0,-.20*fan,.42*fan]);
  for(const a of['r','l'])for(let i=0;i<5;i++)more(o,'f'+i+'_'+a,[.22*pull,0,0]);
  // the tail winds up with every pull and lashes when it lets go
  const w=span(.05,.4,7.2,7.7,t),hard=1+.9*span(5.0,5.2,6.6,7.0,t)+.4*pull;for(let i=0;i<4;i++)more(o,'ta'+i,[(.07*S(t*5.0-i*.9)+.08*pull)*w,(.13+.05*i)*w*hard*S(t*4.2-i*.85),0]);
  // the pull shakes it, what it holds in its mouth shakes it harder, the beam hardest of all
  const tr=.35*span(1.8,2.9,3.1,3.25,t)+.75*span(4.10,4.80,4.94,5.02,t)+span(5.08,5.16,6.60,6.90,t);
  if(tr>0){const q=S(t*61),u=S(t*47+1);more(o,'waist',[0,0,.008*tr*u,0,.012*tr*q,0]);more(o,'chest',[.018*tr*q,.014*tr*u,0]);more(o,'neck2',[.020*tr*u,.016*tr*q,0]);more(o,'head',[.018*tr*q,.018*tr*u,0]);more(o,'jaw',[.05*tr*u,0,0]);both('wf_',[0,.05*tr*q,.10*tr*u])}
  // spent, it heaves for breath
  const br=span(6.95,7.1,7.3,7.75,t)*S((t-6.95)*2*PI*1.7);more(o,'chest',[-.05*br,0,0]);more(o,'neck',[.07*br,0,0]);more(o,'waist',[0,0,0,0,.05*br,0]);
  o.jaw[0]=Math.max(-.03,Math.min(.98,o.jaw[0]))-.04-.42*Math.min(1.9,o.fire[0]); // a key says how far the jaws stand open, whatever the fire does: 0 shut, .52 wide, .98 as far as they go
  o.swell=[0,0,.12*pull];
 },keys:whole(7.8,[
 // it goes still and lowers its nose: something has caught light there
 [.45,{waist:[.03,0,0,[0,-.18,-.02]],chest:[.03,0,0],neck:[.16,0,0],neck2:[.04,0,0],head:[-.10,0,0],jaw:[.06,0,0],paw_r:[-.10,0,.20],paw_l:[.12,0,.06],foot_r:[-.06,0,-.05],foot_l:[.06,0,-.12],...wi(.05,.20,.05),fire:.6}],
 // the jaws open, and it breathes in; as the ball grows and drifts away from it, it leans back
 [.90,{waist:[-.04,0,0,[0,-.18,-.02]],chest:[-.05,0,0],neck:[.04,0,0],neck2:[.02,0,0],head:[.08,0,0],jaw:[.52,0,0],...wi(-.08,.52,.2),fire:1.2}],
 [1.90,{waist:[-.10,.03,0,[0,-.16,-.12]],chest:[-.09,.02,0],neck:[-.04,-.03,0],head:[.16,-.02,0],jaw:[.56,0,0],...wi(-.12,.70,.3),fire:1.5}],
 [2.98,{waist:[-.18,0,0,[0,-.12,-.28]],chest:[-.14,0,0],neck:[-.16,0,0],head:[.30,0,0],...wi(-.15,.86,.35),fire:1.8}],
 // a last breath, right back on its haunches
 [3.14,{waist:[-.22,0,0,[0,-.12,-.36]],chest:[-.17,0,0],neck:[-.24,0,0],neck2:[-.05,0,0],head:[.34,0,0],jaw:[.52,0,0],...wi(-.18,.92,.38)},'out'],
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
// The Great Devourer: it stands up over them, the mouth in its breast tears open and breathes in, light, stars and all. It shuts on what it has, holds it for one heartbeat, and gives it back.
const maw=(k,up=0)=>({maw_l:[0,k*.85,-k*.16,[k*.34,up,k*.10]],maw_r:[0,-k*.85,k*.16,[-k*.34,up,k*.10]]}),hands=(r,l)=>({paw_r:r,paw_l:l});
BIG.devourer={s:6.8,fine:250,slow:27,edge:['chest',[0,2.08,.55],[0,3.05,.62]],edge2:['head',[0,3.2,1.7],[0,3.6,1.7]],add(t,o){
  const w=span(.1,.6,6.2,6.7,t),inh=span(1.05,1.35,3.30,3.44,t),out=span(4.16,4.22,4.95,5.35,t);
  for(let i=0;i<4;i++)more(o,'ta'+i,[.09*w*S(t*3.6-i*.9)*(1+out),(.14+.05*i)*w*(1+inh*.6+out)*S(t*(3.0)-i*.85),0]);
  // the breath in comes in three great draughts
  let g=0;for(let i=0;i<3;i++)g+=(.6+.2*i)*span(1.10+i*.72,1.46+i*.72,1.52+i*.72,1.84+i*.72,t);
  more(o,'waist',[-.05*g,0,0,0,.05*g,-.10*g]);more(o,'chest',[-.10*g,0,0]);more(o,'neck',[.12*g,.04*S(t*3)*inh,0]);more(o,'maw_l',[0,.22*g+.05*inh*S(t*31),0,.07*g,0,0]);more(o,'maw_r',[0,-.22*g-.05*inh*S(t*31+1),0,-.07*g,0,0]);more(o,'jaw',[.10*g,0,0]);
  // it can hardly hold it; and the shout shakes it to the tail
  const tr=.30*inh+1.0*span(3.62,4.0,4.04,4.12,t)+1.1*out;if(tr>0){const q=S(t*61),u=S(t*47+1);more(o,'waist',[0,0,.008*tr*u,0,.012*tr*q,0]);more(o,'chest',[.018*tr*q,.014*tr*u,0]);more(o,'neck',[.022*tr*u,.016*tr*q,0]);more(o,'head',[.020*tr*q,.020*tr*u,0]);more(o,'jaw',[.05*tr*u,0,0])}
  o.swell=[0,0,.10*g+.26*span(3.44,3.62,4.08,4.20,t)];
 },keys:whole(6.8,[
 // it sinks, and looks at them
 [.40,{waist:[.08,0,0,[0,-.26,.06]],chest:[.06,0,0],neck:[-.10,0,0],head:[.06,0,0],jaw:[.12,0,0],...maw(-.12),...hands([-.10,0,.05],[.10,0,.05]),fire:.3}],
 // up
 [.88,{waist:[-.56,0,0,[0,.34,.02]],chest:[-.16,0,0],neck:[.26,0,0],head:[.10,0,0],jaw:[.55,0,0],...maw(.35),...hands([-.75,1.75,.30],[.75,2.05,.10]),fire:.9},'out'],
 // the breast tears open
 [1.08,{waist:[-.62,0,0,[0,.38,-.04]],chest:[-.26,0,0],neck:[.10,0,0],head:[-.26,0,0],jaw:[.75,0,0],...maw(1.0),...hands([-1.05,1.95,-.05],[1.05,2.25,-.25]),fire:1.5},'in'],
 // it leans into it, clawing the air toward itself
 [1.60,{waist:[-.50,.04,0,[0,.24,.16]],chest:[-.16,.03,0],neck:[.22,0,0],head:[-.06,0,0],...maw(1.05),...hands([-.70,1.35,.55],[.95,1.75,.25]),fire:1.4}],
 [2.30,{waist:[-.48,-.05,0,[0,.22,.20]],chest:[-.14,-.03,0],neck:[.24,0,0],head:[-.04,0,.05],...maw(1.12),...hands([-.95,1.75,.20],[.70,1.30,.55]),fire:1.6}],
 [3.02,{waist:[-.52,.03,0,[0,.26,.14]],chest:[-.18,.02,0],neck:[.20,0,0],head:[-.10,0,-.05],...maw(1.22),...hands([-.85,1.55,.45],[.95,1.70,.40]),fire:1.8}],
 [3.30,{waist:[-.60,0,0,[0,.36,-.06]],chest:[-.26,0,0],neck:[.06,0,0],head:[-.26,0,0],jaw:[.85,0,0],...maw(1.30),...hands([-1.10,1.95,.05],[1.15,2.15,-.05]),fire:1.9},'out'],
 // shut, and both arms round it
 [3.44,{waist:[-.26,0,0,[0,.02,.22]],chest:[.12,0,0],neck:[.34,0,0],head:[.24,0,0],jaw:[.0,0,0],...maw(-.30),...hands([.35,1.05,.55],[-.30,1.25,.75]),fire:.2},'in'],
 [3.62,{waist:[-.14,0,0,[0,-.16,.04]],chest:[.24,0,0],neck:[.44,0,0],head:[.34,0,0],...maw(-.34),...hands([.55,.95,.35],[-.45,1.15,.55]),fire:.0},'out'],
 [4.04,{waist:[-.10,0,0,[0,-.24,-.10]],chest:[.30,0,0],neck:[.50,0,0],head:[.40,0,0],...maw(-.30),...hands([.60,.88,.25],[-.50,1.08,.45]),fire:.9},'lin'],
 // all of it
 [4.18,{waist:[-.40,0,0,[0,.16,.62]],chest:[-.34,0,0],neck:[-.10,0,0],head:[-.44,0,0],jaw:[.95,0,0],...maw(1.45),...hands([-1.05,1.05,-.45],[1.10,1.25,-.65]),foot_r:[-.10,0,0],foot_l:[.10,0,0],fire:1.9},'in'],
 [4.90,{waist:[-.34,0,0,[0,.10,.40]],chest:[-.30,0,0],neck:[-.06,0,0],head:[-.38,0,0],jaw:[.90,0,0],...maw(1.40),...hands([-1.10,1.15,-.55],[1.15,1.30,-.75]),fire:1.8},'lin'],
 // empty again. It comes down on its hands
 [5.40,{waist:[-.06,0,0,[0,-.10,.16]],chest:[.04,0,0],neck:[.16,0,0],head:[.10,0,0],jaw:[.35,0,0],...maw(.35),...hands([-.15,.10,.15],[.15,.30,.10]),fire:.5}],
 [5.56,{waist:[.12,0,0,[0,-.30,.12]],chest:[.12,0,0],neck:[.22,0,0],head:[.12,0,0],...hands([-.12,0,.10],[.12,0,.08]),...maw(.10),fire:.2},'in'],
 [6.10,{waist:[.06,0,0,[0,-.18,.02]],chest:[.04,0,0],neck:[.08,0,0],head:[.02,0,0],jaw:[.25,0,0],...maw(.18)}]])};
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
export function bigTimes(n){const B=BIG[n],H=240,N=Math.round(B.s*H),P=[];if(!B?.fine)return null;for(let i=0;i<=N;i++)P.push(bigPose(n,i/H));const v=[];for(let i=0;i<N;i++){let m=0;for(const b in P[i]){if(b==='fire'||b==='dig'||b==='swell'||b==='loose'||b==='grow')continue;const p=P[i][b],q=P[i+1][b]||p,f=/^(foot|paw)/.test(b),w=f?.6:ARM[b]??.35;m+=Math.hypot(...[0,1,2].map(k=>(q[k]||0)-(p[k]||0)))*w+(f?0:Math.hypot(...[3,4,5].map(k=>(q[k]||0)-(p[k]||0))))}v.push(m*H)}
 const sm=v.map((_,i)=>{let a=0,c=0;for(let j=Math.max(0,i-7);j<=Math.min(N-1,i+7);j++){a+=v[j];c++}return a/c});
 const make=k=>{const T=[0];let c=0;for(let i=0;i<N;i++){c+=Math.min(60,Math.max(B.slow||15,k*sm[i]))/H;if(c>=1){c-=1;T.push((i+1)/H)}}if(B.s-T[T.length-1]<.012)T.pop();T.push(B.s);return T};let a=.1,b=60;for(let i=0;i<30;i++){const m=(a+b)/2;if(make(m).length>B.fine)b=m;else a=m}return make(a).map(x=>Math.round(x*1000)/1000)}
