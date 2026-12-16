# Tour do Hub: arquitetura

O desenho técnico que as 6 fases dividem. O que é regra de produto está no [README](README.md).

## O princípio

O tour não tem servidor próprio: o jogador compra, entra em Liora e aceita a missão pelas rotas de sempre (`Session.buy_item`, a entrada na ilha, `Session.accept_quest`). O tour só **guia e trava os toques** por cima das telas, e grava um Marco por trecho pela rota que já existe (`Session.add_story_marks`). O servidor ganha duas coisas, que não são do tour: o que falta na ilha da vez (fase 02) e os Primeiros passos (fase 03).

## As peças

```
Tour (autoload novo, uma CanvasLayer acima das telas)
  ├─ lê res://tutorial/tour.json (o roteiro, conferido no boot)
  ├─ ouve o Router.screen_changed e os sinais do Session (compra, missão aceita)
  ├─ TutorialOverlay (ui/tutorial/, dividido com a luta do tutorial)
  │     ├─ TutorialSpotlight  (o escurecer com o buraco no alvo)
  │     ├─ a mãozinha
  │     ├─ a fala da Lupa (TamerGreetingPanel com o busto)
  │     └─ o toque travado: só o alvo passa
  ├─ TutorialSkip (o Pular)
  └─ pergunta o alvo à tela da vez: screen.tutorial_target_rect(nome) -> Rect2

TutorialDirector (a luta do tutorial) ── usa o mesmo TutorialOverlay
```

### O overlay dividido (fase 01)

