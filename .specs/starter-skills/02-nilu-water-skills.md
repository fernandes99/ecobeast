# 02. As Técnicas físicas de Água do Nilu

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [01-ruvo-fire-skills](01-ruvo-fire-skills.md)

## Contexto

A linha do Nilu (Nilu, Nilgar e Nilgorr) é Lutador Brigão físico ([creature-roles](../creature-roles/README.md)): fica no corpo a corpo, drena o HP, se cura ou sobe a defesa. No resumo de 2026-12-12, as Técnicas não combinavam com isso:

- Ele nascia no nível 5 com só 2 Técnicas (Beliscão e Couraça) e não tinha golpe de Água até o 7.
- Bate com o Ataque (96 contra 72 de Ataque Especial no Nilgorr), mas os golpes fortes de Água eram Especiais: a Torrente (90) e o Maremoto (120), que são da linha do Tidebud, especial.
- Nenhuma Técnica drenava HP, a marca do Brigão.
- A Poça Tóxica do Nilgorr, de Toxina, destoava da linha de Água e Metal.

Claude propôs Técnicas físicas de Água no lugar e um golpe de dreno. O dono aprovou e pediu também um golpe simples de Água no nível 5, o nível em que o inicial nasce; ele escolheu o Borrifo, a versão de Água da Fagulha do Ruvo.

## Escopo

- A migração `20270409000000_nilu_water_skills`, com linhas novas em `skills`, `skill_effects` e `species_skills` e as linhas que saem de `species_skills`.
- Os efeitos das cinco Técnicas na luta, recortados do kit pelo `cut_effects.gd`.
- O prompt dos ícones, para o dono gerar.

## Requisitos

- **RF-01:** Cinco Técnicas de Água (2), contra Inimigo (1), com prioridade 0, um golpe e sem marca no chão:

  | id | slug | name | Categoria | Poder | Precisão | Alcance | Área | PP | Cooldown | Contato |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 141 | `borrifo` | Borrifo | Especial (2) | 25 | 100 | 2 | 2 (linha reta) | 30 | 0 | não |
  | 142 | `estalo_d_agua` | Estalo d'Água | Física (1) | 35 | 100 | 1 | 1 | 30 | 0 | sim |
  | 143 | `mare_vazante` | Maré Vazante | Física (1) | 60 | 100 | 1 | 1 | 15 | 1 | sim |
  | 144 | `ressaca` | Ressaca | Física (1) | 90 | 100 | 1 | 1 | 15 | 2 | sim |
  | 145 | `quebra_mar` | Quebra-Mar | Física (1) | 120 | 85 | 1 | 1 | 5 | 3 | sim |

  Descrições:
  - **Borrifo:** "Borrifa água no primeiro da linha, a até 2 hexágonos."
  - **Estalo d'Água:** "Estala a pinça com tanta força que solta um jato curto de água no alvo colado."
  - **Maré Vazante:** "Agarra o alvo e puxa a força dele como a maré que vaza. Recupera metade do dano causado."
  - **Ressaca:** "Avança como a ressaca do mar e derruba o alvo com a força da água."
  - **Quebra-Mar:** "Se joga contra o alvo como uma onda gigante quebrando nas pedras, mas recebe 33% do dano causado."

- **RF-02:** Os efeitos 677 e 678 em `skill_effects`: o Drenar (4) da Maré Vazante, com 50%, como a Seiva Vital, e o Contragolpe (5) do Quebra-Mar, com 33%, como o Maremoto; os dois com chance 100.
- **RF-03:** Os learnsets do Nilu (4), do Nilgar (5) e do Nilgorr (6), por nível (método 1):

  | Técnica | Nilu | Nilgar | Nilgorr |
  | --- | --- | --- | --- |
  | Borrifo | 5 (nova) | 5 (nova) | 5 (nova) |
  | Estalo d'Água | 9 (nova) | 9 (nova) | 9 (nova) |
  | Maré Vazante | 27 (nova) | 27 (nova) | 27 (nova) |
  | Ressaca | 31 (no lugar da Torrente) | 34 (no lugar da Torrente) | 34 (no lugar da Torrente) |
  | Quebra-Mar | — | 55 (no lugar do Maremoto) | 55 (no lugar do Maremoto) |
  | Poça Tóxica | — | — | sai (era 38) |

  A Torrente e o Maremoto continuam na linha do Tidebud.

- **RF-04:** Os efeitos da luta (`client/assets/effects/skills/<slug>.png`) saem do kit "Effect and FX Pixel All Free" na linha da Água, pelas entradas novas no `EFFECTS` do `cut_effects.gd`; o Borrifo também voa, pelo `PROJECTILES`.
- **RF-05:** O prompt dos cinco ícones vai para o `art-source/skills/prompts_tecnicas_faltantes.md`, como o Lote 6.

## Por que esses números

- **Borrifo:** os mesmos números da Fagulha (25, alcance 2), para os iniciais começarem parecidos; sem o Encharcado, que fica com o Esguicho (16).
- **Estalo d'Água:** o primeiro golpe físico de Água, no nível 9, o da Faísca do Ruvo; um pouco abaixo do Arranhão com o bônus do Elemento e bem abaixo da Lâmina d'Água (65, no 19).
- **Maré Vazante:** a Seiva Vital física, a marca do Brigão.
- **Ressaca e Quebra-Mar:** os números da Torrente e do Maremoto, passados para o Ataque, que é o atributo alto da linha.

## Fora do escopo

- O som das Técnicas novas.
- O tutorial: a luta do Nilu usa o Beliscão e a Couraça (`server/scripts/record-tutorial.ts`).
- Os Ecobeasts que o jogador já tem: as Técnicas deles não mudam.

## Critérios de aceite

- [x] O catálogo traz as cinco Técnicas, e o Nilu, o Nilgar e o Nilgorr as aprendem nos níveis da RF-03, sem a Torrente, o Maremoto e a Poça Tóxica.
- [x] Um Nilu novo (nível 5) nasce com o Beliscão, a Couraça e o Borrifo.
- [x] Os testes de unidade e os e2e do servidor tocados passam (o catálogo, o pacote, o Domador e o editor de Técnicas), menos a falha da Colina no `map-generator.spec.ts`, que não tem a ver com o catálogo.
- [ ] O F1 mostra as cinco Técnicas, com o efeito (os efeitos estão recortados; os ícones esperam o Lote 6 do dono).
- [ ] O dono confere no jogo.
