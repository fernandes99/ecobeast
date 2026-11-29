# 02. A tela da apresentação

- **Status:** concluída
- **Depende de:** [01-showcase-maps](01-showcase-maps.md), [hub-start/07](../hub-start/07-opening.md)

## Contexto

Com as paisagens servidas pela [01](01-showcase-maps.md), falta a tela que as mostra antes do primeiro mapa sorteado: a câmera na diagonal, a troca por fusão e a narração, no jeito da abertura do Hub (`HubArrival`). O desenho e as falas estão no [README](README.md).

## Escopo

- `client/screens/explore_intro/` (nova): a tela `explore_intro`.
- `client/screens/explore_menu/explore_menu_screen.gd` e `client/screens/travel/travel_screen.gd`: o "Explorar randomicamente" e o "Explorar zona" passam pela tela na primeira vez.
- `client/core/autoload/router.gd`: a tela nova.
- `client/core/services/` (`GameService` e `ApiGameService`) e `client/core/autoload/session.gd`: a leitura de `GET /v1/explore-intro`.
- `client/ui/components/day_light_layer.gd`: a hora fixa.
- `.specs/roadmap.md`: as promessas da narração.

## Requisitos

**A entrada**

- **RF-01:** toda entrada no mapa sorteado passa por um ponto só (por exemplo, um `ExploreIntro.enter_random()`), usado pelo "Explorar randomicamente" da escolha do Explorar e pelo "Explorar zona" da Viagem (`travel_screen.gd`): o Domador sem o Marco `intro_explorar` vai para a tela `explore_intro` (`Router.push`, para o Voltar do RF-13 funcionar); quem tem o Marco vai direto para `exploration` (`Router.go_to`), como hoje.
- **RF-02:** a tela abre escura, com "Carregando…", e pede as paisagens (`Session.load_explore_intro() -> Result`). Se a leitura falhar, ela vai direto para `exploration`, sem gravar o Marco.
- **RF-03:** a música de Explorar (`Music.play_explore`) começa com a primeira paisagem e continua na entrada do mapa.

**As paisagens**

- **RF-04:** cada paisagem é desenhada pelo `HexMapView`, com as peças, as pontes e a luz da parte do dia dela (`day_part`), fixa enquanto ela está na tela: a água ondula, a lava corre e brilha à noite, as plantas balançam e, à noite, os vagalumes aparecem no Boreal e na Planície e as luzes das peças acendem. Sem névoa, sem Domador e sem a interface de Explorar.
- **RF-05:** os Ecobeasts de `creatures` aparecem nos hexágonos deles e passeiam como os selvagens de Explorar; tocar neles não faz nada.
- **RF-06:** a câmera começa no canto de cima à esquerda da janela de dentro (sem a margem da [01](01-showcase-maps.md) RF-03, que nunca aparece) e desliza devagar, sem parar, até o canto de baixo à direita, num zoom fixo de pixel inteiro em que o mapa enche a tela. O trajeto leva por volta de 10 s, com um começo e um fim suaves, e a câmera fica parada no fim se a fala ainda não acabou.
- **RF-07:** no topo, uma placa com o `title` da paisagem, no estilo das placas de Explorar (`ExplorePlates`), aparece junto com ela.

**A narração**

- **RF-08:** a caixa de fala (`TamerGreetingPanel`, com a voz da narração `StoryPlayer.NARRATION_VOICE`) mostra a fala da paisagem da vez, escrita letra a letra. As 7 falas estão no README, na ordem das paisagens, e moram no código do jogo (como as da abertura do Hub).
- **RF-09:** o toque no fim de uma fala troca para a paisagem seguinte e a fala seguinte: a placa e a caixa de fala somem, e a vista nova aparece por baixo da antiga, que some em 0,8 s, já com a câmera no canto de cima à esquerda dela. O toque no meio de uma fala completa a fala, como na abertura do Hub.
- **RF-10:** o toque no fim da 7ª fala encerra a apresentação.

**O fim**

- **RF-11:** no canto de cima à direita, o botão Pular encerra a apresentação a qualquer momento.
- **RF-12:** encerrar (pelo fim ou pelo Pular) grava o Marco `intro_explorar` (`Session.add_story_marks`) e vai para `exploration` com uma fusão para o escuro. Se a gravação falhar, a ida ao mapa continua (a apresentação volta na próxima vez).
- **RF-13:** o Voltar do aparelho volta à escolha do Explorar, sem gravar o Marco.

