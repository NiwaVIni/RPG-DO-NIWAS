const fs=require('fs'),path=require('path'),{Porto}=require('./porto-core.js');
const data=JSON.parse(fs.readFileSync(path.join(__dirname,'cidade.json'),'utf8'));
const ids=['cais','mercado','lares',...Object.keys(data.rooms)];
let steps=0;
function travel(m,id){
 if(!m.go(id))throw Error(id+': '+m.error);
 for(let n=0;n<10000&&m.queue.length;n++){
  m.tick(.04);steps++;
  if(m.error||!m.valid(m.p))throw Error(id+': '+(m.error||'fora do piso'));
  if(!m.room){const a=m.area(),x=m.p[0]*a.size[0],cx=a.cameras[m.camera].x;
   if(x<cx||x>cx+a.camera_size[0])throw Error('Personagem fora da câmera');
  }
 }
 if(m.queue.length)throw Error('Percurso não terminou: '+id);
 if(data.rooms[id]&&m.room!==id)throw Error('Interior incorreto: '+id);
}
for(const from of ids)for(const to of ids){const m=new Porto(data);travel(m,from);travel(m,to);}
const m=new Porto(data);if(m.interact())throw Error('Porta acessível à distância');
for(const p of data.portals){m.room=null;m.p=[...p.position];if(!m.interact()||m.room!==p.id)throw Error('Falha na porta '+p.id);m.p=[...data.rooms[p.id].door];if(!m.interact()||m.room||m.p.some((v,i)=>v!==p.return_position[i]))throw Error('Retorno incorreto '+p.id);}
console.log(JSON.stringify({result:'OK',destinationPairs:49,steps,roundTripDoors:data.portals.length,scope:'Prévia HTML; não valida NPCs ou integração da campanha Godot.'},null,2));

