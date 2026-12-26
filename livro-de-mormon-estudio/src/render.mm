// Hospedeiro Metal sem janela: voxeliza a cena, desenha, acumula as amostras e escreve RGBA na saída padrão.
// Derivado de src/render.mm do filme "Inside the Watch", de Marina (@itsmarinasid), licença MIT.
// Mudou: geometria fixa com a pose por grupo no uniforme, um volume por quadro, obturador com tempo
// por amostra e o atlas das páginas impressas.
#import <Metal/Metal.h>
#include <simd/simd.h>
#include <chrono>
#include <fstream>
#include "tomada.h"
void check(NSError *err){if(err){fprintf(stderr,"%s\n",err.localizedDescription.UTF8String);exit(2);}}
typedef id<MTLTexture> Tex;
const int GX=400,GY=384,GZ=512;      // voxels de 0,8 mm
const int LW=8192,LH=6144;           // atlas das páginas: 4 x 2 ladrilhos de 2048 x 3072
const double OBTURADOR=.12;          // fração do quadro com o obturador aberto: curto, senão a folha vista de perfil vira um pente
int main(int argc,char **argv){@autoreleasepool{
 if(argc<6){fprintf(stderr,"Uso: renderer largura escala primeiro fim passo [amostras]  (RGBA na saída padrão)\n");return 1;}
 int w=atoi(argv[1]),h=w*16/9,sc=atoi(argv[2]),first=atoi(argv[3]),last=atoi(argv[4]),step=atoi(argv[5]);
 int spp=argc>6?atoi(argv[6]):1;
 if(spp!=1&&spp!=4&&spp!=8&&spp!=16)return 3;
 if(w<9||w>2160||w%9||sc<1||sc>2||first<0||last>int(DURACAO*30)+1||step<1)return 3;
 auto dev=MTLCreateSystemDefaultDevice();
 if(!dev){fprintf(stderr,"GPU Metal indisponível\n");return 1;}
 auto queue=[dev newCommandQueue];
 NSError *err=nil;
 auto code=[NSString stringWithContentsOfFile:@"src/estudio.metal" encoding:NSUTF8StringEncoding error:&err];check(err);
 auto lib=[dev newLibraryWithSource:code options:nil error:&err];
 if(!lib)check(err);
 const auto hdr=MTLPixelFormatRGBA16Float,depth=MTLPixelFormatDepth32Float;
 auto pass=[&](NSString* vs,NSString* fs,bool z){
  auto d=[MTLRenderPipelineDescriptor new];d.vertexFunction=[lib newFunctionWithName:vs];d.fragmentFunction=[lib newFunctionWithName:fs];
  if(z){d.depthAttachmentPixelFormat=depth;d.colorAttachments[0].pixelFormat=hdr;}else d.rasterSampleCount=1;
  NSError *e=nil;
  auto r=[dev newRenderPipelineStateWithDescriptor:d error:&e];if(!r)check(e);return r;
 };
 auto compute=[&](NSString *name){
  NSError *e=nil;auto p=[dev newComputePipelineStateWithFunction:[lib newFunctionWithName:name] error:&e];if(!p)check(e);return p;
 };
 auto voxel=pass(@"ortho",@"voxel",false),shade=pass(@"view",@"shade",true);
 auto clearGrid=compute(@"clearGrid"),fillGrid=compute(@"fillGrid"),resolve=compute(@"resolve"),lens=compute(@"lens");
 MTLDepthStencilDescriptor *desc=[MTLDepthStencilDescriptor new];desc.depthCompareFunction=MTLCompareFunctionLess;desc.depthWriteEnabled=YES;
 auto ztest=[dev newDepthStencilStateWithDescriptor:desc];
 auto tex=[&](int w,int h,MTLPixelFormat fmt,MTLTextureUsage use){
  auto td=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:w height:h mipmapped:NO];
  td.usage=use;td.storageMode=MTLStorageModePrivate;return [dev newTextureWithDescriptor:td];
 };
 auto gridDesc=[MTLTextureDescriptor new];
 gridDesc.textureType=MTLTextureType3D;gridDesc.pixelFormat=MTLPixelFormatRGBA8Unorm;
 gridDesc.width=GX;gridDesc.height=GY;gridDesc.depth=GZ;gridDesc.mipmapLevelCount=8;
 gridDesc.storageMode=MTLStorageModePrivate;
 gridDesc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
 Tex grid=[dev newTextureWithDescriptor:gridDesc];
 gridDesc.mipmapLevelCount=1;
 Tex stop=[dev newTextureWithDescriptor:gridDesc];
 // Atlas das páginas: cor em sRGB, com mipmaps.
 auto ld=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm_sRGB width:LW height:LH mipmapped:YES];
 ld.usage=MTLTextureUsageShaderRead|MTLTextureUsageRenderTarget;
 Tex atlas=[dev newTextureWithDescriptor:ld];
 {
  std::ifstream f("build/atlas.rgba",std::ios::binary);
  std::vector<char> px(size_t(LW)*LH*4);f.read(px.data(),px.size());
  if(!f){fprintf(stderr,"falta build/atlas.rgba: rode o build.sh\n");return 2;}
  [atlas replaceRegion:MTLRegionMake2D(0,0,LW,LH) mipmapLevel:0 withBytes:px.data() bytesPerRow:LW*4];
  auto cm=[queue commandBuffer];auto blit=[cm blitCommandEncoder];[blit generateMipmapsForTexture:atlas];[blit endEncoding];
  [cm commit];[cm waitUntilCompleted];check(cm.error);
 }
 Tex target=tex(w*sc,h*sc,hdr,MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead);
 Tex zbuf=tex(w*sc,h*sc,depth,MTLTextureUsageRenderTarget);
 Tex film=tex(w,h,hdr,MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite);
 auto bytes=w*h*4;
 auto buf=[dev newBufferWithLength:bytes options:MTLResourceStorageModeShared];
 auto solid=[MTLRenderPassDescriptor new];solid.renderTargetWidth=GX;solid.renderTargetHeight=GY;solid.defaultRasterSampleCount=1;
 auto beauty=[MTLRenderPassDescriptor new];auto att=beauty.colorAttachments[0];att.texture=target;
 att.loadAction=MTLLoadActionClear;att.storeAction=MTLStoreActionStore;att.clearColor=MTLClearColorMake(0,0,0,-1.);
 beauty.depthAttachment.texture=zbuf;beauty.depthAttachment.loadAction=MTLLoadActionClear;beauty.depthAttachment.storeAction=MTLStoreActionDontCare;beauty.depthAttachment.clearDepth=1.;
 makeModel();
 auto geometry=[dev newBufferWithBytes:vertices.data() length:vertices.size()*sizeof(V) options:MTLResourceStorageModeShared];
 const NSUInteger count3=vertices.size();
 fprintf(stderr,"%lu triângulos\n",(unsigned long)count3/3);
 const auto start=chrono::steady_clock::now();
 int count=0;
 for(int i=first;i<last;i+=step){@autoreleasepool{
  auto cm=[queue commandBuffer];
  Uniform u=shot(i/30.);
  auto run=[&](id<MTLComputePipelineState> kernel,Tex a,Tex b,int x,int y,int z=1){
   auto en=[cm computeCommandEncoder];[en setComputePipelineState:kernel];[en setTexture:a atIndex:0];
   if(b)[en setTexture:b atIndex:1];
   if(kernel==resolve||kernel==lens)[en setBytes:&u length:sizeof(u) atIndex:1];
   if(kernel==lens)[en setBuffer:buf offset:0 atIndex:0];
   [en dispatchThreads:MTLSizeMake(x,y,z) threadsPerThreadgroup:MTLSizeMake(16,8,1)];
   [en endEncoding];
  };
  auto draw=[&](MTLRenderPassDescriptor *pass,id<MTLRenderPipelineState> pipe){
   auto en=[cm renderCommandEncoderWithDescriptor:pass];
   [en setRenderPipelineState:pipe];
   [en setVertexBuffer:geometry offset:0 atIndex:0];
   [en setVertexBytes:&u length:sizeof(u) atIndex:1];
   if(pipe==shade){
    [en setDepthStencilState:ztest];[en setFragmentBytes:&u length:sizeof(u) atIndex:1];
    [en setFragmentTexture:atlas atIndex:1];
   }
   [en setFragmentTexture:grid atIndex:0];
   if(pipe==voxel)[en setFragmentTexture:stop atIndex:2];
   [en drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:count3];
   [en endEncoding];
  };
  // O volume é montado uma vez por quadro, no instante central.
  run(clearGrid,grid,nil,GX,GY,GZ);
  run(clearGrid,stop,nil,GX,GY,GZ);
  draw(solid,voxel);
  run(fillGrid,grid,stop,GX,GY);
  auto blit=[cm blitCommandEncoder];[blit generateMipmapsForTexture:grid];[blit endEncoding];
  for(int j=0;j<spp;j++){
   double t=spp==1?i/30.:(i+((j+.5)/spp-.5)*OBTURADOR)/30.;
   u=shot(max(0.,t));
   float jx=(j+.5f)/spp-.5f,jy=((j*3)%spp+.5f)/spp-.5f;
   u.jitter={2*jx/w,2*jy/h,float(j),0};
   draw(beauty,shade);
   run(resolve,target,film,w,h);
  }
  run(lens,film,nil,w,h);
  [cm commit];[cm waitUntilCompleted];check(cm.error);
  if(fwrite(buf.contents,1,bytes,stdout)!=bytes)return 4;
  count++;double elapsed=chrono::duration<double>(chrono::steady_clock::now()-start).count();
  if(count<3||count%24==0||i+step>=last)fprintf(stderr,"quadro %d (%d) %.2f s no total, %.3f s/quadro, %.3f s de GPU\n",i,count,elapsed,elapsed/count,cm.GPUEndTime-cm.GPUStartTime);
 }}
}}
