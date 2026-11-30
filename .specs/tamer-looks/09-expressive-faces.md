# 09. Os olhos coloridos, o Bravo, a Piscadinha e os Óculos

- **Status:** concluída (falta o dono conferir na Aparência)
- **Depende de:** [08](08-face-color.md)

## Contexto

Em 2026-11-30, com a cor do rosto pronta, o dono pediu, com duas imagens de referência de bonecos em pixel art: "agora crie uns 2 rostos que tenha cor nos olhos e mais uns 2 aleatório e 1 com óculos [...] Faça bem feito, quero ver um preview antes das animações delas." Viu a prévia com e sem cabelo e pediu: "remova as bochechas do 2. diminua o tamanho do olho do 3 e refaça os óculos do 5, tá bem ruim...". Depois de ver a prévia refeita, aprovou os 5.

## Escopo

- 5 rostos novos no corpo do PixelLab, desenhados pelo `from_pixellab.py`, com a cor do rosto (as paletas de cabelo, [08](08-face-color.md)) nos olhos coloridos, nas sobrancelhas do Bravo e no aro dos Óculos.

## Fora do escopo

- A criança: só há a folha de adulto.

## Requisitos

- **RF-01:** A migration `expressive_faces` cria as peças 36 (`face_iris`, "Olhos coloridos"), 37 (`face_lashes`, "Olhos com cílios"), 38 (`face_angry`, "Bravo"), 39 (`face_wink`, "Piscadinha") e 40 (`face_glasses`, "Óculos"), no lugar 1, de todos os corpos e sem `hair_cut`; o seed (`appearance_parts.json`) tem as mesmas linhas, e o `catalog-tables.spec.ts` confere os rostos.
- **RF-02:** O `from_pixellab.py` desenha os 5 sobre os olhos de `EYES`, só sobre a pele (`FACES` e `drawn_face`), nas 3 vistas com olho; as cinzas-chave viram a cor do rosto:
  - Olhos coloridos: o olho de 2 colunas, a de fora a pupila de 3 pixels na cor do contorno e a de dentro a íris (o brilho claro em cima e as cinzas 180 e 80), com a pálpebra de contorno em cima das duas, e a boca pequena.
  - Olhos com cílios: o olho de 1 coluna, com o contorno em cima e o cílio reto para fora, a íris nas cinzas 180 e 80 e, ao lado de dentro, o brilho e a cinza 130; a boca pequena.
  - Bravo: o olho de 2 pixels (as 2 linhas de baixo da faixa), a sobrancelha grossa descendo para o meio nas cinzas 80 e 40 e a boca virada para baixo.
  - Piscadinha: o olho de trás aberto com o brilho e o da frente fechado num ">", a bochecha rosada embaixo de cada olho e o sorriso aberto com a língua.
  - Óculos: o olho de 2 pixels e o aro fino de cantos redondos na cinza 80, com a lente clara meio transparente e o ponto de brilho. De frente, duas lentes de 3 pixels de largura e a ponte; na diagonal, a lente do fundo mais estreita, encostada na da frente numa lateral só, e a haste até a orelha; de lado, a lente de perfil na frente do olho (recuado 1 pixel) e a haste por cima até a orelha.
- **RF-03:** `... --only <slug> face=<slug>` grava cada um, e o Correndo segue a cabeça, como os outros rostos. O `hand_drawn.json` ganha os 5.

## Critérios de aceite

- [ ] Na Aparência, os 5 aparecem no Rosto, e a Cor muda os olhos coloridos, as sobrancelhas do Bravo e o aro dos Óculos.

## Desenho técnico

- `server/prisma/migrations/<data>_expressive_faces/migration.sql`, `server/prisma/seed-data/appearance_parts.json` e `server/src/catalog/catalog-tables.spec.ts`.
- `client/assets/tamer/from_pixellab.py`, `client/assets/tamer/parts/face_<tipo>/` e `client/assets/tamer/hand_drawn.json`.

## Verificação

O teste do catálogo e uma cena temporária que monta o `TamerSprite` com os 5 rostos e fotografa.

## Tarefas

- [x] A migration e o seed.
- [x] Os 5 rostos no script.
- [x] A foto no jogo.

## Notas

- A migration já foi aplicada no banco (`prisma migrate deploy`). O id 35 é o Quase careca (`hair_thin`), de outra sessão, e por isso os rostos começam no 36.
- O quadro parado de cada folha bate pixel a pixel com a prévia aprovada.
