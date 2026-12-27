// Turns a painted scene into night: leaves go to dark teal or dried-blood red, stone turns cold, and only lamps and
// lit windows keep their warmth. k = how deep (0 to 1).
function night(c,k=1,lamps=1){const W=Math.round(c.width*(c._q||1)),H=Math.round(c.height*(c._q||1)),o=document.createElement('canvas');o.width=W;o.height=H;const g=o.getContext('2d',{willReadFrequently:true});g.drawImage(c,0,0);
 const im=CanvasRenderingContext2D.prototype.getImageData.call(g,0,0,W,H),d=im.data,st=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
 for(let i=0;i<d.length;i+=4){if(!d[i+3])continue;let r=d[i]/255,G=d[i+1]/255,b=d[i+2]/255;const l=.3*r+.59*G+.11*b,mx=Math.max(r,G,b),mn=Math.min(r,G,b),s=mx?(mx-mn)/mx:0;
  const warm=!lamps?0:lamps>1?st(.34,.5,l)*st(.22,.34,r-b)*st(.12,.2,G-b)||st(.66,.86,l)*st(.02,.16,r-b):st(.66,.86,l)*st(.02,.16,r-b);                       // lamps, windows
  const leaf=st(.04,.16,G-Math.max(r*.96,b))*(1-warm),fire=st(.22,.4,r-G)*st(.2,.4,s)*(1-warm); // green leaves, autumn leaves and red lacquer
  const v=l*(.42+.4*l);let R=v+(r-l)*.34,Y=v+(G-l)*.34,B=v+(b-l)*.34;R*=.88;Y*=.95;B*=1.2;
  R=R*(1-leaf)+v*.42*leaf;Y=Y*(1-leaf)+v*.86*leaf;B=B*(1-leaf)+v*.84*leaf;
  R=R*(1-fire)+(v*1.26+.015)*fire;Y=Y*(1-fire)+v*.44*fire;B=B*(1-fire)+v*.55*fire;
  R=R*(1-warm)+r*.94*warm;Y=Y*(1-warm)+G*.8*warm;B=B*(1-warm)+b*.62*warm;
  d[i]=255*(r+(R-r)*k);d[i+1]=255*(G+(Y-G)*k);d[i+2]=255*(b+(B-b)*k)}
 CanvasRenderingContext2D.prototype.putImageData.call(g,im,0,0);return o}
