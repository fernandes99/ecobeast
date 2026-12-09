# 01. O Vínculo no servidor

- **Status:** concluída
- **Depende de:** [progression](../progression/README.md) (o XP, o nível e a Evolução), [held-items/01](../held-items/01-held-rules.md) (os equipáveis) e [capture](../capture/README.md) (a captura)

## Contexto

Ver o [README](README.md).

## Requisitos

**A regra**

- **RF-01:** Uma função pura, `bondChange`, em `src/domain/progression/bond.ts`, dá o Vínculo de um Ecobeast depois de uma luta, a partir do Vínculo de antes, se a luta foi vencida, se ele lutou, se desmaiou, quantos níveis subiu e o `bond_boost` do item dele (0 sem item):

| Situação | Muda |
| --- | --- |
| Vitória em que ele lutou e não desmaiou | +3 + `bond_boost` |
| Vitória em que ele estava no time sem lutar e sem desmaiar | +1 + `bond_boost` |
| Cada nível subido na luta | +2 + `bond_boost` |
| Desmaiou na luta (uma vez só, mesmo se caiu mais de uma) | −5 |

  O resultado fica entre 0 e 255. Quem desmaiou não ganha o bônus da vitória, mas ganha o dos níveis. Quem não lutou e terminou a luta com 0 de HP sem ter desmaiado nela (já entrou desmaiado) não ganha o +1 de quem estava no time.
- **RF-02:** Conta como vitória só o resultado `victory`. Na derrota, na fuga e na captura, só o desmaio muda o Vínculo.
- **RF-03:** "Lutou" é estar no `foughtBy` de algum inimigo. "Desmaiou" é ter chegado a 0 de HP em algum momento da luta, mesmo se voltou depois. O motor guarda essa marca no `Combatant`.

**O fim da luta**

- **RF-04:** O fim de toda luta do jogador (selvagem, Domador NPC, Domador da ilha, Arena e Liga) grava o Vínculo novo de cada Ecobeast do time do jogador, na mesma transação do HP e do XP. O competitivo não muda o Vínculo de ninguém: a luta dele já não grava nada no time do jogador (nem HP, nem XP) e marca `noRewards` (ver RF-05). _Mudou na implementação: a spec contava o competitivo, mas ele não passa pela gravação do fim da luta._
- **RF-05:** A luta de teste (`noRewards`) e o modo deus do F3 (`godMode`) não mudam o Vínculo.
- **RF-06:** O cliente vê o Vínculo novo pelo `/v1/me`, que a tela da luta já relê no fim. A resposta do fim da luta não muda.

**O começo**

- **RF-07:** O Ecobeast capturado começa com um Vínculo sorteado pelo servidor, uniforme de 40 a 120 com as duas pontas. O sorteio é o último do `createCreature` (depois do gênero) e só acontece sem o `bond` pronto nos parâmetros, que o inicial passa.
- **RF-08:** O inicial começa com 120.
- **RF-09:** A migration sobe para 120 o inicial de cada Domador que já existe: o Ecobeast mais antigo dele por `caught_at` (no empate, o menor `uid`), se ele ainda tiver 70. Os outros ficam como estão.
- **RF-10:** O Vínculo não muda ao evoluir, ao ir para o Santuário nem ao voltar.

**A evolução**

- **RF-11:** O `evolutionOffer` aceita o gatilho `bond`: a regra vale para quem subiu de nível, com Vínculo ≥ `min_bond` e, se a regra tiver `min_level`, nível ≥ `min_level`. O Vínculo usado é o de depois da luta (RF-01). A regra de menor id continua valendo primeiro, e a oferta, o aceitar e o "Não evoluir" são os mesmos da evolução por nível.
- **RF-12:** O `planVictory` passa ao `evolutionOffer` o Vínculo de depois da luta, e o `loadLearning` lê o `min_bond` das regras.

**O Pingente do Afeto**

- **RF-13:** A coluna `items.bond_boost` (`bondBoost Int?`, `CHECK > 0`): os pontos somados a cada ganho de Vínculo de quem segura o item. Os itens sem o efeito ficam com nulo.
- **RF-14:** O item 21, na categoria 5:

| id | slug | Nome | Descrição | Preço | `sort_order` | `bond_boost` |
| --- | --- | --- | --- | --- | --- | --- |
| 21 | `affection_pendant` | Pingente do Afeto | Equipado num Ecobeast, faz o Vínculo dele subir 1 a mais em cada ganho. | 1500 | 21 | 1 |

- **RF-15:** Um item é equipável quando tem `xp_boost`, `end_turn_heal` ou `bond_boost`.

## Critérios de aceite

