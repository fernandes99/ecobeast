# hostile-creatures

Os Ecobeasts hostis de Explorar: um selvagem de uma espécie marcada como hostil percebe o Domador por perto, avisa com um "!" e, se o Domador não se afastar, vai atrás dele. Se encostar, começa a luta contra ele. Se o Domador correr e abrir distância, o Ecobeast mostra um "?", desiste e volta para o lugar dele.

## Contexto

Em 2026-12-06, o dono pediu: "no explorar alguns ecos vão avançar no player, serão ecos hostis". Nas palavras dele, o motivo é "trazer mais complexidade e diversidade no explorar". A luta pode ser evitada: "se o player correr e se afastar aparece um '?' no eco e ele desiste e volta".

O que já existe e os hostis usam:

- **Os selvagens do mapa.** O servidor sorteia cada selvagem num hexágono (o spawn, com `id`, `species_id`, `q` e `r`) e guarda na memória da exploração (`server/src/exploration/exploration.store.ts`). No jogo, cada um vira um `MapCreature` (`res://domain/models/map_creature.gd`), e o sprite (`CreatureSprite`, um `WanderingSprite`) só passeia dentro do próprio hexágono (`wander_in`). Os sprites só existem a até `CREATURE_RADIUS` hexágonos do Domador (16, ou mais com o zoom afastado) (`_refresh_wild_sprites`, em `res://screens/exploration/exploration_screen.gd`).
- **A luta selvagem.** Ela só começa pelo botão Procurar (`_search`), com o Domador no hexágono do Ecobeast ou na água vizinha. O jogo chama `POST /v1/me/board-battle/wild` com a posição do Domador. O servidor confere o passo (`confirmPosition`: no máximo 1 hexágono a cada `MIN_STEP_MS`, 300 ms) e tira um spawn daquele hexágono, sorteado entre os que estão nele, recusando com `TAMER_WAITING` se um Domador NPC estiver ali (`takeSpawn`, em `server/src/battle/battle-records.service.ts`). Com o Ecobeast na água vizinha, o jogo manda o hexágono do Ecobeast, não o do Domador. Toda luta selvagem passa antes pelo `LeagueGuard.confirm`, que pergunta se o jogador quer encerrar a tentativa da Liga aberta.
- **Os Domadores NPC.** Pisar no hexágono de um Domador trava o mapa e abre a luta obrigatória (`_challenge`). É o modelo mais próximo de "o mapa vem até você", mas sem perseguição nem fuga.
- **O "!" das missões.** O `QuestMarker` (`res://ui/components/quest_marker.gd`) desenha um "!" em pixel art por código, subindo e descendo 1 pixel, em cima do NPC com missão.
- **O caminho no mapa.** O `ExplorationMap.path_to_any` acha o caminho entre hexágonos desviando dos bloqueios, e o `NpcSprite.walk_to` anda um NPC até um hexágono. O `walk_to` existe só no `NpcSprite`, que herda do `CreatureSprite`; o selvagem é um `CreatureSprite` e não tem esse método.
- **A velocidade do Domador.** No toque, ele anda a `WalkRoute.WALK_SPEED` (130); no joystick, a `WALK_SPEED × inclinação do joystick` (`_steer`). O passeio dos selvagens anda a 18.
- **O catálogo editável.** As colunas de `species` (como `capture_rate`) mudam pelo painel do Supabase e chegam ao jogo pelo `GET /v1/catalog`.

## Objetivos

1. Marcar uma espécie como hostil por uma coluna no catálogo, editável no painel do Supabase.
2. O selvagem hostil percebe o Domador a até 3 hexágonos e mostra um "!" amarelo por 3 segundos.
3. Se o Domador continua ao alcance quando os 3 segundos acabam, o "!" fica vermelho e o Ecobeast persegue o Domador pelo mapa.
4. Se o Ecobeast encosta no Domador, começa a mesma luta selvagem de hoje contra ele.
5. Se o Domador abre distância, o Ecobeast mostra um "?", desiste, volta para o hexágono dele e fica um tempo sem perceber ninguém.

## Anti-objetivos

