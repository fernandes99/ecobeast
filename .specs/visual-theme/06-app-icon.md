# 06. O ícone do app

- **Status:** em conferência (pedido pelo dono em 2026-12-09, "por enquanto")
- **Depende de:** [05-splash](05-splash.md)
- **Substitui:** o ícone padrão do Godot (`res://icon.svg`)

## Contexto

O app ainda usava o robô do Godot como ícone. O dono gerou no ChatGPT um ícone com uma raposa de fogo espiando entre folhas, no estilo do Ruvo, e pediu para usá-lo "por enquanto".

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A arte do ChatGPT é o ícone do app até haver outro | "Para o ícone do app usa esse por enquanto" |

## Escolhas de Claude (_a revisar_)

- **O recorte sem a moldura:** a arte vem com o canto redondo, a borda verde e os cantos pretos; o ícone fica só com o desenho, quadrado e sem transparência. Cada sistema aplica a própria máscara (o iOS e o Android arredondam sozinhos).
- **O ícone adaptável do Android:** o sistema mostra só o miolo da camada (o círculo ou o quadrado redondo, conforme o aparelho). A arte ocupa 330 dos 432 px da frente, e o fundo é ela mesma, ampliada e desfocada, para os olhos e as orelhas da raposa não serem cortados.

## Requisitos

- **RF-01 (a arte):** a imagem do dono em `art-source/app-icon/icon_v1.webp`. O `client/assets/ui/app_icon/make_app_icon.py` corta 72 px de cada lado e gera `icon.png` (1024), `icon_192.png`, `adaptive_foreground.png` e `adaptive_background.png` (432).
- **RF-02 (o projeto):** `application/config/icon` aponta para o `icon.png`.
- **RF-03 (o Android):** o preset usa `launcher_icons/main_192x192`, `adaptive_foreground_432x432` e `adaptive_background_432x432`.

## Critérios de aceite

- [x] O jogo abre sem erro de script.
- [ ] O dono confere o ícone num APK instalado.

## Fora do escopo

- O ícone monocromático do Android 13 (`adaptive_monochrome_432x432`) e o preset do iOS, que ainda não existe.
