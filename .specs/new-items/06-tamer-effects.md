# 06. Os efeitos do Domador no servidor

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [01-battle-consumables](01-battle-consumables.md)

## Contexto

Até aqui, todo item age num Ecobeast. Os itens do Domador (Incenso do Saber, Trevo da Sorte, Sandálias do Vento e Lanterna) agem no jogador por um tempo, contado no relógio de verdade. Esta fase cria o efeito guardado e o aplica no XP e nas moedas da luta; a velocidade e a luz são do jogo (fase 07).

## Escopo

- A migration: a tabela de catálogo `tamer_effects`, a tabela do jogador `player_tamer_effects`, as colunas `tamer_effect_id`, `effect_minutes` e `effect_value`, e os itens 49 a 52, sem `price`. Os espelhos do catálogo.
- As regras em `domain/items/tamer-effects.ts` (novo), com testes de unidade.
- O uso pelo `POST /v1/me/items/use`, os efeitos ativos no `GET /v1/me` e o XP e as moedas no fim da luta.

## Fora do escopo

- A tela e o efeito em Explorar (fase 07).
- O XP do Domador (o `tamer-level`): o Incenso vale só para os Ecobeasts.

## Requisitos

- **RF-01 (usar):** o item cria o efeito com o `effect_value` dele e `ends_at` daqui a `effect_minutes`; com o mesmo efeito ativo, soma `effect_minutes` ao que falta, até 2 horas a partir de agora (`TAMER_EFFECT_MAX_MINUTES = 120`). Com 2 horas já cheias: "O efeito já está no máximo." e o item não é gasto.
- **RF-02 (o valor):** um efeito ativo de outro item com valor diferente fica com o maior dos dois.
- **RF-03 (no fim da luta):** com o `xp` ativo, o XP de cada Ecobeast é multiplicado pelo valor (depois da Fita do Aprendiz); com o `coins` ativo, as moedas são multiplicadas, arredondando para baixo. Vale em toda luta que dá XP ou moedas.
- **RF-04 (o perfil):** `GET /v1/me` traz `tamer_effects`: a lista dos ativos, com `tamer_effect_id`, `value` e `ends_at`. Os vencidos não aparecem e são apagados quando o jogador usa outro.

## Critérios de aceite

- [ ] Os testes de unidade cobrem somar o tempo, o teto, o maior valor e o vencimento.
- [ ] Um e2e usa o Incenso, vê o efeito no `/v1/me` e vê o XP da luta de teste multiplicado, lendo o valor do catálogo.
- [ ] Lint, tipos, unidade e e2e passam.

## Como ficou

- A migration `tamer_effects` cria `tamer_effects`, `player_tamer_effects` (com `player_id`, como as outras tabelas do jogador), as colunas `tamer_effect_id`, `effect_minutes` e `effect_value` e os itens 49 a 52.
- As regras moram em `domain/items/tamer-effects.ts` (`extendEffect`, `boostOf`); o `TamerItemsService` usa o item sem `creature_uid`, e o `loadTamerBoosts` prende o XP e as moedas no `BattleState.tamerBoosts` quando a luta abre. Um efeito que acaba no meio da luta vale até o fim dela.
