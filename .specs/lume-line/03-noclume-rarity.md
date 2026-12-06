# 03. O Noclume raro

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-lume-line](01-lume-line.md)

## Contexto

A [01](01-lume-line.md) pôs as três formas da linha como Incomum (RF-01). Em 2026-11-28, o dono pediu: "noclume é raro."

## Escopo

- A migration `noclume_rarity`: o Noclume (id 22) vira Raro (3).

## Fora do escopo

- O Lume (20) e o Owlume (21), que seguem Incomuns.
- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](../game-data/09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, o Lume e o Owlume têm `rarity_id` 2, e o Noclume 3.

## Critérios de aceite

- [x] O banco tem o Noclume Raro e os outros dois Incomuns.
- [ ] O F1 mostra "Raro" no detalhe do Noclume.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu o Lume e o Owlume com 2 e o Noclume com 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
