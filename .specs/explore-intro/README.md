# explore-intro

Na primeira vez que o Domador toca em "Explorar randomicamente", antes do mapa, uma apresentação mostra mundos sorteados de verdade, um bioma por vez, com a câmera deslizando na diagonal e a narração contando o que dá para encontrar neles. A ideia é atiçar a curiosidade: o jogo tem muito para descobrir.

## Contexto

Em 2026-11-29, o dono pediu: "na primeira vez que o player entrar em um mundo de 'explorar randomicamente', eu quero que tenha uma breve introdução do que seria o explorar e o que podemos encontrar nele". A tela mostra "uma animação desses biomas [...] (a ideia é a tela ir de diagonal de cima a esquerda até para de baixo a direita) e ir mudando de imagem em transição", com "um dialogo explicando que nessas aventuras vão existir diversos ecobeasts, alguns fracos outros mais fortes, e aqui é onde o player vai explorar e evoluir". Os mundos têm "itens escondidos, construções raras, ecobeasts raros, um mundo de mistérios onde poucos jogadores podem descobrir", e "vão existir arenas, insiginas, ecobeasts, domadores, biomas e natureza que só poderão ser encontrados nesses mundos". Cada paisagem é "um mapa real": "um que mostre o vulcão, um que mostre o gelo/neve, outro que mostre as florestas, deserto, montanha, oceaano e etc". O objetivo: "algo que vai instigar o player a explorar e ver que o jogo tem muita coisa para descobrir".

O que existe hoje:

- **A escolha do Explorar** (`client/screens/explore_menu/`): "Explorar randomicamente" vai direto para `exploration` (`Router.go_to`).
- **O gerador** (`server/src/domain/exploration/map-generator.ts`): `generateMap(seed, config)` é determinístico pela seed, e a `MapConfig` força o clima (`climate`), o vulcão em terra (`volcanoChance`), a ilha vulcânica (`volcanoIslandChance`) e a Geleira (`glacierChance`). As zonas e as plantas saem do `assignZones`.
- **O desenho do mapa** (`HexMapView`, `DayLightLayer`): a água ondula, a lava corre e brilha à noite, as plantas balançam e os vagalumes aparecem à noite na Planície e no Boreal. A luz segue o relógio do mundo (`WorldClock`).
- **A abertura do Hub** (`hub-start/07`, `HubArrival`): falas da narração na caixa de fala (`TamerGreetingPanel`, com a voz `StoryPlayer.NARRATION_VOICE`), um toque por fala, o botão Pular e a câmera andando enquanto a fala é escrita.
- **Os Marcos** (`player_story_marks`, `POST /v1/me/story/marks`, `Story.has_mark`): guardam no servidor o que o jogador já viu.

## Objetivos

1. Mostrar, numa apresentação curta, que os mundos sorteados são variados, vivos e cheios de coisas raras.
2. Usar mapas gerados de verdade pelo gerador do jogo, desenhados pelo mesmo motor do Explorar.
3. Mostrar uma vez por conta, nunca mais depois (nem em outro aparelho).

## Fora do escopo

- O que a narração promete e o mapa sorteado ainda não tem: Arenas e insígnias, construções raras, itens escondidos e Domadores únicos do mapa sorteado. Viram entradas do [roadmap](../roadmap.md) (fase 02).
- Rever a apresentação depois (um botão no Perfil ou nas Configurações).
- Arte nova: tudo é o mapa de hoje.
- Uma introdução para o Arquipélago ou para a Liga.

## Anti-objetivos

- A apresentação travar o jogador: se a rota falhar, ele vai direto ao mapa.
- Ficar longa ou arrastada: são 7 falas, e o Pular está sempre à mão.

## Abordagens

| Abordagem | O que é | Por que não (ou sim) |
| --- | --- | --- |
| **A. Mapas vivos** | O servidor gera as paisagens por seeds fixas e o jogo as desenha com o `HexMapView` | **Escolhida pelo dono.** É o mapa real e mexe: água, lava, vento, vagalumes e Ecobeasts passeando |
| B. Imagens prontas | Uma ferramenta gera os mesmos mapas uma vez e salva PNGs; a câmera desliza sobre elas | Mais simples e abre na hora, mas parado, e precisa gerar de novo a cada arte nova |
| C. Gerar no aparelho | O jogo roda o gerador | O gerador só existe no servidor (TypeScript) |

A lista das paisagens fica no código do servidor, e não numa tabela do banco, por decisão do dono: é uma tela que quase não muda.

## O desenho

```
┌──────────────────────────────────────┐
│  ┌──────────────┐           [Pular]  │
│  │   Deserto    │  (placa)           │
│  └──────────────┘                    │
│ ↘                                    │
│    (o mapa real, a câmera            │
│     descendo da esquerda de cima     │
│     para a direita de baixo)         │
│                         ↘            │
│ ┌──────────────────────────────────┐ │
│ │ Há Domadores que só aparecem     │ │
│ │ nesses mundos, e Arenas com...   │ │
│ └──────────────────────────────────┘ │
└──────────────────────────────────────┘
```

