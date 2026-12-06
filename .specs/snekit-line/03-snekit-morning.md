# 03. O Snekit de manhã

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-snekit-line](01-snekit-line.md), [day-phase-spawns](../day-phase-spawns/)

## Contexto

A [01](01-snekit-line.md) fez o Snekit e o Venomaw nascerem só de Tarde e no Final de tarde (RF-07). Em 2026-11-28, vendo as partes do dia no F1 ([content-viewer/08](../content-viewer/08-species-day-phases.md)), o dono pediu: "O snekit deve aparecer de manhã também."

## Escopo

- O Snekit (id 23) ganha a Manhã (1) em `species_day_phases`, pela migration `day_phase_tweaks`, a mesma da [puffcoo-line/04](../puffcoo-line/04-puffcoo-all-day.md).

## Fora do escopo

- O Venomaw (id 24), que continua de Tarde e no Final de tarde: o pedido foi só do Snekit.
- Os biomas e as taxas do Snekit.

## Requisitos

- **RF-01:** Em `species_day_phases`, o Snekit tem a Manhã (1), a Tarde (2) e o Final de tarde (3); o Venomaw continua com 2 e 3. A migration não falha se a linha já existir.

## Critérios de aceite

- [x] O banco tem o Snekit nas partes 1, 2 e 3 e o Venomaw nas 2 e 3.
- [ ] De manhã, o Snekit aparece na Planície, na Colina e no Deserto do mapa sorteado, e o F1 mostra "Nasce" na Manhã dele.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu o Snekit com 1, 2 e 3 e o Venomaw com 2 e 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
