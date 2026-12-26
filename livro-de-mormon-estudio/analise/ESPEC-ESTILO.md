# Especificação: "O Livro de Mórmon se abre" no visual de estúdio

Pedido (23 dez 2026): "Ao invés do MacBook, você poderia criar um render de um livro de Mórmon abrindo".
Vem depois do filme do relógio ("Inside the Watch") e do teste do MacBook, feitos com o mesmo renderizador.

## Referência e formato
Um clipe só: `referencias/inside-the-watch.mp4` (14 s, 1080 × 1920, 30 qps). A análise do formato, com
instantes, está em `analise/ESPEC-FORMATO-da-referencia.md` (escrita para o projeto do MacBook; é o mesmo
clipe). Com um clipe só, separar formato de episódio é **Interpretação**.

O que este projeto mantém do formato (**Observado** na referência):
- vertical 1080 × 1920, 30 qps, um plano contínuo, sem cortes;
- um objeto só, flutuando num estúdio escuro azulado, luz quente de um lado e fria do outro, vinheta;
- render fotorrealista com sombra suave, oclusão e pouca profundidade de campo;
- gancho no primeiro segundo (o objeto inteiro, reconhecível), o objeto se transforma no ar, a câmera se
  aproxima e termina num detalhe.

O que muda, de propósito:
- **Não é vista explodida.** Um livro não tem mecanismo para desmontar: a transformação é a capa abrir e as
  folhas virarem em cascata até o livro pousar aberto.
- **Sem texto por cima da imagem.** Decisão da pessoa em outra sessão, sobre o filme do livro pop-up
  (`../livro-de-mormon-abre`): "o texto que está escrito no livro está sem problema", o texto sobreposto não.
  Todo o texto deste vídeo está impresso no livro.
- Papel claro em vez de metal escuro: a exposição é mais alta que a da referência.

## O livro (ilustrativo)
Brochura de 13 × 19,5 × 3,06 cm, capa azul com o título estampado em dourado, sem logotipo de editora nem
figura. Não reproduz nenhuma edição: a capa, a folha de rosto e as páginas foram desenhadas para este
projeto. Texto impresso:
- capa e lombada: "O LIVRO DE MÓRMON" e "OUTRO TESTAMENTO DE JESUS CRISTO" (título e subtítulo do livro);
- folha de rosto: o mesmo;
- página da esquerda da abertura: o Néfi no traço do Flovatar (personagem da série da pessoa), "PRIMEIRO
  LIVRO DE NÉFI" e "SEU GOVERNO E MINISTÉRIO";
- página da direita: "CAPÍTULO 1" e o versículo 1 de 1 Néfi 1, citado da edição em português;
- as páginas que passam na cascata têm texto de faz de conta (traços ilegíveis), de propósito.

## Plano do teste (8 s)
| Instante | O que acontece | Câmera |
|---|---|---|
| 0 a 1,0 s | livro fechado, de três quartos: capa, lombada e o corte das páginas | quase parada |
| 1,0 a 2,7 s | a capa abre e deita à esquerda; aparece a folha de rosto | abre para caber o livro aberto |
| 2,75 a 3,9 s | a folha de rosto vira | sobe |
| 3,2 a 5,7 s | 25 folhas viram em cascata; a ponta sobe antes e pousa depois | de cima, centrada na lombada |
| 5,7 a 6,4 s | aberto em 1 Néfi 1: o Néfi à esquerda, o versículo à direita | segura |
| 6,4 a 8,0 s | aproxima da página do Néfi, em pé no quadro | empurra e desce |

## Para o vídeo inteiro (só depois da aprovação)
Proposta: 14 s em laço. Depois da página do Néfi, a câmera passa de perto pelo versículo 1 (foco raso no
papel), o livro se fecha e volta à pose do começo. Som e duração ficam para a pessoa decidir.

## Fatos e fontes
- Título e subtítulo do livro, nome do livro de Néfi e o versículo: página oficial em português,
  https://www.churchofjesuschrist.org/study/scriptures/bofm/1-ne/1?lang=por, consultada em 23 dez 2026. Lá o
  título aparece como "Primeiro Livro de Néfi" e o subtítulo como "Seu Governo e Ministério".
- 1 Néfi 1 fica no começo do livro: por isso ele abre perto do início (26 folhas viradas).
- Medidas, cor e desenho da capa: ilustrativos.

## Perguntas para a pessoa
1. O visual agrada (azul da capa, dourado, papel, velocidade das folhas)?
2. O vídeo inteiro: fecha o livro e volta em laço, ou termina na página?
3. Som: nenhum, ambiente de papel sintetizado ou narração dela?
4. É peça avulsa ou a abertura da série do Flovatar?
