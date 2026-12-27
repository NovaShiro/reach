// Paints everything at Q times its written size. The drawing code keeps its own coordinates.
// Load after lib.js; set window.Q before painting.
window.Q=1;{const P=CanvasRenderingContext2D.prototype,D=k=>Object.getOwnPropertyDescriptor(P,k);
window.mk=function(w,h){const q=window.Q,c=document.createElement('canvas');c.width=Math.round(w*q);c.height=Math.round(h*q);const g=c.getContext('2d');g.LW=3;c._q=q;
 Object.defineProperty(c,'width',{get:()=>w});Object.defineProperty(c,'height',{get:()=>h});P.scale.call(g,q,q);
 g.drawImage=(i,...a)=>{const s=i._q||1;if(a.length===2)a.push(i.width,i.height);else if(a.length===8)for(let k=0;k<4;k++)a[k]*=s;P.drawImage.call(g,i,...a)};
 for(const k of['shadowBlur','shadowOffsetX','shadowOffsetY'])Object.defineProperty(g,k,{get:()=>D(k).get.call(g)/q,set:v=>D(k).set.call(g,v*q)});
 Object.defineProperty(g,'filter',{get:()=>D('filter').get.call(g),set:v=>D('filter').set.call(g,String(v).replace(/blur\(([\d.]+)px\)/g,(_,n)=>`blur(${n*q}px)`))});
 g.setTransform=(...a)=>{if(a.length<6)throw Error('setTransform needs six numbers');P.setTransform.call(g,...a.map(v=>v*q))};
 g.getImageData=(x,y,W,H)=>{const m=document.createElement('canvas');m.width=W;m.height=H;const n=m.getContext('2d');P.drawImage.call(n,c,x*q,y*q,W*q,H*q,0,0,W,H);return n.getImageData(0,0,W,H)};
 g.putImageData=(im,x,y)=>{const m=document.createElement('canvas');m.width=im.width;m.height=im.height;m.getContext('2d').putImageData(im,0,0);g.save();P.setTransform.call(g,q,0,0,q,0,0);g.imageSmoothingEnabled=false;P.clearRect.call(g,x,y,im.width,im.height);P.drawImage.call(g,m,x,y);g.restore()};
 g.createPattern=(i,r)=>{const p=P.createPattern.call(g,i,r);if(i._q)p.setTransform(new DOMMatrix().scale(1/i._q));return p};
 return[c,g]}}
