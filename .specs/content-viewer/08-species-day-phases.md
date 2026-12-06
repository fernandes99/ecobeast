# 08. As partes do dia de cada Ecobeast

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-species-list](06-species-list.md), [day-phase-spawns](../day-phase-spawns/)

## Contexto

Em 2026-11-28, o dono perguntou: "os ecobeasts tem controle de spawn de dia e noite, certo? Quero que seja exibido isso lá no F1." Têm: a [day-phase-spawns](../day-phase-spawns/) guarda em `species_day_phases` as partes do dia em que cada espécie nasce como selvagem, e o catálogo já as manda para o jogo. Mas a aba Ecobeasts do F1 só mostra os biomas, e para saber a hora o dono precisava abrir o painel do Supabase.

## Escopo

- O detalhe de um Ecobeast na aba Ecobeasts do F1 ganha o bloco "Partes do dia", logo depois do "Biomas".

## Fora do escopo

- Editar as partes do dia pelo F1: elas continuam sendo editadas no painel do Supabase.
- Filtrar a lista de Ecobeasts pela parte do dia.

## Requisitos

- **RF-01:** O bloco mostra as 4 partes do dia do catálogo (`day_phases`), na ordem do relógio. Cada linha tem o ícone da parte (`res://assets/ui/day_phases/<slug>.png`), o nome, as horas do mundo ("06:00 às 11:59") e "Nasce" ou "Não nasce". As partes em que o Ecobeast não nasce ficam apagadas.
- **RF-02:** Sem nenhuma linha em `species_day_phases`, o bloco diz "Não nasce em nenhuma parte do dia." O bloco aparece mesmo para quem não nasce no mapa, porque a tabela vale também para as áreas das ilhas.

## Critérios de aceite

- [x] O Lume mostra só a Noite como "Nasce", o Snekit a Tarde e o Final de tarde, o Hopling a Manhã e o Final de tarde, e o Ruvo as 4.
- [x] O jogo abre sem erro de script, e o visualizador monta o detalhe de todos os Ecobeasts.
- [ ] O dono vê o bloco no F1.

## Desenho técnico

- **Alterar:** `client/tools/content_viewer/species_tab.gd` (`_day_phases`), o [README](README.md).

## Verificação

- `godot --headless --path client --quit-after 30`.
- Uma cena temporária em `client/zz_tmp_check` (apagada no fim) que monta o detalhe de todos os Ecobeasts e lê as linhas do bloco de alguns.

Em 2026-11-28, a cena montou o detalhe dos 50 Ecobeasts sem erro e leu as linhas do Ruvo, do Lume, do Snekit e do Hopling, iguais às de `species_day_phases`; o jogo sem janela abriu sem erro de script e sem aviso no `species_tab.gd`.