- [x] Unidade (`bond.spec.ts`): vitória lutando dá +3; vitória sem lutar dá +1; cada nível dá +2; desmaiar tira 5 e cancela o bônus da vitória, mas não o dos níveis; desmaiar duas vezes tira 5; derrota, fuga e captura sem desmaio não mudam nada; o Pingente soma 1 em cada ganho e não muda a perda; o resultado não passa de 255 nem fica abaixo de 0.
- [x] Unidade (`evolution.spec.ts`): o Hushling evolui ao subir de nível com 220; o Hushling não evolui com 220 sem subir de nível; o Snekit não evolui no nível 31 com 255; o Snekit não evolui no nível 32 com 219; o Snekit evolui no nível 32 com 220; as regras de nível e de horário continuam iguais.
- [x] Unidade (`creature-factory.spec.ts`): o sorteio do Vínculo fica de 40 a 120 e alcança as duas pontas com o `random` nos extremos.
- [x] E2e: numa luta de Explorar vencida, quem lutou sobe 3 (mais 2 por nível), visto no `/v1/me`; com o Pingente, sobe 4.
- [x] E2e: o inicial nasce com 120; o capturado nasce entre 40 e 120.
- [x] E2e: equipar o Pingente funciona pela `items/hold` (no `bond.e2e-spec.ts`, antes da luta).
- [x] O `GET /v1/catalog` traz o item 21 e a coluna `bond_boost`.
- [x] Lint, typecheck, `npm test` e os e2e tocados passam. A suíte e2e inteira roda uma vez no fim.

## Desenho técnico

- `prisma/schema.prisma`: `bondBoost Int? @map("bond_boost")` em `Item`, com `/// CHECK > 0 (migration bond)`.
- A migration `<data>_bond` (SQL à mão + `migrate deploy`): a coluna e o `CHECK`, o item 21 com o `setval`, e o `UPDATE` do inicial de cada Domador (RF-09). O `seed-data/items.json` ganha `"bond_boost": null` em cada linha, na ordem das colunas, por causa do `bundle.e2e-spec.ts`.
- `src/domain/progression/bond.ts`: `bondChange` e as constantes (`WIN_FOUGHT = 3`, `WIN_BENCH = 1`, `PER_LEVEL = 2`, `FAINT = 5`, `MAX_BOND = 255`).
- `src/domain/rules/creature-factory.ts`: sai o `START_BOND`; o `createCreature` sorteia o Vínculo de 40 a 120 com o `random` que já recebe, como último sorteio, a não ser que receba o `bond` pronto, e o inicial passa 120 (`STARTER_BOND`, no `player.service.ts`).
- `src/domain/battle/types.ts`: a marca `fainted?: boolean` no `Combatant`, ligada pelo `faintIfDown` (`status.ts`), onde o motor solta o evento `fainted`.
- `src/battle/battle-records.service.ts`: o `teamBonds` lê o `bond` e o `bond_boost` do item equipado de cada Ecobeast do time e calcula o Vínculo de depois da luta pelo `bondChange`, depois do `progressTeam` (que dá os níveis) e antes do `planVictory`, que passou do `progressTeam` para o `finish`; o `saveTeam` grava o `bond` no mesmo `updateMany` do HP e do XP, em qualquer resultado. _Mudou na implementação: o `bond_boost` não entrou no `BattleItem` nem no `battle-catalog.ts`, porque o motor da luta não o usa e a gravação do fim não recebe o catálogo da luta; ele é lido junto com o Vínculo._
- `src/domain/progression/evolution.ts`: o `minBond` no `EvolutionRule`, o gatilho `bond` no `offers` e o parâmetro do Vínculo; `src/progression/progression.service.ts`: o `bondAfter` no `LeveledCreature` e o `minBond` no `loadLearning`.
- `src/domain/items/held-item.ts`: o `isHoldable` com `bond_boost`.
- O espelho do catálogo do cliente (`client/core/data/catalog_schema.gd`) ganha `bond_boost` nesta fase: o `CatalogValidator` recusa coluna desconhecida, e a migration vai para o banco compartilhado.
- `GDD.md`: o Vínculo (ganho, perda, começo e evolução) e o Pingente na tabela de itens. `.specs/progression/` e `.specs/inventory-shop/architecture.md`: a regra e a coluna.

## Verificação

- `npm run lint`, `npm run typecheck` e `npm test` em `server/`.
- Os e2e da luta no tabuleiro, do jogador (o inicial), da captura, dos itens, do catálogo e do seed; a suíte inteira no fim.

## Tarefas

- [x] Testes do `bondChange`, do `evolutionOffer` e do sorteio, vendo falhar.
- [x] A regra pura, o sorteio e a evolução.
- [x] A migration, o catálogo e o espelho do cliente.
- [x] A marca de desmaio no motor e a gravação no fim da luta.
- [x] Os e2e.
- [x] O GDD e as arquiteturas citadas.
