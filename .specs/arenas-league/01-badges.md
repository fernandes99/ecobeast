# 01. Insígnias e Estojo

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [auralis/05](../auralis/05-arenas.md), [player-stats](../player-stats/), [item-icons](../item-icons/)

## Contexto

Ver o [README](README.md) e a [arquitetura](architecture.md). Esta fase dá a cada Arena o símbolo e a cor da insígnia, mostra as insígnias no Perfil e troca "Emblema" por "Insígnia".

## Requisitos

- **RF-01:** `arenas.badge_slug` (texto de `a-z`, `0-9` e `_`, até 40 caracteres, padrão `arena`) e `arenas.badge_color` (`#RRGGBB`, padrão `#7A6FF0`), pela migration `arena_badges`.
- **RF-02:** a regra pura `badgeCase(arenas, islands, won)` ordena as Arenas pela ordem da ilha no Arquipélago e pela posição na ilha. Ela deixa de fora as de ilha fora do Arquipélago, e nas de ilha fechada o nome e a ilha vêm nulos.
- **RF-03:** `GET /v1/me/badges` devolve `{badges, league_badges: 12, secret_slots: 3, arenas: [{id, name, island_name, badge_slug, badge_color, won}]}`.
- **RF-04:** o `PlayerDto` (`/v1/me`) ganha `badges`, o número de insígnias.
- **RF-05:** o `make_badges.py` escreve os 15 símbolos de `client/assets/ui/badges/`: os 14 Elementos e o `arena`, o padrão. Cada um tem 32×32, com o desenho de 24 a 30 px de altura em pixel art com contorno.
- **RF-06:** o `BadgeIcon` desenha o símbolo num círculo da cor da Arena, em escala inteira, com o filtro mais próximo. A que falta aparece em silhueta, e a de slug vazio, em "???".
- **RF-07:** o Perfil ganha a aba **Insígnias**, depois de Geral, com:
  - a barra "N de 12 para a Liga";
  - a grade das Arenas, cada uma com o símbolo, o nome e a ilha, ou "???" na ilha fechada;
  - as 3 casas secretas.
- **RF-08:** o fim da luta mostra "Insígnia conquistada: <Arena>!".

## Critérios de aceite

- [x] O teste de unidade do `badgeCase` cobre a ordem, a ilha fechada, a ganha e a ilha fora do Arquipélago.
- [x] O teste do mapper confere o `badges` do `PlayerDto`.
- [x] O e2e `arena-badges` confere a rota e o `/v1/me` (depois do "Aplicar").
- [x] Uma cena sem janela monta a aba Insígnias com dados de mentira.
- [ ] O dono confere a aba no jogo.

## Tarefas

- [x] A migration, a regra, o serviço e a rota.
- [x] Os símbolos, o `BadgeIcon`, a aba e o texto do fim da luta.
