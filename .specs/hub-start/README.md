# hub-start

O jogo começa sem história: o jogador cria o Domador, escolhe 1 entre 3 iniciais e cai no **Hub**, a tela de onde sai tudo. O Hub mostra a equipe de 6 com um Ecobeast em destaque e um botão grande **Explorar**, que abre um mapa novo gerado pelo servidor. Embaixo ficam a Loja, o Refúgio, os Ecobeasts e a Mochila, e no topo o Domador (que abre o Perfil), o nível, as moedas e as Configurações. Liora e as cenas da história ficam guardadas, sem tocar.

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [hub](../hub/), [home-island](../home-island/), [liora-intro](../liora-intro/), [onboarding](../onboarding/), [tamer-appearance](../tamer-appearance/), [team-and-storage](../team-and-storage/)

## Contexto

Desde a [home-island](../home-island/), o app abre em Explorar na ilha casa (Liora), e o Hub virou o menu do Domador, aberto pelo botão Menu do mapa. Depois, a [liora-intro](../liora-intro/) passou o nome e o inicial para as cenas da história.

Em 2026-11-21, o dono mandou a imagem de um Hub de jogo mobile (o Ecobeast grande num pedestal, a equipe embaixo, um botão Play grande e os ícones na barra de baixo) e pediu: "Quero que me ajude a elaborar o inicio do jogo. Eu não quero inicialmente criar um core ou história. talvez no futuro." Ele descreveu:

- depois de criar a conta, o jogador cria o personagem como hoje;
- depois vai para o Hub, com a equipe de 6 e "o primeiro ecobeast de foco", e um botão grande "Explorar", que leva às ilhas de exploração;
- no topo, o nome (que abre o Perfil), o XP, o dinheiro e um botão de configurações;
- embaixo do Explorar, os ícones da Loja, do Refúgio, dos Ecobeasts e da Mochila;
- a tela Ecobeasts mostra os 6 da equipe, com um botão para o Santuário e outro para o Bestiário.

Depois, ele escolheu: o primeiro Ecobeast vem da escolha de 1 entre 3; o Explorar leva "direto para uma ilha randomica", um mapa novo gerado; e o caminho "Refazer o Hub atual" (desmarcar Liora como casa e refazer as telas, sem uma chave entre a história e o Hub).

Claude leu o jogo de hoje:

- `Home.start()` (`client/core/home.gd`) já faz quase todo o caminho sem a casa: sem nome, abre a Aparência com `onboarding`; sem inicial, a escolha de 1 entre 3 (`starter_select`); com os dois, o `Home.go()`, que sem casa abre o Hub.
- Sair do mapa fora de casa e perder uma luta já chamam o `Home.go()`.
- O mapa gerado é o `Router.go_to(&"exploration")` sem `island_id`, o "Explorar zona" da tela Viagem.
- O Hub (`client/screens/hub/hub_screen.gd`) já tem o topo com o avatar, o nome, o nível, a barra de XP (sempre vazia: o Domador ainda não sobe de nível) e as moedas, a fileira de 6 da equipe, os cartões de ação e a barra de abas.
- Não há tela de Perfil nem de Configurações: o Perfil é um placeholder com o `ProfileDebugPanel` (Sair da conta e, só em depuração, Apagar progresso).

## Objetivos

1. Um jogador novo faz login, cria o Domador, escolhe o inicial e chega ao Hub, sem nenhuma cena da história.
2. Todo jogador abre o app no Hub.
3. Explorar abre um mapa novo gerado a cada vez, e sair dele ou perder uma luta volta ao Hub.
4. A equipe, a Loja, o Refúgio, a Mochila, o Santuário, o Bestiário, o Perfil e as Configurações ficam a um ou dois toques do Hub.

## Não objetivos

- O PVP e o PVE: escolher entre os dois no Explorar e ver os outros jogadores no mapa ficam para depois. O Explorar é o lugar onde essa escolha vai entrar.
- A regra para o Domador subir de nível: a barra de XP continua vazia.
- Arte nova para o Hub, o pedestal ou os ícones.
- Apagar Liora, as cenas, a ação Viagem ou a tela Viagem.

