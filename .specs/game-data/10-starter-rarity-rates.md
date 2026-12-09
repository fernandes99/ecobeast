# 10. Os iniciais na escala de Raro

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [09-rarity-rates](09-rarity-rates.md)

## Contexto

A [09](09-rarity-rates.md) deixou os 9 iniciais (as linhas do Ruvo, do Nilu e do Seedlet) fora da escala de raridade, de propósito: eles são Raros, mas nasciam bem mais que um Raro. Em 2026-12-09, o dono achou que eles aparecem com facilidade demais e pediu a escala de Raro também para eles.

Antes desta fase, o Nilu e o Seedlet tinham taxa 100 no melhor bioma, e o Ruvo 60: mais que a Puffcoo, o Comum que mais nasce. Com a equipe no nível 5, as três linhas eram 93% do que nascia na água rasa, 100% na água profunda, 53% na praia, 41% no boreal e 30% na planície.

## A regra

A escala da [09](09-rarity-rates.md), na linha de Raro: o nascimento no melhor bioma é 15 na 1ª forma, 5 na 2ª e 2 na final. Os outros biomas ficam na mesma proporção de antes (taxa antiga × alvo ÷ taxa no melhor bioma, arredondada, com mínimo 1). A captura é 40, 25 e 15.

| Ecobeast | Captura | Biomas antes | Biomas agora |
| --- | --- | --- | --- |
| Ruvo | 45 → 40 | Planície 60, Boreal 10, Pedra 30, Colina 50, Montanha 20, Deserto 40, Vulcão 20 | 15, 3, 8, 13, 5, 10, 5 |
| Ruvak | 45 → 25 | Planície 20, Boreal 5, Pedra 30, Colina 40, Montanha 40, Deserto 30, Vulcão 30 | 3, 1, 4, 5, 5, 4, 4 |
| Ruvaroth | 45 → 15 | Planície 3, Pedra 15, Colina 10, Montanha 20, Deserto 10, Vulcão 15 | 1, 2, 1, 2, 1, 2 |
| Nilu | 45 → 40 | Planície 5, Boreal 5, Água rasa 100, Água profunda 30, Neve 10, Praia 50 | 1, 1, 15, 5, 2, 8 |
| Nilgar | 45 → 25 | Planície 3, Boreal 3, Água rasa 60, Água profunda 40, Neve 5, Praia 15 | 1, 1, 5, 3, 1, 1 |
| Nilgorr | 45 → 15 | Água rasa 10, Água profunda 30, Praia 5 | 1, 2, 1 |
| Seedlet | 45 → 40 | Planície 50, Boreal 100, Pedra 5, Colina 15, Montanha 5, Deserto 5, Praia 10 | 8, 15, 1, 2, 1, 1, 2 |
| Grovequill | 45 → 25 | Planície 20, Boreal 50, Pedra 3, Colina 10, Montanha 3 | 2, 5, 1, 1, 1 |
| Arbornix | 45 → 15 | Planície 5, Boreal 25, Colina 3, Montanha 1 | 1, 2, 1, 1 |

Pela simulação do sorteio (`rollSpawns`) com a equipe no nível 5, as três linhas passam a ser 9% do que nasce na planície, 13% no boreal, 11% na colina e 16% na praia.

## Escopo

- A migration `starter_rarity_rates`, com a captura e as taxas de bioma da tabela.

## Fora do escopo

- As zonas (`species_biome_zones`), que seguem multiplicando a taxa como antes.
- O `seed-data`, que guarda o catálogo original (ainda com o Elu) e não acompanha as migrations.
- A água. Na água rasa e na profunda, quase só nascem o Nilu e o Tidebud, então o Nilu continua sendo a maior parte do que aparece lá (75% a 100%). Com menos peso total, a água também recebe bem menos Ecobeasts por mapa. O que resolve isso é uma linha Comum de água, para quando o dono pedir.
- A escolha do inicial: o jogador continua escolhendo o inicial em `starter_options`, sem captura.

## Requisitos

- **RF-01:** Os 9 iniciais têm a `capture_rate` e as taxas de bioma da tabela acima. Nenhum bioma ganha ou perde linha.

## Critérios de aceite

- [x] O banco tem as taxas e a captura da tabela.
- [ ] No jogo, o Ruvo, o Nilu e o Seedlet aparecem bem menos em terra, e as formas finais ficam difíceis de capturar.
