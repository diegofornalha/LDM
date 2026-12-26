# Especificação de estilo: corte 3D "o que tem dentro"

Referência única: `referencias/voyage-cruzeiro.mp4` (o filme "Voyage" do kit de corte 3D do zeshflow, MIT,
reconstruído nesta máquina em 22 dez 2026). 1080 × 1920, 30 qps, 24 s, com áudio AAC. Olhei o filme inteiro em
folhas de 0,5 s (`analise/ref-folha/`) e quadro a quadro a abertura do corte (`ref-abertura.png`, 3,87 a 4,10 s) e
a entrada no interior (`ref-entrada.png`, 6,87 a 7,10 s).

Com um clipe só, a separação entre o que é do formato e o que é do episódio é **Interpretação**; apoiei-a no guia
de formato `corte-3d.md` da skill e nos textos do kit.

## 1. O formato em um parágrafo
Um objeto grande e familiar é visto por fora, já com a câmera em movimento; a casca se abre de um jeito limpo e
controlado; a câmera entra e passa por uma sequência de espaços bem diferentes entre si, um a cada 1 a 2 s, ligados
por movimento contínuo; no fim ela recua, o objeto se fecha e o último quadro lembra o primeiro. Continua-se
assistindo porque a pergunta "o que tem aí dentro?" é respondida uma camada de cada vez. (**Interpretação**, alta.)

## 2. Quadro e composição
- **Observado:** vertical 9:16. O navio ocupa de 40 a 60% da largura na abertura (0,0 a 3,0 s) e a largura toda
  quando o corte está aberto (4,5 a 6,5 s). Nos interiores o ambiente enche o quadro inteiro (8,0 a 19,5 s).
- **Observado:** não há texto na tela. O terço de baixo fica livre de assunto importante só nos planos gerais.
- **Interpretação:** área segura para legenda no terço inferior, por volta de 75 a 80% da altura.

## 3. Linguagem visual
- **Observado:** 3D com cara de maquete polida: geometria limpa, muito elemento repetido em escala (varandas,
  cadeiras, espreguiçadeiras, canos), materiais simples e saturados, sem personagens.
