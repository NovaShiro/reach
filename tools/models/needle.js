// Hoshimi's needle, as long as a spear: a slender blade of pale steel with a gilt eye like a crescent holding a star. Along +y, tip at the top, the
// middle at the origin. M places it. Returns the eye and the tip in the space of the picture.
export function needle(G,H,{M,L=1.75,c}){const{T,V,put,glow,loft,ring,taper,leaf,metalM,shade}=H,PI=Math.PI,S=Math.sin,C=Math.cos,X=V(1,0,0),Z=V(0,0,1),h=L/2,gold=metalM(c.gold),pale=metalM(shade(c.gold,.40,'#ffe0a0')),dim=metalM(shade(c.gold,-.45)),steel=metalM(c.steel),steel2=metalM(shade(c.steel,-.35));
 const P=(geo,m,w)=>put(G,geo.scale(1.3,1,1.3).applyMatrix4(M),m,w),Gl=(geo,col)=>glow(G,geo.scale(1.3,1,1.3).applyMatrix4(M),col),at=(x,y,z)=>V(x,y,z).applyMatrix4(M);
 // the shaft: six facets, fullest above the eye, running out to nothing
 const r=t=>.0275*Math.pow(1-t,.62)*(t<.08?.72+t*3.5:1)+.0006,y0=-h+.34,rows=[];for(let i=0;i<=26;i++){const t=i/26;rows.push([...Array(12)].map((_,k)=>{const a=k/12*2*PI,q=k%2?.84:1.06;return V(S(a)*r(t)*q,y0+(h-y0)*t,C(a)*r(t)*q*.80)}))}P(loft(rows),steel,.0022);
 for(const e of[-1,1]){const g=[];for(let i=0;i<=12;i++){const t=.10+i/12*.55;g.push(V(e*r(t)*.10,y0+(h-y0)*t,r(t)*.84))}P(taper(g,t=>.0026*(1-t*.8),6,2),steel2,0)}
 // a line of small signs that glow down its face
 for(let i=0;i<9;i++){const t=.13+i*.052,y=y0+(h-y0)*t,z=r(t)*.88;Gl(new T.OctahedronGeometry(.0085*(1-i*.05)).scale(.55,1.5,.35).translate(0,y,z),c.glow);Gl(new T.OctahedronGeometry(.0085*(1-i*.05)).scale(.55,1.5,.35).translate(0,y,-z),c.glow)}
 // cuffs and leaves where steel meets gold
 for(const[y,q,w]of[[y0+.015,.030,.0085],[y0+.050,.0275,.0050],[y0+.135,.0285,.0050]])P(new T.TorusGeometry(q,w,9,28).rotateX(PI/2).scale(1,1,.86).translate(0,y,0),w>.006?gold:pale,.0013);
 for(let i=0;i<6;i++){const a=i/6*2*PI+.26,d=V(S(a),0,C(a));P(leaf(V(d.x*.026,y0+.055,d.z*.022),V(d.x*.10,1,d.z*.10).normalize(),i%2?.085:.125,.0125,d,{keel:.5,bend:.006}),i%2?pale:gold,.0013)}
 // the eye: two bowed arms, an inner lip, and a star held in the crescent under them
 const ey=y0-.150;for(const e of[-1,1]){const b=[...Array(15)].map((_,i)=>{const t=i/14;return V(e*(.012+.052*Math.pow(S(PI*(.04+t*.92)),.80)),y0+.020-t*.330,0)});P(taper(b,t=>.0148-.004*Math.abs(t-.4),10,2,.72),gold,.0018);P(taper(b.map(p=>V(p.x-e*.013,p.y,.004)),()=>.0036,7,2),pale,.0008);for(let i=0;i<4;i++){const p=b[3+i*2];P(leaf(p.clone().add(V(e*.010,0,0)),V(e*(.7-i*.12),-.55-i*.10,0).normalize(),.052+.010*(i%2),.0110,Z,{keel:.5,bend:-.010}),i%2?gold:pale,.0012)}}
 const cy=y0-.385,cr=[...Array(23)].map((_,i)=>{const a=PI*.80+i/22*PI*1.40+PI*.0;return V(C(a-PI*0)*0,0,0)&&V(S((i/22-.5)*PI*1.44)*.096,cy-C((i/22-.5)*PI*1.44)*.096+.040,0)});P(taper(cr,t=>.0175*Math.pow(S(PI*Math.min(.999,.02+t*.96)),.85)+.0008,10,2,.62),gold,.0018);P(taper(cr.slice(3,20).map(p=>V(p.x*.90,(p.y-cy-.040)*.90+cy+.040,.006)),()=>.0028,6,2),pale,0);
 for(let i=0;i<8;i++){const a=i/8*2*PI,l=i%2?.030:.052;P(leaf(V(S(a)*.006,cy+.042+C(a)*.006,.004),V(S(a),C(a),0),l,.0085,Z,{keel:.6}),i%2?gold:pale,.0011)}Gl(new T.SphereGeometry(.0135,14,10).scale(1,1,.7).translate(0,cy+.042,.010),c.glow);
 for(const[x,q,w]of[[-.060,.085,0],[0,.125,1],[.060,.085,2]]){const n=6,b=V(x,cy-.050+Math.abs(x)*.35,0);for(let i=0;i<n;i++)P(new T.TorusGeometry(.0062,.0020,5,10).rotateY(i%2?PI/2:0).translate(b.x,b.y-i*q/n,0),dim,0);P(new T.OctahedronGeometry(.0135).scale(.8,1.7,.5).translate(b.x,b.y-q-.012,0),w===1?gold:pale,.0012);Gl(new T.SphereGeometry(.0055,8,6).translate(b.x,b.y-q-.012,.006),c.glow)}
 return{eye:at(0,ey,0),tip:at(0,h,0)}}
