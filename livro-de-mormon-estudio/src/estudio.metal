// Estúdio: reflexos de painéis de luz, oclusão e luz indireta por traçado de cones num volume de voxels,
// desfoque de lente e curva de filme.
// Derivado de src/studio.metal e v2/finish.metal do filme "Inside the Watch", de Marina (@itsmarinasid),
// licença MIT: vêm de lá o estúdio, os cones, o volume, a resolução e a lente. São deste projeto a folha
// que se curva ao virar, o vale da lombada, a voxelização com altura fracionária, o modelo de materiais
// (papel, capa, dourado) e as páginas impressas a partir de um atlas.
#include <metal_stdlib>
using namespace metal;
struct Uniform {float4 X,Y,Z,aim,jitter,extra,book;float4 world[3];float4 m[96];};
struct Point {packed_float3 p,n,uvm;};
struct Surface {float4 coord [[position]]; float3 p;float3 normal;float2 uv;float m [[flat]];};
constant float3 volumeOrigin=float3(-16.,-15.36,-3.);
constant float3 extent=float3(32.,30.72,40.96);
constant float3 invExtent=1.0/extent;
constant float VOX=.08;
constant float SLICES=512.;
constant float PI=3.14159265359;
constant float VALE=1.8;      // largura do vale da lombada, em cm
enum {COVER=1,COVERART,SPINEART,ENDPAPER,EDGE,PAGE_TITLE,PAGE_TEXT,PAGE_TEXT2,PAGE_NEFI,PAGE_CAP,PAGE_BLANK};
struct Mat {float3 c;float r;float metal;};
Mat material(int m){
 switch(m){
  case COVER:case COVERART:case SPINEART:return {float3(.009,.027,.115),.44,0};
  case ENDPAPER:return {float3(.56,.54,.48),.72,0};
  case EDGE:return {float3(.60,.57,.50),.78,0};
  default:return {float3(.66,.635,.57),.74,0};      // papel
 }
}
// A capa e as folhas giram em torno do eixo da lombada e se curvam: o ângulo da folha a uma distância s
// da lombada é ângulo + curvatura * s. Depois o livro inteiro afunda no vale da lombada e recebe a pose.
Point movePoint(Point a,constant Uniform &c){
 int g=int(a.uvm.z)/32;
 float3 p=a.p,n=a.n;
 if(g>=int(c.extra.w)){
  float4 q=c.m[3*g];
  float s=p.x,h=p.z-c.book.x;
  float k=q.y+q.z*p.y;
  float ph=q.x+k*s;
  float cx,cz;
  if(abs(k)<1e-4){cx=s*cos(q.x);cz=s*sin(q.x);}
  else{cx=(sin(ph)-sin(q.x))/k;cz=(cos(q.x)-cos(ph))/k;}
  float sn=sin(ph),cs=cos(ph);
  p=float3(cx-h*sn,p.y,c.book.x+cz+h*cs);
  n=float3(n.x*cs-n.z*sn,n.y,n.x*sn+n.z*cs);
 }
 float e=c.book.w*exp(-abs(p.x)/VALE);
 p.z-=e;
 n=normalize(float3(n.x-sign(p.x)*e/VALE*n.z,n.y,n.z));
 float4 r0=c.world[0],r1=c.world[1],r2=c.world[2];
 a.p=float3(dot(r0.xyz,p)+r0.w,dot(r1.xyz,p)+r1.w,dot(r2.xyz,p)+r2.w);
 a.n=float3(dot(r0.xyz,n),dot(r1.xyz,n),dot(r2.xyz,n));
 a.uvm.z-=32*g;
 return a;
}
vertex Surface view(uint i [[vertex_id]],device const Point *v [[buffer(0)]],constant Uniform &c [[buffer(1)]]){
 Point a=movePoint(v[i],c);
 float3 p=float3(a.p)-c.aim.xyz;
 float z=1.-dot(p,c.Z.xyz)/c.Z.w;
 return {float4(dot(p,c.X.xyz)*c.X.w+c.jitter.x*z,dot(p,c.Y.xyz)*c.Y.w+c.jitter.y*z,z-c.extra.y/c.Z.w,z),a.p,a.n,a.uvm.xy,a.uvm.z};
}
vertex Surface ortho(uint i [[vertex_id]],device const Point *v [[buffer(0)]],constant Uniform &c [[buffer(1)]]){
 Point a=movePoint(v[i],c);
 float3 q=(float3(a.p)-volumeOrigin)*invExtent;
 return {float4(q.x*2-1,1-2*q.y,q.z,1),a.p,a.n,a.uvm.xy,a.uvm.z};
}
kernel void clearGrid(texture3d<half,access::write> grid [[texture(0)]],uint3 id [[thread_position_in_grid]]){
 grid.write(half4(0),id);
}
// Grava as faces de cima e de baixo no volume; depois cada coluna é fechada de cima para baixo.
// Numa peça mais fina que um voxel, ou em peças empilhadas, várias faces caem no mesmo voxel. Cada voxel
// guarda então a face de cima mais alta (grid.a, com a cor dela), a de cima mais baixa (stop.r) e as de
// baixo mais alta e mais baixa (stop.g, stop.b). A altura dentro do voxel vai codificada em 0,5 a 1
// (zero = nenhuma face), para a ocupação acompanhar a peça de forma contínua quando ela se move.
// O raster_order_group garante que fragmentos do mesmo pixel leiam e gravem um de cada vez: sem ele
// ganhava a última face a escrever, e sobravam colunas cheias fantasmas que sujavam as chapas de sombra.
fragment void voxel(Surface in [[stage_in]],
  texture3d<half,access::read_write> grid [[texture(0),raster_order_group(0)]],
  texture3d<half,access::read_write> stop [[texture(2),raster_order_group(0)]]){
 int m=int(in.m);
 float3 f=material(m).c;
 float h=in.coord.z*SLICES,part=h-floor(h);
 uint3 id=uint3(float3(in.coord.xy,h));
 half e=half(.5+.5*part);
 half4 g=grid.read(id),s=stop.read(id);
 if(in.normal.z>0){
  if(e>g.w)grid.write(half4(half3(sqrt(f)),e),id);
  if(s.r<.25h||e<s.r){s.r=e;stop.write(s,id);}
 }else{
  s.g=max(s.g,e);
  if(s.b<.25h||e<s.b)s.b=e;
  stop.write(s,id);
 }
}
kernel void fillGrid(texture3d<half,access::read_write> grid [[texture(0)]],texture3d<half,access::read> stop [[texture(1)]],uint2 xy [[thread_position_in_grid]]){
 const half EPS=.06h;       // faces encostadas (uma peça apoiada na outra) contam como a mesma altura
 half3 body=0;bool inside=false;   // estado ao entrar no voxel por cima
 for(int i=int(SLICES)-1;i>=0;i--){
  uint3 q=uint3(xy,i);
  half4 v=grid.read(q),s=stop.read(q);
  bool top=v.w>.25h,bottom=s.g>.25h;
  if(!top&&!bottom){if(inside)grid.write(half4(body,1),q);continue;}
  half maxT=saturate((v.w-.5h)*2.h),minT=saturate((s.r-.5h)*2.h);
  half maxB=saturate((s.g-.5h)*2.h),minB=saturate((s.b-.5h)*2.h);
  // A face mais baixa do voxel diz o que há embaixo dele: se é uma face de cima, a peça continua.
  bool goes=top&&(!bottom||minT<=minB+EPS);
  half cover;
  // Num livro as folhas ficam encostadas: entre a face mais alta e a mais baixa do voxel conta como cheio.
  if(inside)cover=(!bottom||goes)?1.h:(1.h-maxB)+(top?max(maxT-minB,0.h):0.h);
  else cover=goes?maxT:(top?maxT-minB:1.h-minB);
  cover=clamp(cover,.04h,1.h);
  half3 c=top?(bottom?v.xyz*.6h:v.xyz):(inside?body*.864h:half3(.3h));
  grid.write(half4(c,cover),q);
  if(goes)body=v.xyz*.66h;
  inside=goes;
 }
}
constexpr sampler linearFilter(coord::normalized,filter::linear,mip_filter::linear,address::clamp_to_zero);
constexpr sampler pageFilter(coord::normalized,filter::linear,mip_filter::linear,address::clamp_to_edge,max_anisotropy(16));
// O nível de mip é limitado pela altura da amostra sobre o plano da face de onde o cone sai (n): o filtro
// nunca alcança a própria face, então uma chapa plana não faz sombra em si mesma. Sem isso essa sombra
// oscilava com a posição da chapa dentro do voxel, e as chapas cintilavam ao se mover.
half4 cone(texture3d<half> vox,float3 p,float3 d,float3 n,float angle,int steps,float radius,bool limit=true){
 float travel=radius;
 float rise=dot(d,n);
 half4 acc=0;
 for(int i=0;i<steps;i++){
  float w=.9*VOX+angle*travel;
  float h=limit?1.05+rise*travel/VOX:1e4;
  float lod=clamp(min(fast::log2(w/VOX),fast::log2(max(h,.01f))-1.585f),0.f,7.f);
  half4 v=vox.sample(linearFilter,(p+d*travel-volumeOrigin)*invExtent,level(lod));
  acc+=v*(1.h-acc.w);
  travel+=w*.91;
 }
 return acc;
}
float hash2(float2 p){
 float3 p3=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(float2 p){
 float2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash2(i),hash2(i+float2(1,0)),f.x),mix(hash2(i+float2(0,1)),hash2(i+1),f.x),f.y);
}
float band(float x,float width,float blur){
 return smoothstep(-width-blur,-width+blur,x)*(1.-smoothstep(width-blur,width+blur,x));
}
// Bandeiras distantes e painéis difusores. O alargamento junta o lobo do acabamento ao tamanho do painel.
float3 studio(float3 d,float3 p,float rough){
 float r=rough*rough;
 float2 q=d.xy+float2(.09,.075)*p.xy*.8;
 float x=q.x+.29*q.y,y=q.y-.21*q.x;
 float ax=r*1.84,ay=r*1.84;
 float u=smoothstep(-.27,.18,d.z);
 float3 c=float3(.031,.04,.06);
 float3 cool=float3(.774,.883,1.094), warm=float3(1.13,.968,.769);
 c+=cool*.083*smoothstep(-1.0,.63,d.y);
 c+=warm*band(x+.398,.146,.145+ax)*band(y-.08,.96,.24+ay)*2.03/(1+ax*1.84);
 c+=warm*band(x+.721,.021,.038+ax)*3.86/(1+ax*8.);
 c+=cool*band(x-.813,.117,.064+ax)*4.49/(1+ax*2.98);
 c+=cool*band(x-.542,.017,.017+ax)*3.25/(1+ax*9.);
 c+=float3(1.07,1.,.93)*band(y-.985,.145,.107+ay)*1.984/(1+ay*2.);
 c+=float3(1,.99,1)*band(y+.72,.117,.037+ay)*band(x+.11,.64,.164+ax)*2.61/(1+ay*2.);
 c+=cool*band(y-.164,.039,.125+ay)*.196;
 c*=.78+.22*u;
 float3 low=float3(.037,.052,.093)+warm*band(d.z+.56,.122,.062+r)*1.54;
 return mix(low,c,smoothstep(-.32-r,.08+r,d.z));
}
float3 fresnel(float3 f0,float cosTheta,float rough){
 return f0+(max(float3(1.-rough),f0)-f0)*powr(saturate(1-cosTheta),5.f);
}
float ggx(float3 n,float3 v,float3 l,float r){
 float3 h=normalize(v+l);
 float nh=saturate(dot(n,h)),nv=saturate(dot(n,v)),nl=saturate(dot(n,l));
 float a=r*r,b=a*a;
 float den=nh*nh*(b-1)+1;
 float k=(r+1)*(r+1)*.125;
 return b*nl/(4*PI*den*den*(nv*(1-k)+k)*(nl*(1-k)+k));
}
// O atlas tem 4 x 2 ladrilhos: folha de rosto, texto, texto, Néfi, capítulo 1, capa, lombada, em branco.
float4 atlasTile(texture2d<float> atlas,int i,float2 t){
 t=clamp(t,.002,.998);
 return atlas.sample(pageFilter,(float2(i%4,i/4)+t)*float2(.25,.5));
}
fragment half4 shade(Surface in [[stage_in]],constant Uniform &c [[buffer(1)]],texture3d<half> vox [[texture(0)]],texture2d<float> atlas [[texture(1)]]){
 float3 p=in.p,n=normalize(in.normal);
 float3 v=normalize(c.aim.xyz+c.Z.xyz*c.Z.w-p);
 if(dot(n,v)<0)n=-n;
 float3 base=n;
 float2 uv=in.uv;
 int m=int(in.m+.5);
 Mat k=material(m);
 float3 f=k.c;float r=k.r;float metal=0;
 float px=max(length(dfdx(p)),length(dfdy(p)));   // centímetros de modelo por pixel
 if(m>=PAGE_TITLE){
  bool verso=uv.x>1.5;
  float u=verso?uv.x-2.:uv.x;
  float s=verso?1.-u:u;                      // 0 na lombada, 1 no corte da frente
  int tile=m==PAGE_BLANK?7:m-PAGE_TITLE;
  f*=atlasTile(atlas,tile,float2(u,1.-uv.y)).rgb;
  f*=.86+.14*smoothstep(0.,.07,s);           // a folha escurece ao entrar na lombada
  float fade=saturate(1.2-px*60.);
  f*=1.+.05*fade*(noise(float2(u*c.book.y,uv.y*c.book.z)*46.)-.5);   // fibra do papel
 }
 if(m==COVERART||m==SPINEART){
  float2 t=m==COVERART?float2(uv.x,1.-uv.y):float2(uv.y*(3.06/13.),uv.x);
  float gold=atlasTile(atlas,m==COVERART?5:6,t).r;
  float2 q=m==COVERART?uv*float2(c.book.y,c.book.z):uv*float2(c.book.z,3.06);
  float fade=saturate(1.2-px*90.);
  float g=noise(q*95.)-.5,g2=noise(q*95.+float2(31.7,11.3))-.5;
  n=normalize(n+float3(g,g2,0)*.11*fade*(1.-.6*gold));    // grão do couro sintético
  f=mix(f,float3(1.,.74,.33),gold);r=mix(r,.24,gold);metal=gold;
 }
 if(m==COVER){
  float fade=saturate(1.2-px*90.);
  n=normalize(n+float3(noise(uv*95.)-.5,noise(uv*95.+7.3)-.5,0)*.11*fade);
 }
 if(m==EDGE){
  // As folhas vistas de lado: linhas finas na altura.
  float fade=saturate(1.3-px*150.);
  f*=1.-.16*fade*hash2(float2(floor(uv.y/.011),3.));
  f*=.95+.05*noise(float2(uv.x*3.,uv.y*40.));
 }
 float3 refl=reflect(-v,n);
 float3 S=normalize(cross(base,abs(base.z)>.72?float3(0,1,0):float3(0,0,1)));
 float3 T=cross(S,base);
 float3 o=p+base*(1.05*VOX);
 half4 gather=0;
 for(int j=0;j<6;j++){
  float a=j*PI/3+.43;
  float3 d=(cos(a)*S+sin(a)*T)*.76+base*.65;
  gather+=cone(vox,o,d,base,.645,11,1.15*VOX);
 }
 gather*=.1666667h;
 float occ=clamp(1.-float(gather.a),.0,1.);
 float3 ambientTint=float3(gather.rgb);
 float3 key=normalize(float3(-.55,-.50,1));
 float3 rim=normalize(float3(.77,.43,.65));
 float ks=1.-cone(vox,o,key,base,.235,19,1.7*VOX).a;
 float rs=1.-cone(vox,o,rim,base,.36,14,1.85*VOX).a;
 float vis=ks*.51+rs*.18+occ*.31;
 float3 sky=studio(refl,p,r);
 float3 f0=mix(float3(.04),f,metal);
 float ndv=saturate(dot(n,v));
 float3 F=fresnel(f0,ndv,r);
 half4 mirror=cone(vox,o,refl,base,.115+r*.47,17,1.3*VOX);
 float3 radiance=sky*(1.-mirror.a)+float3(mirror.rgb)*(.103+.48*vis);
 float3 warm=float3(1.08,.953,.786),cool=float3(.515,.695,.88);
 float ndk=saturate(dot(n,key)),ndr=saturate(dot(n,rim));
 float3 spec=ks*warm*.068*ggx(n,v,key,r+.113)+rs*cool*.059*ggx(n,v,rim,r+.117);
 // Metal (o dourado): o corpo vem todo do reflexo. Não metal: difuso mais um reflexo fraco.
 float3 metalBody=F*(radiance*(.147+.853*vis)+spec+ks*warm*.157*ndk+rs*cool*.117*ndr+.044*ambientTint+.039*occ)*(.23+.77*occ);
 float3 diffuse=f*(ks*warm*1.55*ndk+rs*cool*.75*ndr+float3(.17,.20,.26)*occ+.3*ambientTint*occ);
 float3 coat=F*(radiance*(.25+.75*vis)+spec*4.)*(.3+.7*occ);
 if(m>=ENDPAPER)coat*=.35;       // papel: quase sem brilho
 float3 color=mix(diffuse+coat,metalBody,metal);
 float z=dot(p-c.aim.xyz,c.Z.xyz);
 float blur=min(10.f,abs(z)*c.extra.z);
 return half4(half3(min(color,3.2f)),half(blur));
}
constexpr sampler screen(coord::pixel,filter::linear,address::clamp_to_edge);
kernel void resolve(texture2d<half> film [[texture(0)]],texture2d<half,access::read_write> out [[texture(1)]],constant Uniform &c [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 float sc=float(film.get_width())/out.get_width();
 half4 v=film.sample(screen,(float2(id)+.5)*sc);
 if(c.jitter.z>0.)v=mix(out.read(id),v,half(1.f/(c.jitter.z+1)));
 out.write(v,id);
}
kernel void lens(texture2d<half> film [[texture(0)]],device uchar4 *dst [[buffer(0)]],constant Uniform &c [[buffer(1)]],uint2 id [[thread_position_in_grid]]){
 int w=film.get_width(),h=film.get_height();
 float2 uv=(float2(id)+.5),st=uv/float2(w,h)-.5;
 float4 center=float4(film.read(id));
 float3 backdrop=mix(float3(.0013,.002,.0046),float3(.024,.04,.066),exp(-4.6*dot(st+float2(.05,-.06),st+float2(.05,-.06))));
 if(center.w<0)center=float4(backdrop+center.rgb,0);
 float coc=center.w*w/1080.;
 float3 rgb=center.rgb;
 if(coc>.43){
  float3 sum=rgb;
  float weight=1.;
  // Espiral girada por pixel e por quadro: um desfoque grande vira grão fino, não cópias da borda.
  float turn=6.2831853*hash2(float2(id)+fract(c.extra.x*7.31)*91.7);
  float2 q=float2(sin(turn),cos(turn));
  int count=coc<1.6?12:72;
  for(int i=0;i<count;i++){
   q=float2(-.737369*q.x-.67549*q.y,.67549*q.x-.737369*q.y);
   float2 off=q*(sqrt((i+.5)/count)*min(coc,8.5));
   float4 v=float4(film.sample(screen,uv+off));
   if(v.a<0)v=float4(backdrop,0);
   float l=.18+.82*smoothstep(0.,.56*center.a,v.a);
   weight+=l;sum+=l*v.rgb;
  }
  rgb=sum/weight;
 }
 float3 bloom=0;
 for(int i=0;i<16;i++){
  float a=i*2.4;
  float2 d=float2(cos(a),sin(a))*(1+i*.99)*w/1080.;
  float3 col=float3(film.sample(screen,uv+d).rgb);
  bloom+=max(col-1.42,0.);
 }
 rgb=(rgb+bloom*.0026)*(.731-.84*dot(st,st));
 // Ombro de filme, sombras levemente frias, saída sRGB.
 rgb=rgb*(rgb*2.51+.03)/(rgb*(rgb*2.43+.59)+.14);
 rgb=powr(saturate(rgb),float3(.485));
 rgb+=float3(.004,.006,.011);
 rgb+=(hash2(float2(id))-.5)/255.;
 dst[id.y*w+id.x]=uchar4(uchar3(saturate(rgb)*255),255);
}
