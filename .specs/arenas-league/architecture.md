# Arenas league: arquitetura

As regras novas moram no servidor, em funções puras com testes em `server/src/domain/arenas/`. O jogo só mostra o que vem pronto. Tudo o que é catálogo se edita pelo painel do Supabase.

## Dados

### Catálogo

Colunas novas em `arenas` (tabela da [auralis/05](../auralis/05-arenas.md)):

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `badge_slug` | texto | O símbolo: `res://assets/ui/badges/<slug>.png`, 32×32 |
| `badge_color` | texto | `#RRGGBB`, o fundo do símbolo no Estojo |
| `level_cap` | inteiro, nulo | De 1 a 100. Nulo é sem nível máximo |

Tabelas novas:

- **`arena_marks`** (`arena_id`, `ground_effect_id`, `count` de 1 a 12, chave nos dois ids): as marcas da regra da casa.
- **`difficulty_bands`** (`id`, `slug`, `name`, `min_ratio` decimal, `color` `#RRGGBB`): as faixas da avaliação. Começa com:

  | slug | name | min_ratio |
  | --- | --- | --- |
  | `easy` | Fácil | 1,25 |
  | `even` | Equilibrada | 0,95 |
  | `challenging` | Desafiadora | 0,80 |
  | `hard` | Difícil | 0,65 |
  | `very_hard` | Muito difícil | 0 |

- **`badge_milestones`** (`id`, `badges` único e maior que 0, `coins`, `item_id` nulo, `item_quantity` nulo): começa com 3, 6 e 9.
- **`leagues`** (`id`, `name`, `interior_id` FK `interiors`, `required_badges` com padrão 12): a sala da Liga. Começa vazia: o dono a cria depois de montar a sala.
- **`league_members`** (`league_id`, `position` de 1 a 5, `tamer_id` único): os 4 Guardiões (1 a 4) e o Campeão (5), Domadores de `tamers`.
- **`items.required_badges`** (inteiro, nulo): a Loja só vende o item com pelo menos tantas insígnias.
- **`tamer_xp_sources`** ganha a linha `league_champion`, paga na primeira vitória contra o Campeão.

Do catálogo do jogo (`GET /v1/catalog` e `catalog_schema.gd`) só mudam `items.required_badges` e a linha nova de `tamer_xp_sources`. `arenas`, `arena_marks`, `difficulty_bands`, `badge_milestones`, `leagues` e `league_members` ficam só no servidor, como `arenas` e `tamers` hoje: o jogo recebe o que precisa pelas rotas abaixo.

### Jogador

- **`player_arenas`** continua sendo a lista das insígnias. O número de insígnias é quantas linhas o jogador tem.
- **`player_badge_milestones`** (`player_id`, `milestone_id`, `granted_at`): os marcos já pagos.
- **`player_league_runs`** (`player_id` como chave, `league_id`, `next_position` de 1 a 5, `fighting`, `started_at`): a tentativa em andamento. É no máximo uma. O `fighting` fica ligado da luta da vez começada até o fim dela.
- **`player_league_wins`** (`id`, `player_id`, `league_id`, `won_at`, `team` em jsonb com `[{species_id, level}]` na ordem da equipe): o Hall da Fama. A primeira linha dá o título de Campeão.

## Regras puras

### `arenaDifficulty(player, master, efficacy, bands)`

1. Do lado do jogador, entram os Ecobeasts da equipe que não estão desmaiados. Ficam os N de maior soma de atributos, com N igual ao tamanho da equipe do Mestre.
2. A força de cada lado é a soma dos 6 atributos calculados no nível de cada um, pela mesma conta da luta.
3. A vantagem do jogador (`adv_p`) é a média, sobre cada par (um dele, um do Mestre), da maior eficácia de um Elemento dele contra os Elementos do Mestre. A do Mestre (`adv_m`) é a mesma conta ao contrário.
4. A razão é `força_p × (adv_p / adv_m) / força_m`.
5. A faixa é a de maior `min_ratio` que a razão alcança.
6. Sem nenhum Ecobeast de pé, a faixa é `very_hard`.

### `levelCapBlockers(team, cap)`

Os Ecobeasts da equipe acima do `cap`, desmaiados também. Com `cap` nulo, a lista é vazia.

### `arenaMarkCells(board, marks, random, slots)`

