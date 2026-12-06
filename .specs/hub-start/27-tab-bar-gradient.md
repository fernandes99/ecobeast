# 27. A barra de abas sem fundo

- **Status:** concluída (aprovada pelo dono em 2026-12-06)
- **Depende de:** [18-blue-hud](18-blue-hud.md)
- **Muda:** o degradê de baixo do RF-01 e o painel do RF-06 da fase 18

## Contexto

Em 2026-12-06, o dono mandou um print do frame do Hub que refez no Figma: "agora vamos ter esse degradê escuro". Ele pediu para tirar o fundo atrás dos ícones da barra de abas: "Não deve ter o fundo dos ícones, o contraste com o degradê deve ser o suficiente". O Figma (nó `190:740` do Ecobeast-Brainstorm) não abriu pela conta conectada, então as medidas do degradê saíram do print, que tem a escala 1:1 do frame de 720 px.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| Os ícones da barra ficam sem fundo | "o contraste com o degradê deve ser o suficiente" |
| O degradê do pé fica mais escuro | "agora vamos ter esse degradê escuro" |

## Escolhas de Claude (_a revisar_)

- **A Home sem o fundo da aba aberta:** o print não tem destaque atrás de nenhum ícone. A Home continua com o ícone um pouco maior.
- **As medidas do degradê**, tiradas do print: `HUD_NAVY_DEEP`, de 0 a 95% nos 330 px de baixo (mais a área segura), quase em linha reta, cheio a 90% dele. O print tinha 220 px, e o dono pediu "pode deixar o degradê mais alto": ficou com 330.

## Requisitos

- **RF-01 (o degradê do pé):** o degradê que sobe do pé da Home é `#000F24` (`HUD_NAVY_DEEP`), de 0 a 95% nos 330 px de baixo, já cheio a 90% dele. Era `#00214C` a 90% em 259 px.
- **RF-02 (a barra):** sai o painel translúcido `HUD_BLUE_DISC` a 58% e sai o fundo `HUD_BLUE` a 45% da aba aberta. Os ícones ficam no mesmo lugar, e o da Home segue maior.
- **RF-03 (os ícones menores):** o dono pediu "todos os ícones estão tudo muito grande, diminua todos eles", nas abas, no Explorar e na Batalha e na Missão e nas Recompensas. Todos ficam 25% menores (escolha de Claude, a revisar):
  - as abas de 96 para 72 px, e a da Home de 106 para 80;
  - os discos do Explorar e da Batalha de 126 para 96 px, com o ícone de 88 × 80 para 66 × 60, o aro de 9 para 7 e o contorno de 4 para 3;
  - a Missão e as Recompensas de 96 para 72 px, com a bolinha de aviso de 32 para 26.
- **RF-04 (o espaço entre os atalhos):** a pedido do dono ("deixe um espaço maior entre os ícones de missão e recompensa"), a Missão e as Recompensas ficam a 28 px uma da outra (eram 12).

## Critérios de aceite

- [x] O script do Hub compila sem erro.
- [x] O dono confere no jogo.

## Arquivos

- `client/screens/hub/hub_screen.gd`: sem o `_tab_panel` e o `On` das abas, com o `BOTTOM_SHADE_*` novo e o `TAB_ICON*`, o `SHORTCUT_SIZE` e o `ALERT_SIZE` menores.
- `client/screens/hub/hub_action_button.gd`: o disco e o ícone menores.
- `client/screens/hub/hub_screen.tscn`: o `separation` do `Shortcuts`.
