// Chapter 1: the road from the town gate through the forest and up the stair to the unrung bell.
const MAPAT=[[150,600],[330,520],[520,590],[720,520],[900,610],[1080,500],[900,360],[640,250]];
const mpPine=(g,r,x,y,s,c)=>{cel(g,poly([[x-5*s,y],[x-4*s,y-30*s],[x+4*s,y-30*s],[x+5*s,y]]),'#3c2820',{lw:.5});for(let k=0;k<4;k++){const w=(44-k*9)*s,Y=y-(18+k*24)*s;cel(g,spl([[x-w,Y,1],[x-w*.4,Y-7*s],[x,Y-2*s],[x+w*.4,Y-7*s],[x+w,Y,1],[x+w*.35,Y-24*s],[x,Y-40*s,1],[x-w*.35,Y-24*s]]),c,{lw:.5,grad:linG(g,x-w,Y-36*s,x+w,Y,[[0,light(c,.32)],[.5,c],[1,shade(c,.6)]])})}};
const mpMaple=(g,r,x,y,s,c)=>{cel(g,spl([[x-7*s,y,1],[x-4*s,y-44*s],[x-16*s,y-80*s],[x+2*s,y-60*s],[x+18*s,y-82*s],[x+6*s,y-40*s],[x+9*s,y,1]]),'#40282c',{lw:.6});for(let i=0;i<44;i++){const a=r()*6.3,d=Math.sqrt(r())*46*s,X=x+Math.cos(a)*d*1.25,Y=y-88*s+Math.sin(a)*d*.8;cel(g,ell(X,Y,14*s,11*s),mix(c,Y<y-94*s?'#ffc890':'#30101c',.1+r()*.35),{lw:.25})}};
function mpRoad(){return eScene([[0,'#080a1c'],[.45,'#242a54'],[.75,'#3c3050'],[1,'#0c0c18']],(g,r)=>{eStars(g,r,200,420);eMoon(g,300,50,72,'#dcd8ec');eHills(g,r,300,['#343c6c','#2a3058','#20264a'],230);
 // the great mountain that carries the stair
 cel(g,spl([[330,520,1],[430,380],[520,300],[560,262],[720,256],[780,300],[900,330],[1010,380],[1120,470],[1240,560,1]]),'#3c3c5c',{grad:linG(g,420,230,980,560,[[0,'#6c6c94'],[.45,'#3e3e62'],[1,'#1c1c34']]),fn:g=>{for(let i=0;i<60;i++){const x=380+r()*820,y=280+r()*260;g.fillStyle=`rgba(${i%2?'150,150,200,.10':'8,8,24,.18'})`;g.fill(poly([[x,y],[x+20+r()*50,y+14+r()*30],[x-10+r()*20,y+50+r()*40]]))}}});
 for(let i=0;i<9;i++){g.globalAlpha=.13;g.fillStyle='#b0b8e4';g.fill(ell(200+r()*1200,380+r()*90,160+r()*160,15+r()*14));g.globalAlpha=1}
 // near land
 g.fillStyle=linG(g,0,440,0,820,[[0,'#2c3c44'],[.5,'#1c2a30'],[1,'#0a1014']]);g.fill(spl([[-220,500,1],[60,470],[340,460],[620,480],[860,460],[1100,440],[1400,470],[1820,440,1],[1820,820,1],[-220,820,1]]));for(let i=0;i<340;i++){const x=-190+r()*1980,y=490+r()*310;stroke(g,[[x,y],[x+r()*5,y-8],[x+r()*12-6,y-16]],4,['#2c4844','#3c5c50','#223a3c'][i%3],{end:.4})}
 const road=(pts,w)=>{for(const[c,k]of[['#12101a',w+10],['#6c5e58',w],['rgba(255,226,190,.16)',w*.45]]){g.strokeStyle=c;g.lineWidth=k;g.lineCap='round';g.stroke(spl(pts,false))}};
 // far trees, then road, then what stands beside it
 const T=[];for(let i=0;i<64;i++)T.push([560+r()*720,466+r()*60,.5+r()*.3]);T.sort((a,b)=>a[1]-b[1]);for(const[x,y,s]of T)mpPine(g,r,x,y,s,['#24483c','#1e3c38','#2c5444'][Math.floor(x)%3]);
 road([[-220,650],[0,640],[150,622],[240,560],[330,540],[430,590],[520,612],[620,570],[720,542],[810,590],[900,632],[1020,590],[1080,522]],34);
 // the long stair
 const st=[[1080,510],[1040,440],[970,400],[900,376],[800,350],[740,310],[700,276],[640,262]];for(let i=0;i<st.length-1;i++){const[a,b]=st[i],[c,d]=st[i+1],n=11;for(let k=0;k<n;k++){const t=k/n,x=lerp(a,c,t),y=lerp(b,d,t),w=(26-i*2);cel(g,poly([[x-w,y-3],[x+w,y-3],[x+w,y+6],[x-w,y+6]]),'#8c8498',{lw:.5,grad:linG(g,x-w,0,x+w,0,[[0,'#b4acc0'],[1,'#544c64']])})}}
 // 1 town gate
 for(const e of[-1,1]){eWood(g,60+e*70-9,470,18,150,'#8c3428',{v:1})}cel(g,spl([[-50,470,1],[60,436],[170,470,1],[150,486],[60,462],[-30,486]]),'#44303c',{});eWood(g,-20,490,160,16,'#8c3428');eLamp(g,8,520,.6);eLamp(g,112,520,.6);
 tStone(g,-220,560,190,60,'#4c4658',.7);
 // 2 maples, 3 blades
 for(const[x,y,s,c]of[[210,500,1,'#a83c2c'],[270,470,.8,'#c05c30'],[410,490,.95,'#983428'],[80,720,1.2,'#8c2c24'],[-60,700,1.4,'#a83c2c'],[440,720,1,'#b04c30']])mpMaple(g,r,x,y,s,c);
 for(let i=0;i<7;i++){const X=560+i*17,Y=650+((i*31)%50);g.save();g.translate(X,Y);g.rotate(((i*13)%9-4)*.07);cel(g,poly([[-4,-60],[0,-72],[4,-60],[5,0],[-5,0]]),'#8c94a8',{lw:.6,grad:gMetal(g,'#8c94a8',-5,0,5,0)});cel(g,poly([[-12,2],[12,2],[12,7],[-12,7]]),'#a07838',{lw:.5});g.restore()}
 // 4 a standing stone with a rope
 eRock(g,655,520,44,96,'#5c5870');stroke(g,[[618,466],[655,480],[694,462]],7,'#d8c498');for(const x of[636,656,676])cel(g,poly([[x-5,474],[x+5,474],[x+2,496],[x-6,492]]),'#f0ead8',{lw:.4});
 // 5 lantern road
 for(const[x,y]of[[800,650],[850,560],[960,660],[1010,560]]){cel(g,poly([[x-4,y],[x-3,y-74],[x+3,y-74],[x+4,y]]),'#4c3428',{lw:.6});eLamp(g,x+14,y-70,.55,'#ffb050');stroke(g,[[x,y-74],[x+16,y-76]],5,'#4c3428')}
 for(const[x,y,s]of[[1160,560,1.3],[1230,620,1.5],[1010,740,1.5],[700,760,1.4],[1330,560,1.4],[1450,600,1.7],[1560,560,1.5],[1180,760,1.7],[1380,740,1.8],[250,770,1.3],[850,790,1.2]])mpPine(g,r,x,y,s,['#2c5444','#24483c'][Math.floor(x)%2]);
 // 6 moonlit clearing, 7 broken torii on the stair
 glow(g,1080,500,90,'#8c70ff',.5);for(const e of[-1,1])cel(g,poly([[900+e*44-5,366],[900+e*40-5,e>0?300:286],[900+e*40+5,e>0?306:286],[900+e*44+5,366]]),'#8c3428',{lw:.7});cel(g,spl([[840,296,1],[880,284],[926,290],[950,306,1],[944,316],[880,298],[844,308]]),'#a83c30',{lw:.7});
 for(let i=0;i<12;i++)glow(g,850+r()*110,330-r()*60,10+r()*12,'#ff7030',.4);
 // 8 the bell tower
 glow(g,640,170,210,'#ffc060',.5);for(const e of[-1,1])eWood(g,640+e*66-8,130,16,130,'#7c2c24',{v:1});eWood(g,560,250,160,14,'#6c4430');eWood(g,566,130,148,12,'#7c2c24');for(const[w,y]of[[124,132],[90,92]])cel(g,spl([[640-w,y,1],[640-w*.4,y-34],[640,y-46],[640+w*.4,y-34],[640+w,y,1],[640,y-14]]),'#3c3450',{grad:linG(g,0,y-46,0,y,[[0,'#7c6c94'],[1,'#241c34']])});gGem(g,640,42,8,'#ffe080');cel(g,spl([[600,232,1],[606,210],[612,166],[626,148],[640,144],[654,148],[668,166],[674,210],[680,232,1],[640,238]]),'#c08c30',{grad:gMetal(g,'#c08c30',600,144,680,232)});gEmblem(g,'star',640,192,14,'#ffe890','#ffc040');
 for(let i=0;i<70;i++){const x=-190+r()*1980,y=100+r()*640;if(i%2)glow(g,x,y,4+r()*5,'#ffd090',.8);else{g.save();g.translate(x,y);g.rotate(r()*6);g.fillStyle=['#c04c30','#e08040','#98302c'][i%3];g.fill(ell(0,0,6,3));g.restore()}}})}
