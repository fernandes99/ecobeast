# 04. A Puffcoo em todas as horas

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [03-puffcoo-line](03-puffcoo-line.md), [day-phase-spawns](../day-phase-spawns/)

## Contexto

A [03](03-puffcoo-line.md) fez a Puffcoo e a Galecrest nascerem só de dia (Manhã, Tarde e Final de tarde, RF-09). Em 2026-11-28, vendo as partes do dia no F1 ([content-viewer/08](../content-viewer/08-species-day-phases.md)), o dono pediu: "Altere o puffco, deve aparecer em todos os horários do dia."

## Escopo

- A Puffcoo (id 15) ganha a Noite (4) em `species_day_phases`, pela migration `day_phase_tweaks`.

## Fora do escopo

- A Galecrest (id 16), que continua só de dia: o pedido foi só da Puffcoo.
- Os biomas e as taxas da Puffcoo.

## Requisitos

- **RF-01:** Em `species_day_phases`, a Puffcoo tem as 4 partes do dia (1 a 4), e a Galecrest continua com 1 a 3. A migration não falha se a linha já existir.

## Critérios de aceite

- [x] O banco tem a Puffcoo nas 4 partes do dia e a Galecrest nas 3 de dia.
- [ ] À noite, a Puffcoo aparece nos campos do mapa sorteado, e o F1 mostra "Nasce" nas 4 linhas dela.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu a Puffcoo com 1, 2, 3 e 4 e a Galecrest com 1, 2 e 3. O catálogo chega ao jogo na próxima abertura, em até 1 minuto.
