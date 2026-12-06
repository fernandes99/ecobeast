# arena-editor

O dono monta as Arenas e a Liga pelo F2, sem abrir o painel do Supabase: escolhe no mapa o prédio com sala, diz se ele é uma Arena ou a Liga, preenche a insígnia e a regra da casa ou os 5 da Liga, e monta a equipe de cada NPC da sala.

- **Status:** concluída (aprovada pelo dono em 2026-12-05)

## Contexto

Em 2026-11-28, depois da [arenas-league](../arenas-league/), o dono perguntou como configurava as Arenas e pediu: "faça ser configuravel no f2, para eu fazer essas alterações mais simples em vez de fazer pelo banco". Depois: "Pode incluir a Liga também" e, entre três caminhos, "pode seguir com o A" (o botão no painel da peça).

Hoje:

- Uma Arena é uma linha em `arenas`, com:
  - a ilha, a ordem nela (`position`, única na ilha), o nome, a sala (`interior_id`) e o Mestre (`boss_tamer_id`, um `tamers`, único);
  - o símbolo (`badge_slug`), a cor (`badge_color`) e o nível máximo (`level_cap`, nulo é sem);
  - as marcas em `arena_marks` (`ground_effect_id` e `count` de 1 a 12, uma linha por marca).
- A Liga é uma linha em `leagues` (o nome, a sala, única, e `required_badges`, 12 por padrão) e 5 em `league_members` (`position` de 1 a 5, `tamer_id` único). O jogo usa a Liga de menor id.
- O Mestre, os Domadores de treino e os 5 da Liga são NPCs postos na sala (`interior_npcs`), cada um com uma linha em `tamers` (com a ilha) e a equipe em `tamer_creatures`.
- No F2:
  - o painel da peça escolhida tem o campo **Sala**, que liga o prédio a uma sala do modo Interiores (`island_props.interior_id`);
  - a janela **Domador** (`TamerWindow`, da [npc-fixed-teams](../npc-fixed-teams/)) grava na hora pelas rotas `/v1/editor/tamers`, mas só abre pelos NPCs do mapa, e mostra o Mestre de Arena só para ler;
  - o modo Interiores monta salas soltas, sem saber de que ilha elas são.
- No banco, apagar um Domador apaga a Arena de que ele é Mestre e tira o membro da Liga (`onDelete: Cascade`). Apagar a Arena apaga as insígnias ganhas nela (`player_arenas`), e apagar a Liga apaga as tentativas e o Hall da Fama.

## Objetivos

1. Pelo painel da peça com sala, o dono marca o prédio como Arena, Liga ou nada, na ilha aberta no F2.
2. Na Arena: o nome, a ordem, o símbolo, a cor, o nível máximo, as marcas e o Mestre.
3. Na Liga: o nome, as insígnias pedidas e quem é o Guardião 1 a 4 e o Campeão.
4. Na mesma janela, cada NPC da sala abre a janela Domador de hoje, para virar Domador e ter a equipe.
5. Nada que o jogador já ganhou some sem o dono confirmar.

## Anti-objetivos

- Apagar insígnias, tentativas ou o Hall da Fama sem pedir confirmação com os números.
- Uma segunda Liga: o jogo só usa uma.
- Mudar as regras da luta, da Arena ou da Liga.

## Decisões

Do dono, em 2026-11-28:

| Decisão | Motivo |
| --- | --- |
| Pelo F2, e não pelo painel do Supabase | "para eu fazer essas alterações mais simples em vez de fazer pelo banco" |
| A Liga entra junto | "Pode incluir a Liga também" |
| Um botão no painel da peça com sala, numa janela própria, com a ilha aberta no F2 | "pode seguir com o A", contra a configuração no modo Interiores e um painel da ilha |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| A janela grava na hora, por rotas do editor, fora do Ctrl+Z, como a janela Domador | Arena e Liga moram em tabelas próprias, que o jogador referencia; gravar junto com a publicação pediria reconciliar a cada uma |
| O botão se chama **Arena / Liga** e só aparece com uma sala escolhida e a ilha já salva | Sem a ilha no banco não há `island_id`; sem a sala não há Arena |
| A Arena e a Liga valem pela sala: a Arena é a da ilha aberta com aquela sala, e a Liga é a daquela sala. Uma sala que já é a Arena de uma ilha não vira Arena nem Liga por outra | A placa da porta acha a Arena pela sala, de qualquer ilha (revisão final); recusar no editor evita a placa errada sem mexer no jogo |
| Uma Liga só: marcar uma segunda sala como Liga é recusado, com o nome da que já existe | O jogo usa a Liga de menor id ([arenas-league/04](../arenas-league/04-league.md)) |
| O Mestre e os 5 da Liga têm de ser NPCs da sala que já são Domadores desta ilha, com equipe | É o que a luta pede. A janela mostra quem falta e abre a janela Domador dele |
| A janela Domador passa a editar o formato e a equipe do Mestre e dos 5 da Liga, mas recusa desligá-los ("tire pela janela Arena / Liga") | Desligar apagaria a Arena ou tiraria o membro da Liga pelo Cascade |
| Mudar de Arena para Liga (ou para nada) pede confirmação com quantos jogadores venceram ou têm tentativa | O Cascade apaga as insígnias e o Hall da Fama |
| Uma Arena cuja sala nenhum prédio da ilha abre mais (o dono trocou o campo Sala) fica "sem prédio". A janela de outra sala da mesma ilha oferece "Mover a Arena <nome> para esta sala", que troca só a sala e guarda o id e as insígnias | Trocar a sala não pode apagar as insígnias, e a Arena não segue a peça sozinha |
| Os 5 da Liga podem ser Domadores de qualquer ilha, desde que estejam na sala da Liga e tenham equipe | A Liga não é de uma ilha (`leagues` não tem `island_id`), e a sala pode estar em mais de uma |
| A troca do Mestre, de um dos 5 da Liga, do nome, do símbolo, da cor, da ordem, das marcas e do nível máximo não pede confirmação, nem com tentativas em andamento: a tentativa segue na mesma posição, contra quem estiver nela | Não apaga nada de jogador, e só o dono mexe, em desenvolvimento |
| O símbolo é escolhido numa grade com os 15 desenhos de `assets/ui/badges/`, pintados com a cor escolhida | O dono vê a insígnia antes de salvar |
| O servidor confere o símbolo só pelo formato (`^[a-z0-9_]{1,40}$`, o CHECK de hoje) | Os desenhos moram no jogo; o servidor não os lista |
| A ordem vem num campo numérico. Uma ordem já usada por outra Arena da ilha é recusada, com o nome dela | `arenas.position` é única na ilha; o dono muda a outra antes |

## Fora do escopo

- Um painel com todas as Arenas da ilha em lista, ou reordenar arrastando.
- Os marcos de insígnias (`badge_milestones`), as faixas da avaliação (`difficulty_bands`), o XP `league_champion` e os itens que pedem insígnias: continuam pelo painel.
- Pôr os NPCs na sala (é o modo Interiores) e ligar o prédio à sala (é o campo Sala de hoje).
- Mais de uma Liga.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-venue-api](01-venue-api.md) | As rotas do editor que leem e gravam a Arena ou a Liga de uma sala, e a janela Domador aceitando o Mestre e os 5 da Liga | concluída |
| [02-venue-window](02-venue-window.md) | O botão Arena / Liga no painel da peça e a janela | concluída (aprovada pelo dono em 2026-12-05) |
