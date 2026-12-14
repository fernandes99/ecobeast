# 01. Os bustos dos NPCs

- **Status:** concluída (o busto é opcional; falta o dono conferir no jogo quando tiver um)
- **Depende de:** [tutorial/01](../tutorial/01-lupa.md), [dialogue-voices/03](../dialogue-voices/03-voice-editor.md)

## Contexto

Ver o [README](README.md). Esta fase faz tudo o que o busto precisa no jogo, no servidor e no F2. A arte de cada NPC entra depois, conforme o dono manda as imagens, pelo script desta fase.

## Escopo

- A coluna `npcs.bust` e a rota que a troca.
- O busto, com a expressão pela pontuação, nas falas do NPC.
- A escolha do busto na ferramenta NPC do mapa e na das salas, no F2.
- O script que reduz a arte do dono para o jogo.

## Fora do escopo

- Ver os bustos no F1.
- Criar, renomear ou apagar bustos no F2: um busto é uma pasta de arte.

## Contratos

- **Servidor:** `PUT /v1/editor/npcs/:id/bust` com `{ "bust": "tome" }` ou `{ "bust": null }`, devolvendo `{ id, bust }`. 404 para o NPC que não existe; 400 para um nome fora de `^[a-z0-9_]+$` ou acima de 40 caracteres. O `GET /v1/catalog` passa a mandar a coluna `bust` dos `npcs`.
- **Cliente:** a classe `NpcBust` (`client/ui/components/npc_bust.gd`):
  - `NpcBust.all() -> PackedStringArray`: os nomes das pastas de `res://assets/characters/busts/` que têm o `neutral.png`, em ordem alfabética.
  - `NpcBust.texture(bust: String, expression: StringName) -> Texture2D`: a imagem da expressão (`&"neutral"`, `&"doubt"` ou `&"happy"`), o parado quando ela falta, e `null` sem o parado.
  - `NpcBust.expression_for(text: String) -> StringName`: pela pontuação do fim.
  - `NpcBust.for_npc(npc_id: int, text: String) -> Texture2D`: o busto do NPC para a fala, ou `null`.
- `GameData.set_npc_bust(npc_id, bust)` e `EditorApi.set_npc_bust(id, bust)`, como os da voz.

## Requisitos

**O busto no NPC**

- **RF-01:** `npcs.bust` é texto nulo, com o CHECK `^[a-z0-9_]+$` e até 40 caracteres. Todo NPC de hoje fica sem busto.
- **RF-02:** A rota troca o busto na hora e libera o catálogo novo, como a da voz. O servidor não confere se a pasta existe, porque a arte mora no jogo.

**O busto na fala**

- **RF-03:** A expressão sai do fim da fala, depois de tirar os espaços e as aspas, parênteses e reticências de fechamento: se esse fim tem um "?" (também "?!" e "!?"), é `doubt`; se tem um "!", é `happy`; senão, `neutral`.
- **RF-04:** A conversa ao tocar no NPC na ilha (`exploration_screen.gd`), a conversa e as missões nas salas e na ilha (`quest_conversation.gd`, nas falas com quem fala o NPC) e as cenas (`story_player.gd`, nas falas de um ator que é NPC) mandam o busto do NPC para o `TamerGreetingPanel.say`. A narração e o Domador continuam sem busto.
- **RF-05:** Um NPC sem busto, ou com o nome de uma pasta que não existe no jogo, fala como hoje, sem busto e sem erro.

**A escolha no F2**

- **RF-06:** Na ferramenta NPC do mapa e na das salas, com um NPC escolhido, entra a linha **Busto**, abaixo da Voz, com a miniatura do parado (ou "Sem busto") e o botão **Escolher**.
- **RF-07:** O Escolher abre uma janela com a grade de todos os bustos (`NpcBust.all()`): em cada cartão, o parado e o nome da pasta, e o primeiro cartão é "Sem busto". O do NPC fica marcado. Passar o mouse num cartão mostra as 3 expressões dele lado a lado embaixo da grade.
- **RF-08:** Tocar num cartão grava pela rota e fecha a janela. Se der certo, atualiza o NPC no `GameData` e a miniatura; se falhar, nada muda e o erro vai para a barra do F2. A mensagem de sucesso é "Busto de <NPC>: <busto>." (ou "sem busto").
- **RF-09:** O Ouvir da Voz toca a fala com o busto escolhido, para o dono ver a expressão junto da voz.

**A arte**

