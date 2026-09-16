'use strict';
const canvas=document.getElementById('view'),ctx=canvas.getContext('2d'),m=new PortoCore.Porto(PORTO_DATA),keys=new Set(),images={};let last=0,loaded=false;
const q=id=>document.getElementById(id);
function polygon(poly,w,h){ctx.beginPath();poly.forEach((p,i)=>i?ctx.lineTo(p[0]*w,p[1]*h):ctx.moveTo(p[0]*w,p[1]*h));ctx.closePath();}
function environment(a,img){
 const [w,h]=a.size,t=m.time;
 if(a.water_polygon){ctx.save();polygon(a.water_polygon,w,h);ctx.clip();for(let y=Math.floor(h*.91);y<h;y+=2){const offset=Math.sin(y*.13+t*2.3)*3.7+Math.sin(y*.05-t)*1.8;ctx.drawImage(img,8+offset,y,w-16,Math.min(2,h-y),8,y,w-16,Math.min(2,h-y));}
 ctx.lineWidth=1.6;for(let i=0;i<44;i++){const x=((i*173+t*13)%(w*.86))+w*.15,y=h*(.926+(i%8)*.012);ctx.strokeStyle='rgba(170,220,225,'+(0.10+Math.sin(t*1.8+i)*.065)+')';ctx.beginPath();ctx.moveTo(x,y);ctx.quadraticCurveTo(x+14,y+Math.sin(t+i)*2,x+29,y);ctx.stroke();}ctx.restore();}
 for(const [i,p] of (a.lights||[]).entries()){const x=p[0]*w,y=p[1]*h,r=h*.027,alpha=.13+.045*Math.sin(t*5+i*2)+.025*Math.sin(t*13+i);const glow=ctx.createRadialGradient(x,y,0,x,y,r);glow.addColorStop(0,'rgba(255,194,80,'+alpha+')');glow.addColorStop(1,'rgba(255,164,50,0)');ctx.fillStyle=glow;ctx.fillRect(x-r,y-r,r*2,r*2);}
 if(a.fire){const x=a.fire[0]*w,y=a.fire[1]*h;ctx.save();ctx.globalCompositeOperation='screen';for(let i=0;i<6;i++){const dx=(i-2.5)*h*.006,fh=h*(.015+.01*(1+Math.sin(t*8+i*1.3)));ctx.fillStyle=i%2?'rgba(255,178,32,.45)':'rgba(255,103,10,.35)';ctx.beginPath();ctx.moveTo(x+dx-5,y+8);ctx.quadraticCurveTo(x+dx-9,y-fh*.6,x+dx+Math.sin(t*7+i)*5,y-fh);ctx.quadraticCurveTo(x+dx+10,y-fh*.5,x+dx+6,y+8);ctx.fill();}ctx.restore();}
 if(a.steam){for(let i=0;i<7;i++){const phase=(t*.28+i/7)%1,x=a.steam[0]*w+Math.sin(t*1.1+i)*6,y=a.steam[1]*h-phase*h*.055;ctx.fillStyle='rgba(220,226,214,'+(.12*(1-phase))+')';ctx.beginPath();ctx.ellipse(x,y,3+phase*6,5+phase*9,0,0,Math.PI*2);ctx.fill();}}
 for(let i=0;i<9;i++){const x=(.23+.53*((i*.137+t*.003)%1))*w,y=(.30+.37*((i*.239-t*.009+100)%1))*h;ctx.fillStyle='rgba(244,220,156,'+(.08+.08*Math.sin(t+i)**2)+')';ctx.fillRect(x,y,1.5,1.5);}
}
function draw(){
 const a=m.area(),img=images[m.room||'exterior'],w=a.size[0],h=a.size[1],cx=m.room?0:a.cameras[m.camera].x,cw=m.room?w:a.camera_size[0],scale=960/cw;
 ctx.clearRect(0,0,960,720);ctx.save();ctx.scale(scale,scale);ctx.translate(-cx,0);ctx.drawImage(img,0,0,w,h);
 if(m.effects)environment(a,img);
 if(!m.room){for(const door of PORTO_DATA.portals){const x=door.position[0]*w,y=door.position[1]*h;if(x<cx||x>cx+cw)continue;ctx.fillStyle=m.near()===door.id?'#f5d386':'rgba(243,216,153,.65)';ctx.beginPath();ctx.arc(x,y-9,4,0,Math.PI*2);ctx.fill();}}
 const height=h*a.sprite_height,aw=height*128/112,px=m.p[0]*w,py=m.p[1]*h,bob=m.moving?Math.sin(m.walkTime*14)*h*.0015:0;
 ctx.fillStyle='rgba(15,18,20,.23)';ctx.beginPath();ctx.ellipse(px,py-1,height*.20,height*.045,0,0,Math.PI*2);ctx.fill();
 ctx.save();ctx.translate(px,py+bob);if(m.facing==='left')ctx.scale(-1,1);ctx.imageSmoothingEnabled=false;ctx.drawImage(images['alan'+m.frame()],0,40,128,112,-aw/2,-height,aw,height);ctx.restore();ctx.restore();
 q('place').textContent=m.room?a.name:a.cameras[m.camera].name;
 const near=m.near();q('enter').disabled=!near;q('enter').textContent=near?(m.room?'Sair · E':'Entrar: '+m.portal(near).name+' · E'):'Aproxime-se de uma porta · E';
 q('message').textContent=m.error||(m.queue.length?'Caminhando até o destino pela cidade.':near?(m.room?'A saída leva à mesma porta da rua.':'Esta porta leva a '+m.portal(near).name+'.'):'Escolha um destino ou explore com WASD e setas.');
}
function tick(t){const dt=last?Math.min((t-last)/1000,.04):0;last=t;m.tick(dt,keys);draw();requestAnimationFrame(tick);}
window.addEventListener('keydown',e=>{const k=e.key.toLowerCase();if(['w','a','s','d','arrowleft','arrowright','arrowup','arrowdown','e'].includes(k)){e.preventDefault();keys.add(k);if(k==='e'&&!e.repeat)m.interact();else if(k!=='e')m.queue=[];}});
window.addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));window.addEventListener('blur',()=>keys.clear());
document.querySelectorAll('[data-key]').forEach(b=>{b.onpointerdown=e=>{b.setPointerCapture(e.pointerId);m.queue=[];keys.add(b.dataset.key);};b.onpointerup=b.onpointercancel=()=>keys.delete(b.dataset.key);});
q('go').onclick=()=>{m.go(q('destination').value);canvas.focus();};q('enter').onclick=()=>m.interact();q('effects').onchange=e=>m.effects=e.target.checked;
const assets={exterior:PORTO_DATA.exterior.image,...Object.fromEntries(Object.entries(PORTO_DATA.rooms).map(([id,a])=>[id,a.image])),...Object.fromEntries([0,1,2,3].map(i=>['alan'+i,'alan-'+i+'.png']))};
Promise.all(Object.entries(assets).map(([id,url])=>new Promise((resolve,reject)=>{const im=new Image();im.onload=()=>{images[id]=im;resolve()};im.onerror=()=>reject(Error('Falha ao abrir '+url));im.src=url;}))).then(()=>{loaded=true;q('go').disabled=false;requestAnimationFrame(tick)}).catch(e=>q('message').textContent=e.message);
window.portoPreview={model:m,images,isReady:()=>loaded};

