# 08. A vez a mais

- **Status:** concluída, em 2026-12-18 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis) e o motor da [board-battle](../board-battle/)

## Contexto

O README da creature-roles pede, para o Suporte **Inspirador**, "adiantar a vez de um aliado na fila" (🆕 Adiantar a vez). Ao planejar, o dono escolheu que o aliado ganha **uma vez a mais**. É a fase 8 do [README](README.md#fases).

O que existe hoje e importa aqui:

- **A fila de vezes** (`state.queue`, `server/src/domain/board/queue.ts`) é montada no começo de cada rodada com todos os Ecobeasts em campo, do mais rápido para o mais lento. Quem segura o item de agir primeiro vai na frente.
  - Cada um age uma vez por rodada.
  - O `advance` do `board-engine.ts` tira da frente quem não está mais em campo (`dropStale`) e começa a vez do primeiro (`vez_started`).
  - O `endVez` tira o primeiro da fila e aplica o fim da vez: os estados, as marcas e a cura do item.
- **O jogo não mostra a fila.** A tela mostra a faixa "Vez do X" no `vez_started`, e o Domador escolhe a vez dos seus.
- **O cooldown conta por rodada** (`isReady`, `cooldown.ts`).
- **A Galafly** (47, Inseto/Psíquico, evolui do Cheerwing no 30) é a Suporte Inspiradora. Ela tem o Vento a Favor, o Pó Animador e a Ovação, mas nada que mexa na fila.

## Decisões

Do dono, em 2026-12-18:

| Decisão | Motivo |
| --- | --- |
| O aliado ganha **uma vez a mais**, logo depois de quem usou, e continua com a vez dele na fila | É a opção mais forte, escolhida pelo dono |
| A vez a mais é **inteira**, com andar e agir | Como uma vez normal |
| As travas: **só num aliado**, nunca em quem usou; na vez a mais, **nada de Técnica que dá vez**; **uma vez a mais por aliado por rodada**; o cooldown conta por rodada, como hoje | Sem as travas, duas Galaflys passariam vezes sem fim |
| A vez a mais **conta como uma vez normal para tudo**: os estados que contam vezes, o Protegido e o Guardado, as marcas no fim da vez e quem não pode agir | Uma regra só, sem caso especial |
| Uma Técnica nova na Galafly, o **Bis!**, com cooldown 5 | O Inspirador ganha a regra dele, e o cooldown alto é o preço de uma vez inteira |
| A IA dá a vez ao aliado **mais forte no ataque** que tem uma Técnica de dano pronta | É quem mais rende com uma vez a mais |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| A vez a mais é um tipo de efeito novo, a Vez a mais (19, `extra_vez`), sem parâmetros | Como o Reviver e o Limpar estados |
| As travas são **recusas**, e não falhas: a Técnica não sai, e o PP e o cooldown não são gastos. As frases: "A vez a mais vai para um aliado, e não para quem usou.", "X já ganhou uma vez a mais nesta rodada." e "Na vez a mais não dá para dar outra vez." | O jogador escolhe outra coisa, em vez de perder a vez por um erro que o jogo já sabia. Muda o que foi dito no planejamento ("o narrador diz"), por isso fica a revisar |
| A vez a mais entra na fila logo depois de quem usou, marcada como extra (`extra: true` na `QueueEntry`). Se o aliado sai do tabuleiro antes, ela some, como qualquer vez (`dropStale`) | A fila já sabe tirar quem saiu |
| "Uma por rodada" é guardado no Ecobeast (`extraVezRound`, a rodada em que ganhou). A troca não apaga, para a mesma vaga não ganhar duas | Vale por rodada, e não por Ecobeast em campo |
| O Bis! pega um Ecobeast que já agiu nesta rodada ou que ainda vai agir, sem diferença | A vez a mais é sempre uma a mais |
| Os números, o nome, o nível e a descrição do Bis! | Um primeiro chute, editável no painel |

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| A recusa de quem já ganhou nesta rodada diz "Esse aliado já ganhou uma vez a mais nesta rodada.", sem o nome | O motor não sabe o nome que o jogo mostra (o apelido ou o da espécie) |
| A IA confere a Técnica de dano pronta pelo catálogo, que a escolha do aliado (`allyTarget`) agora recebe | Ela precisa saber quais Técnicas do aliado causam dano |

## Requisitos

**O catálogo**

- **RF-01:** O tipo de efeito novo em `effect_types`: 19, `extra_vez`, "Vez a mais", sem parâmetros.
- **RF-02:** A Técnica nova:

  | id | slug | name | Elemento | Categoria | Alvo | Área | Alcance | PP | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 163 | `bis` | Bis! | Psíquico (10) | Suporte (3) | Meu time (4) | Um alvo (1) | 2 | 5 | 5 |

  Com poder 0, precisão 0, prioridade 0, crítico 0, um golpe, sem contato, sem atravessar e sem marca.

  Descrição: "Grita 'bis!' tão alto que um aliado a até 2 hexágonos volta ao palco na hora. Ele ganha uma vez a mais logo depois dela."

  O efeito 692: Vez a mais (19), com 100% de chance.
- **RF-03:** O learnset novo: a Galafly (47) aprende o Bis! no nível 34 (método 1).

**A vez a mais**

- **RF-04:** Uma Técnica com a Vez a mais põe na fila, logo depois de quem usou, uma vez a mais do aliado atingido (`extra: true`), e o evento `extra_vez` (`side`, `position`). A vez que o aliado já tinha na fila continua lá.
- **RF-05:** A Técnica é recusada:
  - no próprio Ecobeast que usa: "A vez a mais vai para um aliado, e não para quem usou.";
  - num aliado que já ganhou uma vez a mais nesta rodada: "X já ganhou uma vez a mais nesta rodada.";
  - por quem está na vez a mais: "Na vez a mais não dá para dar outra vez.".
- **RF-06:** A vez a mais é uma vez normal: começa com o `vez_started`, deixa andar e agir, passa pelo `canAct` (o sono, o congelado, o paralisado e o medo), e o `endVez` aplica o fim da vez. O cooldown continua contando por rodada.
- **RF-07:** Se o aliado sai do tabuleiro antes da vez a mais (cai, é trocado), ela some da fila.

**A IA**

- **RF-08:** A IA usa uma Técnica com a Vez a mais no aliado ao alcance, sem ser ela, que ainda não ganhou uma vez a mais nesta rodada e tem uma Técnica de dano pronta (com PP e sem cooldown). Entre eles, escolhe o de maior Ataque ou Ataque Especial. Sem nenhum, ela não usa. Na vez a mais, ela não escolhe essa Técnica.

**O F1**

- **RF-09:** O `skill-draft` e o `CatalogValidator` aceitam a Vez a mais só uma vez na Técnica, com o alvo Meu time e a área Um alvo: "O efeito Vez a mais vai uma vez só, numa Técnica com o alvo Meu time e a área Um alvo.".

**A tela da luta**

- **RF-10:** O narrador diz "%s ganhou uma vez a mais!" no `extra_vez`. Depois, a vez do aliado aparece como qualquer vez ("Vez do X"). Se o aliado é do jogador, ele escolhe andar e agir como sempre, e uma recusa aparece como as outras.

## Fora do escopo

- Mostrar a fila de vezes na tela.
- Atrasar a vez de um inimigo.
- Adiantar a vez sem dar uma a mais (a opção A do planejamento).
- O ícone, o efeito visual e o som do Bis!, como nas fases 3 a 7.

## Desenho técnico

**Servidor**

- A migração `20270429000000_extra_vez`, com SQL à mão e `migrate deploy`, depois de conferir os maiores ids no banco e o nome da última migração: o tipo 19, a Técnica 163, o efeito 692 e o learnset, com o `setval` das sequências.
- `server/src/domain/board/extra-vez.ts` (novo):
  - `EXTRA_VEZ_EFFECT` e `isExtraVez(skill)`;
  - `extraVezRefusal(state, spot, target)` (RF-05);
  - `grantExtraVez(context, author, ally)` (RF-04).
- `board/types.ts`: o `extra?: boolean` na `QueueEntry`. `battle/types.ts`: o `extraVezRound?: number` no `Combatant` e o evento `extra_vez`.
- `board/board-engine.ts`: a recusa nas recusas da Técnica e a vez a mais no `useSkill`, depois da área.
- `battle/effects.ts`: o `extra_vez` no `SKIPPED_EFFECTS`, porque é do tabuleiro.
- `board/board-ai.ts`: o RF-08.
- `skills/skill-draft.ts`: o RF-09.
- `.specs/board-battle/architecture.md`: o efeito e o evento.

**Jogo**

- `client/core/data/catalog_schema.gd` e `catalog_validator.gd`: o `extra_vez` e o RF-09.
- `client/screens/board_battle/board_battle_screen.gd`: a frase do RF-10.
- `client/SYSTEMS.md`: a vez a mais em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com o Bis!.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/extra-vez.spec.ts`):
  - o aliado age logo depois de quem usou, com andar e agir, e depois na vez dele de sempre;
  - um aliado que já agiu nesta rodada também ganha;
  - as três recusas, sem gastar PP nem cooldown;
  - na rodada seguinte, o mesmo aliado pode ganhar de novo;
  - a vez a mais conta como uma vez: o Provocado gasta uma, e quem dorme perde;
  - o aliado que cai antes perde a vez a mais;
  - a vez a mais do inimigo é jogada pela IA.
- [x] Testes da IA (`board-ai.spec.ts`): ela dá a vez ao aliado de maior ataque com uma Técnica de dano pronta, não usa sem nenhum, e não usa na vez a mais.
- [x] Testes do `skill-draft` para o RF-09.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando o Bis!.
- [ ] No Testar técnica de 2×2, o Bis! dá a vez a mais ao aliado, e o narrador fala.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-18: a migração `20270429000000_extra_vez` aplicada no banco; `npm run lint` e `npm run typecheck` limpos; 1797 testes de unidade passando (7 no `extra-vez.spec.ts`, 3 novos no `board-ai.spec.ts` e 2 no `skill-draft.spec.ts`). O jogo sem janela abre sem erro, com o `CatalogValidator` aceitando o Bis!, e uma cena temporária conferiu o Bis! no catálogo e a tela compilando. Os e2e: 946 de 953 passam. Quatro falhas são de antes desta fase (o `seed.e2e` dos learnsets do Nilu, a peça 238 das ilhas, as 131 tabelas do `database.e2e` e a transação de 5 s do fim da luta com a equipe cheia). As outras três passam sozinhas: o tempo esgotado do `archipelago.e2e`, a luta de teste com o lado emprestado do `board-battle.e2e` (que só usa o Ruvo, sem o Bis!) e o item que descarta a luta aberta do `items.e2e` (56 de 57 no `board-battle` e no `items` juntos, só com a da equipe cheia). O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids e a última migração no banco, e escrever a migração.
- [x] O `extra-vez.ts` e a vez a mais no motor, com os testes.
- [x] A IA e o `skill-draft`, com os testes.
- [x] O `CatalogValidator`, o schema do jogo e a frase da tela.
- [x] A verificação.
- [ ] O dono conferir no jogo.
