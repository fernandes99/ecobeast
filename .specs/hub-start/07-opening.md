# 07. A abertura

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-starter-island](06-starter-island.md)

## Contexto

Em 2026-11-29, depois da fase 6, o dono mandou a foto da criação do Domador na ilha (o Domador pequeno, a ilha escurecida e o painel liso) e pediu: "Melhore a interface da primeira aparencia, deixe em um zoom maior. Também crie transição, dando um zoom no personagem, com ele afastado aparecendo as nuvens e aos poucos vai dando zoom no personagem até mostrar a interface." Durante a transição, "umas caixas de dialogos que vai aparecendo, introduzindo um pouco o jogo e falando agora que você será um domador(a), explicando sobre os ecobeast, sobre o mundo", e "uma musica inicial baixinha de fundo". Ele quer "uma experiencia legal para esse inicio de apresentação do jogo".

A ilha da foto estava escurecida por um erro da fase 6: com a fileira da equipe escondida, a sombra da Home (`SceneShade`) passou a cobrir a tela inteira.

## Escopo

- `client/screens/hub/` (`hub_arrival.gd`, `hub_island.gd` e `hub_screen.gd`).
- `client/screens/exploration/tamer_creator_panel.gd` (o título).
- `client/core/autoload/music.gd` (o `play_opening`).
- `client/assets/music/compose.py` (a música `opening`).

## Requisitos

**A abertura**

- **RF-01:** Só o Domador sem nome vê a abertura. Ela começa com a câmera de longe, no zoom 1: a ilha pequena no meio do céu da parte do dia, com as nuvens passando, e o Domador no centro dela.
- **RF-02:** Seis falas aparecem uma depois da outra na caixa de fala, com a voz da narração, e cada toque no fim de uma fala passa para a próxima. A cada fala, a câmera se aproxima do Domador, suave e sem parar (`HubIsland.zoom_to`, pelo `HexMapView.story_zoom`), de 1 até 6 na última. As falas (a revisar pelo dono):
  1. "Muito acima do mar, entre as nuvens, flutua um mundo de ilhas: o Arquipélago Auralis."
  2. "Nele vivem os Ecobeasts, criaturas de quinze Elementos, do Fogo e da Água ao Arcano e ao Inseto."
  3. "Alguns são calmos, outros teimosos ou brincalhões. Cada um tem o seu jeito, e todos crescem ao lado de quem cuida deles."
  4. "Quem se une a eles é chamado de Domador: luta junto, explora as ilhas e enfrenta as Arenas atrás das insígnias."
  5. "E hoje uma nova história começa aqui, nesta pequena ilha."
  6. "Você vai ser um Domador ou uma Domadora. Mas antes... como você é?"
- **RF-03:** No canto de cima, o botão Pular leva direto ao fim da abertura.
- **RF-04:** No fim, a caixa de fala some e o painel de criação sobe da beira de baixo da tela.

**A criação**

- **RF-05:** Na criação, a câmera fica no zoom 6, com o Domador no meio da parte de cima, livre do painel. O painel ganha o título "Crie o seu Domador", e o botão Girar, por cima da ilha, vira o Domador nas 8 direções, como na tela Aparência.
- **RF-06:** Depois do "Pronto", a câmera volta suave ao zoom 3 e os iniciais aparecem, como na fase 6.
- **RF-07:** Durante toda a chegada, a sombra da Home fica desligada, e a ilha aparece com a luz normal.
- **RF-07a:** Durante toda a chegada, o céu fica limpo, sem o tempo do mundo (nem chuva, nem nuvens, nem neblina) (`WeatherLayer.clear_sky`, pelo `HubIsland.set_clear_sky`). No fim dela, o tempo do mundo volta aos poucos. Mudou depois da iniciativa weather: a abertura é a primeira cena do jogo e não deve abrir com tempestade.
- **RF-07b:** Da abertura até os iniciais aparecerem, tocar na ilha não anda o Domador (`HubIsland.walk_locked`). Na escolha, o toque volta a valer.

**A música**

- **RF-08:** Uma música nova e calma, a `opening` do `compose.py`, toca baixinha (−10 dB) e em loop desde o começo da abertura até a fala de parabéns acabar, quando some aos poucos em 2 s. Quem já tem nome e só falta o inicial também a ouve na escolha.

## Fora do escopo

- Arte nova (o céu, as nuvens e a ilha são os do Hub).
- Uma abertura para quem já jogou.
- Uma escolha de idioma ou de voz.

## Critérios de aceite

- [ ] Um jogador novo vê a ilha de longe entre as nuvens, lê as seis falas com a câmera se aproximando e chega à criação com o Domador grande.
- [ ] O Pular leva à criação.
- [ ] A música toca baixinha e some no fim da chegada.
- [x] A ilha não fica escurecida na chegada.
- [ ] O céu fica limpo na chegada, com o tempo do mundo voltando no fim dela.
- [ ] Tocar na ilha não anda o Domador antes de os iniciais aparecerem.
- [x] O jogo sem janela abre sem erro de script.

## Verificação

```bash
python client/assets/music/compose.py opening
godot --headless -d --path client --quit-after 240
```

Depois, no jogo, com uma conta nova (ou o Apagar progresso): assistir à abertura inteira, e de novo com o Pular.

## Tarefas

- [x] O zoom fracionário na ilha e a sombra desligada na chegada.
- [x] A abertura: as falas, o zoom e o Pular.
- [x] A criação com o zoom 6, o título e o Girar.
- [x] A música `opening` e o `Music.play_opening`.
- [x] Atualizar o `CLAUDE.md`, o `client/CLAUDE.md`, o `TELAS.md` e o README da iniciativa.
- [x] A verificação.
