# 06. A área em volta

- **Status:** concluída, em 2026-12-17 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis), a [fase 4](04-guardian-complete.md) (o Provocado e o Grito de Guerra), a [fase 3](03-healer-complete.md) (a Pouchmend) e as áreas da [board-battle](../board-battle/)

## Contexto

Na fase 4, o dono pediu uma área nova, "em volta de quem usa", para o Grito de Guerra pegar os inimigos de todos os lados, e não só os da frente. A fase 6 do README juntava seis regras ("o resto"). Ao planejar, o dono concordou em dividi-la, e esta fase traz só a área em volta. O resto vira as fases 7 a 10 do [README](README.md#fases).

O que existe hoje e importa aqui:

- **As áreas** ficam em `area_shapes` (1 Um alvo, 2 Linha reta, 3 Triângulo) e no `areaOf` (`server/src/domain/board/areas.ts`). O jogo só desenha as formas que conhece: `CatalogSchema.AREA_SHAPES` e `BoardGeometry.area`.
- **Todas as áreas dependem de uma mira:** o jogador toca num hexágono. Só as Técnicas no próprio Ecobeast (alvo Si mesmo) saem sem mira, assim que são escolhidas.
- **O Triângulo e a Linha pegam só inimigos.** As Técnicas para o time (alvo Meu time) pegam um aliado ou quem usa (`allyArea`). Não há cura nem buff em área.
- **O laço do `useSkill`** já aplica a Técnica em cada atingido da área (`area.foes`). O desvio do Guardado vale só para golpes de um alvo, e o Empurrar e o Puxar também.
- **As Técnicas envolvidas:**
  - **Grito de Guerra** (154, Toxbloom): provoca os inimigos do Triângulo, alcance 2;
  - **Ovação** (127, Galafly): sobe em 2 o Ataque e o Ataque Especial de um aliado a até 3 hexágonos, ou de quem usa;
  - **Pouchmend** (32, evolui do Hopling no 28): já tem a Erva da Bolsa (cura 50% de um aliado), o Chá de Ervas e os Primeiros Socorros.

## Decisões

Do dono, em 2026-12-16:

| Decisão | Motivo |
| --- | --- |
| A fase 6 vira várias fases, e esta traz só a área em volta | As seis regras não dependem umas das outras, e juntas seriam difíceis de conferir no jogo |
| A área em volta **segue o alvo da Técnica**: no Inimigo, pega os inimigos em volta; no Meu time, os aliados em volta e quem usa | Abre a cura e o buff em área, que o README já pedia, com pouco a mais que só a versão de inimigos |
| O **Grito de Guerra** passa a ser em volta, com alcance 2 | O pedido da fase 4 |
| A **Ovação** passa a ser em volta, com alcance 2 | O nome já é de plateia, e hoje ela é igual ao Pó Animador, só mais forte |
| Uma Técnica nova na Pouchmend, uma **cura em área**, em volta com alcance 1 | A primeira cura em área do jogo. A Erva da Bolsa continua sendo a cura forte de um alvo |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| **O alcance é o raio:** pega os hexágonos de 1 até o alcance de distância de quem usa (alcance 1: os 6 vizinhos; alcance 2: até 18 hexágonos). Fica de 1 a 2 | O F1 já tem o campo, e um raio 3 cobriria quase todo o tabuleiro de hoje |
| **Não tem mira.** Ao escolher a Técnica, o jogo acende a área; tocar num hexágono aceso ou no próprio Ecobeast manda a Técnica, e tocar fora cancela | O jogador vê o que vai pegar antes. A área não muda com a mira, então ela não serve para nada |
| A área em volta é feita de onde quem usa está **depois de andar** | É assim com todas as Técnicas |
| No Inimigo, sem nenhum inimigo na área e sem marca no chão, a Técnica é recusada: "Não há inimigo em volta." | Como o Triângulo, que recusa sem inimigo |
| Com marca no chão, a marca vai em todos os hexágonos da área que estão no tabuleiro (no Meu time, também no de quem usa) | É a regra de hoje: a marca vai nos hexágonos da área |
| Ela não vai com o **Reviver** nem com o **Guardado** | O Reviver escolhe um caído, e o guarda-costas guarda um aliado por vez |
| O nome da Técnica nova é **Chá para Todos** (159), de Instinto, de Suporte, que cura 25% do HP; o PP, o cooldown e o nível no learnset | Um primeiro chute, editável no painel |
| O nome da área é **"Em volta"** (`around`) | Como o dono a chamou |

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| A regra antiga do F1 que pedia a área Um alvo numa Técnica para o time agora aceita também a Em volta, com a frase "Uma Técnica para o time atinge um aliado ou os de em volta: a área é Um alvo ou Em volta." (e "precisa da área single ou around" no `CatalogValidator`) | Sem isso, a Ovação e o Chá para Todos seriam recusados |
| O toque num hexágono aceso manda a Técnica com aquela mira, e o servidor a ignora | A tela já manda assim nas outras Técnicas, e a mira não muda nada na área em volta |
| Na IA, um Limpar estados em volta (que ainda não existe) é usado quando alguém da área tem um estado ruim | Para a regra servir a qualquer Técnica de suporte em volta, e não só à cura e ao buff |

## Requisitos

**O catálogo**

- **RF-01:** A forma de área nova em `area_shapes`: 4, `around`, "Em volta".
- **RF-02:** As Técnicas que mudam:

  | id | Técnica | Área | Alcance | Descrição nova |
  | --- | --- | --- | --- | --- |
  | 154 | Grito de Guerra | Em volta (4) | 2 | "Solta um grito que chama para a briga os inimigos a até 2 hexágonos, de todos os lados. Por 2 vezes, eles só atacam, e miram em quem gritou se alcançarem." |
  | 127 | Ovação | Em volta (4) | 2 | "Abre as asas, faz festa e chove confete em si mesma e nos aliados a até 2 hexágonos. Sobe muito o Ataque e o Ataque Especial de todos." |

  O resto delas (Elemento, precisão, PP, cooldown, efeitos) não muda.
- **RF-03:** A Técnica nova, de Instinto (13), de Suporte (3), com poder 0, precisão 0, prioridade 0, crítico 0, um golpe, sem contato, sem atravessar e sem marca:

  | id | slug | name | Alvo | Área | Alcance | PP | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | 159 | `cha_para_todos` | Chá para Todos | Meu time (4) | Em volta (4) | 1 | 5 | 4 |

  Descrição: "Serve uma rodada de chá quente para si e para os aliados ao lado, resmungando que ninguém agradece. Recupera um quarto do HP de cada um."

  O efeito 688: Curar (3), com 100% de chance e `percent` 25.
- **RF-04:** O learnset novo: a Pouchmend (32) aprende o Chá para Todos no nível 30 (método 1), depois da Evolução no 28 e antes dos Primeiros Socorros (32).

**A área**

- **RF-05:** Numa Técnica com a área Em volta, a área não depende da mira:
  - no alvo Inimigo: os hexágonos do tabuleiro a 1 até o alcance de distância de quem usa, e os atingidos são os inimigos de pé neles;
  - no alvo Meu time: os mesmos hexágonos e o de quem usa, e os atingidos são quem usa e os aliados de pé neles.

  A mira mandada pelo jogo, se vier, é ignorada.
- **RF-06:** No alvo Inimigo, sem nenhum inimigo na área e sem marca no chão, a Técnica é recusada com "Não há inimigo em volta.".
- **RF-07:** Cada atingido recebe a Técnica inteira, na ordem do tabuleiro, pelo laço de hoje do `useSkill`: a precisão contra cada um, o dano, os estados e os atributos. O Provocar provoca cada inimigo da área com quem usou de provocador. Na Ovação, cada um da área sobe o Ataque e o Ataque Especial.
- **RF-08:** O Provocado que usa uma Técnica de dano em volta segue a regra da fase 4: ela é aceita se a área pega o provocador ou se nenhuma mira dessa Técnica pegaria ele.

**A IA**

- **RF-09:** A IA escolhe uma Técnica em volta:
  - no Inimigo, quando a área de onde ela age pega pelo menos um inimigo (no Provocar, um que não está Provocado), com o peso de hoje do primeiro deles;
  - no Meu time, com cura, quando alguém da área tem a fração de HP de hoje para curar (`HEAL_BELOW`); sem cura, quando a área pega pelo menos um aliado além dela.

**O F1**

- **RF-10:** O `skill-draft` e o `CatalogValidator` aceitam a área Em volta só:
  - com o alvo Inimigo ou Meu time e o alcance de 1 a 2: "A área Em volta só vai numa Técnica com o alvo Inimigo ou Meu time e o alcance de 1 a 2.";
  - sem o Reviver nem o Guardado: "A área Em volta não vai com o Reviver nem com o estado Guardado.".

**A tela da luta**

- **RF-11:** Ao escolher uma Técnica em volta, o jogo acende a área (de onde o Ecobeast está agora) com a cor da área de hoje (`UiPalette.BOARD_AREA`) e o hexágono de quem usa com a do alvo (`UiPalette.BOARD_TARGET`). Tocar num hexágono aceso manda a Técnica, sem mira; tocar fora cancela, como nas outras.
- **RF-12:** O `BoardGeometry` ganha a conta da área em volta, igual à do servidor, e o `CatalogSchema.AREA_SHAPES` ganha o `around`.

## Fora do escopo

- O Escudo, o Adiantar a vez, o Obstáculo, o Contra-ataque e o Avanço: as fases 7 a 10 do [README](README.md#fases).
- Uma área em volta que pega aliados e inimigos juntos.
- Mudar outras Técnicas para em volta.
- O ícone, o efeito visual e o som do Chá para Todos, como nas fases 3 a 5.

## Desenho técnico

**Servidor**

- A migração `20270427000000_around_area`, com SQL à mão e `migrate deploy`, depois de conferir os maiores ids no banco e o nome da última migração: a forma 4, o `UPDATE` das Técnicas 127 e 154, a Técnica 159, o efeito 688 e o learnset, com o `setval` das sequências.
- `server/src/domain/battle/types.ts`: o `around` no `AreaShape`.
- `server/src/domain/board/areas.ts`: o `aroundArea` (RF-05 e RF-06), chamado no começo do `areaOf`, antes de conferir a mira.
- `server/src/domain/board/board-engine.ts`: a Técnica em volta sem mira passa nas recusas e no `useSkill`.
- `server/src/domain/board/board-ai.ts`: o RF-09.
- `server/src/domain/skills/skill-draft.ts`: o RF-10.
- `.specs/board-battle/architecture.md`: a forma nova na lista das áreas.

**Jogo**

- `client/core/data/catalog_schema.gd` e `catalog_validator.gd`: o `around` e o RF-10.
- `client/domain/rules/board_geometry.gd`: a área em volta.
- `client/screens/board_battle/board_battle_screen.gd`: o RF-11.
- `client/SYSTEMS.md`: a área em volta em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com o Grito de Guerra, a Ovação e o Chá para Todos.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/around.spec.ts`):
  - no Inimigo, alcance 1 pega os inimigos vizinhos e não os de 2; alcance 2 pega os dois; aliados não são pegos;
  - no Meu time, pega quem usa e os aliados da área, e não os inimigos;
  - a mira mandada é ignorada, e sem mira a Técnica sai;
  - sem inimigo na área e sem marca, é recusada com "Não há inimigo em volta.";
  - com marca, a marca vai em todos os hexágonos da área;
  - a área é feita de onde quem usa chegou depois de andar;
  - o Grito de Guerra em volta provoca os inimigos dos dois lados; a Ovação sobe o Ataque e o Ataque Especial de quem usa e dos aliados da área; o Chá para Todos cura 25% de cada um.
- [x] Testes da IA (`board-ai.spec.ts`): ela usa a Técnica em volta no Inimigo só com inimigo na área, a cura em volta só com alguém ferido na área, e o buff em volta só com um aliado na área.
- [x] Testes do `skill-draft` para o RF-10.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as três Técnicas.
- [ ] No Testar técnica de 2×2, as três acendem a área ao serem escolhidas e saem com um toque nela.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-17: a migração `20270427000000_around_area` aplicada no banco; `npm run lint` e `npm run typecheck` limpos; 1767 testes de unidade passando (8 no `around.spec.ts`, 3 novos no `board-ai.spec.ts` e 3 no `skill-draft.spec.ts`). O jogo sem janela abre sem erro nem aviso novo, com o `CatalogValidator` aceitando as três Técnicas, e uma cena temporária conferiu a área do `BoardGeometry.around` delas (11 hexágonos com alcance 2 e 6 com alcance 1, do meio do tabuleiro) e a tela compilando. Os e2e: 947 de 953 passam; as falhas são as 5 de antes desta fase (o `seed.e2e` dos learnsets do Nilu, a peça 238 das ilhas, as 131 tabelas do `database.e2e`, a transação de 5 s do fim da luta com a equipe cheia e as Arenas), mais uma contagem do `bundle.e2e` feita enquanto outro teste mexia no catálogo, que passa sozinho (140 de 140). O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids e a última migração no banco, e escrever a migração.
- [x] A área em volta no `areas.ts` e no motor, com os testes.
- [x] A IA, com os testes.
- [x] O `skill-draft`, o `CatalogValidator` e o schema do jogo.
- [x] A tela: a área acesa e o toque que manda.
- [x] A verificação.
- [ ] O dono conferir no jogo.
