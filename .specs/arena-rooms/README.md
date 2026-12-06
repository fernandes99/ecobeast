# arena-rooms

As salas das Arenas, montadas com as folhas de interior dos pacotes da ElvGames, e essas folhas no editor de salas do F2.

## Contexto

Em 2026-11-30, o dono pediu: "Crie alguns interiores para as arenas, pode ser parecido entre eles, de varias arenas. Tente explorar e trazer para o projeto todos os interiores possiveis do pacote: C:\Users\ferna\Downloads\textures-png\Assets\ElvGames. Não precise adicionar ainda os NPCs, eu faço isso depois."

Até aqui, as salas só tinham as 3 folhas do Main Characters Home e a folha `refuge` (peças do Fantasy Dreamland Reborn realinhadas). A pasta da ElvGames tem o Fantasy Dreamland Reborn e o Fantasy Dreamland, que já dão os prédios da vila e das Arenas por fora ([village-pack](../village-pack/), [arena-buildings](../arena-buildings/)).

## Objetivos

1. As folhas de interior dos dois pacotes entram no jogo, sem mudar os pixels, e aparecem na paleta do modo Interiores do F2.
2. Oito salas de Arena, com a mesma planta e temas diferentes, prontas para o dono ligar a um prédio, marcar como Arena e pôr os NPCs.

## Anti-objetivos

- Sem NPCs nas salas e sem ligar as salas a prédios ou Arenas: o dono faz no F2.
- As folhas de fora (cidade, vila, floresta, deserto, Halloween e Natal), os quadros de animação e os personagens e monstros dos pacotes ficam de fora.
- A sala "Arena 1" que o dono já montou e o Refúgio não mudam.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| As 14 folhas de interior entram inteiras, copiadas pelo `copy_elvgames.py`: do Reborn, Interior, Masmorra, Castelo, os portões e braseiros do Castelo, Laboratório, Ferreiro e Caverna (`fdr/`); do clássico, Interior, Masmorra e as portas dela, Castelo, Caverna, Sonho e as portas dele (`fd/`) | Os tiles dos dois pacotes já estão na grade de 16 px; inteiras, o dono escolhe qualquer peça no F2 |
| A paleta do F2 troca as abas por uma lista | 18 folhas não cabem em abas |
| As salas são geradas pelo `make_arena_rooms.py`, que escreve a migration e as prévias, como o `make_refuge_room.py` | O mesmo caminho do Refúgio; refazer uma sala é mudar o tema e rodar de novo |
| A planta é uma só, de 19×16, com a porta embaixo no meio: a parede em cima com 4 estandartes, o tapete do Mestre entre dois braseiros, 3 colunas de cada lado, o campo de luta no meio com o emblema e um orbe em cada canto, e o capacho na porta | O "pode ser parecido entre eles" do pedido; o lugar do Mestre e o campo já ficam marcados para os NPCs |
| Os 8 temas: Arena de Pedra e Arena de Tijolo (Masmorra do Reborn), Arena do Castelo e Arena da Fortaleza (Castelo do Reborn), Arena Azul, Arena Rosa, Arena Lilás e Arena Sombria (as 4 cores da Masmorra clássica) | As folhas com parede de salão de pedra; a caverna, o laboratório e o ferreiro ficam para salas de outro tipo |
| A migration cria salas novas, com os ids do banco | Não mexe nas salas que existem |

## Fases

| #   | Fase                                  | Status    |
| --- | ------------------------------------- | --------- |
| 1   | [01-arena-rooms](01-arena-rooms.md)   | concluída (aprovada pelo dono em 2026-12-05) |
| 2   | [02-room-npc-panel](02-room-npc-panel.md) | concluída (aprovada pelo dono em 2026-12-05) |
| 3   | [03-venue-window-look](03-venue-window-look.md) | concluída (aprovada pelo dono em 2026-12-05) |
| 4   | [04-tamer-window](04-tamer-window.md) | concluída (aprovada pelo dono em 2026-12-05) |
