// Exécuter avec Node.js, sans dépendance, sur le HTML livré dans cette archive.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const root=path.join(__dirname,'..')
const source=fs.readFileSync(path.join(root,'visage.html'),'utf8').split('// DEBUT MOTEUR UNO')[1].split('// FIN MOTEUR UNO')[0]
const raster=Function(source+';return rasterUNO')()
function tracer(a,avant,f,put){
  const w=a[3],sens=1-2*a[1],xi=Math.floor(w/2)+sens*(a[9]-42),yi=78+a[10]-30
  for(let j=0;j<w;j++){
    const t=32*j+16,r=t%w
    function bord(b){
      const i=b+2*Math.floor(t/w)
      const n=a[i]*(w-r)+a[i+2]*r+Math.floor(w/2)
      assert(n<=32767)
      return Math.floor(n/w)
    }
    const haut=bord(36),bas=bord(37)
    const h=k=>haut+Math.floor(((bas-haut)*k+50)/100)
    let top=h(f),l=top-1,u=bas+1
    if(avant!==null){
      const ancien=h(avant)
      if(top===ancien)continue
      if(ancien<top){l=ancien-1;u=top}else u=ancien
    }
    let x=a[2]+j
    if(a[1]===1)x=319-x
    const dx=sens*(j-xi)
    for(let y=l;y<=u;y++){
      const dy=y-yi
      let c
      if(y<top-1)c=0
      else if(y<=top||y>=bas)c=1
      else if(Math.abs(dx)>49||Math.abs(dy)>49)c=2
      else {
        const d=dx*dx+dy*dy
        if(d>a[5]*a[5])c=2
        else if(a[8]&&(dx+10)*(dx+10)+(dy+11)*(dy+11)<=a[8]*a[8])c=6
        else if(d<=a[7]*a[7])c=5
        else if(d<=a[6]*a[6])c=4
        else c=3
      }
      put(x,a[4]+y,c)
    }
  }
}
let count=0
for(const nom of ['repos','sourire']){
 const profil=fs.readFileSync(path.join(root,'exemples',nom+'.ehv'))
 for(const off of [4,240]){
  const a=profil.subarray(off,off+234)
  const cible=Buffer.alloc(320*480),ref=Buffer.alloc(320*480)
  let avant=null
  for(const f of [a[11],...Array.from({length:101},(_,k)=>Math.max(a[11],k)),...Array.from({length:101},(_,k)=>Math.max(a[11],100-k)),100,a[11]]){
    let n=0
    tracer(a,avant,f,(x,y,c)=>{assert(x>=0&&x<320&&y>=0&&y<480);cible[320*y+x]=c;n++})
    if(avant===null)assert.equal(n,nom==='repos'?8687:7548)
    if(avant===f)assert.equal(n,0)
    ref.fill(0)
    raster(a,f/100,(x,y,c)=>{if(c<7)ref[320*y+x]=c})
    assert(cible.equals(ref),nom+' côté '+a[1]+' fermeture '+f)
    count++
    avant=f
  }
 }
}
console.log(count+' poses comparées pixel par pixel au canevas UNO.')
