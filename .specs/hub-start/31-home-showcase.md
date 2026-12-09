# 31. A Home como vitrine do parceiro

- **Status:** concluída (aplicada em 2026-12-09, parte por parte, com a captura de cada uma aprovada pelo dono, que deu o "tudo ok" no fim)
- **Depende de:** [18-blue-hud](18-blue-hud.md) (o topo e a paleta), [19-party-stack](19-party-stack.md) (a pilha que sai), [20-ecobeasts-screen](20-ecobeasts-screen.md) (os brilhos do Elemento), [28-quest-screen](28-quest-screen.md) (as missões) e [29-explore-hub](29-explore-hub.md) (o Explorar)
- **Prévias:** [mockups/home-showcase.png](mockups/home-showcase.png) (a Home de hoje, a A1 e a A2), [mockups/home-showcase-bar.png](mockups/home-showcase-bar.png) (a barra de baixo sem a Home: B1, B2 e B3), [mockups/home-showcase-plate.png](mockups/home-showcase-plate.png) (a placa simples com o HP e o XP), [mockups/home-showcase-avatar.png](mockups/home-showcase-avatar.png) (o avatar: AV1, AV2 e AV3) e [mockups/home-showcase-coins.png](mockups/home-showcase-coins.png) (as moedas e a missão, antes e depois)

## Contexto

Em 2026-12-09, o dono pediu: "Vamos agora melhorar o HUB, eu quero ideias e sugestões para ele, veja referencias e entenda o design que estamos seguindo. Eu quero deixar ele melhor e mais bonito...". Depois ele explicou que, no futuro, um tutorial vai mostrar as telas e o Explorar vai abrir Liora, mas que agora ele quer "apenas melhorar esse HUB", e que "não preciso necessariamente ter esse fundo interativo".

Claude capturou a Home de hoje no jogo e apontou o que pesa nela:

- **A tela está escura e borrada.** Os degradês e o desfoque cobrem mais da metade dela, e as nuvens do tempo viram manchas cinza.
- **O parceiro some.** Ele é um ponto ao lado do Domador.
- **O Explorar e a Batalha são discos iguais e sem nome.** Nenhum dos dois manda na tela.
- **As abas não dizem onde o jogador está.**

As referências (Brawl Stars, Clash Royale, Squad Busters e os artigos sobre a tela inicial de jogo mobile) repetem:

- **Um botão principal**, o maior da tela, numa cor só dele, com espaço em volta, e o único que se anima.
- **Nomes onde o ícone pode confundir.**
- **Pouca coisa disputando a atenção.**
- **O personagem do jogador no centro.**

## Abordagens

| Caminho | Como fica | Decisão |
| --- | --- | --- |
| A, a vitrine do parceiro | Um fundo pintado e fixo, o `front.png` grande do Ecobeast em destaque num pedestal, e o Explorar largo, com nome, numa cor só dele | Escolhido pelo dono ("A, a vitrine"): mostra as melhores artes do jogo, combina com a splash e reaproveita o destaque da tela Ecobeasts |
| B, a ilha polida | A ilha de pixel de hoje, mais clara e com a câmera mais perto | Descartado: continua com o parceiro pequeno e com a tela cheia de chão |
| C, o painel de cartões | O protótipo do começo: um cenário em cima e cartões ilustrados com nome | Descartado: parece um menu, não um jogo |

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A Home vira a vitrine do parceiro | Ele escolheu "A, a vitrine" |
| A ilha da Home não precisa ser interativa | "não preciso necessariamente ter esse fundo interativo" |
| O tutorial e o Explorar abrindo Liora ficam para depois | "não vamos fazer isso agora" |
| A barra de baixo perde a Home e deixa de ser uma barra de abas | "ele já não é mais uma tab, será que tiramos a 'home' de lá e modificamos essa exibição?" Desde as fases 20, 22, 25 e 26, a Loja, o Refúgio, a tela Ecobeasts e a Mochila abrem por cima do Hub, com o Voltar; só a Home ainda era aba, sempre marcada |
| Os 4 atalhos de baixo ficam em ladrilhos azuis com o nome (B2) | Ele escolheu "B2 ladrilhos" na [prévia da barra](mockups/home-showcase-bar.png) |
| A placa continua a pílula da prévia (o ícone do Elemento, o nome e a pílula do nível), agora com o HP e o XP de forma sutil | Ele pediu "Melhore agora a parte do nome e nivel ali", não quis a faixa, o nome solto nem o cartão novos, e respondeu "continue com mesma pegada, só exiba o exp e a vida de forma sutil" |
| O HP e o XP ficam em duas barras finas no pé da placa, sem números (S1), e a placa fica mais simples, como a aba da S2: o fundo escuro translúcido, sem a borda azul | "S1 dentro da pilula, mas podemos deixar a pilula um pouco menos enfeitada? parecida com a pilula que vc mostrou no S2 do hp e xp?" |
| A placa é a quadradinha: cantos de 20 px, o fundo `HUD_NAVY_DEEP` a 60%, sem borda, e o "Nv. 12" só em texto azul-claro | Ele escolheu "Quadradinha" |
| O avatar do topo perde o aro azul | "Agora vamos melhorar o avatar lá no topo, a borda azul ficou muito estranha" |
| A pílula das moedas e o cartão da missão perdem a borda azul e ficam como a placa: o fundo `HUD_NAVY_DEEP` a 60%, sem borda | Ele pediu "Simplificar moedas antes", depois de Claude sugerir passar os dois para o estilo simples |
| O avatar é o AV2: o círculo com o busto sobre o degradê azul e o filete branco a 18%, e o "Nv. 7" numa pílula escura no pé, no lugar do selo redondo | Ele escolheu "Gostei do AV2" |
| O fundo fica desfocado e escurecido (A2), o Explorar é verde, e o destaque se troca pelas setas e pelo deslizar | Ele confirmou as três escolhas que as prévias já usavam ("Confirmo, fecha a spec") |

