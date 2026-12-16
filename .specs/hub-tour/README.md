# Tour do Hub

A segunda parte do tutorial, de novo com a **Lupa**. O jogador sai da luta do [tutorial](../tutorial/), cai na Home, e ela leva ele pela mão: a Loja, onde ele compra as primeiras Sementes de verdade; a Batalha, onde ela conta do competitivo; o Explorar e o Arquipélago Auralis, onde ela explica como o jogo avança; e Liora, onde o tour acaba com a primeira missão aceita e um convite para explorar a ilha. Depois disso, os **Primeiros passos**, uma lista curta de metas com presente, continuam guiando o jogador de leve.

- **Status:** aprovada (pelo dono em 2026-12-14)
- **Depende de:** [tutorial](../tutorial/) (a Lupa, o escurecer, a mãozinha e o diretor), [auralis](../auralis/) (o Arquipélago, as missões das ilhas e as Arenas), [hub-start](../hub-start/) (a Home, a Loja, as Missões e o Explorar azuis), [competitive](../competitive/) (a Batalha e a Glória), [player-stats](../player-stats/) (os contadores), [quest-markers](../quest-markers/) (o "!" do NPC com missão)

## Contexto

Em 2026-12-14, o dono pediu: "fizemos toda introdução e tutorial no inicio. Agora eu quero ter um tutorial dentro do menu, inicialmente eu quero que ele mostre a loja e o competitivo, e depois eu quero que ele vá em explorar para Liora, e mostre também que para desbloquear novas ilhas e novos ecobeasts será necessário realizar as missões e ganhar as arenas daquele mapa, para ai sim, desbloquear novas ilhas e também novos ecobeasts, biomas e segredos na exploração livre." E o porquê: "o objetivo aqui é mostrar para o jogador o objetivo do jogo e como fazer para ele crescer no game e também mostrar um pouco de tudo que tem no jogo de forma suave."

Hoje o jogador sai da luta do tutorial, ouve a despedida da Lupa ("Agora é com você...") e cai na Home sem saber para onde ir: não sabe que precisa de Sementes, que a jornada é o Arquipélago, nem que as ilhas abrem por missões e Arenas.

O que o jogo já tem e esta iniciativa usa:

- **O diretor do tutorial** (`client/screens/board_battle/tutorial_director.gd`), com o escurecer de buraco (`TutorialSpotlight`), a mãozinha (`assets/ui/tutorial/hand.png`), a fala da Lupa com o busto (`TamerGreetingPanel` e `Lupa`), o toque travado e o Pular (`TutorialSkip`). Ele só funciona dentro da tela da luta, com a gravação.
- **Os Marcos** (`POST /v1/me/story/marks`, `Player.story_marks`), que guardam o que o jogador já viu, como o `tutorial_concluido`.
- **O jogador novo começa com 1.000 moedas** (`START_COINS` em `server/src/player/player.service.ts`), o bastante para a primeira compra.
- **O Arquipélago** (`archipelago`): os cartões das ilhas abertas, da próxima (trancada, com o nome) e das escondidas. A tela ainda está no tema escuro antigo e **não mostra o que falta** na ilha da vez; o servidor já calcula as condições (`server/src/domain/islands/archipelago.ts`), mas não as manda.
- **O "!" em cima do NPC com missão** (`QuestMarker`), pelos NPCs com oferta em `GET /v1/me/quests` (`offers`). A Lupa aponta "o NPC com o !", sem NPC fixo no código.

## Objetivos

1. O jogador sai do tour sabendo a meta do jogo: abrir as ilhas do Arquipélago, uma a uma, cumprindo as missões, vencendo os Domadores e ganhando as Arenas de cada uma, e que cada ilha aberta traz Ecobeasts, biomas e segredos novos nas Ilhas Errantes.
2. O jogador sai do tour com as primeiras Sementes na Mochila e a primeira missão de Liora aceita: algo concreto para fazer agora.
3. O jogador conhece a Loja e a Batalha, e sabe que o competitivo pede um time de 3, que ele monta capturando na aventura.
4. Os Primeiros passos dão as próximas metas, com presente, sem travar nada.
5. Tudo o que o jogador faz no tour é de verdade e passa pelo servidor, como em qualquer outra hora.

