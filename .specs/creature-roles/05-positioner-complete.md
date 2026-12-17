# 05. O Posicionador completo

- **Status:** concluída em 2026-12-16 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis e a ordem das regras novas), a [fase 4](04-guardian-complete.md) (o desvio do Guardado), o Teleporte da [veilmoth-line/03](../veilmoth-line/03-teleport.md) e as marcas no chão da [field-effects](../field-effects/)

## Contexto

O Controlador Posicionador muda os inimigos de lugar. Hoje ele só tem o Teleporte do Gatemoth. O [README](README.md#3-controlador) marca como 🆕 o resto do subpapel: **empurrar ou puxar o inimigo, de preferência para dentro das marcas**. Esta fase cria os efeitos **Empurrar** e **Puxar** no motor da luta e dá as Técnicas novas a duas linhas que já existem.

O que existe hoje e importa aqui:

- **O Teleporte** (`teleport`, em `board-engine.ts`) leva o alvo para outro hexágono. O Protegido segura o alvo (`blocked`), e o item que deixa imóvel (`held.immovable`) também (`held_firm`).
- **As marcas** (`marks.ts`) agem no fim de cada vez em quem está em cima delas, dos dois lados (`applyMarks`). As que machucam tiram uma porcentagem do HP máximo (o Chão em chamas e o Espinheiro, 6%).
- **O tabuleiro** é a lista `state.board.cells`. Fora dela é a borda. Um hexágono está livre (`isFree`) quando ninguém de pé está nele. As marcas não ocupam o hexágono.
- **O desvio do Guardado** (`struckSpot`, fase 4) troca o atingido de um golpe de um alvo pelo guarda-costas antes do `resolveSkill`.
- **O `skill_effects.value`** (≥ 1, hoje só do Dano fixo) e o **`percent`** (1 a 100) já existem e servem aos efeitos novos, sem coluna nova.
- **As linhas escolhidas:**
  - a do Puffcoo (15 → 16, Galecrest, no nível 20; Vento, especial, Comum), cuja Galecrest já espalha marcas (Penas no ar e Redemoinho);
  - a do Veilmoth (36 → 37, Gatemoth, por item; Arcano/Inseto, Épico), cujo Gatemoth já é o Posicionador secundário com o Teleporte.

## Decisões

Do dono, em 2026-12-16:

| Decisão | Motivo |
| --- | --- |
| Quem bate na borda ou em outro Ecobeast **para ali e toma dano da batida**, e o Ecobeast em que ele bateu também toma | O empurrão vale mesmo sem marca, e a parede vira arma. Os outros jeitos eram só parar, ou empurrar a fila inteira |
| **Nenhuma linha nova nesta fase**: as Técnicas vão para linhas que existem | "Depois pensamos em uma nova linha" |
| O Empurrar na **linha do Puffcoo** e o Puxar no **Gatemoth** | O Puffcoo é Comum e mostra o empurrão no começo do jogo. A Galecrest joga o inimigo nas próprias marcas. O Gatemoth já é o Posicionador secundário |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| **Empurrar e Puxar são dois tipos de efeito novos**, que vão sozinhos ou junto com dano | Cada Técnica usa do seu jeito, como o Provocar da fase 4 |
| A distância é o `value` do efeito, de 1 a 3, e o dano da batida é o `percent`, uma porcentagem do HP máximo de cada um | Sem coluna nova. A batida dói igual em qualquer um, como as marcas, e o dono ajusta no painel |
| O dano da batida é **10%** nas três Técnicas | Um pouco mais que os 6% das marcas, porque precisa de borda ou de outro Ecobeast |
| Só numa Técnica com o alvo Inimigo, a área Um alvo e um golpe só | O sentido do empurrão fica claro. Em área, a ordem dos empurrados mudaria o resultado |
| O empurrão é **o último efeito da Técnica**, depois do dano e dos outros efeitos, e só se o golpe acertou | O motor do tabuleiro faz o empurrão depois do `resolveSkill`. Um alvo que caiu com o golpe não é empurrado |
| **O sentido:** a cada hexágono, o empurrado vai para o vizinho que fica 1 mais longe de quem usou (no Puxar, 1 mais perto). Numa das 6 linhas retas de quem usou, é o vizinho da reta. Fora delas, há dois vizinhos: vale o que fica no tabuleiro e, se os dois ficam ou os dois saem, o de linha menor e depois o de coluna menor | Na reta, o jogador prevê na hora. Fora dela, o alvo escorrega pela borda em vez de bater nela à toa |
| O Puxar **para no vizinho de quem usou** e nunca entra no hexágono dele | Puxar é trazer para perto, não trocar de lugar |
| O Protegido bloqueia a Técnica inteira, como hoje. Quem é atingido pela batida e está Protegido não toma dano | O Protegido continua sendo "ninguém toma dano" |
| O item que deixa imóvel segura o empurrão e o puxão, como no Teleporte, mas o dano e os outros efeitos valem | O item segura o lugar, não o golpe |
| O Preso **não** segura: o empurrão é força de fora | O Preso é não conseguir andar sozinho. Prender e empurrar viram combinação |
| Contra o Guardado, o golpe vai no guarda-costas, e é ele o empurrado | Sai de graça do desvio da fase 4 |
| Cair numa marca não tem regra nova: a marca age no fim da vez de quem empurrou, como já age em quem está nela. Passar por cima de uma marca não faz nada | É a regra de hoje |
| A queda pela batida conta como a do golpe: o Traço de quem derruba (`applyDefeatTrait`) vale se o caído é do outro lado | Foi a Técnica de quem usou que derrubou |
| Na mira, o jogo mostra **o hexágono onde o alvo vai parar**, com o `add_light` que a tela já usa | Sem isso, o jogador não consegue mirar numa marca. O servidor continua decidindo; a tela só mostra a mesma conta |
| A IA usa o Sopro Forte e o Tufão como as Técnicas de dano de hoje, e a Atração só quando nenhuma Técnica de dano pronta alcança o inimigo mais perto | A Atração traz o inimigo para o golpe da vez seguinte |
| Os números das Técnicas e os níveis dos learnsets | Um primeiro chute, editável no painel |

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O golpe sem efeito (`no_effect`, o Elemento imune) também não move | O `resolveSkill` agora diz se acertou, e um golpe sem efeito não acertou |
| A luz do RF-14 acende **ao escolher a Técnica**, para cada inimigo que dá para mirar, com a cor `UiPalette.BOARD_AREA` que o Teleporte e o Triângulo já usam, e não uma cor nova | O toque num inimigo já manda a Técnica, então não há um momento de mira em um só. Sem cor nova, não muda o estilo da tela |
| Sem o `value` ou o `percent`, vale a frase de hoje do F1 ("O efeito 1 (Empurrar) precisa de o %."); a do RF-13 sai com a distância fora de 1 a 3. Dois Empurrar na mesma Técnica: "O efeito Empurrar vai uma vez só na Técnica." | As colunas obrigatórias já tinham a regra geral |
| A conta do jogo mora no `BoardGeometry` (`client/domain/rules/`), ao lado da mira de hoje | É onde o jogo já repete a geometria do servidor |

## Requisitos

**O catálogo**

- **RF-01:** Os tipos de efeito novos em `effect_types`:
  - 16, `push`, "Empurrar";
  - 17, `pull`, "Puxar".
- **RF-02:** Três Técnicas novas, com prioridade 0, crítico 0, um golpe, sem contato, sem atravessar, sem marca e com o alvo Inimigo (1) e a área Um alvo (1):

  | id | slug | name | Elemento | Categoria | Poder | Precisão | PP | Alcance | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 156 | `sopro_forte` | Sopro Forte | Vento (6) | Especial (2) | 40 | 100 | 15 | 2 | 2 |
  | 157 | `tufao` | Tufão | Vento (6) | Especial (2) | 65 | 90 | 10 | 3 | 3 |
  | 158 | `atracao` | Atração | Arcano (14) | Suporte (3) | 0 | 90 | 10 | 4 | 3 |

  Descrições:
  - **Sopro Forte:** "Sopra forte num inimigo a até 2 hexágonos e o empurra 1 hexágono para longe. Se ele bater na borda ou em outro Ecobeast, os dois se machucam."
  - **Tufão:** "Um tufão que empurra o inimigo 2 hexágonos para longe. Se ele bater na borda ou em outro Ecobeast, os dois se machucam."
  - **Atração:** "Puxa um inimigo a até 4 hexágonos para 2 hexágonos mais perto. Se ele bater em outro Ecobeast no caminho, os dois se machucam."
- **RF-03:** Os efeitos em `skill_effects`, com 100% de chance e sem alvo próprio:
  - 685: Empurrar (16) no Sopro Forte, com `value` 1 e `percent` 10;
  - 686: Empurrar (16) no Tufão, com `value` 2 e `percent` 10;
  - 687: Puxar (17) na Atração, com `value` 2 e `percent` 10.
- **RF-04:** Os learnsets novos (método 1, por nível):

  | Nível | Puffcoo (15) | Galecrest (16) | Gatemoth (37) |
  | --- | --- | --- | --- |
  | 18 | Sopro Forte | Sopro Forte | — |
  | 28 | — | — | Atração |
  | 40 | — | Tufão | — |

  O 18 fica entre a Nuvem de Penas (17) e a Dança do Vento (24), antes da Evolução no 20. O 28 fica entre o Teleporte (20) e o Vórtice do Portal (38). O 40 fica depois do Ciclone (32). O subpapel das duas linhas não muda: as Técnicas dão a elas o secundário.

**O empurrão e o puxão**

- **RF-05:** Uma Técnica com o Empurrar ou o Puxar, depois do golpe e dos outros efeitos dela, move o atingido, se:
  - o golpe acertou (nem `missed` nem `blocked`);
  - o atingido continua de pé;
  - a chance do efeito saiu.

  O atingido é o do desvio do Guardado, quando houver.
- **RF-06:** O item que deixa imóvel, no atingido, segura o movimento com o `held_firm`, como no Teleporte. O dano e os outros efeitos já valeram.
- **RF-07:** O movimento é passo a passo, até a distância (`value`). A cada passo, o próximo hexágono é o vizinho do atual que fica a 1 hexágono a mais de quem usou (Empurrar) ou a 1 a menos (Puxar):
  1. se o atual está numa das 6 linhas retas de quem usou, é o vizinho dessa reta;
  2. senão, entre os dois vizinhos possíveis, vale o que está no tabuleiro; se os dois estão ou os dois não estão, o de linha menor e depois o de coluna menor.

  O Puxar para quando o atingido chega ao vizinho de quem usou. Um atingido que já é vizinho não se mexe.
- **RF-08:** A batida. Se o próximo hexágono está fora do tabuleiro, ou tem um Ecobeast de pé (de qualquer lado), o movimento para no hexágono atual e:
  - o atingido perde `percent`% do próprio HP máximo (pelo menos 1, no máximo o HP que tem);
  - se bateu num Ecobeast, esse também perde `percent`% do próprio HP máximo, menos se estiver Protegido, que sai com o `blocked`;
  - quem chegar a 0 cai (`faintIfDown`), e a queda de alguém do outro lado conta para o Traço de quem usou a Técnica.
- **RF-09:** Os eventos novos, nesta ordem:
  - `displaced`: `side`, `position` (do atingido), `from`, `to`, `path` (os hexágonos andados, sem o de saída) e `pull` (verdadeiro no Puxar). Sai só se andou pelo menos 1 hexágono;
  - `collided`: `side`, `position` (do atingido), `amount`, `hp` e `against` (o `side` e a `position` do Ecobeast em que bateu, ou nulo na borda);
  - `collision_damage`: `side`, `position` (de quem foi atingido pela batida), `amount`, `hp`.
- **RF-10:** Cair numa marca não tem regra nova: o `applyMarks` do fim da vez age em quem está nela, como hoje. Os hexágonos do caminho não contam.
- **RF-11:** O Preso e o Atordoado não seguram o movimento.

**A IA**

- **RF-12:** A IA escolhe o Sopro Forte e o Tufão como as Técnicas de dano de hoje. Ela escolhe a Atração só quando nenhuma Técnica de dano pronta alcança o inimigo mais perto, de onde ela age, e a Atração alcança um inimigo que não é vizinho e não segura o item que deixa imóvel. Ela não calcula onde o alvo vai parar.

**O F1**

- **RF-13:** O `skill-draft` e o `CatalogValidator` aceitam o Empurrar e o Puxar com:
  - o `value` e o `percent` obrigatórios, o `value` de 1 a 3: "O efeito Empurrar precisa da distância, de 1 a 3, e do dano da batida." (e o mesmo com Puxar);
  - só numa Técnica com o alvo Inimigo, a área Um alvo e um golpe só, sem o Teleportar, o Avançar nem o Reviver: "O efeito Empurrar só vai numa Técnica com o alvo Inimigo, a área Um alvo e um golpe só." (e o mesmo com Puxar);
  - os dois juntos na mesma Técnica são recusados: "Uma Técnica não pode empurrar e puxar ao mesmo tempo.".

**A tela da luta**

- **RF-14:** Ao escolher uma Técnica que empurra ou puxa, o jogo acende também, para cada inimigo que dá para mirar, o hexágono onde ele vai parar, pela conta do RF-07 e do RF-08, com o `add_light` e a cor `UiPalette.BOARD_AREA`. Quem não se mexe (bate logo ou já é vizinho no Puxar) não acende nada a mais. É só uma ajuda: o servidor decide.
- **RF-15:** A animação:
  - `displaced`: o Ecobeast desliza pelo `path`, mais depressa que o andar;
  - `collided` e `collision_damage`: o tranco (`hit`) e o número do dano, com a barra de HP atualizada.
- **RF-16:** O narrador:
  - `displaced`: "%s foi empurrado." ou "%s foi puxado.";
  - `collided`: "%s bateu na borda!" ou "%s bateu em %s!";
  - `collision_damage`: sem frase, só o número e a barra.

## Fora do escopo

- Uma linha nova com o Posicionador como papel principal. A ideia do polvo (Água → Água/Arcano, Comum, no fundo do mar) fica anotada no [roadmap](../roadmap.md) para depois.
- Empurrar ou puxar em área, e a área "em volta de quem usa" (fase 6).
- A IA mirando para jogar o alvo numa marca ou contra a borda.
- O ícone, o efeito visual e o som das três Técnicas, como nas fases 3 e 4.
- Um Traço que segura o empurrão.

## Desenho técnico

**Servidor**

- A migração `20270426000000_positioner_complete`, com SQL à mão e `migrate deploy`, depois de conferir os maiores ids no banco e o nome da última migração (a outra sessão também cria migrações): os tipos de efeito 16 e 17, as Técnicas 156 a 158, os efeitos 685 a 687 e os learnsets, com o `setval` das sequências. Os valores respeitam os CHECKs de hoje (PP de 5 a 40, alcance de 1 a 6, `value` ≥ 1, `percent` de 1 a 100).
- `server/src/domain/battle/types.ts`: os eventos `displaced`, `collided` e `collision_damage`.
- `server/src/domain/battle/actions.ts`: o `resolveSkill` diz se o golpe acertou (nem errou nem foi bloqueado).
- `server/src/domain/battle/effects.ts`: o `applyEffect` ignora o `push` e o `pull`, que são do tabuleiro.
- `server/src/domain/board/areas.ts`: as constantes `PUSH_EFFECT` e `PULL_EFFECT` e o `displacementOf(skill)` (o efeito, ou nulo).
- `server/src/domain/board/displacement.ts` (novo): o passo do RF-07 (`nextCell`), o caminho com a batida (`displacementPath(state, from, target, distance, pull)`, que devolve o caminho e o que bloqueou) e o `displace(context, author, struck, effect)` (RF-05 a RF-09). A conta não depende do motor, para o jogo repetir igual na mira.
- `server/src/domain/board/board-engine.ts`: o `displace` no laço do `useSkill`, depois do `resolveSkill`, e a queda da batida no `defeated`.
- `server/src/domain/board/board-ai.ts`: a Atração (RF-12).
- `server/src/domain/skills/skill-draft.ts`: o RF-13, e o `push` e o `pull` no mapa dos campos.
- `.specs/board-battle/architecture.md`: os três eventos na tabela.

**Jogo**

- `client/core/data/catalog_schema.gd` e `catalog_validator.gd`: o RF-13.
- `client/domain/` (um arquivo novo para a conta do RF-07 e do RF-08, igual à do servidor) e `client/screens/board_battle/board_battle_screen.gd`: a luz do RF-14.
- `client/screens/board_battle/board_view.gd` e `board_battle_screen.gd`: o deslize e o tranco do RF-15.
- `client/screens/board_battle/battle_narrator.gd` ou a tela: o RF-16.
- `client/SYSTEMS.md`: o Empurrar e o Puxar em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com as três, com o oponente parado perto da borda e ao lado de outro Ecobeast.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/displacement.spec.ts`):
  - o Sopro Forte empurra 1 hexágono na reta; o Tufão empurra 2;
  - fora das retas, o empurrado vai para o vizinho que fica no tabuleiro e, no empate, para o de linha menor;
  - contra a borda, ele para, perde 10% do HP máximo e sai o `collided` com o `against` nulo;
  - contra outro Ecobeast, os dois perdem 10% do próprio HP máximo, com o `collided` e o `collision_damage`; o Protegido atingido pela batida sai com o `blocked`;
  - a Atração puxa 2 hexágonos e para no vizinho de quem usou; um alvo vizinho não se mexe;
  - o golpe que erra, o alvo Protegido e o alvo que cai com o golpe não se mexem;
  - o item que deixa imóvel segura com o `held_firm`, e o dano vale;
  - o Preso é empurrado;
  - contra o Guardado, o guarda-costas é o empurrado;
  - a queda pela batida derruba e conta para o Traço de quem usou;
  - empurrado para cima de uma marca, ele sofre o efeito dela no fim da vez de quem empurrou.
- [x] Testes da IA (`board-ai.spec.ts`): ela usa a Atração só sem Técnica de dano que alcance o inimigo mais perto, e não num vizinho.
- [x] Testes do `skill-draft` para o RF-13.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as três Técnicas.
- [ ] No Testar técnica de 2×2, o Sopro Forte, o Tufão e a Atração movem o oponente, a luz da mira mostra onde ele para, e a batida machuca os dois, com as frases do narrador.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-16: a migração `20270426000000_positioner_complete` aplicada no banco; `npm run lint` e `npm run typecheck` limpos; 1753 testes de unidade passando (14 no `displacement.spec.ts`, 3 novos no `board-ai.spec.ts` e 4 no `skill-draft.spec.ts`). O jogo sem janela abre sem erro nem aviso novo, com o `CatalogValidator` aceitando as três Técnicas, e uma cena temporária conferiu o `BoardGeometry.displaced_cell` nos mesmos casos do servidor (a reta, a borda, o vizinho de dentro, o empate, o puxão e a batida), o `Skill.displacement()` das três e a tela compilando. Os e2e: 947 de 953 passam; as falhas são as de antes desta fase (o `seed.e2e` dos learnsets do Nilu, a peça 238 das ilhas, as 131 tabelas do `database.e2e`, a transação de 5 s do fim da luta com a equipe cheia e as Arenas), mais um tempo esgotado no `archipelago.e2e`, que passa sozinho (10 de 10). O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids e a última migração no banco, e escrever a migração.
- [x] A conta do caminho e da batida (`displacement.ts`), com os testes.
- [x] O empurrão no motor (`useSkill`, o acerto do `resolveSkill`, os eventos), com os testes.
- [x] A IA, com os testes.
- [x] O `skill-draft`, o `CatalogValidator` e o schema do jogo.
- [x] A tela: a luz da mira, o deslize, o tranco e o narrador.
- [x] A verificação.
- [ ] O dono conferir no jogo.
