# 03. A linha do Fuzzap rara

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-fuzzap-line](01-fuzzap-line.md)

## Contexto

A [01](01-fuzzap-line.md) pôs as duas formas da linha como Comum (RF-01). Em 2026-11-28, o dono pediu: "fuzzap e blizzvolt é raro".

## Escopo

- A migration `fuzzap_rarity`: o Fuzzap e o Blizzvolt (ids 41 e 42) viram Raros (3).

## Fora do escopo

- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](../game-data/09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, os ids 41 e 42 têm `rarity_id` 3.

## Critérios de aceite

- [x] O banco tem as duas formas Raras.
- [ ] O F1 mostra "Raro" no detalhe das duas.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu as duas com 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
