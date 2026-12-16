# 03. Os Primeiros passos no servidor

- **Status:** concluída em 2026-12-15; falta o dono revisar a lista no Supabase
- **Depende de:** [player-stats](../player-stats/) (os contadores), [auralis](../auralis/) (as missões de ilha e as Arenas), [competitive](../competitive/) (o time de batalha), [premium-currency](../premium-currency/) (as Pérolas e o histórico), [README](README.md) e [arquitetura](architecture.md) desta iniciativa

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. Os testes são do Vitest: o de unidade (`npm test`) e o e2e (`npm run test:e2e -- test/first-steps.e2e-spec.ts`). A migration é escrita à mão e aplicada com `npx prisma migrate deploy` (o `migrate dev` trava aqui). **Um commit só, no fim da fase**, com o tipo `feat`.

**Meta:** o catálogo dos Primeiros passos, o progresso de cada jogador e as rotas de ver e de pegar o presente. O jogo ainda não mostra nada: o cartão na Home e a pílula na tela de Missões são da fase 04.

**Arquitetura:** os Primeiros passos são conteúdo do servidor, como as missões de ilha. Eles moram no banco e se editam pelo Supabase, mas não entram no catálogo que o jogo baixa (`GET /v1/catalog`): o jogo recebe a lista pronta pelo `GET /v1/me/first-steps`. Uma função pura do domínio faz a conta do progresso; o `FirstStepsService` lê os números do jogador e entrega o presente numa transação.

**Stack:** NestJS, Prisma e Postgres (Supabase).

## Contexto

