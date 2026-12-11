# new-items

Os itens novos do jogo: consumíveis da luta, equipáveis novos, itens que mudam o Ecobeast para sempre (XP, Treino, Temperamento, Técnicas e Evolução) e os primeiros itens do Domador, com efeito por um tempo.

## Contexto

Em 2026-12-09, o dono pediu para marcar "novos itens" para planejar, junto com a moeda paga (`premium-currency`) e a energia (`energy`). Em 2026-12-10, ele pediu sugestões "gerais, itens que vão ficar com o ecobeast, itens que podem ficar comigo (aumento de velocidade, xp, e etc), itens consumiveis e tudo mais", escolheu da lista de Claude, ajustou os números e pediu "Escreve as fases".

O que já existe e os itens novos usam:

- **A tabela `items`, com uma coluna por efeito** (`capture_bonus`, `capture_boost`, `xp_boost`, `end_turn_heal`, `bond_boost`, `heal_amount`, `cures_status`), nula nos itens sem o efeito. Um item sem `price` não é vendido na Loja. As categorias vão de 1 a 5 (Esferas, Cura, Missão, Frutas, Equipáveis), e os itens de 1 a 21.
- **O uso de item na luta** (`useItem`, no `board-engine.ts`, com as regras de `domain/items/use-item.ts`) e fora dela, pela Mochila (`POST /v1/me/items/use`). Hoje, só o Refúgio recupera um Ecobeast caído (`CANNOT_REVIVE`).
- **O item segurado** (`creature_instances.held_item_id`, `POST /v1/me/items/hold`), da [held-items](../held-items/README.md), que vale em toda luta do jogador.
- **A fila da rodada** pela Velocidade (`roundQueue`, em `domain/board/queue.ts`), a fuga com chance de falhar (`FLEE_FAIL_CHANCE`) e o Teleporte do Arcano, que também move um inimigo.
- **Os pontos de Treino** (`creature_instance_stats.training_points`, até 252 por atributo), que hoje nenhuma regra soma: a coluna `species.training_yield` existe, mas a luta não a usa.
- **A troca de Técnica** da [progression](../progression/02-skills-and-evolution.md): aprender uma Técnica com as 3 vagas cheias pede escolher qual esquecer.
- **A Evolução por item:** o gatilho `item` (id 2) de `evolution_triggers` e a coluna `evolutions.item_id`, criada com `CHECK (item_id IS NULL)` e a nota "FK futura: items".
- **O F5** (debug do Hub), que já dá moedas e XP pelas rotas `debug/coins` e `debug/xp`, só com a `ENABLE_TEST_BATTLE` ligada.

## Objetivos

1. 7 consumíveis da luta: Tônico Total, Sopro de Volta, Néctar das Técnicas, Pó de Fúria, Pó de Escudo, Fumaça de Fuga e Apito Manso.
2. 6 equipáveis novos: Talismã da Sorte, Coração Teimoso, Pena Veloz, Garra Afiada, Casca Grossa e Raiz Firme.
3. Os itens de cuidado: Bala de Experiência (P, M e G), Grãos de Treino, Erva do Temperamento e Flor da Memória.
4. 3 Pergaminhos de Técnica, com 3 Técnicas novas, e 5 Pedras de Evolução nas linhas de hoje.
5. 4 itens do Domador, com efeito por um tempo: Incenso do Saber, Trevo da Sorte, Sandálias do Vento e Lanterna.
6. O F5 dá qualquer item, para conferir os itens antes de eles terem origem.

## Anti-objetivos

- Decidir agora de onde vem cada item e quanto custa. Os itens nascem sem `price`, fora da Loja; a origem e o preço (em moedas ou na moeda paga) chegam depois, com a `premium-currency`.
- Código novo a cada item: um item novo com um efeito que já existe é só uma linha no painel.
- Esferas novas.

## Decisões

Do dono, em 2026-12-10:

| Decisão | Motivo |
| --- | --- |
| Os itens escolhidos, com os números: Pena Veloz −10% de Defesa; Garra e Casca +10%; Pós +5%, no máximo 3 vezes por luta | Escolha do dono na lista de Claude |
| O Talismã da Sorte é um item só, que corta pela metade a chance de qualquer status pegar | "o nome será Talisma da Sorte, e vai dinuir 50% de chance de aplicar qualquer efeito de status" |
| Grãos de Treino: o jogador escolhe o atributo | Pedido do dono |
| Pergaminhos limitados pelo Elemento; as 3 primeiras Técnicas: Redemoinho (Vento), Mordida Sedenta (Sombra) e Guarda de Ferro (Metal) | Aprovadas pelo dono ("Aprovo as 3") |
| As 5 Pedras e o que cada evolução pede além dela (tabela em [architecture](architecture.md)) | Escolha do dono |
| Sem Esferas novas; o Apito Manso entra na captura | "Não fazemos esferas" e "pode adicionar o Apito Manso" |
| Ficam para depois: Isca Perfumada e Repelente, e a Bússola (com a `hidden-items`). Botas de Musgo e Luneta de Caça saíram | Pedido do dono |
| Fazer os itens agora e decidir a origem e os valores depois | "podemos fazer também já os itens e depois decidir os valores e onde serão originados" |
| 8 itens na Loja em moedas, escolhidos por Claude pela regra "o que só ajuda numa luta ou num passeio vai; o que fortalece para sempre, adianta o progresso ou faz moeda fica fora": Néctar das Técnicas 1.000, Pó de Fúria 450, Pó de Escudo 450, Fumaça de Fuga 400, Apito Manso 500, Flor da Memória 1.500, Sandálias do Vento 1.000 e Lanterna 1.000 (preços a revisar). Os outros 23 continuam sem `price`, para virem de baús, Arenas, Liga e missões | "quero que os itens sejam dificeis de conseguir, depois vamos equilibrando os preços" e "Sim, põe na loja" |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Os itens nascem sem `price`, e o F5 ganha "Dar item" | O dono confere tudo antes de decidir a origem |
| Garra Afiada mexe no Ataque e Casca Grossa na Defesa (os físicos) | Um atributo por item, como o dono disse "+10%"; versões dos especiais podem vir depois |
| O Pó soma +5% até +15% no Ecobeast que o recebe, e cada Ecobeast recebe no máximo 3 Pós de cada tipo por luta | "uso maximo de 3x por luta" lido por Ecobeast e por tipo |
| Pena Veloz: quem segura entra no começo da fila de cada rodada; entre dois com Pena, vale a Velocidade | "age primeiro" |
| Coração Teimoso vale com qualquer HP, só contra dano de Técnica, uma vez por luta | O dono não pediu HP cheio; o dano de status não desmaia de surpresa |
| Raiz Firme: o Ecobeast não é movido por Técnica do inimigo (hoje, o Teleporte do Arcano; depois, empurrar e puxar) | O tabuleiro ainda não empurra nem puxa |
| Fumaça de Fuga: a fuga dá certo sempre, até preso, mas só contra selvagens | Como a fuga de hoje, que não vale contra Domadores |
| Apito Manso: o selvagem perde a próxima vez dele; só contra selvagens | "não ataca por 1 turno" |
| Sopro de Volta funciona na luta e pela Mochila: o Ecobeast volta com metade do HP máximo | O item existe para não depender do Refúgio |
| Néctar das Técnicas enche o PP de uma Técnica que o jogador escolhe | "recupera o PP de uma Técnica" |
| Bala de Experiência P, M e G: 250, 1.000 e 4.000 de XP | Corrigível pelo painel; conferir com a curva na fase |
| Grãos de Treino: +10 pontos de Treino, respeitando os 252 do atributo | O primeiro jeito de ganhar Treino no jogo |
| Erva do Temperamento sorteia um Temperamento diferente do atual | Escolher o Temperamento seria forte demais para um item |
| Flor da Memória: o jogador escolhe uma Técnica que a espécie aprende até o nível atual e que ele não sabe, e escolhe qual esquecer | Segue a troca de Técnica da progression |
| Itens do Domador: 30 minutos, contados no relógio de verdade (correm com o jogo fechado); usar de novo soma mais 30 minutos ao que falta, até 2 horas | O padrão dos jogos mobile; simples de explicar |
| Incenso dobra o XP dos Ecobeasts nas lutas; Trevo dá +50% de moedas nas lutas; Sandálias, +25% na velocidade de andar em Explorar; Lanterna, +2 hexágonos na luz e na névoa | Corrigível pelo painel |
| Categorias novas: 6 Luta, 7 Cuidado, 8 Evolução e 9 Domador; Tônico Total, Sopro e Néctar ficam em Cura, e os equipáveis em Equipáveis | Separa na Mochila o que se usa na luta, no Ecobeast e no Domador |
| Os ícones no PixelLab em 32×32, no padrão do `item-icons`, com o dono escolhendo os candidatos em cada fase | Como os ícones da held-items e da bond |
| Toda tela nova passa por uma prévia renderizada antes de entrar no jogo | O dono pede prévia antes de mudar a interface |

## Fora do escopo

- A origem dos 23 itens que não estão na Loja, os preços em Pérolas e a moeda paga ([roadmap](../roadmap.md), linhas 116 e 119).
- Isca Perfumada, Repelente, Bússola e outros itens de captura além do Apito Manso.
- Empurrar e puxar no tabuleiro.
- Itens nos selvagens e nos Domadores NPC.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-battle-consumables](01-battle-consumables.md) | O servidor: as colunas, as categorias e os 7 consumíveis da luta, na luta e pela Mochila, e o "Dar item" do debug | feita |
| [02-battle-consumables-screen](02-battle-consumables-screen.md) | O jogo: os 7 consumíveis na luta e na Mochila, o "Dar item" do F5 e os ícones | feita |
| [03-held-items-2](03-held-items-2.md) | Os 6 equipáveis novos, no servidor e no jogo | feita |
| [04-care-items](04-care-items.md) | Bala de Experiência, Grãos de Treino, Erva do Temperamento e Flor da Memória, no servidor e no jogo | feita |
| [05-scrolls-and-stones](05-scrolls-and-stones.md) | As 3 Técnicas novas, os 3 Pergaminhos e as 5 Pedras com as evoluções, no servidor e no jogo | feita |
| [06-tamer-effects](06-tamer-effects.md) | O servidor: os efeitos do Domador por um tempo e os 4 itens | feita |
| [07-tamer-effects-screen](07-tamer-effects-screen.md) | O jogo: os efeitos à vista, as Sandálias e a Lanterna em Explorar | feita |

As fases 03 a 06 dependem só da 01 (das colunas e do "Dar item") e podem andar em qualquer ordem; a 07 depende da 06.

## Saíram da lista

- Botas de Musgo e Luneta de Caça (2026-12-10, a pedido do dono).
- Isca Perfumada e Repelente, para mais tarde. A ideia anotada: a Isca faz nascer 3 Ecobeasts do bioma a até 3 hexágonos, com o dobro de chance de raro; o Repelente, por 10 minutos, faz os hostis de nível menor que o líder não perseguirem.
