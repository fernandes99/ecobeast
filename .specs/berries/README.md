# berries

As Frutas: itens que o Domador lança num Ecobeast selvagem durante a luta, gastando a vez de quem lança, para a Semente capturar com um pouco mais de facilidade até o fim da luta. Começa com 2 frutas básicas vendidas na Loja.

## Contexto

Em 2026-12-06, o dono pediu: "uma mecanica de frutinhas onde eu posso lançar para o ecobeasts selvagens para facilitar a captura (mas gasta um turno)". Depois explicou o porquê e o rumo:

- O objetivo é **facilitar a captura de selvagens**.
- As frutas são vendidas na Loja.
- No futuro, podem existir frutas raras compradas só com outra moeda, e frutas encontradas só no mapa de Explorar ou na história.
- Para começar, só **2 frutas básicas**, que aumentam a captura "um pouquinho só".
- Lançar a fruta pode, sim, ser um arremesso. O que o jogo evita é arremessar o objeto de captura ([capture](../capture/README.md)). A Semente continua caindo aos pés do Ecobeast.

O que já existe e as Frutas usam:

- A chance de captura, no servidor (`server/src/domain/battle/capture.ts`): o HP que falta × `capture_rate` × o bônus da Semente (`items.capture_bonus`) × o bônus de status, com teto em 1.
- A vez de cada Ecobeast na fila do tabuleiro: uma ação (Técnica, item, Semente) gasta só a vez de quem age (`board-engine.ts`).
- A mira da Semente no cliente: o painel da Mochila da luta (`BattleItemsPanel`) emite `capture_chosen`, a tela acende os selvagens e o toque num deles manda `{type: 'capture', item_id, target}`.
- Um item sem preço (`items.price` nulo) fica fora da Loja, e os itens no chão das ilhas e as recompensas de missão já entregam qualquer item ([auralis](../auralis/)). Uma fruta só do mapa vai ser uma linha nova no catálogo, sem código novo.

## Objetivos

1. Uma ação nova na luta, `berry`, que gasta a vez de quem lança e deixa uma marca no selvagem até o fim da luta.
2. A marca multiplica a chance de captura pelo `capture_boost` da fruta.
3. As 2 frutas básicas na Loja, numa categoria nova, Frutas.
4. Na tela: a fruta na Mochila da luta, a mira no selvagem, o arremesso e o ícone da marca no selvagem.

## Anti-objetivos

- Fruta que funciona contra o Ecobeast de um Domador, ou no competitivo.
- Frutas que somam entre si (duas frutas não valem mais que a melhor delas).
- Arremessar a Semente: a captura continua como na [capture/03](../capture/03-seed-roots.md).

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| O efeito vale a luta inteira: se a Semente falhar, a marca continua | Mais simples de entender, cabe num ícone, e combina com um efeito pequeno. Por luta, se gasta 1 fruta |
| Duas frutas não somam: vale a mais forte | Idem |
| Começar com 2 frutas básicas, de efeito pequeno, na Loja | Pedido do dono |
| Arremessar fruta pode | O que o jogo evita é arremessar o objeto de captura |
| Ação nova (`berry`) e coluna nova no item (`capture_boost`) | A ação `item` mira um Ecobeast da equipe, e um status de fruta brigaria com o bônus de status da captura |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Categoria 4, `berry`, "Frutas" | O próximo id livre de `item_categories` |
| Amora Silvestre (`wild_berry`, id 17): × 1,1, 50 moedas | "Um pouquinho". Com a Semente de Vínculo, sobe uma chance de 15% para 16,5%. O valor muda pelo painel |
| Pitanga Doce (`sweet_berry`, id 18): × 1,2, 120 moedas | O degrau seguinte, ainda pequeno. A Semente Reforçada (× 1,5) custa 300 |
| Uma fruta igual ou mais fraca que a marca é recusada, sem gastar a fruta nem a vez | O jogador não perde nada por engano |
| Sem limite de distância: a fruta voa de quem lança até o selvagem | A Semente também não tem alcance |
| O estado guarda a fruta da marca (`berryItemId`), e não o número | O cliente mostra o ícone da fruta certa, e o número sempre vem do catálogo |
| Fruta usada é fruta gasta, como a Semente: a fuga e a derrota gravam o que foi gasto | É a regra de todo item na luta |
| A fruta não conta em "Sementes usadas" nem em "Na primeira Semente" | Esses contadores leem só os itens com `capture_bonus` |
| Os 2 ícones desenhados por script, no padrão de 32×32 do `item-icons` | O PixelLab gasta gerações, e o dono pede para aprovar cada gasto. Ele estava fora quando a fase foi feita. A troca pelo PixelLab fica para quando ele quiser |
| A cor da categoria na Loja e na Mochila é um laranja de fruta, `#F2873A` | Separa das Sementes (ciano), da Cura (vermelho) e da Missão (roxo) |
| O som do arremesso é um "pop" curto por síntese, na pasta dos sons da captura | Segue o `art-source/sounds/capture.py` |

## Fora do escopo

- A moeda nova e as frutas raras.
- Frutas só do mapa ou da história. O catálogo já aceita: é uma linha sem preço, posta no chão de uma ilha ou como recompensa de missão.
- Mostrar a chance de captura ao jogador.
- Um contador de frutas usadas no Perfil.
- Os ícones do PixelLab (ver as escolhas de Claude).
- Domadores NPC lançando frutas.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-berry-rules](01-berry-rules.md) | O servidor: a categoria, as 2 frutas, o `capture_boost`, a ação `berry`, a marca e a chance de captura | concluída; o dono conferiu no jogo |
| [02-berry-screen](02-berry-screen.md) | O cliente: a fruta na Mochila da luta, a mira, o arremesso, o ícone da marca, os ícones e a cor da categoria | concluída; o dono conferiu no jogo |