Espalha as marcas da `arena_marks` nas casas livres do tabuleiro, de preferência fora das casas de começo de todo formato e dos vizinhos delas (as `protectedKeys` do `biteBoard`). Num tabuleiro pequeno, onde isso não deixa casa, usa as vizinhas do começo desta luta (`slots`, o número de cada lado) e, por fim, qualquer casa menos as de começo. Cada marca nasce com `remaining` de 99 rodadas (`ARENA_MARK_TURNS`), na prática a luta inteira, e entra pelo `BoardOptions.marks` novo do `startBoardBattle`, que hoje começa com `marks: []`. Quando não cabem todas, entram as que cabem.

### `milestonesReached(before, after, milestones)`

Os marcos com `badges` maior que `before` e menor ou igual a `after`.

### `leagueStep(run, members, result)`

- Uma vitória sobe a `next_position`. A vitória contra o 5 termina a tentativa como Campeão.
- Uma derrota termina a tentativa.

## Rotas do jogador

- **`GET /v1/me/interiors/:id/gate`**: a placa da porta. Responde `{kind: 'arena' | 'league' | null, ...}`.
  - **Na Arena:**
    - o nome, `badge_slug`, `badge_color`, o formato (`size` do Mestre), `level_cap` e as marcas (`[{ground_effect_id, count}]`);
    - `locked`, pela ordem da ilha, e `won`;
    - `rating: {slug, name, color}`, contra o Mestre;
    - `blockers: [{creature_id, species_id, level}]`.
  - **Na Liga:**
    - o nome, `badges` e `required_badges`, `locked` (menos insígnias que o pedido);
    - `members` (a posição e o nome do NPC);
    - `run` (`next_position`) ou nulo;
    - `rating` contra o Campeão.
  - Para uma sala comum, `kind` é nulo.
- **`GET /v1/me/badges`**: o Estojo e o cartão da Liga.
  - `badges`, o número de insígnias.
  - `arenas`: na ordem do Arquipélago e, na ilha, pela `position`. Cada uma traz `id`, `name`, `badge_slug`, `badge_color`, a ilha, `won` e `rating`. As de ilha não aberta vêm com `name` e a ilha nulos.
  - `milestones`, com `granted`.
  - `league`: aberta ou não, `required_badges`, os `members`, o `run`, `rating`, `champion` (venceu alguma vez) e `wins` (o Hall da Fama).
- **`POST /v1/me/league/fight`**: começa a luta contra o membro da `next_position`, criando a tentativa se não houver. Usa o formato do Domador (`size`) e a resposta normal da luta, com `tamer.source: 'league'`.
  - Dá 409 "A Liga ainda está trancada." com menos insígnias que o pedido.
  - Dá 409 "Monte a Liga no painel antes." quando a Liga não existe ou não tem os 5.
  - Funciona do Hub ou da sala; o servidor não confere onde o jogador está.
- **`POST /v1/me/league/abandon`**: apaga a tentativa (o "Desistir").

## Mudanças nas rotas de hoje

- **`POST /v1/me/board-battle/island-tamer`** (`IslandTamersService.find` e `BoardBattleService.startIslandTamer`): com o NPC na sala de uma Arena, dá 409 "<Ecobeast> passa do nível máximo desta Arena (<cap>)." quando há um bloqueador, e começa a luta com as marcas da regra da casa. Um NPC que é membro da Liga dá 409 "Desafie a Liga pela placa." O jogo chama a rota da Liga para ele.
- **XP nas Arenas com nível máximo:** nas lutas da sala, quem chega ao `level_cap` para nele, com o XP no começo daquele nível.
- **Fim da luta (`BattleRecordsService.finish` e `IslandTamersService.victory`, que grava a insígnia hoje):**
  - Na vitória que dá uma insígnia, paga os marcos alcançados na mesma transação e responde `milestones: [{badges, coins, item_id, item_quantity}]`.
  - Na luta da Liga, aplica o `leagueStep` e responde `league: {next_position, champion}`.
  - Cada luta da Liga paga as moedas e o XP dos Ecobeasts como a de um Domador da ilha. O XP do Domador é o `island_tamer_win` na primeira vitória contra cada membro e o `island_tamer_rematch` nas outras, contadas em `player_tamer_wins`, e nunca o `tamer_win`.
  - Na vitória como Campeão, grava a `player_league_wins` com a equipe, toda vez, e paga o `league_champion` na primeira vez. Depois, a Liga pode ser jogada de novo.
  - A derrota na Liga apaga a tentativa e encerra a exploração (o `BoardBattleService.finish` ganha a fonte `league` junto da `map` e da `island`), e o jogo volta ao Hub.
