# 03. O Bloomarch incomum

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-bumbit-line](01-bumbit-line.md)

## Contexto

A [01](01-bumbit-line.md) pôs as três formas da linha como Comum (RF-01). Em 2026-11-28, o dono pediu: "galafly é incomum e bloomarch também".

## Escopo

- A migration `galafly_bloomarch_rarity`, a mesma da [budflit-line/03](../budflit-line/03-galafly-rarity.md): o Bloomarch (id 50) vira Incomum (2).

## Fora do escopo

- O Bumbit (48) e o Buzzwork (49), que seguem Comuns.
- As taxas de bioma e a taxa de captura: a raridade é só o rótulo do catálogo. Elas foram ajustadas à raridade nova depois, pela [game-data/09](../game-data/09-rarity-rates.md).

## Requisitos

- **RF-01:** Em `species`, o id 50 tem `rarity_id` 2.

## Critérios de aceite

- [x] O banco tem o Bloomarch Incomum e as outras duas formas Comuns.
- [ ] O F1 mostra "Incomum" no detalhe de o Bloomarch.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu o id 50 com 2. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
