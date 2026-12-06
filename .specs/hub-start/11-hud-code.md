# 11. O topo da Home desenhado por código

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [09-top-bar](09-top-bar.md)

## Contexto

Em 2026-12-03, o dono mandou a imagem de uma Home de jogo mobile e pediu para chegar perto dela, por partes. A imagem tinha:

- no canto, o perfil com o avatar e o painel do nome, do nível e do XP;
- as moedas com o "+" e a engrenagem;
- os atalhos Missões e Mochila em quadrados;
- a equipe num painel comprido, o Explorar amarelo e a barra de abas em ladrilhos.

As duas tentativas do perfil com a ferramenta de interface do PixelLab foram recusadas ("pode desfazer tudo"). A prévia feita só com nós do Godot e código foi aprovada.

Depois, aplicar de uma vez todos os componentes foi recusado ("Volta, vamos fazer aos poucos, mantem só o componente de perfil"). Desde então, cada peça passa por uma prévia renderizada antes de entrar no jogo.

O caminho das peças até a versão aprovada:

- Os ícones do Vector UI Pack da dobo_ui foram trocados por ícones desenhados em código, porque o contorno preto grosso deles ficou estranho.
- O fundo atrás do número das moedas saiu.
- Missões virou um quadrado com o ícone e o nome centralizados, logo abaixo da engrenagem.
- O container passou a seguir a referência dele (o contorno escuro, o aro azul vivo, o filete e o miolo azul), com os cantos redondos e os ícones e textos menores, para ter margem.
- O perfil passou para o mesmo container, com o nome e o nível centralizados dentro do aro e a barra de XP longe da borda.
- A parte do dia virou só um ícone discreto, embaixo do perfil.
- Depois, o dono mandou uma imagem com ícones em pixel art (a engrenagem, um pergaminho, a moeda e as 4 partes do dia em círculos). Eles foram aplicados (menos a moeda) e depois desfeitos a pedido dele ("volte como antes"), voltando os ícones desenhados em código.

## Escopo

- `client/ui/components/hud_style_box.gd` (novo): o `HudStyleBox`, um `StyleBox` desenhado por código. Ele tem a sombra sólida, o contorno, o anel em degradê com o filete, o corpo em degradê vertical e o filete claro em cima. Os cantos são redondos ou chanfrados (`chamfer`, o corte a 45° de uma referência do dono, guardado para depois). Serve em `Panel`, `PanelContainer`, `Button` e `ProgressBar`.
- `client/ui/components/hud_icon.gd` (novo): o `HudIcon`, que desenha a moeda, o "+", a engrenagem, a prancheta e o "!".
- `client/ui/components/day_phase_icon.gd` (novo): o `DayPhaseIcon`, o ícone discreto da parte do dia. O `DayPhaseBadge` sai da Home e fica no projeto, porque o F1 usa os ícones dele.
- `client/screens/hub/hub_profile.gd` (novo): o `HubProfile`, com o perfil e o `container_style` da HUD.
- `client/screens/hub/` (`hub_screen.gd` e `hub_screen.tscn`).
- `client/ui/theme/palette.gd` (as cores `HUD_*`; sai a `HUB_TOP_BAR`).

## Requisitos

- **RF-01 (o container):** As peças do topo usam o mesmo container, de cantos redondos e com sombra embaixo. Ele tem, de fora para dentro: o contorno azul quase preto, o aro azul vivo (mais claro em cima), o filete azul escuro e o miolo azul em degradê leve.
- **RF-02 (o perfil):** O topo não tem mais a faixa escura de ponta a ponta. No canto de cima à esquerda ficam:
  - **O avatar:** no container, com o fundo azul em degradê e um brilho leve. Dentro fica o busto do Domador (o `TamerSprite` aumentado 3 vezes).
  - **O painel:** começa atrás do avatar e termina numa ponta arredondada. Dentro dele, centralizados no aro, ficam o nome (Nunito Black, contornado) e, embaixo, o "Nv. N" com a barra de XP.
  - **A barra de XP:** fica longe da borda e da ponta redonda. O "atual / próximo" fica no meio, centralizado pela altura dos algarismos.
  - **O toque:** tocar no perfil abre o Perfil.
- **RF-03 (as moedas):** No canto de cima à direita, a pílula das moedas no container, com:
  - a moeda dourada desenhada;
  - o número em Nunito Black contornado, sem fundo;
  - o "+" verde redondo, que ainda não faz nada.

  A pílula abre a aba Loja, como antes.
- **RF-04 (a engrenagem):** Ao lado das moedas fica a engrenagem cinza-azulada desenhada, num quadrado no container. Ela abre as Configurações. Apertado, o miolo escurece.
- **RF-05 (Missões):** Logo abaixo da engrenagem, alinhado à direita com ela, fica o quadrado de Missões no container.
  - A prancheta desenhada e o nome ficam juntos no meio.
  - O "!" vermelho fica no canto quando alguma missão está pronta para entregar.
  - Tocar abre a lista das missões, como antes.
  - A Mochila sai do lado da tela e continua na barra de abas.
- **RF-06 (a parte do dia):** A pílula com o nome da parte do dia sai. No lugar dela fica só um ícone pequeno e discreto, sem fundo, com uma sombra leve, solto embaixo do perfil à esquerda (a opção B das três da prévia). É o `DayPhaseIcon`, desenhado em código:
  - **Manhã:** o sol claro.
  - **Tarde:** o sol forte.
  - **Final de tarde:** o sol se pondo na linha.
  - **Noite:** a lua com duas estrelas.
- **RF-07 (os ícones):** Os ícones da HUD são desenhados em código (`HudIcon`), sem o contorno preto grosso dos pacotes. Cada parte tem só uma borda fina na própria cor.

## Fora do escopo (próximos componentes, um por vez e com prévia)

- A etiqueta do Ecobeast, a equipe, o Explorar, a Batalha e a barra de abas.
- O que o "+" das moedas faz.
- O retrato desenhado no avatar; fica o Domador do jogo.

## Critérios de aceite

- [x] O topo mostra o perfil, as moedas com o "+", a engrenagem e Missões no container novo, e a Mochila sai do lado.
- [x] O número do XP fica no centro da barra, e a barra fica longe da borda do painel.
- [x] Missões é quadrado, logo abaixo da engrenagem.
- [x] A parte do dia é só o ícone embaixo do perfil, sem a pílula nem o nome.
- [x] Na chegada (sem nome ou sem inicial), a interface continua escondida.
- [x] O jogo abre a Home sem erro de script.
- [ ] O dono confere no celular.
