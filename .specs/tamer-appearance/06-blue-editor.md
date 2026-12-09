# 06. A criação e a Aparência no padrão azul

- **Status:** concluída (prévia aprovada e conferida no jogo pelo dono em 2026-12-08)
- **Prévia:** [blue-editor-preview.png](blue-editor-preview.png)
- **Depende de:** [03-appearance-screen](03-appearance-screen.md), [hub-start/06](../hub-start/06-starter-island.md) (a criação por cima da ilha), [hub-start/23](../hub-start/23-blue-footer.md) (o rodapé) e [hub-start/30](../hub-start/30-profile-screen.md) (o Perfil, que abre a Aparência)
- **Substitui:** o leiaute do `TamerEditor` (abas e opções em botões de texto), da tela Aparência (o tema escuro) e do `TamerCreatorPanel`

## Contexto

Em 2026-12-08, o dono pediu: "Vamos agora melhorar o fluxo de criação do personagem e aparencia, vamos trazer nos padrões de design do projeto e além disso eu quero melhorar a interface e o ux do fluxo, pesquise referencias do tipo e vamos tentar deixar mais bonito essa tela e melhor."

A criação por cima da ilha e a tela Aparência usam o mesmo `TamerEditor`, ainda no tema escuro antigo:
- as peças são botões de texto ("Rosto 1", "Rosto 2"), e só dá para saber como ficam tocando;
- a fileira de abas sai da tela;
- sobra um vazio no painel da criação;
- na Aparência, o Domador fica pequeno num quadro escuro.

Cada lugar tem de 1 a 10 peças, e cada tipo de cor de 6 a 10 paletas.

Os criadores de personagem de referência (o estilo do Pokémon GO e os criadores de pixel art) repetem o mesmo desenho:
- o personagem grande no alto, girando;
- os lugares do corpo em ícones;
- cada peça como uma miniatura desenhada;
- as cores em bolinhas logo abaixo;
- um botão de sortear.

Claude propôs três caminhos: (A) um editor com ícones e miniaturas, (B) um passo a passo e (C) só a troca para o azul. O dono escolheu o A.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A criação e a Aparência seguem o padrão das telas azuis | "vamos trazer nos padrões de design do projeto" |
| Um editor só, com abas em ícone e as peças em miniatura | Ele escolheu "A: ícones e miniaturas" |
| A tela fica como a prévia | "Pode aplicar" |

## Escolhas de Claude (_a revisar_)

- **A miniatura é o próprio Domador experimentando a peça.** O cartão mostra o rascunho com aquela peça (ou sem nada, no "Nenhum"), recortado na parte do corpo que ela veste:
  - a cabeça para Rosto, Cabelo e Chapéu;
  - o tronco para a Parte de cima;
  - as pernas para a Parte de baixo;
  - os pés para o Calçado;
  - o corpo inteiro para o Corpo.

  Assim não há arte nova, e cada peça aparece com a cor e a pele do jogador.
- **Os ícones das abas são pixel art desenhada em código** (bitmaps de 12×12 no `TamerEditorIcons`), para casar com o Domador. Não se gasta geração no PixelLab, e o dono já rejeitou ícones de interface feitos lá.
- **O nome do lugar fica no título da seção,** embaixo das abas: "CABELO", e à direita o nome da peça vestida, em azul. A aba é só o ícone, para os 7 lugares caberem numa fileira sem cortar.
- **O dado sorteia tudo:** o corpo (só os de adulto), a pele, uma peça e uma cor em cada lugar, com "Nenhum" valendo nos lugares que não são obrigatórios. Na criação, ele fica ao lado do Girar, por cima da ilha. Na Aparência, fica no canto do palco.
- **O nome sai do editor.** Na criação, o "Pronto" de quem ainda não tem nome abre por cima o cartão "Como você se chama?", com o campo, a regra das letras e o Confirmar. É o detalhe por cima da Loja e das Missões. A aparência só vai para o servidor depois do nome.
- **O Pronto da criação é o botão dourado** (o Comprar da Loja). Na Aparência, o Salvar vai no `HudFooter` e só acende quando o rascunho muda.
- **Na Aparência, o Domador gira por arrasto no palco** e pelas setas dos lados. Na criação, o arrasto ficaria brigando com a ilha, então continua o botão Girar, agora redondo e com ícone.
- **O `onboarding` da tela Aparência sai.** Ninguém mais o passa desde a `hub-start/06`: a criação é feita por cima da ilha.

## Requisitos

- **RF-01 (as abas):** uma fileira com um botão quadrado por lugar, sem rolar, na ordem Corpo, Rosto, Cabelo, Chapéu, Parte de cima, Parte de baixo e Calçado (a ordem do `layer`, com o Corpo primeiro). Cada botão tem o ícone em pixel. A aba aberta fica em `HUD_BLUE_BRIGHT`, com o brilho; as outras ficam em `HUD_BLUE_DISC`. Um lugar sem peça com arte para o corpo não vira aba, como hoje.
- **RF-02 (o título da seção):** embaixo das abas, o nome do lugar em maiúsculas, no estilo do `ProfileStyle.heading`. À direita vai o nome da peça vestida, ou "Nenhum". No Corpo, vai o nome do corpo.
- **RF-03 (as peças):**
  - Uma grade de cartões, 4 por linha, no estilo dos cartões da Loja: o degradê azul, o aro e o degrau.
  - Cada cartão tem a miniatura do RF-04 e o nome da peça embaixo.
  - O cartão vestido tem o aro `HUD_BLUE_BRIGHT` com o brilho e o selo de "✓" no canto.
  - Nos lugares que não são obrigatórios, o primeiro cartão é "Nenhum".
  - O Corpo mostra os corpos (só os de adulto, menos ao vestir um NPC) com o corpo inteiro.
