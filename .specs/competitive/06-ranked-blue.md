# 06. O competitivo azul, com a busca, o aviso das defesas e o resultado

- **Status:** concluída (aprovada pelo dono em 2026-12-07)
- **Depende de:** [05-ranked-look](05-ranked-look.md), [hub-start/23-blue-footer](../hub-start/23-blue-footer.md) (o rodapé) e [hub-start/30-profile-screen](../hub-start/30-profile-screen.md) (o idle de frente e as pílulas)
- **Substitui:** o visual da 05 (o tema escuro, o `RankedUi`, o degradê circular com o `front.png`) e o fim da luta competitiva da [04](04-ranked-flow.md) (RF-08 e RF-09, a linha "+28 Glória · Glória: 1.268")
- **Prévia:** [mockups/ranked-blue-1.png](mockups/ranked-blue-1.png) (Batalha, busca, VS e Histórico) e [mockups/ranked-blue-2.png](mockups/ranked-blue-2.png) (troca do time, Vitória e Derrota)

## Contexto

Em 2026-12-07, o dono pediu: "Vamos fazer agora as telas do fluxo de batalha de ranked. Pode seguir os padrões e estou aberto a qualquer sugestões e acrescimos de ideia, pesquise referencias, quero deixar ela melhor e mais bonita".

O fluxo competitivo era o último aberto pelo Hub ainda no tema escuro antigo. A busca era só o botão escrito "Procurando...", e o fim da luta era uma linha de texto no meio dos outros resultados.

As referências de PvP mobile (Clash Royale, Brawl Stars, Warcraft Rumble, EA FC Mobile) separam o fluxo em momentos: a busca com animação e Cancelar, a apresentação dos dois lados com o nome e o ranque, e uma tela de resultado com a faixa de vitória ou derrota e os pontos contando. Também mostram, ao voltar, o que aconteceu com a sua defesa.

Claude propôs três caminhos: (A) só repintar as telas no azul; (B) o azul e os momentos novos só no jogo, com o servidor como está; (C) o B e as divisões de Glória, que mexem no servidor e no catálogo. O dono escolheu o **B**, com os 4 acréscimos: a tela de resultado, a busca animada, o aviso das defesas e o idle da luta nos Ecobeasts.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| O fluxo segue o padrão das telas azuis | "Pode seguir os padrões" |
| Caminho B: o azul e os momentos novos, sem mudar o servidor | Ele escolheu "B: azul + momentos" |
| A tela de resultado, a busca animada, o aviso das defesas e o idle da luta nos Ecobeasts | Ele marcou os 4 acréscimos |
| As telas ficam como a prévia | "Pode aplicar" |
| As telas estão certas no jogo | "conferido, pode commitar e fazer o push" |

## Escolhas de Claude (_a revisar_)

- **O botão Buscar batalha** é o dourado da Loja, grande, com as espadas, preso em cima do rodapé; o Histórico vai para o rodapé, com a bolinha vermelha das defesas novas.
- **A busca dura pelo menos 1,6 s,** para o radar ser visto mesmo quando o servidor responde na hora. O Cancelar só fecha a busca: o servidor guarda o adversário achado (`pending`), e a próxima busca devolve o mesmo, como já fazia (a regra de não trocar de adversário até achar um fácil continua).
- **O aviso das defesas** lê o histórico quando há defesas novas, e o servidor as dá por vistas nessa leitura (como já fazia ao abrir o histórico). As novas são as N defesas mais recentes, com N = `unseen_defenses`. O histórico aberto pela tela usa as lutas já lidas e marca essas N com a etiqueta "NOVA".
- **O resultado** mostra o seu time de batalha, que a tela de Batalha passa para a luta (`ranked_team`). "Buscar outra" volta à tela de Batalha, que relê o perfil e busca sozinha.
- **O Ecobeast parado de frente** vira um componente (`CreatureIdle`), com o idle da folha da luta e o `front.png` para quem não tem a folha, como no Perfil.

## Requisitos

- **RF-01 (a tela de Batalha):** o fundo azul, o título "Batalha" fixo e, de cima para baixo:
  - o cartão dourado da Glória (o escudo, o número grande e "GLÓRIA", e Vitórias e Defesas à direita);
  - o aviso das defesas novas (RF-03), quando há;
  - "TIME DE BATALHA" com "Trocar ›", e um cartão com os 3 Ecobeasts (o lugar dourado, o ícone do Elemento, o idle de frente sobre o brilho do Elemento, a sombra, o nome e a pílula do nível), o filete e "Média Nv. 31 · 3×3" (ou "Escolha 3 Ecobeasts.");
  - a dica "O seu time também defende: outros Domadores podem desafiá-lo enquanto você está fora.";
  - o Buscar batalha dourado em cima do rodapé, apagado sem time completo, e a recusa em vermelho logo acima dele por 3 s;
  - o `HudFooter` com o Voltar e o Histórico.