- **RF-10:** O dono manda as 3 imagens de um NPC pelo chat. O Claude as guarda em `art-source/busts/<busto>/` como `neutral`, `doubt` e `happy` (o formato que vier), e o `art-source/busts/make_busts.py` gera `client/assets/characters/busts/<busto>/` com as 3 em PNG.
- **RF-11:** O script corta as 3 pelo mesmo retângulo (a união do que não é transparente), reduz as 3 na mesma escala, para a altura do busto da Lupa (154 px no jogo, mostrado a 2 pixels de tela por pixel), com o alfa em 0 ou 255, e alinha pelo meio de baixo. Assim o busto não pula ao trocar de expressão.

## Critérios de aceite

- [ ] Com um busto de teste escolhido para um NPC no F2, tocar nele na ilha mostra o busto; a fala com "?" mostra o de dúvida e a com "!" o empolgado.
- [ ] A mesma escolha aparece na missão e na cena com esse NPC, sem reabrir o jogo.
- [ ] Um NPC sem busto fala exatamente como antes.
- [ ] A grade do F2 lista os bustos das pastas, marca o do NPC e grava a troca; "Sem busto" tira o busto.
- [x] O `expression_for` acerta "Oi.", "Tudo bem?", "Que bom!", "Sério?!", "Vamos!\"" e "Hum..." (neutro).
- [x] Os testes do servidor da rota passam.

## Desenho técnico

- **Criar:** `server/prisma/migrations/<data>_npc_busts/migration.sql`, `client/ui/components/npc_bust.gd`, `client/tools/map_editor/npc_bust_row.gd` (a linha, usada pelos dois painéis, como o `NpcVoiceRow`), `client/tools/map_editor/bust_picker.gd` (a janela da grade), `art-source/busts/make_busts.py`.
- **Alterar:** `server/prisma/schema.prisma`, `server/prisma/seed-data/npcs.json`, `server/src/editor/npcs-editor.{controller,service,dto}.ts`, `server/test/npc-catalog-editor.e2e-spec.ts`; `client/core/data/catalog_schema.gd`, `client/core/data/catalog.gd`, `client/core/autoload/game_data.gd`, `client/tools/map_editor/editor_api.gd`, `npc_panel.gd`, `npc_voice_row.gd`, `client/tools/interior_editor/interior_npc_panel.gd`, `client/screens/exploration/{exploration_screen,quest_conversation,story_player}.gd`.
- **Reutilizar:** o `TamerGreetingPanel.say` com o retrato, sem mudar a caixa.

## Notas da implementação

- Na grade, o parado aparece em 1× (o busto tem uns 155 px de altura e o `PixelArtRect` não reduz abaixo de 1× sem perder o pixel exato), e as 3 expressões embaixo em 2×, como no jogo.
- O `make_busts.py` mede o pixel da arte pelas bordas de cor; numa arte sem grade exato (como a da Lupa, comprimida em webp), ele cai em 1 px e amostra a cada 8 px, o mesmo passo do `make_portraits.py`. As 3 expressões só ficam no mesmo lugar se vierem do mesmo enquadramento; se não vierem, o script ganha um ajuste por imagem, como o da Lupa.
- Conferido sem janela: os scripts compilam, o `expression_for` acerta os casos dos critérios e mais "Será...?", "Olá" e "(Ufa!)", o jogo baixa o catálogo com a coluna e o PUT grava e limpa. Prévias com a arte da Lupa como busto de teste (apagado depois): a fala com o busto de dúvida e a grade do F2.

## Verificação

- Servidor: o e2e da ferramenta NPC (`npc-catalog-editor.e2e-spec.ts`) com a rota nova.
- Sem janela (`client/zz_tmp_check`, apagada no fim): o `expression_for` com as falas dos critérios, o `NpcBust.all()` e o `can_instantiate()` dos scripts mexidos.
- Prévia: a grade do F2 e uma fala com o busto de teste, renderizadas em PNG e mandadas ao dono.
- No jogo, pelo dono: os critérios acima, com o primeiro busto de verdade.

## Tarefas

- [x] A coluna, a rota e o teste.
- [x] O `NpcBust` e o busto nas falas.
- [x] A linha Busto e a grade no F2.
- [x] O `make_busts.py`.
- [ ] O primeiro busto do dono (opcional: o dono seguiu sem, em 2026-12-14).
- [x] O `client/SYSTEMS.md`, o `.specs/history.md`, o README das specs e as tabelas.
