# 02. Os itens equipáveis no jogo

- **Status:** concluída; o dono conferiu no jogo
- **Depende de:** [01-held-rules](01-held-rules.md) e [creature-details](../creature-details/README.md) (o detalhe do Ecobeast)

## Contexto

Ver o [README](README.md). A regra está toda no servidor ([01](01-held-rules.md)): o cliente mostra o item, manda equipar e anima o que o servidor respondeu.

## Requisitos

**Catálogo e itens**

- **RF-01:** `xp_boost` e `end_turn_heal` no espelho do catálogo (`core/data/catalog_schema.gd`) e no `Item` (`xp_boost`, `end_turn_heal` e `can_hold()`, verdadeiro com qualquer um dos dois).
- **RF-02:** Os ícones `assets/items/apprentice_ribbon.png` e `restoring_sap.png`, de 32×32, no padrão do [item-icons](../item-icons/README.md) (o contorno `#1E1428`, a luz de cima à esquerda, até 16 cores), gerados no PixelLab e acabados pelo `assets/items/tidy.py`, como no [item-icons 04](../item-icons/04-pixellab.md).
- **RF-03:** A categoria `held` tem a cor `#E0B84A` em `UiPalette.SHOP_CATEGORY_COLORS`, usada pela Loja e pela Mochila.
- **RF-04:** A Mochila mostra os equipáveis sem o botão Usar, dentro e fora da luta.

**Equipar**

- **RF-05:** O detalhe do Ecobeast (`creature_details`) ganha uma linha "Item": o ícone e o nome do item, ou "Nenhum item", com o botão Equipar (sem item) ou Trocar (com item).
- **RF-06:** O botão abre um painel por cima da tela, com os equipáveis da Mochila (ícone, nome, descrição e quantidade) e, se ele já segura um item, a opção "Tirar o item". Sem equipáveis na Mochila, o painel diz "Nenhum item equipável na Mochila. Compre na Loja." O voltar do Android fecha o painel (`handle_back`).
- **RF-07:** Tocar num item ou em "Tirar o item" chama o `Session`, que manda `POST /v1/me/items/hold`. Com `ok`, o painel fecha e a linha mostra o item novo. Com `ok` falso, o painel mostra o `error` e fica aberto.
- **RF-08:** Na tela da equipe (`TeamRow`), o Ecobeast com item mostra o ícone pequeno do item no cartão.
- **RF-09:** Antes de mudar o visual do detalhe e do cartão da equipe, Claude manda ao dono uma prévia renderizada de cada um e só aplica depois do ok.

**Luta**

- **RF-10:** O evento `held_heal`: a barra de HP sobe, sai o número verde da cura em cima do Ecobeast, como na cura do Revigorado, e o histórico mostra "<Ecobeast> recuperou <N> HP com <item>.".
- **RF-11:** O XP com a Fita já vem somado no `xp_gained`: a tela não muda.
- **RF-12:** O `BattleCreature` lê `held_item_id` (0 sem item), e o cartão do Ecobeast na luta (`BoardCreatureCard`) mostra o ícone pequeno do item.

## Critérios de aceite

- [x] O catálogo abre sem erro no `CatalogValidator`, com os equipáveis.
- [x] Na Loja, a categoria Equipáveis tem os 2 itens, com os ícones e a cor dourada.
- [x] Na Mochila, o equipável não tem o Usar, dentro e fora da luta.
- [x] No detalhe: equipar a Fita, trocar pela Seiva e tirar, com a Mochila mudando junto.
- [x] Na equipe, o ícone do item aparece no cartão de quem segura.
- [x] Na luta, a Seiva cura no fim da vez, com o número e a linha do histórico.
- [x] O projeto abre sem erros nem avisos de script novos.
- [x] O dono aprovou as prévias.
- [x] O dono confere no jogo.

## Desenho técnico

