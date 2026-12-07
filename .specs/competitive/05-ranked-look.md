# 05. O visual novo do competitivo

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Substituída por:** [06-ranked-blue](06-ranked-blue.md) (o visual azul)
- **Depende de:** [03-battle-screen](03-battle-screen.md), [04-ranked-flow](04-ranked-flow.md)

## Contexto

As fases 03 e 04 puseram o fluxo no ar com uma cara simples: o céu da Home, um pedestal marrom com rostos e cartões soltos no meio da tela. O dono escolheu, pelos esboços, um visual mais organizado. A tela de Batalha e o adversário encontrado seguem o esboço "B · Cartas" sem as cartas: cada Ecobeast aparece de corpo inteiro sobre um degradê circular da cor do Elemento principal dele. O histórico segue o esboço "A · Coliseu": o resumo, as abas e a faixa verde ou vermelha.

As regras da luta, da busca e da Glória não mudam. O servidor só passa a devolver dois números a mais no perfil.

## Escopo

- `server/src/ranked/`: `wins` e `defenses_held` no `GET` e no `PUT` do perfil.
- `client/screens/ranked/`: a tela de Batalha, o cartão do adversário e o histórico refeitos; uma peça nova para o Ecobeast com o degradê (`RankedSlot`).
- `client/domain/models/ranked_profile.gd`: os dois números.
- `client/ui/icons/shield.svg` (novo): o ícone da defesa.
- `client/ui/theme/palette.gd`: as cores do bloco da Glória e das faixas.

## Fora do escopo

- O painel de troca do time (`RankedTeamPicker`), que fica como está.
- A tela da luta e o fim dela.
- O ranking, as divisões e as recompensas (`ranked-ladder` e `ranked-rewards`, no roadmap).

## Requisitos

**O servidor**

- **RF-01:** o perfil (`GET /v1/me/ranked` e a resposta do `PUT /v1/me/ranked/team`) ganha `wins` e `defenses_held`:
  - `wins` conta as lutas `done` em que o Domador venceu: como atacante com `attacker_won`, ou como defensor sem ele.
  - `defenses_held` conta só as defesas vencidas.
  - Os dois saem de contagens no `ranked_matches`, lidas junto com o `unseen_defenses`.

**A tela de Batalha**

- **RF-02:** o fundo é escuro, um degradê de cima para baixo de `UiPalette.BACKGROUND` a `UiPalette.BACKGROUND_DEEP`. O céu da Home sai desta tela.
- **RF-03:** o topo tem o botão redondo de voltar e o título "Batalha", lado a lado. A Glória sai do canto e vai para o bloco do RF-04.
- **RF-04:** o bloco da Glória é um painel arredondado com um degradê dourado na diagonal e a borda dourada. Dentro dele ficam:
  - na esquerda, o escudo da insígnia `arena` (`assets/ui/badges/arena.png`) em 64 px, com o filtro mais próximo;
  - no meio, o número da Glória grande, com o separador de milhar, e "GLÓRIA" embaixo;
  - na direita, "Vitórias" e "Defesas" com os números do RF-01.
- **RF-05:** embaixo do bloco fica a linha de seção: "TIME DE BATALHA" em `TEXT_SECONDARY` na esquerda e "✎ Trocar" na direita, um botão plano que abre o `RankedTeamPicker`.
- **RF-06:** os 3 do time ficam lado a lado, cada um num `RankedSlot`. Tocar num deles também abre o `RankedTeamPicker`. Cada `RankedSlot` tem:
  - o degradê circular atrás;
  - o `front.png` do Ecobeast por cima do degradê;
  - a bolinha dourada com o lugar (1, 2 ou 3) no canto de cima à esquerda;
  - o `ElementIcon` do Elemento principal no canto de cima à direita;
  - o nome da espécie e, embaixo, a pílula escura "Nv. N".
- **RF-07:** o degradê circular é um círculo do tamanho do `RankedSlot`. A cor é a do Elemento principal (o primeiro de `element_ids`, `GameData.get_element(id).color`), clareada a 35% para o branco. Ela vai de 48% de opacidade no centro a 22% em 62% do raio e some na borda. É uma `GradientTexture2D` radial, sem arquivo de imagem.
- **RF-08:** embaixo do time fica "Média Nv. 31 · 3×3" em `TEXT_SECONDARY`. Com o time incompleto, fica "Escolha 3 Ecobeasts.".
- **RF-09:** embaixo, presos ao pé da tela, ficam o **Buscar batalha** (o botão de jogo vermelho, como hoje) e o **Histórico** (o botão escuro com a bolinha do `unseen_defenses`), um em cima do outro e na largura da tela.
- **RF-10:** com erro ao ler o perfil ou sem os 3 Ecobeasts, a mensagem do servidor aparece no lugar do time. O bloco da Glória fica com "–", e o Buscar batalha e o Trocar ficam apagados, como hoje.

**O adversário encontrado**

- **RF-11:** o cartão vira uma tela inteira por cima da tela de Batalha, com o fundo num degradê radial do dourado escuro no meio para o `BACKGROUND_DEEP` na borda.
- **RF-12:** a tela tem, de cima para baixo:
  - a faixa do adversário, um degradê vermelho que some para a direita, com o nome na esquerda e "1.262 Glória" em dourado na direita. Com o sombra, o nome ganha "Domador sombra" embaixo, menor;
  - os 3 do adversário em `RankedSlot`s sem o lugar nem o nome, só o nível;
  - a medalha "VS" no meio, um círculo dourado com a borda escura;
  - "Iniciando" na esquerda da medalha e "batalha..." na direita, com os pontinhos animados como hoje;
  - embaixo da medalha, a barra dourada que enche nos 5 s;
  - os seus 3, também em `RankedSlot`s;
  - a sua faixa, azul, com o seu nome e a sua Glória.
