# 03. Os equipáveis novos

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [01-battle-consumables](01-battle-consumables.md), [held-items](../held-items/README.md)

## Contexto

A held-items deixou cada Ecobeast segurar 1 item, que age sozinho em toda luta do jogador. Esta fase traz 6 equipáveis novos, que mudam atributos, a fila, o status, o desmaio e o Teleporte.

## Escopo

- A migration: as colunas `status_chance_factor`, `endure_once`, `moves_first` e `immovable`, a tabela `item_stat_modifiers` e os itens 29 a 34, sem `price`. Os espelhos do catálogo.
- As regras em `domain/items/held-effects.ts` (novo), chamadas pelo `board-engine.ts`, pela `roundQueue` e pelo `toCombatant`, com testes de unidade.
- No jogo: os 6 ícones e as linhas do histórico.

## Fora do escopo

- Itens nos selvagens e nos Domadores NPC.

## Requisitos

- **RF-01 (os modificadores):** quem segura um item com linhas em `item_stat_modifiers` tem o atributo multiplicado por `1 + percent / 100` na luta (Garra Afiada: Ataque × 1,10; Casca Grossa: Defesa × 1,10; Pena Veloz: Defesa × 0,90). O multiplicador soma com os Pós e com os estágios.
- **RF-02 (Pena Veloz):** a `roundQueue` põe quem segura um item com `moves_first` no começo da fila; entre dois, vale a Velocidade, como hoje.
- **RF-03 (Talismã da Sorte):** a chance de um status pegar em quem segura é multiplicada por `status_chance_factor`, venha de Técnica ou de marca no chão. Uma chance de 100% vira 50%.
- **RF-04 (Coração Teimoso):** uma vez por luta, um golpe de Técnica que desmaiaria quem segura deixa ele com 1 de HP. O dano de status e de marca no chão desmaia normalmente. Gera o evento `endured`.
- **RF-05 (Raiz Firme):** quem segura não é movido por Técnica de inimigo (hoje, o Teleporte); a Técnica acerta o resto do efeito, e o evento `held_firm` explica.
- **RF-06 (no competitivo):** como na held-items, o time do outro Domador luta com os itens dele.
- **RF-07 (o jogo):** os 6 ícones do PixelLab, escolhidos pelo dono; o histórico mostra "Ruvak aguentou firme com o Coração Teimoso!" e "A Raiz Firme segurou Nilgar no lugar!".

## Critérios de aceite

- [ ] Os testes de unidade cobrem os 6 itens.
- [ ] Na luta de teste, o Coração Teimoso salva uma vez e não salva da segunda.
- [x] O dono escolheu os ícones.
- [ ] Lint, tipos, unidade e e2e passam; o jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- A migration `new_items_held` cria `status_chance_factor`, `endure_once`, `moves_first`, `immovable`, a tabela `item_stat_modifiers` e os itens 29 a 34. A cópia `seed-data/item_stat_modifiers.json` ficou vazia; as 3 linhas moram só na migration.
- O `equipHeldEffects` (`domain/items/held-effects.ts`) copia os efeitos para o `Combatant.held` no começo da luta; o dano lê o `held.statPercent`, a fila põe a Pena antes de todos e o Teleporte para no `held_firm`.
- O Talismã também vale para o status de uma marca no chão; o sorteio só acontece com o fator menor que 1, para não mudar as sequências de antes.