- `domain/models/item.gd`, `domain/models/battle_creature.gd` (`held_item_id`). O `CreatureInstance` já lê `held_item_id`.
- `core/data/catalog_schema.gd`: as colunas.
- `core/services/game_service.gd` e `api_game_service.gd`: `hold_item(uid, item_id)`; `core/autoload/session.gd`: o mesmo, atualizando o jogador.
- `screens/creature_details/`: a linha "Item" e o painel novo (`held_item_panel.gd` e `.tscn`), no estilo da tela.
- `screens/team/team_row.gd`: o ícone pequeno.
- `screens/bag/bag_item_row.gd`: sem o Usar para `can_hold()`.
- `screens/board_battle/board_creature_card.gd`: o ícone pequeno. `screens/board_battle/board_battle_screen.gd`: o `held_heal` em `_play_event` e a linha em `_line_for` (ou no `BattleNarrator`, se a linha não precisar do nome da vaga).
- `ui/theme/palette.gd`: a cor.
- Os 2 PNG.
- `client/SYSTEMS.md`: os itens equipáveis.

## Verificação

- `godot --headless --path client --editor --quit` e `godot --headless -d --path client --quit-after 60`, comparando os avisos com os de antes.
- Uma cena temporária em `client/zz_tmp_check/` que carrega os scripts mudados, apagada depois.
- As prévias do detalhe e do cartão da equipe, renderizadas e mandadas ao dono.
- O dono, no jogo: comprar, equipar, lutar e ver a cura e o XP.

## Tarefas

- [x] Item, catálogo, Mochila, Loja e os ícones.
- [x] As prévias do detalhe e do cartão, e o ok do dono.
- [x] O equipar no detalhe e o ícone na equipe.
- [x] A cura na luta e o item no cartão do Ecobeast.
- [x] Conferência sem janela e o `SYSTEMS.md`.

## Decisões da implementação

- **A linha "Item" do detalhe já existia** (com "Nenhum"): o ícone e o botão entram nela por código (`_build_item_row`), sem mudar a cena.
- **O painel lista os equipáveis com o botão Equipar em cada um**, mais o "Tirar o item" (só com item) e o Cancelar, no molde do `ReleasePanel`.
- **O `Session.hold_item` usa o `_apply_team_change`**, que recarrega o Santuário: a resposta traz só a equipe, e o item pode ser de um Ecobeast guardado.
- **O ícone do item vai no fim da fila de marcas do `TeamRow`** (depois dos Elementos, antes do estado) e no fim da fila de selos do `BoardCreatureCard`, com o `ItemIcon` de 32.
- **Na Mochila e na Mochila da luta não há código novo:** o equipável não passa em `can_be_used`, `can_capture` nem `can_feed`, e por isso fica sem o Usar e fora da Mochila da luta.
- **A cor dourada entrou só em `SHOP_CATEGORY_COLORS`:** os 2 itens têm ícone, e o `ITEM_CATEGORY_COLORS` só pinta o círculo de quem não tem.
- **Os ícones vêm do PixelLab** (2026-12-06, a pedido do dono, junto com as 2 Frutas): gerados numa chamada só (`create_1_direction_object` em 32×32, 10 gerações, 16 candidatos de cada um dos 4 itens, com 8 ícones atuais de referência) e acabados pelo `tidy.py`. O dono escolheu o candidato 0 para a Fita (o laço azul com o nó dourado) e o 25 para a Seiva (a gota âmbar sobre a folha). Os provisórios por script e o `make_held_items.py` saíram.
- **Conferência:** uma cena temporária em `client/zz_tmp_check/` baixou o catálogo sem erros, com os 2 itens, e outra, em janela, renderizou as prévias com a equipe do dono e a Fita posta só na memória; o dono aprovou. As cenas foram apagadas. O jogo abre sem avisos novos nos arquivos mudados. O equipar, a cura e o XP não foram vistos no jogo: ficam para o dono.
