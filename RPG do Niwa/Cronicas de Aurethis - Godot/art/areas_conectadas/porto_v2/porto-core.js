(function(root){
'use strict';
function contains(p,poly){let yes=false;for(let i=0,j=poly.length-1;i<poly.length;j=i++){const [x,y]=poly[i],[u,v]=poly[j];if((y>p[1])!==(v>p[1])&&p[0]<(u-x)*(p[1]-y)/(v-y)+x)yes=!yes;}return yes;}
class Porto{
constructor(data){this.data=data;this.room=null;this.p=[...data.exterior.start];this.camera=1;this.queue=[];this.time=0;this.walkTime=0;this.facing='down';this.moving=false;this.effects=true;this.error='';}
area(room=this.room){return room?this.data.rooms[room]:this.data.exterior;}
valid(p,room=this.room){const a=this.area(room);return [a.walk_polygon,...(a.walk_corridors||[])].some(poly=>contains(p,poly));}
distance(a,b,room=this.room){const s=this.area(room).size;return Math.hypot((a[0]-b[0])*s[0],(a[1]-b[1])*s[1]);}
visible(a,b,room=this.room){const steps=Math.max(2,Math.ceil(this.distance(a,b,room)/3));for(let i=0;i<=steps;i++)if(!this.valid(a.map((v,k)=>v+(b[k]-v)*i/steps),room))return false;return true;}
path(start,end,room=this.room){
 const a=this.area(room),base=room?a.nodes:[...a.route,...this.data.portals.flatMap(p=>p.branch)];
 const nodes=[start,end,...base],dist=nodes.map(()=>Infinity),prev=nodes.map(()=>-1),seen=new Set();dist[0]=0;
 for(let pass=0;pass<nodes.length;pass++){let i=-1;for(let n=0;n<nodes.length;n++)if(!seen.has(n)&&(i<0||dist[n]<dist[i]))i=n;if(i<0||!Number.isFinite(dist[i]))break;if(i===1)break;seen.add(i);for(let n=0;n<nodes.length;n++){if(n===i||seen.has(n))continue;const candidate=dist[i]+this.distance(nodes[i],nodes[n],room);if(candidate<dist[n]&&this.visible(nodes[i],nodes[n],room)){dist[n]=candidate;prev[n]=i;}}}
 if(!Number.isFinite(dist[1]))throw new Error('Não há caminho livre até o destino.');
 let route=[],i=1;while(i!==0){route.unshift([...nodes[i]]);i=prev[i];if(i<0)throw new Error('Rota incompleta');}return route;
}
near(){if(this.room){const a=this.area();return this.distance(this.p,a.door)<=a.door_radius?this.room:null;}return this.data.portals.find(p=>this.distance(this.p,p.position)<=36)?.id||null;}
portal(id){return this.data.portals.find(p=>p.id===id);}
enter(id){this.room=id;this.p=[...this.area().entry];this.facing='up';}
exit(){const door=this.portal(this.room);this.room=null;this.p=[...door.return_position];this.camera=door.camera;this.facing='down';}
interact(){const id=this.near();if(!id)return false;this.queue=[];if(this.room)this.exit();else this.enter(id);return true;}
go(id){
 this.error='';if(id===this.room){this.queue=[];return true;}const plan=[];let p=[...this.p];
 const add=(route)=>route.forEach(pos=>plan.push({pos}));
 try{
 if(this.room){add(this.path(p,this.area().door));plan.push({action:'exit'});p=[...this.portal(this.room).return_position];}
 const portal=this.portal(id);
 const target=portal?portal.position:this.data.exterior.route[{cais:0,mercado:3,lares:9}[id]];
 if(!target)throw new Error('Destino desconhecido');add(this.path(p,target,null));if(portal)plan.push({action:'enter',id});this.queue=plan;
 }catch(e){this.error=e.message;this.queue=[];return false;}return true;
}
updateCamera(){const x=this.p[0];if(this.camera===0&&x>.37)this.camera=1;else if(this.camera===1&&x<.34)this.camera=0;else if(this.camera===1&&x>.66)this.camera=2;else if(this.camera===2&&x<.63)this.camera=1;}
tick(dt,keys=new Set()){
 dt=Math.min(dt,.04);this.time+=dt;const old=[...this.p],oldRoom=this.room,a=this.area(),speed=this.room?230:180;
 if(this.queue.length){const next=this.queue[0];if(next.action){this.queue.shift();if(next.action==='exit')this.exit();else this.enter(next.id);}else{const dist=this.distance(this.p,next.pos);if(dist<=speed*dt){this.p=[...next.pos];this.queue.shift();}else{const p=this.p.map((v,i)=>v+(next.pos[i]-v)*speed*dt/dist);if(this.valid(p))this.p=p;else{this.queue=[];this.error='Passagem bloqueada';}}}}
 else{const dx=(keys.has('d')||keys.has('arrowright')?1:0)-(keys.has('a')||keys.has('arrowleft')?1:0),dy=(keys.has('s')||keys.has('arrowdown')?1:0)-(keys.has('w')||keys.has('arrowup')?1:0),len=Math.hypot(dx,dy)||1;for(const [axis,v] of [[0,dx],[1,dy]]){const q=[...this.p];q[axis]+=v/len*speed*dt/a.size[axis];if(this.valid(q))this.p=q;}}
 const dx=(this.p[0]-old[0])*a.size[0],dy=(this.p[1]-old[1])*a.size[1];this.moving=oldRoom===this.room&&Math.hypot(dx,dy)>.001;
 if(this.moving){this.walkTime+=dt;this.facing=Math.abs(dx)>Math.abs(dy)?dx>0?'right':'left':dy>0?'down':'up';}
 if(!this.room)this.updateCamera();
}
frame(){return this.facing==='down'?0:this.facing==='up'?1:(this.moving&&Math.floor(this.walkTime*7)%2?3:2);}
}
const api={Porto,contains};if(typeof module!=='undefined')module.exports=api;else root.PortoCore=api;
})(typeof window==='undefined'?this:window);

