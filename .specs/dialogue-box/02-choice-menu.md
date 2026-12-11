# 02. O menu de escolhas

- **Status:** em andamento
- **Depende de:** [01-bigger-box](01-bigger-box.md), [story](../story/) (as escolhas)

## Contexto

Com a caixa da fase 01, os botões de escolha (22 px, Figtree Regular, um botão azul por opção) ficaram pequenos e soltos. O dono escolheu a versão B da prévia ([README](README.md)).

## Requisitos

- **RF-01:** O `StoryChoicePanel` vira um `MarginContainer` com recuo de 110 px à esquerda e um painel `BattleTheme.CHOICE_MENU` (o fundo e a borda da caixa de fala, margens de 12 px), com as opções uma embaixo da outra, a 8 px.
- **RF-02:** Cada opção é uma linha `BattleTheme.CHOICE_ROW` (só a borda, mais apagada, sem fundo), de pelo menos 72 px, com uma setinha dourada desenhada (a cor do foco da luta, com contorno) e o texto em Figtree Bold de 30 px com contorno, à esquerda, quebrando a linha se precisar.
- **RF-03:** Enquanto o dedo está numa opção, ela acende (`CHOICE_ROW_PRESSED`, o azul e a borda do botão da luta); soltar nela, sem arrastar mais de 24 px, escolhe; sair dela apaga.
- **RF-04:** `show_options`, `close` e o sinal `chosen` continuam iguais para Explorar, as salas, as cenas e as missões.

## Critérios de aceite

- [ ] Numa cena ou missão com escolha, as opções aparecem no menu, à direita, acima da caixa, e tocar numa escolhe.
- [ ] Uma opção longa quebra a linha sem sair do menu.
- [x] `godot --headless -d --path client --quit-after 60` roda sem erro nem aviso novo.

## Tarefas

- [x] `CHOICE_MENU`, `CHOICE_ROW` e `CHOICE_ROW_PRESSED` no `BattleTheme`; o menu no `StoryChoicePanel`.
- [x] Prévia renderizada; README, `history.md` e `SYSTEMS.md`.
