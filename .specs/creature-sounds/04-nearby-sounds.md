# 04. O barulho dos Ecobeasts por perto

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [biome-encounters](../biome-encounters/) (os Ecobeasts do mapa) e [weather/05](../weather/05-weather-sounds.md) (o canal `Ambience`)

## Contexto

Em 2026-12-06, o dono pediu um som para quando o Domador estiver perto de um Ecobeast. O som deve vir da direção onde o Ecobeast está e ser de arbusto, de mato ou um "grrr" genérico. O mato e o arbusto só tocam no bioma deles. O dono quis ouvir as prévias de todos os sons antes de seguir. Ouviu dez, sete de chão por bioma, o rosnado e duas de direção, e respondeu: "Ficam todas".

## Escopo

- O barulho de chão de cada bioma e o rosnado, em três variações cada, gerados por síntese.
- Cada Ecobeast selvagem perto do Domador faz barulho de vez em quando, vindo do lado onde ele está e mais baixo quanto mais longe.

## Fora do escopo

- O som próprio de cada Ecobeast (`call.wav`) no mapa.
- O barulho dos Domadores NPC e dos Ecobeasts que seguem o Domador.
- O barulho na luta.

## Requisitos

- **RF-01 (os sons):** o `art-source/sounds/creature_near.py` gera, por síntese e sem gravação de terceiros, `client/assets/sounds/creature_near/<tipo>_<1 a 3>.ogg` (44,1 kHz, mono). São os mesmos sons das prévias, com a mesma semente, e rodar de novo dá os mesmos arquivos.

  | Tipo | Som | Biomas |
  | --- | --- | --- |
  | `grass` | capim farfalhando | Planície, Colina |
  | `bush` | arbusto com folhas e um graveto estalando | Boreal |
  | `gravel` | pedrinhas rolando | Pedra, Montanha |
  | `sand` | areia escorrendo | Deserto, Praia |
  | `snow` | neve amassando | Neve |
  | `splash` | água chapinhando | Água rasa |
  | `bubbles` | bolhas | Água profunda |
  | `growl` | um "grrr" genérico (grave e longo, médio e curto, em duas partes) | todos |

- **RF-02 (quem faz barulho):** só os Ecobeasts selvagens com nó no mapa (a até `CREATURE_RADIUS` do Domador) que estão a até `HEAR_RADIUS` (8) hexágonos dele, também na névoa. Assim o barulho vira uma pista de onde tem bicho escondido (decisão de Claude, a revisar com o dono). O chão é o do bioma do hexágono do Ecobeast. Um bioma sem som de chão só rosna.
- **RF-03 (quando):** cada Ecobeast espera um tempo sorteado entre um barulho e outro: de 4 a 9 s colado no Domador e de 10 a 20 s no limite do `HEAR_RADIUS`. O primeiro barulho também é sorteado, para os Ecobeasts não tocarem juntos. Um em cada quatro barulhos é o rosnado, e os outros são o chão. No máximo dois barulhos tocam ao mesmo tempo, com pelo menos 1 s entre o começo de um e o do outro. Quem não pode tocar tenta de novo um pouco depois.
- **RF-04 (direção e distância):** o barulho toca num `AudioStreamPlayer2D` filho do Ecobeast, então segue o passeio dele. O "ouvido" é um `AudioListener2D` filho do Domador: o som pende para o lado do Ecobeast na tela. O volume vem da distância em hexágonos: `(1 - d / (HEAR_RADIUS + 1)) ^ 1,5`. Ele não depende do zoom.
- **RF-05 (onde toca):** só com a tela de Explorar aparecendo, fora da visão do mapa inteiro. O canal é o `Ambience`, regulado pelo controle Sons.

## Critérios de aceite

- [x] O `creature_near.py` gera os 24 sons.
- [x] O jogo abre sem erro de script, e uma cena temporária confere a escolha do som pelo bioma, o volume pela distância e os limites do RF-03.
- [ ] O dono confere no jogo.

## Arquivos

- `art-source/sounds/creature_near.py` (novo): a síntese.
- `client/assets/sounds/creature_near/*.ogg` e os `.import` (novos).
- `client/ui/components/creature_noise.gd` (novo): quem toca, quando e com que volume.
- `client/screens/exploration/exploration_screen.gd`: o `CreatureNoise`, alimentado no `_process`, e o `AudioListener2D` no Domador.