## Não objetivos

- Ensinar o Refúgio, a Mochila, a tela Ecobeasts, o Bestiário, o Perfil ou os detalhes do competitivo (montar o time, buscar batalha). Dicas na primeira abertura de cada tela podem vir numa iniciativa própria.
- Fazer a fase 02 da [auralis](../auralis/) (o mapa sorteado filtrado pelas ilhas abertas). O tour fala como se ela já existisse (decisão do dono), e ela continua adiada.
- Montar Liora: os NPCs, as missões e os prédios das Arenas são conteúdo do dono no F2.
- Uma voz própria ou um sprite andando da Lupa.

## Anti-objetivos

O tour falhou, mesmo funcionando, se:

- O jogador ficar preso: um alvo que não aparece, uma compra recusada, um Liora sem NPC com missão ou uma conversa recusada travando o tour.
- O tour der algo de graça escondido: a compra é paga com as moedas do jogador, e os presentes ficam só nos Primeiros passos.
- Ele virar um muro de texto: cada fala cabe na caixa, e o jogador toca em algo a cada poucas falas.
- A luta do [tutorial](../tutorial/) mudar de comportamento ao dividir o diretor.
- Um Primeiro passo contar o que o jogador fez antes da lista existir (a exceção aceita é o time de batalha, nas Decisões).

## Decisões

Do dono, em 2026-12-14:

| Decisão | Motivo |
| --- | --- |
| A ordem: Loja, competitivo, depois Explorar até Liora, explicando que missões e Arenas abrem as ilhas novas | O pedido dele |
| A Lupa fala como se a fase 02 da `auralis` existisse: cada ilha aberta traz Ecobeasts, biomas e segredos nas Ilhas Errantes | "Vamos seguir com o tutorial como se já tivesse a fase 02 [...] quero deixar no jeito o tutorial inicial e a explicação do avanço do game" |
| Tudo de verdade: a compra, a entrada em Liora e a missão aceita vão para a conta | "Fazer coisas de verdade" |
| Na Batalha, a Lupa diz que o time pede 3 Ecobeasts e que, para isso, o jogador precisa capturar mais na aventura | Pedido dele |
| No fim, em Liora, ela aponta o NPC com missão e conta que Liora inteira tem missões, segredos e Ecobeasts bons, hostis e raros, estimulando a exploração | "complemente que há missões, segredos e ecos bons, hostis e raros ao redor de toda Liora, e estimule a exploração do player" |
| Os Primeiros passos entram | "gostei dos primeiros passos" |
| O tour compra 3 Sementes de Vínculo (300 das 1.000 moedas do jogador novo) | Escolha dele entre 3 e 5 |
| O tour é guiado e travado, como a luta do tutorial (o caminho A) | Escolha dele entre A (travado), B (dicas soltas) e C (a parte de Liora como cena da história) |

Escolhas de Claude (_a revisar_; ao mudar uma, atualize aqui e nas fases):

