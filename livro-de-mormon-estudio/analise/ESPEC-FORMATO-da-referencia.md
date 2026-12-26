# Especificação de estilo: vista explodida de um mecanismo

Referência: um clipe só, `referencias/inside-the-watch.mp4` (1080×1920, 30 qps, 14 s, com áudio AAC),
renderizado nesta máquina a partir do código do Mechanical Watch Playbook, de Marina (@itsmarinasid), MIT.
Com um clipe só, a separação entre o que é do formato e o que é do episódio é **Interpretação**.
Os instantes vêm das folhas em `analise/folhas-ref/` (um quadro a cada 0,5 s).

## 1. O formato em um parágrafo
Um objeto conhecido aparece inteiro, flutuando num fundo escuro, e em um segundo começa a se desmontar no
ar, camada por camada. A câmera, sem corte nenhum, mergulha entre as camadas até um macro das peças que se
movem, recua e o objeto se remonta até o quadro de abertura, fechando o laço. Continua-se vendo porque a
cada segundo aparece uma camada nova e porque as peças seguem funcionando enquanto estão separadas.
**Interpretação**, segura.

## 2. Quadro e composição
- **Observado:** vertical 9:16; objeto centrado, ocupando uns 60% da largura na abertura (0,0 s).
- **Observado:** na vista explodida a pilha ocupa a altura quase toda (3,0 a 4,0 s).
- **Observado:** no macro as peças saem pelos quatro lados do quadro (7,0 a 9,5 s).
- **Observado:** não há texto no clipe. Área segura para legenda: **Interpretação**, terço inferior.

## 3. Linguagem visual
- **Observado:** render 3D com cara de estúdio: metais escovados e polidos, reflexos de painéis de luz em
  faixas, sombra de contato suave, vidro translúcido (0,5 a 2,0 s).
- **Observado:** paleta: fundo azul-marinho quase preto (~#060B16) com um clarão suave no centro; ouro,
  aço, azul e pontos de vermelho-rubi nas peças.
- **Observado:** detalhe fino que aguenta o macro: dentes, chanfros, textura no fundo da platina (8,0 s).

## 4. Câmera
- **Observado:** um plano só, contínuo. Abre em três quartos de cima (0,0 s), gira e sobe um pouco na
  desmontagem (2,0 a 4,0 s), desce e entra entre as camadas (4,5 a 6,5 s), faz um macro rasante com pouca
  profundidade de campo (7,0 a 10,5 s) e recua (11,0 a 13,5 s).
- **Observado:** leve inclinação lateral que muda ao longo do plano; primeiro plano desfocado no macro.

## 5. Movimento e tempo
- **Observado:** as peças saem em sequência, não todas juntas, cada uma no próprio eixo, com aceleração e
  freada suaves (0,5 a 3,5 s). Parafusos giram ao sair.
- **Observado:** algo novo a cada 0,5 a 1 s durante a desmontagem; o macro dura uns 4 s.
- **Observado:** o mecanismo segue se movendo no macro (engrenagens, âncora, espiral: 7,0 a 10,5 s).

## 6. Transições e revelações
- **Observado:** não há corte. A revelação é a própria separação das camadas e a entrada da câmera.

## 7. Texto e legendas
- **Observado:** nenhum no clipe. As legendas deste projeto seguem a versão em português feita antes:
  rótulo dourado em caixa alta e uma ou duas linhas brancas no terço inferior, sobre uma faixa escura.

## 8. Som
Medido, não ouvido: volume médio de -37,7 dB, pico de -4,4 dB, cinco trechos abaixo de -45 dB com mais de
0,3 s. O README da referência descreve tiques, cliques e ar filtrado, todos sintetizados por código.

## 9. Estrutura
- **Observado:** gancho em 0 a 1 s (o cristal começa a subir), desmontagem até 4 s, mergulho de 4 a 7 s,
  macro de 7 a 11 s, remontagem de 11 a 14 s; o último quadro emenda no primeiro.

## 10. O que é do formato e o que é do episódio (Interpretação)
| Formato (repetir) | Episódio (não copiar) |
|---|---|
| Vertical, fundo escuro, objeto flutuando | O relógio, a pulseira, o mostrador |
| Plano único: abertura, explosão, mergulho, macro, recuo | O trajeto exato da câmera |
| Explosão escalonada por camada, peças no próprio eixo | Engrenagens, rubis, espiral |
| Peças funcionando no macro | A paleta ouro e azul |
| Estúdio: reflexo em faixas, pouca profundidade de campo no macro | Os sons de tique |
| Laço fechado | |

## 11. O mais difícil por código
- Materiais que aguentem o macro sem parecer plástico: o alumínio anodizado é liso e claro, mostra menos
  do que o ouro escovado.
- O notebook é um objeto deitado num quadro em pé: sobra espaço em cima e embaixo na abertura.
- Uma peça em dobradiça (a tampa), que o renderizador da referência não tinha.
- O interior do notebook tem pouco movimento: só as ventoinhas giram.

## 12. Plano para o assunto: um MacBook
Modelo ilustrativo no arranjo do MacBook Pro de 14": medidas externas públicas (31,26 × 22,12 × 1,55 cm),
placa ao fundo entre duas ventoinhas, tubo de calor de cobre até as aletas, seis células de bateria na
frente, alto-falantes nas laterais. Sem o logotipo da Apple e com papel de parede próprio.

| Tempo | Batida |
|---|---|
| 0 a 1 s | Gancho: notebook aberto com a tela acesa; o painel da tela se solta da tampa |
| 1 a 4 s | Explosão: teclas, trackpad, carcaça do teclado, dissipador, ventoinhas, placa, baterias, base |
| 4 a 6 s | Mergulho por baixo do teclado, entre as camadas |
| 6 a 8,5 s | Macro da ventoinha girando, com as aletas e o tubo de cobre |
| 8,5 a 11 s | Macro da placa: o processador, a memória, os componentes |
| 11 a 14 s | Recuo e remontagem até o quadro de abertura (laço) |

Duração 14 s, 1080×1920, 30 qps. O teste de movimento cobre de 0 a 8 s.

Fatos que as legendas afirmam e a fonte: duas ventoinhas e tubo de calor no MacBook Pro de 14" e 16"
(desmontagens públicas da iFixit); seis células de bateria no de 14" (idem); medidas externas (página de
especificações da Apple). Conferidos de memória, não numa consulta feita agora: confirmar antes do vídeo final.

## 13. Formas de construir nesta máquina
| Forma | Custo | |
|---|---|---|
| Renderizador Metal derivado do da referência (MIT) | Escrever modelo, materiais e a dobradiça; render em segundos | **Recomendada e usada** |
| Three.js num Chromium sem janela | Instalar pacotes; captura quadro a quadro lenta; luz de estúdio a refazer | |
| Blender com Python | Não está instalado (instalação grande) | |

O que o renderizador escolhido não faz bem: transparência (só o passe de vidro da referência, que não
trouxe), texturas (só a das legendas das teclas), sombras duras e reflexo de uma peça na outra com nitidez.

## 14. Perguntas para a pessoa
1. A cor: prata (como está) ou cinza-espacial?
2. Som no vídeo final: efeitos sintetizados por código, como na referência, ou sem som?
3. O texto das legendas e se a palavra "MacBook" fica.