## Escolhas de Claude (_a revisar_; ao mudar uma, atualize aqui)

| Escolha | Motivo |
| --- | --- |
| O fundo provisório é o `starter_select.webp` (o castelo e o pedestal de pedra), com o pedestal logo acima dos botões | Já está no projeto, é pintado e tem um pedestal. Uma cena própria do dono entra no lugar trocando o arquivo |
| O Ecobeast é o `front.png`, com uns 380 px de altura, em pé no pedestal, com a sombra embaixo e o brilho do Elemento atrás | O `front.png` existe para todos e é a arte mais bonita do jogo |
| A pilha da equipe (`PartyStack`, fase 19) e a etiqueta do Ecobeast (`HubCreatureCard`, RF-08 da fase 18) saem da Home | A placa e as setas fazem o que elas faziam |
| O Explorar mostra embaixo do nome o último destino aberto, guardado no aparelho (`ViewSettings`). Antes do primeiro, "Escolha o destino" | O servidor não guarda o destino, e o nome ajuda a lembrar de onde o jogador parou |
| O Explorar é o único botão que se anima: mantém o pulo leve a cada 3 s e ganha um brilho que passa por ele | A regra do botão principal |
| A Glória embaixo da Batalha vem do `Session.load_ranked()`, chamado ao abrir a Home. Sem resposta, a pílula some | É a mesma leitura da tela de Batalha |
| O cartão da missão mostra a primeira missão aceita e não concluída de `Session.quests`. Sem nenhuma, ele some | Usa o que a tela de Missões já carrega |
| O selo do Refúgio aparece quando algum Ecobeast da equipe está com o HP abaixo do máximo ou com um estado | É quando curar faz diferença |
| O Ecobeast "respira" (cresce 2% na altura, num vaivém lento) | Dá vida à vitrine sem disputar com o Explorar |
| A chegada na ilha (criação do Domador e escolha do inicial, fases 06 a 08) continua na ilha de hoje. A vitrine aparece no fim dela, no lugar da ilha | A abertura e a escolha dependem da ilha. Mudá-las é outra fase |
| A parte do dia não muda a vitrine | Fica para depois, se o dono quiser |
| Na aplicação: o texto do XP usa `HUD_GEAR`, o azul claro da engrenagem | O azul claro da prévia não está na paleta, e o `HUD_BLUE_BRIGHT` some no fundo escuro |
| Na aplicação: com "Pronta!", a barra do cartão da missão encurta até 10 px antes do texto | O "Pronta!" é mais largo que o "3/5" e ficava por cima da barra |
| Na aplicação: os textos de peso 800 usam a fonte nova `ui/theme/fonts/figtree_extra_bold.tres` | O tema só tinha o 700 e o 900 |

## Requisitos

As medidas são da tela de 720 × 1280 do Godot, como nas prévias. Em telas mais altas, o topo fica preso em cima, os botões e os ladrilhos ficam presos embaixo, e o Ecobeast fica no meio do espaço livre.

