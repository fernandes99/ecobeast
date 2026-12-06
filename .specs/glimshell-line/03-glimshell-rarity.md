# 03. A linha do Glimshell rara

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-glimshell-line](01-glimshell-line.md)

## Contexto

A [01](01-glimshell-line.md) pôs as três formas da linha como Incomum (RF-01). Em 2026-11-28, o dono pediu: "glinshell, lumoshell e prismback é raro."

## Escopo

- A migration `glimshell_rarity`: o Glimshell, o Lumoshell e o Prismback (ids 33 a 35) viram Raros (3).

## Fora do escopo

- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](../game-data/09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, os ids 33, 34 e 35 têm `rarity_id` 3.

## Critérios de aceite

- [x] O banco tem as três formas Raras.
- [ ] O F1 mostra "Raro" no detalhe das três.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu as três com 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
