# 07. O Domador do PixelLab

- **Status:** concluída (falta o dono conferir no jogo e no F6)
- **Depende de:** [06](06-fewer-parts.md)

## Contexto

Em 2026-11-29, o dono gerou no PixelLab um boneco base com um cabelo e uma camiseta (o zip `Idle (2).zip`, com o `layers/paperdoll.json` e cada camada alinhada pixel a pixel ao corpo, em quadros de 48×48 e 8 direções) e pediu: "Quero que substitua o corpo que é hoje (mas deixa em backup tudo), e só deixe uma opção de cabelo e camiseta que são as que eu enviei. Quero ver como vai ficar, e também quero poder editar como é hoje." Sobre as cores, pediu a arte convertida para as cinzas-chave, "mas contendo até 6 cinzas-chaves em vez de 4".

Depois, no mesmo dia, o dono mandou o mesmo corpo sem os olhos (`Tiny_top-down_RPG_overworld_character (1).zip`, só as rotações, em quadros de 32×32) e pediu: "Crie o rosto, o pixellab não cria [...] Primeiro só com os olhos (essas 3 faixas)."

Depois, o dono mandou a corrida do corpo (Running, no zip `Tiny_top-down_RPG_overworld_character (2).zip`) e, como a camiseta adaptada pelo script ficou errada, a camiseta feita pelo PixelLab sobre a mesma corrida (`Idle-Running.zip`): "Adapte para usar essa aqui." E por fim uma calça, também só na corrida (`Idle-Running (1).zip`, o item `basic_pant`): "Adicione essa calça, ja deixei também ela em running crie ela no iddle."

## Escopo

- O corpo do PixelLab no lugar do Masculino e do Feminino; o cabelo dele no lugar do Curto (`hair_short`, 3) e a camiseta no lugar da Camiseta (`tshirt`, 10).
- As folhas do Domador com o quadro de 48×48, o tamanho lido da própria folha, ao lado das de 32 (a criança e os Ecobeasts).
- 6 cinzas-chave no lugar de 4, com as 2 cores novas de cada paleta calculadas no jogo.
- As outras peças de adulto saem do jogo para o backup, sem mudar o catálogo.

## Fora do escopo

- O Andando (Walking) que veio no zip da corrida: o jogo ainda não usa.
- A criança (Menino e Menina) e as peças dela (`child/`), que ficam como estão.
- O banco: nenhuma migration; as peças escondidas continuam em `appearance_parts` (depois, os cabelos novos ganharam as migrations `more_hairs`, RF-19, e `ring_hair`, RF-20, o Capuz a `hood`, RF-21, o Vestido a `dress`, RF-22, e o Quase careca a `thin_hair`, RF-23).

## Requisitos

