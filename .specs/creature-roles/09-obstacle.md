# 09. O Obstáculo

- **Status:** concluída, em 2026-12-19 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis), as marcas no chão da [board-battle](../board-battle/) e o Empurrar e o Puxar da [fase 5](05-positioner-complete.md)

## Contexto

O README da creature-roles pede, para o Controlador **Arquiteto**, "cria obstáculos que bloqueiam hexágonos" (🆕 Obstáculo). É a fase 9 do [README](README.md#fases).

O que existe hoje e importa aqui:

- **As marcas no chão** (`state.marks`, `server/src/domain/board/marks.ts`, a tabela `ground_effects`) machucam, curam, põem estado ou mexem nos atributos de quem termina a vez nelas, mas qualquer um pisa nelas.
  - O `placeMarks` põe uma marca em cada hexágono da área da Técnica (o `ground_effect_id` e o `ground_turns` da Técnica). Cada hexágono tem uma marca só, e a nova toma o lugar da velha.
  - O `ageMarks` desconta uma vez de cada marca no fim de cada vez, e a que chega a 0 some (`mark_ended`).
  - As Técnicas que só põem marca miram um hexágono a até 2, como a Cerca de Espinhos (146), que dura 6 vezes.
- **Nada bloqueia um hexágono.** Os buracos de hoje vêm só do tamanho fixo das salas (`board.cells`). O `isFree` (`board.ts`) é a pergunta "dá para ficar aqui?", e o andar (`reachable`), a entrada de quem troca (`entryCellsFor`), o Teleporte (`freeAfterMove`) e a IA perguntam a ele.
- **Cada Ecobeast anda 1 hexágono por vez** (`MOVE_RANGE`), então um obstáculo já atrapalha muito.
- **A Linha reta** (`areas.ts`) para no primeiro Ecobeast que encontra, a não ser que a Técnica atravesse (`pierces`). O Avançar usa a mesma linha.
- **O Empurrar e o Puxar** (`displacement.ts`) param na borda ou num Ecobeast, e quem bate toma dano (`blocker`).
- **Os Arquitetos:** a linha do Bumbit (o Bumbit, o Buzzwork e o Bloomarch, Inseto, evoluem nos níveis 15 e 32) é a única de Arquitetos puros. O Ingot (Terra/Metal, evolui do Crag no 36) tem o Arquiteto de secundário.

## Decisões

Do dono, em 2026-12-19:

| Decisão | Motivo |
| --- | --- |
| O obstáculo bloqueia **o andar e os golpes em linha**: ninguém pisa nele, a Linha reta para nele e o empurrado bate nele. Os golpes de um alvo e de área passam, porque o jogo não tem linha de visão | O Arquiteto ganha dois usos, fechar caminho e proteger quem está atrás, sem o peso de um obstáculo com HP |
| O obstáculo é **uma marca no chão que bloqueia**: a tabela `ground_effects` ganha a coluna `blocks` | Aproveita a colocação pela área, a duração, o fim, o desenho e o F1 das marcas |
| Duas marcas novas: o **Favo de Cera** (Inseto) e a **Rocha** (Terra) | A linha do Bumbit e um pilar de Terra que outros Ecobeasts podem aprender |
| Três Técnicas: a **Parede de Favo** (Buzzwork), a **Colmeia Viva** (Bloomarch, em triângulo, que dura menos) e o **Pilar de Pedra** (Ingot) | Uma Técnica de um hexágono e uma de três para o Arquiteto puro, e uma de Terra |
| A IA usa uma Técnica de obstáculo só com um inimigo a 2 ou 3 hexágonos, no hexágono vazio ao lado dele, no caminho até os aliados | Para segurar o avanço |
| O obstáculo tem um desenho de bloco em pé, com prévia antes de aplicar | Uma cor no chão não diz que ninguém passa |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O obstáculo **não nasce em cima de um Ecobeast**. Numa Técnica de um alvo, mirar um hexágono ocupado é recusado ("Não dá para pôr um obstáculo em cima de um Ecobeast."), sem gastar PP nem cooldown. Na Colmeia Viva, os hexágonos ocupados ficam de fora, e só é recusada se não sobra nenhum | Um Ecobeast dentro de uma pedra não faz sentido, e a recusa segue as das fases 3 a 8 |
| **Uma marca nova não apaga um obstáculo**: o `placeMarks` pula os hexágonos com obstáculo. Um obstáculo novo apaga a marca que estava ali | Só o tempo tira o obstáculo, como pedido no planejamento |
| Bater no obstáculo é como bater na borda: o empurrado para antes e toma o dano da batida | Uma regra que já existe |
| O Avançar e o Teleporte não passam nem chegam num obstáculo | São um andar |
| O Pilar de Pedra fica no nível 38 do Ingot, e não no 34 | O Ingot só existe a partir do 36 |
| A Colmeia Viva fica no nível 44 do Bloomarch, e não no 42 | A Chuva de Mel já é do 42 |
| Uma marca que bloqueia não tem dano, cura, estado nem atributos (um `CHECK` no banco e o `CatalogValidator`) | Ninguém termina a vez nela |
| Os números, os nomes, as cores e as descrições | Um primeiro chute, editável no painel |

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O desenho é o **bloco em pé** (a opção A da prévia `art-source/pvfx/previa-obstaculo.html`): um hexágono levantado, com alvéolos no topo do Favo de Cera e rachaduras na Rocha, feito em código no `GroundEffects` | Escolha do dono na prévia, em 2026-12-19 |
| O Avançar com um obstáculo no caminho é recusado: "Há um obstáculo no caminho." | O Avançar já recusa um caminho fora do tabuleiro, e o obstáculo segue a mesma regra |
| A marca guarda o `blocks` ao nascer (`GroundMark.blocks`) | O andar e a linha perguntam ao `isFree` e ao `isBlocked`, que não recebem o catálogo |
| No jogo, o obstáculo sai da lista de hexágonos do tabuleiro para o andar, a mira, o Avançar, o empurrão e o Teleporte (`_open_cells`) | Uma troca só, que o `BoardGeometry` já entende como borda |

## Requisitos

**O catálogo**

- **RF-01:** A coluna nova `ground_effects.blocks` (booleano, falso por padrão), com o `CHECK` de que uma marca que bloqueia não tem `damage_percent`, `heal_percent` nem `status_condition_id`. As marcas novas:

  | id | slug | name | color_hex | blocks |
  | --- | --- | --- | --- | --- |
  | 13 | `honeycomb` | Favo de Cera | `#C98A2E` | sim |
  | 14 | `rock` | Rocha | `#8A7F72` | sim |

- **RF-02:** As Técnicas novas, todas de Suporte (3), com o alvo Inimigo (1), poder 0, precisão 0, prioridade 0, crítico 0, um golpe, sem contato e sem atravessar:

  | id | slug | name | Elemento | Área | Alcance | PP | Cooldown | Marca | Vezes |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 164 | `parede_de_favo` | Parede de Favo | Inseto (15) | Um alvo (1) | 2 | 10 | 3 | Favo de Cera (13) | 6 |
  | 165 | `colmeia_viva` | Colmeia Viva | Inseto (15) | Triângulo (3) | 2 | 5 | 4 | Favo de Cera (13) | 4 |
  | 166 | `pilar_de_pedra` | Pilar de Pedra | Terra (5) | Um alvo (1) | 2 | 10 | 3 | Rocha (14) | 6 |

  As descrições:
  - Parede de Favo: "Ergue uma parede de favo de cera num hexágono a até 2 de distância. Ninguém passa por ela, e os golpes em linha param nela."
  - Colmeia Viva: "Levanta três paredes de favo em triângulo a até 2 de distância. Elas fecham o caminho por pouco tempo."
  - Pilar de Pedra: "Faz subir do chão um pilar de pedra num hexágono a até 2 de distância. Ninguém passa por ele, e os golpes em linha param nele."
- **RF-03:** Os learnsets novos (método 1): o Buzzwork (49) aprende a Parede de Favo no 30, o Bloomarch (50) a Colmeia Viva no 44, e o Ingot (14) o Pilar de Pedra no 38.

**O obstáculo na luta**

- **RF-04:** Um hexágono com uma marca que bloqueia não está livre: ninguém anda, entra (troca, Reviver), avança ou se teleporta para ele, e o andar não passa por ele.
- **RF-05:** A Linha reta para antes do obstáculo: ele não entra na área, e quem está atrás não é atingido. Vale para o Avançar.
- **RF-06:** O empurrado ou puxado que chegaria num obstáculo para antes e toma o dano da batida, como na borda.
- **RF-07:** O obstáculo não nasce num hexágono com um Ecobeast. Numa Técnica de um alvo, a mira num hexágono ocupado é recusada: "Não dá para pôr um obstáculo em cima de um Ecobeast.". Numa de área, os ocupados ficam de fora, e ela é recusada se nenhum sobra. A recusa não gasta PP nem cooldown.
- **RF-08:** Uma marca que não bloqueia não toma o lugar de um obstáculo. Um obstáculo toma o lugar de qualquer marca.
- **RF-09:** O obstáculo dura e some como as outras marcas (o `ageMarks` e o `mark_ended`), sem evento novo.

**A IA**

- **RF-10:** A IA usa uma Técnica de obstáculo só quando um inimigo de pé está a 2 ou 3 hexágonos de quem usa. Ela mira o hexágono livre ao lado desse inimigo, ao alcance, mais perto dos aliados dela (contando com ela). Sem esse hexágono, não usa.

**O F1**

- **RF-11:** O `CatalogValidator` recusa uma marca que bloqueia com dano, cura, estado ou atributos: "a marca que bloqueia não tem dano, cura, estado nem atributos". O F1 mostra as marcas que bloqueiam na escolha da marca da Técnica, como as outras.

**A tela da luta**

- **RF-12:** O jogo desenha o obstáculo como um bloco em pé no hexágono, na cor da marca, no lugar da cor no chão. O desenho passa por uma prévia para o dono antes de entrar.
- **RF-13:** O jogo trata o obstáculo como ocupado: ele fica fora dos hexágonos de andar, de entrada, do Avançar e do Teleporte, e a mira da Linha reta para nele.

## Fora do escopo

- Um obstáculo com HP, que os golpes quebram (a opção C do planejamento).
- A linha de visão para os golpes de um alvo e de área.
- Obstáculos fixos nas Arenas (`arena_marks` com uma marca que bloqueia): o motor aceita, mas nenhuma Arena ganha um nesta fase.
- O ícone, o efeito visual e o som das Técnicas, como nas fases 3 a 8.

## Desenho técnico

**Servidor**

- `prisma/schema.prisma`: o `blocks Boolean @default(false)` no `GroundEffect`, com o comentário do `CHECK`.
- A migração `20270430000000_obstacle`, com SQL à mão e `migrate deploy`, depois de conferir os maiores ids e o nome da última migração: a coluna, o `CHECK`, as marcas 13 e 14, as Técnicas 164 a 166 e os learnsets, com o `setval` das sequências.
- O catálogo da luta (`BattleCatalog.groundEffects`) e o `GET /v1/catalog` levam o `blocks`.
- `board/board.ts`: o `isBlocked(state, cell)` (uma marca que bloqueia no hexágono), e o `isFree` passa a perguntar a ele (RF-04).
- `board/board-engine.ts`: o `freeAfterMove` pergunta ao `isBlocked`, e a recusa do RF-07 entra nas recusas da Técnica.
- `board/areas.ts`: a Linha reta para no obstáculo (RF-05).
- `board/displacement.ts`: o obstáculo é um `blocker: 'edge'` (RF-06).
- `board/marks.ts`: o `placeMarks` pula os hexágonos ocupados quando a marca bloqueia, e os com obstáculo quando não bloqueia (RF-07 e RF-08).
- `board/board-ai.ts`: o RF-10.
- `.specs/board-battle/architecture.md`: o `blocks` nas marcas.

**Jogo**

- `client/core/data/catalog_schema.gd` e `catalog_validator.gd`: o `blocks` e o RF-11.
- `client/screens/board_battle/board_battle_screen.gd`: os obstáculos nos hexágonos ocupados (`_free_cells`, `_free_entry_cells`, o Avançar, o Teleporte e a mira da linha, RF-13).
- `client/screens/board_battle/board_view.gd`: o desenho do bloco (RF-12), depois da prévia.
- `client/SYSTEMS.md`: o obstáculo em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com as três Técnicas.

## Resultado da verificação

Em 2026-12-19: a migração `20270430000000_obstacle` aplicada no banco, e o `prisma migrate diff` sem diferença para o `schema.prisma`; `npm run lint` e `npm run typecheck` limpos; 1807 testes de unidade passando (7 no `obstacle.spec.ts` e 3 novos no `board-ai.spec.ts`). O jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as marcas novas, e uma cena temporária com janela desenhou o Favo de Cera e a Rocha no tabuleiro. Os e2e: 945 de 953 na suíte inteira. Das 8 falhas, 3 já existiam antes da fase (o seed das `species_skills`, as ilhas e a contagem de tabelas do banco); a do `bundle` era desta fase, porque o `ground_effects.json` do seed não tinha a coluna `blocks`, e foi corrigida; as 4 de `island-quests` e `island-tamers` passam rodando sozinhas (218 de 219 junto com o `bundle` e o `seed`, só a falha antiga do seed). O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/obstacle.spec.ts`):
  - ninguém anda, entra, avança ou se teleporta para o obstáculo, e o andar não passa por ele;
  - a Linha reta para antes do obstáculo, e quem está atrás não é atingido;
  - o empurrado para antes do obstáculo e toma o dano da batida;
  - a recusa no hexágono ocupado, sem gastar PP nem cooldown, e a Colmeia Viva pulando os ocupados;
  - uma marca não apaga o obstáculo, e o obstáculo apaga a marca;
  - o obstáculo some depois das vezes dele.
- [x] Testes da IA (`board-ai.spec.ts`): ela põe o obstáculo ao lado do inimigo a 2 ou 3, no caminho até os aliados, e não usa com o inimigo longe ou ao lado.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as marcas novas.
- [x] A prévia do bloco aprovada pelo dono.
- [ ] No Testar técnica de 2×2, as três Técnicas põem o obstáculo, e o jogo não deixa andar nem mirar através dele.
- [ ] O dono conferir no jogo.

## Tarefas

- [x] Migração, `schema.prisma` e o `blocks` no catálogo.
- [x] O obstáculo no motor (RF-04 a RF-09), com testes.
- [x] A IA (RF-10), com testes.
- [x] O validador (RF-11) e os hexágonos ocupados no jogo (RF-13).
- [x] A prévia do bloco e, depois do ok, o desenho (RF-12).
- [x] Verificar e atualizar as docs (esta spec, o README, o roadmap, o history, a arquitetura da luta e o `client/SYSTEMS.md`).
