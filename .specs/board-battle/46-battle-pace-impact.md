# 46. O ritmo e o impacto da luta

- **Status:** em andamento (feita como protótipo e ajustada pelo dono jogando, em 2026-12-07)
- **Depende de:** [09](09-hit-feedback.md), [10](10-battle-ui.md) e [camera-zoom/02](../camera-zoom/02-battle-zoom.md)

## Contexto

Em 2026-12-07, o dono achou a luta "engessada e lenta" e pediu que ela ficasse "mais divertida". Uma medição numa luta de teste mostrou:

- 9 s entre "Um selvagem apareceu!" e o primeiro comando;
- 6 s por troca de golpes, com tudo em fila (tremor, frase letra por letra, efeito, piscada, frase e pausa);
- quase 1 s por frase sem informação ("andou", "esperou", "Velocidade subiu").

Um protótipo cortou a espera, e o dono ajustou jogando:

- "deixe a luta por padrão com mais zoom, talvez +2";
- "deixe a movimentação de se mover no campo mais rápida";
- "ficou rápido demais as ações [...] tem que dar tempo de ler os textos";
- "diminua a velocidade dos ataques [...] igual como acontecia no pokemon" (o ritmo clássico, sem nome nem visual de outro jogo);
- "vão ter 3 linhas de diálogo e cada linha a partir da primeira vai ficar com uma opacidade maior";
- cores nas frases, depois "perdeu 12 de HP e recuperou 8 de HP pode deixar cor neutra".

## Requisitos

- **RF-01, a abertura:** cada pausa da câmera dura 0,6 s, e cada deslize 0,5 s (eram 2 s e 0,8 s).
- **RF-02, o zoom:** a luta começa com o dobro do zoom em que cabe o tabuleiro 3 × 6 (`START_ZOOM`), preso pelo zoom máximo. Isso substitui o "começa com o zoom 1" da [camera-zoom/02](../camera-zoom/02-battle-zoom.md) RF-08.
- **RF-03, a câmera segue a ação:** no começo de cada vez, a vista desliza 0,25 s até quem age. No golpe, desliza até o meio entre o atacante e a área, e só espera o deslize quando ele é longo. A câmera não se mexe durante a pinça ou o arrasto.
- **RF-04, o andar:** no tabuleiro, o passo e as pernas da animação ficam 1,8 vez mais rápidos (`WALK_SPEED_UP`).
- **RF-05, o golpe no ritmo clássico:**
  1. a câmera desliza e a área acende;
  2. a frase "Ruvo usou Arranhão." é escrita e fica parada para ler;
  3. o atacante avança em direção à área e volta (o tremor fica para as Técnicas em si mesmo);
  4. o efeito da Técnica toca a 0,07 s por quadro;
  5. no impacto, a luta congela um instante (o *hit stop*, de 0,06 s, de 0,14 s no eficaz ou crítico e de 0,22 s no golpe que derruba), e o alvo pisca;
  6. a vida desce aos poucos na barra do tabuleiro e na do cartão (a barra cheia em 1 s, nunca menos de 0,35 s);
  7. só quando a barra para vem a frase do dano.
- **RF-06, os avisos no tabuleiro:**
  - "Muito eficaz!" (dourado), "Pouco eficaz" e "Crítico!" aparecem grandes no corpo do alvo;
  - o número de dano nasce grande e encolhe;
  - a tela treme no golpe eficaz e no crítico;
  - quando um Ecobeast cai, a tela treme mais forte, com um instante em câmera lenta.
- **RF-07, a leitura:** cada frase é escrita a 50 letras por segundo e fica parada 0,6 s depois de completa. "andou", "esperou" e as mudanças de atributo (que já sobem como sinal no tabuleiro) vão só para o histórico.
- **RF-08, o log de 3 linhas:** o log mostra as 3 últimas frases, a nova embaixo. As mais velhas ficam mais apagadas: 35% de opacidade em cima, 60% no meio e 100% embaixo. Um aviso, como "Toque no hexágono verde", ocupa o log sozinho até sumir.
- **RF-09, as cores das frases:** o seu Ecobeast em azul claro, o do outro lado em vermelho claro, "Muito eficaz!" em dourado, "Pouco eficaz." acinzentado e "Crítico!" em rosa forte. O nome da Técnica vem na cor do Elemento dela, um pouco clareada. O HP perdido ou recuperado fica na cor neutra, e o histórico fica sem cor.
- **RF-10, o ×2:** um botão no canto de cima do tabuleiro acelera a luta inteira (×1 e ×2). Ele vale até o jogo fechar.

## Desenho técnico

- **`board_battle_screen.gd`:**
  - as constantes do ritmo (`LINE_BEAT`, `CHARS_PER_SECOND`, `HIT_STOP*`, `SCREEN_SHAKE*`, `KO_SLOW_*`, `START_ZOOM`, `FOLLOW_*`);
  - o *hit stop* e a câmera lenta pelo `Engine.time_scale`, que o `_exit_tree` volta para 1;
  - `_follow` desliza a vista pelo `_set_focus`;
  - `_colorize` pinta a frase em BBCode, com marcas provisórias para um nome não pintar dentro de outro.
- **`board_view.gd`:** `lunge`, `float_callout`, o pulo do número (`_pop`) e o `WALK_SPEED_UP` no `walk`.
- **`HpBar.set_hp(atual, máximo, animate)`:** com `animate`, a barra desce pelo `drain_seconds`. Só a luta pede a animação: as outras telas não mudam.
- **`battle_log_lines.gd`:** o log de 3 `RichTextLabel`s, no lugar do `Message`.
- **Cores:** `UiPalette.BATTLE_LOG_PLAYER`, `BATTLE_LOG_ENEMY`, `BATTLE_LOG_CRITICAL` e `BATTLE_LOG_ELEMENT_LIGHTEN`.

## Verificação

- **Medição sem o depurador, na luta de teste:** antes do ajuste de leitura, o primeiro comando vinha 2,3 s depois do selvagem aparecer, e uma troca de golpes levava 3 s.
- **Os scripts carregam sem erro novo.**
- **A barra de vida:** testada sozinha, aos 0,3 s ela está no meio da descida e termina no valor certo.
- **O log:** renderizado com frases de exemplo.
- **Com o dono:** o ritmo final, jogando.
