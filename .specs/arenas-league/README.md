# Arenas league

O objetivo grande do jogo solo: juntar insígnias nas Arenas e vencer a Liga. É difícil de propósito, dá a sensação de progresso sem precisar de história e prepara o jogador para o multiplayer, que vem depois.

## Contexto

Em 2026-11-28, o dono pediu: "Vamos ter muitas arenas, mas vai bastar apenas ganhar de 12 para liberar a liga final. Cada arena vai ter um símbolo representando a insígnia dela." E também: "quero ter um objetivo no singleplayer (até mesmo para os jogadores se desenvolverem para o multiplayer), e as arenas e a liga final vão ser o desafio principal, deve ser algo difícil de conseguir", sem lançar história nem lore por agora. As Arenas escondidas e raras, que um dia vão aparecer no Explorar, ficam para depois.

O que já existe, pela [auralis/05](../auralis/05-arenas.md):

- Cada Arena é um prédio com sala numa ilha, com os Domadores de treino e o Mestre (`arenas`, com o Mestre em `tamers`). Elas abrem em ordem dentro da ilha.
- Vencer o Mestre grava o emblema (`player_arenas`) e mostra "Emblema conquistado: <Arena>!".
- Não existe símbolo, tela de emblemas nem Liga.
- As equipes dos Domadores se montam pelo F2, pela janela Domador ([npc-fixed-teams](../npc-fixed-teams/)), menos as das salas, que continuam pelo painel do Supabase.

## Objetivos

- Um caminho claro e longo: juntar 12 insígnias, de quantas Arenas houver, para abrir a Liga.
- Cada Arena com cara própria: o símbolo, a cor e, se o dono quiser, uma regra da casa.
- A dificuldade lida antes de entrar, pela avaliação da equipe atual contra o Mestre.
- Recompensas no caminho (os marcos), para o progresso se sentir antes da 12ª.
- A Liga como prova final: 5 lutas seguidas, sem cura, e um registro permanente de quem venceu.

## Fora do objetivo

- As Arenas secretas e raras do Explorar (o Estojo só reserva as casas "???").
- A Liga com temporadas, revanches mais fortes ou defesa de título.
- A história e a lore.
- Montar as equipes das salas pelo F2.

## Antiobjetivos

- A Liga não pode ser fácil de "furar": curar ou trocar a equipe no meio não pode valer.
- Nada de pagar para vencer, nem de recompensa que dispense o treino.
- Nada de nomes ou termos do Pokémon: a Liga tem os **Guardiões da Liga** e o **Campeão**, e a conquista da Arena é a **Insígnia**.

## Decisões

Do dono, em 2026-11-28:

| Decisão | Motivo |
| --- | --- |
| A Liga abre com 12 insígnias, de quaisquer Arenas | "vai bastar apenas ganhar de 12 para liberar a liga final" |
| Cada Arena tem o seu símbolo (a insígnia) | O pedido dele |
| A Liga é uma maratona: 4 Guardiões e o Campeão, 5 lutas seguidas, sem cura no meio; perder volta ao Hub e recomeça do primeiro | Ele escolheu a "A. Maratona" |
| Os itens valem na Liga, entre as lutas e dentro delas | "mas vamos poder usar os itens" |
| A Liga mora num prédio de uma ilha e também no Hub, a mesma tentativa nos dois | "Vamos de ambos" |
| O Estojo de Insígnias, a regra da casa e os marcos entram agora | "Todas as três entram agora" |
| Nas Arenas também vale usar itens, e o nível máximo é opcional em cada uma | O pedido dele |
| Quem tem um Ecobeast acima do nível máximo é barrado na porta | Ele escolheu "barrar na porta" |
| Uma placa avalia a dificuldade da Arena com a equipe atual do jogador | "a ideia é ter uma placa, aviso ou um NPC que classifica se aquela arena é difícil, desafiadora, fácil" |
| A avaliação compara os atributos e os Elementos da equipe com os do Mestre, em 5 faixas | Ele aprovou o critério proposto |
| A Liga pode ser jogada de novo depois de virar Campeão. Cada luta paga moedas e XP como um Domador da ilha; a primeira vitória contra cada um dos 5 paga o `island_tamer_win`, as outras o `island_tamer_rematch`; o `league_champion` só sai na primeira vez, e cada vitória como Campeão entra no Hall da Fama | Ele escolheu "Pode repetir" |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| A conquista vira **Insígnia** no jogo inteiro, no lugar de "Emblema" | É a palavra do dono; o texto da auralis/05 muda junto |
| A tentativa da Liga acaba ao perder, ao curar a equipe (Refúgio ou máquina), ao trazer ou guardar um Ecobeast no Santuário e ao começar outra luta; antes, o jogo avisa. Entrar num mapa não encerra, para dar para ir do Hub até o prédio da Liga no meio da tentativa | Sem isso, a maratona sem cura não existe, e andar não dá vantagem. A ordem da equipe e a Mochila continuam livres |
| Nas lutas da sala de uma Arena com nível máximo, o XP para no máximo: ninguém passa dele lá dentro. A porta e o começo de cada luta conferem o máximo | Sem isso, vencer um Domador de treino podia barrar o jogador no Mestre, sem saída lá dentro |
| As marcas da regra da casa ficam a luta inteira, espalhadas pelo servidor no meio do tabuleiro, fora das casas de começo | É a mesma marca de hoje, sem contar rodadas, e dá cara à Arena sem regra nova na luta |
| O nível máximo vale para todas as lutas da sala da Arena, a do Mestre e as de treino | A regra é da Arena |
| Os símbolos saem de um script em pixel art de 32×32, um por tema, e o dono troca qualquer um pela própria arte | Toda Arena precisa de um símbolo já; os ícones seguem o padrão da [item-icons](../item-icons/) |
| O Estojo mostra as Arenas das ilhas do Arquipélago em ordem: as das ilhas abertas com o nome, as das outras em silhueta "???", e mais 3 casas "???" para as secretas | Dá a meta sem estragar a surpresa, como a tela do Arquipélago |
| Os marcos dão moedas e um item, uma vez cada, na mesma vitória que dá a insígnia | Como as recompensas do nível do Domador |
| A Loja pode exigir insígnias para vender um item (`items.required_badges`) | Para as Esferas melhores aparecerem pelo caminho |
| Uma Liga só, por enquanto, com as tabelas prontas para outras | O dono só pediu uma |

## Caminhos considerados

| Caminho | Troca | Escolha |
| --- | --- | --- |
| A Liga como maratona sem cura (com itens) | É o desafio mais difícil e o mais clássico | Escolhida pelo dono |
| A Liga como escada com pontos de volta | É menos punitiva, mas perde a tensão | Não |
| A Liga por temporadas, subindo de nível a cada vitória | Dá objetivo depois de vencer, mas custa bem mais | Fica para depois |
| A Liga num prédio de ilha | Combina com as Arenas e as secretas do mapa | Junto com o Hub, pelo dono |
| A Liga só numa tela do Hub | Mais rápida, mas fora do mundo | Junto com o prédio, pelo dono |
| Nível máximo nivelando para baixo | Entra com a equipe de sempre, mas a luta recalcula os atributos | Não, o dono escolheu barrar |
| Nível máximo barrando na porta | Mais simples, mas pede uma equipe dentro do limite | Escolhida pelo dono |

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-badges](01-badges.md) | O símbolo e a cor de cada Arena, o Estojo de Insígnias no Perfil e "Insígnia" no lugar de "Emblema" | concluída (aprovada pelo dono em 2026-12-05) |
| [02-arena-gate](02-arena-gate.md) | A regra da casa (marcas e nível máximo), a avaliação e a placa da porta | concluída (aprovada pelo dono em 2026-12-05) |
| [03-milestones](03-milestones.md) | Os marcos por número de insígnias e a Loja por insígnias | concluída (aprovada pelo dono em 2026-12-05) |
| [04-league](04-league.md) | A Liga no prédio da ilha: os 5, a tentativa no servidor e o que a encerra | concluída (falta o dono montar a Liga) |
| [05-league-hub](05-league-hub.md) | A tela da Liga, aberta pelo menu do Explorar, com o Desafiar | concluída (aprovada pelo dono em 2026-12-05) |
| [06-hall-of-fame](06-hall-of-fame.md) | O título de Campeão e as equipes campeãs no Perfil | concluída (aprovada pelo dono em 2026-12-05) |

O desenho técnico está em [architecture.md](architecture.md).