- **RF-01:** Backup: `client/assets/tamer/backup/2026-11-29/` guarda uma cópia das folhas de hoje dos corpos `male` e `female` e de todas as folhas de adulto das peças (`parts/<slug>/*.png`, sem o `child/`), com um `.gdignore` para o Godot não importá-las. Voltar ao de antes é copiar de volta.
- **RF-02:** `client/assets/tamer/from_pixellab.py <zip> <lugar>=<slug> ...` lê o zip do PixelLab sem extrair e grava, no formato do jogo, o corpo em `bodies/male/` e `bodies/female/` e cada lugar do `paperdoll.json` (`top`, `hair`) na peça escolhida (`parts/<slug>/`). As direções `south`, `south-east`, `east`, `north-east` e `north` viram as 5 linhas (Frente, Diagonal de baixo, Lado, Diagonal de cima e Costas, olhando para a direita). Cada quadro tem 48×48, com o pé do corpo na última linha e todas as camadas descidas do mesmo tanto.
- **RF-03:** As cores: o pixel com o brilho até 12 vira o contorno `#2f2522`; no corpo, da cintura (a linha 29 do PixelLab) para baixo, o pixel com o brilho até 140 vira a cueca, em 2 tons fixos (`#2e3752` e `#3f4a6b`); o resto de cada camada é agrupado pelo brilho em até 6 tons, cada um uma cinza-chave, do mais claro ao mais escuro: 250, 230, 180, 130, 80 e 40.
- **RF-04:** A animação: o Parado respira como o de antes, em 4 quadros, com a cabeça (até o pescoço, a linha 23 do PixelLab) descendo 0, 1, 2 e 0 pixels e o tronco (até a cintura, a linha 29) 0, 1, 1 e 0, e as pernas paradas; todas as camadas são cortadas nas mesmas linhas (`IDLE_STEPS`, pedido do dono depois de ver a prévia). O Correndo vem da animação Running do PixelLab (RF-12); sem ela, o script ainda faz o provisório, de 6 quadros, subindo 1 pixel no 2º, 3º, 5º e 6º.
- **RF-05:** O `SheetSprite` lê o tamanho do quadro de cada folha (a altura dividida pelas 5 linhas), e o pé fica no meio de baixo do quadro mostrado; o que media o Domador pelo quadro de 32 (a área que o terreno deixa transparente em Explorar, o toque no NPC pessoa e a prévia do F1) passa a usar o quadro dele.
- **RF-06:** O `palette_swap.gdshader` troca 6 cinzas-chave: a 250 vira o brilho (a cor 1 da paleta, 40% para o branco), as 4 de antes as cores 1 a 4, e a 40 a sombra funda (a cor 4, 45% para o preto). As peças de antes, nas 4 cinzas, ficam iguais.
- **RF-07:** A tela Aparência e o botão Aparência da ferramenta NPC do F2 só mostram, num corpo de adulto, a peça que tem a folha de adulto; um lugar sem peça nenhuma não aparece, e a peça vestida sem folha sai do rascunho ao abrir. O Domador e os NPCs que vestiam uma peça escondida aparecem sem ela.
- **RF-08:** O F6 edita as folhas de 48 como as de 32 (o quadro, as miniaturas e a prévia pelo tamanho da folha), lista só as peças que têm a folha de adulto e mostra as 6 cinzas-chave.
- **RF-10:** O rosto: `from_pixellab.py <zip> --body <zip do corpo sem olhos> ... face=face_1` usa as rotações do outro zip como corpo, postas no meio do quadro de 48 (onde batem pixel a pixel com o corpo do paperdoll), e desenha os olhos no Rosto 1 (`face_1`, 1): uma faixa de 3 pixels na cor do contorno para cada olho, nos lugares dos olhos do PixelLab (`EYES`: 2 na Frente e na Diagonal de baixo, 1 no Lado e nenhum de costas). O rosto não tem paleta, como antes.
- **RF-11:** No lugar obrigatório (o rosto), a peça vestida sem folha de adulto dá lugar à primeira do lugar que tem, no `TamerSprite`; a Aparência veste o Rosto 1 quando o rascunho fica sem rosto.
- **RF-12:** O Correndo do PixelLab: `from_pixellab.py ... --run <zip>` lê a animação Running (`Idle/animations/Running/<direção>/frame_*.png`, 8 quadros de 44×44, postos no meio do quadro de 48) e grava o `run.png` de 8 quadros do corpo e de cada peça. Em cada quadro, a cabeça é achada pela pose parada (as linhas 9 a 22, pelo brilho de cada pixel, a até 8 pixels), e o cabelo e o rosto vão com ela; a camiseta vai também, cortada no contorno do corpo do quadro, e a pele do tronco que sobra vira o tom da camiseta, só na largura que ela tem em cada linha e até o fim da cueca. Os tons do corpo são os da pose parada, e o pé mais baixo de todos os quadros fica na última linha. Uma peça feita pelo PixelLab sobre a corrida entra por `--run-part <lugar>=<zip>` (a folha de `items/` do zip, 8 quadros de 44 por linha, uma linha por direção, na ordem S SE E NE N NW W SW), nos tons da pose parada da peça, no lugar da adaptação; a Camiseta usa a dela. O `TamerSprite` mantém o tempo de cada quadro do Correndo (`RUN_FRAME_SECONDS`, 0,06 s, o das 6 de antes, `run_seconds`), e o F6 e o F1 também.
- **RF-13:** A Calça (`pants`, 13) vem do PixelLab: `--run-part bottom=<zip>#basic_pant ... bottom=pants` usa a folha do item `basic_pant` no Correndo, e o Parado é desenhado pelo script (`bottom_pose`): o quadril na largura da cueca (a mão ao lado fica de fora), as pernas que tocam a linha de cima até o tornozelo (as 2 últimas linhas do corpo, `FEET_ROWS`, ficam de pele), e os tons da pele e da cueca trocados pelos da calça na corrida (o mais usado e os mais escuros, `shades_of`). A Calça volta à Aparência; a Bermuda e a Saia continuam no backup.
- **RF-14:** O Boné (`cap`, 7), o Chapéu de palha (`straw_hat`, 8) e o Tênis (`sneakers`, 16) vêm do PixelLab, feitos sobre a mesma corrida (o zip `Idle-Running (2).zip`, os itens `a_simple_cap`, `straw_hat` e `low-top_sneakers`), e voltam à Aparência. O Correndo é a folha do item; o Parado é montado pelo script: o do chapéu (`--run-part headwear=...`) é o 1º quadro da corrida (`HEADWEAR_FRAME`) levado de volta pelo deslocamento da cabeça, e respira inteiro com ela (sem o corte no pescoço, porque a aba passa da linha 23); o do calçado (`--run-part feet=...`, `feet_pose`) são as 3 últimas linhas do corpo (`SHOE_ROWS`, o pé), cada tom da pele no tom da peça mais perto e o mais claro do pé no mais claro da peça. Na corrida, a sola do Tênis do PixelLab desce 1 pixel abaixo do pé do corpo em 4 quadros, e ela vazava no topo do quadro da linha de baixo (3 pixels pretos em cima da cabeça, vistos pelo dono no jogo); o script põe cada quadro dentro da própria célula (`fitted`), com o que passaria da borda de baixo na última linha. `--only <slug>,...` grava só essas peças, sem o corpo, para não regravar o que o dono editou no F6; os dois chapéus são duas rodadas, uma com `headwear=cap` e outra com `headwear=straw_hat`.
- **RF-15:** O cabelo sob o chapéu: o dono viu o Curto inteiro saindo por cima e pelos lados do Boné e pediu que "seja cortado a parte de cima do cabelo de uma forma que não fique estranha". `from_pixellab.py --short hair_short=cap` grava o `idle_short.png` e o `run_short.png` do Curto, que o `TamerSprite` já usa sob um chapéu com `hair_cut` `top` (o Boné e o Chapéu de palha), cortados quadro a quadro pelas folhas do Boné, o menor dos dois: em cada coluna do chapéu, some o cabelo até a linha mais baixa dele; nas de fora, até a da ponta mais perto, descendo 1 linha por coluna de distância (`CUT_SLOPE`), e o pixel de cabelo logo abaixo de um corte à mostra vira contorno. O Chapéu de palha, de aba maior, usa o mesmo corte. A folha `_short` abre no F6 para retoque; rodar o `--short` de novo grava por cima.
- **RF-16:** O Espetado (`hair_spiky`, 4) vem do PixelLab, de um zip avulso só com as rotações (`a_voluminous_mop_of_messy_spiky_charcoal.zip`, 8 quadros de 48 numa linha, na ordem S SE E NE N NW W SW, feitos sobre o mesmo corpo): `--layer hair=<zip> --only hair_spiky hair=hair_spiky` usa as rotações no lugar da camada do paperdoll, e no Correndo o cabelo segue a cabeça, como o Curto. O `_short` dele sai do `--short hair_spiky=cap` (RF-15), e o Espetado volta à Aparência. Todo cabelo novo ganha o seu `_short` no mesmo passo.
- **RF-17:** O corte de cada chapéu: o dono viu a frente sob o Chapéu de palha estranha (ele fica mais alto na cabeça que o Boné, e o corte pelo Boné deixava a testa careca embaixo da aba, com restos finos de cabelo no rosto). Um chapéu pode ter o seu corte, as folhas `idle_short_<chapéu>.png` e `run_short_<chapéu>.png` do cabelo, que o `TamerSprite` prefere sob esse chapéu (`short_suffix_of`), caindo no `_short` sem elas. `--short <cabelo>=<chapéu>` grava o `_short` com o Boné (`DEFAULT_SHORT_HAT`) e o `_short_<chapéu>` com os outros; o Curto e o Espetado ganharam o `_short_straw_hat`, com a franja e as laterais por baixo da aba. O F6 lista essas folhas no menu Folha como "Curta (<chapéu>)", para todo chapéu com `hair_cut` `top`.
- **RF-18:** Mais 2 rostos no corpo do PixelLab, aprovados pelo dono numa prévia, nos lugares que já existiam (sem migration), desenhados pelo script sobre os olhos de `EYES` (`FACES`, `face_images`), na cor do contorno e só sobre a pele: o Rosto 2 (`face_2`, 2), olhos de 2 colunas, a segunda para dentro do rosto (para o outro olho; com um olho só, para o lado da cabeça), com o pixel de cima claro (`#faf3e8`); e o Rosto 3 (`face_3`, 18), olhos fechados de risada, um ^ de 3 pixels de largura e 2 de altura nas 2 últimas linhas do olho. Os dois têm a bochecha rosada (`#d19da7`, a dos rostos de antes), 2 pixels na linha logo abaixo do olho, no pixel dele e no de fora. `... --only face_2 face=face_2` grava o rosto; o Rosto 1 continua o `eyes()`.
- **RF-19:** Mais 2 cabelos do PixelLab, de zips avulsos só com as rotações (RF-16), em peças novas: a migration `more_hairs` cria a 28 (`hair_bob`, "Chanel com coque", do `a_neat_chin-length_bob_in_neutral_gray_w.zip`) e a 29 (`hair_volume`, "Volumoso", do `a_voluminous_neutral_gray_wig_featuring_.zip`), no lugar 5 (`hair`), de todos os corpos e sem `hair_cut`; o seed (`appearance_parts.json`) tem as mesmas linhas, e o `catalog-tables.spec.ts` confere os 5 cabelos. Só há a folha de adulto, e a Aparência os esconde num corpo de criança. O script descarta os grupos de até 3 pixels soltos do zip (`without_specks`, `SPECK`). Os dois têm o `_short` (o Boné) e o `_short_straw_hat`; o Volumoso, que desce até os ombros, usa `--short hair_volume=cap --slope 3`, porque com 1 linha por coluna o corte deixava uma pirâmide de cabelo de costas.
- **RF-20:** O cabelo Careca, uma coroa de cabelo em volta da cabeça com o alto careca (`a_short_fluffy_ring_of_neutral_gray_hair.zip`, só as rotações), na peça 30 (`hair_ring`, "Careca"), criada pela migration `ring_hair`, como no RF-19 (o seed e o teste também), com o `_short` e o `_short_straw_hat` na inclinação de sempre.
- **RF-21:** O Capuz, feito no PixelLab sobre a corrida (o item `knitted_hood` do `Idle-Running (3).zip`), na peça 31 (`hood`, "Capuz"), no lugar 6 (`headwear`), com `hair_cut` `all`, que esconde o cabelo inteiro, como o Capacete; criada pela migration `hood`, com o seed e o teste dos 4 chapéus. O Parado é o do chapéu (RF-14). Na corrida de frente, o PixelLab virou o capuz sobre o rosto em 7 dos 8 quadros, e o `--rigid` faz o Correndo do chapéu ser o mesmo quadro do Parado seguindo a cabeça em cada quadro, nas 5 linhas. A jaqueta do mesmo zip (`a_charcoal_grey_cotton_jacket`) não entrou: o PixelLab só deu os pedaços que o capuz não cobre (de frente, só a gola e os ombros), e o dono vai gerá-la de novo sem o capuz.
- **RF-22:** O Vestido, feito no PixelLab sobre a corrida (o item `neutral_red_dress` do `Idle-Running (4).zip`), na peça 32 (`dress`, "Vestido"), no lugar 4 (`top`), de todos os corpos, criada pela migration `dress`, com o seed e o teste das partes de cima. O Correndo é a folha do item (os buracos onde o braço passa na frente ficam certos sobre o corpo). O Parado é o das rotações que o dono gerou depois (`a_simple_neutral_red_dress_with_a_fitted.zip`), pelo `--layer dress=<zip>` junto do `--run-part dress=...`; com os dois, a corrida é convertida com os tons dela, e fica igual à de antes. Os pixels soltos da corrida das peças saem também (`without_specks(..., isolated=True)`: os pixels a até `SPECK_GAP` (4) um do outro formam um grupo, e os grupos de até 3 saem), como os 3 que o PixelLab deixou na altura da cabeça, de lado. Sem as rotações, o Parado sai da própria corrida (`dress_pose`): em cada direção, o quadro com mais vestido à mostra e as pernas mais juntas (`DRESS_LEGS`: 4 pixels de vestido valem 1 pixel a menos de largura das pernas abaixo da cintura), levado de volta pela cabeça; os buracos onde o braço passava na frente, sobre o corpo parado, ganham a cor do pixel de vestido mais perto na linha (sem o contorno), e a cueca do corpo parado que ficaria à mostra, a do pixel de vestido mais perto. Antes, o Parado era desenhado pelo corpo, com o tronco na forma da camiseta, e o dono viu no jogo que não ficava igual ao vestido do PixelLab, que não tem manga e tem o corpete justo e a saia curta e rodada.
- **RF-23:** O cabelo Quase careca, de fios ralos e espalhados (`nearly_bald_head_with_very_thin_sparse_b.zip`, só as rotações), na peça 35 (`hair_thin`, "Quase careca"), criada pela migration `thin_hair`, como no RF-19 (o seed e o teste também), com o `_short` e o `_short_straw_hat`. Os fios soltos são o desenho, e o `--keep-specks` deixa as rotações sem o filtro de pixels soltos (que tirava de 1 a 5 fios por direção).
- **RF-09:** O `hand_drawn.json` ganha o Curto e a Camiseta, para o `make_wardrobe.gd` não gravar por cima da arte nova, e depois o Boné, o Chapéu de palha, o Espetado, os Rostos 2 e 3, o Chanel com coque, o Volumoso, a Careca, o Capuz, o Vestido e o Quase careca (o Tênis já estava).

