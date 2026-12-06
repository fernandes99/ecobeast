# 03. O botão Batalha e a tela de Batalha

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-ranked-data](01-ranked-data.md), [02-ranked-battle](02-ranked-battle.md) (o histórico)

## Contexto

O servidor já guarda a Glória, o time de batalha e o histórico. Esta fase põe o botão Batalha na Home e a tela de Batalha no esboço C do dono: o time em destaque num pedestal, a troca do time e o histórico por um botão com a bolinha das defesas novas. O Buscar batalha fica na tela, mas a busca e a luta são da [04](04-ranked-flow.md).

## Escopo

- `client/screens/hub/` (`hub_screen.gd` e `.tscn`): o botão Batalha.
- `client/screens/ranked/` (novo): `ranked_screen`, `ranked_team_picker` e `ranked_history_panel`.
- `client/domain/models/` (novos): `RankedProfile` e `RankedMatchRecord`.
- `client/core/services/game_service.gd`, `api_game_service.gd` e `client/core/autoload/session.gd`: as chamadas.
- `client/core/autoload/router.gd`: a rota `&"ranked"`.

## Fora do escopo

- O cartão do adversário e a luta ([04](04-ranked-flow.md)).

## Requisitos

**O botão na Home**

- **RF-01:** a coluna da Home ganha o botão **Batalha** logo abaixo do Explorar, no `GameButtonStyle` com as cores `UiPalette.ACTION_COLORS[&"challenge"]` e o ícone `challenge.svg`, mais baixo que o Explorar (ele continua o botão principal). Tocar abre `Router.push(&"ranked")`.
- **RF-02:** com menos de 3 Ecobeasts (equipe mais Santuário), o botão fica apagado e o texto embaixo diz "Precisa de 3 Ecobeasts".

**A tela de Batalha**

- **RF-03:** ao abrir, a tela chama `Session.load_ranked()` (`GET /v1/me/ranked`) e mostra, de cima para baixo: o botão redondo de voltar e a Glória ("🏆" e o número com separador de milhar, "Glória") no topo; o título "Batalha"; o pedestal com os 3 do time em `CreatureFace` grandes e o nível de cada um embaixo; "✎ Trocar o time de batalha"; o botão **Buscar batalha** no `GameButtonStyle`; e o botão **Histórico**, com a bolinha do `unseen_defenses` quando ele é maior que 0.
- **RF-04:** um erro da rota aparece no lugar do pedestal, com o Voltar funcionando.
- **RF-05:** o fundo é o céu da parte do dia da Home, sem a ilha; a tela usa a mesma cara de jogo (textos contornados e o `GameButtonStyle`).

**A troca do time**

- **RF-06:** "Trocar o time de batalha" abre o painel com todos os Ecobeasts do jogador (a equipe e o Santuário, lidos do `Session.player` e do Santuário) numa grade de `CreatureFace` com o nível. Tocar marca o próximo lugar (1, 2, 3) com o número; tocar num marcado o tira. **Salvar** só acende com 3 e chama `Session.save_ranked_team(uids)` (`PUT /v1/me/ranked/team`); **Cancelar** fecha sem mudar.
- **RF-07:** o painel abre com os 3 de agora já marcados na ordem. Uma recusa do servidor ("Termine a batalha antes.") aparece no painel.

**O histórico**

- **RF-08:** o botão Histórico abre o painel com as lutas de `Session.load_ranked_history()` (`GET /v1/me/ranked/history`). Cada linha: ⚔ (ataque) ou 🛡 (defesa), o nome do adversário (com "Domador sombra" embaixo do nome quando `is_shadow`), os 3 rostos do time dele com o nível, "Vitória" ou "Derrota", o delta de Glória em verde (+) ou vermelho (−, ou "0" cinza) e há quanto tempo ("agora", "há 5 min", "há 2 h", "há 3 dias").
- **RF-09:** sem lutas, o painel diz "Nenhuma batalha ainda.". Depois de abrir, a bolinha some (o servidor zerou as defesas não vistas).

**A volta**

- **RF-10:** o Voltar e o voltar do aparelho fecham o painel aberto antes de sair da tela; sem painel, voltam à Home.
- **RF-11:** a tela relê o perfil quando volta a ficar visível (depois da luta), para a Glória e a bolinha ficarem certas.

## Critérios de aceite

- [ ] A Home mostra o botão Batalha embaixo do Explorar, apagado com menos de 3 Ecobeasts.
- [ ] A primeira abertura mostra os 3 primeiros da equipe no pedestal e Glória 0.
- [ ] Trocar o time por 3 do Santuário e salvar mostra os 3 novos no pedestal, também depois de sair e voltar.
- [ ] O histórico lista as lutas de um jogador de teste com ataques e defesas, com as cores do delta, e a bolinha some depois de aberto.
- [x] O projeto abre sem erros nem avisos de script.

## Desenho técnico

- `RankedProfile`: `glory`, `team_uids: Array[String]` (na ordem do slot), `team_level_average: float` (−1 sem time), `team_complete`, `unseen_defenses`; `from_dict`.
- `RankedMatchRecord`: `id`, `is_attack`, `opponent_name`, `is_shadow`, `won`, `glory_delta`, `my_team` e `opponent_team` (`Array[Dictionary]` com `species_id` e `level`), `finished_at` (`int`, segundos Unix, pelo `Time.get_unix_time_from_datetime_string`); `list_from`.
- `GameService`: `@abstract func load_ranked() -> Result`, `save_ranked_team(uids: Array[String]) -> Result`, `load_ranked_history() -> Result`; `ApiGameService` implementa com os caminhos `/v1/me/ranked`, `/v1/me/ranked/team` e `/v1/me/ranked/history`; o `Session` repassa, como as outras.
- O rosto de uma espécie sem instância (o time do adversário) sai do `CreatureFace` pela espécie, como no Bestiário.

## Como ficou

- O botão Batalha fica apagado só sem equipe, como o Explorar: a Home não sabe quantos Ecobeasts há no Santuário. Com menos de 3, a tela de Batalha mostra "Precisa de 3 Ecobeasts." no pedestal, que vem do servidor (diverge do RF-02).
- A tela é montada por código (`ranked_screen.gd`), com as peças repetidas em `RankedUi` (o texto contornado, o rosto, a fileira dos 3, o cartão por cima da tela e o botão de jogo). A Glória aparece como "1.240 Glória", sem o 🏆, e o histórico diz "Ataque" e "Defesa" no lugar de ⚔ e 🛡: a fonte do jogo não tem esses emojis.
- A média aparece como "Média Nv. 31" ou "Média Nv. 30,7".
- O painel de troca lê o Santuário pelo `Session.load_storage()` ao abrir.
