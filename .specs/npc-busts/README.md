# npc-busts

Cada NPC pode ter um busto, como a Lupa no tutorial: a imagem do rosto e dos ombros que sobe por trás da caixa de fala enquanto ele fala. Cada busto tem 3 expressões (parado, com dúvida e empolgado), e o jogo escolhe a da fala pela pontuação. O dono escolhe o busto de cada NPC no F2, numa grade com todos os bustos.

- **Status:** concluída (o busto é opcional; falta o dono conferir no jogo quando tiver um)
- **Depende de:** [tutorial](../tutorial/) (o busto na caixa de fala), [dialogue-voices](../dialogue-voices/) (a escolha no F2), [island-npcs](../island-npcs/)

## Contexto

O tutorial pôs o busto na caixa de fala (`TamerGreetingPanel.say(texto, voz, nome, retrato)`, [tutorial/01](../tutorial/01-lupa.md)), mas só a Lupa tem um, numa classe fixa (`Lupa`). Os outros NPCs falam sem rosto. O dono vai desenhar bustos para os NPCs, 3 por NPC, e mandar as imagens pelo chat.

## Objetivos

1. Toda fala de um NPC com busto mostra o busto dele: a conversa ao tocar nele na ilha e nas salas, as missões e as cenas da história.
2. A fala que termina em "?" mostra o busto com dúvida, a que termina em "!" o empolgado, e as outras o parado.
3. O dono vê a lista de todos os bustos no F2 e escolhe um para o NPC, ou nenhum.
4. Um busto novo entra no jogo só com a arte: uma pasta com 3 imagens, sem linha nova no banco.

## Não objetivos

- Trocar a Lupa por um busto do catálogo (ela tem 5 expressões e continua na classe dela).
- Escolher a expressão fala por fala (uma marcação no texto). Fica para depois, se a pontuação não bastar.
- Busto nos Domadores NPC sorteados, que não são NPCs do catálogo.
- Busto do Domador do jogador.

## Decisões

Tomadas com o dono do projeto:

| Decisão | Motivo |
| --- | --- |
| 3 expressões por busto: parado (o comum), com dúvida e empolgado | O conjunto que o dono vai desenhar |
| A expressão sai da pontuação do fim da fala | Automático, sem mexer nas falas que já existem |
| O busto aparece em todas as falas do NPC | O NPC tem o mesmo rosto na conversa, na missão e na cena |
| As imagens vêm do dono pelo chat, e o Claude as põe no lugar | O dono desenha; o Claude reduz para o tamanho do jogo |

Tomadas no planejamento (corrigíveis; ao mudar uma, atualize aqui e nas specs afetadas):

| Decisão | Motivo |
| --- | --- |
| O NPC guarda o busto pelo nome da pasta (`npcs.bust`, texto ou nulo), como o `sprite` guarda o Ecobeast | Um busto novo é só arte; uma tabela pediria uma linha no banco a cada busto |
| Os bustos ficam em `res://assets/characters/busts/<busto>/`, com `neutral.png`, `doubt.png` e `happy.png` | Ao lado da pasta da Lupa, no mesmo formato dela |
| O busto vale para o NPC em todas as ilhas e salas, e se escolhe na hora, fora do desfazer, como a voz | O busto é do personagem, não de onde ele está posto |
| A fala sem a expressão pedida usa o parado; o NPC sem busto, ou com uma pasta que não existe, fala sem busto | Um busto pela metade não quebra a fala |
| O desenho original fica em `art-source/busts/<busto>/`, e um script o reduz para o jogo no tamanho do busto da Lupa | Como o `make_portraits.py` da Lupa |

## Fases

| Fase | Assunto | Status |
| --- | --- | --- |
| [01-busts](01-busts.md) | O `npcs.bust`, o busto nas falas do NPC, a escolha no F2 e o script que põe a arte no jogo | concluída |