- O escurecer (`TutorialSpotlight`, `tutorial_spot.gdshader`), a mãozinha (o `PixelArtRect` com o balanço), a caixa da Lupa com o lugar escolhido para não cobrir o alvo (`_place_box` e `_covered`), o seguir do alvo que se move (`_follow_target`, `_steady`) e o toque travado (`_input` e `_passes`) saem do `tutorial_director.gd` para `client/ui/tutorial/tutorial_overlay.gd` (`class_name TutorialOverlay`). Os arquivos do escurecer e o `TutorialSkip` vão para `client/ui/tutorial/` também.
- O `TutorialDirector` da luta passa a montar um `TutorialOverlay` e fica só com o que é da luta: a gravação, os passos `turn` e `auto`, o `hold` e a despedida. A luta do tutorial tem que ficar **igual**, passo por passo; é o anti-objetivo principal da fase.
- O overlay recebe um anfitrião (`host`), um objeto com o `tutorial_target_rect` (o `Rect2` global, ou `Rect2()` quando o alvo ainda não existe) e, se quiser, o `tutorial_hits` e o lugar da caixa. A luta passa a tela dela; o `Tour` passa a tela da vez ([fase 01](01-tour-overlay.md#o-anfitrião)).

### O autoload `Tour` (fase 01)

Um autoload é um nó que o Godot cria sozinho no boot e que vive o jogo inteiro, por cima de toda troca de tela; os outros (`Router`, `Session`, `BattleIntro`) são assim. O tour precisa de um porque atravessa telas: a Home, a Loja, o Explorar, o Arquipélago e o mapa de Liora.

- `client/core/autoload/tour.gd` (ou `.tscn`, como o `BattleIntro`), registrado no `project.godot`, com uma `CanvasLayer` acima das telas e abaixo do `BattleIntro`.
- `Tour.start(trecho: StringName, treino := false) -> void`, `Tour.is_running() -> bool`, `Tour.pending() -> StringName` (o primeiro trecho sem Marco do jogador, ou vazio), `Tour.notify(evento)`, `Tour.handle_back() -> bool` e os sinais `section_finished(trecho)` e `skipped`. O `Tour` passa a ser o último filho da raiz quando um trecho começa, porque o `_input` vai do último nó para o primeiro e a trava tem que ver o toque antes das telas.
- O `Tour` lê o alvo da tela que o `Router` mostra (`Router.current_screen()`), quando ela tem `tutorial_target_rect`. Até o alvo existir e parar de se mexer (a tela carregando, uma animação), o overlay escurece sem buraco e espera, como o `_steady` da luta. Um alvo que não aparece em 10 s pula o passo e avisa no log de depuração; isso atende o anti-objetivo de não travar.
- O voltar do aparelho, com o tour rodando, só funciona quando o alvo é o Voltar; senão, abre o Pular.

### O roteiro (fase 01)

`res://tutorial/tour.json`, ao lado do `steps.json` da luta, conferido no boot pelo mesmo caminho (um erro abre "Erro nos dados do jogo"). Uma lista de trechos, cada um com o Marco e os passos. Cada passo tem:

- `screen`: a tela onde ele acontece (o id do `Router.SCREENS`). O passo espera essa tela aparecer.
- `say`: as falas, cada uma com o texto e a expressão da Lupa (`neutral`, `happy`, `explaining`, `curious`, `surprised`), com `{nome}` e `{inicial}`.
- `target`: o alvo aceso, por nome, ou nada. Os nomes do tour: `tile:shop`, `button:battle`, `button:explore`, `button:back`, `card:first_steps`, `shop:item:<slug>`, `shop:buy`, `banner:wild`, `banner:archipelago`, `island:open:first`, `island:progress`, `island:next`, `npc:offer`.
- `await`: o que encerra o passo. `next` (um toque em qualquer lugar), `tap` (o toque no alvo, que passa para a tela de baixo) ou `event:<nome>` (um sinal do jogo, com o toque no alvo liberado até ele chegar). Os eventos: `bought` (a compra deu certo), `quest_accepted`, `quest_declined`.
- `free` (opcional): a fala fica na tela com o alvo aceso até um toque; depois o overlay solta a tela, e o toque fica livre até o `await` chegar. É o passo 17, em que o jogador anda até o NPC e conversa com ele. Enquanto outra tela estiver na frente (uma sala, uma luta), o `Tour` espera; quando o mapa de Liora volta, ele segue esperando o evento. Se a tela de Explorar sair de Liora (`Home.go()`, outra ilha), o `Tour` fecha sem gravar o Marco.
- `quantity` (opcional, só no alvo `shop:buy`): o `Tour` chama `tutorial_set_quantity(n)` da tela da Loja, que põe a quantidade no painel aberto antes de acender o Comprar.
- `skip_if` (opcional): `no_offer`, para pular os passos 17 e 18 quando Liora não tem NPC com "!".

### Os alvos nas telas

Cada tela do tour ganha `tutorial_target_rect(nome: String) -> Rect2`, o retângulo global do alvo, ou `Rect2()` se ele não existe nela. A luta já tem o dela.

| Tela | Alvos | Arquivo |
| --- | --- | --- |
| Home | `tile:shop`, `button:battle`, `button:explore`, `card:first_steps` | `screens/hub/hub_screen.gd` |
| Loja | `shop:item:<slug>`, `shop:buy`, `button:back` | `screens/shop/shop_screen.gd` e `shop_item_panel.gd` |
| Explorar | `banner:wild`, `banner:archipelago` | `screens/explore_menu/explore_menu_screen.gd` |
| Arquipélago | `island:open:first`, `island:progress`, `island:next` | `screens/archipelago/archipelago_screen.gd` |
| Mapa de Liora | `npc:offer` (o NPC com "!" mais perto do Domador que não tem cena própria da história, porque o `_talk` toca a cena no lugar da conversa de missão; a câmera vai até ele) | `screens/exploration/exploration_screen.gd` |

O painel de compra continua aberto depois de comprar, e o Voltar com ele aberto só o fecha (`shop_screen.gd`, `handle_back`); por isso o roteiro tem dois toques no Voltar (passos 5 e 5b).

### Os eventos

O `Session` emite `item_bought(item_id, quantity)` depois do `buy_item` com sucesso e `quest_accepted(quest_id)` depois do `accept_quest` com sucesso. A recusa não passa pelo `Session` (a conversa só fecha), então a `QuestConversation` (`screens/exploration/quest_conversation.gd`) emite `declined(quest_id)`, e a tela de Explorar repassa ao `Session.quest_declined`. O `Tour` ouve os sinais do `Session`; as telas não conhecem o `Tour`.

Na chegada em Liora, o trecho 3 só começa quando o `Story` não está tocando nenhuma cena (as cenas automáticas e de área da chegada tocam antes).

### Quando cada trecho começa (fases 05 e 06)

- **`tour_hub`:** a Home abre com o Marco `tutorial_concluido` e sem `tour_hub`. Para o jogador novo, é logo depois da despedida da luta (`TutorialFlow.finish()` → `Home.go()`).
- **`tour_arquipelago`:** emenda no fim do `tour_hub`. Quem fechou o jogo nele recomeça na Home, do passo 9.
- **`tour_liora`:** a tela de Explorar abre em Liora (a primeira ilha do Arquipélago, a de menor `archipelago_order`) sem `tour_liora` e com `tour_arquipelago`. O Marco `tour_arquipelago` é gravado quando esse mapa abre, e o trecho 3 começa ali.
- **O Pular** grava os 3 Marcos de uma vez e fecha o overlay onde o jogador estiver.
- **Sem rede**, um Marco recusado não trava: como no `TutorialFlow`, o trecho não volta até o próximo boot.
- **O F5 do Hub** ganha "Tour do Hub", que toca os 3 trechos sem gravar Marco, para o dono conferir.
- **A migration** `tour_done`, só de dados, dá os 3 Marcos a quem já tem `tutorial_concluido`.

## O que falta na ilha (fase 02)

- O `GET /v1/me/archipelago` passa a mandar, na ilha aberta de maior ordem que ainda não abriu a próxima, o `progress`: `{ tamers: { done, required }, arenas: { done, required }, quests: { done, required } }`, pelas mesmas contas de `server/src/domain/islands/archipelago.ts` que decidem a abertura. Uma condição que a ilha não tem não vem (`required` 0 fica de fora).
- O `ArchipelagoIsland` do cliente ganha o `progress`, e a tela do Arquipélago passa para o padrão azul das telas do Hub (`ShopStyle`, `HudStyleBox`, `HudFooter`), com o que falta no cartão da ilha da vez. O desenho sai de uma prévia que o dono aprova antes de aplicar.

## Os Primeiros passos (fases 03 e 04)

### O banco

- `first_step_kinds` (catálogo, ids fixos): `counter` (um contador do Domador), `quests_claimed` (as missões de ilha entregues), `ranked_team` (Ecobeasts no time de batalha), `badges` (as insígnias de Arena).
- `first_steps` (catálogo): `id`, `position` (única, maior que 0), `title` (1 a 60 caracteres), `first_step_kind_id`, `counter_id` (só no `counter`), `amount` (maior que 0), `coins`, `pearls`, `item_id` e `item_quantity` (juntos), com um CHECK que pede o `counter_id` só no `counter`.
- `player_first_steps`: `player_id`, `first_step_id`, `base` (o valor do que conta no momento em que a lista começou, para não contar o que veio antes), `claimed_at` (nulo até pegar).

As tabelas novas mudam juntas o `schema.prisma` e a `.specs/game-data/architecture.md`, com a migration. Elas não entram no catálogo baixado nem no `catalog_schema.gd`: como as missões de ilha, o jogo recebe a lista pronta pela rota do jogador ([fase 03](03-first-steps-server.md)).

### As rotas

- `GET /v1/me/first-steps`: a lista em ordem, com o título, a meta, o progresso (`valor de agora − base`, até a meta), o presente e se já foi pego. As linhas de `player_first_steps` nascem na primeira chamada em que o jogador tem o Marco `tutorial_concluido`, com o `base` de cada uma; antes disso, a lista vem vazia. O jogo chama a rota logo depois de gravar esse Marco, então o cartão já existe no passo 8 do tour. O `ranked_team` conta o time de agora, sem `base`.
- `POST /v1/me/first-steps/:id/claim`: recusa o que não chegou à meta ou já foi pego; entrega o presente numa transação, como a entrega das missões de ilha, e devolve o passo e os saldos de moedas e Pérolas.
- Testes do servidor: o `base` não conta o que veio antes, a recusa antes da meta e na segunda vez, e o presente entregue uma vez só.

### No jogo

- O `Session` carrega a lista com o jogador e depois de cada luta e de cada missão entregue.
- O cartão na Home (perto do `HubQuestCard`) e a pílula "Primeiros passos" na tela de Missões, desenhados a partir de uma prévia aprovada pelo dono antes de aplicar.

## O que não muda

- A luta do tutorial, a não ser o diretor passar a usar o overlay dividido e o texto da última fala da despedida (`TutorialDirector.FAREWELL`), que muda na fase 05.
- A Loja, a compra, a entrada nas ilhas, a conversa de missão e o aceite, a não ser os sinais novos do `Session` e o `tutorial_target_rect` de cada tela.
- O mapa sorteado: a fase 02 da `auralis` continua adiada.

## Para conferir

- **Servidor:** os testes dos Primeiros passos e do `progress` do Arquipélago; a migration `tour_done` dá os Marcos só a quem tem `tutorial_concluido`; o `migrate diff` vazio.
- **Cliente, sem janela** (o jeito de `client/zz_tmp_check`): o conferidor do `tour.json` recusa um alvo, uma tela e um evento desconhecidos; o `TourScript.pending_mark` com cada combinação de Marcos; a luta do tutorial tocada do bando ao fim com o overlay novo.
- **No jogo, pelo dono:** uma conta nova da criação até o fim do tour em Liora; fechar o jogo em cada trecho e reabrir; o Pular em cada trecho; Liora sem NPC com "!"; recusar a missão; uma conta antiga, que não vê o tour e ganha os Primeiros passos; as moedas descontadas pela compra.
