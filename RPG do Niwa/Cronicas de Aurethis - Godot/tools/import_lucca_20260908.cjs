const fs = require('node:fs');
const path = require('node:path');
const sharp = require('C:/Users/Jennifer/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/sharp');
const root = path.resolve(__dirname, '..');
const out = path.join(root, 'art/importado');
const review = path.join(root, 'artifacts/lucca_20260908');

async function main() {
  const {data, info} = await sharp(path.join(review, 'lucca_invocador_previa.png')).ensureAlpha().raw().toBuffer({resolveWithObject:true});
  const w=info.width, h=info.height;
  // Remove connected neutral checkerboard regions; colored cloth stays opaque.
  const candidate=new Uint8Array(w*h), seen=new Uint8Array(w*h);
  for(let p=0;p<w*h;p++) {
    const k=p*4, r=data[k], g=data[k+1], b=data[k+2];
    candidate[p] = Math.min(r,g,b)>180 && Math.max(r,g,b)-Math.min(r,g,b)<13 ? 1:0;
  }
  const queue=new Int32Array(w*h);
  for(let start=0;start<w*h;start++) {
    if(!candidate[start] || seen[start]) continue;
    let head=0, tail=1; queue[0]=start; seen[start]=1;
    while(head<tail) {
      const p=queue[head++], x=p%w;
      const ns=[p-w,p+w]; if(x>0) ns.push(p-1); if(x<w-1) ns.push(p+1);
      for(const q of ns) if(q>=0 && q<w*h && candidate[q] && !seen[q]) {seen[q]=1;queue[tail++]=q;}
    }
    if(tail>220) for(let n=0;n<tail;n++) data[queue[n]*4+3]=0;
  }
  const clean=await sharp(data,{raw:{width:w,height:h,channels:4}}).png().toBuffer();
  await sharp(clean).toFile(path.join(review,'lucca_transparente.png'));
  // Cells measured on the approved sheet, body anchors exclude staff/crown/VFX.
  const cells=[
    [0,0,418,455,190,438,50], [418,0,417,455,601,438,60],
    [835,0,419,455,1040,438,67], [0,455,418,380,205,823,478],
    [418,455,417,380,626,823,478], [835,455,419,380,1006,823,513],
    [0,835,418,419,206,1205,870], [418,835,417,419,625,1216,1030],
    [835,835,419,419,1050,1216,875]
  ];
  const mapping=[0,1,2,3,8,5,6,7,8,4];
  const results=[];
  for(let index=0;index<mapping.length;index++) {
    const source=mapping[index], [left,top,width,height,cx,foot,hair]=cells[source];
    const scale=source===7 ? 112/380 : 112/(foot-hair);
    const cw=Math.round(width*scale), ch=Math.round(height*scale);
    const raw=await sharp(clean).extract({left,top,width,height}).resize(cw,ch,{kernel:'lanczos3'}).ensureAlpha().raw().toBuffer();
    // Match the engine's alpha discard: solid silhouettes after downsampling.
    for(let k=3;k<raw.length;k+=4) raw[k]=raw[k]>=140?255:0;
    const x=96-Math.round((cx-left)*scale), y=152-Math.round((foot-top)*scale);
    const canvas=Buffer.alloc(192*160*4);
    let clipped=0, solid=0;
    for(let sy=0;sy<ch;sy++) for(let sx=0;sx<cw;sx++) {
      const sk=(sy*cw+sx)*4; if(!raw[sk+3]) continue;
      const dx=x+sx,dy=y+sy;
      if(dx<0||dx>=192||dy<0||dy>=160){clipped++;continue;}
      raw.copy(canvas,(dy*192+dx)*4,sk,sk+4);solid++;
    }
    if(clipped>0||solid<1000) throw new Error(`Invalid frame ${index}: clipped=${clipped}, opaque=${solid}`);
    const dest=path.join(out,`lucca_invocador_v2_${index}.png`);
    await sharp(canvas,{raw:{width:192,height:160,channels:4}}).png().toFile(dest);
    results.push({frame:index,source,scale,opaque:solid,clipped});
  }
  const tiles=await Promise.all(results.slice(0,9).map(async (r)=>({input:await sharp(path.join(out,`lucca_invocador_v2_${r.frame}.png`)).resize(384,320,{kernel:'nearest'}).toBuffer(),left:(r.frame%3)*384,top:Math.floor(r.frame/3)*320})));
  await sharp({create:{width:1152,height:960,channels:4,background:'#282c34'}}).composite(tiles).png().toFile(path.join(review,'lucca_quadros_importados.png'));
  fs.writeFileSync(path.join(review,'import_report.json'),JSON.stringify(results,null,2));
  console.log(JSON.stringify(results));
}
main().catch(e=>{console.error(e);process.exitCode=1;});
