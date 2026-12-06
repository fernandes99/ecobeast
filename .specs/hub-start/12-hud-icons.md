# 12. Os ícones pintados na Home e o Explorar ao lado da Batalha

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [11-hud-code](11-hud-code.md)

## Contexto

Em 2026-12-04, o dono mandou uma folha de ícones pintados, de jogo mobile, com o fundo transparente. Ele pediu três coisas:

- recortar os ícones e usar na Home, principalmente a engrenagem, a missão, a bússola e a moeda;
- deixar a engrenagem e Missões só com o ícone, sem o fundo do container e sem o texto;
- pôr o Explorar no lado esquerdo e a Batalha no lado direito.

O "+" das moedas fica como está, por enquanto.

## Escopo

- `art-source/hud-icons/` (novo): a folha do dono (`sheet.webp`) e o `cut_icons.py`. O script recorta cada ícone pelo pedaço conectado do alfa, junto com os pedaços que ficam dentro da caixa dele, como o lacre do pergaminho.
- `client/assets/ui/hud_icons/` (novo): os PNGs recortados, importados com mipmaps.
  - `gear.png`, a engrenagem;
  - `scroll.png`, o pergaminho de lacre vermelho, para Missões;
  - `compass.png`, a bússola;
  - `coin.png`, a moeda;
  - `swords.png`, as espadas cruzadas, para a Batalha.
- `client/screens/hub/` (`hub_screen.gd` e `hub_screen.tscn`).

## Requisitos

- **RF-01 (a arte):** Os ícones não são pixel art. Ficam no tamanho da folha e são mostrados reduzidos, com o filtro "Linear com mipmaps" (a regra da `ui-pixel-scale/01`).
- **RF-02 (a engrenagem):** A engrenagem pintada fica sem o quadrado do container, pequena (44 px) e um pouco apagada, para não disputar com Missões, como na segunda referência do dono (a engrenagem discreta ao lado das moedas). Apertada, ela escurece um pouco. Ela continua abrindo as Configurações.
- **RF-03 (Missões):** O atalho Missões vira só o pergaminho, sem o quadrado e sem o nome, logo abaixo da engrenagem e maior que ela (88 px). O "!" vermelho continua no canto quando alguma missão está pronta. Tocar continua abrindo a lista.
- **RF-04 (as moedas):** A moeda pintada entra no lugar da desenhada, na mesma pílula, com o "+" de antes.
- **RF-05 (os botões):** O Explorar e a Batalha ficam lado a lado, com o Explorar à esquerda e a Batalha à direita, na mesma altura. O Explorar fica um pouco mais largo e continua pulando de leve. A bússola é o ícone do Explorar, e as espadas cruzadas são o da Batalha.
- **RF-06 (a chegada):** Na chegada (sem nome ou sem inicial), a fileira dos dois botões fica escondida.

## Fora do escopo

- O "+" das moedas, a etiqueta do Ecobeast, a equipe e a barra de abas.
- O `HudIcon` continua no projeto: o "+" e o "!" ainda são dele.

## Critérios de aceite

- [x] A engrenagem e Missões aparecem só com o ícone pintado, sem o quadrado e sem o texto.
- [x] A pílula das moedas mostra a moeda pintada.
- [x] O Explorar fica à esquerda, com a bússola, e a Batalha à direita, com as espadas.
- [x] O jogo abre a Home sem erro de script.
- [ ] O dono confere no jogo.
