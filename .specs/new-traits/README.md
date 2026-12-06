# new-traits

Traços novos para o catálogo, que hoje tem só 6 para cerca de 60 espécies (quase todas com Casca Dura, Instinto ou Brisa Ligeira). O primeiro é o Rastro Tóxico, o Traço oculto do Snekit e do Venomaw, que deixa uma Poça Tóxica por onde ele anda.

## Contexto

Em 2026-12-06, o dono pediu: "um traço que vai deixar toxico por 2 rodadas o campo onde o eco passa. Será um traço raro, e vamos colocar para o snekit essa possibilidade". Também pediu ideias de outros Traços.

O que já existe e o Traço usa:

- A marca Poça Tóxica (`ground_effects` 8, `toxic_pool`): quem está nela no fim de uma vez fica Envenenado ([field-effects](../field-effects/README.md)).
- O caminho de cada passo no tabuleiro (`path` no evento `moved`, em `board-engine.ts`).
- O Traço oculto (slot 3 de `species_traits`), que nasce 1 vez em 20 ([hidden-traits](../hidden-traits/README.md)) e que a Evolução mantém no slot 3 da forma nova.
- A rodada do tabuleiro (`state.round`, o evento `round_started`): todos em campo jogam uma vez, na ordem da fila. No código, rodada e turno são a mesma coisa.

Até aqui, toda marca dura um número de **vezes** (cada ação de qualquer Ecobeast gasta 1, em `ageMarks`), e não de rodadas.

## Objetivos

1. O Traço Rastro Tóxico no catálogo, como o Traço oculto do Snekit e do Venomaw.
2. A marca que dura um número de rodadas, e não de vezes, para o rastro.

## Anti-objetivos

- Mudar a Poça Tóxica das Técnicas, que continua contando vezes.
- Um rastro que envenena o próprio Snekit só por ele andar.

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| O rastro dura "2 rodadas de verdade": o resto da rodada em que o Ecobeast anda e mais 2 rodadas inteiras, e some no começo da terceira | Todo Ecobeast tem ao menos 2 vezes de chance de pisar nele, mesmo que o Snekit ande por último na fila |
| A marca ganha um prazo em rodadas (o caminho A), no lugar de converter as rodadas em vezes | A conversão erra quando alguém cai ou é trocado e a fila muda |
| Traço raro, no Snekit | Pedido do dono |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| "Raro" é o Traço oculto (slot 3), 1 chance em 20 | É o jeito de Traço raro que o jogo já tem |
| O Venomaw também tem o Rastro Tóxico no slot 3 | A Evolução leva o Traço para o mesmo slot da forma nova; sem ele, o Snekit perderia o Traço ao evoluir |
| Nome Rastro Tóxico, slug `toxic_trail`, id 7 | O próximo id livre de `traits` |
| O rastro pinta o hexágono de onde ele saiu e os do meio do caminho, não o de chegada | O Snekit (só Instinto) não é imune ao Envenenado e se envenenaria parado no fim da vez |
| A marca usada é a Poça Tóxica (8) | Já existe, com a cor e o desenho no tabuleiro |
| O aliado que pisa no rastro também fica Envenenado | É a regra de toda marca: age dos dois lados |
| Só o andar da própria vez deixa rastro; o Teleporte, a troca e a entrada no tabuleiro não | É "por onde ele passa" |
| Passar de novo pelo mesmo hexágono renova o prazo, e o rastro toma o lugar de outra marca no hexágono (e vice-versa) | É o que `placeMarks` já faz: a marca nova substitui a antiga |

## Fora do escopo

- Desenho próprio do rastro no tabuleiro: é a Poça Tóxica, como já aparece.
- A IA desviar do rastro.
- Mostrar na tela que o Traço do Ecobeast é o oculto.
- Os Snekits e Venomaws que já existem não ganham o Traço.

## Ideias para as próximas fases

Propostas de Claude em 2026-12-06, ainda sem decisão do dono:

| Tipo | Traço | Efeito |
| --- | --- | --- |
| Rastro | Pegadas em Brasa | Deixa Chão em chamas por onde anda (linha do Ruvo) |
| Rastro | Passo Florido | O hexágono onde ele para vira Jardim |
| Rastro | Pés Leves | Não sofre nenhuma marca do chão |
| Posição | Investida | +10% de dano por hexágono andado antes de atacar |
| Posição | Tocaia | +30% de dano se não se mexeu na vez |
| Posição | Muralha | Os aliados vizinhos recebem 15% menos dano |
| Posição | Território | O inimigo que termina a vez ao lado dele perde Velocidade |
| Contato | Espinhos | Quem bate nele com contato perde 1/8 do HP (no GDD) |
| Contato | Pele Venenosa | Quem bate nele com contato tem 30% de chance de ficar Envenenado |
| Estado | Sangue Frio | Imune a Amedrontado e Confuso |
| Estado | Fotossíntese | Recupera 1/16 do HP no fim de cada vez, de dia |
| Entrada | Olhar Gélido | Ao entrar, os inimigos vizinhos perdem 1 de Ataque (no GDD) |

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-toxic-trail](01-toxic-trail.md) | O Rastro Tóxico: a marca com prazo em rodadas e o Traço oculto do Snekit e do Venomaw | concluída; falta o dono conferir no jogo |
