# O Livro de Mórmon se abre: código

Um livro de capa azul e título dourado abre no ar, as folhas viram em cascata e ele pousa aberto em
1 Néfi 1. Desenhado inteiro por código: 1080 × 1920, 30 quadros por segundo, sem som e sem texto sobreposto
(todo o texto está impresso no livro). O livro é ilustrativo: não reproduz nenhuma edição.

## O que precisa
Um Mac com GPU Metal, as ferramentas de linha de comando do Xcode (`clang++`, `swift`), Python 3 e FFmpeg
com libx264. Nenhum pacote a instalar. Testado num Mac com M5, macOS 26.7, FFmpeg 9.0.

## Comandos (da pasta do projeto)
```bash
bash src/build.sh                                   # desenha o atlas das páginas e compila o renderizador
bash src/stills.sh 1080 q 100 101 1 16              # um quadro solto (quadro 100, 16 amostras) em build/stills/
bash src/render.sh previa build/previa.mp4          # 360 × 640, 4 amostras por pixel
bash src/render.sh final renders/NOME.mp4           # 1080 × 1920, 16 amostras por pixel
python3 src/cintila.py renders/NOME.mp4 1 239       # variação de brilho quadro a quadro, em três regiões
```
O `render.sh` recusa sobrescrever um mp4 que já existe: versão nova é arquivo novo. Não há nada aleatório
no tempo (a semente do texto de faz de conta é fixa), então o mesmo código dá os mesmos quadros, a menos de
arredondamento da GPU.

Antes do render final, veja se outra produção está renderizando neste Mac. Para entrar na fila de
revezamento da máquina: `sh ~/.cache/videos-flovatar/vez.sh bash src/render.sh final <saída.mp4>`.

## Tempos medidos (M5)
Build: 15 s na primeira vez (o atlas de 8192 × 6144), 3 s depois. Teste de 8 s (240 quadros) em 1080 × 1920
com 16 amostras: 23 a 27 s de render e codificação. Prévia em 360 × 640: 17 s.

## Onde mexer
| Arquivo | O quê |
|---|---|
| `src/tomada.h` | Duração, trilho da câmera (`marks`), quando a capa abre, a cadência da cascata, quanto a folha curva |
| `src/livro.h` | O modelo: medidas, quantas folhas viram, que página vai em cada face |
| `src/paginas.swift` | O que está impresso: capa, lombada, folha de rosto, página do Néfi, capítulo 1, texto de faz de conta |
| `src/versiculo-1ne1-1.txt` | O versículo citado na página da direita |
| `src/arte/nefi.png` | A figura do Néfi impressa na página da esquerda |
| `src/estudio.metal` | Materiais (`material`), a folha que curva (`movePoint`), luz de estúdio, desfoque e cor final |
| `src/render.mm` | Hospedeiro Metal: volume de voxels, amostras por pixel, obturador |

## Como funciona
O livro é montado uma vez, em centímetros, com a lombada em x = 0: o miolo parado, a capa da frente e 26
folhas, cada uma num grupo. A cada quadro a tomada dá, para a capa e para cada folha, o ângulo na lombada,
a curvatura e a torção; o shader de vértices curva a folha (o ângulo a uma distância s da lombada é ângulo +
curvatura × s) e depois afunda o livro inteiro no vale da lombada. Todas giram em torno do mesmo eixo, na
altura das duas páginas do livro aberto, então a pilha da esquerda se forma sozinha na ordem certa.

A cena é voxelizada a cada quadro num volume de 400 × 384 × 512 (0,8 mm) para a oclusão, as sombras suaves
e a luz indireta por cones; depois vêm 16 amostras por pixel, o desfoque de lente e a curva de filme. O
texto impresso vem de um atlas de 8 ladrilhos (2048 × 3072 cada) desenhado com CoreText.

Escolhas que existem por causa de defeitos vistos nos quadros:
- **Obturador curto (0,12 quadro).** Com 0,3 a folha vista de perfil virava um pente de 16 linhas.
- **Cadência irregular da cascata (`atraso` em `tomada.h`).** Com um passo fixo de dois quadros a cascata
  repetia a mesma pose de dois em dois quadros e parecia parada, tremendo.
- **Curvatura limitada (curva × largura abaixo de 1,2).** Assim o ângulo de todo ponto da folha só cresce
  com o tempo e folhas vizinhas não se atravessam.
- **Voxelização com altura fracionária e acesso ordenado (`voxel` e `fillGrid`).** Herdada do projeto do
  MacBook: sem ela as superfícies cintilavam ao se mover e apareciam manchas de sombra.

## Origem e licenças
- `estudio.metal`, `render.mm` e o jeito de interpolar o trilho em `tomada.h` derivam do código do filme
  "Inside the Watch" (`examples/inside-the-watch/source`) do Mechanical Watch Playbook, Copyright (c) 2026
  Marina (@itsmarinasid), licença MIT. O cabeçalho de cada arquivo diz o que mudou. O texto da licença está
  em `src/LICENCA-MIT-playbook.txt`.
- O modelo do livro, a folha que curva, a coreografia, os materiais e o desenho das páginas foram escritos
  para este projeto. Nenhum modelo 3D, imagem ou som de terceiros entra no render.
- `src/arte/nefi.png`: o Néfi da série "O Livro de Mórmon no traço do Flovatar", da própria pessoa; a cópia
  veio de `../livro-de-mormon-abre/src/elenco/nefi.png` (recorte de 820 × 1040 feito por outra sessão).
- Texto: o título e o subtítulo do livro, "Primeiro Livro de Néfi", "Seu Governo e Ministério", "Capítulo 1"
  e o versículo 1 vêm da página oficial em português,
  https://www.churchofjesuschrist.org/study/scriptures/bofm/1-ne/1?lang=por (consultada em 23 dez 2026). Só
  esse versículo é citado; o resto do texto corrido é de faz de conta.
- Fonte do sistema: Baskerville.

## Limites conhecidos
- Sem som.
- A capa e as folhas não têm física: a curva é uma fórmula. Não há verificação automática de folha
  atravessando folha; foi conferido nos quadros.
- A parte de dentro da capa é branca e lisa.
- O livro não reproduz o desenho de nenhuma edição do Livro de Mórmon.
