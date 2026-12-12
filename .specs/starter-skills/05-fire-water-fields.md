# 05. A Fogueira e o Charco

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [03-seedlet-thorn-skills](03-seedlet-thorn-skills.md)

## Contexto

A Cerca de Espinhos do Seedlet ([fase 3](03-seedlet-thorn-skills.md)) é a única Técnica de começo de jogo que só põe uma marca no chão; todas as outras do tipo chegam do nível 17 em diante, e o Chão em chamas não tinha nenhuma que só o pusesse. O dono pediu as Técnicas de campo do Ruvo e do Nilu, no mesmo molde, e escolheu entre as ideias de Claude: a Fogueira para o Ruvo e o Charco para o Nilu (no lugar do Lodo, que poria o Lamaçal), as duas no nível 7, sem mudar com o que eles nascem.

## Escopo

- A migração `20270412000000_fire_water_fields`, com linhas novas em `skills` e `species_skills` e o Jato de Maré do Nilu mudado de nível.
- Os efeitos das duas Técnicas na luta, recortados do kit pelo `cut_effects.gd`.
- Os ícones nos quadros 3 e 4 do Lote 7 dos prompts.

## Requisitos

- **RF-01:** Duas Técnicas de Suporte (3), contra Inimigo (1), de um alvo (1), com alcance 2, poder 0, precisão 0, prioridade 0, PP 20, 3 vezes de espera, sem contato, e a marca por 6 vezes, como a Cerca de Espinhos:

  | id | slug | name | Elemento | Marca |
  | --- | --- | --- | --- | --- |
  | 148 | `fogueira` | Fogueira | Fogo (1) | Chão em chamas (1) |
  | 149 | `charco` | Charco | Água (2) | Poça d'Água (11) |

  Descrições:
  - **Fogueira:** "Acende uma fogueirinha num hexágono a até 2 de distância. Quem para no chão em chamas se queima."
  - **Charco:** "Alaga um hexágono a até 2 de distância. Quem para no charco fica Encharcado."

- **RF-02:** Os learnsets, por nível (método 1):

  | Técnica | Ruvo, Ruvak e Ruvaroth | Snelt, Smeltrudge e Magmollusk | Nilu, Nilgar e Nilgorr |
  | --- | --- | --- | --- |
  | Fogueira | 7 (nova) | 7 (nova) | — |
  | Charco | — | — | 7 (nova) |
  | Jato de Maré | — | — | 7 → 12 |

  O Jato de Maré continua no 5 na linha do Tidebud.

- **RF-03:** Os efeitos da luta (`client/assets/effects/skills/<slug>.png`) saem do kit "Effect and FX Pixel All Free", na linha do Fogo e na da Água, pelas entradas novas no `EFFECTS` do `cut_effects.gd`.
- **RF-04:** Os prompts dos dois ícones entram nos quadros 3 e 4 do Lote 7 do `art-source/skills/prompts_tecnicas_faltantes.md`.

## Por que esses números

- Os mesmos da Cerca de Espinhos, para as três Técnicas de campo dos iniciais valerem o mesmo. O Chão em chamas machuca 6% como o Espinheiro; o Charco não machuca, mas deixa Encharcado (1,5 vez o dano de Volt e metade do de Fogo por 3 vezes), bom contra o Ruvo e junto de um aliado de Volt.
- **Nível 7:** os dois já nascem com 3 Técnicas, e no 5 uma delas ficaria de fora. O 7 do Ruvo estava vazio desde que a Faísca foi para o 9 ([fase 1](01-ruvo-fire-skills.md)); o Jato de Maré do Nilu sai do 7 para o 12, porque o Borrifo do 5 ([fase 2](02-nilu-water-skills.md)) já é o golpe de Água do começo.

## Fora do escopo

- O som das Técnicas novas.
- Os Ecobeasts que o jogador já tem: as Técnicas deles não mudam.

## Critérios de aceite

- [x] O catálogo traz as duas Técnicas, e as três linhas as aprendem nos níveis da RF-02.
- [x] Os e2e do servidor tocados passam (o catálogo, o pacote e o Domador); só mudaram dados, então nenhum teste de unidade foi tocado.
- [ ] O F1 mostra as duas Técnicas, com o efeito (os efeitos estão recortados; os ícones esperam o Lote 7 do dono).
- [ ] O dono confere no jogo.