- **Uma luta impossível de evitar.** O hostil é mais lento que o Domador, então correr sempre funciona.
- **Uma regra nova de luta.** Quem é alcançado entra na luta selvagem de sempre, com fuga e Esfera, sem vantagem para nenhum lado.
- **O hostil dar outra perseguição logo em seguida.** Depois de desistir, ele fica um tempo sem perceber ninguém.
- **O Temperamento, a hora do dia ou a vantagem na luta mudarem o comportamento.** O dono recusou essas ideias.

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| Alguns selvagens perseguem o Domador e, se encostam, começam a luta | "Trazer mais complexidade e diversidade no explorar" |
| Um "!" aparece por uns 3 segundos quando ele percebe o Domador e fica vermelho quando a perseguição começa | Pedido do dono |
| A luta pode ser evitada: o Domador que corre e se afasta vê um "?" no Ecobeast, que desiste e volta | Pedido do dono |
| Quem é hostil é decidido por uma coluna em cada espécie, `hostile` | Pedido do dono |
| Sem vantagem na luta, sem mudar com a hora e sem reação por Temperamento | O dono recusou essas sugestões |
| A perseguição acontece no jogo, e o servidor confere na hora da luta | Escolhido pelo dono entre os caminhos propostos (abaixo) |
| O hostil que mora na água persegue só pela água: nada pelos hexágonos de água ligados ao dele e só alcança o Domador que está na margem, num hexágono de terra vizinho ao dele | Escolhido pelo dono ("Persegue pela água") em vez de sair da água e correr em terra |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase). Os números são _a revisar_:

| Decisão | Motivo |
| --- | --- |
| `species.hostile`, booleano, padrão `false`, sem nenhuma espécie marcada na migration | O dono escolhe quem é hostil pelo painel, como faz com o `capture_rate` |
| A coluna vale só para os selvagens do mapa: os Ecobeasts do jogador e as equipes dos Domadores não mudam | É um comportamento de Explorar |
| Vale no mapa sorteado e nas ilhas, inclusive em Liora | A coluna é da espécie, não do lugar. Para tirar os hostis de um lugar, basta não pôr espécies hostis nas áreas dele |
| Visão: 3 hexágonos, contados pelo `ExplorationMap.distance` entre o hexágono do Ecobeast e o do Domador | A névoa some a até 4 hexágonos, então o Ecobeast que percebe o Domador já está à vista |
| A visão não é bloqueada por paredes nem por peças | Mais simples. Paredes e água bloqueiam só o caminho |
| O "!" amarelo dura 3 segundos. Se o Domador sai da visão nesse tempo, o "!" some sem "?", e o Ecobeast volta a passear | O aviso serve para o jogador ter tempo de se afastar |
| Na perseguição, o Ecobeast anda a 80% de `WalkRoute.WALK_SPEED`, um número fixo. Com o joystick pouco inclinado, o Domador anda mais devagar que isso e pode ser alcançado | Correr, no toque ou com o joystick todo inclinado, sempre funciona. Andar devagar perto de um hostil é escolha do jogador |
| O caminho é refeito a cada vez que o Domador muda de hexágono, pelo `path_to_any`, desviando dos bloqueios como os NPCs. O andar por um caminho (hoje o `walk_to` do `NpcSprite`) desce para o `CreatureSprite` ou ganha uma classe própria do hostil, à escolha de quem implementa | O selvagem é um `CreatureSprite`, sem `walk_to` |
| O hostil da água percebe com a mesma visão de 3 hexágonos, e o caminho dele só passa por hexágonos de água (rasa ou funda). Se o Domador não está ao lado de nenhuma água ligada à dele, ele vai até a água mais perto do Domador e espera lá, com o "!" vermelho, até desistir pela distância ou pela coleira. Na luta, o jogo manda a posição do Domador | Ele não pisa em terra, e a desistência continua igual à dos outros |
| O hostil não percebe um Domador sem equipe (o mesmo `_has_team` do Procurar). Se o servidor recusar a luta por qualquer motivo (como a equipe toda caída), o jogo mostra a mensagem, e o hostil desiste com o "?" | O servidor recusaria a luta, e o jogador não fica preso a um Ecobeast colado nele |
| Se o hostil encosta com uma tentativa da Liga aberta, o `LeagueGuard` pergunta como hoje. Se o jogador recusa, o hostil mostra o "?", desiste e descansa, como na desistência | O jogador não perde a tentativa sem querer, nem cai num laço de encostar e recusar |
| Desiste com o Domador a mais de 5 hexágonos dele, ou ao chegar a 6 hexágonos do hexágono de casa | A coleira impede o Ecobeast de atravessar o mapa atrás de alguém |
| Desistir: "?" por 1,5 segundo, depois anda de volta para o hexágono de casa, na velocidade normal do passeio. No caminho e por 8 segundos depois de chegar, não percebe ninguém | Evita emendar uma perseguição na outra |
| Encostar é o Ecobeast chegar ao hexágono do Domador, ou a um vizinho com os pés a menos de meio hexágono dele | Igual ao alcance do Procurar na água |
| Encostou: o jogo para o Domador e chama `POST /v1/me/board-battle/wild` com a posição do Domador e o `spawn_id` do hostil | A luta de sempre, com a mesma entrada (`BattleIntro`) e a música de selvagem |
| O servidor aceita um `spawn_id` hostil com o Domador a até 7 hexágonos (a coleira + 1) do hexágono de casa do spawn. O spawn é tirado pelo id (um caminho novo ao lado do `takeSpawn`, sem o `isAt` e sem o `TAMER_WAITING`), depois do `confirmPosition` com a posição do Domador | O servidor não simula a corrida, mas não deixa puxar um hostil de longe. Puxar de perto não dá vantagem: o jogador poderia ir até ele a pé |
| Sem `spawn_id`, a rota não muda (o Procurar continua igual, também contra um hostil parado no hexágono dele) | Nada do que existe quebra |
| A perseguição pausa (o Ecobeast fica parado, o "!" continua) com conversa, caixa de fala, menu, mapa grande, cena da história e desafio de Domador NPC | O jogador não é pego enquanto não pode andar |
| Ao entrar numa sala, num prédio, ou ao viajar, quem perseguia desiste na hora, sem "?" | A cena de Explorar sai da tela |
| Com mais de um hostil atrás do Domador, cada um persegue sozinho, e o primeiro que encosta abre a luta. Os outros desistem | Uma luta por vez |
| Depois da luta, o hostil enfrentado já saiu do mapa (como hoje). Os outros recomeçam a passear em casa | O mapa volta ao normal |
| Os ícones "!" amarelo, "!" vermelho e "?" são desenhados por código, como o `QuestMarker`. Antes de entrar no jogo, passam por uma prévia renderizada mandada ao dono | O dono pede prévia antes de mudar a interface |
| O Debug de Explorar (F4) ganha, na aba Spawn, uma chave para desligar os hostis e uma linha para pôr um hostil perto do Domador | Testar sem depender do sorteio |
| Os números (visão, aviso, velocidade, coleira, descanso) ficam numa constante do jogo, e a coleira da conferência numa constante do servidor (`server/src/domain/exploration/hostile.ts`) | A corrida é só visual. O único número que o servidor precisa é o da conferência |

