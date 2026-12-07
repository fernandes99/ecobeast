# competitive

O modo competitivo: o botão Batalha da Home abre a tela do time de batalha, e Buscar batalha acha outro jogador com Glória e nível parecidos para enfrentar o time de batalha dele, jogado pela IA. A vitória dá Glória, a derrota tira, e quem perde na defesa vê a luta no histórico e perde metade. Ainda não é em tempo real: o adversário está fora.

## Contexto

Em 2026-11-29, o dono pediu: "Vamos criar agora uma nova iniciativa, que será a de competitivo [...] a ideia é ter um botão de batalha no hub, onde ao clicar nele vamos fazer um matchmaking onde enfrentaremos outra equipe de outros jogadores". "Inicialmente vamos usar apenas as equipes da base, não faremos o multiplayer realtime ainda." "Cada vitória vamos adicionar uma pontuação [...] e cada derrota vamos ter essa pontuação diminuída." "O matchmaking vai considerar o nível médio da equipe e a pontuação do jogador." "Vamos ter um histórico de batalhas daquele jogador, onde se um jogador derrotar ele, vai ter que aparecer nesse histórico e a pontuação dele deve abaixar." "Na tela de batalha, vamos ter um lugar onde o player vai definir o time de batalha (que poderá ser diferente do time que ele coloca no explorar), esse time é o que será usado nas batalhas, e o que os outros jogadores vão poder enfrentar."

O que existe hoje:

- **A luta no tabuleiro** (`board-battle`): `BoardBattleService.begin` monta a luta de 1×1, 2×2 ou 3×3, e a IA (`domain/battle/ai.ts`) joga o lado inimigo. A luta fica na memória do servidor (`BattleStore`).
- **A luta de teste** (`skill-test`): o `sandbox` faz a luta não gravar nada nos Ecobeasts (HP, PP, XP, moedas, Bestiário).
- **O lutador a partir do banco**: `toCombatant` (`battle/battle.mapper.ts`) transforma um `creature_instances` em lutador, com os Genes, o Treino, o Traço, o Temperamento e as Técnicas.
- **O Desafiar** (`npc-tamers/05`, que saiu do Hub na `hub-start`) e **a Liga** (`arenas-league/04`, com a tentativa e a luta largada contando como derrota): o modelo de luta contra Domador com regra própria no fim.
- **A Home** (`hub-start/09`): o botão Explorar (`%ExploreButton`, no `GameButtonStyle`) embaixo da ilha.

## Objetivos

1. Dar ao jogador um modo para competir com os outros jogadores, sem esperar o tempo real.
2. Um time de batalha de 3, separado da equipe de Explorar, que ataca e defende.
3. A Glória, que sobe e desce com as lutas, e a busca que junta quem tem Glória e nível parecidos.
4. O histórico com os ataques e as defesas, para o jogador ver quem o venceu enquanto estava fora.

## Fora do escopo

Ficam no [roadmap](../roadmap.md):

- A luta em tempo real entre dois jogadores.
- O ranking com a lista dos melhores, as divisões (Bronze, Prata...) e as temporadas.
- As recompensas da vitória (moedas, XP de Domador, XP dos Ecobeasts).
- O limite de defesas perdidas por dia ou o escudo depois de uma defesa perdida.
- A revanche a partir do histórico e ver a luta de defesa de novo.
- Os contadores do Perfil (`player-stats`) para o competitivo.

## Anti-objetivos

- A luta competitiva mexer no time de verdade: nenhum HP, PP, XP, estado ou item muda.
- O jogador poder trocar de adversário até achar um fácil.
- A busca pesar quando a base crescer.
- O modo travar sem adversário: sempre há luta.

## Abordagens

| Abordagem | O que é | Por que não (ou sim) |
| --- | --- | --- |
| **A. O time aponta para os Ecobeasts** | O time guarda os 3 `creature_uid`; a luta lê cada um como está na hora, com o HP cheio; a soma dos níveis fica guardada para a busca | **Escolhida pelo dono**, com a soma guardada e a foto pequena no histórico. A defesa melhora sozinha quando o Ecobeast sobe, e a busca é uma consulta por faixa num índice |
| B. Uma foto do time ao salvar | A defesa congela como estava ao salvar | Fica velha sem o jogador perceber e pede salvar de novo a cada nível |
| C. A média calculada a cada busca | Sem coluna guardada | Junta os Ecobeasts de todo mundo a cada busca; pesa com muitos jogadores |

## O desenho

A tela de Batalha (o esboço C):

```
┌────────────────────────────┐
│ (←)            🏆 1.240 Glória │
│           Batalha          │
│     ╭──────────────────╮   │
│     │ (●)  (●)  (●)    │   │  o pedestal com o time de 3
│     │ Lv32 Lv30 Lv31   │   │
│     ╰──────────────────╯   │
│   ✎ Trocar o time de batalha │
│     [ BUSCAR BATALHA ]     │
│        [ 📜 Histórico ②]   │  a bolinha: defesas novas
└────────────────────────────┘
```

Depois de Buscar batalha, o cartão do adversário, sem botões, e a luta abre sozinha uns 5 s depois:

```
┌────────────────────────┐
│  Adversário encontrado │
│    Tomás · 1.262 🏆    │
│    (●)  (●)  (●)       │
│   Lv31 Lv33 Lv30       │
│   Iniciando batalha... │
└────────────────────────┘
```

## Decisões

