# Servidor

A API do Ecobeast: **NestJS 12 + Prisma 7** sobre o Postgres do Supabase, em TypeScript (ESM). As regras gerais (specs, vocabulário, servidor como autoridade) estão no `CLAUDE.md` da raiz. O desenho está em `.specs/backend-api/` (`README.md` e `architecture.md`).

## Estrutura

```
server/
  prisma/schema.prisma   o único arquivo que descreve o banco
  prisma/migrations/     geradas a partir do schema.prisma
  prisma.config.ts       caminho do schema e URL das migrations (DIRECT_URL)
  src/main.ts            inicia o Nest; src/app.setup.ts monta prefixo e docs (usado também nos testes)
  src/config/            leitura e validação do .env
  src/prisma/            PrismaService (global)
  src/health/            GET /health
  src/auth/              login com Google (Supabase Auth), AuthGuard e @CurrentUser()
  src/player/            o Domador do usuário logado (/v1/me), que pode nascer sem nome e ganhá-lo uma vez (PUT /v1/me/name), e a conferência da aparência (appearance-check.ts), que os NPCs pessoas também usam
  src/battle/            o que toda luta usa: o BattleStore (a luta na memória), a leitura da equipe e a gravação do fim
  src/board-battle/      a luta no tabuleiro do usuário logado (/v1/me/board-battle) e a Liga (o LeagueController, /v1/me/league/fight e /abandon, com a tentativa em player_league_runs encerrada pela cura, pelo Santuário e por outra luta)
  src/exploration/       o mapa de exploração do usuário logado (/v1/me/exploration), sorteado ou de uma ilha publicada, com os Ecobeasts e os Domadores NPC guardados na memória, e o teleporte de depuração (PUT /v1/me/exploration/position, só para quem está em MAP_EDITOR_USER_IDS); e as paisagens da apresentação do mapa sorteado (GET /v1/explore-intro, o ExploreIntroService, explore-intro/01), mapas do gerador por seeds fixas recortados numa janela, guardados na memória, com as regras em src/domain/exploration/map-showcase.ts e a busca das seeds em map-showcase-search.spec.ts (só com SHOWCASE_SEARCH=1)
  src/inventory/         a Loja e a Mochila do usuário logado (/v1/me/shop e /v1/me/items)
  src/team/              a equipe e o Santuário do usuário logado (/v1/me/team e /v1/me/storage)
  src/codex/             o Bestiário do usuário logado (/v1/me/codex) e o CodexService, que as lutas, a Evolução e o inicial usam para registrar visto e capturado
  src/editor/            os editores (/v1/editor): ilhas em rascunho e publicadas (e a ilha casa, PUT /v1/editor/islands/:id/home), o gerador de mapas, as Técnicas do F1 (/v1/editor/skills), as missões das ilhas (/v1/editor/islands/:id/quests e /v1/editor/quests/:id, auralis/07), os NPCs do catálogo (criar, editar e apagar, /v1/editor/npcs e /v1/editor/npcs/:id, island-npcs/04, com as regras em src/domain/npcs/), a aparência dos NPCs pessoas (/v1/editor/npcs/:id/appearance), a voz dos NPCs (/v1/editor/npcs/:id/voice), os Domadores fixos das ilhas (/v1/editor/tamers/:npcId e /v1/editor/islands/:id/tamers, npc-fixed-teams/01, com a regra da equipe em src/domain/tamers/tamer-team.ts), a Arena ou a Liga de uma sala na ilha (/v1/editor/islands/:id/venues/:interiorId, o VenuesEditorService, arena-editor/01, com as regras do formulário em src/domain/arenas/venue.ts) e as salas dos interiores (/v1/editor/interiors), só para quem está em MAP_EDITOR_USER_IDS
  src/interiors/         a sala de um interior para o jogo (GET /v1/interiors/:id) e o InteriorsService, que o editor também usa; as regras da sala moram em src/domain/interiors/
  src/islands/           as ilhas publicadas para o jogador (/v1/me/islands) e o IslandsService, que lê uma versão de ilha para o editor e para a exploração numa ilha, e os hexágonos que cada Domador já descobriu nelas (/v1/me/islands/:id/discoveries, o DiscoveriesService), e o Arquipélago Auralis (/v1/me/archipelago, o ArchipelagoService): a ordem das ilhas, as que o Domador abriu e a entrada recusada numa trancada; e os Domadores fixos das ilhas e as Arenas (o IslandTamersService, com a luta em POST /v1/me/board-battle/island-tamer, a Arena trancada, o emblema e a ilha seguinte aberta na vitória); a ilha completa (os Domadores, as Arenas e as missões) mora no IslandCompletionService, que a vitória e a entrega da missão usam; as regras moram em src/domain/islands/archipelago.ts; as insígnias e a Liga (o ArenasService, arenas-league): o Estojo em GET /v1/me/badges, com os marcos e o Hall da Fama, e a placa da porta de uma Arena ou da Liga em GET /v1/me/interiors/:id/gate, com a regra da casa e a avaliação; as regras moram em src/domain/arenas/ (insígnias, marcos, nível máximo, marcas da Arena, avaliação de dificuldade e o leagueStep)
  src/ground-items/      os itens no chão das ilhas (auralis/09): os que o Domador ainda pode pegar, na entrada da ilha (`ground_items`), e a coleta ao pisar (POST /v1/me/ground-items/pick), com o "só uma vez" em `player_ground_items` e o "volta a cada entrada" na memória da exploração, e o item que pede uma missão da ilha (`island_ground_items.quest_id`, auralis/12), recusado na coleta sem ela aceita e não entregue; as regras moram em src/domain/islands/ground-items.ts
  src/quests/            as missões das ilhas (auralis/06), de 10 tipos base (`quest_types`; o 10, "Encontre X item", soma todo item ganho pelo `itemQuestWrite` de src/quests/item-quests.ts, chamado pela Loja, pela entrega de missão, pelo nível do Domador e pelo chão): a conversa com o NPC que oferece, mostra o progresso e entrega, com as conversas escritas de cada missão (POST /v1/me/quests/talk, auralis/10, e o aceitar em POST /v1/me/quests/accept; as regras da conversa em src/domain/quests/quest-dialogue.ts), o lugar alcançado (POST /v1/me/quests/reach), a lista das aceitas e não entregues das ilhas publicadas para o quadro de Explorar (GET /v1/me/quests, explore-hud/01, com o progresso curto do `progressShort`), o progresso pelo fim da luta (`battleWrites`, no BattleRecordsService) e pelo sinal de cada minuto (`stayWrite`, no CountersService) e os `quest_places` da exploração; as regras moram em src/domain/quests/quests.ts. Uma missão nova é uma linha em `quests` (receitas na spec)
  src/tamer-level/       o nível do Domador (TamerLevelService): o catálogo da curva e das fontes e o award, que devolve as escritas do XP, do nível e das recompensas para a transação de quem chama; as regras moram em src/domain/progression/tamer-level.ts
  src/energy/            a energia do Domador (o EnergyService, energy): a leitura com o tempo que passou, a conferência e o gasto do começo das lutas selvagens e de Domador NPC (o BoardBattleService) e do Explorar, a recarga com Pérolas e o saldo de teste (as rotas ficam no PlayerController: POST /v1/me/energy/refill e /v1/me/debug/energy); a conta pura mora em src/domain/energy/energy.ts, e os números no catálogo energy_rules
  src/ranked/            o competitivo (competitive): a Glória e o time de batalha (GET /v1/me/ranked e PUT /v1/me/ranked/team), a busca com o Domador sombra (POST /v1/me/ranked/match), o Desistir (POST /v1/me/ranked/forfeit) e o histórico (GET /v1/me/ranked/history), no RankedService, que a luta competitiva (POST /v1/me/board-battle/ranked) usa para montar os lados e gravar o fim; a soma dos níveis do time, que a busca usa, é refeita pelo refreshTeamLevelSum (team-level.ts) em todo caminho que muda o nível de um Ecobeast; as regras moram em src/domain/ranked/glory.ts e as divisões (o `divisionOf` sobre o catálogo `ranked_divisions`, ranked-ladder/01, que dá o degrau e quanto a derrota tira) em src/domain/ranked/division.ts
  src/story/             os Marcos da história do usuário logado (/v1/me/story/marks), guardados sem significado: o roteiro mora no jogo
  src/world-clock/       a hora do mundo (GET /v1/world-clock, sem login); a conta mora em src/domain/world-clock/
  src/weather/           o tempo do mundo (GET /v1/world-weather, sem login) e o WeatherService, que a luta de Explorar usa para prender o tempo no começo; a conta e a tradução pelo bioma e pela noite moram em src/domain/weather/
  src/common/            peças compartilhadas pelas rotas
  src/catalog/           um módulo por recurso do catálogo
  src/domain/            regras puras de jogo (sem Nest nem Prisma)
  src/generated/         cliente do Prisma (gerado, fora do git)
  test/                  testes e2e (*.e2e-spec.ts)
```

