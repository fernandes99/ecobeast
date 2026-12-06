# quest-markers

Um "!" em cima do NPC que tem uma missão para oferecer, subindo e descendo devagar.

## Contexto

Em 2026-11-29, o dono pediu: "Para todos os NPCs que tem missão para fazer, coloque um simbolo de "!" em cima deles que fica indo para cima e para baixo sutilmente." Até aqui o jogador só sabia que um NPC dava missão tocando nele (a conversa da [auralis/10](../auralis/10-quest-dialogues.md)).

## Objetivos

1. O NPC de uma ilha (no mapa ou numa sala) cuja próxima conversa oferece uma missão mostra o "!" em cima da cabeça.
2. O "!" some quando a missão é aceita e volta quando há outra para oferecer (a próxima da fila depois da entrega, ou a mesma depois de recusada).

## Anti-objetivos

- A conversa, a aceitação e a entrega das missões não mudam.
- Sem marca para a missão em andamento ou pronta para entregar (o quadro de missões já mostra essas).

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| O servidor diz quais NPCs têm oferta, na lista das missões (`GET /v1/me/quests`, campo `offers`, com a ilha e o NPC) | A regra de "oferecer" (a primeira não entregue da fila e ainda não aceita) é do servidor; a lista já é relida depois de cada conversa e aceitação |
| O "!" é desenhado por código em pixel art, 4×10 pixels da arte, amarelo com sombra e contorno escuro, 2 pixels acima do pixel mais alto do NPC | Sem arte nova para importar; fica nítido em qualquer zoom inteiro |
| Ele sobe e desce 1 pixel por vez, num ciclo de 1,2 s | O "sutilmente" do pedido, sem sair da grade de pixels |

## Fases

| #   | Fase                                  | Status    |
| --- | ------------------------------------- | --------- |
| 1   | [01-offer-mark](01-offer-mark.md)     | concluída (aprovada pelo dono em 2026-12-05) |