As 7 paisagens, na ordem, cada uma com a sua hora e a sua fala (falas _a revisar pelo dono_):

| # | Paisagem | Hora | Fala |
| - | --- | --- | --- |
| 1 | Planície (com o Campo florido) | Manhã | "Além do Arquipélago existem mundos selvagens que nascem de novo a cada viagem. Nenhum é igual ao outro." |
| 2 | Oceano e Praia | Tarde | "Neles vivem Ecobeasts de todo tipo, uns fracos, outros fortíssimos. É aqui que você e a sua equipe vão explorar, lutar e crescer." |
| 3 | Floresta (Boreal) | Noite | "Há itens escondidos, construções raras e Ecobeasts que pouca gente já viu. Alguns só saem quando cai a noite." |
| 4 | Deserto | Tarde | "Há Domadores que só aparecem nesses mundos, e Arenas com insígnias que não existem em nenhum outro lugar." |
| 5 | Montanha | Final de tarde | "Cada bioma tem a sua natureza e os seus moradores. O que vive no alto da montanha não vive no deserto." |
| 6 | Neve e Geleira | Manhã | "É um mundo de mistérios que poucos Domadores desvendam. Tem Domador que vai passar a vida inteira sem ver tudo." |
| 7 | Vulcão | Noite | "E nada disso é fácil de encontrar. Mas quem explora sempre volta com alguma coisa. Pronto para a primeira viagem?" |

## Decisões

| Decisão | Motivo |
| --- | --- |
| Só na primeira vez em "Explorar randomicamente" | Do dono |
| A câmera desliza na diagonal, da esquerda de cima para a direita de baixo, e as paisagens trocam por transição | Do dono |
| Cada paisagem é um mapa real do gerador, com Vulcão, Neve e Geleira, Floresta, Deserto, Montanha e Oceano | Do dono |
| A narração fala de Ecobeasts fracos e fortes, itens escondidos, construções raras, Arenas, insígnias e Domadores únicos, mesmo antes de existirem no mapa sorteado | Do dono ("Sim, como promessa") |
| Mapas vivos (abordagem A) | Do dono |
| A lista das paisagens no código do servidor | Do dono |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| A "primeira vez" é o Marco `intro_explorar`, gravado pela rota dos Marcos | Fica no servidor, vale em qualquer aparelho e não pede tabela nova |
| Quem já jogou antes desta iniciativa também vê a apresentação, uma vez | Ninguém a viu ainda; ela também mostra os biomas raros a quem não os achou |
| Uma fala por paisagem: o toque no fim da fala troca as duas | Liga o que se lê ao que se vê, como na abertura do Hub |
| Cada paisagem tem uma hora fixa, e duas são à noite | Mostra a luz do dia, os vagalumes do Boreal e a lava acesa, e termina no Vulcão à noite, o mais forte |
| A ordem vai do calmo ao raro, terminando no Vulcão | Cresce até o fim, como um trailer |
| Ecobeasts passeando em cada paisagem, sorteados entre os que nascem nela na hora dela | Mostra o que mora em cada bioma e alguns raros; à noite, só quem sai à noite, como diz a fala 3 |
| A apresentação vale para toda entrada no mapa sorteado, o "Explorar zona" da Viagem também | É o mesmo mundo; quem chega por outro caminho também nunca o viu |
| As seeds são fixas; uma mudança no gerador que estrague uma paisagem quebra o teste dela, e quem mudou acha a seed nova pelo script | Buscar as seeds a cada subida do servidor custaria centenas de mapas gerados; o teste avisa na hora |
| A fusão é uma foto da tela que some por cima da paisagem nova, com um palco só | A luz do dia lê a tela inteira, então dois palcos vivos iluminariam o de trás duas vezes; um `SubViewport` por palco resolveria, mas renderiza na resolução lógica e borraria a pixel art. A foto é a tela de verdade, sem custo depois da troca |
| A transição é uma fusão de 0,8 s da paisagem velha para a nova | Suave e simples |
| A placa com o nome da paisagem no topo | Ensina o nome dos biomas sem fala extra |
| A música de Explorar, a mesma do mapa sorteado | Continua na entrada do mapa, sem corte |
| O Pular e o fim gravam o Marco; o Voltar do aparelho volta ao menu sem gravar | Quem saiu no meio vê de novo na próxima vez |
| Se a rota falhar, vai direto ao mapa, sem gravar o Marco | A apresentação nunca trava o jogador |

## Fases

| # | Fase | Assunto | Status |
| - | --- | --- | --- |
| 1 | [01-showcase-maps](01-showcase-maps.md) | A lista das paisagens no servidor, o script que acha as seeds e a rota `GET /v1/explore-intro` | concluída |
| 2 | [02-intro-screen](02-intro-screen.md) | A tela da apresentação: a câmera diagonal, a fusão, as falas, o Pular, a hora de cada paisagem e o Marco | concluída |
