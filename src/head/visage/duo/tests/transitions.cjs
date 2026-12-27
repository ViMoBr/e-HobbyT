// Simulation de la R4. Le rendu intégral sert d'oracle au rendu différentiel.
// Utilisation : node tests/transitions.cjs
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const div=(a,b)=>Math.trunc(a/b)
const borne=(n,l,u)=>Math.max(l,Math.min(n,u))
let seed=51492
function alea(l,h){
  seed=(seed*48271)%2147483647
  return l+Math.floor(seed/2147483647*(h-l+1))
}
const html=fs.readFileSync(path.join(__dirname,'..','visage.html'),'utf8')
const source=html.split('// DEBUT MOTEUR UNO')[1].split('// FIN MOTEUR UNO')[0]
const raster=Function(source+';return rasterUNO')()
function largeur(a,p){
  const w=Math.min(a[15]+Math.max(0,div(p[9],2)),152)
  return Math.round(w+(39-w)*p[10]/100)
}
function calcul(a,p,x,zone){
  const [dx,dy,pup,f,cant,up,slope,top,bot,smile,r]=p
  const w=[a[3],a[14],largeur(a,p)][zone],base=36+66*zone
  if(x>=w)return {l:471,u:263,joint:-1}
  const i=base+2*div(x*32+16,w),m=(x*32+16)%w
  const bord=n=>div(a[i+n]*(w-m)+a[i+n+2]*m+div(w,2),w)
  const l=bord(0),b=bord(1)
  const pente=amp=>div(amp*(w-1-2*x),w-1)
  const abscisse=[a[2]+x,a[13]+x,319-x][zone]
  const col=a[1]?319-abscisse:abscisse
  if(zone===1){
    const d=borne(up+pente(slope),2-l,a[4]+4-b)
    return {col,l:l+d,u:b+d,c:()=>7}
  }
  if(zone===2){
    const z=div((45+x)*100,44+w),courbe=div(z*z+50,100)
    const y=amp=>div(amp*(100-z),100)-div(smile*courbe,100)
    let L=borne(l+y(top),8,214),U=borne(b+y(bot),8,214)
    if(U<L)L=U=div(L+U,2)
    if(U-L>84){L=div(L+U-84,2);U=L+84}
    const rx=45+div(39*x+div(w,2),w)
    const ry=borne(div(a[168]+a[169]+top+bot,2)-12,80,142)
    function arc(radius){
      let h=0
      while((h+1)**2+rx*rx<=radius*radius)h++
      return h
    }
    const rayon=borne(63+div(bot-top,2),39,73)
    const melange=(v,q)=>div(v*(100-r)+q*r+50,100)
    L=melange(L,ry-arc(84));U=melange(U,ry+arc(84))
    const joint=rx>=rayon?1-div(2*r+50,100):melange(1,arc(rayon))
    const centre=256+div(L+U,2)
    return {col,l:256+L,u:256+U,joint,c:ligne=>Math.abs(ligne-centre)<=joint?9:8}
  }
  const dec=borne(pente(cant),8-l,135-b)
  const H=l+dec+div((b-l)*f+50,100),B=b+dec
  const X=(1-2*a[1])*(x-div(w,2))-dx
  const rayon=borne(a[7]+pup,3,a[6]-2)
  const couleur=ligne=>{
    const j=ligne-a[4],Y=j-78-dy
    if(j<=H||j>=B)return 1
    const d=X*X+Y*Y
    if(d>a[5]*a[5])return 2
    if(a[8]&&(X+10)**2+(Y+11)**2<=a[8]**2)return 6
    return d<=rayon*rayon?5:d<=a[6]*a[6]?4:3
  }
  return {col,l:a[4]+H-1,u:a[4]+B+1,c:couleur,X}
}
const max=[42,30,12,100,16,24,18,24,24,28,100]
const zero=max.map(()=>0)
let poses=0
for(const nom of ['repos','sourire']){
 const ehv=fs.readFileSync(path.join(__dirname,'..','exemples',nom+'.ehv'))
 for(const offset of [4,240]){
  const a=ehv.subarray(offset,offset+234)
  const image=Buffer.alloc(320*480),ref=Buffer.alloc(320*480)
  let avant=null
  const suite=[zero,zero,max,max.map((m,i)=>i===3||i===10?0:-m),zero]
  for(let r=0;r<=100;r++)suite.push([...zero.slice(0,9),28,r])
  suite.push([...zero.slice(0,7),-8,8,0,100],zero)
  for(let i=0;i<100;i++){
    let p=max.map((n,k)=>alea(k===3||k===10?0:-n,n))
    suite.push(p,p.map((n,k)=>k===3?100:n),p,p.map((n,k)=>k===0?-n:n))
  }
  for(const p of suite){
    ref.fill(0)
    const [x,y,rayon,fermeture,inclinaison,sourcil,pente,haut,bas,sourire,arrondi]=p
    raster(a,0,(x,y,c)=>{ref[y*320+x]=c},
           {x,y,rayon,fermeture,inclinaison,sourcil,pente,haut,bas,sourire,arrondi})
    for(const z of [0,1,2]){
      const w=[a[3],a[14],Math.max(largeur(a,p),avant?largeur(a,avant):0)][z]
      for(let j=0;j<w;j++){
        const s=calcul(a,p,j,z)
        if(z===2)s.col=a[1]?j:319-j
        let l=s.l,u=s.u
        assert(s.col>=0&&s.col<320&&l>=0&&u<480)

        if(avant){
          const t=calcul(a,avant,j,z)
          const iris=[0,1,2].some(k=>avant[k]!==p[k])&&(Math.abs(s.X)<=a[5]||Math.abs(t.X)<=a[5])
          if(z===0&&t.u===u&&!iris){
            if(l===t.l)continue
            u=Math.max(l,t.l)+1;l=Math.min(l,t.l)
          }else{
            if(z!==0&&s.l===t.l&&s.u===t.u&&s.joint===t.joint)continue
            l=Math.min(l,t.l);u=Math.max(u,t.u)
          }
        }
        for(let y=l;y<=u;y++)image[y*320+s.col]=y<s.l||y>s.u?0:s.c(y)
      }
    }
    assert(image.equals(ref),'résidu après transition '+poses)
    avant=p;poses++
  }
 }
}
console.log(poses+' transitions simulées, contrôle intégral des trois zones sur les deux dalles.')