- **Encerram a tentativa da Liga, apagando a `player_league_runs`:**
  - `POST /v1/me/heal`, que também é a cura da máquina;
  - `POST /v1/me/team/bring` e `POST /v1/me/team/store`;
  - as outras rotas que começam luta (selvagem, Domador do mapa e Domador da ilha).
  
  Entrar num mapa (`POST /v1/me/exploration`) não encerra.
  
  O jogo pergunta antes e zera a tentativa sozinho; as respostas não mudam.
- **A luta largada no meio conta como derrota:** se o `POST /v1/me/league/fight` acha a tentativa com o `fighting` ligado, a luta de antes não terminou (o app fechou ou ela expirou), e a Liga recomeça do 1. Enquanto o `fighting` está ligado, o Estojo, a placa e o `/v1/me` mostram a tentativa como acabada. O Desistir apaga também a luta da Liga guardada.
- **A luta que sobra não vale:** o fim da luta da Liga só mexe na tentativa (e só grava o Hall da Fama e paga o `league_champion`) se ela ainda existe, com o `fighting` ligado, na posição da luta (`leagueRunMatches`). Senão, a resposta traz `league: null`.
- **A tentativa no `/v1/me`:** o `PlayerDto` traz `league_run`, a luta da vez (1 a 5) ou nulo, que o jogo copia para o `Session.league_run` a cada leitura do jogador, para o aviso valer depois de reabrir o app.
- **A Loja:** o `PlayerDto` (`/v1/me`) ganha `badges`, o número de insígnias. A tela da Loja esconde os itens com `required_badges` acima dele, e `POST /v1/me/shop/buy` os recusa com 409 "Esse item pede N insígnias.".
- O texto "Emblema conquistado" vira "Insígnia conquistada".

## No jogo

- **Estojo de Insígnias:** uma aba nova "Insígnias" no Perfil. Ela tem:
  - a barra "N de 12 para a Liga";
  - a grade dos símbolos: o conquistado na cor, o que falta em silhueta com o nome e a avaliação, e o de ilha fechada em "???";
  - as 3 casas "???" das secretas;
  - os marcos, com o pago marcado.
- **A placa da porta:** tocar numa peça cuja sala é Arena ou Liga abre o `ArenaGatePanel` por cima de Explorar, no lugar de entrar direto. Ela tem:
  - o símbolo e o nome;
  - a regra (o formato, as marcas com os nomes do catálogo e o nível máximo);
  - a avaliação na cor da faixa;
  - os bloqueadores, se houver;
  - Entrar e Voltar.
  
  Ela traz Entrar desligado quando a sala está trancada ou tem bloqueador.
- **Na sala da Liga:** a sala ganha a placa "Luta N de 5" e o botão da Mochila. O NPC da vez luta depois da fala, pela rota da Liga, e os outros só falam. Sair no meio da tentativa não a encerra.
- **A Liga no Hub:** a opção Liga do menu do Explorar da Home abre a tela `league` com:
  - a barra de insígnias;
  - os 5 retratos, com o da vez marcado;
  - a avaliação;
  - a Mochila;
  - Desafiar, que abre a luta da vez, e Desistir.
  
  Trancada, ela mostra quantas insígnias faltam.
- **Os avisos:** com a tentativa em andamento (`Session.league_run`), curar, mexer no Santuário, ou começar outra luta pergunta antes: "Isso encerra a sua tentativa na Liga. Continuar?".
- **O fim da luta:**
  - "Insígnia conquistada: <Arena>!" e os marcos ("3 insígnias: +500 moedas");
  - na Liga, "Guardião 2 de 4 vencido";
  - no Campeão, "Você é Campeão da Liga!", com a volta à tela da Liga.
- **O Hall da Fama:** no Perfil, o título "Campeão da Liga" embaixo do nome e as equipes campeãs, com a data e os rostos.
- **Os símbolos:** `client/assets/ui/badges/make_badges.py` gera os primeiros, um por Elemento (14), em 32×32, mostrados em múltiplos inteiros com o filtro mais próximo.

## O que fica para quem constrói

- O lugar exato do botão Liga na Home e o desenho da tela `league`, dentro do estilo da Home.
- A quantidade de moedas e os itens dos marcos, e o XP do `league_champion`. O dono os ajusta no painel.
- A arte dos símbolos, dentro do padrão da item-icons.
