# 02. As Frutas no jogo

- **Status:** concluída; o dono conferiu no jogo
- **Depende de:** [01-berry-rules](01-berry-rules.md)

## Contexto

Ver o [README](README.md). A regra está toda no servidor ([01](01-berry-rules.md)): o cliente mostra a fruta, deixa o jogador mirar e anima o que o servidor respondeu.

## Requisitos

**Catálogo e itens**

- **RF-01:** `capture_boost` no espelho do catálogo (`core/data/catalog_schema.gd`) e no `Item` (`capture_boost` e `can_feed()`).
- **RF-02:** Os ícones `assets/items/wild_berry.png` e `sweet_berry.png`, de 32×32, no padrão do [item-icons](../item-icons/README.md) (o contorno `#1E1428`, a luz de cima à esquerda, até 16 cores), gerados no PixelLab e acabados pelo `assets/items/tidy.py`, como no [item-icons 04](../item-icons/04-pixellab.md).
- **RF-03:** A categoria `berry` tem a cor `#F2873A` em `UiPalette.SHOP_CATEGORY_COLORS`, usada pelos cartões e pelas pílulas da Loja e da Mochila.
- **RF-04:** Fora da luta, a Mochila mostra as frutas sem o botão Usar.

**Luta**

- **RF-05:** O painel da Mochila da luta mostra as frutas, com o Usar, quando ele mostra as Sementes (luta contra selvagem).
- **RF-06:** Tocar em Usar numa fruta fecha o painel, acende os selvagens que ainda aceitam aquela fruta (sem marca, ou com uma marca mais fraca) e mostra "Toque no Ecobeast selvagem para lançar a fruta.". Sem nenhum, mostra "Nenhum selvagem aceita essa fruta agora.". O toque num deles manda `{type: 'berry', item_id, target}`. Tocar fora, ou o voltar do Android, cancela, como na mira da Semente.
- **RF-07:** O evento `berry_eaten`: a fruta voa num arco do Ecobeast que lançou até o selvagem, com o som do arremesso, e o selvagem dá um pulinho ao comer. Depois, o selvagem ganha o ícone da marca entre os ícones de estado.
- **RF-08:** O ícone da marca (`berry` em `StatusIcons`) é uma frutinha desenhada por código, na cor `UiPalette.STATUS_COLORS["berry"]`. Ele também vem do estado que o servidor manda (`berry_item_id`), como o Encharcado e o Revigorado.
- **RF-09:** O histórico mostra "<Ecobeast> lançou <fruta> em <selvagem>. A captura ficou mais fácil.", com o nome de quem lançou.
- **RF-10:** A recusa do servidor aparece no histórico em vermelho, como toda recusa.

## Critérios de aceite

- [x] O catálogo abre sem erro no `CatalogValidator`, com as frutas.
- [x] Na Loja, a categoria Frutas tem as 2 frutas, com os ícones e a cor laranja.
- [x] Na Mochila, fora da luta, a fruta não tem o Usar.
- [x] Numa luta contra selvagem, a Mochila mostra a fruta com o Usar; contra um Domador, não mostra.
- [x] Lançar a fruta: o arco, o som, o pulinho, o ícone da marca e a linha do histórico.
- [x] Depois da Amora, a mira da Amora não acende o selvagem, e a da Pitanga acende.
- [x] O projeto abre sem erros nem avisos de script novos.
- [x] O dono confere no jogo.

## Desenho técnico

- `domain/models/item.gd`, `domain/models/battle_creature.gd` (`berry_item_id`, 0 sem fruta).
- `core/data/catalog_schema.gd`: a coluna.
- `screens/board_battle/battle_items_panel.gd`: o sinal `berry_chosen(item_id)`. `screens/bag/bag_item_row.gd`: o Usar também em `can_feed()` quando `offer_capture`.
- `screens/board_battle/board_battle_screen.gd`: a mira da Semente vira uma mira de item, com o tipo da ação (`capture` ou `berry`); o `berry_eaten` em `_play_event`, com a chave do selvagem pelo `target`.
- `screens/board_battle/board_view.gd`: `throw_berry(from_key, to_key, texture)`.
- `screens/board_battle/battle_statuses.gd`: `berry` em `ORDER`, `VOLATILE` e `SYNCED`, e o `berry_eaten` em `apply`. `status_icons.gd`: o desenho.
- `screens/board_battle/board_battle_screen.gd` (`_line_for`): a linha do `berry_eaten`, ao lado das outras que citam dois Ecobeasts do tabuleiro.
- `ui/theme/palette.gd`: as duas cores.
- Os 2 PNG; `art-source/sounds/berry.py` e `assets/sounds/capture/berry_throw.wav`.
- `client/SYSTEMS.md`: as Frutas.

## Verificação

- `godot --headless --path client --editor --quit` e `godot --headless -d --path client --quit-after 60`, comparando os avisos com os de antes.
- Uma cena temporária em `client/zz_tmp_check/` que carrega os scripts mudados, apagada depois.
- O dono, no jogo: comprar as 2 frutas, lançar numa luta de Explorar e capturar.

## Tarefas

- [x] Item, catálogo, Mochila e Loja.
- [x] A mira, o evento, o arco, a marca e o histórico.
- [x] Os ícones e o som.
- [x] Conferência sem janela e o `SYSTEMS.md`.

## Decisões da implementação

- **A linha do histórico fica na tela (`_line_for`), e não no `BattleNarrator`:** ela cita quem lançou e o selvagem, e só a tela conhece o nome de cada vaga do tabuleiro, como no Teleporte.
- **A mira da Semente virou a mira de item** (`_sphere_item` com `_aim_action`): o toque no selvagem manda `capture` ou `berry`, e o cancelar, o voltar e o começo da vez já cuidavam dela.
- **O F3 lista a marca da fruta como "Fruta"** entre os efeitos que liga e desliga, porque ela não é um status do catálogo.
- **Os ícones vêm do PixelLab** (2026-12-06, a pedido do dono, junto com os 2 equipáveis): gerados numa chamada só (`create_1_direction_object` em 32×32, 10 gerações, 16 candidatos de cada um dos 4 itens, com 8 ícones atuais de referência) e acabados pelo `tidy.py`. O dono escolheu o candidato 32 para a Amora e o 62 para a Pitanga. Os provisórios por script e o `make_berries.py` saíram.
- **Conferência:** uma cena temporária em `client/zz_tmp_check/` baixou o catálogo do servidor local e passou em 19 de 19 verificações: o catálogo sem erros com as frutas, os 6 scripts mudados compilando, o `berry_item_id` lido e copiado, a marca pelo `berry_eaten` e pelo `sync`, a fruta com o Usar na Mochila da luta contra selvagem e sem ela contra Domador, e sem o Usar na Mochila fora da luta. A cena foi apagada. O jogo abre sem avisos novos (os da linha 285 da tela da luta e dos outros arquivos já existiam). O arco, o som, o ícone na luta e a Loja não foram vistos em janela: ficam para o dono.