PETS['places/map']='mpRoad()';
function mpStop(e){const[c,g]=mk(128,128);g.LW=2.8;glow(g,64,62,62,e?'#ff4030':'#ffc060',.5);cel(g,ell(64,62,54),'#8c5c24',{grad:gMetal(g,e?'#a02c28':'#a87830',10,8,118,116)});cel(g,ell(64,62,44),'#241824',{lw:.8,grad:radG(g,64,50,50,[[0,e?'#7c2430':'#4c4470'],[1,'#140c18']])});for(let i=0;i<8;i++){const a=i*Math.PI/4;cel(g,ell(64+Math.cos(a)*49,62+Math.sin(a)*49,4),'#ffe8b0',{lw:.5})}if(e)for(const s of[-1,1])cel(g,spl([[64+s*30,20,1],[64+s*54,2,1],[64+s*50,34,1]]),'#e8dcc8',{lw:.7});return c}
PETS['places/stop_0']='mpStop(0)';PETS['places/stop_1']='mpStop(1)';
// The title: the unrung bell on its crag, the lantern town far below, a moon as large as the sky.
function mpTitle(){return eScene([[0,'#070818'],[.4,'#1c1c44'],[.7,'#4c2c50'],[1,'#12080e']],(g,r)=>{eStars(g,r,260,620);
 const X=1080,Y=300;for(const[R,a]of[[620,.28],[430,.4]]){g.globalAlpha=a;g.fillStyle=radG(g,X,Y,R,[[0,'#ffb080'],[.5,'#b04c60'],[1,'rgba(60,20,70,0)']]);g.fillRect(-200,-90,2000,900)}g.globalAlpha=1;
 cel(g,ell(X,Y,262),'#f0c8a4',{lw:.4,grad:radG(g,X-80,Y-90,400,[[0,'#fff4dc'],[.55,'#f0c09c'],[1,'#a8586c']]),fn:g=>{for(let i=0;i<26;i++){const a=r()*6.3,d=Math.sqrt(r())*230,R=10+r()*38;g.fillStyle=`rgba(150,80,90,${.07+r()*.10})`;g.fill(ell(X+Math.cos(a)*d,Y+Math.sin(a)*d,R,R*.86))}}});
 for(let i=0;i<13;i++){g.globalAlpha=.10+r()*.14;g.fillStyle=['#4c3464','#7c4460','#2c2450'][i%3];const x=-100+r()*1800,y=300+r()*160;g.fill(ell(x,y,170+r()*220,9+r()*16));g.globalAlpha=1}
 eHills(g,r,350,['#3c2c54','#2c2246','#1e1836'],250);
 for(let i=0;i<10;i++){g.globalAlpha=.12;g.fillStyle='#e0a0a8';g.fill(ell(-100+r()*1800,500+r()*70,200+r()*200,14+r()*16));g.globalAlpha=1}
 // town lights below
 for(let i=0;i<110;i++){const x=-180+r()*1960,y=590+r()*110;cel(g,poly([[x-15,y],[x-20,y-9],[x,y-20],[x+20,y-9],[x+15,y]]),'#1c1226',{lw:.3});g.fillStyle='#ffc060';g.fillRect(x-7,y-7,5,6);g.fillRect(x+3,y-7,5,6);if(i%3===0)glow(g,x,y-4,26,'#ff9c40',.55)}
 // the crag and the bell tower
 cel(g,spl([[180,840,1],[290,700],[330,590],[410,520],[430,470],[560,452],[700,462],[730,520],[800,600],[840,720],[930,840,1]]),'#241c34',{grad:linG(g,380,440,760,820,[[0,'#5c4460'],[.35,'#2c2240'],[1,'#0c0814']]),fn:g=>{for(let i=0;i<70;i++){const x=230+r()*650,y=480+r()*330;g.fillStyle=i%2?'rgba(230,140,130,.07)':'rgba(0,0,10,.24)';g.fill(poly([[x,y],[x+16+r()*40,y+20+r()*40],[x-12+r()*14,y+60+r()*50]]))}}});
 const x=575;glow(g,x,330,240,'#ffb050',.55);for(const e of[-1,1]){eWood(g,x+e*104-11,250,22,212,'#8c2c24',{v:1});eWood(g,x+e*76-6,262,12,200,'#5c1c1c',{v:1})}eWood(g,x-136,452,272,18,'#7c4c34');eWood(g,x-124,252,248,16,'#a0382c');eWood(g,x-112,278,224,8,'#6c2420');
 for(const[w,y,h]of[[204,256,50],[140,184,42]]){cel(g,spl([[x-w,y-10,1],[x-w*.5,y-h*.8],[x,y-h*1.5],[x+w*.5,y-h*.8],[x+w,y-10,1],[x+w*.9,y+8],[x,y-8],[x-w*.9,y+8]]),'#342c50',{grad:linG(g,0,y-h*1.4,0,y+8,[[0,'#8c6c8c'],[.5,'#3c3058'],[1,'#181028']])});for(let i=-7;i<8;i++){g.strokeStyle='rgba(10,4,20,.45)';g.lineWidth=3;g.stroke(spl([[x+i*w*.05,y-h*1.2],[x+i*w*.12,y-6]],false))}for(const e of[-1,1]){stroke(g,[[x+e*w*.97,y-6],[x+e*w*.97,y+16]],3,'#c8a050');cel(g,spl([[x+e*w*.97-8,y+34,1],[x+e*w*.97,y+15],[x+e*w*.97+8,y+34,1]]),'#d8a840',{lw:.5})}}
 gGem(g,x,110,10,'#ffe080');stroke(g,[[x,268],[x,300]],9,'#5c3c24');cel(g,spl([[x-72,434,1],[x-64,398],[x-56,336],[x-34,302],[x,294],[x+34,302],[x+56,336],[x+64,398],[x+72,434,1],[x,444]]),'#c8902c',{grad:gMetal(g,'#c08828',x-72,294,x+72,434)});for(const y of[338,398])stroke(g,[[x-58,y],[x,y+9],[x+58,y]],5,'#6c4010');gEmblem(g,'star',x,368,22,'#ffecA0','#ffc040');for(const e of[-1,1])eLamp(g,x+e*104,330,.7,'#ffb050');
 // near ledge for the fighters, leaves in the wind
 g.fillStyle=linG(g,0,690,0,820,[[0,'#1c1220'],[1,'#080408']]);g.fill(spl([[-220,770,1],[100,745],[500,735],[800,700],[1200,686],[1820,690,1],[1820,840,1],[-220,840,1]]));
 for(const[X,Y,s,c]of[[1620,700,2.4,'#8c2424'],[-120,770,2,'#6c1c24'],[1770,740,2,'#a03028']])mpMaple(g,r,X,Y,s,c);
 for(let i=0;i<130;i++){const x=-190+r()*1980,y=r()*760,s=.6+r()*1.1;if(i%3===0)glow(g,x,y,5+r()*7,'#ffd090',.8);else{g.save();g.translate(x,y);g.rotate(r()*6.3);g.scale(s,s);g.fillStyle=['#c83c30','#e87840','#8c2430'][i%3];g.beginPath();g.moveTo(-9,0);g.quadraticCurveTo(0,-7,9,0);g.quadraticCurveTo(0,7,-9,0);g.fill();g.restore()}}})}
PETS['places/title']='mpTitle()';