**A hora fixa**

- **RF-14:** o `DayLightLayer` ganha uma hora fixa opcional, que vale no lugar do `WorldClock` enquanto estiver definida. A apresentação usa o meio da parte do dia de cada paisagem (pelas faixas de `day_phases` do catálogo). Explorar e a luta continuam no relógio do mundo.

**O roadmap**

- **RF-15:** o `roadmap.md` ganha as promessas da narração que o mapa sorteado ainda não cumpre: as construções raras, os itens escondidos, as Arenas e insígnias e os Domadores únicos do mapa sorteado.

## Fora do escopo

- Rever a apresentação depois.
- Arte nova, música nova ou som de transição.
- Os Domadores NPC nas paisagens.

## Critérios de aceite

- [x] Uma conta sem o Marco toca em "Explorar randomicamente" e vê as 7 paisagens na ordem, cada uma com a câmera descendo na diagonal, a placa e a fala, trocadas por fusão.
- [x] O Vulcão e a Floresta aparecem à noite, com a lava acesa e os vagalumes.
- [x] O fim e o Pular levam ao mapa sorteado; na próxima vez, "Explorar randomicamente" vai direto ao mapa.
- [x] O Voltar do aparelho no meio volta à escolha, e a apresentação aparece de novo na próxima vez.
- [x] Com o servidor fora, "Explorar randomicamente" ainda abre o mapa (ou o erro de sempre do mapa).
- [x] O jogo sem janela abre sem erro de script.

## Desenho técnico

- A tela tem um palco só (o `HexMapView`, o `DayLightLayer` e os sprites dos Ecobeasts). Na troca, a placa e a caixa de fala somem, a tela é fotografada (`get_viewport().get_texture().get_image()`, depois do `RenderingServer.frame_post_draw`) e posta num `TextureRect` por cima do palco, a paisagem nova é montada embaixo e a foto some em 0,8 s. Mudou do desenho de dois palcos em `SubViewport` porque o `DayLightLayer` lê a `screen_texture` (dois palcos vivos acenderiam o de trás duas vezes) e um `SubViewport` renderiza na resolução lógica, o que borraria a pixel art; a foto tem os pixels da janela.
- A câmera é a posição e a escala do `HexMapView` dentro do palco, animadas por um `Tween`, como o zoom da abertura do Hub (`HubIsland.zoom_to`).
- Reutilizar o que a tela de Explorar já faz: os sprites dos selvagens (`_add_creature_sprite` e o passeio de `_place_wanderer`), as luzes das peças (`prop_lights`), os vagalumes (`firefly_swarms`) e o brilho da lava (`lava_glows`, `set_lava_map`). O que for preciso fica num lugar comum, em vez de copiado.
- O Marco vive no `Story.has_mark` e no `Session.add_story_marks`, como os da história.

## Como ficou

- A entrada única é o `ExploreEntry.open_random()` (`client/core/explore_entry.gd`), com o Marco em `ExploreEntry.INTRO_MARK`.
- A câmera fica no zoom 1 (`HexMapView.zoom_level`), e o trajeto leva 12 s (`PAN_SECONDS`), com o começo e o fim suaves.
- A hora fixa é `DayLightLayer.fixed_hour`; o meio de cada parte dá 9h na Manhã, 14h30 na Tarde, 18h no Final de tarde e 0h30 na Noite.
- Conferido numa janela de 720 × 1280: as 7 paisagens aparecem com o assunto, a luz da hora, a placa e a fala, e a câmera não chega à borda do recorte.

## Verificação

```bash
godot --headless -d --path client --quit-after 240
```

Depois, no jogo: com uma conta nova (ou o Apagar progresso), entrar em "Explorar randomicamente" e assistir à apresentação inteira; de novo com o Pular; de novo com o Voltar no meio.

## Tarefas

- [x] A leitura das paisagens no `GameService`, no `ApiGameService` e no `Session`.
- [x] A hora fixa do `DayLightLayer`.
- [x] A tela `explore_intro`: os palcos, a câmera, a fusão, a placa, as falas, o Pular e o Marco.
- [x] A entrada pelo "Explorar randomicamente".
- [x] O `roadmap.md` com as promessas.
- [x] Atualizar o `CLAUDE.md`, o `client/CLAUDE.md`, o `TELAS.md` e o README da iniciativa.
- [x] A verificação.
