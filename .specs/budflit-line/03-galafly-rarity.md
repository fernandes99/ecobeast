# 03. A Galafly incomum

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-budflit-line](01-budflit-line.md)

## Contexto

A [01](01-budflit-line.md) pôs as três formas da linha como Comum (RF-01). Em 2026-11-28, o dono pediu: "galafly é incomum e bloomarch também".

## Escopo

- A migration `galafly_bloomarch_rarity`, a mesma da [bumbit-line/03](../bumbit-line/03-bloomarch-rarity.md): a Galafly (id 47) vira Incomum (2).

## Fora do escopo

- O Budflit (45) e a Cheerwing (46), que seguem Comuns.
- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](../game-data/09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, o id 47 tem `rarity_id` 2.

## Critérios de aceite

- [x] O banco tem a Galafly Incomum e as outras duas formas Comuns.
- [ ] O F1 mostra "Incomum" no detalhe de a Galafly.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu o id 47 com 2. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
