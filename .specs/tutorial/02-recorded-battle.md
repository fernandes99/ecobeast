# 02. A luta gravada

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [01-lupa](01-lupa.md) (só para a ordem; não usa nada dela)

## Contexto

A luta do tutorial não fala com o servidor ([arquitetura](architecture.md#a-luta-gravada-fase-02)). Esta fase faz as duas metades disso: o script que grava as 3 lutas pelo motor do servidor e a tela da luta tocando uma gravação. O diretor (o escurecer, a mãozinha e as falas) é a fase 03. Aqui, a luta gravada já abre pelo F5 e se joga tocando os botões na ordem certa.

## Escopo

- `server/src/board-battle/board-battle.service.ts` (exportar o `toResponse`, ou movê-lo para o `board-battle.mapper.ts`, sem mudar o que ele faz).
- `server/scripts/record-tutorial.ts` (novo, rodado à mão como o `prisma/recompute-island-hashes.ts`; não é rota).
- `client/tutorial/battle_ruvo.json`, `battle_nilu.json` e `battle_seedlet.json` (gerados) e o `client/export_presets.cfg` (incluir `tutorial/*.json`).
- `client/screens/board_battle/`: `battle_source.gd`, `session_battle_source.gd` e `recorded_battle_source.gd` (novos) e o `board_battle_screen.gd`.
- `client/screens/hub/hub_debug_panel.gd` (o botão de teste).

## O que a luta tem (fixo no script)

- **Lado do jogador:** o inicial (a 1ª forma da linha: Ruvo, Nilu ou Seedlet), o Glimshell (33) e o Hopling (31), todos no nível 5, com as Técnicas que o script escolher entre as que cada um aprende até o nível 5. O Glimshell precisa de uma Técnica de Luz.
- **Bando:** 3 Budflit (45), selvagens, no nível 4.
- **Mochila:** 1 Tônico Leve (`light_tonic`, 4), 1 Amora Silvestre (`wild_berry`, 17) e 1 Semente de Vínculo (`bond_sphere`, 1).
- **Tabuleiro:** o menor do 3×3 (8 colunas por 8 linhas, o mínimo da board-size), inteiro, sem as mordidas sorteadas, com o chão de Planície.
- **Sorte:** sem erro, sem crítico, sem estado sorteado, e a Semente captura (as 3 tentativas falham em se soltar).
- **A ordem**, que precisa casar com os 11 passos do [README](README.md#os-passos-da-luta): o inicial anda e usa uma Técnica; o Glimshell acerta o "Muito eficaz!" com a Técnica de Luz; o bando ataca; uma Técnica forte do jogador fica em espera; o Tônico cura um aliado ferido; um aliado passa a vez; dois Budflit desmaiam e o último fica com pouco HP, sem desmaiar; a Fruta; a Semente e a captura. As vezes que sobram são jogadas simples dos aliados (uma Técnica ou passar), escolhidas pelo script.

## Requisitos

**O servidor**

- **RF-01:** O `record-tutorial.ts` monta cada luta pelo motor (`startBoardBattle` e `applyBoardVez`), com o catálogo do banco local (`loadBattleCatalog`) e uma sorte controlada pelo script. Quando a IA do bando não fizer a jogada da ordem, o script escolhe a jogada do bando. O HP do último Budflit pode ser posto pelo script antes da vez da Fruta.
- **RF-02:** Cada resposta passa pelo mesmo `toResponse` das rotas, para o formato ser o da API.
- **RF-03:** O script grava os 3 arquivos em `client/tutorial/`, um por inicial, com:

```json
{
  "starter_species_id": 1,
  "start": { "...": "a resposta do começo, como a rota manda" },
  "turns": [
    { "body": { "position": 0, "action": { "type": "skill", "slot": 1, "target": { "q": -1, "r": 3 } }, "move": { "q": -1, "r": 4 } },
      "response": { "...": "a resposta dessa vez" } }
  ]
}
```

  O `body` é exatamente o que a tela manda no `Session.board_action`. O JSON sai com as chaves em ordem e indentação fixa, para rodar de novo dar o mesmo arquivo.
- **RF-04:** As rotas, o motor e o banco não mudam. O `toResponse` só muda de lugar ou ganha o `export`.

**O cliente**

- **RF-05:** O `BattleSource` (`class_name BattleSource`, `RefCounted`) tem `start() -> Result` e `act(body: Dictionary) -> Result`, com o `BoardTurn` em `data`. O `SessionBattleSource` faz o que a tela faz hoje: o `_begin()` escolhe a rota pelos parâmetros, e o `act` chama o `Session.board_action`. A tela passa a chamar a fonte no `_begin()`, no `_send()` e no `_pick_entry_cell()`. Fora do tutorial, nada muda.
- **RF-06:** O `RecordedBattleSource.new(starter_species_id: int)` lê `res://tutorial/battle_<linha>.json` da linha do inicial (a espécie base pela cadeia de evolução: um Seedlet evoluído usa a gravação do Seedlet). O `start()` devolve o `start`, e cada `act(body)` devolve a próxima `response` pelo `BoardTurn.from_dict`. Um `body` diferente do esperado devolve `Result` de erro ("Passo fora do roteiro do tutorial.") e avisa com `push_error`. Ele também expõe `next_body() -> Dictionary` (o próximo `body` esperado, vazio no fim) e `finished() -> bool`, para o diretor da fase 03. Ele nunca chama o `Session` nem o servidor.
- **RF-07:** Com o parâmetro `"tutorial": true`, a tela usa o `RecordedBattleSource` do inicial do jogador (`Session.player` e a equipe) e:
  - esconde o Fugir e o botão ×2;
  - não abre as telas de nível, Evolução, Técnica nova, Bestiário nem o `TamerLevelOverlay`, e não pede o jogador de novo ao servidor no fim;
  - no fim com a captura, abre a `VictoryResult` com a faixa "CAPTURA!", o rosto do Budflit, sem membros nem moedas, e não a esconde como faz na luta de teste (`_is_sandbox` e `_shows_victory`);
  - o Continuar da `VictoryResult` emite o sinal novo `tutorial_finished` da tela, em vez de sair, para a fase 04 decidir o que vem depois. Sem ninguém ligado ao sinal, a tela volta ao Hub (`Home.go()`).
- **RF-08:** A tela ganha o sinal `turn_shown` (emitido no fim do `_show_turn`, depois do `_begin_vez()` ou do fim) e a função `tutorial_send(body: Dictionary) -> void`, que manda um `body` pela fonte, pelo mesmo caminho do `_send()`, incluindo andar até o hexágono do `move`. A fase 03 usa as duas.
- **RF-09:** No F5 do Hub (só na versão de depuração), a aba Luta ganha o botão "Luta do tutorial", que abre a luta com `{"tutorial": true}`.

## Fora do escopo

- O diretor, as falas e o escurecer (fase 03). Aqui, a luta só se joga tocando os botões certos na ordem.
- A chegada do bando, o Pular e o Marco (fase 04).

## Para conferir

- **Servidor:** `npm run typecheck`, `npm run lint` e `npm test` passam. Rodar o `record-tutorial.ts` duas vezes dá os mesmos 3 arquivos (`git diff` vazio na segunda).
- **Cliente, sem janela:** o `RecordedBattleSource` de cada inicial devolve o `start` e todas as respostas na ordem pelos `body` gravados até o `finished()`, e um `body` errado dá erro. A última resposta tem a fase `ended` e a captura.
- **No jogo:** pelo F5, a luta do tutorial com cada um dos 3 iniciais, jogada até a "CAPTURA!", e, antes e depois, o XP, as moedas, a Mochila, a energia e o Bestiário iguais.

## Como ficou

- **Rodar:** da pasta `server/`, `npx tsx scripts/record-tutorial.ts`. Ele lê só o catálogo do banco do `.env` e grava os 3 arquivos; rodar de novo com o mesmo catálogo dá os mesmos bytes. A ordem das vezes está no `plan()` do script, uma vez por linha, com o passo do README de cada uma.
- **O `toResponse`** mudou para o `board-battle.mapper.ts` (com o `NOT_FINISHED`), com o mesmo nome e o mesmo corpo.
- **A fila:** a Velocidade é posta pelos Genes e pelo Temperamento no script: os Budflit 13, 12 e 11 (e +1 estágio do Traço Vento a Favor na entrada), o inicial 10, o Hopling 9 e o Glimshell 8. Toda rodada é Budflit, Budflit, Budflit, inicial, Hopling, Glimshell. As posições do tabuleiro (e o `team_index`) são 0 o inicial, 1 o Glimshell e 2 o Hopling.
- **As Técnicas:** o inicial tem a de dano na vaga 1 e a de espera na vaga 2 (Ruvo: Arranhão e Rugido Feroz; Nilu: Beliscão e Couraça; Seedlet: Espinho Venenoso e Olhar Manhoso); o Glimshell, Lampejo (Luz) e Beliscão; o Hopling, Patada e Erva da Bolsa.

| Rodada | Vez | Passo | Jogada (o `body`) |
| --- | --- | --- | --- |
| 1 | os 3 Budflit | (no `start`) | andam 1 hexágono, sem alcance |
| 1 | inicial | 1, 2 e 3 | anda para (-1,4) e usa a vaga 1 no Budflit da esquerda (-1,3) |
| 1 | Hopling | auto | anda para (3,4) e usa a Patada (vaga 1) no Budflit da direita (3,3) |
| 1 | Glimshell | 4 | Lampejo (vaga 1) no Budflit da direita (3,3): Muito eficaz, e ele desmaia |
| 2 | os 2 Budflit | 5 | atacam o inicial e o Glimshell |
| 2 | inicial | auto | vaga 2 (Ruvo e Seedlet no Budflit da esquerda; a Couraça do Nilu sem alvo) |
| 2 | Hopling | auto | Erva da Bolsa (vaga 2) no Glimshell (1,5) |
| 2 | Glimshell | auto | anda para (0,5) e usa o Lampejo no Budflit do meio (1,4), que fica com 3 de 18 |
| 3 | os 2 Budflit | auto | atacam de novo |
| 3 | inicial | 6 e 7 | a vaga 2 ainda espera; Tônico Leve no próprio inicial (`team_index` 0) |
| 3 | Hopling | 8 | passa a vez |
| 3 | Glimshell | auto, e o passo 9 depois | anda para (-1,5) e usa o Lampejo no Budflit da esquerda (-1,3), que desmaia |
| 4 | o último Budflit | auto | anda para (2,4) e ataca o Hopling |
| 4 | inicial | 10 | lança a Amora Silvestre no Budflit (2,4) |
| 4 | Hopling | 11 | lança a Semente no Budflit (2,4): capturado, e a luta termina |

- **O que divergiu, e por quê:**
  - Nenhum inicial aprende até o nível 5 uma Técnica de dano com espera. A "Técnica forte em espera" do passo 6 é a vaga 2 do inicial, de suporte, usada sozinha na rodada 2: o Rugido Feroz volta em 1 rodada, a Couraça e o Olhar Manhoso em 2. A Erva da Bolsa do Hopling também está esperando no passo 8.
  - O motor chama de vitória (`result: "victory"`) a luta em que um desmaiou e o último foi capturado. A tela do tutorial mostra a faixa "CAPTURA!" pela captura bem-sucedida do evento `capture_attempted`.
  - O HP do último Budflit não precisou ser posto à mão: ele chega a 3 de 18 pelo Lampejo da rodada 2. A IA do bando também não precisou ser trocada: com a sorte fixa, ela faz sempre a mesma jogada.
  - O `turn_shown` é emitido também quando a `VictoryResult` abre, para o diretor saber que a última vez acabou. Ele sai adiado (`call_deferred`), depois de a tela já esperar o toque seguinte (ou o Continuar da vitória).
  - O `RecordedBattleSource` responde um quadro depois, como a rede: uma vez sem animação (o Passar) tocaria inteira dentro do `tutorial_send`, e o `turn_shown` sairia antes de o diretor começar a esperá-lo. O `start` e o `act` são, por isso, chamados com `await`.
  - O botão do F5 abre a luta pelo próprio painel (`BattleIntro.cover` e `Router.push`), sem mudar a tela do Hub. Na fase 04, ele passou a tocar o tutorial inteiro a partir do bando.
- **O "Catálogo: elemento 0 não existe" no começo da luta** (corrigido na fase 04): a gravação vem sem tempo (`weather: null`, a luta não sai de Explorar), e o `WeatherBadge.set_weather` procurava o Elemento 0 no catálogo antes de ver que não havia tempo. O erro aparecia em toda luta sem tempo (a de teste do F5 também), não só no tutorial. A correção ficou no `WeatherBadge`: ele só procura o Elemento quando há tempo com bônus. A gravação não mudou.
