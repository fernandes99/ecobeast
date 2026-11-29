# 01. As paisagens no servidor

- **Status:** concluída
- **Depende de:** [volcano](../volcano/), [glacier](../glacier/), [map-realism](../map-realism/), [biome-zones](../biome-zones/)

## Contexto

A apresentação da [02](02-intro-screen.md) mostra 7 paisagens de mundos sorteados de verdade (ver o [README](README.md)). O gerador já é determinístico pela seed e aceita forçar o clima, o vulcão, a ilha vulcânica e a Geleira pela `MapConfig`. Falta escolher as seeds em que cada paisagem fica bonita e servir os mapas ao jogo.

## Escopo

- `server/src/domain/exploration/map-showcase.ts` (novo): a lista das paisagens e o recorte de cada uma.
- Uma rota nova no módulo `server/src/exploration/` (`GET /v1/explore-intro`).
- O script de desenvolvimento que procura as seeds.

## Requisitos

**A lista**

- **RF-01:** `SHOWCASES` em `map-showcase.ts` lista as 7 paisagens do README, na ordem. Cada uma tem `slug`, `title` (o nome na placa, em pt-BR), `seed`, os ajustes da `MapConfig` por cima do `DEFAULT_MAP_CONFIG` (por exemplo, `volcanoIslandChance: 1` no Vulcão, o `climate` frio e `glacierChance: 1` na Neve e Geleira, o `climate` quente no Deserto), o `dayPart` (o slug da parte do dia de `day_phases`) e a janela: o retângulo que a câmera atravessa, em linhas e colunas da tela (coordenadas de offset), porque um intervalo de `q` e `r` é um paralelogramo inclinado na tela (o x do desenho é `64q + 32r`, `HexMapView`).
- **RF-02:** cada janela tem o assunto da paisagem bem à vista: a cratera e a lava no Vulcão; a Neve e a Geleira, com o lago se houver, na Neve e Geleira; a Água profunda, a Água rasa e a Praia no Oceano e Praia; e o bioma do nome ocupando a maior parte da janela nas outras. As janelas têm o mesmo tamanho, o bastante para a câmera andar na diagonal durante uma fala (o construtor acerta o tamanho, por volta de 30 × 40 hexágonos).
- **RF-03:** o mapa de cada paisagem tem o tamanho normal (`tileCount` do padrão), para ser o mesmo mundo que um jogador poderia receber; só a janela vai ao jogo, com uma margem de hexágonos em volta (o construtor acerta, por volta de 6), porque o `HexMapView` desenha a borda do recorte como cachoeira na água e paredão na terra, e a câmera não pode vê-la.
- **RF-03a:** as seeds são fixas. Uma mudança no gerador que estrague uma paisagem quebra o teste de unidade dela (ver os critérios), e quem mudou o gerador roda o script do RF-04 de novo e atualiza o `SHOWCASES` no mesmo commit.

**O script**

- **RF-04:** um script de desenvolvimento procura, em muitas seeds, a de cada paisagem que cumpre o RF-02 e imprime a seed e a janela, para copiar no `SHOWCASES`. Ele não roda no `npm test` (por exemplo, um teste do Vitest pulado sem uma variável de ambiente, como `SHOWCASE_SEARCH=1`). O critério de cada paisagem fica no script (por exemplo, a janela com mais hexágonos de Deserto; no Vulcão, a centrada na cratera).

**A rota**

- **RF-05:** `GET /v1/explore-intro` (com login) responde `showcases`: as 7 paisagens, na ordem, cada uma com `slug`, `title`, `day_part`, `window` (`col`, `row`, `cols` e `rows`, a janela de dentro, que a câmera atravessa) e `map`, no mesmo formato do `map` de `POST /v1/me/exploration` (`ExplorationMapDto`, para o jogo ler com o `ExplorationMap.from_dict`), só com os hexágonos, as pontes e as peças da janela, e com as zonas aplicadas (`assignZones`, as plantas de cada zona). `island` é nulo, e `actions`, `trails`, `walls`, `npcs` e `tamers` vêm vazios.
- **RF-06:** cada paisagem traz em `creatures` até 4 Ecobeasts passeando, sorteados por uma seed fixa entre as espécies que nascem nos biomas da janela (`species_biomes`) na parte do dia da paisagem (`speciesBornAt`, no meio da parte), para a noite mostrar só quem sai à noite, com pelo menos um de raridade acima de Comum quando houver (a raridade vem de uma consulta à parte: o `loadSpawnSpecies` não a traz), cada um num hexágono de terra da janela (um da água, na água). Eles são só enfeite: não ficam guardados na exploração do jogador e não abrem luta.
- **RF-07:** os mapas são gerados na primeira chamada e guardados na memória do servidor; as chamadas seguintes respondem o guardado. Os Ecobeasts passeando seguem o catálogo de quando foram gerados (a próxima subida do servidor gera de novo).
- **RF-08:** a rota é documentada no OpenAPI, com a descrição em pt-BR.