A [arquitetura](architecture.md#os-primeiros-passos-fases-03-e-04) já desenhou as tabelas e as rotas. Esta fase troca um ponto: as tabelas não entram no `catalog_schema.gd` nem no catálogo baixado, porque o jogo não precisa delas fora da rota do jogador. É o mesmo caminho das missões de ilha (`quests`), que também não são baixadas.

## Escopo

- `server/prisma/schema.prisma` e a migration `first_steps`: as 3 tabelas e as 5 linhas da lista do README.
- `server/src/domain/first-steps/first-steps.ts` e o `.spec.ts`: a conta do progresso.
- `server/src/first-steps/` (módulo novo): o controller, o service e os DTOs, registrado no `app.module.ts`.
- `server/test/first-steps.e2e-spec.ts`.
- `.specs/game-data/architecture.md` (as tabelas, na parte do estado do jogador) e a `architecture.md` desta iniciativa (o ponto que mudou).

## Fora do escopo

- O cliente (fase 04): o `Session`, o cartão e a pílula.
- A migration `tour_done` (fase 05).
- O XP do Domador nos presentes: os Primeiros passos dão só moedas, Pérolas e item.

## Global Constraints

- Os ids de `first_step_kinds` são fixos: `1 counter`, `2 quests_claimed`, `3 ranked_team`, `4 badges`. O CHECK do `counter_id` usa o id 1.
- As linhas do jogador só nascem quando ele tem o Marco `tutorial_concluido`. Antes disso, a lista vem vazia.
- O `base` guarda o valor no momento em que a linha nasce, para não contar o que veio antes. O `ranked_team` não usa `base`: conta o time de agora.
- O progresso vai de 0 até o `amount`, nunca passa.
- O presente se paga uma vez só, numa transação. As Pérolas passam pelo `changePearls`, com o motivo `grant`.
- Mensagens ao jogador em pt-BR. Sem segredos no repositório.

## Review Focus

- **Um passo novo que o dono põe no Supabase depois:** ele aparece para quem já tem a lista, com o `base` daquele momento (tarefa 3).
- **Duas chamadas ao mesmo tempo no pegar:** só uma paga (tarefa 3).
- **O contador com assunto** (`captures_by_element`): o valor é a soma de todas as linhas do contador (tarefa 2).
- **Um valor que caiu abaixo do `base`** (o time de batalha desmontado, um contador apagado à mão): o progresso fica em 0, sem número negativo (tarefa 2).
- **Um jogador sem Domador:** 409, como as outras rotas de `/v1/me` (tarefa 3).

## Requisitos

- **RF-01:** o `GET /v1/me/first-steps` devolve `{ steps: [...] }` em ordem de `position`, cada um com `id`, `title`, `amount`, `progress`, `coins`, `pearls`, `item_id`, `item_quantity` e `claimed`. Sem `tutorial_concluido`, `steps` vem vazio.
- **RF-02:** o `POST /v1/me/first-steps/:id/claim` entrega as moedas, as Pérolas e o item, marca o passo como pego e devolve `{ step, coins, pearls }`, com o passo atualizado e os saldos depois do presente. Antes da meta: 409 "Esse passo ainda não foi cumprido."; já pego: 409 "Esse presente já foi pego."; passo que não existe, ou o jogador sem a lista: 404 "Passo não encontrado."; `id` que não é inteiro: 400 com o mesmo texto.
- **RF-03:** as 5 linhas do README entram na migration: Capture 2 Ecobeasts (`captures`, 2, 3 Sementes de Vínculo), Conclua uma missão de Liora (missões entregues, 1, 150 moedas), Vença 3 Domadores (`wins_tamer`, 3, 2 Tônicos Leves), Monte seu time de batalha (time de batalha, 3, 200 moedas), Ganhe sua primeira insígnia (insígnias, 1, 10 Pérolas).

## Desenho técnico

### O banco

```
first_step_kinds   id (fixo), slug (único, ^[a-z_]{1,40}$)
first_steps        id, position (única, > 0), title (1 a 60), first_step_kind_id (FK, restrict),
                   counter_id (FK counters, restrict, nulo), amount (> 0),
                   coins (≥ 0, 0), pearls (≥ 0, 0), item_id (FK items, restrict, nulo), item_quantity (> 0, nulo)
                   CHECK (first_step_kind_id = 1) = (counter_id IS NOT NULL)
                   CHECK (item_id IS NULL) = (item_quantity IS NULL)
                   CHECK coins > 0 OR pearls > 0 OR item_id IS NOT NULL
player_first_steps player_id (FK players, cascade), first_step_id (FK, cascade), base (≥ 0, 0),
                   claimed_at (nulo); chave (player_id, first_step_id)
```

### O domínio

- `firstStepProgress(value: number, base: number, amount: number): number`, a conta `min(max(value − base, 0), amount)`.
- `usesBase(kind: FirstStepKind): boolean`, falso só no `ranked_team`.
- `FIRST_STEP_KINDS = { counter: 1, quests_claimed: 2, ranked_team: 3, badges: 4 } as const`.

### O serviço

- `FirstStepsService.list(userId)`: confere o Domador (409 "Crie seu Domador primeiro."), confere o Marco, cria as linhas que faltam (`createMany` com `skipDuplicates`, o `base` de cada uma pelo valor de agora) e devolve a lista.
- O valor de cada tipo: `counter`, a soma de `player_counters.value` do contador; `quests_claimed`, as `player_quests` com `claimed_at`; `ranked_team`, as `ranked_team_slots`; `badges`, as `player_arenas`.
- `FirstStepsService.claim(userId, id)`: confere a meta e paga numa transação interativa. O `updateMany` com `claimed_at: null` vem primeiro: com 0 linhas, a transação para com o 409 de já pego, e nada se paga duas vezes.

## Tarefas

### Tarefa 1: as tabelas e a lista

- [x] Escrever no `schema.prisma` os modelos `FirstStepKind`, `FirstStep` e `PlayerFirstStep`, com as relações nos modelos `Player`, `Counter` e `Item`.
- [x] Ver o SQL pelo `migrate diff` e escrever `prisma/migrations/20270422000000_first_steps/migration.sql`, com os CHECK, os 4 tipos e as 5 linhas (os itens e os contadores achados pelo `slug`).
- [x] `npx prisma migrate deploy`, o `migrate diff` vazio e o `npm run db:generate`.

### Tarefa 2: a conta do progresso

- [x] Escrever o `first-steps.spec.ts`: dentro da meta, acima dela (para no `amount`), abaixo do `base` (0), e o `usesBase`. Ver falhar.
- [x] Escrever o `first-steps.ts`. Ver passar.

### Tarefa 3: as rotas

- [x] Escrever o `first-steps.e2e-spec.ts`: sem token, 401; sem Domador, 409; sem o Marco, a lista vazia; com o Marco, os 5 passos em ordem e o que veio antes fora da conta (2 capturas antes do Marco, 1 depois, dá 1/2); um passo novo depois ganha o `base` dele; o time de batalha conta o de agora; o pegar antes da meta dá 409; depois da meta, paga as moedas, o item e as Pérolas (com a linha no histórico) uma vez só; a segunda vez dá 409; duas chamadas juntas pagam uma vez; o passo que não existe dá 404, e o `id` que não é inteiro, 400; a rota aparece nos docs. Ver falhar.
- [x] Escrever o módulo, o service, o controller e os DTOs, com os docs do Swagger. Ver passar.

### Tarefa 4: conferir tudo e commitar

- [x] `npm test`, `npx oxlint src/ test/`, `npx tsc --noEmit` e o e2e novo.
- [x] As tabelas na `.specs/game-data/architecture.md`, o ponto que mudou na `architecture.md` da iniciativa, a seção "Como ficou", o status no README e o parágrafo no `.specs/history.md`.
- [x] Commit: `feat: os Primeiros passos no servidor (hub-tour 03)`.

## Critérios de aceite

- [x] As 3 tabelas, com os CHECK, e as 5 linhas no banco.
- [x] O `GET` e o `POST` como no RF-01 e no RF-02, com os docs.
- [x] O presente pago uma vez só.

## Verificação

- **Servidor:** o `first-steps.spec.ts`, o `first-steps.e2e-spec.ts`, o `npm test` inteiro e o `migrate diff` vazio.

## Como ficou

- **Arquivos:** a migration `20270422000000_first_steps` (as 3 tabelas, os CHECK, os 4 tipos e as 5 linhas), os modelos `FirstStepKind`, `FirstStep` e `PlayerFirstStep`, a conta em `server/src/domain/first-steps/first-steps.ts` e o módulo `server/src/first-steps/` (o `FirstStepsService`, o controller com a tag "Primeiros passos" e os DTOs).
- **O que divergiu, e por quê:**
  - As tabelas não entram no catálogo baixado nem no `catalog_schema.gd`, como as missões de ilha: o jogo só precisa da lista pronta da rota. A arquitetura da iniciativa e a `.specs/game-data/architecture.md` dizem isso agora.
  - O presente das Pérolas usa o motivo `grant`, que já existia, sem um motivo novo no histórico.
  - Um passo que o dono põe depois só ganha a linha do jogador na próxima vez que a lista é lida; até lá, o pegar dele dá 404. O jogo lê a lista antes de mostrar o botão de pegar.
- **Conferido:** o `first-steps.spec.ts` (4 casos, falhando antes); o `first-steps.e2e-spec.ts` (10 casos, falhando antes): a lista vazia sem o Marco, a ordem, o que veio antes fora da conta, o progresso parando na meta e voltando a 0 abaixo do `base`, o contador com assunto somando as linhas, o passo novo com o `base` dele, o time de batalha, o pegar recusado antes da meta, o presente com o item e a linha das Pérolas pago uma vez, as duas chamadas juntas pagando uma vez, o 404, o 400 e os docs; o `npm test` inteiro (1691), o `oxlint`, o `tsc` e o `migrate diff` vazio.
- **Para depois:** o e2e não cobre a leitura das missões entregues e das insígnias (`quests_claimed` e `badges`), que pedem uma ilha com missão ou Arena; são duas contagens diretas, as mesmas que o Perfil e o estojo de insígnias já usam.