## Critérios de aceite

- [ ] O Domador da Home e de Explorar aparece com o corpo, o cabelo e a camiseta do PixelLab, com o pé no chão.
- [ ] Na Aparência, só aparecem o Curto e a Camiseta, e trocar a cor da pele, do cabelo e da camiseta muda os 6 tons.
- [ ] O F6 abre o corpo, o Curto e a Camiseta no quadro de 48.
- [ ] Os Ecobeasts e as crianças continuam iguais.

## Desenho técnico

- `client/assets/tamer/from_pixellab.py`, `client/assets/tamer/backup/2026-11-29/`, `client/assets/tamer/hand_drawn.json` e as folhas em `bodies/` e `parts/`.
- `client/ui/components/sheet_sprite.gd`, `tamer_sprite.gd` (o corte por chapéu, RF-17), `tamer_editor.gd`, `npc_sprite.gd` e `palette_swap.gdshader`.
- `client/screens/exploration/exploration_screen.gd` e `client/tools/content_viewer/file_preview.gd`.
- `client/tools/wardrobe_editor/` (`wardrobe_sheet.gd`, `wardrobe_canvas.gd`, `wardrobe_frames.gd`, `wardrobe_preview.gd` e `wardrobe_editor.gd`).

## Verificação

O `--check-only` do Godot nos scripts mexidos e uma cena temporária que monta o `TamerSprite` com a aparência padrão; a imagem das folhas novas conferida ao lado das de antes.