### Os caminhos considerados

| Caminho | Como seria | Por que sim ou não |
| --- | --- | --- |
| **A perseguição no jogo, conferida pelo servidor** (o escolhido) | O jogo cuida da visão, dos ícones e da corrida. Ao encostar, pede a luta com o `spawn_id`, e o servidor aceita dentro da coleira | É barato e a corrida fica suave. Usa o `confirmPosition` e o `takeSpawn` que já existem |
| A perseguição simulada no servidor | O servidor moveria o Ecobeast a cada passo do Domador | O servidor não tem relógio de jogo em tempo real. Seria muito trabalho para impedir uma trapaça que não dá vantagem |
| O hostil pula no Domador sem sair do hexágono, como os Domadores NPC | Pisar perto abriria a luta | Some com a perseguição e com a fuga, que são o centro da ideia |

## Fora do escopo

- O Temperamento, a hora ou o tempo mudarem a visão ou a reação.
- Vantagem na luta para quem alcança ou para quem chega por trás.
- Ecobeasts que fogem do Domador ou que o seguem sem atacar.
- Hostis nas salas dos interiores.
- Som na perseguição. O som do aviso entrou depois, a pedido do dono ([04](04-hostile-sounds.md)), e o barulho dos selvagens (`CreatureNoise`) continua como está.
- Marcar espécies como hostis na migration. Quem marca é o dono, pelo painel.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-hostile-rules](01-hostile-rules.md) | O servidor: a coluna `species.hostile` no catálogo e o `spawn_id` do hostil em `POST /v1/me/board-battle/wild`, com a conferência da coleira | concluída |
| [02-hostile-icons](02-hostile-icons.md) | O jogo: o "!" amarelo, o "!" vermelho e o "?" em pixel art, com a prévia aprovada pelo dono | concluída (aprovada pelo dono em 2026-12-07) |
| [03-hostile-chase](03-hostile-chase.md) | O jogo: a visão, o aviso, a perseguição, a desistência, a volta, a luta ao encostar, as pausas e o Debug de Explorar | concluída (conferida pelo dono no jogo em 2026-12-07) |
| [04-hostile-sounds](04-hostile-sounds.md) | O jogo: o "fuiip!" do alerta e o grito do Ecobeast quando o "!" amarelo aparece | concluída (falta o dono ouvir no jogo) |
