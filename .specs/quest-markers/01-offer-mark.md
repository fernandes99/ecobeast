# 01. O "!" de missão para oferecer

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [auralis/06](../auralis/06-island-quests.md), [auralis/10](../auralis/10-quest-dialogues.md), [explore-hud/01](../explore-hud/)

## Contexto

Ver o [README](README.md).

## Escopo

- `GET /v1/me/quests` ganha `offers`: os pares (ilha, NPC) das ilhas publicadas cuja primeira missão não entregue da fila não tem linha em `player_quests`.
- Em Explorar numa ilha e nas salas, o NPC com oferta na ilha explorada ganha o "!" em cima, atualizado a cada releitura da lista (`Session.quests_changed`).

## Fora do escopo

- Marca de missão em andamento ou pronta.
- O NPC que é ator de uma cena e não está posto no mapa.

## Requisitos

- **RF-01:** o NPC posto numa ilha, no mapa ou numa sala, mostra o "!" quando a próxima conversa com ele oferece uma missão.
- **RF-02:** o "!" some depois de aceitar e volta com a próxima da fila, depois da entrega, ou depois de recusar.
- **RF-03:** o "!" sobe e desce 1 pixel, em pixels inteiros, num ciclo de 1,2 s.

## Critérios de aceite

- [x] O e2e `island-quests` confere que o NPC aparece em `offers` antes de aceitar e some depois.
- [ ] O dono vê o "!" num NPC com missão em Explorar e numa sala, e o vê sumir ao aceitar.

## Desenho técnico

- `server/src/quests/quests.service.ts`: `offers(userId)`, lendo as missões das ilhas publicadas em ordem de ilha, NPC e posição.
- `server/src/quests/quests.controller.ts` e `quests.dto.ts`: o campo `offers` (`QuestOfferMarkDto`).
- `client/core/services/api_game_service.gd`: `load_quests` devolve `{quests, offers}`.
- `client/core/autoload/session.gd`: `quest_offers`, `exploring_island_id` (gravado no `start_exploration`) e `has_quest_offer(npc_id)`.
- `client/ui/components/quest_marker.gd` (`QuestMarker`): o "!" desenhado no `_draw` e o balanço no `_process`.
- `client/ui/components/npc_sprite.gd`: `show_quest_offer(on)`, com a altura pelo pixel mais alto do primeiro quadro (com as peças vestidas da pessoa).
- `client/screens/exploration/exploration_screen.gd` (`_refresh_quests`) e `client/screens/interior/interior_screen.gd` (`_refresh_quest_offers`) ligam e desligam o "!".

## Verificação

```bash
cd server
npm run lint && npm run typecheck && npx vitest run --config ./vitest.config.e2e.ts test/island-quests.e2e-spec.ts
```
