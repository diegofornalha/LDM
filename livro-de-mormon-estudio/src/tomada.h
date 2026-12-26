// A tomada: trilho da câmera, foco e a pose de cada folha em cada instante.
// O jeito de interpolar o trilho segue v2/shot.h do filme "Inside the Watch", de Marina (@itsmarinasid),
// licença MIT. A coreografia e a curvatura das folhas são deste projeto.
#pragma once
#include <simd/simd.h>
#include "livro.h"
using F3=simd_float3;
using F4=simd_float4;
// book: altura do eixo, largura e altura da página, profundidade do vale da lombada.
// world: pose do livro inteiro. m[3g]: ângulo na lombada, curvatura e torção do grupo g (capa e folhas).
struct Uniform {F4 X,Y,Z,aim,jitter,extra,book;F4 world[3];F4 m[96];};
const double DURACAO=8.;       // teste de movimento
double ease(double a,double b,double x){
 double u=clamp((x-a)/(b-a),0.,1.);return u*u*u*(u*(6*u-15)+10);
}
struct Mark{double t,eyeX,eyeY,eyeZ,x,y,z,width,bank;};
const Mark marks[]={
 {0,    -8,-27,30,   6.3,0,1.6,   25,-4},    // fechado, de três quartos: capa, lombada e pé
 {1.1,  -7,-28,31,   6.0,0,1.8,   25,-3},
 {2.5,  -4,-27,33,   1.5,.5,3.0,  33,-1},    // a capa abriu: cabe o livro aberto inteiro
 {4.3,  -1,-24,35,   0,.5,3.2,    33,0},     // as folhas passam
 {5.7,  0,-21,34,    0,.3,2.2,    31,0},     // aberto em 1 Néfi 1
 {6.4,  -1,-20,33,   -1.2,.2,2.1, 28,0},     // segura a abertura inteira: o Néfi à esquerda, o versículo 1 à direita
 {7.4,  -4.6,-15,29, -5.2,0,2.0,  19.5,0},
 {8.0,  -5.6,-13.5,27.5, -6.2,0,1.9, 17.5,0}   // termina na página do Néfi, em pé no quadro
};
Mark rail(double t){
 const int n=sizeof(marks)/sizeof(Mark)-1;
 t=clamp(t,0.,marks[n].t);
 int j=0;while(j<n-1&&t>marks[j+1].t)++j;
 Mark a=marks[j],b=marks[j+1],p=j?marks[j-1]:a,q=j+1<n?marks[j+2]:b;
 if(!j)p.t=a.t-1;if(j==n-1)q.t=b.t+1;
 double dt=b.t-a.t,u=(t-a.t)/dt;
 auto get=[&](double Mark::*k){
  double l=(a.*k-p.*k)/(a.t-p.t),d=(b.*k-a.*k)/dt,r=(q.*k-b.*k)/(q.t-b.t);
  auto slope=[](double a,double b){return a*b<=0.?0.:2*a*b/(a+b);};
  return a.*k+(3-2*u)*u*u*(b.*k-a.*k)+dt*u*(1-u)*((1-u)*slope(l,d)-u*slope(d,r));
 };
 return {t,get(&Mark::eyeX),get(&Mark::eyeY),get(&Mark::eyeZ),get(&Mark::x),get(&Mark::y),get(&Mark::z),get(&Mark::width),get(&Mark::bank)};
}
// Uma folha virando. O ângulo na lombada vai de 0 a 180 graus; a ponta sobe antes da base (curvatura
// positiva) e pousa depois dela (negativa). Com curva*LARG abaixo de 1,2 o ângulo de todo ponto da folha
// só cresce com o tempo, então folhas vizinhas, que só diferem no atraso, não se atravessam.
struct Pose{double angulo,curvatura,torcao;};
Pose virar(double inicio,double dura,double curva,double t){
 double x=clamp((t-inicio)/dura,0.,1.),u=x*x*(3-2*x);
 double w=clamp((u-.12)/.76,0.,1.);
 return {PI*w*w*w*(w*(6*w-15)+10),curva/LARG*sin(tau*u),-.16/(LARG*ALT/2)*sin(tau*u)};
}
// Quando cada coisa acontece.
const double CAPA_INICIO=1.0,CAPA_DURA=1.7;
const double FOLHA_INICIO=2.75,FOLHA_DURA=1.15;      // a folha de rosto
const double CASCATA_INICIO=3.2,CASCATA_DURA=1.0;
// Atraso da folha i da cascata. O intervalo muda de folha para folha e nunca é múltiplo do quadro (1/30 s):
// com um passo fixo de dois quadros a cascata repetia a mesma pose de dois em dois quadros e parecia parada.
double atraso(int i){
 double t=0;
 for(int j=1;j<i;j++)t+=.083-.034*sin(PI*j/(FOLHAS-1.))+.011*sin(j*2.399);
 return t;
}
Uniform shot(double t){
 Mark c=rail(t);
 F3 aim={float(c.x),float(c.y),float(c.z)};
 F3 eye={float(c.eyeX),float(c.eyeY),float(c.eyeZ)};
 F3 z=simd_normalize(eye-aim);
 F3 x0=simd_normalize(simd_cross(F3{0,0,1},z)),y0=simd_cross(z,x0);
 F3 x=x0*float(cos(c.bank*deg))+y0*float(sin(c.bank*deg));
 F3 y=simd_cross(z,x);
 Uniform u={simd_make_float4(x,2/c.width),simd_make_float4(y,1.125/c.width),simd_make_float4(z,simd_length(eye-aim)),simd_make_float4(aim,0)};
 double wide=clamp((c.width-10)/30,0.,1.);
 // extra: tempo, perto do plano de corte, força do desfoque, primeiro grupo que curva
 u.extra={float(t),float(clamp(.02*simd_length(eye-aim),.05,1.)),float(clamp(4./c.width,.03,1.5)*(1-.45*wide)),float(CAPA_FRENTE)};
 // O vale da lombada aparece enquanto a capa abre.
 u.book={float(EIXO),float(LARG),float(ALT),float(.42*ease(CAPA_INICIO+.2,CAPA_INICIO+CAPA_DURA,t))};
 // O livro flutua um pouco.
 double sobe=.10*sin(tau*t/8.);
 u.world[0]={1,0,0,0};u.world[1]={0,1,0,0};u.world[2]={0,0,1,float(sobe)};
 for(int g=0;g<32;g++){u.m[3*g]={0,0,0,0};u.m[3*g+1]={0,0,0,0};u.m[3*g+2]={0,0,0,0};}
 auto pose=[&](int g,Pose p){u.m[3*g]={float(p.angulo),float(p.curvatura),float(p.torcao),0};};
 pose(CAPA_FRENTE,virar(CAPA_INICIO,CAPA_DURA,.42,t));
 pose(FOLHA0,virar(FOLHA_INICIO,FOLHA_DURA,.8,t));
 for(int i=1;i<FOLHAS;i++)pose(FOLHA0+i,virar(CASCATA_INICIO+atraso(i),CASCATA_DURA,.85,t));
 return u;
}