- **RF-01 (o fundo):**
  - O fundo é o `res://assets/backgrounds/hub_showcase.webp`, hoje uma cópia do `starter_select.webp`, a 75% do tamanho e centrado na largura. Ele acompanha o Ecobeast: em qualquer altura de tela, o pedestal de pedra fica embaixo dos pés dele.
  - Ele fica desfocado (cerca de 7 px) e escurecido com `HUD_NAVY_DEEP` a 35%.
  - Um degradê `HUD_NAVY_DEEP` desce do alto: a 85% no topo, a 60% em 105 px e sumindo em 300 px.
  - Outro sobe do pé: some em 330 px e chega a 97% no meio deles, para o fim da arte nunca aparecer.
  - A ilha, as nuvens, o céu, o desfoque das bordas (`home_edge_blur`) e os degradês de hoje só aparecem na chegada. Depois dela, ficam escondidos.
- **RF-02 (o Ecobeast em destaque):**
  - O `front.png` do Ecobeast em destaque, cortado na parte visível, com 380 px de altura, centrado, com os pés a 965 px do alto. Uma sombra oval, preta a 47% e desfocada, fica embaixo dos pés.
  - Atrás dele fica um brilho redondo de 620 px na cor do Elemento, a 60% no meio e sumindo na borda. Com dois Elementos, os dois brilhos lado a lado, como no `TeamShowcase`.
  - Ele respira: a altura vai a 102% e volta em 2,4 s, sem parar.
  - Tocar nele abre o detalhe (`creature_details`) desse Ecobeast.
  - O destaque começa no primeiro da equipe, como hoje, e não é gravado.
- **RF-03 (a placa):**
  - A placa tem 300 × 84, centrada, a 462 px do alto: cantos de 20 px, o fundo `HUD_NAVY_DEEP` a 60% e sem borda.
  - Dentro ficam o ícone do Elemento (36 px), o nome em Figtree Black de 30 px `HUD_ICE` e, na direita, o "Nv. 12" em Figtree ExtraBold de 21 px `HUD_DIM`.
  - No pé ficam duas barras, a 22 px das bordas, sem números: a do HP (6 px) e, 5 px abaixo, a do XP (4 px, `HUD_BLUE_BRIGHT`), com o trilho branco a 15%. A do HP é `HP_HIGH` e muda para as cores do HP médio e baixo como as outras barras do jogo.
  - Tocar na placa abre o detalhe, como tocar no Ecobeast.
- **RF-04 (a troca):**
  - As setas ‹ › são discos de 52 px, `HUD_NAVY_DEEP` a 60%, com a seta `HUD_ICE`, a 60 px das bordas, na altura do meio do Ecobeast. Elas somem com um Ecobeast só.
  - Uma seta passa para o próximo da equipe (ou o anterior), dando a volta no fim.
  - Deslizar o dedo para o lado no Ecobeast também troca.
  - Na troca, o Ecobeast sai deslizando para o lado e sumindo, e o novo entra do outro lado, em 0,2 s. A placa e o brilho trocam junto.
  - Os pontos ficam 22 px abaixo da placa, um por Ecobeast da equipe, com 10 px e a 22 px um do outro. O do destaque é `HUD_ICE`, e os outros são brancos a 35%.
- **RF-05 (o Explorar):**
  - O Explorar tem 396 × 118, com a borda direita a 24 px da direita da tela e o pé a 18 px acima dos ladrilhos.
  - Ele é verde: o contorno `#104A14` de 4 px e o miolo em degradê de `#7ADE48` a `#2EA028`, com cantos de 30 px e um brilho branco a 27% no alto.
  - Dentro ficam o mapa (92 px) na esquerda, "EXPLORAR" em Figtree Black de 44 px branco com contorno `#104A14` e, embaixo, o último destino em Figtree ExtraBold de 22 px.
  - Ele abre o `explore_menu`, como hoje. O `explore_menu` grava no `ViewSettings` o nome do destino aberto (Arquipélago Auralis ou Ilhas Errantes).
  - A cada 3 s ele dá o pulo de hoje, e uma faixa de brilho branco atravessa o botão em 0,6 s.
  - Sem Ecobeast na equipe, ele fica apagado e parado, como hoje.
- **RF-06 (a Batalha):**
  - O disco de hoje (`HubActionButton`), com o meio a 92 px da esquerda e na altura do meio do Explorar.
  - Embaixo dele fica a pílula da Glória: 92 × 28, cantos de 14, o fundo `RANKED_GLORY_FROM`, a borda `RANKED_GLORY_BORDER` de 2 px e o número em `RANKED_GLORY_TEXT`, de 18 px.
  - Ela abre a tela de Batalha, como hoje.
