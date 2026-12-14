# board-battle

A luta passa a acontecer num **tabuleiro de hexágonos**. Cada Ecobeast ocupa um hexágono, age sozinho na sua vez, numa fila pela Velocidade, e na vez dele pode andar e depois usar uma Técnica. As Técnicas ganham alcance e forma no chão, e algumas deixam o chão marcado, como em chamas, por algumas vezes da fila.

A ideia é do dono, em 2026-11-04, inspirada no formato de um jogo tático por turnos que ele mandou em print. Do print vale só o formato: nenhum nome, termo ou visual dele entra no jogo. Ela substitui a [battle-slots](../battle-slots/), da qual fica só o motor com vários Ecobeasts por lado, que serve de base.

A luta nova substitui a de hoje em Explorar zona. A luta atual deixa de ser usada em qualquer lugar, mas o código dela fica no repositório, como legado, até o dono ficar satisfeito com a nova e pedir para apagar.

## Objetivos

- Lutas de 1 contra 1, 2 contra 2 e 3 contra 3 num tabuleiro de 3 × 6 hexágonos. As lutas de Explorar zona continuam 1 contra 1, e as maiores existem na batalha de teste.
- Uma fila de vezes por Velocidade, à mostra no topo da tela. Na sua vez, o jogador anda e depois age.
- Técnicas com alcance, forma e marca no chão, vindas do catálogo e editáveis pelo painel.
- O servidor continua decidindo tudo: caminho, alcance, quem foi atingido, dano, marcas e a vez dos selvagens. O jogo desenha e prevê o que é só visual.

## Decisões

| Decisão | Motivo |
| --- | --- |
| Tabuleiro de 3 colunas × 6 linhas, fixo e sem obstáculos. No futuro ele varia com o bioma e pode ser sorteado | Decisão do dono ("pequeno e fixo por enquanto"). Começou com 6 × 7, e o dono o diminuiu na [06](06-board-look.md) ("3 de largura e 6 de altura"), para os hexágonos ficarem maiores. O servidor manda a lista de hexágonos, para o tabuleiro poder mudar sem mudar o contrato |
| Cada lado começa numa área de 2 linhas: os selvagens nas duas de cima, os do jogador nas duas de baixo, a 3 hexágonos uns dos outros | Decisão do dono, a partir do rascunho da opção "pequeno e fixo" |
| Lutas de 1×1, 2×2 e 3×3 | Decisão do dono |
| Uma fila por Velocidade, com empate sorteado. Cada Ecobeast age sozinho na sua vez, e o jogador joga cada um dos seus quando a vez dele chega | Decisão do dono |
| A fila é montada no começo de cada rodada. Uma mudança de Velocidade no meio da rodada só vale na próxima | Proposta aceita pelo dono: a fila na tela não fica pulando |
| A prioridade das Técnicas não vale no tabuleiro, por enquanto | Proposta aceita pelo dono: na fila, a Técnica é escolhida quando a vez já chegou, e não há nada para a prioridade furar |
| Na vez, o Ecobeast pode andar 1 hexágono e depois agir. As duas partes são opcionais, e andar vem sempre antes de agir | Proposta do planejamento, aceita pelo dono ("faz como você faria"), com 3 hexágonos. Em 2026-11-05, depois de jogar a tela, o dono baixou para 1 ("inicialmente vamos ter um limite de andar apenas um bloco por turno"). O número é _a revisar_ |
| O movimento é o mesmo para todos, e não sai da Velocidade | Proposta aceita pelo dono: a Velocidade já decide a fila, e não deve contar duas vezes |
| Cada Técnica tem alcance, forma, se atravessa os Ecobeasts e uma marca no chão opcional, com a duração. Por enquanto, as formas são um alvo a até N hexágonos e a linha reta | Decisão do dono. Áreas maiores, empurrar e puxar ficam para depois, uma de cada vez |
| No começo, só 3 Técnicas ganham forma: Arranhão (corpo a corpo), Faísca Rápida (linha reta) e Chama Espiral (à distância, deixa o chão em chamas). As outras ficam corpo a corpo, com alcance 1 | Decisão do dono: 2 ou 3 Técnicas no início, e as outras corpo a corpo. A escolha das 3 é _a revisar_ |
| A marca no chão age sobre quem estiver no hexágono **depois de cada vez da fila**, de qualquer Ecobeast, e a duração conta vezes da fila. Passar pelo hexágono andando não aplica nada | Decisão do dono |
| Quem entra depois de uma queda entra num hexágono livre da área de largada do próprio lado, que o jogador escolhe. Quem entra numa troca entra no hexágono de quem saiu. Quem entra só age na rodada seguinte | Proposta aceita pelo dono: entrar em qualquer lugar seria roubado, e entrar onde o outro caiu é quase sempre no meio da briga |
| Item, troca, Esfera e fuga gastam a vez de quem está jogando. A Esfera vale contra qualquer selvagem do tabuleiro, a qualquer distância. A fuga vale para a equipe toda | Decisão do dono, para a Esfera. O resto é a regra de hoje |
| Sem caixa de mensagens: um botão de informação abre o histórico da luta. Na [09](09-hit-feedback.md), veio o log de uma linha, e na [13](13-log-opens-history.md) o botão saiu: tocar no log abre o histórico | Decisão do dono |
| Fim, XP e moedas como hoje: o XP vai para quem esteve no tabuleiro contra o selvagem, e cada selvagem derrubado paga moedas | Regra de hoje, da [progression](../progression/) e da [battle-slots/01](../battle-slots/01-engine-slots.md) |
| As regras ficam no servidor, e o jogo prevê o que é só visual: onde dá para andar e a área de cada Técnica. Um pedido por vez do jogador, e a resposta traz a vez de todos os selvagens até a próxima vez dele | Decisão do dono, depois de comparar com regras no jogo. A captura, o XP e as moedas ficam gravados, e regras no jogo deixariam trapacear neles |
| Pedidos HTTP, como hoje. A luta é desenhada como troca de mensagens (a vez vai, os acontecimentos voltam), para trocar por socket quando houver luta contra outro jogador | Decisão do dono |
| A luta nova nasce em rotas novas, ao lado das antigas, e só toma o lugar da atual em Explorar zona na [05](05-board-actions.md), quando ela já tem Mochila, Esfera, troca e fuga | Escolha do planejamento: cada fase é um commit, e o jogo não pode perder a captura entre eles |