- **RF-02 (a busca):** o Buscar batalha passa pelo `LeagueGuard.confirm` e abre a busca por cima: o radar com os anéis, o feixe girando, os pontinhos dourados que acendem quando o feixe passa e as espadas no meio; "Procurando adversário" com os três pontinhos; "Glória 1.240 · times de nível parecido"; e o Cancelar. O voltar do aparelho cancela. Com a resposta (e pelo menos 1,6 s), a busca sai e entra o VS; com recusa, a busca sai e a recusa aparece (RF-01).
- **RF-03 (o aviso das defesas):** com `unseen_defenses > 0`, a tela lê o histórico e mostra um cartão com o escudo, "2 defesas enquanto você estava fora", "1 segurada · 1 perdida", a soma da Glória delas ("+14", verde, vermelho ou cinza) e "›". Tocar abre o Histórico na pílula Defesas. Abrir o Histórico apaga o aviso e a bolinha.
- **RF-04 (o VS):** o fundo vermelho em cima, azul embaixo e escuro no meio; a faixa vermelha do adversário (o nome, "Domador" ou "Domador sombra" e a pílula da Glória) e o time dele; no meio, a medalha dourada com "VS" e os riscos dos lados, "Iniciando batalha..." e a barra dourada dos 5 s; embaixo, o seu time e a sua faixa azul ("Você"). As entradas animadas e as regras da 04 (sem botões, o voltar não faz nada, a luta abre sozinha) continuam.
- **RF-05 (o Histórico):** o fundo azul, o título "Histórico", 3 blocos (Vitórias, Derrotas e a soma da Glória), "Nas últimas N lutas.", as pílulas Todas, Ataques e Defesas e a lista que rola, com o degradê de sumir em cima do `HudFooter` (só o Voltar). Cada luta é um cartão: o círculo verde ou vermelho com as espadas (ataque) ou o escudo (defesa), o nome, a etiqueta "NOVA" com o aro dourado nas defesas novas, "Vitória no ataque · sombra · há 5 h", os rostos do outro time e o delta.
- **RF-06 (a troca do time):** um painel azul por cima, no estilo do Estojo: "Time de batalha", a dica, os 3 lugares no alto (o rosto escolhido ou o número), o filete, a grade dos Ecobeasts (o rosto, o nível, o aro e o número dourados no escolhido), e Cancelar (azul) e Salvar (dourado, apagado até ter 3).
- **RF-07 (o resultado):** no fim da luta competitiva, por cima do tabuleiro: o fundo escurecido com o brilho dourado (vitória) ou vermelho (derrota), a faixa "VITÓRIA" dourada ou "DERROTA" vermelha, que pula ao entrar; "Você venceu Tomás!", "Tomás venceu a luta." ou "Você desistiu."; os seus 3 Ecobeasts; o cartão dourado com o escudo, a Glória contando do número velho até o novo em 1,2 s e a pílula "+28" ou "−14"; as outras linhas do fim, se houver (um marco, por exemplo); e os botões Voltar (azul) e Buscar outra (dourado). Os dois recarregam o Domador e voltam à tela de Batalha; o Buscar outra pede a busca. O voltar do aparelho é o Voltar. Uma falha ao recarregar aparece em vermelho embaixo dos botões.

## Critérios de aceite

- [x] As telas ficam como a prévia, com dados de mentira (conferido na captura).
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo ("conferido, pode commitar e fazer o push").

## Arquivos

- `client/screens/ranked/ranked_screen.gd` (refeito), `ranked_slot.gd`, `ranked_match_card.gd`, `ranked_history_panel.gd` e `ranked_team_picker.gd` (azuis).
- `client/screens/ranked/ranked_style.gd` (novo, no lugar do `ranked_ui.gd`, que sai): o fundo, o título, o cartão dourado, a pílula da Glória, os botões, o painel por cima e o círculo do ícone.
- `client/screens/ranked/ranked_search.gd` (novo): a busca.
- `client/screens/ranked/ranked_result.gd` (novo): o resultado.
- `client/ui/components/creature_idle.gd` (novo): o Ecobeast parado de frente.
- `client/screens/board_battle/board_battle_screen.gd`: o fim competitivo abre o `RankedResult`; sai o `ranked_text`.

## Como ficou

- A prévia saiu de uma cena temporária que pôs as telas num `SubViewport` de 720 × 1280, com um `ApiGameService` de mentira no `Session` e o catálogo da cópia guardada; a cena foi apagada. A busca e o VS têm um `freeze_at` para a captura parar o radar e a barra num instante.
- O `CreatureIdle` encaixa o idle no retângulo com o zoom arredondado para baixo, para os pés não passarem do chão; o Perfil continua com a cópia dele no `ProfileHeroCard`.
- Saem do `UiPalette` as cores do tema escuro do competitivo que ficaram sem uso (`RANKED_DEFENDER`, `RANKED_MEDAL*`, `RANKED_VS_GLOW`, `RANKED_ROW` e `RANKED_ICON_BOX`); a medalha usa as cores da moeda (`HUD_COIN`).
- O "Buscar outra" é a variável estática `RankedResult.search_again`, que a tela de Batalha lê e apaga depois de reler o perfil.
