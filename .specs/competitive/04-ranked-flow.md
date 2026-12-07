# 04. O cartão do adversário e a luta competitiva no jogo

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Em parte substituída por:** [06-ranked-blue](06-ranked-blue.md) (a busca animada, o VS azul e a tela de resultado no lugar do texto do RF-08 e do RF-09)
- **Depende de:** [02-ranked-battle](02-ranked-battle.md), [03-battle-screen](03-battle-screen.md)

## Contexto

A tela de Batalha já tem o Buscar batalha ([03](03-battle-screen.md)) e o servidor já busca, luta e grava a Glória ([02](02-ranked-battle.md)). Falta ligar: o cartão do adversário com "Iniciando batalha...", a luta 3×3 no tabuleiro, o Desistir e o resultado com a Glória.

## Escopo

- `client/screens/ranked/`: a busca e o cartão (`ranked_match_card`).
- `client/screens/board_battle/board_battle_screen.gd` (e `.tscn`): o modo `ranked`.
- `client/domain/models/board_turn.gd`: o `ranked` da resposta.
- `client/core/services/` e `session.gd`: `find_ranked_match`, `start_ranked_battle` e `forfeit_ranked`.

## Fora do escopo

- Ver a luta de defesa de novo e a revanche (roadmap).

## Requisitos

**A busca e o cartão**

- **RF-01:** Buscar batalha passa pelo `LeagueGuard.confirm(self)` (com tentativa na Liga, pergunta) e chama `Session.find_ranked_match()` (`POST /v1/me/ranked/match`). Enquanto espera, o botão fica apagado com "Procurando...".
- **RF-02:** com a resposta, o cartão aparece por cima da tela: "Adversário encontrado", o nome (e "Domador sombra" embaixo, quando é), a Glória, os 3 rostos com o nível, e "Iniciando batalha..." com os três pontinhos animados. Não tem botões.
- **RF-03:** 5 s depois do cartão aparecer, a tela abre `Router.push(&"board_battle", {"ranked": true})`. Durante os 5 s, o voltar do aparelho não faz nada.
- **RF-04:** uma recusa ("Monte o seu time de batalha.", falha de rede) aparece num balão na tela de Batalha, e o botão volta.

**A luta**

- **RF-05:** com `ranked`, a tela da luta chama `Session.start_ranked_battle()` (`POST /v1/me/board-battle/ranked`), usa o chão padrão (`BoardView.DEFAULT_BIOME` e `DEFAULT_SHAPE`), e é uma luta contra Domador: sem Fugir, sem Esferas e sem Mochila (o botão some).
- **RF-06:** a luta competitiva tem o botão **Desistir** no lugar do Fugir. Ele pergunta "Desistir conta como derrota. Continuar?" (Desistir / Voltar) e, no sim, chama `Session.forfeit_ranked()` (`POST /v1/me/ranked/forfeit`) e mostra o fim de derrota com a Glória perdida.
- **RF-07:** o voltar do aparelho durante a luta pergunta o mesmo que o Desistir.
- **RF-08:** o fim da luta mostra "Vitória!" ou "Derrota", e embaixo "+N Glória" em verde ou "−N Glória" em vermelho, com a Glória nova ("Glória: 1.268"). Sem XP, moedas ou Evolução, que a luta não dá.
- **RF-09:** a saída do fim diz "Voltar" e volta à tela de Batalha (`Router.back()`), que relê o perfil ([03](03-battle-screen.md), RF-11).
- **RF-10:** uma recusa ao começar ("Busque uma batalha antes.") aparece na tela da luta, como as recusas de hoje, e a saída volta à tela de Batalha.

## Critérios de aceite

- [ ] Buscar batalha mostra o cartão do adversário por uns 5 s e abre a luta 3×3 sozinha.
- [ ] Fechar o app no cartão e buscar de novo mostra o mesmo adversário.
- [ ] Na luta não há Fugir, Esferas nem Mochila, e há o Desistir, que pergunta antes.
- [ ] Vencer mostra "+N Glória" e a tela de Batalha volta com a Glória nova; Desistir mostra "−N Glória".
- [ ] Com uma tentativa na Liga, Buscar batalha pergunta antes de encerrá-la.
- [ ] Depois da luta, o HP da equipe de Explorar na Home é o mesmo de antes.
- [x] O projeto abre sem erros nem avisos de script.

## Desenho técnico

- `BoardTurn` ganha `ranked_won: bool`, `ranked_glory_delta: int`, `ranked_glory: int` e `has_ranked: bool`, lidos de `ranked` quando vem.
- `board_battle_screen.gd`: `_ranked := bool(params.get("ranked", false))` ao lado do `_league` e do `_challenge`; o começo entra no mesmo `if/elif` do RF-05 da `npc-tamers/05`; o `_exits_to_hub()` é falso no `ranked`.
- O tempo do cartão é um `SceneTreeTimer` de `MATCH_CARD_SECONDS := 5.0`, cancelado se a tela sair antes.

## Como ficou

- O Desistir é o próprio botão Fugir com outro texto: com `ranked`, o `_meet_tamer` o mostra de novo como "Desistir" e esconde a Mochila. A pergunta usa o `LeagueGuard.ask`, que ganhou o título (`"Batalha"`).
- O fim mostra o resultado de Domador ("Você venceu Tomás!") e, embaixo, "+28 Glória · Glória: 1.268" (`ranked_text`). O Desistir mostra "Você desistiu." e a Glória perdida.
- `Session.start_ranked_battle()` zera o `league_run`, porque o servidor encerra a tentativa na Liga.
