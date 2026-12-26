// O modelo: um livro de capa flexível, em centímetros. A lombada fica em x = 0 e as páginas vão para +x.
// Cada vértice leva o material e o grupo: o grupo 0 é o miolo parado (com a contracapa), o 1 é a capa da
// frente e os seguintes são as folhas que viram. Modelo ilustrativo, escrito para este projeto.
#pragma once
#include <vector>
#include <cmath>
#include <algorithm>
#include <cstdio>
using namespace std;
constexpr double PI=M_PI,tau=2*PI,deg=PI/180;
struct V {float x,y,z,nx,ny,nz,u,v,m;};
vector<V> vertices;
// A ordem é a mesma do enum em estudio.metal.
enum Mats{COVER=1,COVERART,SPINEART,ENDPAPER,EDGE,PAGE_TITLE,PAGE_TEXT,PAGE_TEXT2,PAGE_NEFI,PAGE_CAP,PAGE_BLANK};
const double LARG=13.0,ALT=19.5;      // página
const double CAPA=.06;                // espessura da capa
const double TOPO=3.0;                // altura do miolo fechado (a capa da frente vai de TOPO a TOPO+CAPA)
const int FOLHAS=26;                  // folhas que viram
const double FOLHA=.03;               // espessura de cada uma
const double EIXO=TOPO-FOLHAS*FOLHA;  // altura do eixo da lombada: o nível das duas páginas do livro aberto
enum Groups{MIOLO,CAPA_FRENTE,FOLHA0,GRUPOS=FOLHA0+FOLHAS};
int group=0;
void put(double x,double y,double z,double nx,double ny,double nz,double u,double v,int m){
 vertices.push_back(V{float(x),float(y),float(z),float(nx),float(ny),float(nz),float(u),float(v),float(m+32*group)});
}
// Chapa de z0 a z1 dividida ao longo de x (para poder curvar) e de y, com um material por face.
// De cima: u de 0 (lombada) a 1 (corte da frente). De baixo: o mesmo espelhado e somado de 2, para a página
// ler direito depois de virada e o shader saber que é verso.
struct Faces{int cima,baixo,corte,lombada;};
void chapa(double z0,double z1,Faces f,int nx=44,int ny=6){
 auto X=[&](int i){return LARG*i/nx;};
 auto Y=[&](int j){return -ALT/2+ALT*j/ny;};
 auto face=[&](double xa,double ya,double xb,double yb,double z,double nz,int m){
  auto uv=[&](double x,double y){
   double u=x/LARG,v=(y+ALT/2)/ALT;
   put(x,y,z,0,0,nz,nz>0?u:3-u,v,m);
  };
  uv(xa,ya);uv(xb,ya);uv(xb,yb);uv(xa,ya);uv(xb,yb);uv(xa,yb);
 };
 for(int i=0;i<nx;i++)for(int j=0;j<ny;j++){
  face(X(i),Y(j),X(i+1),Y(j+1),z1,1,f.cima);
  face(X(i),Y(j),X(i+1),Y(j+1),z0,-1,f.baixo);
 }
 // Cabeça e pé: u ao longo da página, v = altura (para as linhas do corte).
 for(int i=0;i<nx;i++)for(double s:{-1.,1.}){
  double y=s*ALT/2,xa=X(i),xb=X(i+1);
  put(xa,y,z0,0,s,0,xa,z0,f.corte);put(xb,y,z0,0,s,0,xb,z0,f.corte);put(xb,y,z1,0,s,0,xb,z1,f.corte);
  put(xa,y,z0,0,s,0,xa,z0,f.corte);put(xb,y,z1,0,s,0,xb,z1,f.corte);put(xa,y,z1,0,s,0,xa,z1,f.corte);
 }
 for(int j=0;j<ny;j++){
  double ya=Y(j),yb=Y(j+1);
  // Corte da frente.
  put(LARG,ya,z0,1,0,0,ya,z0,f.corte);put(LARG,yb,z0,1,0,0,yb,z0,f.corte);put(LARG,yb,z1,1,0,0,yb,z1,f.corte);
  put(LARG,ya,z0,1,0,0,ya,z0,f.corte);put(LARG,yb,z1,1,0,0,yb,z1,f.corte);put(LARG,ya,z1,1,0,0,ya,z1,f.corte);
  // Lombada: u = posição de leitura (da cabeça para o pé), v = altura sobre a espessura do livro.
  auto lo=[&](double y,double z){put(0,y,z,-1,0,0,(ALT/2-y)/ALT,z/(TOPO+CAPA),f.lombada);};
  lo(ya,z0);lo(yb,z0);lo(yb,z1);lo(ya,z0);lo(yb,z1);lo(ya,z1);
 }
}
void makeModel(){
 group=MIOLO;
 chapa(0,CAPA,{COVER,COVER,COVER,SPINEART});              // contracapa
 chapa(CAPA,EIXO,{PAGE_CAP,COVER,EDGE,SPINEART});         // miolo parado; em cima, a página do capítulo 1
 group=CAPA_FRENTE;
 chapa(TOPO,TOPO+CAPA,{COVERART,ENDPAPER,COVER,SPINEART});
 for(int i=0;i<FOLHAS;i++){
  group=FOLHA0+i;
  int frente=i==0?PAGE_TITLE:i%2?PAGE_TEXT:PAGE_TEXT2;
  int verso=i==FOLHAS-1?PAGE_NEFI:i==0?PAGE_BLANK:i%2?PAGE_TEXT2:PAGE_TEXT;
  chapa(TOPO-(i+1)*FOLHA,TOPO-i*FOLHA,{frente,verso,EDGE,SPINEART});
 }
}
