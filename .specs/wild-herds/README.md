# wild-herds

Os selvagens deixam de cair um a um em hexágonos sorteados. Passam a nascer em grupos: alguns sozinhos, outros em bandos da mesma espécie, conforme o jeito de cada um e a raridade. O mapa fica com menos Ecobeasts no geral, com trechos vazios entre os grupos e nenhum perto de onde o Domador começa.

## Contexto

Em 2026-12-11, o dono pediu: "quero que eles começam a aparecer em bandos, porém nem todos vão ser assim, vão ter aqueles que vão aparecer sozinho também, dependendo da personalidade e raridade. Além disso, eu quero diminuir em geral o aparecimento de ecobeast, a cada 10 hexagono SEMPRE aparece um ecobeast". Depois, acrescentou: "não pode aparecer ecobeasts proximo do spawn do jogador". E resumiu: "melhorar no geral os aparecimentos dos ecobeasts".

Hoje (os detalhes estão em [biome-encounters](../biome-encounters/) e [day-phase-spawns](../day-phase-spawns/)):

- **No mapa sorteado**, `rollSpawns` (`server/src/domain/exploration/spawns.ts`) sorteia sempre `DEFAULT_SPAWN_CONFIG.count` = 500 selvagens, cada um à parte: escolhe a zona pelo peso, a espécie pela taxa do bioma e da zona e um hexágono qualquer da zona. O mapa tem 10.000 hexágonos, mas uns 3.700 são de água, e os 500 caem nos cerca de 6.500 restantes, o que dá 1 a cada 13 hexágonos. Nada impede um selvagem de nascer no `map.start`.
- **Nas ilhas**, `rollAreaSpawns` (`server/src/domain/islands/area-spawns.ts`) sorteia em cada área `spawn_count` selvagens (o "Ecobeasts nesta área" do editor, F2), cada um num hexágono qualquer da área, também sem olhar o `draft.start`.
- **A raridade** (`rarities`: Comum, Incomum, Raro, Épico e Ancestral) é só um rótulo. A [biome-encounters](../biome-encounters/README.md#decisões) decidiu que a taxa por bioma faz o papel de raridade de spawn. Esta iniciativa muda essa decisão: a taxa continua dizendo **quantas vezes** a espécie aparece, e a raridade passa a limitar **o tamanho do bando**.
- **A personalidade** de cada linha não está no banco, só na descrição e no prompt da arte.
- No jogo, cada selvagem é um `CreatureSprite` que passeia dentro do próprio hexágono. Os hostis ([hostile-creatures](../hostile-creatures/)) perseguem o Domador cada um por conta própria.

## Objetivos

1. Cada espécie diz no catálogo o tamanho do bando dela, de 1 (sozinha) a vários, editável pelo painel do Supabase.
2. A raridade põe um teto no bando: quanto mais rara, menor o grupo.
3. O mapa sorteado tem menos selvagens, proporcional à terra onde eles nascem, e os grupos ficam afastados uns dos outros.
4. Nenhum selvagem nasce perto do ponto de partida, no mapa sorteado e nas ilhas.
5. As ilhas usam os mesmos bandos, o mesmo afastamento e a mesma área livre no início.

## Anti-objetivos

- **Uma luta de vários contra um.** O bando é só o jeito de aparecer no mapa. Encostar num membro abre a luta 1 contra 1 de sempre, só contra ele.
- **Um mapa vazio.** Diminuir não pode deixar trechos grandes sem nada para fazer. O número de selvagens é uma constante que o dono ajusta jogando.
- **As ilhas já montadas mudarem de quantidade.** O "Ecobeasts nesta área" continua contando Ecobeasts.
- **Um Ecobeast épico andando em bando grande.** O teto da raridade vale sempre, mesmo se a espécie pedir mais.

## Decisões

Do dono, em 2026-12-11:

| Decisão | Motivo |
| --- | --- |
| Uns aparecem em bando e outros sozinhos, pela personalidade e pela raridade | Pedido do dono |
| Menos selvagens no geral, para o mapa todo, e não por zona | "diminuir em geral o aparecimento" |
| Nenhum selvagem perto do ponto de partida do Domador | Pedido do dono |
| Ao chegar num bando, a luta é contra um deles, 1 contra 1 | Escolheu "Um por vez" no lugar de enfrentar o bando inteiro |
| O bando é sempre da mesma espécie | Escolheu "Só a mesma espécie" no lugar da linha com um líder evoluído ou de espécies que combinam |
| As ilhas fixas também ganham os bandos, o afastamento e a área livre no início | Escolheu "Sim, as ilhas também" |
| O tamanho do bando fica em colunas da `species` (`herd_min`, `herd_max`), e o teto em uma coluna da `rarities` (`max_herd`) | Escolheu as colunas na espécie no lugar de uma tabela própria ou de só a raridade decidir |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| O teto por raridade: Comum 5, Incomum 4, Raro 3, Épico 2 e Ancestral 1 | Uma escada que deixa o difícil de achar mais especial. Com o Épico em 2, o Veilmoth, que "nunca se afasta do bando" e "aparece junto de uma irmã", nasce em par. Na conversa, tinha proposto Incomum 3, Raro 2 e Épico 1; a escada subiu um degrau pelo Veilmoth |
| O tamanho do bando de cada espécie é sorteado entre `herd_min` e `herd_max`, os dois limitados pelo `max_herd` da raridade | Uma conta só. O banco recusa `herd_min` maior que `herd_max` |
| Os valores de cada espécie seguem a tabela [abaixo](#o-bando-de-cada-espécie), lidos da descrição de cada uma. As formas evoluídas andam em grupos menores | Personalidade é o que o dono pediu para pesar. Evoluído é mais forte e mais raro de ver em grupo |
| No mapa sorteado, 1 Ecobeast a cada 30 hexágonos onde algum pode nascer (`hexesPerCreature: 30`), em vez dos 500 fixos. Em mapas como os de hoje, dá uns 330: o mar fundo também conta, porque há espécies que nascem nele, e a terra fica com uns 210. Na conversa, falei em uns 200 contando só a terra | O dono disse que hoje é demais. Contar pela terra faz um mapa menor ter menos, e o número vira uma constante de `spawn-config.ts` que o dono ajusta |
| Quem anda sozinho e cada bando contam como um grupo. Um membro de um grupo fica a pelo menos 4 hexágonos de qualquer membro de outro grupo (`groupSpacing: 4`) | Deixa trechos vazios de verdade entre os grupos, em vez de uma chuva espalhada |
| Os membros de um bando ficam em hexágonos vizinhos, um por hexágono, na mesma zona (ou área, na ilha) | O jogo já desenha um selvagem passeando dentro do próprio hexágono. Vizinhos parecem um bando sem mudar o jogo |
| Nenhum selvagem a até 8 hexágonos do ponto de partida (`startClearRadius: 8`), no mapa sorteado (`map.start`) e na ilha (`draft.start`) | O dobro do raio da névoa (4): a primeira tela abre sempre sem ninguém |
| Na ilha, o `spawn_count` da área continua contando Ecobeasts. Os grupos são sorteados até chegar nele, e o último bando é cortado no que falta | As ilhas já montadas ficam com a mesma quantidade. Na conversa, tinha dito que o número passaria a contar grupos; mudei para não exigir que o dono revise as ilhas |
| Se não couber mais nenhum grupo (zona pequena, afastamento, área livre), o sorteio para com o que já pôs | Uma área pequena perto do início pode ficar com menos ou vazia. Não trava o servidor tentando para sempre |
| Cada membro do bando sorteia o próprio nível e é marcado hostil pela espécie, como hoje | Mesmas regras de nível e de hostil para todos |
| `SpawnSpecies.herd` é opcional: sem ele, a espécie nasce sozinha | As equipes dos Domadores NPC, o mapa de vitrine e os testes montam `SpawnSpecies` sem bando, e uma espécie criada depois no painel não quebra o sorteio |
| Os hostis de um bando perseguem cada um por conta própria, como hoje | É a regra da [hostile-creatures](../hostile-creatures/). Um bando de Ruvos hostis pode correr atrás do Domador junto. O dono confere se ficou bom |
| As equipes dos Domadores NPC, o Ecobeast posto pelo debug (F4, Spawn) e o mapa de vitrine (todos aparecem) não mudam | Não são selvagens sorteados para o Domador |

## O bando de cada espécie

Os valores da migração, já dentro do teto da raridade (no banco em 2026-12-11). O dono ajusta pelo painel.

| # | Espécie | Raridade (teto) | `herd_min`–`herd_max` | Por quê |
| --- | --- | --- | --- | --- |
| 1 | Ruvo | Raro (3) | 2–3 | Filhote de lobo: matilha pequena |
| 2 | Ruvak | Raro (3) | 1–2 | Corre pelas encostas, às vezes em dupla |
| 3 | Ruvaroth | Raro (3) | 1 | Surge sozinho nos eclipses |
| 4 | Nilu | Raro (3) | 1–3 | Tímido, junto nas poças |
| 5 | Nilgar | Raro (3) | 1–2 | Protege as poças onde nasceu |
| 6 | Nilgorr | Raro (3) | 1 | Nenhuma corrente o tira do lugar |
| 7 | Seedlet | Raro (3) | 1–2 | Filhote alegre |
| 8 | Grovequill | Raro (3) | 1–2 | Corre entre as árvores |
| 9 | Arbornix | Raro (3) | 1 | O bosque inteiro balança com ele |
| 10 | Hushling | Incomum (4) | 1 | Silencioso, anda só |
| 11 | Echofrost | Incomum (4) | 1 | Guarda a palavra do Domador |
| 12 | Clod | Comum (5) | 1–2 | Toupeira, cava sozinha ou em dupla |
| 13 | Crag | Incomum (4) | 1 | Abre túneis sozinho |
| 14 | Ingot | Raro (3) | 1 | Idem |
| 15 | Puffcoo | Comum (5) | 3–5 | "Vive em bandos nos campos" |
| 16 | Galecrest | Incomum (4) | 2–4 | "Os bandos o seguem como guia" |
| 17 | Tidebud | Raro (3) | 1–3 | Se esconde junto nas algas |
| 18 | Kelpcoil | Raro (3) | 1–2 | |
| 19 | Tempestide | Raro (3) | 1 | Chama a chuva sozinho |
| 20 | Lume | Incomum (4) | 1 | Dorme no oco de uma árvore |
| 21 | Owlume | Incomum (4) | 1 | Caça em silêncio |
| 22 | Noclume | Raro (3) | 1 | Guarda a noite |
| 23 | Snekit | Comum (5) | 1 | Zomba de quem passa, sozinha |
| 24 | Venomaw | Comum (5) | 1 | Nenhuma criatura chega perto do ninho |
| 25 | Prayling | Incomum (4) | 1 | Caçador de emboscada |
| 26 | Mantorn | Incomum (4) | 1 | Idem |
| 27 | Solantis | Incomum (4) | 1 | Idem |
| 28 | Umbrantis | Incomum (4) | 1 | Idem |
| 29 | Sandlurk | Incomum (4) | 1 | Enterrado na duna, sem pressa |
| 30 | Dunestrike | Incomum (4) | 1 | Idem |
| 31 | Hopling | Incomum (4) | 1–3 | Não deixa ninguém sem curativo |
| 32 | Pouchmend | Incomum (4) | 1–2 | Já leva o filhote na bolsa |
| 33 | Glimshell | Raro (3) | 1–3 | Tomam sol juntos |
| 34 | Lumoshell | Raro (3) | 1–2 | Lento demais para acompanharem |
| 35 | Prismback | Raro (3) | 1 | Dorme há mais tempo que qualquer um |
| 36 | Veilmoth | Épico (2) | 2 | "Nunca se afasta do bando" |
| 37 | Gatemoth | Épico (2) | 1 | Guardião de altar |
| 38 | Snelt | Comum (5) | 1–2 | Vaidoso com a concha |
| 39 | Smeltrudge | Comum (5) | 1 | Para em cada pedra |
| 40 | Magmollusk | Comum (5) | 1 | Olha de cima os outros |
| 41 | Fuzzap | Raro (3) | 2–3 | Assustados andam juntos |
| 42 | Blizzvolt | Raro (3) | 1–2 | De vigília |
| 43 | Nectoad | Comum (5) | 1–2 | Senta no meio das flores |
| 44 | Toxbloom | Comum (5) | 1 | Não abaixa o queixo para ninguém |
| 45 | Budflit | Comum (5) | 2–4 | Escondidas entre as pétalas |
| 46 | Cheerwing | Comum (5) | 2–4 | A torcedora mais barulhenta |
| 47 | Galafly | Incomum (4) | 1–3 | Rege o time |
| 48 | Bumbit | Comum (5) | 3–5 | Colmeia |
| 49 | Buzzwork | Comum (5) | 2–4 | Manda nos outros sem parar |
| 50 | Bloomarch | Incomum (4) | 1 | Decide onde cada um pisa |
| 51 | Kidzen | Incomum (4) | 2–4 | Cabritinho que pula de pedra em pedra |
| 52 | Mantrock | Incomum (4) | 1–2 | Protege quem escolhe |
| 53 | Summitra | Raro (3) | 1 | Medita no ponto mais alto |

Uma espécie nova criada pelo painel nasce com `herd_min` e `herd_max` em 1 (o padrão das colunas), ou seja, sozinha, até o dono mudar. As linhas novas propostas pela skill `catalog-balance` passam a dizer também o tamanho do bando.

## Fora do escopo

- Lutar contra o bando inteiro ou contra mais de um selvagem por vez.
- Bandos de espécies diferentes ou com um líder evoluído.
- O bando andar junto pelo mapa (cada membro segue passeando no próprio hexágono) e a perseguição em grupo dos hostis.
- Mostrar o tamanho do bando no Bestiário, no F1 ou no editor de ilhas.
- Mudar onde nascem os Domadores NPC (eles já ficam a mais de 3 hexágonos do início) e os itens do chão.
- Taxas por raridade: quantas vezes uma espécie aparece continua vindo da taxa por bioma e por zona.

## Pré-requisitos

- [biome-encounters](../biome-encounters/), [biome-zones](../biome-zones/) e [day-phase-spawns](../day-phase-spawns/): o sorteio de hoje no mapa.
- [islands](../islands/): as áreas das ilhas e o `spawn_count`.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-herd-data](01-herd-data.md) | As colunas `herd_min`, `herd_max` e `max_herd` no banco, na carga inicial e no catálogo | concluída (aprovada pelo dono em 2026-12-11) |
| 2 | [02-herd-spawns](02-herd-spawns.md) | O sorteio em grupos, com menos selvagens, o afastamento e a área livre no início, no mapa sorteado e nas ilhas | concluída (aprovada pelo dono em 2026-12-11) |