| Decisão | Motivo |
| --- | --- |
| O tour tem 3 trechos (Home: Loja e Batalha; Explorar e Arquipélago; Liora), cada um com o seu Marco: `tour_hub`, `tour_arquipelago` e `tour_liora` | Quem fecha o jogo no meio recomeça só o trecho em que parou, sem repetir a compra |
| O trecho 1 começa na Home, logo depois da despedida da luta do tutorial, e o 2 emenda nele | O jogador já está com a Lupa; parar no meio deixaria a Home de novo sem rumo |
| O trecho 3 começa na próxima entrada em Liora quando falta só ele | Ele mora no mapa de Liora; a Home não empurra o jogador de volta |
| O Pular, igual ao da luta, grava os 3 Marcos de uma vez; o que já foi comprado fica | É o mesmo combinado da luta; nada é devolvido porque nada foi dado |
| A compra é a Semente de Vínculo (100 moedas cada), e o tour põe a quantidade no painel antes de acender só o Comprar | É o item que a luta do tutorial acabou de ensinar. O painel abre sempre em 1 (`shop_item_panel.gd`), e destravar o +/− pediria vários alvos acesos de uma vez |
| A última fala da despedida da luta do tutorial muda para "Mas ainda não acabou: vem comigo, que eu te mostro o resto!" (happy) | Sem isso, a Lupa se despede ("A gente se vê!") e volta na hora. Só o texto muda; a luta fica igual |
| O tour só roda na tela `hub`; com uma ilha casa marcada (hoje nenhuma), ele começa quando o Hub abrir | O `Home.go()` abre a ilha casa no lugar do Hub, como no tutorial |
| A Batalha é só apontada, sem abrir a tela | Com 1 Ecobeast, a tela mostraria um time vazio; a meta é saber que ela existe |
| A Lupa aponta o NPC com "!" mais perto da chegada em Liora. Sem nenhum, o passo é pulado e ela vai direto às falas finais | Não fixa NPC no código e não trava se o dono ainda não montou as missões |
| Se o jogador recusar a missão na conversa, a Lupa pede de novo e aponta o mesmo NPC | O objetivo 2 é sair com a missão aceita |
| Uma migration só de dados dá os 3 Marcos a quem já tem `tutorial_concluido` | Quem já joga não deve ver o tour, como na migration `tutorial_done` |
| O Arquipélago mostra, no cartão da ilha da vez, o que falta ("Domadores 1/3 · Arenas 0/2 · Missões 0/4"), e a tela passa para o padrão azul do Hub, com prévia antes | A Lupa explica o avanço apontando esse cartão; sem ele, a explicação fica no ar. A prévia vem antes por pedido do dono para toda interface |
| Os Primeiros passos são um catálogo próprio (`first_steps`), editado pelo Supabase, e não missões de ilha | As missões de ilha pedem um NPC para entregar, e a Lupa não está no mapa; elas também não têm "ganhe a Arena" |
| Os Primeiros passos aparecem todos juntos, contam em paralelo e somem da Home quando o último é pego | Mais leve que uma fila: o jogador escolhe por onde começar |
| A lista começa a contar quando o jogador tem o Marco `tutorial_concluido`: para o novo, no fim da luta do tutorial, antes do tour; para quem já jogava, na próxima abertura | O cartão já existe quando a Lupa aponta para ele no passo 8, e o Pular e o fechar no meio não mudam o começo |
| O "Monte seu time de batalha" olha o time de agora, sem contar a partir do começo da lista; uma conta antiga com o time completo ganha o presente na hora | O jogo não foi lançado, e as contas antigas são de teste; contar "o que mudou no time" pediria guardar o histórico do time |
| No passo 17, livre, a Lupa some enquanto o jogador anda, entra numa sala ou luta, e volta quando o mapa de Liora volta à frente. Sair de Liora fecha o tour sem o Marco, e o trecho 3 recomeça na próxima entrada | Não trava nada do mapa, e o jogador não perde o tour por uma luta no caminho |
| O NPC apontado é um com "!" que não tem cena própria da história, e o trecho 3 espera as cenas da chegada em Liora terminarem | Um NPC com cena toca a cena no lugar da conversa de missão, e a missão não seria aceita; uma cena tocando junto com a Lupa embaralha as duas |
| Sem energia para o Explorar, a Lupa diz "Sua energia acabou! Quando ela encher, a gente continua." e o trecho 2 fica para a próxima vez na Home | O Explorar pede energia; o jogador novo tem 10 e a luta do tutorial não gasta, então é raro |
| A Lupa apresenta os Primeiros passos no fim do trecho 1, apontando o cartão deles na Home | É onde o jogador vai olhar depois do tour |

## Como funciona

