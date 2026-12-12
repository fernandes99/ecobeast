# 01. As Técnicas de Fogo do começo do Ruvo

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** —

## Contexto

O Ruvo nasce no nível 5 com o Arranhão e o Rugido Feroz e aprende a Faísca Rápida no 7. A Faísca acerta o primeiro inimigo da linha a até 3 hexágonos, com poder 40, sem espera e com o bônus do Elemento, e ninguém do começo do jogo tem nada parecido. O dono pediu para ela ir para o nível 9 e para o Ruvo nascer com uma Técnica de Fogo mais fraca, a Fagulha. Pediu também o Bafo Quente, no nível que fizer mais sentido.

A linha do Snelt (Snelt, Smeltrudge e Magmollusk) aprendia a Faísca Rápida no nível 1, e o dono pediu a mesma mudança nela.

## Escopo

- A migração `20270408000000_fire_starter_skills`, com linhas novas em `skills`, `skill_effects` e `species_skills` e a Faísca Rápida mudada de nível.
- Os efeitos das duas Técnicas na luta, recortados do kit pelo `cut_effects.gd`.
- O prompt dos ícones, para o dono gerar.

## Requisitos

- **RF-01:** Duas Técnicas de Fogo (1), Especiais (2), contra Inimigo (1), com precisão 100, prioridade 0, um golpe, sem contato e sem marca no chão:

  | id | slug | name | Poder | Alcance | Área | PP | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | 139 | `fagulha` | Fagulha | 25 | 2 | 2 (linha reta) | 30 | 0 |
  | 140 | `bafo_quente` | Bafo Quente | 30 | 1 | 3 (triângulo) | 20 | 1 |

  Descrições:
  - **Fagulha:** "Solta uma fagulha no primeiro da linha, a até 2 hexágonos, com 10% de chance de deixá-lo Queimado."
  - **Bafo Quente:** "Sopra um bafo quente à frente, num triângulo de 3 hexágonos colado em quem usa."

- **RF-02:** O efeito 676 em `skill_effects`: o Queimado (1) da Fagulha, com 10% de chance, como o da Faísca Rápida.
- **RF-03:** Os learnsets (método 1, por nível):

  | Técnica | Ruvo, Ruvak e Ruvaroth | Snelt, Smeltrudge e Magmollusk |
  | --- | --- | --- |
  | Fagulha | 1 (nova) | 1 (nova) |
  | Faísca Rápida | 7 → 9 | 1 → 9 |
  | Bafo Quente | 16 (nova) | 16 (nova) |

- **RF-04:** Os efeitos da luta (`client/assets/effects/skills/<slug>.png`) saem do kit "Effect and FX Pixel All Free" na linha do Fogo, pelas entradas novas no `EFFECTS` do `cut_effects.gd`; a Fagulha também voa, pelo `PROJECTILES`.
- **RF-05:** O prompt dos dois ícones vai para o `art-source/skills/prompts_tecnicas_faltantes.md`, no padrão dos outros lotes.

## Por que esses números

- **Fagulha:** a versão menor da Faísca. Poder 25 contra 40, alcance 2 contra 3, com o mesmo Queimado de 10%. Com o bônus do Elemento, ela bate menos que o Arranhão perto e ainda deixa o Ruvo atirar de um pouco longe.
- **Bafo Quente:** o único golpe de área do Ruvo antes da Chama Espiral, mas colado: pega até 3 inimigos no triângulo da frente, com poder 30 e uma vez de espera. No nível 16 ele preenche o buraco entre a Fumaça Densa (13) e a Presa Ígnea (19), e chega junto com a evolução do Ruvo e do Snelt, os dois no nível 16. No Snelt, ele fica entre a Têmpera (12) e o Jato de Escória (20).

## Fora do escopo

- O som das Técnicas novas.
- Regravar o tutorial: a luta do Ruvo usa o Arranhão e o Rugido Feroz (`server/scripts/record-tutorial.ts`).
- Os Ecobeasts que o jogador já tem: as Técnicas deles não mudam.

## Critérios de aceite

- [x] O catálogo (`GET /v1/catalog`) traz a Fagulha e o Bafo Quente, e o Ruvo e o Snelt os aprendem nos níveis da RF-03.
- [x] Um Ruvo novo (nível 5) nasce com o Arranhão, o Rugido Feroz e a Fagulha.
- [x] Os testes de unidade e os e2e do servidor tocados passam (o catálogo, o pacote, o Domador e o editor de Técnicas), menos a falha da Colina no `map-generator.spec.ts`, que não tem a ver com o catálogo.
- [ ] O F1 mostra as duas Técnicas, com o efeito (os efeitos estão recortados; os ícones esperam o Lote 5 do dono).
- [ ] O dono confere no jogo.
