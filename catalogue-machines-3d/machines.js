// Moteur commun au catalogue et à la vue de la ligne 4 : animations et lecture des modèles 3D.
const AX={x:[1,0,0],y:[0,0,-1],z:[0,1,0]};
const ss=x=>x<=0?0:x>=1?1:x*x*(3-2*x);
const WAVE={sin:u=>Math.sin(2*Math.PI*u)/2,saw:u=>u<.85?u/.85:1-(u-.85)/.15,press:u=>u<.15?0:u<.4?ss((u-.15)/.25):u<.55?1:u<.85?1-ss((u-.55)/.3):0};
const trap=(f,a,b,r)=>ss((f-a)/r)-ss((f-(b-r))/r);
function wave(a,u){
  const f=u-Math.floor(u);
  if(a.wave==='step'){const n=Math.floor(u);return n+(f<.8?0:ss((f-.8)/.2))}
  if(a.wave==='trap')return trap(f,a.a,a.b,a.r);
  if(a.wave==='stair'){const n=a.n||2,m=f*n,k=Math.floor(m),g=m-k,s=ss((g-.75)/.25);return k<n-1?(k+s)/(n-1):1-s}
  return (WAVE[a.wave]||WAVE.sin)(f)}
const spinCache=new Map();
function spinTurns(a,t){
  if(!a.cyc)return t/a.period;
  let mean=spinCache.get(a);if(mean===undefined){mean=0;for(let i=0;i<400;i++)mean+=trap((i+.5)/400,a.a,a.b,a.r)/400;spinCache.set(a,mean)}
  const c=t/a.cyc,n=Math.floor(c),f=c-n,steps=Math.max(1,Math.round(f*120));let part=0;
  for(let i=0;i<steps;i++)part+=trap((i+.5)/steps*f,a.a,a.b,a.r)*f/steps;
  return (n*mean+part)*a.cyc/a.period;
}
function applyAnims(nodes,anims,t){
  for(const n of Object.values(nodes))if(n.userData.rp){n.position.copy(n.userData.rp);n.quaternion.copy(n.userData.rq)}
  for(const a of anims){
    const n=nodes[a.part];if(!n)continue;const u=t/a.period+(a.phase||0);
    if(a.type==='blink'){n.visible=(u-Math.floor(u))<(a.duty||0.55);continue}
    const ax=new THREE.Vector3(...AX[a.axis]);
    if(a.type==='spin'){n.quaternion.multiply(new THREE.Quaternion().setFromAxisAngle(ax,Math.sign(a.amp)*2*Math.PI*spinTurns(a,t)));continue}
    const v=a.amp*wave(a,u);
    if(a.type==='move')n.position.addScaledVector(ax,v/1000);else n.quaternion.multiply(new THREE.Quaternion().setFromAxisAngle(ax,v*Math.PI/180));
  }
}
function loadModel(url,onp,ok,ko){
  fetch(url).then(async r=>{
    if(!r.ok)throw new Error(r.status);
    const tot=+r.headers.get('Content-Length')||0,rd=r.body.getReader(),parts=[];let n=0;
    for(;;){const {done,value}=await rd.read();if(done)break;parts.push(value);n+=value.length;onp(`Chargement ${Math.round(n/1024)}${tot?' / '+Math.round(tot/1024):''} Ko`)}
    const j=JSON.parse(await new Blob(parts).text());
    const b64=j.buffers[0].uri.split(',')[1];delete j.buffers[0].uri;
    const bin=Uint8Array.from(atob(b64),c=>c.charCodeAt(0));
    const enc=new TextEncoder().encode(JSON.stringify(j)),jl=Math.ceil(enc.length/4)*4,bl=Math.ceil(bin.length/4)*4;
    const glb=new Uint8Array(12+8+jl+8+bl),dv=new DataView(glb.buffer);
    dv.setUint32(0,0x46546C67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);
    dv.setUint32(12,jl,true);dv.setUint32(16,0x4E4F534A,true);glb.fill(32,20,20+jl);glb.set(enc,20);
    const o=20+jl;dv.setUint32(o,bl,true);dv.setUint32(o+4,0x004E4942,true);glb.set(bin,o+8);
    onp('Chargement des textures…');new THREE.GLTFLoader().parse(glb.buffer,'',ok,ko);
  }).catch(ko);
}