## Fora do escopo

- Tabuleiros sorteados, obstáculos, relevo e o tabuleiro por bioma.
- Áreas maiores que a linha, como a área de 6 hexágonos, empurrar e puxar.
- A prioridade das Técnicas.
- Animações de Técnica. O Ecobeast anda com a folha `walk`, e o resto é estático, com números de dano.
- Luta contra Domador NPC e contra outro jogador, e o socket.
- Apagar a luta antiga. Isso só acontece quando o dono pedir.

## Pré-requisitos

- [battle-core](../battle-core/), [capture](../capture/), [team-and-storage](../team-and-storage/) e [progression](../progression/) concluídas.
- O motor com vagas da [battle-slots/01](../battle-slots/01-engine-slots.md), commitado.
- As folhas `idle.png` e `walk.png` dos Ecobeasts (skill `creature-sprites`). Quem não tem folha aparece com o `front.png` reduzido.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-skill-areas](01-skill-areas.md) | Catálogo: alcance, forma, atravessar e marca no chão das Técnicas, com as 3 primeiras | concluída |
| 2 | [02-board-engine](02-board-engine.md) | Servidor: o motor do tabuleiro, com fila, andar, áreas, marcas, IA, queda, troca, Esfera, fuga e fim | concluída |
| 3 | [03-board-api](03-board-api.md) | Servidor: as rotas da luta no tabuleiro, ao lado das antigas | concluída |
| 4 | [04-board-screen](04-board-screen.md) | Jogo: a tela do tabuleiro, com a vez, andar, Técnicas, os selvagens, a entrada depois de uma queda e o histórico, aberta pelo menu de depuração | concluída |
| 5 | [05-board-actions](05-board-actions.md) | Jogo: Mochila, Esfera, troca e fuga. Explorar zona passa a usar o tabuleiro, e o andar cai para 1 hexágono | concluída (aprovada pelo dono em 2026-12-05) |
| 6 | [06-board-look](06-board-look.md) | Tabuleiro de 3 × 6 e a tela no estilo do print do dono, com o fundo de floresta, cartões, botões grandes e a equipe | concluída (aprovada pelo dono em 2026-12-05) |
| 7 | [07-battle-sprites](07-battle-sprites.md) | As pastas `explore/` e `battle/` de cada Ecobeast, e o tabuleiro com folhas da luta em alta resolução, com idle e walk nas 6 direções | em andamento (Ruvo e Ruvak prontos; falta o Ruvaroth) |
| 8 | [08-board-ground](08-board-ground.md) | O chão do mapa de Explorar na tela inteira, com o limite do tabuleiro; o tabuleiro parado; a interface no pé, sem a equipe, o Trocar, a rodada e o visual da folha de assets | concluída (aprovada pelo dono em 2026-12-05) |
| 9 | [09-hit-feedback](09-hit-feedback.md) | O golpe com tempos: o atacante treme, o efeito da Técnica (a Arranhão, do kit de efeitos), o alvo treme e pisca, o dano sobe zanzando, e o log de uma linha letra por letra | concluída (aprovada pelo dono em 2026-12-05) |
| 10 | [10-battle-ui](10-battle-ui.md) | O visual da tela da luta desenhado pelo Godot (painéis, log e botões com relevo), com os ícones do dono | concluída (aprovada pelo dono em 2026-12-05) |
| 11 | [11-support-skill-effects](11-support-skill-effects.md) | O efeito e o som das Técnicas sem dano, começando pela Rugido Feroz (a explosão marrom da 398 do kit e um rugido gerado) | concluída (aprovada pelo dono em 2026-12-05) |
| 12 | [12-battle-signs](12-battle-signs.md) | O sinal que sobe sobre o Ecobeast: o stat com setas desenhadas ("Ataque" ↓) e o estado novo na cor dele | concluída (aprovada pelo dono em 2026-12-05) |
| 13 | [13-log-opens-history](13-log-opens-history.md) | O "?" sai do topo, e tocar no log abre o histórico | concluída (aprovada pelo dono em 2026-12-05) |
| 14 | [14-quick-dash-effect](14-quick-dash-effect.md) | O efeito e o som da Investida Veloz (o risco marrom da 333 do kit e um zunido com baque gerado) | concluída (aprovada pelo dono em 2026-12-05) |
| 15 | [15-projectile-effects](15-projectile-effects.md) | A Técnica que voa: a Faísca Rápida, com a faísca vermelha da 579 do kit cruzando o tabuleiro, o estouro da 397 no alvo e um chiado gerado | concluída (aprovada pelo dono em 2026-12-05) |
| 16 | [16-status-icons](16-status-icons.md) | O ícone de cada estado em cima da vida do Ecobeast, desenhado pelo Godot, nas cores do dono (queimado vermelho, envenenado verde, confuso rosa) | concluída (aprovada pelo dono em 2026-12-05) |
| 17 | [17-idle-facing](17-idle-facing.md) | O idle do Ruvo nas vistas de lado e o walk de frente e de costas, do PixelLab: parado, o Ecobeast olha para onde andou | concluída (aprovada pelo dono em 2026-12-05) |
| 18 | [18-element-skill-effects](18-element-skill-effects.md) | O efeito de toda Técnica com ícone, do kit de efeitos, na linha de cor do Elemento (Fogo vermelho, Água azul, Flora verde), o projétil da Chama Espiral e o efeito das Técnicas em si mesmo | concluída (aprovada pelo dono em 2026-12-05) |
| 19 | [19-element-skill-sounds](19-element-skill-sounds.md) | O som das 22 Técnicas da 18, gerado por síntese num script só | concluída (aprovada pelo dono em 2026-12-05) |
| 20 | [20-instinct-wind-skills](20-instinct-wind-skills.md) | Ícone, efeito e som do Uivo, da Patada, do Olhar Manhoso, da Lufada Cortante, da Dança do Vento e do Ciclone, com a linha do Vento tingida de verde-água | concluída (aprovada pelo dono em 2026-12-05) |
| 21 | [21-metal-shadow-ice-skills](21-metal-shadow-ice-skills.md) | Ícone, efeito e som da Lâmina Sombria, da Pinça de Aço, da Garra de Picareta, do Beliscão, da Couraça e da Geada Silenciosa | concluída (aprovada pelo dono em 2026-12-05) |
| 22 | [22-earth-ice-mind-skills](22-earth-ice-mind-skills.md) | Ícone, efeito e som da Nuvem de Poeira, do Floco Cortante, do Arremesso de Torrão, do Manto de Neve, do Eco Mental e da Garra de Pedra, com a Terra na linha cinza tingida de marrom | concluída (aprovada pelo dono em 2026-12-05) |
| 23 | [23-battle-effect-states](23-battle-effect-states.md) | Os efeitos que duram: um efeito no corpo para cada estado e para o Protegido, o escudo, as plaquinhas dos atributos, as chamas do Chão em chamas e o painel de depuração F3 | concluída (aprovada pelo dono em 2026-12-05) |
| 24 | [24-ruvak-idle](24-ruvak-idle.md) | O idle do Ruvak nas 5 vistas, do PixelLab, tirado do zip de folha única; o walk continua o do boneco | concluída (aprovada pelo dono em 2026-12-05) |
| 25 | [25-shadow-metal-ice-mind-skills](25-shadow-metal-ice-mind-skills.md) | Ícone, efeito e som da Garra do Eclipse, do Martelo de Ferro, da Lança de Cristal, do Inverno Mudo, do Grito Congelado e da Palavra Guardada | concluída (aprovada pelo dono em 2026-12-05) |
| 26 | [26-feather-wind-skills](26-feather-wind-skills.md) | Ícone, efeito e som da Pena Afiada (com projétil), do Vento a Favor, da Rajada de Penas, da Nuvem de Penas, do Vendaval e do Rasante | concluída (aprovada pelo dono em 2026-12-05) |
| 27 | [27-flora-volt-skills](27-flora-volt-skills.md) | Ícone, efeito e som da Bicada de Folha, da Garra de Espinho, da Asa Semeadora, da Faísca de Alga (com projétil), da Corrente Viva e da Maré Elétrica | concluída (aprovada pelo dono em 2026-12-05) |
| 28 | [28-skill-projectiles](28-skill-projectiles.md) | O projétil das Técnicas que lançam algo: Jato de Maré, Folha Navalha, Lufada Cortante, Floco Cortante, Lança de Cristal, Arremesso de Torrão e Rajada de Penas | concluída (aprovada pelo dono em 2026-12-05) |
| 29 | [29-earth-volt-water-flora-skills](29-earth-volt-water-flora-skills.md) | Ícone, efeito e som do Desabamento, do Abalo Profundo, da Tempestade de Algas, do Esguicho (com projétil), da Poça d'Água e do Laço de Raízes | concluída (aprovada pelo dono em 2026-12-05) |
| 30 | [30-flora-earth-ice-toxin-skills](30-flora-earth-ice-toxin-skills.md) | Ícone, efeito e som do Brotar, do Semear Jardim, da Lama Grudenta, da Areia Movediça, do Chão de Geada e do Espinho Venenoso | concluída (aprovada pelo dono em 2026-12-05) |
| 31 | [31-shadow-toxin-instinct-skills](31-shadow-toxin-instinct-skills.md) | Ícone, efeito e som da Poça Tóxica, da Pena Sombria (com projétil), do Olhar da Lua, do Voo Silencioso, do Eclipse Lunar e do Bote | concluída (aprovada pelo dono em 2026-12-05) |
| 32 | [32-toxin-instinct-insect-skills](32-toxin-instinct-insect-skills.md) | Ícone, efeito e som da Presa Venenosa, da Constrição, do Cuspe Ácido (com projétil), do Golpe de Foice, da Emboscada e da Dança da Foice | concluída (aprovada pelo dono em 2026-12-05) |
| 33 | [33-triangle-area](33-triangle-area.md) | A área Triângulo, de 3 hexágonos (o tocado e os 2 vizinhos do lado de lá), com o 1º toque mostrando a área e o 2º usando, e a Chama Espiral com ela | concluída (aprovada pelo dono em 2026-12-05) |
| 34 | [34-trail-skills](34-trail-skills.md) | As Técnicas de rastro, linha reta sem atravessar que pinta o chão até o primeiro inimigo: Cometa de Brasa, Jato Gotejante, Faísca Rastejante, Semente Saltitante, Cometa de Pólen, Bola de Lama, Estaca de Gelo, Dardo Gotejante e Pena Riscante | concluída (aprovada pelo dono em 2026-12-05) |
| 35 | [35-ground-mark-effects](35-ground-mark-effects.md) | O desenho animado de todas as marcas no chão: penas caindo, redemoinho, espinhos, faíscas, bolhas de lama e de veneno, cristais de gelo, areia puxando, flores e anéis de chuva | concluída (aprovada pelo dono em 2026-12-05) |
| 36 | [36-light-trail-skills-art](36-light-trail-skills-art.md) | Ícone, efeito e som do Raio de Sol, da Lâmina Solar, do Cometa de Brasa, do Jato Gotejante, da Faísca Rastejante e da Semente Saltitante, com o projétil das 5 que lançam algo | concluída (aprovada pelo dono em 2026-12-05) |
| 37 | [37-trail-pincer-skills-art](37-trail-pincer-skills-art.md) | Ícone, efeito e som do Cometa de Pólen, da Bola de Lama, da Estaca de Gelo, do Dardo Gotejante, da Pena Riscante e da Pinça Firme, com o projétil das 5 de rastro | concluída (aprovada pelo dono em 2026-12-05) |
| 38 | [38-dune-support-skills-art](38-dune-support-skills-art.md) | Ícone, efeito e som da Ferroada Paralisante, do Enterrar, do Bote da Duna, da Erva da Bolsa, da Atadura Firme e do Cochilo | concluída (aprovada pelo dono em 2026-12-05) |
| 39 | [39-glimshell-moth-skills-art](39-glimshell-moth-skills-art.md) | Ícone, efeito e som do Ninho de Ervas, do Lampejo, do Casco Prismático, do Halo Protetor, do Raio Prismático e do Pó Arcano, com o projétil das 3 de longe | concluída (aprovada pelo dono em 2026-12-05) |
| 40 | [40-ruvak-new-idle](40-ruvak-new-idle.md) | O idle novo do Ruvak, do PixelLab, animado de frente e na diagonal e parado nas outras 3 vistas, com a ferramenta lendo a exportação em pastas | concluída (aprovada pelo dono em 2026-12-05) |
| 41 | [41-battle-sprite-size](41-battle-sprite-size.md) | O tamanho dos Ecobeasts na luta: o canvas do PixelLab pela altura do catálogo (48 até 0,6 m, 64 até 1,0 m, 80 até 2,0 m e 96 acima), com o desenho do tamanho que vier, a faixa das folhas à mão e a conferência `check_battle.py` | concluída |
| 42 | [42-ruvo-line-pixellab](42-ruvo-line-pixellab.md) | A linha do Ruvo inteira do PixelLab: o idle e o walk do Ruvo, do Ruvak e do Ruvaroth nas 5 vistas, no modelo `dog`, com o boneco do Ruvak só como exemplo | concluída (aprovada pelo dono em 2026-12-05) |
| 43 | [43-custom-pixellab](43-custom-pixellab.md) | A linha do Seedlet do PixelLab (Seedlet, Grovequill e Arbornix), no modelo Custom, com o `battle.json` escolhendo as animações descritas em texto e o walk do Arbornix igual ao voo do idle, e a largura máxima na luta subindo para 96 px | concluída (aprovada pelo dono em 2026-12-05) |
| 44 | [44-galecrest-flying](44-galecrest-flying.md) | O Galecrest voando, do PixelLab: o lado da animação `flying`, as outras vistas pairando e o walk igual ao idle | concluída (aprovada pelo dono em 2026-12-05) |
| 45 | [45-pixellab-batch](45-pixellab-batch.md) | As folhas da luta que chegam do PixelLab, uma linha por Ecobeast: a Nilu, o Nilgar e o Nilgorr primeiro | concluída (todos com folha desde 2026-12-08, conferidos pelo dono) |
| 46 | [46-battle-pace-impact](46-battle-pace-impact.md) | O ritmo e o impacto da luta: a abertura curta, o dobro do zoom com a câmera seguindo a ação, o andar mais rápido, o golpe no ritmo clássico com a vida descendo, o *hit stop*, os avisos grandes, o ×2 e o log de 3 linhas com cores | em andamento |
| 47 | [47-battle-blue-hud](47-battle-blue-hud.md) | A interface da luta no padrão azul da Loja, com as Técnicas sempre à vista (2 toques para atacar), as ações menores, a faixa da vez do outro lado e o Trocar no cartão do Ecobeast do jogador | em andamento |
| 48 | [48-victory-screen](48-victory-screen.md) | A tela de vitória: a faixa dourada com raios e confete, o XP de cada Ecobeast enchendo, as moedas e o XP do Domador contando, em 3 etapas (a tela, os sons e o resto da sequência) | em andamento |
| 49 | [49-board-hp-bar](49-board-hp-bar.md) | A barra de vida em pixel no tabuleiro, com o contorno, o brilho e o branco do dano descendo | concluída |
| 50 | [50-battle-popups](50-battle-popups.md) | Os números e os avisos da luta: o número sem palavras, com as divisas em pixel e a estrela do crítico, e a pílula do atributo com o ícone, que vira o chip | concluída |
| 51 | [51-generic-skill-icons](51-generic-skill-icons.md) | O ícone genérico (só o efeito), o efeito, o projétil e o som das 28 Técnicas que faltavam, em 5 lotes de imagens do dono | concluída |
| 52 | [52-coin-pop](52-coin-pop.md) | A moedinha que sobe quando o último Ecobeast cai: a moeda em pixel art e o som de moeda | concluída |
| 53 | [53-status-vfx](53-status-vfx.md) | Os estados com os efeitos do PVFX Foundry: um efeito do pacote para cada estado, o Paralisado amarelo e o Preso que não quebra | concluída |
| 54 | [54-ground-mark-vfx](54-ground-mark-vfx.md) | As marcas no chão com os efeitos do PVFX Foundry: um efeito do pacote para cada marca, menos o Melado, e a Maré Elétrica como Eletrificado | concluída |
| 55 | [55-skill-vfx](55-skill-vfx.md) | As primeiras Técnicas com os efeitos do PVFX Foundry (Arranhão, Rugido Feroz e Investida Veloz) e o efeito em quem usa | concluída |
| 56 | [56-skill-vfx-batch-2](56-skill-vfx-batch-2.md) | Mais 5 Técnicas com os efeitos do PVFX Foundry, na cor do Elemento (Olhar Manhoso, Beliscão, Couraça, Espinho Venenoso e Nuvem de Poeira) | concluída |
| 57 | [57-skill-vfx-batch-3](57-skill-vfx-batch-3.md) | O terceiro lote de Técnicas com os efeitos do PVFX Foundry (Vento a Favor, Eco Mental, Lâmina Sombria, Garra de Espinho e Espuma Densa) | concluída |
| 58 | [58-skill-vfx-batch-4](58-skill-vfx-batch-4.md) | O quarto lote de Técnicas com os efeitos do PVFX Foundry (Seiva Vital, Maré Restauradora, Foco Restaurador, Tempestade de Pétalas e Brotar) e o nome novo da Palavra Guardada | concluída |
| 59 | [59-skill-vfx-ruvo](59-skill-vfx-ruvo.md) | As Técnicas do ruvo com os efeitos do PVFX Foundry (Fogueira, Fumaça Densa, Bafo Quente, Presa Ígnea e Uivo) | concluída |
| 60 | [60-skill-vfx-batch-6](60-skill-vfx-batch-6.md) | O sexto lote de Técnicas com os efeitos do PVFX Foundry (Cochilo, Garra do Eclipse, Halo Protetor, Geada Silenciosa e Golpe de Foice) | concluída |
| 61 | [61-skill-vfx-batch-7](61-skill-vfx-batch-7.md) | O sétimo lote de Técnicas com os efeitos do PVFX Foundry (Desabamento, Laço de Raízes, Voo Silencioso, Cabeçada Zen e Casca Fechada) | concluída |
| 62 | [62-skill-vfx-batch-8](62-skill-vfx-batch-8.md) | O oitavo lote de Técnicas com os efeitos do PVFX Foundry (Casco Prismático, Dança da Foice, Emboscada, Garra de Pedra e Estalo d'Água) | concluída |

O desenho compartilhado está no [architecture.md](architecture.md).

## Referência

Em 2026-11-04, o dono mandou dois prints de um protótipo de outro jogo: um tabuleiro de hexágonos numa clareira de floresta, com a área vermelha dos inimigos em cima, a verde dos aliados embaixo, a fila de vezes e o painel de ações. Vale só o formato.

Os rascunhos da conversa (os três tamanhos de tabuleiro e a tela) ficaram em `.superpowers/brainstorm/`, fora do repositório.
