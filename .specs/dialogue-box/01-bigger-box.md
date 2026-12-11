# 01. A caixa maior

- **Status:** em andamento
- **Depende de:** [dialogue-voices](../dialogue-voices/) (a caixa e as vozes)

## Contexto

O dono achou a letra da caixa de fala pequena demais fora da luta e aprovou a versão A da prévia ([README](README.md)).

## Requisitos

- **RF-01:** O `TamerGreetingPanel` usa a variação `BattleTheme.DIALOG`: o azul e a borda dos painéis da luta, borda de 4 px, cantos de 26 px, margens de 30 px dos lados, e altura mínima de 230 px desenhados.
- **RF-02:** O texto tem 34 px, Figtree Bold, branco com contorno de 6 px, alinhado em cima; o balão de fala da esquerda sai.
- **RF-03:** `say(texto, voz = {}, nome = "")`: com nome, a plaquinha `BattleTheme.NAME_TAG` (o azul e a borda do botão da luta, Figtree Extra Bold de 28 px) aparece sobre a borda de cima, à esquerda, com 60% da altura acima da borda; sem nome, ela some. O espaço acima da borda é da própria caixa, e nada em cima fica coberto.
- **RF-04:** A seta de "continua" (`more`, 30 px) fica no canto de baixo à direita e só aparece com a linha completa, como antes.
- **RF-05:** As falas que levavam "Nome: " no texto passam o nome à parte: o NPC da ilha e o das missões (`QuestConversation`), os atores e o Domador das cenas (`StoryPlayer`), o Domador NPC que desafia e a prévia da voz no F2.

## Critérios de aceite

- [ ] Em Explorar, falar com um NPC mostra o nome na plaquinha e a fala em letra grande.
- [ ] Numa cena com escolha, a plaquinha não cobre os botões.
- [ ] A narração (placa, cura do Refúgio, abertura do Hub) aparece sem plaquinha.
- [ ] A caixa da luta não muda.
- [x] `godot --headless --path client --quit-after 60` roda sem erro de script.

## Tarefas

- [x] `DIALOG` e `NAME_TAG` no `BattleTheme`; a caixa nova no `TamerGreetingPanel`.
- [x] O nome à parte nas chamadas.
- [x] Prévia renderizada e conferência sem janela; README das specs, `history.md` e `SYSTEMS.md`.
