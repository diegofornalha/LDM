# O Livro de Mórmon se abre: código

Cada quadro é desenhado por código: `livro.py` monta a cena no Blender (livro, páginas, história, luz, câmera e
animação) e renderiza os quadros; `montar.sh` junta os quadros num mp4. O filme não leva texto por cima (pedido do
dono em 23 dez 2026): a montagem usa `sem-legendas.txt`, que é vazio. As pessoas da
história são os personagens da série do Flovatar, postos na cena como recortes de papel.

## Precisa de
- Blender 4.5 (nesta máquina: `~/Applications/Blender.app`), motor Eevee
- FFmpeg com libx264
- Google Chrome (sem janela), só para refazer o recorte de um personagem (ou desenhar legenda, se um dia voltar)
- O clone da série em `~/Desktop/meu-bot-video-flovatar` (a página `elenco/pagina.html` usa, só para leitura, o
  motor, as peças e a fonte Staatliches de `historias/000-elenco/`)
- A fonte Georgia Bold do macOS (`/System/Library/Fonts/Supplemental/Georgia Bold.ttf`) para o título da capa

## Renderizar do zero
Rode da pasta do projeto. `Q` é uma pasta de quadros fora do projeto (são centenas de MB). O render usa a GPU:
nesta máquina ele entra na fila da série, com `sh ~/.cache/videos-flovatar/vez.sh` na frente do comando do Blender.

```bash
B=~/Applications/Blender.app/Contents/MacOS/Blender
Q=/caminho/para/quadros

# prévia rápida, 360 px
$B -b --factory-startup --python src/livro.py -- --largura 360 --saida $Q/previa --amostras 8 --borrao 1
bash src/montar.sh $Q/previa src/sem-legendas.txt renders/previa.mp4 $Q/trab

# teste em tamanho final, 1080 × 1920
$B -b --factory-startup --python src/livro.py -- --largura 1080 --saida $Q/final --amostras 48 --borrao 1
bash src/montar.sh $Q/final src/sem-legendas.txt renders/teste-vN.mp4 $Q/trab

# versão horizontal (YouTube), 1920 × 1080: a mesma cena e a mesma câmera, com a tela deitada
$B -b --factory-startup --python src/livro.py -- --largura 1920 --deitado 1 --saida $Q/deitado --amostras 48 --borrao 1
bash src/montar.sh $Q/deitado src/sem-legendas.txt renders/teste-vN-horizontal.mp4 $Q/trab

# só alguns quadros, para conferir uma mudança
$B -b --factory-startup --python src/livro.py -- --largura 540 --saida $Q/olhar --quadros 20,80,150,239
```

Opções de `livro.py` (depois do `--`): `--largura` (a altura é 16:9 em pé; com `--deitado 1`, 16:9 deitado), `--saida`, `--quadros a,b,c`
(quadros soltos) ou `--ini`/`--fim`/`--passo` (trecho), `--amostras`, `--borrao 1` (borrão de movimento),
`--vista Standard|AgX` (tratamento de cor; `Standard` é o aprovado nos testes, mais vivo).

O render é repetível: sementes fixas e tempo dado pelo número do quadro, a 30 quadros por segundo.

## Onde mexer em `livro.py`
| O quê | Onde |
|---|---|
| Medidas do livro, tempos da abertura e das folhas | constantes no topo (`W, D, T`, `ABRE0`, `FOLHAS`, `SOBE`) |
| Cores e materiais (capa, ouro, página, mar, céu) | `criar_materiais` |
| Capa, miolo, lombada, título, folhas que viram | `criar_livro` |
| A história do navio (céu, sol, terra, ondas, navio) | `criar_historia_navio`, `criar_navio` |
| Quem está a bordo, onde e de que tamanho | a lista em `criar_navio`; `recorte_personagem` |
| Poeira dourada | `criar_poeira` |
| Mesa, luzes e o brilho que sai do livro | `criar_cenario` (a luz `brilho` apaga antes de o navio passar por ela; depois vale a `calor`) |
| Brilho do céu, rumo do navio, força da luz quente | `CEU_FORCA`, `RUMO`, `CALOR` no topo |
| Caminho da câmera e foco | `criar_camera` (tabela `chaves`) |

Legendas: hoje nenhuma. Se voltarem, o formato está em `legendas-teste.txt`: uma linha por legenda
(`entra|sai|nome|linha de apoio|referência|centro vertical`, tempos em segundos), com o nome na etiqueta em pílula
da série.

Recortes dos personagens: os PNG de `elenco/` já estão prontos. Para refazer um (ou acrescentar outro da série):

```bash
bash src/elenco/foto.sh src/elenco/nefi.png 820 1040 "quem=nefi&e=feliz"
```

`quem` é o nome da ficha em `personagens/` da série e `e` é a expressão (`neutro`, `feliz`, `surpreso`...). O
personagem precisa estar no `pecas.json` de `historias/000-elenco/`.

## Fontes e licenças
- Geometria, materiais e a textura das páginas são gerados no código. Nenhum modelo ou som de terceiros.
- Personagens: Leí, Saria, Néfi, Sam, Lamã e Lemuel, da série "O Livro de Mórmon no traço do Flovatar" do dono do
  projeto, desenhados pelo motor da própria série. A etiqueta rosa e a fonte Staatliches também são da série.
- O formato (objeto que se abre e mostra o que há dentro) foi estudado no filme "Voyage" do kit de corte 3D do
  zeshflow (MIT). Nada dele foi reaproveitado.
- Fonte do sistema: Georgia Bold (capa).
- Escritura citada: 1 Néfi 17–18 (o navio e a travessia). O desenho do navio é ilustrativo, assim como quem aparece a bordo e onde; o texto
  diz que o navio não foi feito "segundo a maneira dos homens" (1 Néfi 18:2).
