# 05. O Enfrentar às cegas

- **Status:** feita (falta o dono conferir no jogo)
- **Depende de:** [03](03-bottom-hud.md) (o cartão Enfrentar), [codex](../codex/) (o que o jogador já viu)

## Contexto

O dono quer que o encontro com um Ecobeast que o jogador nunca enfrentou seja às cegas, para manter a curiosidade: o cartão Enfrentar não conta quem ele é antes da luta (pedido de 2026-12-11).

"Nunca enfrentou" é o "nunca visto" do Bestiário: a espécie não tem linha em `codex_entries`, que ganha o visto quando o Ecobeast entra em campo numa luta ([codex](../codex/README.md)).

## Escopo

- `client/screens/exploration/explore_challenge_card.gd` e `exploration_screen.gd`.
- As espadas do cartão (RF-05).

## Fora do escopo

- O Ecobeast no mapa, que continua com o sprite dele.
- A luta, que mostra o Ecobeast como hoje (e o registra como visto).
- O servidor: o `GET /v1/me/codex` já diz o que o jogador conhece.

## Requisitos

- **RF-01:** Explorar lê o Bestiário (`Session.load_codex`) ao abrir e na volta de cada luta.
- **RF-02:** com um Ecobeast de espécie nunca vista (`Codex.Status.UNKNOWN`), o cartão Enfrentar mostra, no lugar do rosto, a sombra do Ecobeast como a do Bestiário (`CreatureFace.set_silhouette`), com um "?" por cima em Figtree Black 40, `HUD_ICE`, com o contorno `HUD_NAVY_DEEP` de 8; e o nome vira "??? selvagem". O dono escolheu a sombra numa prévia com o "???" em texto, o "?" pintado, um anel dourado, uma névoa azul e outras sombras (azul, com contorno, na cor do Elemento): ela dá a forma, mas não o nome nem o Elemento. Vista ou capturada, o cartão continua como no [03](03-bottom-hud.md).
- **RF-03:** enquanto o Bestiário não chegou, ou se a leitura falhar, o cartão trata a espécie como nunca vista, para não contar quem ela é por engano. Quando ele chega, o cartão à vista se refaz.
- **RF-04:** depois de lutar com uma espécie nova (mesmo fugindo), o próximo da mesma espécie já aparece com o rosto e o nome.
- **RF-05:** as espadas do cartão passam a ser as em pixel art da Batalha da Home (`assets/ui/hud_icons/swords_pixel.png`), no lugar das pintadas (`swords.png`), a pedido do dono.

## Critérios de aceite

- [ ] Com o Bestiário limpo (Debug), o cartão de qualquer Ecobeast mostra a sombra com "?" no círculo e "??? selvagem".
- [ ] Depois de enfrentar um deles, outro da mesma espécie aparece com o rosto e o nome.
- [ ] Uma espécie já capturada aparece com o rosto e o nome desde a entrada no mapa.