## Tarefas

- [x] O backup e o script de conversão.
- [x] O quadro lido da folha e os 6 tons.
- [x] A Aparência e o F6.
- [x] As specs e o `CLAUDE.md`.
- [x] O corpo sem olhos e o Rosto 1 com os olhos (RF-10 e RF-11).
- [x] A respiração do Parado (RF-04).
- [x] O Correndo do PixelLab (RF-12).
- [x] A Calça (RF-13).
- [x] O Boné, o Chapéu de palha e o Tênis (RF-14).
- [x] O Curto cortado sob o chapéu (RF-15).
- [x] O Espetado e o seu `_short` (RF-16).
- [x] O corte próprio do Chapéu de palha (RF-17).
- [x] Os Rostos 2 e 3 (RF-18).
- [x] O Chanel com coque e o Volumoso, com a migration (RF-19).
- [x] A Careca (RF-20).
- [x] O Capuz (RF-21).
- [x] O Vestido (RF-22).
- [x] O Quase careca (RF-23).
- [ ] A jaqueta, quando o dono gerar de novo sem o capuz.

## Notas

- O busto da Home (`hub_screen.gd`) passou a medir o Domador de 34 pixels, em 3 vezes.
- Rodar o `make_wardrobe.gd` de novo recria as folhas de adulto das peças que foram para o backup (ele não grava só o que está no `hand_drawn.json`), e elas voltam a aparecer.
