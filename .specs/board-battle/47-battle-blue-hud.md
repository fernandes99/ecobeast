# 47. A interface azul da luta e o Trocar

- **Status:** em andamento (o dono aprovou a prévia e a opção A; confere jogando)
- **Depende de:** [46](46-battle-pace-impact.md) e do padrão azul da Loja (`ShopStyle`, `HudStyleBox`)

## Contexto

Em 2026-12-07, o dono pediu a interface da luta "no mesmo padrão" da Loja e do Hub, e a opção de trocar o Ecobeast no meio da luta. A troca existe no servidor e na tela (`_open_switch`). Na [08](08-board-ground.md), o botão saiu até o dono decidir onde ele fica.

Duas prévias foram renderizadas sobre o print do tabuleiro:

- **A:** as Técnicas à vista, com 2 toques para atacar;
- **B:** o menu de hoje, com o Atacar dourado.

O dono escolheu a A. O Trocar fica no cartão do Ecobeast dele.

Depois dos prints, o dono pediu o log "apenas um fundo escuro com opacidade, algo mais sutil, sem aquele ícone do lado". Três versões foram renderizadas, e ele escolheu "a 3, sobre o tabuleiro".

## Requisitos

- **RF-01, os cartões:** os dois são cartões azuis do `ShopStyle.card_box`, com o aro na cor do lado (o do selvagem vermelho claro, o seu azul claro, as mesmas cores do log).
  - Dentro de cada um: o rosto e, numa linha, o nome em Figtree Black, os Elementos, o item segurado e a pílula do nível.
  - Embaixo, a barra de vida com o "11/20" à direita e, no seu, a linha do XP.
- **RF-02, o Trocar:** um botão azul à direita do seu cartão, com as duas setas e o nome.
  - Tocar abre a lista da equipe, e a troca gasta a vez, como hoje.
  - O botão apaga sem ninguém vivo na reserva e fora da sua vez.
- **RF-03, o log:** as 3 linhas da [46](46-battle-pace-impact.md) ficam por cima do tabuleiro, logo acima do painel de baixo.
  - O fundo é escuro e translúcido (55%), de cantos redondos e sem aro.
  - Não há mais o balão à esquerda nem o ícone do Elemento no "Muito eficaz!". Isso substitui o RF-05 da [element-icons/02](../element-icons/02-use.md).
  - O log tem altura fixa e fica fora da área do tabuleiro, então quem está em campo não some atrás dele.
- **RF-04, as Técnicas à vista:** as 3 Técnicas ficam sempre no pé, sem o Atacar.
  - Cada uma é um cartão na cor do Elemento: o degradê escuro do Elemento, o aro claro, o ícone da Técnica, o nome e "PP 10/15". O ícone do Elemento no canto sai, porque a cor já diz o Elemento. Isso substitui o RF-03 da [element-icons/02](../element-icons/02-use.md).
  - A escolhida ganha o aro dourado e mais grosso.
  - A que está sem PP ou esperando a recarga fica coberta, com o número da recarga.
  - Segurar mostra o detalhe, como hoje.
  - Tocar escolhe a Técnica, e tocar no alvo a usa. São 2 toques.
  - Sem PP em nenhuma, o Golpe de Esforço toma o lugar das três.
- **RF-05, as ações:** Passar, Mochila e Fugir (ou Desistir) viram uma fileira de botões azuis menores, com o ícone ao lado do nome, embaixo das Técnicas.
- **RF-06, o bloco de baixo:** o seu cartão, as Técnicas e as ações ficam num painel azul-marinho de cantos redondos, que separa a interface do tabuleiro.
- **RF-07, a vez do outro lado:** na vez de um Ecobeast do outro lado, as Técnicas e as ações dão lugar a uma faixa com o rosto dele e "Vez do Galecrest". A faixa tem a mesma altura, e o tabuleiro não muda de lugar ([08](08-board-ground.md)).
- **RF-08, a lista da troca:** ela ganha o estilo azul.
  - O painel é o cartão azul sobre o fundo escurecido, as linhas são cartões azuis e o Voltar é o botão azul.
  - O título é "Trocar Ecobeast" na troca e "Escolha o próximo Ecobeast" depois de uma queda.
- **RF-09, nada de imagem de moldura:** tudo é desenhado pelo `HudStyleBox`, e só os ícones são imagens. O ícone de troca é um SVG branco novo (`ui/icons/swap.svg`).

## Fora do escopo

- A fila de vezes na tela, que o dono tirou na [06](06-board-look.md).
- O dano estimado antes de confirmar, que pede uma rota do servidor.
- O resultado do fim da luta no estilo azul. A competitiva já tem o seu (`RankedResult`).

## Desenho técnico

- **`board_battle_screen.tscn`:**
  - o `Bottom` passa a viver num `PanelContainer` (`BottomPanel`);
  - o `LogBox` sai do `Bottom` e fica na `Column`, entre a `BoardArea` e o `BottomPanel`, sem o `ChatIcon`;
  - o `Controls` ganha o `PlayForm` (o `SkillsGrid`, o `EmergencyButton` e o `ActionsRow`) e o `WaitStrip`;
  - saem o `AttackButton`, o `SkillsBox` e o `SkillsBackButton`.
- **`board_battle_screen.gd`:**
  - saem `_open_skills` e `_close_skills`;
  - `_show_controls` escolhe entre o `PlayForm`, a faixa e o resultado;
  - o `vez_started` do outro lado mostra a faixa;
  - o `_reserve_bottom` mede a forma mais alta, e a faixa ganha a altura do `PlayForm`;
  - saem `_set_log_icon` e `_efficacy_element`.
- **`BoardCreatureCard`:** o estilo azul, o sinal `swap_pressed` e `set_swap_enabled`.
- **`BattleSkillButton`:** o cartão na cor do Elemento, com o nome. O `HudStyleBox` vem de um estilo próprio da luta, o `BattleHudStyle` (`screens/board_battle/battle_hud_style.gd`), que também tem o fundo do log (`log_box`).
- **`NextCreaturePanel` e `NextCreatureRow`:** o estilo azul e o título pelo `open`.

## Verificação

- Prints renderizados da tela da luta, sem servidor de luta, com o tabuleiro de fundo:
  - a sua vez;
  - uma Técnica escolhida;
  - a vez do selvagem;
  - a lista da troca.
- Os scripts carregam sem erro novo.
- **Com o dono:** a troca no meio de uma luta de 2 contra 2, e as Técnicas com 2 toques.
