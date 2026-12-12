# 04. O fluxo do tutorial

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [03-tutorial-director](03-tutorial-director.md)

## Contexto

As peças estão prontas. Esta fase liga o tutorial ao começo do jogo: o bando chegando na ilha do Hub depois dos parabéns, o Pular, a despedida da Lupa, o Marco `tutorial_concluido` e a migration que poupa quem já jogava ([arquitetura](architecture.md#o-fluxo-fase-04)).

## Escopo

- `client/screens/hub/`: `hub_arrival.gd`, `hub_screen.gd` e `tutorial_flow.gd` (novo, `class_name TutorialFlow`).
- `client/screens/board_battle/board_battle_screen.gd` e o `tutorial_director.gd` (o Pular e a despedida).
- `server/prisma/migrations/<data seguinte à última>_tutorial_done/migration.sql` (só dados).
- O `hub_debug_panel.gd` (o "Luta do tutorial" passa a tocar o tutorial inteiro).

## Interfaces

- `TutorialFlow.MARK := "tutorial_concluido"`.
- `TutorialFlow.pending() -> bool`: o jogador tem Ecobeast e não tem o Marco.
- `TutorialFlow.finish() -> void`: grava o Marco pelo `Session.add_story_marks([MARK])` e abre a Home (`Home.go()`).

## Requisitos

**O começo**

- **RF-01:** Depois dos parabéns da Lupa (fase 01), no mesmo `HubArrival`, com a ilha ainda à vista e a música da abertura tocando: 3 Budflit (`CreatureSprite`) entram por uma beira da ilha e param perto do Domador, a câmera vai até eles, e a Lupa fala:

| Expressão | Fala |
| --- | --- |
| surprised | Ei, olha lá! Um bando de Budflit! |
| curious | Eles estão agitados... acho que querem brigar! |
| happy | Toma, leva o Glimshell e o Hopling! Eu te ensino o resto! |

  Depois, a luta abre com `{"tutorial": true}` e a abertura de sempre (o `BattleIntro` e a música de selvagem).
- **RF-02:** Quem abre o Hub com `TutorialFlow.pending()` (fechou o jogo no meio do tutorial) vê a ilha da chegada, sem a interface da Home, a partir do bando chegando.

**O Pular**

- **RF-03:** Do bando chegando até o fim da despedida, um botão "Pular" no canto de cima à direita, acima do escurecer, pergunta "Pular o tutorial?" (Sim e Não). O Sim chama o `TutorialFlow.finish()`.

**O fim**

- **RF-04:** Depois do Continuar da `VictoryResult`, ainda na tela da luta, a Lupa se despede:

| Expressão | Fala |
| --- | --- |
| happy | Que luta! Você leva jeito, {nome}! |
| explaining | Vou levar esse Budflit para o laboratório estudar. O Glimshell e o Hopling voltam comigo também. |
| happy | Agora é com você: explore as ilhas, capture Ecobeasts e me conta tudo! A gente se vê! |

  E então o `TutorialFlow.finish()`.
- **RF-05:** Se o Marco falhar por rede, a Home abre mesmo assim, e o jogo não mostra o tutorial de novo até o próximo boot. Na próxima abertura, o `pending()` volta a valer e o tutorial começa do bando.

**Quem já joga**

- **RF-06:** A migration `tutorial_done` liga o Marco `tutorial_concluido` a todo jogador que já tem um Ecobeast, como a `intro_skip`:

```sql
INSERT INTO "ecobeasts"."player_story_marks" ("player_id", "mark")
SELECT DISTINCT "player_id", 'tutorial_concluido' FROM "ecobeasts"."creature_instances"
ON CONFLICT DO NOTHING;
```

**O F5**

- **RF-07:** O "Luta do tutorial" do F5 toca o tutorial a partir do bando, sem a abertura nem a criação, e, no fim ou no Pular, volta ao Hub sem mexer no Marco.

## Para conferir

- **Servidor:** `npx prisma migrate deploy` aplica a migration, e o `migrate diff` dá "empty migration". Quem tem Ecobeast ganha o Marco, e quem não tem, não.
- **Sem janela:** o `TutorialFlow` compila, e o `pending()` dá verdadeiro só com Ecobeast e sem o Marco.
- **No jogo, pelo dono:**
  - uma conta nova do começo ao fim;
  - o Pular no meio da luta;
  - fechar o jogo no meio da luta e reabrir;
  - uma conta antiga, que abre direto na Home;
  - o XP, as moedas, a Mochila, a energia, o Bestiário e os contadores iguais antes e depois.

## Como ficou

- **Arquivos:** novos, o `screens/hub/tutorial_flow.gd` (`TutorialFlow`) e o `screens/board_battle/tutorial_skip.gd` (`TutorialSkip`, o Pular com a pergunta no modal azul do `RankedStyle`, que o diretor e a chegada usam); mudados, o `hub_arrival.gd` (os passos `HERD` e `BATTLE`, as 3 falas e o Pular), o `hub_screen.gd` (abre a chegada também com o `pending()` e no F5), o `hub_island.gd` (o bando), o `hub_debug_panel.gd` (o sinal `tutorial_requested`), o `tutorial_director.gd` (o Pular, o `skipped`, o `handle_back` e a `farewell`) e o `board_battle_screen.gd` (a despedida depois do Continuar e o `_leave_tutorial`); e o `ui/components/weather_badge.gd`, pelo erro do "elemento 0" (veja a [fase 02](02-recorded-battle.md#como-ficou)). A migration é a `20270406000000_tutorial_done`.
- **Interfaces:** como na spec, mais `TutorialFlow.pending_for(player)` (a conta pura, que o `pending()` chama com o `Session.player`), `TutorialFlow.open_battle(foco, practice) -> bool` (o `BattleIntro.cover`, o `Router.push` e o `tutorial_finished` ligado ao `finish()` ou, no treino, ao `leave_practice()`), `TutorialFlow.HERD_SPECIES_ID` (45, o Budflit da gravação) e `HERD_SIZE`. Na ilha, `HubIsland.bring_herd(espécie, quantos)`, o sinal `herd_arrived` e o `herd_point()`. O `tutorial_finished` da tela da luta agora sai no fim da despedida ou no Sim do Pular.
- **O que divergiu, e por quê:**
  - O `hub_island.gd` entrou no escopo: o bando anda pelo mesmo `Walker` do Domador. Os 3 Budflit entram pela beira direita da ilha (o hexágono da beira mais perto da linha de cada destino), andam 1,4× mais rápido que o Domador e param nos 3 hexágonos livres mais à direita a 2 do Domador, virados para ele, dando pulinhos. A câmera centra o meio do caminho entre o Domador e o bando na metade de cima da tela (o `focus_area` da chegada), para a caixa de fala não cobrir os dois.
  - O RF-05 (sem rede, o tutorial não volta até o próximo boot) é uma lista estática no `TutorialFlow` com o id de quem saiu do tutorial nesta abertura; o `pending()` a consulta.
  - A despedida acontece com a `VictoryResult` já fechada, por cima do tabuleiro escurecido, uma fala por toque; o Pular continua por cima até o fim dela.
  - Na Home com uma ilha casa (`Home.go()` abrindo Explorar), o tutorial não aparece: ele mora no Hub, que hoje é a primeira tela.
- **Conferido sem janela** (`client/zz_tmp_check`, apagada): o `pending_for` com e sem Ecobeast e com o Marco; uma conta nova chegando ao Hub (o bando de 3 parando a 2 hexágonos, a 1ª fala, o Pular à vista), as 3 falas, a luta tocada por toques reais nos alvos até a vitória, a despedida com o nome e a Home, com o Marco mandado uma vez (o serviço trocado por um dublê); o Pular no meio da luta (o Não fecha a pergunta e a luta segue; o Sim leva à Home) com a rede falhando, e o tutorial não voltando; o Pular na chegada do bando; e o treino do F5 do bando ao fim, sem mandar o Marco. A migration deu o Marco às 2 contas com Ecobeast do banco local, e o `migrate diff` deu vazio.
- **Prévia:** `mockups/04-herd-preview.png` (o bando chegando e a 1ª fala com o busto).