As falas são rascunho (_a revisar_); o dono revisa antes da fase de cada trecho. `{nome}` é o nome do Domador e `{inicial}` o nome do inicial.

### Trecho 1: a Home, a Loja e a Batalha (`tour_hub`)

| # | Onde | Fala da Lupa (expressão) | Alvo aceso | O jogador |
| --- | --- | --- | --- | --- |
| 1 | Home | Bem-vindo ao seu cantinho, {nome}! Antes de você sair por aí, deixa eu te mostrar umas coisas. (happy) | Nada | Toca para seguir |
| 2 | Home | Primeiro, a Loja. Sem Sementes de Vínculo, nenhum Ecobeast vai com você! (explaining) | O ladrilho da Loja | Toca nele |
| 3 | Loja | Olha a Semente de Vínculo aqui. Toca nela! (happy) | O cartão da Semente | Toca nele |
| 4 | Loja | Leva 3 para começar. Você ganhou moedas para isso! (explaining) | O botão de comprar, com 3 no painel | Compra |
| 5 | Loja | Pronto! Elas já estão na sua Mochila. (happy) | O Voltar (fecha o painel da compra) | Toca nele |
| 5b | Loja | Nenhuma fala | O Voltar (volta para a Home) | Toca nele |
| 6 | Home | Aqui é a Batalha: você monta um time de 3 Ecobeasts e enfrenta os times de outros Domadores para ganhar Glória. (explaining) | A Batalha com a Glória | Toca para seguir |
| 7 | Home | Mas por enquanto você só tem o {inicial}... Capture mais Ecobeasts na sua aventura e monte o seu time! (curious) | A Batalha | Toca para seguir |
| 8 | Home | E aqui ficam os seus Primeiros passos. Cada um que você cumprir te dá um presente! (happy) | O cartão dos Primeiros passos | Toca para seguir |

Grava `tour_hub` e segue para o trecho 2.

### Trecho 2: o Explorar e o Arquipélago (`tour_arquipelago`)

| # | Onde | Fala da Lupa (expressão) | Alvo aceso | O jogador |
| --- | --- | --- | --- | --- |
| 9 | Home | Agora a parte mais legal: explorar! (happy) | O Explorar | Toca nele |
| 10 | Explorar | As Ilhas Errantes surgem da névoa e mudam a cada viagem. (explaining) | O banner das Ilhas Errantes | Toca para seguir |
| 11 | Explorar | Cada ilha que você abre no Arquipélago traz Ecobeasts, biomas e segredos novos para elas! (curious) | O banner das Ilhas Errantes | Toca para seguir |
| 12 | Explorar | Mas a sua jornada começa no Arquipélago Auralis. (explaining) | O banner do Arquipélago | Toca nele |
| 13 | Arquipélago | Esta é Liora, a primeira ilha. (happy) | O cartão de Liora | Toca para seguir |
| 14 | Arquipélago | Para abrir a próxima, cumpra as missões dos moradores, vença os Domadores e ganhe as Arenas de Liora. Aqui você vê o que falta. (explaining) | O que falta, no cartão de Liora | Toca para seguir |
| 15 | Arquipélago | Cada ilha nova tem Ecobeasts, biomas e segredos que você nunca viu! (surprised) | O cartão da próxima ilha | Toca para seguir |
| 16 | Arquipélago | Vamos para Liora! (happy) | O cartão de Liora | Toca nele |

Grava `tour_arquipelago` quando o mapa de Liora abre.

### Trecho 3: Liora (`tour_liora`)

| # | Onde | Fala da Lupa (expressão) | Alvo aceso | O jogador |
| --- | --- | --- | --- | --- |
| 17 | Liora | Tá vendo o "!"? Esse morador tem uma missão para você. Vai lá falar com ele! (curious) | O NPC com "!" mais perto | Toca nele, e a conversa fica livre |
| 18 | Liora | Isso! Suas missões ficam no pergaminho da Home e na tela de Missões. (happy) | Nada | Toca para seguir |
| 19 | Liora | Liora inteira está cheia de missões, segredos e Ecobeasts: uns ótimos para o seu time, outros hostis, e alguns bem raros! (explaining) | Nada | Toca para seguir |
| 20 | Liora | Explore cada cantinho e me conta tudo depois. A gente se vê, {nome}! (happy) | Nada | Toca para seguir |