| Decisão | Motivo |
| --- | --- |
| O botão Batalha na Home | Do dono |
| A pontuação se chama Glória (`glory` no código), com "Glory" se um dia o jogo for traduzido | Do dono ("Vamos de Glory"); a tela é em pt-BR, como todo texto do jogador |
| O defensor vencido perde metade do que o atacante ganhou | Do dono (abordagem B da conversa) |
| Sem limite de defesas perdidas por dia, por enquanto | Do dono |
| A luta é sempre 3×3, com o time de batalha de 3, sem reserva; todos na mesma fila | Do dono |
| A busca abre a faixa aos poucos; sem ninguém, entra o Domador sombra, que vale Glória | Do dono |
| A vitória dá só Glória | Do dono ("Por enquanto Só Glória") |
| A tela no esboço C: o time em destaque num pedestal e o histórico por um botão com a bolinha das defesas novas | Do dono |
| Depois da busca, o cartão do adversário com "Iniciando batalha..." e a luta abre sozinha em uns 5 s, sem Voltar nem Lutar | Do dono |
| O time aponta para os Ecobeasts, a soma dos níveis fica guardada para a busca e o histórico guarda a espécie e o nível dos 6 | Do dono (abordagem A) |
| Só aparece na busca quem já abriu a tela de Batalha (o perfil nasce nessa hora), sem criar times para os jogadores de antes | Do dono; ninguém entra no modo sem querer, e no começo quase toda luta é contra o Domador sombra |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| Os dois times entram com o HP e o PP cheios e sem estado, sem Mochila, sem Esferas e sem Fugir, e nada da luta fica gravado nos Ecobeasts (nem o Bestiário); o PP e o countdown das Técnicas valem normalmente dentro da luta | A luta é justa e não gasta o time de Explorar; não reaproveita o `sandbox` da luta de teste, que deixa as Técnicas de graça |
| A luta tem o botão Desistir, que é derrota; a luta largada (app fechado, servidor reiniciado ou outra luta começada) também é derrota, contada na próxima busca | Ninguém escapa da derrota fechando o app, como na Liga |
| A busca devolve o mesmo adversário enquanto a luta dele não acabar, e o time de batalha não pode ser trocado com uma luta aberta | Fechar o app no cartão não troca de adversário nem deixa montar um time contra ele |
| Começar a luta competitiva encerra a tentativa na Liga, e o jogo pergunta antes | É a regra de toda luta da Liga (`arenas-league/04`) |
| O histórico guarda os nomes dos dois lados e se é o Domador sombra | A linha continua certa mesmo se o outro jogador apagar o progresso |
| O time de batalha pode usar qualquer Ecobeast do jogador, da equipe ou do Santuário, e o mesmo pode estar nos dois times | O time de batalha não depende do de Explorar |
| Para entrar é preciso ter 3 Ecobeasts; com menos, o botão Batalha diz "Precisa de 3 Ecobeasts". A primeira vez monta o time com os 3 primeiros (a equipe na ordem, depois o Santuário pela captura) | Ninguém começa com o time vazio |
| Só aparece na busca quem tem o time completo, e a busca pula os adversários dos seus últimos 3 ataques | Ninguém luta contra um time de 2 nem vence sempre o mesmo jogador |
| A Glória começa em 0 e nunca fica negativa | Simples de entender |
| A conta da Glória: o atacante arrisca `clamp(round(30 + (G_def − G_atk) / 20), 5, 60)` ao ganhar e `clamp(round(30 + (G_atk − G_def) / 20), 5, 60)` ao perder; o defensor vencido perde `floor(ganho / 2)` | Vencer quem tem mais rende mais; perder para quem tem menos custa mais; 30 entre iguais |
| O defensor que vence não ganha Glória | Ninguém ganha Glória perdendo de propósito com outra conta |
| O Domador sombra tem a Glória do atacante, um nome dos Domadores NPC e 3 espécies sorteadas, cada uma no nível de um Ecobeast do atacante | Luta parelha, que rende a base de 30 |
| O tabuleiro é o da Planície, com o tamanho sorteado do 3×3 de hoje | Como o Desafiar |
| O histórico mostra as últimas 30 lutas, ataques e defesas | Basta para ver o que aconteceu enquanto estava fora |

## Fases

| # | Fase | Assunto | Status |
| - | --- | --- | --- |
| 1 | [01-ranked-data](01-ranked-data.md) | As tabelas, as regras puras da Glória e da busca, o time de batalha e o perfil no servidor | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-ranked-battle](02-ranked-battle.md) | A busca, o Domador sombra, a luta competitiva, o fim que grava a Glória e o histórico, o Desistir e a luta largada | concluída (aprovada pelo dono em 2026-12-05) |
| 3 | [03-battle-screen](03-battle-screen.md) | O botão Batalha na Home e a tela de Batalha, com o pedestal, a troca do time e o histórico | concluída (aprovada pelo dono em 2026-12-05) |
| 4 | [04-ranked-flow](04-ranked-flow.md) | O cartão do adversário, a luta competitiva no tabuleiro, o Desistir e o resultado com a Glória | concluída (aprovada pelo dono em 2026-12-05) |
| 5 | [05-ranked-look](05-ranked-look.md) | O visual novo: o bloco da Glória, o time sobre o degradê da cor do Elemento, o adversário encontrado com as faixas e a medalha VS, e o histórico com o resumo e as abas | concluída (aprovada pelo dono em 2026-12-05) |
| 6 | [06-ranked-blue](06-ranked-blue.md) | O competitivo azul: a tela de Batalha com o aviso das defesas novas, a busca com o radar, o VS, o Histórico, a troca do time num painel e a tela de resultado com a Glória contando e o Buscar outra; os Ecobeasts no idle da luta | concluída (aprovada pelo dono em 2026-12-07) |
