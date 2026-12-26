# Estado: o Livro de Mórmon se abre e as histórias saem dele

Atualizado em 23 dez 2026.

## Pedido
"Vê se você consegue criar o Livro de Mórmon, abrindo e dali saindo algumas histórias", depois de ver o filme de
corte 3D do cruzeiro (kit do zeshflow) rodando neste Mac. Vertical 1080 × 1920.

## Fase
Fase 2 (teste de movimento). Versão atual: `renders/teste-v5.mp4`, em revisão independente (rodada 3). **Aguardando a aprovação visual da pessoa**
antes de fazer o filme inteiro.

## Decisões da pessoa
- **Sem texto por cima do vídeo** (23 dez 2026): nada de legenda nem etiqueta depois que o livro abre. O título
  da capa e as linhas impressas nas páginas ficam. A montagem usa `src/sem-legendas.txt`.

## Versões
| Arquivo | O que é |
|---|---|
| `renders/teste-v1.mp4` | 8 s, bonecos genéricos, legenda antiga. Reprovado pelo revisor (rodada 1). |
| `renders/teste-v3.mp4` | 9 s, família de Leí no traço do Flovatar, sem texto. Reprovado pelo revisor (rodada 2): degrau de luz no céu aos 7,6 s e a verga da vela na frente do rosto da Saria. |
| `renders/teste-v4.mp4` | 9 s, correções da rodada 2 (abaixo). Defeito meu: nos 3 primeiros segundos a ponta do mastro aparece na mesa, ao lado do livro fechado. |
| `renders/teste-v5.mp4` | O v4 com o navio começando mais fundo (quadros 0 a 95 e 146 a 178 refeitos). Render medido: 13 min 7 s para os 270 quadros do v4, com a máquina ocupada. |

| `renders/teste-v5-horizontal.mp4` | O v5 em 1920 × 1080 (`--deitado 1`), mesma cena e mesma câmera. Feito por outra sessão (a da série do Flovatar), a pedido da pessoa em 23 dez 2026. |

## Uso na série do Flovatar (23 dez 2026, pedido da pessoa)
- O `teste-v5.mp4` (vertical) vai ser o fim de todo vídeo curto, com a fala "Curta o vídeo pra ajudar e se inscreva para
  assistir a história completa com a sua família em nosso canal." A vinheta montada fica em
  `~/Desktop/vídeos/flovatar/vinhetas/fecho.mp4` (motor da série, `ferramentas/vinheta.mjs`).
- O `teste-v5-horizontal.mp4` é a abertura do vídeo longo: `~/Desktop/vídeos/flovatar-longo/vinhetas/abertura.mp4`.
- Se sair uma versão nova da animação, as duas vinhetas se refazem com o mesmo comando.

## O que mudou do v3 para o v4 e o v5
- O céu virou material só de emissão, e a luz de dentro do livro apaga antes de o navio passar por ela (era ela
  que, ao atravessar a vela, mudava o brilho do céu e da vela de um quadro para o outro). O tom quente do fim vem
  de uma luz de área sem sombra, à frente do livro.
- A luz de dentro do livro só acende depois que a metade esquerda do livro passa por ela (a página da direita
  acendia de uma vez aos 2,2 s).
- Verga de baixo e pé da vela acima das cabeças; mastro mais alto; Leí, Saria e Sam um pouco mais para a popa.
- Navio menos virado (18° em vez de 22°) e gurupés mais curto, para a ponta não furar a fileira de ondas da frente.
- Poeira dourada, depois que a história sobe, só atrás do navio (um ponto parava na bochecha do Néfi).

## Decisões minhas, ainda não confirmadas pela pessoa
- Blender com Eevee, tratamento de cor `Standard` (o `AgX` deixava tudo pálido).
- Histórias como livro pop-up: peças de papel recortado que sobem das páginas.
- Pessoas: os personagens da série do Flovatar, como recortes de papel (PNG em `src/elenco/`).
- Capa azul-marinho com título dourado, sem logotipo.

## Perguntas abertas para a pessoa
1. O visual do teste agrada?
2. Quais histórias entram no filme inteiro? Proposta: navio de Néfi, árvore da vida, capitão Morôni e o
   estandarte da liberdade, os dois mil jovens guerreiros, Morôni e as placas.
3. A visita de Cristo às Américas (3 Néfi 11) entra? Como mostrar?
4. Som: só ambiente sintetizado ou narração dela por cima?
5. Peça avulsa ou abertura da série do Flovatar?

## Sabido e ainda aberto
- De 2,9 a 3,7 s, cada folha que vira passa pela luz de dentro do livro e o brilho das páginas troca de lado em
  um quadro. Está com o revisor.
- A pasta `referencias/` está vazia: o clipe `voyage-cruzeiro.mp4` e os renders antigos foram para a Lixeira
  (não por mim). O `teste-v3.mp4` foi remontado dos quadros guardados.

## Pendente no código
- Som (o teste é mudo).
- Recolher a história, virar a folha para a seguinte e fechar o livro no fim.

## Nesta máquina
- Render do Blender entra na fila da GPU da série: `sh ~/.cache/videos-flovatar/vez.sh` na frente do comando.
- Existe outro projeto parecido, de outra sessão, em `~/Desktop/vídeos/animacoes/livro-de-mormon-estudio`. Não é
  este; não mexer nele daqui.