- **Observado:** paleta do exterior em azul-petróleo (mar, por volta de #2E8C96) e branco; interiores "nobres" em
  madeira quente, dourado e verde-esmeralda (9,0 a 14,0 s); interiores "técnicos" em aço claro, laranja e
  turquesa (14,5 a 19,5 s). O contraste entre zonas é o que separa um ambiente do outro.
- **Observado:** luz de sol dura por fora, com sombra projetada; por dentro, lâmpadas quentes visíveis (lustre do
  átrio em 9,0 s, pendentes do restaurante em 11,0 s).

## 4. Câmera
- **Observado:** um único plano contínuo, sem corte. Já se move no quadro 0. Abre num três-quartos alto (0 a 3 s),
  desce para o perfil enquanto o corte abre (3 a 6 s), mergulha no convés (6,9 a 7,1 s há borrão de movimento) e
  desce andar por andar; volta ao plano geral em 20 s.
- **Observado:** grande-angular nos interiores (campo de visão declarado no código: 60 a 70°).
- **Interpretação:** a velocidade varia: lenta nos planos gerais, rápida nas passagens entre ambientes, com
  suavização nas duas pontas.

## 5. Movimento e tempo
- **Observado:** o corte abre em cerca de 2,3 s (3,0 a 5,3 s): dois painéis da fachada deslizam para os lados.
  Fecha de 21,5 a 23,5 s.
- **Observado:** aparece um ambiente novo a cada 1,5 a 2,5 s entre 7 e 19,5 s (seis ambientes em 12,5 s).
- **Observado:** dentro dos ambientes quase nada se mexe além da câmera; o mar e a esteira se movem por fora.

## 6. Transições e revelações
- **Observado:** a revelação principal é mecânica e legível: a casca sai inteira, sem dissolver.
- **Observado:** entre ambientes a ligação é a própria descida da câmera pela borda do corte (12,0 a 13,0 s mostra
  dois andares ao mesmo tempo).

## 7. Texto e legendas
- **Observado:** nenhum texto no original.
- Decisão já tomada com a pessoa na versão em português do cruzeiro: cartela centrada no terço inferior, nome em
  caixa alta e uma linha de apoio, cerca de 1,5 a 2,5 s na tela.

## 8. Som
Medido, não ouvido: volume médio de -21,3 dB e pico de -5,7 dB. Segundo o código do kit, é ambiente sintetizado
(mar, movimento mecânico na abertura, tons por ambiente), sem narração e sem música.

## 9. Estrutura
Gancho (0 a 3 s, objeto inteiro em movimento) → abertura (3 a 5,3 s) → plano geral do corte (5,3 a 6,5 s) →
seis ambientes de cima para baixo (7 a 19,5 s) → plano geral, fechamento e volta ao enquadramento inicial
(20 a 24 s). Fecha em laço.

## 10. O que se repete e o que é do episódio (Interpretação)
| Do formato | Do episódio |
|---|---|
| Vertical, plano único, câmera já em movimento | Navio, mar, esteira |
| Objeto familiar inteiro → abre → dentro → fecha | Fachada que desliza para os lados |
| Um espaço novo a cada 1,5 a 2,5 s | Piscina, átrio, restaurante, suítes, cozinha, máquinas |
| Contraste forte de material e luz entre zonas | Paleta madeira/dourado/verde e aço/laranja |
| Maquete polida, detalhe repetido dá a escala | Sem personagens |
| Volta ao enquadramento da abertura | |

## 11. O mais difícil por código
- O livro abrir de um jeito que pareça papel e encadernação, não duas caixas girando: curva das páginas na
  dobra, lombada, folhas virando com curvatura.
- Cada história ler em um segundo, no tamanho do celular, sem depender de personagens realistas.
- Dourado da capa: metal precisa de algo para refletir, senão fica preto.
- Preencher o quadro vertical com um livro aberto, que é deitado: a cena precisa crescer para cima.

## 12. Plano para o assunto
**Pergunta:** o que tem dentro do Livro de Mórmon?

O livro faz o papel do navio; abrir o livro faz o papel do corte; cada história é um "ambiente" que sobe das
páginas como um livro pop-up, com a câmera passando de uma para a outra. Entre histórias, uma folha vira.

Proposta para o filme inteiro, cerca de 28 s, 1080 × 1920, 30 qps:

| Tempo | Batida | Fonte |
|---|---|---|
| 0 a 2 s | Livro fechado sobre a mesa, câmera já se aproximando, título dourado | — |
| 2 a 4 s | O livro se abre, luz dourada, folhas viram | — |
| 4 a 8 s | Néfi constrói um navio e a família atravessa o mar | 1 Néfi 17–18 |
| 8 a 12 s | A árvore da vida e a barra de ferro | 1 Néfi 8 |
| 12 a 16 s | O capitão Morôni e o estandarte da liberdade | Alma 46 |
| 16 a 20 s | Os dois mil jovens guerreiros | Alma 53; 56 |
| 20 a 24 s | Morôni guarda as placas no monte | Mórmon 8; Morôni 10 |
| 24 a 28 s | As histórias se recolhem, o livro fecha, volta ao primeiro quadro | — |

Os cenários são ilustrativos: o texto não descreve o navio de Néfi ("não segundo a maneira dos homens",
1 Néfi 18:2), nem a aparência das pessoas.

## 13. Formas de construir nesta máquina
1. **Blender 4.5 com Python, Eevee (recomendada).** Texto 3D da capa com acentos, materiais e luz suave prontos,
   profundidade de campo de miniatura, render rápido na GPU. Não faz bem: reflexo fiel no metal (aproximação) e
   papel dobrando de verdade (uso curvas animadas).
2. **Renderizador Metal próprio, como o do kit.** Controle total e muito rápido, mas texto, luz suave e
   profundidade de campo teriam de ser escritos do zero.
3. **Blender com Cycles.** Luz e reflexo melhores, porém minutos por quadro; com a máquina dividida com as
   séries, só valeria para o render final.

## 14. Perguntas para a pessoa
1. Quais histórias entram? A lista acima é proposta.
2. A visita de Cristo às Américas (3 Néfi 11) entra? Se sim, como mostrar: só o templo e a luz descendo, sem
   figura?
3. Som: só ambiente sintetizado, como na referência, ou narração sua por cima?
4. Este filme é uma peça avulsa ou vira abertura da série do Flovatar?
