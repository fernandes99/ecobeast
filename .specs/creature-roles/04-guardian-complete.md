# 04. O Guardião completo

- **Status:** concluída em 2026-12-16 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis e a ordem das regras novas), a [fase 3](03-healer-complete.md) (o Limpar estados), o efeito Aplicar status e os estados passageiros da [field-effects/01](../field-effects/01-field-rules.md) e o Proteger de hoje

## Contexto

O Guardião já tem a Muralha, que aguenta, sobe as próprias defesas e se protege. O [README](README.md#1-guardião) marca como 🆕 os outros dois subpapéis: o **Provocador**, que obriga os inimigos a mirar nele, e o **Guarda-costas**, que toma no lugar de um aliado o golpe que viria nele. Esta fase cria os dois no motor da luta e dá as Técnicas novas às duas linhas de Muralha que existem.

O que existe hoje e importa aqui:

- **Os estados passageiros** (Confuso, Amedrontado, Preso, Atordoado, Encharcado e Revigorado) moram no `Combatant` (`battle/types.ts`), entram pelo efeito Aplicar status (`applyStatus`, em `battle/status.ts`), perdem uma vez no fim da vez de quem os tem (`countVolatiles`) e saem na queda (`clearVolatile`). Cada um tem uma linha em `status_conditions`, com nome, descrição e `is_volatile`, e um ícone desenhado por código no jogo (`StatusIcons`).
- **O Aplicar status não sabe quem aplicou.** O Provocado e o Guardado dependem dessa pessoa.
- **O Proteger** deixa o próprio autor Protegido (`isProtected`) até a vez seguinte dele: todo golpe nele é bloqueado (`blocked`) e ninguém toma dano.
- **A IA mira** o Ecobeast do jogador mais perto, sorteado no empate, e anda até ele (`chooseEnemyVez`, em `board-ai.ts`). Ela sabe quando uma Técnica alcança um alvo pelo `attackFrom`.
- **Técnica de dano** é a que tem poder ou o efeito Dano fixo (`dealsDamage`, em `battle/ai.ts`).
- **As Muralhas do catálogo** são a linha do Glimshell (33 → 34 no 18 → 35 no 36; Luz, especial, Prismback com Def. Esp. 140) e a do Nectoad (43 → 44 no 22, por item; Toxina, física, Toxbloom com Def. 110).

## Decisões

Do dono, em 2026-12-16:

| Decisão | Motivo |
| --- | --- |
| O Provocado **só pode usar Técnicas de dano**, e mira em quem provocou quando alcança | O mais forte dos três jeitos propostos (só mira forçada, mira e aproximação, ou só atacar) |
| O Provocar é um efeito que cada Técnica usa do seu jeito: uma provoca **um inimigo**, outra, mais avançada, provoca **vários** | "Depende da técnica, vai poder ter os dois tipos" |
| A área "em volta de quem usa" fica para depois, no roadmap | "Vamos fazer isso ainda"; nesta fase, a Técnica de vários usa o Triângulo |
| O Guarda-costas desvia **só golpes de um alvo**; golpe em área pega os dois | O papel fica claro, e contra área já existe o Proteger |
| Os nomes **Provocar**, **Grito de Guerra** e **Escudo Vivo** | Escolhidos pelo dono |
| O Provocar e o Grito de Guerra na linha do Nectoad; o Escudo Vivo na do Glimshell | O Toxbloom aguenta golpe físico e chama os inimigos; o Prismback aguenta golpe especial e fica na frente de um aliado frágil |
| **Provocado e Guardado viram dois estados novos**, aplicados pelo Aplicar status que já existe, e não tipos de efeito novos | Ganham de graça o ícone, o narrador, a chance (um ataque com 30% de provocar sai pelo F1), as imunidades e o Limpar estados |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O Provocado dura **2 vezes de quem foi provocado**, como o Preso | Curto o bastante para não travar a luta |
| "Alcança" é **de onde o provocado age**, depois de andar | É o que a tela já confere para toda Técnica. O jogador pode andar para longe e atacar outro, mas continua só atacando |
| Provocar de novo quem já está Provocado **troca o provocador e recomeça as 2 vezes**, e não falha | Um segundo provocador não pode perder a vez à toa |
| O Guardado dura **até a próxima vez do guarda-costas**, como o Proteger | O guarda-costas decide de novo a cada vez |
| **Um guarda-costas guarda um aliado por vez**: guardar outro tira o primeiro | Senão um só guardaria o time inteiro |
| O Escudo Vivo **não vai em quem usa** | Para isso existe o Proteger |
| O Protegido do aliado vale antes do desvio, e o do guarda-costas vale depois | Cada um continua se protegendo como hoje |
| O Teleporte não é desviado: ele não é um golpe | O Guarda-costas toma golpes, não troca de lugar |
| O Guardado é um estado bom: o Limpar estados não tira | Como o Revigorado |
| O Provocado não muda as ações do Domador: item, troca, Semente de Vínculo e fuga continuam livres | São do Domador, não do corpo do Ecobeast, como no Atordoado |
| Os números das Técnicas e os níveis dos learnsets | Um primeiro chute, editável no painel |

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O Guardado também acaba no começo da vez do **guardado** quando o guarda-costas não vale mais (saiu do tabuleiro ou caiu) | Senão o ícone ficaria até o próximo golpe, sem guarda-costas nenhum |
| O ícone do Provocado é **"!!"**, e o do Guardado é **um escudo vazado com um ponto** | O "!" já é o do Amedrontado, e o escudo cheio já é o do Protegido |
| A frase do `guarded_hit` sai da tela da luta, e não do `BattleNarrator` | É a tela que sabe o nome de cada posição, como no `berry_eaten` |
| A IA não usa uma Técnica **sem dano** que provoca num inimigo que já está Provocado; no Grito de Guerra, basta um da área sem o estado | A "regra dos estados de hoje" do RF-15 não existia no tabuleiro |
| O "sem alvo próprio no efeito" do RF-16 já vem da regra das colunas do Aplicar status, que não aceita alvo | O `skill-draft` só confere o alvo da Técnica, e ganhou o `statusSlugs` nas tabelas |
| O robô dos e2e (`test/support/board-play.ts`) espera quando está Provocado e não usa o Escudo Vivo | Ele não sabe quais Técnicas dão dano, e o Escudo Vivo mira um aliado |

## Requisitos

**O catálogo**

- **RF-01:** Os estados passageiros novos em `status_conditions`, com `is_volatile` verdadeiro:
  - 12, `provoked`, "Provocado": "Só usa Técnicas de dano e, se alcança quem provocou, mira nele. Dura 2 vezes.";
  - 13, `guarded`, "Guardado": "Um aliado ao lado toma no lugar dele os golpes de um alvo, até a próxima vez desse aliado.".
- **RF-02:** Três Técnicas de Instinto (13), de Suporte (3), com poder 0, prioridade 0, crítico 0, um golpe, sem contato, sem atravessar e sem marca:

  | id | slug | name | Alvo | Área | Alcance | Precisão | PP | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 153 | `provocar` | Provocar | Inimigo (1) | Um alvo (1) | 3 | 100 | 15 | 2 |
  | 154 | `grito_de_guerra` | Grito de Guerra | Inimigo (1) | Triângulo (3) | 2 | 90 | 5 | 4 |
  | 155 | `escudo_vivo` | Escudo Vivo | Meu time (4) | Um alvo (1) | 1 | 0 | 10 | 2 |

  Descrições:
  - **Provocar:** "Encara um inimigo a até 3 hexágonos e o desafia. Por 2 vezes, ele só ataca, e mira em quem provocou se alcançar."
  - **Grito de Guerra:** "Solta um grito que chama para a briga os inimigos à frente. Por 2 vezes, eles só atacam, e miram em quem gritou se alcançarem."
  - **Escudo Vivo:** "Fica na frente de um aliado ao lado. Até a próxima vez, toma no lugar dele os golpes de um alvo."
- **RF-03:** Os efeitos em `skill_effects`, todos Aplicar status (1), com 100% de chance e sem alvo próprio (`skill_target_id` nulo):
  - 682: Provocado (12) no Provocar;
  - 683: Provocado (12) no Grito de Guerra;
  - 684: Guardado (13) no Escudo Vivo.
- **RF-04:** Os learnsets novos (método 1, por nível):

  | Nível | Nectoad (43) | Toxbloom (44) | Glimshell (33) | Lumoshell (34) | Prismback (35) |
  | --- | --- | --- | --- | --- | --- |
  | 10 | Provocar | Provocar | — | — | — |
  | 26 | — | — | Escudo Vivo | Escudo Vivo | Escudo Vivo |
  | 40 | — | Grito de Guerra | — | — | — |

  O 10 fica entre o 8 e o 12 de hoje no Nectoad; o 26, depois do Halo Protetor (22); o 40, depois do Abraço da Flor (36). O subpapel das duas linhas continua Muralha: as Técnicas dão a elas o secundário.

**Quem aplicou**

- **RF-05:** O Aplicar status recebe quem aplicou. No Provocado, o `Combatant` guarda o provocador (`provokedBy`: o lado, a posição e o índice na equipe) e as vezes (`provokedTurns` = 2). No Guardado, guarda o guarda-costas (`guardedBy`: a posição e o índice na equipe, do mesmo lado). O provocador ou o guarda-costas **vale** enquanto continua na mesma posição do tabuleiro (`activeIndices[posição]` igual ao índice guardado) e de pé.
- **RF-06:** Provocar quem já está Provocado troca o provocador e volta para 2 vezes, com o `status_applied` (sem `effect_failed`). Guardar quem já está Guardado troca o guarda-costas. Quando um guarda-costas guarda um aliado, o outro aliado que ele guardava perde o Guardado, com o `status_ended`.
- **RF-07:** O `clearVolatile` (a queda) tira os dois estados. O Limpar estados tira o Provocado, que entra no fim da lista do `badStatuses`, e deixa o Guardado. O `hasStatus` conhece os dois.

**O Provocado**

- **RF-08:** O Provocado perde uma vez no fim de cada vez dele (`countVolatiles`) e acaba no 0, com o `status_ended`. No começo da vez dele (`vez_started`), se o provocador não vale mais, o estado acaba ali, com o `status_ended`.
- **RF-09:** Na vez do jogador, um Ecobeast Provocado, com o provocador valendo, tem estas recusas a mais:
  - uma Técnica sem dano: "Provocado: só dá para atacar.";
  - uma Técnica de dano, ou o golpe de emergência, que daria para usar pegando o provocador de onde ele age, numa mira que não pega o provocador: "Provocado: mire em quem provocou.".

  "Daria para pegar" é haver alguma mira válida dessa Técnica, de onde ele age, cuja área tem o provocador entre os atingidos (o mesmo teste do `attackFrom` da IA). Sem como pegar o provocador, a Técnica de dano mira em qualquer inimigo. Andar, esperar, item, troca, Semente de Vínculo e fuga continuam livres.
- **RF-10:** A IA Provocada, com o provocador valendo:
  - mira nele no lugar do mais perto, e anda até ele como anda até o alvo de hoje;
  - escolhe só entre as Técnicas de dano (o Teleporte de fuga também sai);
  - sem Técnica de dano pronta, espera, ou usa o golpe de emergência se não tem PP, como hoje.

**O Guardado**

- **RF-11:** Uma Técnica com o Guardado não vai em quem usa: a mira em si mesmo é recusada com "Escolha um aliado ao lado.". O alcance 1 já obriga o vizinho.
- **RF-12:** O Guardado acaba no começo da vez do guarda-costas (`vez_started`), com o `status_ended`, no mesmo passo em que o Protegido dele acaba hoje.
- **RF-13:** O desvio. Quando um Ecobeast do outro lado usa uma Técnica com o alvo Inimigo e a área Um alvo (que não seja o Teleporte nem o Avançar), ou o golpe de emergência, e o atingido está Guardado:
  1. se o atingido está Protegido, nada muda: o golpe é bloqueado nele, como hoje;
  2. se o guarda-costas não vale mais ou não está a 1 hexágono do atingido, o Guardado acaba ali, com o `status_ended`, e o golpe segue no atingido;
  3. senão, sai o evento `guarded_hit` e o golpe inteiro passa a ser no guarda-costas: a precisão contra a evasão dele, o Protegido dele, o dano com a defesa e o Elemento dele, os estados, os atributos baixados e a queda. O aliado não sofre nada.

  O `skill_used` continua com a casa que foi mirada.
- **RF-14:** O evento novo `guarded_hit`, com `side` e `position` (do aliado guardado) e `guard_position` (do guarda-costas, do mesmo lado).
- **RF-15:** A IA usa uma Técnica com o Guardado no aliado ao lado com a menor fração de HP, se ela for menor que a do guarda-costas e o aliado não estiver Guardado; senão, não a escolhe. Uma Técnica sem dano que provoca não vai em quem já está Provocado.

**O F1**

- **RF-16:** O `skill-draft` e o `CatalogValidator` aceitam o Aplicar status com:
  - o Provocado só numa Técnica com o alvo Inimigo e sem alvo próprio no efeito: "O estado Provocado só vai numa Técnica com o alvo Inimigo, sem alvo próprio no efeito.";
  - o Guardado só numa Técnica com o alvo Meu time e sem alvo próprio no efeito: "O estado Guardado só vai numa Técnica com o alvo Meu time, sem alvo próprio no efeito.".

  Uma Técnica de dano com o Provocado em 30% de chance, por exemplo, é aceita.

**A tela da luta**

- **RF-17:** A luta manda, em cada Ecobeast, o `provoked` e o `guarded` (verdadeiro com o estado), como já manda o `trapped` e o `invigorated`. O jogo os mostra com ícones novos no `StatusIcons`, desenhados por código e com as cores novas em `UiPalette.STATUS_COLORS`: o Provocado com um "!" e o Guardado com um escudo.
- **RF-18:** Na vez de um Ecobeast Provocado, os botões das Técnicas sem dano ficam com o véu de indisponível. Tocar num deles mostra "Provocado: só dá para atacar.", sem mandar nada ao servidor.
- **RF-19:** O narrador:
  - `status_applied` do Provocado e do Guardado: a frase de hoje ("%s ficou provocado." e "%s ficou guardado.");
  - `status_ended`: "%s se acalmou." no Provocado e "%s não está mais guardado." no Guardado (a frase de hoje);
  - `guarded_hit`: "%s entrou na frente de %s!" (o guarda-costas e o aliado), dito pela tela da luta.

## Fora do escopo

- A área "em volta de quem usa", pedida pelo dono para depois (anotada na fase 6 do [README](README.md#fases)).
- O ícone, o efeito visual e o som das três Técnicas, como na fase 3.
- Um Ecobeast com Provocador ou Guarda-costas como papel principal: fica para uma linha nova, que agora já pode usar esses subpapéis.
- Desviar golpes em área, e o Guarda-costas guardando mais de um aliado.
- Mudar o subpapel da linha do Nectoad e da do Glimshell.

## Desenho técnico

**Servidor**

- A migração `20270425000000_guardian_complete`, com SQL à mão e `migrate deploy`, porque o `migrate dev` trava, depois de conferir os maiores ids no banco e o nome da última migração (a outra sessão também cria migrações): os estados 12 e 13, as Técnicas 153 a 155, os efeitos 682 a 684 e os learnsets, com o `setval` das sequências. O PP e o alcance respeitam os CHECKs de hoje (PP de 5 a 40, alcance de 1 a 6).
- `server/src/domain/battle/types.ts`: no `Combatant`, o `provokedTurns`, o `provokedBy` e o `guardedBy`, opcionais; o evento `guarded_hit`.
- `server/src/domain/battle/status.ts`: o `applyStatus` com quem aplicou (RF-05 e RF-06); o `hasStatus`, o `setStatus`, o `clearVolatile` e o `countVolatiles` com os dois estados.
- `server/src/domain/battle/effects.ts`: o `applyEffects` passa o autor ao `applyStatus`; o Provocado no `badStatuses`.
- `server/src/domain/board/areas.ts`: o `isGuard(skill)` (uma Técnica com o Aplicar status do Guardado).
- `server/src/domain/board/board-engine.ts`: as recusas do RF-09 e do RF-11 no `actionRefusal`; o fim dos estados no `advance` (RF-08 e RF-12); o desvio do RF-13 no `useSkill`, antes do `resolveSkill`.
- `server/src/domain/board/board-ai.ts`: o alvo e as Técnicas da IA Provocada (RF-10) e o Escudo Vivo no `allyTarget` (RF-15).
- `server/src/domain/skills/skill-draft.ts`: o RF-16.
- `server/src/battle/battle.dto.ts` e `battle.mapper.ts`: o `provoked` e o `guarded` (RF-17).
- `.specs/board-battle/architecture.md`: o `guarded_hit` na tabela de eventos.

**Jogo**

- `client/domain/models/skill.gd`: o `deals_damage()` (poder ou Dano fixo).
- `client/domain/models/battle_creature.gd` e a leitura dele: o `provoked` e o `guarded`.
- `client/core/data/catalog_validator.gd`: o RF-16.
- `client/screens/board_battle/battle_statuses.gd`, `status_icons.gd` e `client/ui/theme/palette.gd`: os dois estados, os ícones e as cores (RF-17).
- `client/screens/board_battle/board_battle_screen.gd` e `battle_skill_button.gd`: o véu e a frase do RF-18.
- `client/screens/board_battle/battle_narrator.gd`: o RF-19.
- `client/SYSTEMS.md`: o Provocado e o Guardado em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com as três, com o oponente atacando.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/guardian.spec.ts`):
  - o Provocar põe o Provocado com o provocador, e ele acaba depois de 2 vezes do provocado;
  - o Grito de Guerra provoca todos os inimigos do Triângulo;
  - provocar de novo troca o provocador e recomeça as 2 vezes;
  - o Provocado acaba no começo da vez dele se o provocador caiu ou saiu do tabuleiro;
  - o jogador Provocado tem recusadas a Técnica sem dano e a mira que não pega o provocador quando dá para pegar, e aceitas a mira em qualquer inimigo quando não dá, o item, a troca e a fuga;
  - o Escudo Vivo recusa a mira em si mesmo;
  - o golpe de um alvo no Guardado vai para o guarda-costas vizinho, com o `guarded_hit`, o dano e os estados nele, e o aliado sem nada;
  - o golpe em área pega os dois; o aliado Protegido bloqueia sem desvio; com o guarda-costas longe, o Guardado acaba e o golpe fica no aliado;
  - o Guardado acaba no começo da vez do guarda-costas, e guardar outro aliado tira o primeiro.
- [x] Testes dos estados (`effects.spec.ts` ou `status.spec.ts`): o Limpar estados tira o Provocado e deixa o Guardado; a queda tira os dois.
- [x] Testes da IA (`board-ai.spec.ts`): Provocada, ela mira no provocador e usa só Técnica de dano; ela guarda o aliado vizinho mais ferido e não usa o Escudo Vivo sem aliado mais ferido que ela.
- [x] Testes do `skill-draft` para o RF-16.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as três Técnicas.
- [ ] No Testar técnica de 2×2, o Provocar e o Grito de Guerra fazem o oponente atacar o Toxbloom, e o Escudo Vivo faz o Prismback tomar o golpe no lugar do aliado, com os ícones e as frases do narrador.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-16: a migração aplicada no banco; `npm run lint` e `npm run typecheck` limpos; 1732 testes de unidade passando (16 no `guardian.spec.ts`, mais os do `effects.spec.ts`, do `board-ai.spec.ts` e do `skill-draft.spec.ts`); o jogo sem janela abre sem erro nem aviso nos arquivos mexidos, com o `CatalogValidator` aceitando as três Técnicas, e uma cena temporária conferiu o `deals_damage()`, os ícones, o véu com a frase e as falas do narrador. Os e2e: 947 de 953 passam; as 6 falhas são as mesmas de antes desta fase, anotadas na [fase 3](03-healer-complete.md#resultado-da-verificação): o `seed.e2e` (os learnsets do Nilu) e a peça 238 das ilhas, o `database.e2e` (131 tabelas contra 128, da hub-tour/03), a transação de 5 s do fim da luta com a equipe cheia no banco remoto, e o 409 dos itens e a chave das ilhas nas Arenas, que oscilam. O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids e a última migração no banco, e escrever a migração.
- [x] Quem aplicou e os dois estados no `status.ts` e no `effects.ts`, com os testes.
- [x] O Provocado no motor (recusas e fim), com os testes.
- [x] O Guardado no motor (recusa, desvio e fim), com os testes.
- [x] A IA, com os testes.
- [x] O `skill-draft` e o `CatalogValidator`.
- [x] A tela: os ícones, o véu, a frase e o narrador.
- [x] A verificação.
- [ ] O dono conferir no jogo.
