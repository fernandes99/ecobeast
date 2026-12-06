# 08. A raridade da linha do Clod

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-clod-line](06-clod-line.md)

## Contexto

A [06](06-clod-line.md) pôs as três formas da linha como Incomum (RF-01). Em 2026-11-28, o dono pediu: "o clod deve ser comum, o ingot é raro."

## Escopo

- A migration `clod_rarity`: o Clod (id 12) vira Comum (1) e o Ingot (id 14) vira Raro (3).

## Fora do escopo

- O Crag (id 13), que segue Incomum: o pedido não falou dele.
- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, o Clod tem `rarity_id` 1, o Crag 2 e o Ingot 3.

## Critérios de aceite

- [x] O banco tem o Clod Comum, o Crag Incomum e o Ingot Raro.
- [ ] O F1 mostra as raridades novas no detalhe dos três.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu o Clod com 1, o Crag com 2 e o Ingot com 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
