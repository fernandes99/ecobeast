# 28. A tela de Missões azul

- **Status:** concluída (aprovada pelo dono em 2026-12-06)
- **Depende de:** [25-bag-screen](25-bag-screen.md) (o fundo, as pílulas e o detalhe) e [23-blue-footer](23-blue-footer.md) (o rodapé)
- **Substitui:** a lista de missões escura da [explore-hud/03](../explore-hud/03-quest-tracker.md) (`QuestListPanel`)
- **Prévia:** [mockups/quest-screen.png](mockups/quest-screen.png)

## Contexto

Em 2026-12-06, o dono pediu: "Agora vamos melhorar a interface da tela de missões, quero que mantenha do design que estamos fazendo. [...] Mostrar também as recompensas e uma descrição da missão e a continuidade dela, se for possível com o que temos gravado no cliente ou servidor."

O pergaminho da Home e o quadro de Explorar abriam o `QuestListPanel`, no tema escuro antigo, só com o título, a barra e "de <NPC>", agrupados por ilha. O servidor já guarda o resto, mas não mandava em `GET /v1/me/quests`: as moedas, o item e o XP de cada missão, a conversa de início escrita no F2, a ordem da missão na fila do NPC e a data de entrega.

Para a continuidade, Claude propôs dois jeitos ("Parte N de M" sem dizer qual é a próxima, ou com o título da próxima apagado), e o dono escolheu "Parte N de M". Depois, aprovou a prévia ("Pode aplicar").

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A tela segue o padrão das telas azuis | "quero que mantenha do design que estamos fazendo" |
| Recompensas, descrição e continuidade | Pedido do dono |
| A continuidade é "Parte N de M" do NPC, sem revelar a próxima | "Parte N de M" |
| A tela fica como a prévia | "Pode aplicar" |

## Escolhas de Claude (_a revisar_)

- **Uma tela do Router** (`quests`), como a Mochila, aberta por cima da Home e de Explorar, no lugar do painel por cima.
- **Duas pílulas,** Em andamento e Concluídas, com a contagem.
- **A descrição é a primeira fala do NPC** na conversa de início, entre aspas. Toda missão ganha também a dica "Como cumprir", do tipo, porque nem toda missão tem conversa escrita (as da história usam a cena).
- **O ícone do tipo** vem do que já existe: a Esfera de Vínculo na captura, as espadas da Batalha nas lutas, a bússola do Explorar em explorar, ir e ficar, o pergaminho no "Fale com" e a Mochila no "Encontre um item".
- **O XP mostrado** é o da fonte `quest`; o bônus de abrir uma ilha só aparece na entrega, como hoje.
- **As concluídas** são as 50 entregues mais recentes.

## Requisitos

### Servidor

- **RF-01 (as em andamento):** cada missão de `quests` em `GET /v1/me/quests` ganha:
  - `description`: a primeira fala do NPC (`speaker` 1) no primeiro nível da conversa de início (`stage` 1, sem `option_id`), ou `null`;
  - `hint`: a dica do tipo (tabela abaixo);
  - `part` e `parts`: a ordem da missão entre as do mesmo NPC na mesma ilha (por `position`, de 1 em diante) e quantas são;
  - `counts_for_unlock`;
  - `reward`: `{coins, item_id, item_quantity, xp}`.
- **RF-02 (as concluídas):** a resposta ganha `completed`, as 50 missões entregues mais recentes das ilhas publicadas, da mais nova à mais velha, com `id`, `island_id`, `island_name`, `npc_id`, `npc_name`, `title`, `type`, `part`, `parts`, `reward` e `claimed_at`.

| Tipo | Dica |
| --- | --- |
| `capture_any` | Capture Ecobeasts selvagens em qualquer mapa. |
| `defeat_any` | Derrote Ecobeasts selvagens ou de Domadores, em qualquer mapa. |
| `explore_percent` | Ande pela ilha para tirar a névoa. O que você já descobriu conta. |
| `reach_place` | Ache o lugar na ilha e pise nele. |
| `talk_npc` | Ache essa pessoa num mapa e converse com ela. |
| `stay_minutes` | Fique explorando a ilha. O tempo só conta com você nela. |
| `find_species` | Entre numa luta com esse Ecobeast. |
| `defeat_species` | Derrote esse Ecobeast numa luta. |
| `defeat_tamer` | Vença esse Domador numa luta. A revanche também conta. |
| `find_item` | Ache no chão, compre na Loja ou ganhe de recompensa. |

### Cliente

- **RF-03 (a navegação):** o pergaminho da Home e o quadro de Explorar abrem a tela `quests` por cima (`Router.push`); de Explorar, as missões da ilha aberta vêm primeiro. O `QuestListPanel` sai.
- **RF-04 (o topo):** o fundo em degradê da Mochila, o título "Missões" no meio e as pílulas "Em andamento (N)" e "Concluídas (N)".
- **RF-05 (o cartão):** um `QuestCard` por missão, agrupados por ilha com o nome em cima: o ícone do tipo num disco, o título, "Parte N de M · <NPC>", a barra com o progresso curto e, embaixo, as recompensas em pílulas (a moeda e o valor, o "+N XP" e o ícone do item com o "×N"). Uma missão cumprida tem o aro verde e "Pronta! Fale com <NPC>" no lugar da barra; uma concluída, o ✓ e "Entregue em DD/MM".
- **RF-06 (o detalhe):** tocar num cartão abre o `QuestDetailPanel`, no estilo do detalhe da Mochila: o ícone, a etiqueta da ilha, o título, a fala do NPC entre aspas com o nome dele, "Como cumprir" com a dica, a barra com o progresso, as recompensas, a continuidade (uma bolinha por parte: cheia nas entregues, com aro na de agora e vazia nas que vêm; e "Depois: mais N missões de <NPC>" ou "É a última missão de <NPC>"), "Conta para abrir a próxima ilha" quando conta, e o Fechar.
- **RF-07 (vazia):** sem missão na pílula aberta, o pergaminho num círculo e "Nenhuma missão em andamento" com "Fale com quem tem o ! na cabeça para pegar uma.", ou "Nenhuma missão concluída".
- **RF-08 (o rodapé e o voltar):** o `HudFooter` só com o Voltar; o Voltar do aparelho fecha o detalhe e, depois, a tela.

## Critérios de aceite

- [x] O e2e de `GET /v1/me/quests` confere os campos novos e as concluídas.
- [x] A tela fica como a prévia, com dados de mentira (conferido na captura).
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo ("ta tudo conferido, pode dar o OK").

## Arquivos

- `server/src/domain/quests/quests.ts`: `questHint` e `questIntro`.
- `server/src/quests/quests.service.ts` e `quests.dto.ts`: os campos novos e o `completed`.
- `server/test/island-quests.e2e-spec.ts`.
- `client/domain/models/active_quest.gd`: os campos novos.
- `client/core/services/api_game_service.gd` e `client/core/autoload/session.gd`: o `completed_quests`.
- `client/screens/quests/` (nova): `quest_screen.gd`, `quest_card.gd`, `quest_detail_panel.gd` e `quest_style.gd` (o disco do tipo, a barra, as pílulas das recompensas e as bolinhas).
- `client/screens/hub/hub_screen.gd` e `client/screens/exploration/exploration_screen.gd`: abrem a tela.
- `client/screens/exploration/quest_list_panel.gd` (sai).
