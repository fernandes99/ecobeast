# 07. Os efeitos do Domador no jogo

- **Status:** feita; falta o dono conferir no celular
- **Depende de:** [06-tamer-effects](06-tamer-effects.md), [explore-ui](../explore-ui/README.md)

## Contexto

Com a 06, o servidor guarda os efeitos do Domador e os manda no `/v1/me`. Esta fase deixa os efeitos à vista, com o tempo que falta, e faz as Sandálias e a Lanterna agirem em Explorar.

## Escopo

- O uso dos 4 itens pela Mochila do Hub, sem escolher Ecobeast.
- Os efeitos ativos na Home e em Explorar.
- As Sandálias na velocidade de andar e a Lanterna na luz e na névoa.
- Os 4 ícones.

## Fora do escopo

- Efeitos que o servidor precisa conferir em Explorar: a velocidade e a luz são só do jogo.

## Requisitos

- **RF-01 (a prévia):** antes de aplicar, Claude manda ao dono a prévia renderizada dos efeitos na Home e em Explorar, e só aplica depois do ok.
- **RF-02 (os efeitos à vista):** uma fileira de discos pequenos, um por efeito ativo, com o ícone do item e o tempo que falta ("24 min"); tocar abre o nome e o que ele faz. Some quando o tempo acaba, sem pedir ao servidor.
- **RF-03 (Sandálias):** a velocidade de andar em Explorar e na sala é multiplicada pelo `value`, também no joystick e no toque no mapa.
- **RF-04 (Lanterna):** o raio da luz do Domador à noite e o raio que a névoa descobre ganham `value` hexágonos.
- **RF-05 (os ícones):** os 4 ícones do PixelLab, escolhidos pelo dono.

## Critérios de aceite

- [x] O dono aprovou a prévia e os ícones.
- [ ] Usar as Sandálias deixa o Domador mais rápido até o tempo acabar.
- [ ] A Lanterna descobre mais névoa e ilumina mais à noite.
- [ ] O jogo abre sem erro de script.
- [ ] O dono confere no celular.

## Como ficou

- O `Session.tamer_effect(slug, padrão)` lê o efeito ligado pelo `Player.tamer_effects`, e o `Session.walk_speed()` dá o passo com as Sandálias, em Explorar e nas salas.
- A Lanterna soma os hexágonos ao `reveal_around` da névoa e `value × 64` px ao raio da luz do Domador.
- A fileira (`TamerEffectsRow`, em `screens/hub/`) entrou pela prévia aprovada pelo dono em 2026-12-11: na Home, embaixo das moedas e das Pérolas, à direita; em Explorar, embaixo do cartão da missão, e o aviso grande do bioma desce para baixo dela. Tocar num disco abre o nome e a descrição do item por 4 s, e a fileira se refaz a cada 15 s.
