# 03. A Cerca de Espinhos e o ritmo do Seedlet

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [02-nilu-water-skills](02-nilu-water-skills.md)

## Contexto

A linha do Seedlet (Seedlet, Grovequill e Arbornix, que evoluem nos níveis 16 e 36) é Atacante Veloz físico, com Suporte Curandeiro de secundário ([creature-roles](../creature-roles/README.md)). Depois das fases 1 e 2, ela virou o inicial mais forte do começo:

- A Folha Navalha (Especial 60, crítico alto) no nível 7 e a Garra de Espinho (Física 70, crítico alto) no 13, quando o Ruvo e o Nilu só chegam a 65 no 19.
- O Grovequill ganhava a Rasante (Física 80, alcance 3) ao evoluir, no 16, contra os 60 do Ruvak e do Nilgar; e a Rasante "bate com as asas abertas", mas o Grovequill é a ave-dinossauro sem asas ([seedlet-line](../seedlet-line/README.md)).
- Cinco Técnicas de cura ou de dreno para um Atacante: Seiva Vital, Brotar, Banho de Sol, Semear Jardim e Cometa de Pólen, esta com poder 40 no nível 44.
- O golpe final, a Explosão Florida, é Especial, e o Arbornix bate com o Ataque.

O dono pediu para o Chicote de Raiz continuar como está, o Espinho Venenoso ir para o nível 11 e uma Técnica nova no nível 5 que só põe o Espinheiro num hexágono perto, a até 2 de distância. Nenhuma Técnica do catálogo fazia isso: o Espinheiro só sobrava da Semente Saltitante e da Asa Semeadora. Ele aprovou junto o resto da proposta de Claude.

## Escopo

- A migração `20270410000000_seedlet_thorn_skills`, com linhas novas em `skills` e `species_skills`, as linhas que mudam de nível e as que saem.
- Os efeitos das duas Técnicas novas na luta, recortados do kit pelo `cut_effects.gd`.
- O prompt dos ícones, para o dono gerar.

## Requisitos

- **RF-01:** Duas Técnicas de Flora (3), contra Inimigo (1), com prioridade 0 e um golpe:

  | id | slug | name | Categoria | Poder | Precisão | Crítico | Alcance | Área | PP | Cooldown | Contato | Marca |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 146 | `cerca_de_espinhos` | Cerca de Espinhos | Suporte (3) | 0 | 0 | 0 | 2 | 1 (um alvo) | 20 | 3 | não | Espinheiro (4), 6 vezes |
  | 147 | `mergulho_da_fenix` | Mergulho da Fênix | Física (1) | 100 | 95 | 1 | 3 | 2 (linha reta) | 10 | 3 | sim | — |

  Descrições:
  - **Cerca de Espinhos:** "Faz brotar uma moita de espinhos num hexágono a até 2 de distância. Quem para no espinheiro se machuca."
  - **Mergulho da Fênix:** "Mergulha em linha reta, envolto em folhas douradas, até o primeiro da fileira, a até 3 hexágonos. Acerta um ponto fraco com mais facilidade."

  A Cerca de Espinhos é de um alvo com marca no chão, então mira qualquer hexágono no alcance, vazio ou com inimigo, sem regra nova (o `singleArea` do servidor e o `BoardGeometry.targets` do jogo já aceitam).

- **RF-02:** Os learnsets do Seedlet (7), do Grovequill (8) e do Arbornix (9). Método 1 é por nível; método 2, ao evoluir:

  | Técnica | Seedlet | Grovequill | Arbornix |
  | --- | --- | --- | --- |
  | Cerca de Espinhos | 5 (nova) | 5 (nova) | 5 (nova) |
  | Folha Navalha | 7 → 13 | 7 → 13 | 7 → 13 |
  | Espinho Venenoso | 4 → 11 | 4 → 11 | 4 → 11 |
  | Garra de Espinho | 13 → 18 | 13 → 18, e ao evoluir (nova) | 13 → 18 |
  | Rasante | — | sai do "ao evoluir" | fica no 1 |
  | Banho de Sol | sai (era 25) | sai | sai |
  | Cometa de Pólen | — | sai (era 44) | sai |
  | Explosão Florida | — | fica no 55 | sai (era 55) |
  | Mergulho da Fênix | — | — | 55 (nova) |

  O Chicote de Raiz (1), o Olhar Manhoso (1) e as outras Técnicas da linha não mudam.

- **RF-03:** Os efeitos da luta (`client/assets/effects/skills/<slug>.png`) saem do kit "Effect and FX Pixel All Free" na linha da Flora, pelas entradas novas no `EFFECTS` do `cut_effects.gd`.
- **RF-04:** O prompt dos dois ícones vai para o `art-source/skills/prompts_tecnicas_faltantes.md`, como o Lote 7.

## Por que esses números

- **Cerca de Espinhos:** o começo do Seedlet passa a ser de controle do caminho, e não de dano. Com 3 vezes de espera, ele não cobre o tabuleiro de espinhos; com 6 vezes de duração, a moita fica como a Poça Tóxica e as outras marcas de Técnicas de Suporte.
- **O ritmo:** a Folha Navalha no 13 e a Garra de Espinho no 18 deixam o Seedlet com os golpes fortes perto dos níveis do Ruvo e do Nilu (65 no 19). O Grovequill ganha a Garra de Espinho ao evoluir, um golpe de garra que combina com um corpo sem asas, com 70 contra os 80 da Rasante.
- **A cura:** ficam o Brotar e o Semear Jardim, que cuidam dos aliados (o Curandeiro secundário), e a Seiva Vital, que é dano.
- **Mergulho da Fênix:** o golpe final físico do Arbornix, a fênix de folhas, com o crítico alto do Veloz, sem repetir o golpe de 120 que devolve dano do Ruvo e do Nilu.

## Fora do escopo

- O som das Técnicas novas.
- O tutorial: a luta gravada do Seedlet usa o Espinho Venenoso e o Olhar Manhoso (`server/scripts/record-tutorial.ts`). Ela é só exibição e continua igual, mesmo com o Seedlet novo nascendo sem o Espinho Venenoso.
- Os Ecobeasts que o jogador já tem: as Técnicas deles não mudam.

## Critérios de aceite

- [x] O catálogo traz as duas Técnicas, e o Seedlet, o Grovequill e o Arbornix as aprendem nos níveis da RF-02.
- [x] Um Seedlet novo (nível 5) nasce com o Chicote de Raiz, o Olhar Manhoso e a Cerca de Espinhos.
- [x] A Cerca de Espinhos põe o Espinheiro num hexágono vazio a até 2 de distância (teste de unidade no motor).
- [x] Os testes de unidade e os e2e do servidor tocados passam (o catálogo, o pacote, o Domador e o editor de Técnicas), menos a falha da Colina no `map-generator.spec.ts`, que não tem a ver com o catálogo.
- [ ] O F1 mostra as duas Técnicas, com o efeito (os efeitos estão recortados; os ícones esperam o Lote 7 do dono).
- [ ] O dono confere no jogo.