## Fora do escopo

- Guardar o "já viu" (é o Marco da [02](02-intro-screen.md), pela rota dos Marcos que já existe).
- Os Domadores NPC na paisagem.
- Mudar o mapa sorteado de verdade.

## Critérios de aceite

- [x] O teste de unidade gera cada paisagem do `SHOWCASES` e confere o assunto dela na janela: lava no Vulcão, Geleira na Neve e Geleira, Deserto no Deserto, Água profunda e Praia no Oceano e Praia, Montanha na Montanha, Boreal na Floresta e Planície na Planície.
- [x] O teste de unidade confere que duas gerações da mesma paisagem dão a mesma janela.
- [x] O e2e da rota: sem login dá 401; com login responde 7 paisagens no formato do RF-05 (sem conferir valores de balanceamento).

## Desenho técnico

- `map-showcase.ts` mora em `src/domain/exploration/` porque é regra pura: dada a lista, gera o mapa (`generateMap` com a `MapConfig` somada), recorta a janela e sorteia os passeantes (recebendo as espécies por bioma como argumento). Sem Nest nem Prisma.
- A rota fica num controlador novo do módulo `exploration` (o caminho não é `/v1/me/...` porque não depende do jogador, mas pede login como as outras). O serviço lê as espécies por bioma com a mesma consulta do sorteio do Explorar (`loadSpawnSpecies`), aplica as zonas (`loadZones`, `assignZones`) e guarda o resultado num campo do serviço.
- As peças da janela saem do `toPropDto` e os passeantes do `toMapCreatureDto`, como no Explorar. O `toMapCreatureDto` é privado do `exploration.service.ts` hoje: passa a ser exportado (ou vai para um arquivo comum do módulo).
- O teste de cada paisagem confere a janela de dentro (a que a câmera vê), não a margem.

## Como ficou

- A janela de dentro tem 20 colunas por 48 linhas, com 6 de margem (`SHOWCASE_COLS`, `SHOWCASE_ROWS` e `SHOWCASE_MARGIN`); o recorte inteiro tem 1.920 hexágonos.
- A nota de cada paisagem (`showcaseScore`) mora em `map-showcase.ts`, e o teste e o script usam a mesma. Os limites: 45% de Planície, 45% de Boreal e 40% de Deserto; na Montanha, 8% de Montanha e 30% de Montanha, Colina e Pedra (ela é rara, perto de 2% do mapa); no Oceano e Praia, 20% a 60% de Água profunda e 5% de rasa e de Praia; na Neve e Geleira, 20 hexágonos de Geleira e 25% de Neve; no Vulcão, 5% de lava, 25% do cone e 10% de Praia e água.
- As seeds, de 40 procuradas por paisagem: Planície 18, Oceano e Praia 17, Floresta 11, Deserto 36, Montanha 35, Neve e Geleira 27 e Vulcão 24 (a ilha vulcânica).
- Gerar um mapa leva perto de 0,5 s, então a primeira chamada leva uns 4 s; as outras respondem da memória.

## Verificação

```bash
cd server
SHOWCASE_SEARCH=1 npx vitest run src/domain/exploration/map-showcase-search
npm run lint && npm run typecheck && npm test
npm run test:e2e
```

## Tarefas

- [x] O script de busca e as 7 seeds e janelas.
- [x] `map-showcase.ts` com o recorte e os passeantes, e os testes de unidade.
- [x] A rota, o DTO e o e2e.
- [x] Atualizar o `server/CLAUDE.md` (a rota no módulo `exploration`).