- **RF-04 (a miniatura):**
  - O `TamerSprite` do rascunho com a peça do cartão, parado no primeiro quadro de frente, recortado na parte do corpo do lugar.
  - O zoom é o maior número inteiro que cabe, pelo `PixelSnap`.
  - Cada miniatura se refaz quando muda a pele, o corpo ou uma cor.
- **RF-05 (as cores):**
  - Depois das peças, vem o título "COR" (ou "PELE", no Corpo) e as bolinhas da paleta, até 8 por linha.
  - A bolinha escolhida tem o aro branco e o "✓".
  - O lugar sem peça vestida não mostra cores.
- **RF-06 (a Aparência):**
  - O fundo e o título "Aparência", como no Perfil.
  - O palco, um cartão no estilo do `ProfileHeroCard`, com:
    - o Domador grande, em pixels inteiros, sobre o brilho azul e a sombra no chão;
    - as setas ◀ ▶ nos lados, que giram pelas 8 direções;
    - o arrasto, que também gira;
    - o dado no canto de cima, à direita.
  - Embaixo do palco, o editor rola entre o palco e o rodapé.
  - O rodapé é o `HudFooter`, com o Voltar e o Salvar. O Salvar fica apagado até o rascunho mudar e mostra "Salvando..." enquanto grava. O erro do servidor aparece em vermelho, acima do rodapé.
  - No modo NPC do F2, o título é "Aparência de <nome>", como hoje.
- **RF-07 (a criação por cima da ilha):**
  - O painel sobe de baixo como uma folha azul, com os cantos de cima redondos e o degradê `HUD_SHOWCASE` → `HUD_NAVY`.
  - No alto da folha, o título "Crie o seu Domador".
  - Depois, o editor, que rola se precisar, e embaixo o "Pronto" dourado.
  - Por cima da ilha, no canto de baixo à direita da parte de cima, ficam os botões redondos Girar e Sortear.
  - O Domador do mapa veste cada mudança, como hoje.
- **RF-08 (o nome):**
  - Quem não tem nome, ao tocar em Pronto, vê por cima o cartão "Como você se chama?", com:
    - o campo de até 16 letras;
    - "De 2 a 16 letras ou números." (em vermelho quando o nome digitado não vale);
    - o Confirmar dourado, apagado até o nome valer;
    - o Voltar, que fecha o cartão.
  - O Confirmar grava o nome e depois a aparência, como o `_store` de hoje.
  - O erro do servidor aparece no cartão.
- **RF-09 (o que continua):**
  - As regras de peça do `TamerEditor`:
    - as peças que não servem no corpo saem;
    - os lugares obrigatórios ganham a primeira peça;
    - a cor padrão é a de outra peça do mesmo tipo;
    - o rosto pega a cor do cabelo.
  - O sinal `changed`.
  - O modo NPC do F2.

## Critérios de aceite

- [x] A prévia da criação e da Aparência, renderizada numa cena temporária, foi aprovada pelo dono.
- [x] O jogo abre sem erro de script (e a Aparência do F2 veste um NPC, com os corpos de criança).
- [x] No jogo, o dono cria um Domador novo (nome por último) e troca a aparência pelo Perfil.

## Arquivos

- `client/ui/components/tamer_editor.gd` (refeito): as abas em ícone, o título da seção, a grade de miniaturas e as bolinhas, e o `randomize()`.
- `client/ui/components/tamer_part_thumb.gd` (novo): a miniatura recortada.
- `client/ui/components/tamer_editor_icons.gd` (novo): os ícones em pixel dos lugares, do girar e do dado.
- `client/screens/appearance/appearance_screen.gd` e `.tscn` (refeitos, montados por código): o palco e o rodapé.
- `client/screens/exploration/tamer_creator_panel.gd` (refeito): a folha azul, o Pronto dourado e o cartão do nome.
- `client/screens/appearance/tamer_stage.gd` (novo): o palco.
- `client/screens/exploration/tamer_name_card.gd` (novo): o cartão do nome.
- `client/screens/hub/hub_arrival.gd`: os botões Girar e Sortear.

## Como ficou

- Os botões do Girar, do Sortear e das setas usam o estilo do `HudFooter` (quadrados de cantos redondos), não círculos: é o botão das outras telas azuis.
- Na miniatura do Rosto e do Cabelo, o chapéu sai; sem isso, o boné cobria o que se escolhe.
- A miniatura para no zoom 5, para os recortes pequenos (o tronco, os pés) não ficarem gigantes.
- O `TOP_RATIO` da criação subiu de 0,48 para 0,44, para caber mais cartões.
- O palco da Aparência tem 30% da altura da tela (até 384), para a janela menor do F2.
- A prévia saiu de uma cena temporária com um `SubViewport` de 720 × 1280 e, na criação, um recorte da prévia antiga da ilha como fundo; a cena foi apagada.
