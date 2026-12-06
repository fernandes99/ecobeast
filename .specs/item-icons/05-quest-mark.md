# 05. A chave dos itens de missão

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [04-pixellab](04-pixellab.md) e [hub-start 25](../hub-start/25-bag-screen.md) (o `BagItemCard`)

## Contexto

Em 2026-12-06, o dono pediu: "os itens que são de missão, devem ter algum tipo de detalhe sutil, um ícone sei lá, que represente que é um item de missão e não um item ativo". Claude mostrou três marcas (selo com o ícone de Missões, selo com "!" e etiqueta "MISSÃO"); o dono escolheu o lugar da etiqueta, com a chave do Font Awesome no lugar do texto ("que fique bonito ali"), e das quatro variações da chave escolheu a 4, o roxo translúcido ("A 4").

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| A chave no canto de cima à esquerda do cartão da Mochila | Dono | "no mesmo lugar que você colocou 'Missão', deixe um ícone sutil ali, talvez um ícone de chave" |
| Um círculo de 30 px na cor da categoria Missão a 28%, com a chave de 15 px na mesma cor clareada 35% | Dono | "A 4", a mais sutil que ainda se lê |
| A marca fica no cartão, não na arte nem no `ItemIcon` | Claude | A arte serve em qualquer lugar; o cartão é onde o jogador compara um item de missão com um que se usa |
| A chave é a do Font Awesome Free, com o crédito no próprio SVG | Claude | A licença CC BY 4.0 pede o crédito |
| Só a Mochila: a Loja não vende item de missão | Claude | O `price` vazio já tira o item da Loja ([auralis 11](../auralis/11-quest-items.md)) |

## Requisitos

- **RF-01:** `client/ui/icons/key.svg` é a chave branca, tingida por quem desenha.
- **RF-02:** o `BagItemCard` de um item da categoria `quest` desenha o círculo e a chave a 12 px da borda de cima e da esquerda; os outros cartões não mudam.

## Critérios de aceite

- [x] Na grade, só os itens de missão têm a chave (conferido na captura).
- [ ] O dono confere no celular.
