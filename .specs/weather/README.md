# weather

O mundo ganha um tempo que muda sozinho, devagar, seguindo o relógio do mundo: céu limpo, nuvens passando com a sombra no chão, sol forte, chuva, tempestade, neve, neblina, ventania e tempestade de areia. O tempo aparece por cima do mapa de Explorar e da ilha da Home, e nas lutas de Explorar dá +5% de dano às Técnicas do Elemento que combina com ele.

## Contexto

Em 2026-12-05, o dono pediu: "cada clima vai aparecer por cima do ambiente (como nuvens passando por cima e as sombras dela em baixo no mapa, se for chuva vamos ver os riscos de chuva e gotas, e etc), e além disso, vai influenciar nas batalhas, se tiver chovendo vai dar 5%+ de força para ecos de água, se for ensolarado vai dar 5%+ de força para fogo, e assim por diante". As ideias dele eram chuva, ensolarado, neve, neblina e ventania.

O que já existe:

- **O relógio do mundo** ([day-night](../day-night/)): uma conta pura no servidor (`server/src/domain/world-clock/world-clock.ts`), sem banco. O jogo pede a hora uma vez (`GET /v1/world-clock`) e conta sozinho no autoload `WorldClock`. A luz da hora é o `DayLightLayer`, um shader por cima do mapa e do tabuleiro, antes da UI.
- **"Clima" já é um nome usado:** o mapa sorteado tem um clima (Temperado, Frio, Quente ou Úmido, da [map-realism](../map-realism/)), que decide os biomas e não é guardado. As ilhas fixas não têm clima. Por isso, nesta iniciativa o novo sistema se chama **tempo** (`weather`), e o jogador só vê o nome de cada tempo ("Chuva").
- **O catálogo já reservou o lugar:** o tipo de efeito `set_weather` "Mudar clima" e a coluna `skill_effects.weather_id`, sempre `null`, apontando para uma tabela `weathers` que ainda não existe.
- **A luta:** o dano é montado em `server/src/domain/battle/damage.ts`, com o fator "outros" (`others`) já multiplicando o Traço de fúria. As lutas de Explorar começam por `POST /v1/me/board-battle/wild`, `/tamer` e `/island-tamer`, e o servidor sabe em qual hexágono está o Domador.
- **A HUD de Explorar** tem o espaço do "brilho" do protótipo, ao lado da parte do dia, que não entrou porque "o jogo não tem clima para ele mostrar" ([explore-hud/04](../explore-hud/04-top-info.md)).

## Objetivos

1. Um tempo do mundo, o mesmo para todos os jogadores na mesma hora, que o servidor calcula para qualquer instante.
2. A mudança é sutil: nunca de um tempo para outro sem passar pelos vizinhos, e sempre com a força subindo e descendo aos poucos.
3. Cada tempo desenhado por cima do mapa de Explorar e da ilha da Home.
4. Nas lutas de Explorar, o tempo do começo da luta fica preso até o fim e dá +5% ao Elemento dele.

## Anti-objetivos

- O tempo trocar de repente, sem as nuvens chegando antes, ou piscar de um tempo para outro.
- O tempo atrapalhar a leitura do mapa ou da luta no celular (chuva tão densa que esconde o caminho, neblina que apaga a tela).
- Cada aparelho com um tempo diferente, ou o cliente decidindo o bônus.
- O bônus mudar no meio de uma luta.
- Um tempo valendo nas Arenas, na Liga ou na Glória.
- Mexer nos shaders do terreno, da água e do vento para o tempo funcionar.

## Decisões

Do dono, em 2026-12-05:

| Decisão | Motivo |
| --- | --- |
| O tempo segue o relógio do mundo e é igual para todos | Escolheu "segue o relógio do mundo" entre um tempo por mapa, seguir o relógio e um por mapa que pode virar |
| A mudança é bem sutil, nunca do nada | "deve ser algo bem sutil a mudança, não pode simplesmente mudar do nada" |
| Cada tempo dura de 5 a 20 minutos reais | Pediu mais que os 3 a 6 minutos propostos, e manteve na [06](06-weather-balance.md): "Mantenha a duração de 5 a 20" |
| O Limpo é o tempo mais comum, em uns 40% do tempo, com os outros mais equilibrados entre si | "o limpo vai ser o mais comum (...) e vira e mexe vai ter mudanças de clima", na [06](06-weather-balance.md) |
| Na luta, o tempo fica preso desde o começo | Escolheu entre preso e mudando durante a luta |
| O tempo só vale nas lutas de Explorar: Arenas, Liga e Glória ficam sem tempo | "O tempo só vai valer nas lutas de explorar" |
| O tempo sai de uma conta sobre a hora, como o relógio, sem banco nem agendador | Escolheu entre a conta e uma agenda gravada no banco |
| +5% para o Elemento do tempo | Pedido do dono |
| Os tempos do começo: Limpo, Nublado, Ensolarado, Chuva, Tempestade, Neve, Neblina, Ventania e Tempestade de areia | As 5 ideias dele mais 3 de Claude, sem objeção |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| O nome no código e nas specs é "tempo" (`weather`), e o jogador vê só o nome de cada tempo | "Clima" já é o clima do mapa sorteado |
| Os tempos andam por uma escada de vizinhos (ver o [architecture.md](architecture.md)): a chuva só chega depois das nuvens | É o que faz a mudança nunca vir do nada |
| A força de um tempo sobe e desce em 1 a 2 minutos reais, dentro da duração dele | Sutil, mas visível para quem está olhando |
| O mundo tem um tempo só, e o **bioma do hexágono do Domador** traduz o que aparece: Chuva vira Neve na Neve e na Geleira, Chuva e Tempestade viram Nublado no Deserto, e Ventania e Tempestade viram Tempestade de areia no Deserto | As ilhas fixas não têm clima de mapa, e o bioma existe nos dois tipos de mapa. Andar da Planície para a Neve faz a chuva virar neve, como na serra |
| Ensolarado à noite aparece e vale como Limpo | Sol forte à noite não faz sentido, e a duração de até 20 minutos atravessa o anoitecer |
| Na luta, vale o tempo que já passou da metade da força | O bônus nunca vale para uma chuva que o jogador mal viu |
| O bônus de +5% entra no fator "outros" do dano e vale para os dois lados, selvagem e Domador NPC incluídos | É o lugar das regras que multiplicam o dano, e o tempo é do campo, não de um lado |
| Os tempos, a escada e a tradução por bioma são tabelas do catálogo | São dados de design, editáveis pelo painel, como manda o [game-data/architecture.md](../game-data/architecture.md) |
| O desenho é um shader só, que desenha as nuvens, as sombras, a neblina, o tom do sol e também a chuva, a neve, a areia e as folhas, no grid do pixel da arte | Sem nós de partícula, o mesmo desenho serve a Explorar, a Home e o tabuleiro, e cada gota cai no pixel da arte em qualquer zoom (mudou na fase 02, antes eram partículas) |
| O tempo fica entre o mapa e o `DayLightLayer`, e o relâmpago depois dele | A noite escurece a chuva junto com o mapa, e o relâmpago clareia a noite |
| Na luta, o mesmo desenho, mais leve, e um selo no canto de cima à direita do tabuleiro: "Chuva · Água +5%" | O jogador precisa saber do bônus sem ler o manual. Fora da barra de cima, para não apertar o cartão do inimigo (mudou na fase 04) |
| Na HUD de Explorar, o ícone do tempo vai no lugar do "brilho", ao lado da parte do dia | O protótipo já tinha esse espaço |
| A ilha da Home mostra o tempo traduzido pela Planície | A Home é o mesmo mundo, e a ilha não tem um hexágono do Domador |
| O F4 ganha forçar um tempo e a força dele; o tempo forçado vale também na próxima luta de Explorar, com as rotas de teste ligadas | Para testar sem esperar até 20 minutos. Um lugar só para forçar, no lugar do F3 (mudou na fase 04) |
| O editor de ilhas (F2) fica sem tempo | Para editar, o dono precisa ver a arte como ela é, como no dia e na noite |

## Fora do escopo

- Técnicas que mudam o tempo (`set_weather`) e Traços ligados ao tempo.
- O tempo decidir quais Ecobeasts nascem.
- Música diferente com chuva (os sons do tempo entraram na fase 05).
- Tempos raros (Aurora para Luz, Bruma tóxica para Toxina, Chuva de pólen para Flora).
- Poças, neve acumulada ou areia que fica no chão depois que o tempo passa.
- O tempo dentro das salas dos prédios.

## Pré-requisitos

- [day-night](../day-night/): o relógio do mundo, o `WorldClock` e o `DayLightLayer`.
- [board-battle](../board-battle/): as lutas de Explorar e o fator "outros" do dano.
- [explore-hud](../explore-hud/): a barra de cima de Explorar e o F4.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-world-weather](01-world-weather.md) | Os tempos no catálogo, a conta do tempo no servidor, a rota e o autoload `WorldWeather` no jogo, com o forçar do F4 | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-sky-layers](02-sky-layers.md) | As nuvens com a sombra, o sol e a neblina por cima de Explorar e da Home, e o ícone na HUD | concluída (aprovada pelo dono em 2026-12-05) |
| 3 | [03-falling-weather](03-falling-weather.md) | A chuva com as gotas, a tempestade com o relâmpago, a neve, a ventania e a tempestade de areia | concluída (aprovada pelo dono em 2026-12-05) |
| 4 | [04-battle-weather](04-battle-weather.md) | O tempo preso na luta de Explorar, o +5% no dano, o desenho leve no tabuleiro e o selo | concluída (aprovada pelo dono em 2026-12-05) |
| 5 | [05-weather-sounds](05-weather-sounds.md) | O som de fundo de cada tempo, misturado como o desenho, e o trovão depois do relâmpago | concluída (falta o dono conferir no jogo) |
| 6 | [06-weather-balance](06-weather-balance.md) | O Limpo mais comum, e o Ensolarado, a Neblina, a Ventania e a Tempestade mais perto da Chuva e do Nublado | concluída (falta o dono conferir no jogo) |

O desenho que as fases compartilham está no [architecture.md](architecture.md). As specs de cada fase são escritas quando a fase começa.