- **RF-07 (o topo):**
  - O avatar é um círculo de 112 px, a 44 px da esquerda e 32 px do alto (mais a área segura), com o degradê de `HUD_SHOWCASE` a `HUD_NAVY`, o busto do Domador em pixel, ampliado em número inteiro, com o pé no fundo do círculo, e o filete branco a 18% de 2 px. Não tem aro azul.
  - O "Nv. 7" fica numa pílula de 60 × 28 centrada no pé do avatar, cobrindo a borda: o fundo `HUD_NAVY_DEEP` a 86%, cantos de 14 e o texto `HUD_ICE` em Figtree ExtraBold de 16 px. O selo redondo sai.
  - O nome, a barra de XP e o texto do XP ficam a 182 px da esquerda. O texto do XP passa a ter 20 px, no formato "49 / 141 XP".
  - A pílula das moedas tem 138 × 42, com o fundo `HUD_NAVY_DEEP` a 60%, sem borda, a moeda de 30 px e o número branco. Tocar abre a Loja, como hoje.
  - A engrenagem continua como está.
  - Tocar no avatar, no nome ou na barra abre o Perfil, como hoje.
- **RF-08 (o cartão da missão):**
  - Ele tem 300 × 92, a 24 px da esquerda e 176 px do alto (mais a área segura): cantos de 20, o fundo `HUD_NAVY_DEEP` a 60% e sem borda.
  - Dentro ficam o pergaminho (44 px), "Missão" em `HUD_DIM` de 17 px, o título em `HUD_ICE` de 23 px (cortado com "…" se não couber), a barra de 8 px `HP_HIGH` e o "3/5" do progresso. Com a missão pronta, a barra fica cheia e o texto vira "Pronta!".
  - Tocar nele abre a tela de Missões.
  - O pergaminho e o baú da direita continuam como estão.
- **RF-09 (os ladrilhos):**
  - A barra de baixo perde a Home e fica com 4 ladrilhos: Loja, Refúgio, Ecobeasts e Mochila, que abrem as telas de hoje com `Router.push`.
  - Cada ladrilho tem 148 × 124, divididos por igual entre 24 px das bordas, com o pé a 28 px do fundo (mais a área segura): cantos de 26, o fundo `HUD_NAVY_DEEP` a 84%, a borda `HUD_BLUE_DISC` de 3 px e um brilho branco a 5% na parte de cima.
  - Dentro ficam o ícone (62 px) e o nome em Figtree ExtraBold de 20 px `HUD_ICE`, com contorno.
  - O selo é o mesmo alerta do pergaminho (`assets/ui/hub/alert.png`), com 26 px, no canto de cima à direita do ladrilho.
  - Ao tocar, o ladrilho afunda (escala 0,95) e volta.
- **RF-10 (o que fica):** o painel de depuração do F5, o pergaminho com o alerta das missões, o baú, a engrenagem, a música do Hub e a chegada na ilha continuam como estão.
- **RF-11 (o que sai):** a aba Home, a pilha da equipe, a etiqueta do Ecobeast e o selo redondo do nível do avatar. Os arquivos que ficarem sem uso (`party_stack.gd`, `party_bubble.gd` e `hub_creature_card.gd`) são apagados se nenhuma outra tela os usar.
- **RF-12 (a ordem de aplicar):** um componente por vez, cada um com a captura do jogo mandada ao dono antes do próximo:
  1. O fundo e o Ecobeast (RF-01, RF-02 e RF-11).
  2. A placa e a troca (RF-03 e RF-04).
  3. O Explorar e a Batalha (RF-05 e RF-06).
  4. O topo e o cartão da missão (RF-07 e RF-08).
  5. Os ladrilhos (RF-09).

## Fora do escopo

- O tutorial e o Explorar abrindo Liora.
- A cena de fundo definitiva, que é do dono.
- A parte do dia e o tempo mudando a vitrine.
- Mudar a chegada na ilha, a Loja, o Refúgio, a tela Ecobeasts, a Mochila ou o Perfil.

## Critérios de aceite

- [x] O dono escolhe o fundo, a cor do Explorar e a troca do destaque na prévia.
- [x] Cada componente é aprovado na prévia antes de entrar no jogo.
- [x] O dono confere o resultado.
