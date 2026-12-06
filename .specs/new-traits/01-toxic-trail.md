# 01. O Rastro Tóxico

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [board-battle/02](../board-battle/02-board-engine.md) (o motor do tabuleiro), [field-effects](../field-effects/README.md) (a Poça Tóxica) e [hidden-traits](../hidden-traits/README.md) (o Traço oculto)

## Contexto

Ver o [README](README.md).

## Requisitos

- **RF-01:** O Traço 7, `toxic_trail`, "Rastro Tóxico", com a descrição: "Deixa uma Poça Tóxica nos hexágonos por onde passa, que dura até o fim da segunda rodada seguinte."
- **RF-02:** O Snekit (23) e o Venomaw (24) têm o Rastro Tóxico no slot 3, oculto. O Instinto continua no slot 1.
- **RF-03:** Uma marca pode contar rodadas no lugar de vezes (`byRound`). Ela não gasta nada em `ageMarks` no fim de cada vez; no começo de cada rodada, o `remaining` dela desce 1, e ela some com o evento `mark_ended` quando chega a 0. A marca sem `byRound` continua como hoje.
- **RF-04:** Quando um Ecobeast com o Rastro Tóxico anda na própria vez, logo depois do evento `moved`, o servidor põe a Poça Tóxica (8) em todos os hexágonos do caminho menos o de chegada (o de saída e os do meio), com `remaining` 3 e `byRound`, pelo `placeMarks` (o evento `mark_placed` de cada hexágono). Como o andar é de 1 hexágono por vez (`MOVE_RANGE`), hoje o rastro de cada passo é só o hexágono de saída, e os passos seguidos formam a trilha.
- **RF-05:** Ficar parado, ser teleportado, entrar no tabuleiro e trocar não deixam rastro.
- **RF-06:** O rastro age como toda Poça Tóxica: quem está nele no fim de qualquer vez, aliado ou inimigo, tenta ficar Envenenado, e os imunes (Toxina e Metal) não ficam.

## Critérios de aceite

- [x] Unidade (`toxic-trail.spec.ts`): o Ecobeast com o Traço que anda deixa a Poça Tóxica no hexágono de saída, e não no de chegada.
- [x] Unidade: o rastro deixado na rodada R continua nas rodadas R+1 e R+2 e some no começo da R+3, com `mark_ended`, por mais vezes que passem.
- [x] Unidade: quem está parado no rastro no fim de uma vez fica Envenenado.
- [x] Unidade: sem o Traço, andar não deixa marca; com ele, ficar parado não deixa marca.
- [x] Unidade: as marcas das Técnicas continuam acabando por vezes.
- [x] A rota `/v1/traits/toxic_trail` responde 200, e o `GET /v1/catalog` traz o Traço e os slots 3 do Snekit e do Venomaw.
- [x] Lint, typecheck e testes do servidor (unidade e os e2e tocados) passam.
- [ ] No jogo, um Snekit com o Traço (pelo F3 ou pelo Testar técnica do F1) deixa a Poça Tóxica pelo caminho, e ela some depois de 2 rodadas inteiras.

## Desenho técnico

- A migration `20270316000000_toxic_trail` (SQL à mão + `migrate deploy`): o `INSERT` em `traits` e em `species_traits` (`(23, 7, 3, true)` e `(24, 7, 3, true)`). O `seed-data` fica como está: ele guarda a carga inicial, e o Snekit também entrou só por migration.
- `server/src/domain/board/types.ts`: `byRound?: boolean` em `GroundMark`.
- `server/src/domain/board/marks.ts`: `placeMarks(context, cells, groundEffectId, turns, byRound = false)`; `ageMarks(context, byRound = false)` só envelhece as marcas do tipo pedido; `leaveTrail(context, spot, from, path)` e a constante `TOXIC_POOL = 8`.
- `server/src/domain/board/board-engine.ts`: `startRound` chama `ageMarks(context, true)` depois do `round_started`; depois do `moved`, `leaveTrail`.
- O `remaining` da marca com `byRound`, no evento e no estado mandado ao cliente, é o número de rodadas que faltam; o cliente não usa esse número.
- O cliente não muda: ele já desenha a Poça Tóxica no `mark_placed` e a apaga no `mark_ended`.
- `GDD.md`: o Rastro Tóxico na tabela de Traços.

## Verificação

- `npm run lint`, `npm run typecheck` (ou `tsc`) e `npm test` em `server/`, e os e2e do catálogo.
- No jogo, pelo editor do Godot, com o servidor no ar.

## Tarefas

- [x] Testes do prazo em rodadas e do rastro, vendo falhar.
- [x] O prazo nas marcas e o rastro no motor.
- [x] A migration e o GDD.
- [x] Suíte do servidor.

## Resultado da verificação

Em 2026-12-06, os 6 testes de `toxic-trail.spec.ts` foram escritos antes do código, e os 2 do rastro (o hexágono de saída e o prazo de rodadas) falharam pela regra que faltava; depois, todos passaram, com os 183 testes do tabuleiro. O lint e o typecheck passaram. Na suíte de unidade (1454 testes), só falhou uma vez o "a Colina fica de 5% a 15%" do gerador de mapas, que passou sozinho em seguida (instável sob carga, sem relação com o tabuleiro). Nos e2e (852 testes), só falhou o `weather_transitions` do `seed.e2e-spec.ts`, pelas migrations do clima de outra sessão, ainda sem o JSON igual. Um e2e temporário, apagado depois, confirmou a rota `/v1/traits/toxic_trail` (id 7, Rastro Tóxico) e os slots 3 ocultos do Snekit e do Venomaw no `GET /v1/catalog`. Falta o dono conferir no jogo.