## Antiobjetivos

- Um jogador sem inicial chegar ao Hub, ou ficar preso sem caminho até ele.
- Uma cena da história tocar sem a ilha casa.
- Perder o progresso de quem já jogou a introdução de Liora.

## Decisões

Do dono, em 2026-11-21:

| Decisão | Motivo |
| --- | --- |
| O jogo começa sem história | "Eu não quero inicialmente criar um core ou história. talvez no futuro." |
| Criar o Domador, depois o Hub | "quando ele acabar de criar conta vai criar o personagem normalmente. Depois ele vai para uma tela de hub" |
| O primeiro Ecobeast vem da escolha de 1 entre 3 | Ele escolheu "Escolher 1 de 3" |
| Explorar abre um mapa novo gerado, sem lista | "Direto para uma ilha randomica" e "Mapa novo gerado" |
| O Hub de hoje é refeito, e Liora deixa de ser a casa | Ele escolheu "Refazer o Hub atual" |
| O topo: o nome (abre o Perfil), o XP, o dinheiro e as Configurações | O pedido dele |
| Embaixo do Explorar: Loja, Refúgio, Ecobeasts e Mochila | O pedido dele |
| A tela Ecobeasts: os 6 da equipe, o Santuário e o Bestiário | O pedido dele |

Escolhas de Claude (_a revisar_; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Liora deixa de ser a casa por uma migração (`is_home = false`), e não por um campo novo | O jogo já sabe viver sem casa, e o dono religa a casa no F2 quando quiser a história. Religar vai pedir ajustar o Hub, porque ele não é mais o menu do Domador |
| O Ecobeast em destaque é o primeiro da equipe; tocar noutro da fileira o põe em destaque, e tocar no destaque abre o detalhe | O "primeiro ecobeast de foco" do dono. O destaque não é gravado: o líder continua sendo trocado na tela Ecobeasts |
| O Desafiar e as Arenas saem do Hub por enquanto | O Explorar é só exploração; as lutas contra Domadores voltam com o PVP e o PVE |
| A barra de abas de baixo sai | Os 4 ícones e o topo fazem o que as abas faziam |
| A tela Equipe vira a tela Ecobeasts, com os botões Santuário e Bestiário | Ela já mostra e reordena os 6 da equipe |
| O Perfil mostra o Domador, o nome, o nível, as moedas e o botão Aparência | O avatar do Hub hoje abre a Aparência; o Perfil passa a ser o caminho para ela |
| As Configurações têm o volume da música e dos sons, o Sair da conta e, só em depuração, o Apagar progresso | O Sair da conta e o Apagar progresso estão hoje no placeholder do Perfil; o volume é o que um jogo mobile pede primeiro |

## Fora do escopo

- O PVP, o PVE e os outros jogadores no mapa.
- O XP do Domador e a subida de nível dele.
- Mudar o mapa gerado, a luta, a captura, a Loja, o Refúgio, a Mochila, o Santuário ou o Bestiário.
- Desligar a ação Viagem nas ilhas: sem casa, nenhuma ilha é aberta pelo Hub.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-hub](01-hub.md) | Liora sem a marca de casa, o Hub novo (o topo, o destaque, o Explorar e os 4 ícones) e as voltas ao Hub | concluída |
| 2 | [02-ecobeasts-profile-settings](02-ecobeasts-profile-settings.md) | A tela Ecobeasts, o Perfil e as Configurações | concluída |
| 3 | [03-tab-bar](03-tab-bar.md) | A barra de abas no estilo do Clash Royale, com a Home no meio, e a Home como o palco no campo | concluída |
| 4 | [04-game-look](04-game-look.md) | A Home com cara de jogo: o céu da parte do dia, a ilhota de hexágonos do mapa com o Domador e o Ecobeast, os contornos, o selo do nível e o Explorar de jogo | concluída |
| 5 | [05-island-walk](05-island-walk.md) | A ilha maior atrás da Home inteira, o andar por toque com o Ecobeast seguindo, a câmera no Domador, as nuvens em pixel art e a vinheta | concluída |
| 6 | [06-starter-island](06-starter-island.md) | A chegada na ilha do Hub: a criação do Domador por cima dela, os 3 iniciais em hexágonos, o painel com a descrição, o som de sucesso e a fala | concluída |
| 7 | [07-opening](07-opening.md) | A abertura: a câmera de longe entre as nuvens se aproximando do Domador com as falas que apresentam o jogo, a criação no zoom 6 e a música de abertura | concluída |
| 8 | [08-starter-focus](08-starter-focus.md) | O foco nos iniciais: a ilha escurecida com círculos de luz nos iniciais e no Domador, o anel no chão e a seta do Sunnyside balançando em cima de cada inicial | concluída |
| 9 | [09-top-bar](09-top-bar.md) | O topo da Home com o avatar quadrado, o nível e a barra de XP até a ponta, as moedas e a engrenagem; os atalhos Missões e Mochila na direita; a parte do dia na esquerda; e a aba Home sem cobrir o Explorar | concluída |
| 10 | [10-hud-art](10-hud-art.md) | A HUD da Home em pixel art do PixelLab: a moldura dourada, as placas e pílulas de madeira, o Explorar verde e a Batalha lado a lado, a etiqueta de pergaminho e a barra de abas de tábuas | desfeita (voltou à HUD da 09) |
| 11 | [11-hud-code](11-hud-code.md) | O topo da Home desenhado por código (o `HudStyleBox` e o `HudIcon`): o perfil, as moedas com o "+", a engrenagem e o quadrado de Missões no container de aro azul, e a parte do dia só como um ícone discreto, sem a faixa de ponta a ponta e sem a Mochila do lado | concluída |
| 12 | [12-hud-icons](12-hud-icons.md) | Os ícones pintados da folha do dono na Home (a engrenagem e Missões só com o ícone, a moeda, a bússola do Explorar e as espadas da Batalha) e o Explorar à esquerda da Batalha, lado a lado | concluída |
| 13 | [13-figma-hud](13-figma-hud.md) | A HUD da Home do protótipo do Figma, um componente por vez com prévia: o topo com o avatar redondo dourado, a coluna de Missões e Recompensas, a equipe em círculos, o Explorar e a Batalha centralizados e a barra de abas creme | concluída |
| 14 | [14-tab-pages](14-tab-pages.md) | As abas do Hub na linguagem do protótipo do Figma, uma por vez com prévia: o fundo creme, o título marrom, os cartões creme com o degrau, as pílulas de aba e os botões de jogo (`HudPage`); a Loja e o Refúgio já, a tela Ecobeasts e a Mochila depois | substituída pelas 20, 22, 25 e 26 |
| 15 | [15-figma-hud-v2](15-figma-hud-v2.md) | A segunda versão da HUD da Home no Figma: a paleta curta de 5 cores, o topo na faixa creme, o ícone do atlas da parte do dia, a equipe em arco e o Explorar e a Batalha por cima do filete da barra | em andamento |
| 16 | [16-figma-shop](16-figma-shop.md) | A Loja do Figma: a folha creme por cima da Home desfocada, as moedas no filete, o filtro com a pílula Todos, a grade de 4 colunas e o detalhe do item com o Comprar | substituída pela 22 |
| 17 | [17-pixel-tab-bar](17-pixel-tab-bar.md) | A barra de abas em pixel art: o painel de madeira do template do PixelLab em 9-slice, cortado embaixo, com as 5 vagas, e o Explorar e a Batalha em botões de madeira, sem texto | desfeita (voltou à HUD da 15) |
| 18 | [18-blue-hud](18-blue-hud.md) | A HUD azul da Home do Figma: o topo sem faixa sobre um degradê escuro, a paleta de azul escuro, a equipe em 2 linhas de 3 à esquerda, o Explorar e a Batalha à direita, o painel translúcido das abas sem filete e a ilha desfocada em cima e embaixo | concluída (aprovada pelo dono em 2026-12-05) |
| 19 | [19-party-stack](19-party-stack.md) | A equipe da Home numa pilha vertical à esquerda, discreta, que se abre ao toque em coluna com o espaço, o nível e o aro de quem está na ilha, e se fecha sozinha | concluída (aprovada pelo dono em 2026-12-05) |
| 20 | [20-ecobeasts-screen](20-ecobeasts-screen.md) | A tela Ecobeasts nova, aberta pelo botão da barra com o Voltar: o destaque com a arte grande, o Temperamento e o Vínculo, e os 6 cartões na cor do Elemento, com as estrelas dos Genes, o HP e o selo do papel | concluída |
| 21 | [21-first-creatures-genes](21-first-creatures-genes.md) | Os 3 primeiros Ecobeasts do Domador (o inicial e os selvagens das lutas enquanto ele tem menos de 3) nascem com 3 estrelas ou mais: a soma dos Genes de pelo menos 130, a faixa Rara | concluída |
| 22 | [22-shop-screen](22-shop-screen.md) | A Loja nova na paleta azul, aberta pelo botão da barra com o Voltar: o banner de destaque, o filtro, a grade de 3 colunas na cor da categoria e o detalhe com o contador e o Comprar | concluída |
| 23 | [23-blue-footer](23-blue-footer.md) | O rodapé das telas azuis (Ecobeasts e Loja), do Figma: a faixa no pé com o Voltar quadrado e até 2 botões com nome (`HudFooter`) | concluída |
| 24 | [24-menu-music](24-menu-music.md) | A música do Hub e das telas de menu: duas músicas novas do `compose.py` (`hub_1` e `hub_2`) sorteadas pelo `Music.play_list`, sem recomeçar ao trocar de tela | concluída |
| 25 | [25-bag-screen](25-bag-screen.md) | A Mochila na paleta azul, aberta pelo botão da barra com o Voltar: o filtro, a grade de 3 colunas com o "×N" e o detalhe com o Usar e a escolha do Ecobeast pelos cartões da tela Ecobeasts | concluída |
| 26 | [26-refuge-screen](26-refuge-screen.md) | O Refúgio na paleta azul, aberto pelo botão da barra com o Voltar: o banner do descanso com o Curar todos e a equipe em cartões com o HP, o PP, o estado e o selo de pronto; as páginas de aba saem do Hub | concluída |
| 27 | [27-tab-bar-gradient](27-tab-bar-gradient.md) | A barra de abas sem o painel e sem o fundo da aba aberta, só os ícones sobre o degradê do pé, agora `HUD_NAVY_DEEP` e mais suave | concluída |
| 28 | [28-quest-screen](28-quest-screen.md) | A tela de Missões azul, aberta pelo pergaminho e pelo quadro de Explorar: Em andamento e Concluídas, o cartão com a parte na fila do NPC, a barra e as recompensas, e o detalhe com a fala de início, a dica e a continuidade | concluída |
| 29 | [29-explore-hub](29-explore-hub.md) | O Explorar como um hub de destinos: um banner ilustrado por destino (Arquipélago Auralis e Ilhas Errantes, o novo nome do mapa sorteado), com as pílulas e o botão do rodapé; a Liga sai do menu, e o Desistir vai para a placa da porta dela | concluída |
| 30 | [30-profile-screen](30-profile-screen.md) | O Perfil na paleta azul, numa página que rola: o cartão do Domador com o parceiro, a Glória e o título de campeão, 4 destaques com ícone, a faixa de insígnias que abre o Estojo e os números por pílula, com o anel da vitória e as barras por Elemento | concluída |
| 31 | [31-home-showcase](31-home-showcase.md) | A Home como vitrine do parceiro: um fundo pintado e fixo, o `front.png` grande do Ecobeast em destaque num pedestal, o Explorar largo com nome e destino, a Batalha com a Glória, o cartão da missão e os 4 atalhos de baixo em ladrilhos com nome, sem a Home | concluída |
| 32 | [32-top-resources](32-top-resources.md) | A faixa dos recursos no alto da Home: a energia com o relógio na linha, as moedas e as Pérolas numa cápsula só com o "+" dourado, o perfil embaixo e os ícones de pixel art do dono nos ladrilhos, na Batalha, no presente e na moeda | aplicada; falta o dono conferir no celular |