## Regras

- **Banco:** `prisma/schema.prisma` é o único lugar onde tabelas, colunas, chaves, índices e relações nascem e mudam (`npm run db:migrate`). A única exceção são as restrições `CHECK`, escritas à mão no SQL da migration (criada com `--create-only`) e comentadas no campo com `/// CHECK <faixa> (migration <nome>)`. Nunca altere tabela pelo painel do Supabase.
- **Schema `ecobeasts`:** todo modelo tem `@@schema("ecobeasts")`. Nada no `public`, nem o histórico de migrations (o `prisma.config.ts` força `schema=ecobeasts` na URL da CLI). A API automática do Supabase não pode enxergar as tabelas.
- **Nomes:** no banco, tabelas no plural e colunas em `snake_case` (iguais às de `.specs/game-data/architecture.md`). No Prisma, modelo em `PascalCase` singular e campo em `camelCase`, com `@@map` e `@map`. A conversão de nome é sempre mecânica.
- **Respostas** em `snake_case`, com `name` e `description` em pt-BR. Mensagens de erro em pt-BR.
- **Rotas** sob `/v1` (menos `/health`, `/docs` e as páginas do navegador `/auth/google/go` e `/auth/google/callback`). Toda rota documentada no OpenAPI, com descrição em pt-BR.
- **Regras de jogo** ficam em `src/domain/`, como funções puras sem Nest, Prisma nem I/O, porque são a autoridade do jogo e precisam de testes de unidade.
- **Sessão:** rotas do jogador usam `@UseGuards(AuthGuard)`, `@ApiBearerAuth()` e `@CurrentUser()` (o `sub` do token do Supabase). O servidor fala com o Supabase Auth só pela API REST (`SupabaseAuthClient`); a chave secreta do Supabase não é usada.
- **Testes:** Vitest + supertest. Os e2e rodam contra o banco do `.env` e só leem dados, ou desfazem o que escrevem. O Supabase Auth dos e2e é sempre um dublê (`SUPABASE_URL` falso no `vitest.config.e2e.ts`), e os tokens são assinados por `test/support/tokens.ts`. Antes de cada rodada, o `test/support/cleanup.ts` (o `globalSetup`) apaga os jogadores sem conta em `auth.users` criados há mais de 1 hora, que uma rodada interrompida deixou para trás. Eles não conferem valores de balanceamento, que o dono muda no painel. Um e2e que grava no catálogo entra no grupo `e2e-catalog-writers` do `vitest.config.e2e.ts`, que roda depois dos outros. `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam antes de cada commit.
- **Segredos** só no `.env` (fora do git). O `.env.example` tem só nomes e valores de exemplo.
- Imports relativos com extensão `.js` (ESM com `nodenext`).

## Comandos

Da pasta `server/`:

```bash
npm run start:dev      # API em http://localhost:3100, docs em /docs
npm run db:migrate     # nova migration a partir do schema.prisma (e regenera src/generated/)
npm run db:generate    # regenera src/generated/
npm run db:seed        # carga inicial do catálogo
npm run lint && npm run typecheck && npm test && npm run test:e2e
```