- **RF-13:** a entrada é animada, em menos de 0,6 s ao todo: as faixas entram deslizando dos lados, os `RankedSlot`s crescem de 0 ao tamanho normal um depois do outro, e a medalha cresce com um pulo. O tempo de 5 s e o voltar bloqueado continuam como na [04](04-ranked-flow.md).

**O histórico**

- **RF-14:** o histórico vira uma tela inteira por cima da tela de Batalha, no mesmo fundo escuro. Ela tem o botão redondo de voltar e o título "Histórico". O voltar do aparelho e o botão fecham a tela.
- **RF-15:** o resumo fica em três caixas lado a lado: as vitórias, as derrotas e a soma dos deltas de Glória (verde se positiva, vermelha se negativa e cinza no 0). Embaixo vem "Nas últimas N lutas.", com N igual ao número de lutas lidas. O jogo só soma as lutas que o servidor mandou.
- **RF-16:** as abas **Todas**, **Ataques** e **Defesas** filtram a lista no jogo, sem chamar o servidor. A escolhida fica azul.
- **RF-17:** cada luta é uma linha arredondada com:
  - a faixa na esquerda, verde na vitória e vermelha na derrota;
  - o ícone numa caixinha escura: o `challenge.svg` no ataque e o `shield.svg` na defesa;
  - o nome do adversário e, embaixo, menor, "Ataque" ou "Defesa", mais "Domador sombra" quando é o sombra e o "há quanto tempo" de hoje, separados por "·";
  - os 3 rostos do time dele, pequenos e um por cima do outro;
  - o delta de Glória na direita, com as cores de hoje.
- **RF-18:** sem lutas, a lista diz "Nenhuma batalha ainda.". Com a aba vazia, ela diz "Nenhum ataque ainda." ou "Nenhuma defesa ainda.". O resto (ler o histórico zera a bolinha) continua como na [03](03-battle-screen.md).

## Critérios de aceite

- [x] `GET /v1/me/ranked` devolve `wins` e `defenses_held` certos depois de um ataque vencido e de uma defesa vencida no e2e.
- [x] A tela de Batalha mostra o bloco da Glória com o escudo, as vitórias e as defesas, e os 3 do time de corpo inteiro sobre o degradê da cor do Elemento principal.
- [x] Um Ecobeast de Sombra aparece com o degradê visível no fundo escuro.
- [ ] Tocar num do time ou no "Trocar" abre a troca do time.
- [ ] Buscar batalha mostra o adversário encontrado com as faixas, a medalha, a barra dos 5 s e a entrada animada, e abre a luta.
- [x] O histórico mostra o resumo, as abas filtram, e cada luta tem a faixa, o ícone de ataque ou defesa, os rostos e o delta.
- [x] O projeto abre sem erros nem avisos de script.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam.

## Desenho técnico

- `RankedSlot` (`client/screens/ranked/ranked_slot.gd`, `class_name`) é um `Control` montado por código, com `set_creature(species_id: int, level: int, place: int, show_name: bool)` (lugar 0 esconde a bolinha). O degradê é um `TextureRect` com a `GradientTexture2D` (`fill = FILL_RADIAL`, `fill_from` no centro e `fill_to` na borda), atrás de um `TextureRect` com o `front.png`.
- O `RankedUi` ganha `glory_block(profile)`, `banner(name, glory, color, is_shadow)` e o fundo escuro, para a tela, o cartão e o histórico usarem as mesmas peças.
- As cores novas vão para o `UiPalette`, sem cor fixa nas cenas:
  - `RANKED_GLORY_FROM`, `RANKED_GLORY_TO` e `RANKED_GLORY_BORDER`, do bloco da Glória;
  - `RANKED_ATTACKER` (vermelha) e `RANKED_DEFENDER` (azul), das faixas;
  - `RANKED_MEDAL`, da medalha.
- O `shield.svg` é branco, como os outros ícones, e é tingido por `modulate`.

## Como ficou

- O servidor conta as vitórias e as defesas com duas contagens no `ranked_matches` (ataques vencidos e defesas vencidas), lidas junto com o `unseen_defenses`; `wins` é a soma das duas. O e2e do competitivo confere os dois números depois do Desistir de Ana contra Caio e da vitória dela contra Bia.
- O `RankedSlot` posiciona as peças à mão (`_layout`). Ele refaz o layout quando a pílula do nível e o nome mudam de tamanho mínimo, porque o tamanho medido antes de a fonte do tema chegar sai grande demais. O degradê é 1,3 vez o tamanho da arte e passa da borda do `RankedSlot`.
- O bloco da Glória e as faixas usam o `RankedUi.gradient_panel`: um `Panel` arredondado com `clip_children` recorta a `GradientTexture2D`, e um `PanelContainer` por cima tem a borda e o conteúdo.
- A linha do histórico não usa o `clip_children`. Com o fundo quase transparente da linha, o recorte apagava o conteúdo; a faixa da esquerda tem os cantos arredondados próprios.
- A entrada do adversário encontrado espera um quadro para as faixas terem a posição final antes de deslizarem.
- Conferido com fotos de uma cena temporária, com dados de exemplo: a tela de Batalha, o adversário encontrado (no começo da entrada e parado) e o histórico nas abas Todas e Defesas. Os critérios da troca pelo toque e da luta aberta pelo adversário encontrado ficam para o dono conferir no jogo.
