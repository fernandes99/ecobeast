# 05. A splash da abertura

- **Status:** em conferência (prévia renderizada mandada ao dono em 2026-12-09)
- **Depende de:** [01-dark-theme](01-dark-theme.md)
- **Substitui:** o logo do Godot na abertura e o texto "Conectando ao servidor…" sobre o degradê

## Contexto

Em 2026-12-08, o dono trocou o logo do jogo e pediu uma splash. Claude mostrou uma prévia com o fundo da escolha do inicial, e o dono aprovou ("Sim, aplica"). Depois, o dono gerou no ChatGPT a própria cena (o Domador de costas com o Ruvo, o Nilu e o Seedlet olhando o arquipélago) e uma prova da tela com o logo e a barra, e pediu "algo parecido com isso".

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A cena do ChatGPT é o fundo da splash, com o logo no céu | "Quero algo parecido com isso" |
| A barra segue a da prova: aro azul-aço, trilho marinho e preenchimento ciano | A prova do dono |

## Escolhas de Claude (_a revisar_)

- **Uma imagem só, a `splash.png`:** a cena com o logo, montada pelo `make_splash.py`. Ela é o boot splash do Godot e o fundo da `SplashView`, para a abertura e o carregamento serem a mesma tela, sem salto.
- **A barra e o texto são do Godot,** fora da imagem, como manda a [README](README.md) (texto nunca faz parte de uma imagem; o logo é a exceção, por ser a marca).
- **A barra anda por etapa, e não por tempo:** 15% ao começar a conectar, 45% com o catálogo, 60% em "Carregando seu Domador…", 80% em "Preparando a ilha…" e 100% com a Home ou o login prontos; aí a splash some em 0,35 s.
- **A splash volta depois do login,** enquanto o jogo carrega o Domador; num erro, ela sai e a mensagem aparece.

## Requisitos

- **RF-01 (a arte):** `art-source/splash/` guarda as três imagens do dono: `scene.webp` (a cena com o Domador e os iniciais, a que vale), `scene_empty.webp` (só a paisagem) e `mockup.webp` (a prova com o logo e a barra). O `client/assets/backgrounds/make_splash.py` monta a `splash.png` (1080 × 1920) com a cena, o logo em 78% da largura com o centro a 330 px do topo, a sombra dele e um leve escurecido no pé.
- **RF-02 (o boot splash):** o `project.godot` usa a `splash.png` em `application/boot_splash/image`, no modo Cover, com o fundo `#000F24`.
- **RF-03 (a `SplashView`):** `ui/components/splash_view.gd`, com a imagem em Cover, a barra (`ProgressBar` com dois `HudStyleBox`, nas cores `UiPalette.SPLASH_RING` e `SPLASH_FILL`) a 92,5% da altura, acima da área segura, e o texto da etapa em Figtree Black branca com contorno. `show_step(texto, progresso)`, `finish()` e `hide_now()`.
- **RF-04 (a abertura):** a `main.gd` põe a `SplashView` logo acima do `ScreenHost` e a usa no lugar do `LoadingLabel`, que sai da `main.tscn`.

## Critérios de aceite

- [x] O jogo abre sem erro de script.
- [x] A `SplashView` renderizada no Godot mostra a cena, o logo e a barra no estilo da prova.
- [ ] O dono confere no jogo: a abertura, a barra andando e o esmaecer até a Home.

## Arquivos

- `art-source/splash/`: as imagens do dono.
- `client/assets/backgrounds/make_splash.py` e `splash.png`.
- `client/ui/components/splash_view.gd` e as cores em `client/ui/theme/palette.gd`.
- `client/screens/main/main.gd` e `main.tscn`.
- `client/project.godot`.