Grava `tour_liora`. Sem NPC com "!" em Liora, o 17 e o 18 são pulados. Se o jogador recusar a missão, a Lupa diz "Dá uma chance para ele! Toca nele de novo." (curious) e repete o 17.

### Os Primeiros passos

Uma lista do catálogo `first_steps`, em ordem, cada uma com o título, o que conta, a meta e o presente. Rascunho da lista (_a revisar_, o dono muda pelo Supabase):

| # | Título | Conta | Meta | Presente |
| --- | --- | --- | --- | --- |
| 1 | Capture 2 Ecobeasts | o contador `captures` | 2 | 3 Sementes de Vínculo |
| 2 | Conclua uma missão de Liora | as missões de ilha entregues | 1 | 150 moedas |
| 3 | Vença 3 Domadores | o contador `wins_tamer` | 3 | 2 Tônicos |
| 4 | Monte seu time de batalha | Ecobeasts no time de batalha | 3 | 200 moedas |
| 5 | Ganhe sua primeira insígnia | as insígnias de Arena | 1 | 10 Pérolas |

Na Home, o cartão dos Primeiros passos mostra o próximo que falta, com a barra, e o "Pronto!" quando dá para pegar. Na tela de Missões, uma pílula "Primeiros passos" lista todos. Pegar o presente é um toque. O desenho do cartão e da pílula sai de uma prévia aprovada pelo dono antes.

## Fora do escopo

- As dicas na primeira abertura do Refúgio, da Mochila, da tela Ecobeasts e das outras telas.
- A fase 02 da [auralis](../auralis/) e as ilustrações dos banners do Explorar.
- Rever o tour depois (um botão "Rever tutorial" nos Ajustes).
- Medir onde os jogadores desistem (analytics).

## Pré-requisitos

- Liora publicada como a primeira ilha do Arquipélago, com pelo menos um NPC com missão perto da chegada, para o passo 17 aparecer. Sem ele o tour não trava, mas perde o passo.
- As fases 04 a 06 da [auralis](../auralis/) (os Domadores, as Arenas e as missões das ilhas), já concluídas.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-tour-overlay](01-tour-overlay.md) | O escurecer, a mãozinha, a Lupa e o toque travado tirados da tela da luta para servir a qualquer tela, o roteiro do tour num arquivo com o conferidor, e o diretor do tour que atravessa as telas. A luta do tutorial fica igual | concluída; falta o dono conferir no jogo |
| [02-archipelago-progress](02-archipelago-progress.md) | O que falta na ilha da vez vindo do servidor, e a tela do Arquipélago no padrão azul com o que falta, depois da prévia | concluída; falta o dono conferir no jogo |
| [03-first-steps-server](03-first-steps-server.md) | O catálogo `first_steps`, o progresso do jogador e as rotas de ver e de pegar | concluída; falta o dono revisar a lista |
| [04-first-steps-screen](04-first-steps-screen.md) | O cartão na Home e a pílula na tela de Missões, depois da prévia | concluída; falta o dono conferir no jogo |
| [05-tour-hub](05-tour-hub.md) | O trecho 1 (a Loja com a compra e a Batalha), o Marco, o Pular e a migration de quem já joga | concluída; falta o dono conferir no jogo |
| [06-tour-liora](06-tour-liora.md) | Os trechos 2 e 3 (o Explorar, o Arquipélago e Liora, com a missão aceita) | concluída; falta o dono conferir no jogo |

As specs das fases são escritas quando cada uma for planejada.

## Dúvidas em aberto

- As falas e a lista dos Primeiros passos (títulos, metas e presentes) esperam a revisão do dono.
