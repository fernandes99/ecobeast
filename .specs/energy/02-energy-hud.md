# 02. A energia na Home, no aviso e no fim da luta

- **Status:** concluída (conferida pelo dono no jogo em 2026-12-11)
- **Depende de:** [01](01-energy-balance.md), [hub-start/15](../hub-start/15-figma-hud-v2.md)

## Contexto

O jogador precisa ver quanta energia tem, saber quando ganha o próximo ponto e entender por que o Explorar não abre com 0. O dono decide cada peça da HUD vendo uma prévia antes, então esta fase começa pelas prévias e só mexe na Home depois do "aplica".

## Escopo

- O ícone `res://assets/ui/hud_icons/energy.png`.
- A pílula de energia (`HubEnergy`), uma variação da `HubCoins` (`client/screens/hub/hub_coins.gd`), e o relógio do próximo ponto.
- `client/screens/hub/hub_screen.gd`, que põe a pílula no topo.
- O aviso "Sem energia" (`NoEnergyDialog`), aberto pelo `409 NO_ENERGY`.
- O botão Explorar da Home (`hub_explore_button.gd`) e o Desafiar da Viagem (`travel_screen.gd`), apagados com 0.
- `client/screens/board_battle/board_battle_screen.gd`: a volta ao Hub com 0 e o "+5 de energia" do nível.
- `client/screens/hub/hub_debug_panel.gd`: a página Energia no F5.

## Fora do escopo

- O "+" comprar energia e o botão Recarregar do aviso ([03](03-energy-refill.md)).
- Mostrar a energia ou o custo dentro de Explorar.

## Requisitos

- **RF-01:** antes de mexer na Home, Claude renderiza numa cena temporária (`client/zz_tmp_check`, apagada no fim) e manda ao dono:
  - de 2 a 4 ícones de energia, feitos no Godot ou no PixelLab, no tamanho do `coin.png`, que não lembrem o ícone do Elemento Volt;
  - depois do ícone escolhido, a pílula de energia no topo da Home inteira, ao lado das moedas (e das Pérolas, se a `premium-currency/02` já estiver feita), com o relógio;
  - o aviso "Sem energia".
- **RF-02:** a pílula mostra "7/10" e muda com o `Session.player_changed`. Acima do máximo (por recarga), mostra só o número, por exemplo "23".
- **RF-03:** abaixo do máximo, a pílula mostra o tempo até o próximo ponto ("+1 em 06:12"), contado pela hora do aparelho a partir do `energy_next_at`. Ao chegar a zero, o jogo pede o `GET /v1/me` de novo e não soma o ponto sozinho.
- **RF-04:** com 0, o Explorar da Home e o Desafiar da Viagem aparecem apagados. Tocar neles abre o aviso "Sem energia" com o relógio, sem pedir nada ao servidor.
- **RF-05:** qualquer `409 NO_ENERGY` (de uma luta ou do Explorar) também abre o aviso, para o caso de o jogo estar com o saldo velho.
- **RF-06:** no fim de uma luta que veio de Explorar (selvagem, hostil, Domador do mapa ou da ilha), se a energia do fim for menor que `battle_cost`, o resultado mostra "Sem energia." e só o botão "Voltar ao Hub", que leva ao Hub.
- **RF-07:** quando o `progress` traz `energy_gained > 0`, o resultado mostra "+5 de energia" junto do nível novo do Domador.
- **RF-08:** o F5 ganha a página Energia, com o saldo e os botões Zerar, 1 e Encher (`max_energy`), que chamam a rota de teste.

## Critérios de aceite

- [x] O dono escolheu o ícone e aprovou a pílula e o aviso pelas prévias, antes da mudança na Home.
- [x] A Home mostra as pílulas sem cortar o perfil nem a engrenagem, na tela de 720 de largura.
- [x] O Zerar do F5 apaga o Explorar na hora, e tocar nele abre o aviso com o relógio.
- [x] Com 1 de energia, uma luta selvagem leva ao resultado "Sem energia." e o botão "Voltar ao Hub" leva ao Hub.
- [x] Com o relógio em zero, a pílula sobe 1 ponto sem reabrir a Home.
- [x] Subir de nível de Domador na luta mostra "+5 de energia" no resultado.
