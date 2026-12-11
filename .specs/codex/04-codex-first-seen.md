# 04. Aviso de Ecobeast novo

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [01-codex-records](01-codex-records.md), [03-codex-registered](03-codex-registered.md), [explore-ui 05](../explore-ui/05-unknown-challenger.md) (o Enfrentar às cegas)

## Contexto

Em 2026-12-11, o dono pediu "mais a sensação de que estamos completando o Bestiário". Hoje, uma espécie passa de "???" para visto (a sombra) sem nenhum aviso: o servidor grava o visto quando o inimigo entra em campo (`BoardBattleService.recordSeen`, pelo `enemySpeciesEntered`), e só a captura e a Evolução mostram o "Novo registro no Bestiário!" (fase 03).

O dono escolheu o momento: o aviso aparece **quando a espécie nova entra em campo**, algo como "Um novo Ecobeast apareceu!", e não no fim da luta. E escolheu que **o servidor diz** quais espécies são novas, como no `registered_species_ids` (o jogo não compara listas).

A regra do visto não muda: continua contando na entrada, mesmo que o jogador fuja ou perca.

## Escopo

- O servidor devolver, em toda resposta da luta no tabuleiro, as espécies que ficaram vistas pela primeira vez nela e o total de vistos.
- O aviso na luta, na entrada do Ecobeast novo.

## Fora do escopo

- Mudar quando uma espécie conta como vista.
- O aviso fora da luta (o Bestiário só registra visto em luta).
- A luta ranqueada e a de sandbox, que não gravam o visto.
- O tutorial (`RecordedBattleSource`), que não fala com o servidor.
- A captura de uma espécie nova continua com o aviso da fase 03; se ela foi vista nesta mesma luta, os dois avisos aparecem, cada um no seu momento.

## Requisitos

- **RF-01, o servidor:** a gravação do visto passa a devolver as espécies que não tinham linha em `codex_entries` (um `INSERT ... ON CONFLICT DO NOTHING RETURNING "species_id"`). A resposta da luta (`BoardBattleResponseDto`, a da abertura e a de cada vez) ganha:
  - `discovered_species_ids: number[]`: essas espécies, vazia quando nenhuma;
  - `codex_seen_count: number | null`: o total de espécies vistas do jogador depois da gravação, `null` quando a lista vem vazia.
  Uma falha na gravação continua não atrapalhando a luta, e aí a lista vem vazia.
- **RF-02, o modelo:** o `BoardTurn` lê `discovered_species_ids` (lista vazia quando falta) e `codex_seen_count` (0 quando falta).
- **RF-03, quando aparece:** na luta, o aviso aparece uma vez por espécie de `discovered_species_ids`:
  - na abertura, depois de a câmera passar pelo time inimigo;
  - no meio da luta (um Ecobeast da reserva de um Domador NPC), logo depois de ele entrar no tabuleiro.
  Duas entradas da mesma espécie (um bando) mostram um aviso só. Várias espécies novas mostram um aviso de cada vez. A luta espera o aviso fechar.
- **RF-04, o que mostra:** o cartão da prévia B, escolhido pelo dono em 2026-12-11 (a outra era uma faixa no meio do tabuleiro). A luta escurece por trás; no centro, um painel `BattleTheme` com:
  - "Um novo Ecobeast apareceu!" em dourado;
  - a arte da espécie, grande, que entra como sombra com "???" no lugar do nome e se revela, com o brilho dourado atrás;
  - "#{número} {nome}";
  - o ícone do Bestiário e "Bestiário: {vistos} de {total} vistos", com uma barra dourada que sobe de {vistos − 1} para {vistos}; o total é o número de espécies do catálogo, o mesmo do Bestiário;
  - "Toque para continuar".
- **RF-05, fechar:** um toque durante a revelação só a termina; o toque seguinte fecha. O voltar do aparelho fecha na hora. No celular, o toque também chega como clique emulado, e só um deles conta.
- **RF-06:** no tutorial, o aviso não aparece.

## Critérios de aceite

- [ ] Com o Bestiário limpo (o "Limpar Bestiário" do Debug), a primeira luta contra uma espécie mostra o aviso quando ela aparece, com o nome e a contagem certa.
- [ ] A segunda luta contra a mesma espécie não mostra o aviso.
- [ ] Um bando de dois da mesma espécie nova mostra um aviso só.
- [ ] Um Ecobeast novo que entra da reserva de um Domador NPC mostra o aviso na entrada dele.
- [ ] Fugir depois do aviso deixa a espécie como vista (sombra) no Bestiário e no cartão Enfrentar.
- [ ] O voltar do aparelho fecha o aviso, e a luta segue.
- [ ] Os testes do servidor passam, e o projeto abre sem erros nem avisos de script.

## Desenho técnico

Servidor:

- `src/codex/codex.service.ts`: `recordSeen` devolve `{ discovered: number[], seenCount: number | null }`. O `seenWrite` (usado na escolha do inicial, dentro de uma transação) não muda.
- `src/board-battle/board-battle.service.ts`: o `recordSeen` privado devolve o resultado acima (vazio no erro), e as quatro chamadas o passam ao `toResponse`.
- `src/board-battle/board-battle.mapper.ts` e `board-battle.dto.ts`: os dois campos novos.

Jogo:

- `res://domain/models/board_turn.gd`: `discovered_species_ids` e `codex_seen_count`.
- `res://screens/codex/codex_seen_overlay.gd` e `.tscn` (novos): `CodexSeenOverlay`, com `play(species_id, seen, total)`, que espera fechar.
- `res://screens/board_battle/board_battle_screen.gd` e `.tscn`: o aviso na abertura e na entrada, a lista do que já foi avisado nesta luta e o `handle_back`.

## Verificação

```bash
cd server && npm test
cd server && npm run start:dev
godot --headless -d --path client --quit-after 60
```

No editor (F5), com `ENABLE_TEST_BATTLE` ligada no servidor: limpar o Bestiário no Debug e seguir os critérios de aceite, na luta de teste do Hub, contra um selvagem e contra um Domador NPC.

O que foi conferido em 2026-12-11: os testes e2e do Bestiário cobram `discovered_species_ids` e `codex_seen_count` na luta contra selvagem, contra Domador e na segunda luta contra a mesma espécie (com um bando de dois). Uma cena temporária, já apagada, compilou a tela da luta e conferiu: o `BoardTurn` lê os campos (e os vazios); o tutorial não enfileira; um bando e um Ecobeast do jogador não repetem o aviso; o cartão abre com a sombra e "???", revela o nome e a contagem, fecha no voltar, o primeiro toque antes da revelação só a termina e o segundo fecha; e a mesma espécie não avisa de novo. Uma revisão do diff achou que, no celular, o toque chegava duas vezes (como toque e como clique emulado), pulando a revelação ou o cartão seguinte; o clique emulado passou a ser ignorado, o voltar passou a fechar mesmo antes da revelação, e os dois têm teste na cena temporária. Falta o dono jogar no editor e no celular.

## Tarefas

- [x] A prévia do aviso, renderizada e mandada ao dono; aplicar só depois do ok.
- [x] O servidor e o teste do `recordSeen`.
- [x] O modelo e o aviso na luta.
- [x] Rodar a verificação, dizer o que ficou para o dono e mudar o status aqui e no README.
