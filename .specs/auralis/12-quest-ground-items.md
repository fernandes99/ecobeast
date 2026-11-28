# 12. O item no chão que só aparece durante uma missão

- **Status:** concluída (falta o dono conferir no F2 e no jogo)
- **Depende de:** [09-ground-items](09-ground-items.md), [06-island-quests](06-island-quests.md), [07-quest-editor](07-quest-editor.md), [explore-hud/01](../explore-hud/01-quest-list.md)

## Contexto

Em 2026-11-28, o dono pediu: "Alguns itens eu quero que só apareça no mapa quando o usuário estiver naquela missão. Para isso eu quero que tenha uma opção nos itens de 'Aparecer apenas quando estiver nessa missão': dai eu seleciono alguma missão. Caso não tenha nenhuma, aquele item sempre vai aparecer. Caso esteja preenchido, o item só será exibido quando o usuário estiver com a missão em progresso."

## Decisões

Do dono, em 2026-11-28:

| Decisão | Motivo |
| --- | --- |
| Cada item no chão tem a opção "Aparecer apenas quando estiver nessa missão", com a escolha de uma missão | "eu quero que tenha uma opção nos itens" |
| Sem missão, o item sempre aparece; com missão, só com ela em progresso | "Caso não tenha nenhuma, aquele item sempre vai aparecer" |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| "Em progresso" é a missão aceita e não entregue, a mesma lista do quadro de Explorar (`GET /v1/me/quests`); a pronta para entregar também conta | É o que o jogo já chama de missão ativa; o item some quando ela é entregue |
| Só as missões da própria ilha podem ser escolhidas | O item e a missão vivem na mesma ilha, e o F2 já lista as missões da ilha salva |
| O servidor manda na entrada todos os itens que o Domador ainda pode pegar, com a missão de cada um, e o jogo esconde o de missão que não está ativa; ele aparece na hora em que o jogador aceita a missão, sem sair da ilha | Com o filtro só na entrada, o item da missão aceita durante a visita só apareceria na próxima entrada |
| Pegar o item de uma missão que o Domador não tem ativa responde 409, "Esse item só aparece durante uma missão." | O servidor é a autoridade |
| Apagar a missão deixa o item sem missão (`ON DELETE SET NULL`): ele passa a aparecer sempre | Apagar o item junto seria uma surpresa; o F2 mostra a mudança na próxima leitura da ilha |

## Escopo

- O banco: `island_ground_items.quest_id`, com a FK para `quests` (`ON DELETE SET NULL`), na migration `20270227000000_ground_item_quest`.
- O servidor: o `quest_id` no rascunho, na publicação, na versão lida e na entrada da ilha, e a conferência na coleta.
- O F2: a escolha da missão no painel da ferramenta Itens.
- O jogo: o item da missão escondido e sem coleta enquanto ela não está ativa.

## Fora do escopo

- Um item que aparece só depois de entregar uma missão, ou só antes de aceitar.
- Mais de uma missão por item.
- Marcar no mapa do F2 os itens que pedem missão.

## Requisitos

- **RF-01:** o item do rascunho aceita `quest_id`, vazio ou o id de uma missão da própria ilha. Salvar e publicar recusam, com "O item no chão N pede uma missão que não é desta ilha.", outra missão (e qualquer missão numa ilha nova, que ainda não tem nenhuma). O item sem missão deixa o hash da ilha como antes.
- **RF-02:** a versão publicada guarda a missão do item, e `POST /v1/me/exploration` numa ilha responde, em cada item de `ground_items`, o `quest_id` (ou `null`).
- **RF-03:** `POST /v1/me/ground-items/pick` de um item com missão confere, antes do lugar, que o Domador tem a missão aceita e não entregue; sem ela, responde 409 "Esse item só aparece durante uma missão.".
- **RF-04:** no painel da ferramenta Itens do F2, embaixo de "Escondido", a linha "Aparecer apenas quando estiver nessa missão" tem a lista "Nenhuma: sempre aparece" e as missões da ilha salva ("NPC: título"), lidas pelo painel Missões. A escolha vale para o próximo item posto e muda o escolhido, com o desfazer. Numa ilha ainda não salva, a lista fica só com "Nenhuma" e o aviso "Salve a ilha para escolher uma das missões dela."; uma missão escolhida que não está mais na lista aparece como "Missão N (não está na lista)".
- **RF-05:** em Explorar, o item com missão não brilha e não é pego enquanto a missão não está em `Session.quests`. Quando a lista muda (`Session.quests_changed`: ao aceitar, ao entregar e na releitura), os itens são conferidos de novo: o da missão aceita passa a brilhar (e é pego se o Domador já está no hexágono), e o da entregue some.

## Onde ficou

- O banco: a migration `20270227000000_ground_item_quest` e o `IslandGroundItem.questId` do `schema.prisma`.
- As regras: o `DraftItem.questId`, o `KnownIds.questIds` e a conferência em `itemsError`, e o hash só com a missão, em `server/src/domain/islands/island-draft.ts`; o `questAllows` em `server/src/domain/islands/ground-items.ts`.
- O servidor: o `IslandsEditorService` (o `knownIds(islandId)` com as missões da ilha, o DTO `quest_id`, a escrita da versão), o `IslandsService.readVersion`, o `toGroundItemDto` e a conferência do `GroundItemsService.pick`.
- O F2: o `GroundItemPanel` (`quest_id`, a lista e o `set_quests`), o `QuestPanel.all_quests` e o `npc_name`, ligados no `EditorTools`.
- O jogo: o `MapGroundItem.quest_id`, o `GroundItemSprite.active` e, na `ExplorationScreen`, o `_check_ground_item` com as missões do `Session` e a releitura no `_refresh_quests`.
- Os testes: o `questAllows` em `ground-items.spec.ts`, a missão do item em `island-draft.spec.ts` e o e2e `ground-items.e2e-spec.ts` (a missão de outra ilha recusada, o `quest_id` na entrada e a coleta recusada antes de aceitar).

## Critérios de aceite

- [x] Salvar um item com a missão de outra ilha responde 400, e com uma missão da ilha ele volta na leitura do rascunho.
- [x] A entrada na ilha manda o `quest_id` de cada item, e pegar o item da missão antes de aceitar responde 409.
- [x] Os testes de unidade e os e2e do servidor passam, e os scripts mexidos do cliente compilam com os autoloads.
- [ ] No F2, escolher a missão de um item, salvar e publicar.
- [ ] Em Explorar, o item não brilha antes de aceitar a missão, aparece ao aceitar e some ao entregar.
