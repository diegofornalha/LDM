# Estado: "O Livro de Mórmon se abre" (visual de estúdio)

Atualizado em 23 dez 2026, 00:50.

## Pedido
"Ao invés do MacBook, você poderia criar um render de um livro de Mórmon abrindo" (23 dez 2026), na mesma
sessão que rodou o filme do relógio do Mechanical Watch Playbook e fez o teste do MacBook.

Existe outro projeto parecido, de outra sessão, que não é este e em que este não mexe:
`../livro-de-mormon-abre` (livro pop-up no Blender, com as histórias saindo das páginas).

## Fase
Fase 2 (teste de movimento): `renders/teste-v1.mp4` renderizado (8 s, 1080 × 1920, 30 qps, sem som, sem
texto sobreposto), em revisão independente. **Falta a aprovação visual da pessoa** antes do vídeo inteiro.

## O que existe
- `analise/ESPEC-ESTILO.md` (o que mantém e o que muda do formato, o plano do teste, as fontes) e
  `analise/ESPEC-FORMATO-da-referencia.md` (a análise do clipe de referência).
- `src/` com `README.md` (comandos, tempos, onde mexer, licenças).
- `renders/teste-v1.mp4`; folha em `analise/folhas-teste-v1/`.

## Decisões minhas, ainda não confirmadas pela pessoa
- Brochura azul com título dourado, sem logotipo; livro ilustrativo.
- O Néfi do Flovatar impresso na página da esquerda (memória da pessoa: demonstração usa o personagem da série).
- Sem legendas (ela pediu isso no filme do livro pop-up, em outra sessão).
- A página da direita traz só o versículo 1, em corpo grande; as outras páginas têm texto de faz de conta.
- A câmera termina na página do Néfi.

## Perguntas abertas para a pessoa
1. O visual agrada (azul, dourado, papel, velocidade das folhas)?
2. Vídeo inteiro: fecha o livro e volta em laço, ou termina na página?
3. Som: nenhum, ambiente de papel sintetizado ou narração dela?
4. Peça avulsa ou abertura da série do Flovatar?

## Observação
O projeto do MacBook (`../macbook`), de onde este renderizador veio, foi para a Lixeira em 23 dez 2026 por
volta de 00:42, junto com outras pastas de animação. Não fui eu; parece limpeza da pessoa (interpretação
minha). Este projeto não depende dele: o código foi copiado para cá.
