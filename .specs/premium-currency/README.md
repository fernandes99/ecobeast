# premium-currency — as Pérolas

A segunda moeda do jogo, ao lado das moedas: as **Pérolas**, que só se conseguem pagando com dinheiro de verdade. Elas compram coisas visuais, de conforto e também itens de jogo, mas nunca algo que só quem paga consegue ter: todo item vendido em Pérolas também se ganha jogando, e pagar só encurta o caminho.

- **Status:** em andamento (spec aprovada pelo dono em 2026-12-10; fases 1 a 3 feitas; a 4 tem o código pronto, e a configuração dos pagamentos fica para antes de publicar)
- **Roadmap:** linha 116

## Contexto

Em 2026-12-09, o dono pôs no roadmap "uma moeda nova (talvez Diamantes), ganha só pagando de verdade, para coisas específicas do jogo". A `energy` (117) e a `monetization` (119) dependem dela. Em 2026-12-10, ele pediu para criar a iniciativa e disse estar aberto a sugestões.

O que existe hoje:

- **As moedas** moram em `players.coins` (`CHECK ≥ 0`). O Domador nasce com 1.000 e ganha mais no selvagem e contra os Domadores NPC. Hoje, o único jeito de gastá-las é a Loja.
- **A Loja** compra pelo `POST /v1/me/shop/buy` (`InventoryService.buy`). Numa transação só, ela desconta as moedas com `updateMany` condicionado ao saldo, põe o item na Mochila, avisa as missões e conta o `coins_spent`. O preço é `items.price`, e com ele vazio o item não está à venda. `items.required_badges` faz a Loja só vender o item depois de um tanto de insígnias.
- **No jogo**, a pílula dourada das moedas (`HubCoins`) fica no topo da Home e da Loja, e o "+" dela ainda não faz nada. O painel F5 dá moedas pela rota `POST /v1/me/debug/coins`, que só existe com `ENABLE_TEST_BATTLE`.
- **Os itens novos:** o rascunho da [new-items](../new-items/README.md) deixa para esta iniciativa decidir quais itens se compram com a moeda paga (lá ela ainda aparece como "Diamantes").

## O que o dono decidiu

| Decisão | Nas palavras dele, ou o motivo |
| --- | --- |
| O nome é **Pérolas** | Diamante já é a divisão mais alta da Glória, e "ganhei Diamante" ficaria ambíguo. Pérola combina com um jogo de ilhas e não se confunde com o Prismático. Escolha do dono entre as sugestões de Claude |
| Só se consegue pagando de verdade | Do roadmap: "ganha só pagando de verdade". O jogador novo começa com 0 |
| Compra visual, conforto **e também itens de jogo** | "Também itens de jogo" |
| Todo item de jogo vendido em Pérolas também se ganha jogando | Proposta de Claude, para não virar pagar para vencer, que o GDD proíbe. O dono não se opôs |
| Primeiro a moeda, depois o pagamento | O dono escolheu "Pagamento depois": as fases 1 a 3 funcionam com Pérolas de teste, e a fase 4 liga o Google Play |

## Objetivos

1. Uma moeda paga que o servidor controla do começo ao fim, com cada entrada e cada saída registradas.
2. A Loja vende em moedas, em Pérolas ou nas duas, pelo preço do catálogo, editável no painel do Supabase.
3. O jogador vê as Pérolas ao lado das moedas, sem confundir uma com a outra.
4. Comprar Pérolas com dinheiro de verdade no Android, com o servidor conferindo cada compra com o Google (fase 4).

## Fora do escopo

- **O que mais as Pérolas vão comprar:** a energia (`energy`), a loja de roupas e visuais (`monetization`) e os itens novos (`new-items`). Cada um desses sistemas passa a aceitar Pérolas quando for feito.
- **Ganhar Pérolas jogando:** missões, competitivo e presentes. O dono decidiu que elas só vêm pagando.
- **Trocar ou dar Pérolas** a outro jogador.
- **O iPhone (App Store).** O desenho deixa espaço para ele, mas a fase 4 é só do Google Play.
- **Anúncios, passe de temporada e pacotes com itens.**
- **Vagas extras no Refúgio:** hoje o Refúgio não tem limite de vagas, então não há o que vender.

## Anti-objetivos

- Um item de jogo que só quem paga consegue ter.
- O jogador pagar e as Pérolas não chegarem, ou chegarem duas vezes pela mesma compra.
- O cliente decidir o saldo ou o preço.
- As Pérolas parecerem moedas na tela, ou o contrário.
- Uma chave do Google no repositório.

## Abordagens

| Abordagem | O que é | Por que não (ou sim) |
| --- | --- | --- |
| **A. Primeiro a moeda, depois o pagamento** | Saldo, histórico, preço em Pérolas, a pílula, a Loja e o botão de teste do F5; o Google Play só na última fase | **Escolhida pelo dono.** Tudo se testa no PC logo, e a última fase espera a Play Console ficar pronta |
| B. Tudo junto, com o pagamento desde o começo | O Google Play antes de qualquer tela | Nada se testa antes de o dono abrir a Play Console e subir o app no teste interno, porque o Google só deixa comprar num app que está na loja dele |
| C. Um serviço de terceiros para as compras (como o RevenueCat) | Ele confere as compras e cuida dos reembolsos | O Godot não tem uma biblioteca oficial dele, e ele cobra uma parte da receita acima de um teto. O Google Play direto basta para um app só de Android |

## O desenho

O topo da Home, com as duas pílulas lado a lado (a prévia A da [fase 2](02-pearl-hud.md), escolhida pelo dono):

```
┌────────────────────────────────┐
│ (perfil) Nome  [● 1.005] [◌ 40] ⚙│   ● moeda · ◌ Pérola
```

A Loja, com o filtro Pérolas e o preço nas duas moedas:

```
┌────────────────────────────────┐
│ Loja        [● 1.250] [◌ 40]   │
│ (Todos)(◌ Pérolas)(Sementes)(Cura)…
│ ╭──────╮ ╭──────╮ ╭──────╮     │
│ │Esfera│ │Tônico│ │ Fita │     │
│ │Supre.│ │Forte │ │Aprend│     │
│ │● 600 │ │● 300 │ │●1.500│     │
│ │◌ 10  │ │◌ 5   │ │◌ 25  │     │
│ ╰──────╯ ╰──────╯ ╰──────╯     │
```

No detalhe de um item que tem os dois preços, o jogador escolhe a moeda antes de tocar em Comprar.

## Fases

| # | Fase | O que entrega | Status |
| --- | --- | --- | --- |
| 01 | [pearl-balance](01-pearl-balance.md) | O saldo, o histórico, o preço em Pérolas no catálogo, a compra em Pérolas e a rota de teste | concluída |
| 02 | [pearl-hud](02-pearl-hud.md) | O ícone da Pérola, a pílula no topo da Home e o botão do F5, com prévia antes | concluída |
| 03 | [pearl-shop](03-pearl-shop.md) | A Loja com o filtro Pérolas, os dois preços e a escolha da moeda | concluída |
| 04 | [google-play](04-google-play.md) | Os pacotes de Pérolas pelo Google Play, com o servidor conferindo cada compra e os reembolsos | código pronto (a configuração fica para antes de publicar) |

Desenho comum em [architecture.md](architecture.md).

## Em aberto

- **Os preços em Pérolas** da [arquitetura](architecture.md#conteúdo-inicial) são _a revisar_ pelo dono.
- **Os pacotes e os valores em reais** ficam para a fase 4.
