# 03. O Curandeiro completo

- **Status:** concluída em 2026-12-16 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis e a ordem das regras novas), o alvo "Meu time" da [skill-editor](../skill-editor/), as Técnicas da [hopling-line/02](../hopling-line/02-support-skills.md) e o Sopro de Volta da [new-items/01](../new-items/01-battle-consumables.md)

## Contexto

O Suporte Curandeiro já cura o HP de um aliado (a Erva da Bolsa) e cura aos poucos (o Revigorado e a marca Jardim). O [README](README.md#2-suporte) marca como 🆕 as duas coisas que faltam para ele ser completo: **reviver** um aliado caído e **limpar os estados ruins** de um aliado. Esta fase cria as duas no motor da luta, como efeitos novos ligados a uma Técnica pelo `skill_effects`, do mesmo jeito que o Teleporte ([veilmoth-line/03](../veilmoth-line/03-teleport.md)) e o Avançar ([starter-skills/07](../starter-skills/07-fire-dash.md)) fizeram. Assim o F1 pode montar outras Técnicas com eles depois.

O que existe hoje e importa aqui:

- **Quem cai sai do tabuleiro.** O `leaveFallen` (`board-engine.ts`) tira do tabuleiro quem ficou com 0 de HP e esvazia a vaga dele (`activeIndices[posição] = null`). Se o lado tem reserva, o jogador escolhe quem entra (`choose_next`). Se não tem, a vaga fica vazia até o fim da luta.
- **O Sopro de Volta já revive na luta**, mas como reserva, fora do tabuleiro: o revivido só entra pela troca. A Mochila da luta escolhe o caído pela equipe (`team_index`), numa lista que mostra só os caídos (`battle_items_panel.gd`).
- **O XP do inimigo sai na queda**, no `faintIfDown` (`battle/status.ts`). Um inimigo revivido que cai de novo daria o XP outra vez.
- **Os estados ruins** são o principal (`statusSlug`: Queimado, Envenenado, Paralisado, Adormecido e Congelado) e os passageiros (`confusionTurns`, `isFeared`, `trappedTurns`, `soakedTurns` e `isDazed`: Confuso, Amedrontado, Preso, Encharcado e Atordoado). O Revigorado (`invigoratedTurns`) é bom.

A Pouchmend (32) é a única Curandeira como papel principal. Ela é a canguru médica rabugenta da [hopling-line](../hopling-line/), e as duas Técnicas novas seguem o jeito dela.

## Decisões

Do dono, em 2026-12-16:

| Decisão | Motivo |
| --- | --- |
| O revivido **entra no tabuleiro se houver vaga** e, se não houver, volta como reserva | Funciona em todos os formatos: no 1×1 nunca há vaga, e o reviver ainda serve pela troca; no 2×2 e no 3×3 sem reserva, ele aparece na hora |
| O Limpar estados tira **só os estados ruins**, não os atributos baixados | O Enfraquecedor é um subpapel inteiro do Controlador e ainda não tem linha como papel principal; a Técnica não deve anular dois subpapéis de uma vez |
| A fase traz **o motor e 2 Técnicas novas para a Pouchmend** | Para dar para testar no F1 e jogando, e o Curandeiro existir de verdade |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| Os nomes Primeiros Socorros e Chá de Ervas, as descrições e os números das Técnicas | O jeito rabugento da Pouchmend; os números são um primeiro chute, editáveis no painel |
| O jogador escolhe o caído numa lista, como no Sopro de Volta | Quem caiu não está no tabuleiro para ser tocado; a lista já existe |
| O revivido entra no hexágono livre mais perto do Curandeiro e só age a partir da rodada seguinte | Fica perto de quem o salvou, e a fila da rodada já está montada (`roundQueue`), sem uma vez extra |
| O inimigo dá XP só na primeira queda; a queda continua contando para o Vínculo | Reviver e derrubar de novo não pode virar fonte de XP |
| Os inimigos também revivem e limpam, e a IA usa as duas | A regra vale para todos os lados, como as outras Técnicas |
| Sem limite de "uma vez por luta": o limite é o PP e o countdown | Igual às outras Técnicas; o PP 5 e o countdown 5 já seguram o Reviver |
| O PP do Primeiros Socorros é 5, e não 3 | Na implementação, o banco recusou o 3: o `max_pp` vai de 5 a 40 (CHECK da migração `init`). O 5 é o menor possível |
| O Sopro de Volta continua como está, só como reserva | Mudar o item fica para outra conversa; esta fase é das Técnicas |

## Requisitos

**O catálogo**

- **RF-01:** Os tipos de efeito novos em `effect_types`: 14, `revive` ("Reviver"), e 15, `cleanse` ("Limpar estados").
- **RF-02:** Duas Técnicas de Instinto (13), de Suporte (3), com poder 0, precisão 0, prioridade 0, crítico 0, um golpe, área Um alvo (1), sem contato, sem atravessar e sem marca:

  | id | slug | name | Alvo | Alcance | PP | Cooldown | Efeito |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | 151 | `primeiros_socorros` | Primeiros Socorros | Meu time (4) | 1 | 5 | 5 | Revive um aliado caído com 25% do HP máximo |
  | 152 | `cha_de_ervas` | Chá de Ervas | Meu time (4) | 2 | 10 | 3 | Tira os estados ruins de um aliado |

  O alcance do Primeiros Socorros não é usado (o caído não está no tabuleiro), e fica 1, o mínimo do banco (CHECK 1–6).

  Descrições:
  - **Primeiros Socorros:** "Remexe a bolsa, bufando, e põe de pé um aliado caído. Ele volta com um quarto do HP, perto dela se houver lugar no campo."
  - **Chá de Ervas:** "Faz um aliado a até 2 hexágonos engolir um chá amargo. Tira os estados ruins dele."

- **RF-03:** Os efeitos em `skill_effects`, com 100% de chance e sem alvo próprio (`skill_target_id` nulo):
  - 680: Reviver (14) do Primeiros Socorros, com `percent` 25;
  - 681: Limpar estados (15) do Chá de Ervas.
- **RF-04:** Os learnsets novos (método 1, por nível):

  | Nível | Hopling (31) | Pouchmend (32) |
  | --- | --- | --- |
  | 12 | Chá de Ervas | Chá de Ervas |
  | 32 | — | Primeiros Socorros |

  O 12 fica entre o 9 e o 13 de hoje nas duas, e o 32 depois da Evolução (28) e antes do Brotar (34).

**O Reviver no servidor**

- **RF-05:** Numa Técnica com o efeito Reviver, a ação de Técnica leva o `team_index` do caído, e não o `target`. Ele precisa ser da equipe de quem usa, estar com 0 de HP e não ter sido capturado. Senão, as recusas são:
  - ninguém caído na equipe (vem antes das outras): "Ninguém caiu.";
  - sem `team_index`: "Escolha quem volta.";
  - fora da equipe: "Esse Ecobeast não está na sua equipe.";
  - de pé: "Ele ainda está de pé." (o `STILL_STANDING` de hoje).

  O Atordoado, o Preso e o Amedrontado não mudam nada aqui, como nas outras Técnicas de Suporte.
- **RF-06:** A ordem do que acontece:
  1. o `skill_used`, que gasta o PP e começa o countdown, com `cells` vazio;
  2. o caído volta com `percent` do HP máximo, no mínimo 1, sem estado e sem os passageiros (o `faintIfDown` já os tirou). O `fainted` continua verdadeiro, para o Vínculo;
  3. se o lado tem uma vaga vazia (uma posição com `activeIndices` nulo) e um hexágono livre no tabuleiro, ele entra na primeira vaga, no hexágono livre mais perto de quem usou (a menor distância de hexágonos; no empate, o primeiro na ordem das casas do tabuleiro, `state.board.cells`). A entrada é a de sempre (`enterBoard`): os atributos voltam ao normal e o Traço de entrada vale, com o `creature_entered`;
  4. sem vaga ou sem hexágono livre, ele fica na reserva e entra pela troca ou quando alguém cair, como o revivido do Sopro de Volta.

  O revivido que entra não está na fila desta rodada: ele age a partir da próxima, quando o `roundQueue` monta a fila de novo.
- **RF-07:** O evento novo `revived`, depois do `skill_used`, com `side`, `position` (de quem usou), `team_index` e `species_id` (do revivido, para o narrador dizer o nome do inimigo), `hp`, `max_hp` e `entered` (verdadeiro se ele entrou no tabuleiro). Quando entra, o `creature_entered` vem logo depois.
- **RF-08:** O XP de um inimigo sai só na primeira vez que ele cai na luta. O `faintIfDown` olha o `fainted` de antes de marcar: se ele já tinha caído, não chama o `awardXp`.
- **RF-09:** Quando só a IA chega com um `team_index` que deixou de valer (o tabuleiro mudou), ela espera (`waited`), como hoje no `useSkill`.

**O Limpar estados no servidor**

- **RF-10:** O efeito Limpar estados, no alvo da Técnica (o aliado escolhido, ou o próprio autor, que também é do time), tira o estado principal (`statusSlug` nulo e `sleepTurns` 0) e os passageiros ruins (`confusionTurns` 0, `isFeared` falso, `trappedTurns` 0, `soakedTurns` 0 e `isDazed` falso). Não mexe no Revigorado, no Protegido, nos atributos (`stages`) nem nas marcas no chão.
- **RF-11:** O evento novo `status_cleansed`, com `side`, `position` (do alvo) e `statuses` (os slugs tirados, na ordem do catálogo `status_conditions`). Sem nenhum estado ruim no alvo, a vez não se perde e sai o `effect_failed` de hoje.

**A IA**

- **RF-12:** A IA (`board-ai.ts`) usa o Primeiros Socorros quando tem alguém caído na equipe, escolhendo o de maior nível e, no empate, o de maior HP máximo. O peso é maior que o de qualquer cura, porque um Ecobeast a mais vale mais que HP.
- **RF-13:** A IA usa o Chá de Ervas num aliado ao alcance com algum estado ruim, escolhendo o que tem o estado principal, depois o que tem mais passageiros ruins e, no empate, o de menos HP. Sem ninguém com estado ruim, ela não usa.

**O F1**

- **RF-14:** O editor de Técnicas (`skill-draft.ts`, `EFFECT_PARAMS`) e o `CatalogValidator` aceitam:
  - o `revive` com o `percent` obrigatório e nenhuma outra coluna, só numa Técnica com o alvo Meu time, sem outro efeito nem marca. O alvo Meu time já obriga o poder 0 e a área Um alvo. A recusa: "O efeito Reviver só vai sozinho numa Técnica com o alvo Meu time, sem marca no chão.";
  - o `cleanse` sem nenhuma coluna, só numa Técnica com o alvo Meu time ou Si mesmo. A recusa: "O efeito Limpar estados só vai numa Técnica com o alvo Meu time ou Si mesmo.".
- **RF-15:** O Testar técnica funciona com as duas. No 1×1, o Primeiros Socorros é recusado com "Ninguém caiu." até um Ecobeast da equipe cair, o que no 1×1 de teste não acontece; ele se testa no 2×2 ou no 3×3, com o oponente atacando.

**A tela da luta**

- **RF-16:** Tocar no Primeiros Socorros abre a lista dos caídos da equipe, a mesma do Sopro de Volta (`NextCreatureRow`), com o título "Primeiros Socorros: quem volta?". Tocar num manda a ação com o `team_index`. O voltar fecha a lista sem gastar a vez. Sem ninguém caído, a lista não abre e a tela mostra "Ninguém caiu." pelo `_show_message`, como as recusas de hoje, sem mandar a ação.
- **RF-17:** O Chá de Ervas é mirado como a Erva da Bolsa: acende os aliados ao alcance, e tocar num manda a ação.
- **RF-18:** No `revived`, o cartão e a troca passam a mostrar o HP novo do revivido. Se ele entrou, a entrada é a de sempre, pelo `creature_entered`. No `status_cleansed`, os ícones dos estados tirados somem de cima do Ecobeast e do cartão, como na cura de estado do item (`_cure_team` e o `_statuses` da tela).
- **RF-19:** O narrador (`battle_narrator.gd`):
  - `revived` com `entered`: "{caído} voltou com {hp} de HP!";
  - `revived` sem `entered`: "{caído} voltou com {hp} de HP e está na reserva.";
  - `status_cleansed`: "{alvo} não está mais {estados}.", com os nomes dos estados em minúsculas, juntos por vírgula e "nem" antes do último ("não está mais envenenado nem confuso"). O Preso, o Encharcado e o Atordoado usam o nome do catálogo em minúsculas, como os outros.

  A frase "{Nome} usou {Técnica}." do `skill_used` vem antes, como hoje.

## Fora do escopo

- O ícone, o efeito visual e o som das duas Técnicas. Claude manda o prompt do ícone, o dono gera a imagem e Claude corta, como na [board-battle/51](../board-battle/51-generic-skill-icons.md).
- O Sopro de Volta entrando no tabuleiro: ele continua só como reserva.
- Limpar os atributos baixados (decisão do dono) e limpar em área: o alvo Meu time é de um só.
- Reviver fora da luta: fora dela, quem revive é o Refúgio e o Sopro de Volta.
- Outra espécie aprendendo as duas Técnicas. O Arbornix, que tem o Curandeiro de secundário, fica para a `skill-expansion`.

## Desenho técnico

**Servidor**

- A migração `20270424000000_healer_complete`, com SQL à mão e `migrate deploy`, porque o `migrate dev` trava, depois de conferir os maiores ids no banco: os tipos 14 e 15, as Técnicas 151 e 152, os efeitos 680 e 681 e os learnsets, com o `setval` das sequências.
- `server/src/domain/board/types.ts`: o `team_index` opcional na ação `skill`.
- `server/src/domain/board/areas.ts`: `REVIVE_EFFECT`, `isRevive` e `CLEANSE_EFFECT`, como o `isTeleport` e o `isDash`.
- `server/src/domain/board/board-engine.ts`:
  - o `actionRefusal` recusa pelo RF-05 numa Técnica de Reviver, sem passar pelo `areaRefusal`;
  - o `defaultAim` não mira sozinho numa Técnica de Reviver;
  - o `useSkill` revive pelo RF-06, com o `freeCellNear` (o hexágono livre mais perto) e o `enterBoard` de hoje.
- `server/src/domain/battle/effects.ts`: o `cleanse` no `applyEffect`, com o `status_cleansed` (RF-10 e RF-11). O `revive` não passa por aqui: o `useSkill` o resolve antes, como o Teleporte.
- `server/src/domain/battle/status.ts`: o `faintIfDown` com o XP só na primeira queda (RF-08).
- `server/src/domain/battle/types.ts`: os eventos `revived` e `status_cleansed`.
- `server/src/domain/board/board-ai.ts`: as escolhas do RF-12 e do RF-13. A IA manda o `team_index` na ação.
- `server/src/domain/skills/skill-draft.ts`: os dois tipos no `EFFECT_PARAMS` e o `reviveError` e o `cleanseError` do RF-14.
- `.specs/board-battle/architecture.md`: o `revived` e o `status_cleansed` na tabela de eventos, e o `team_index` da ação de Técnica.
- `server/test/support/board-play.ts`: o golpe dos e2e pula a Técnica de Reviver, que pede um caído.

**Jogo**

- `client/domain/models/skill.gd`: o `is_revive` e o `is_cleanse`.
- `client/core/data/catalog_schema.gd` (`EFFECT_PARAMS`) e `client/core/data/catalog_validator.gd`: o RF-14.
- `client/screens/board_battle/board_battle_screen.gd`: a lista dos caídos do RF-16 (com as linhas do `battle_items_panel.gd`, sem copiar código: a escolha dos caídos vira uma peça que os dois usam), a mira do RF-17 e os eventos do RF-18.
- `client/screens/board_battle/battle_narrator.gd`: as frases do RF-19.
- `client/SYSTEMS.md`: o Reviver e o Limpar estados em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com as duas, com o oponente atacando.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/revive.spec.ts`):
  - no 2×2 sem reserva, o revivido entra na vaga vazia, no hexágono livre mais perto de quem usou, com 25% do HP, sem estado e com os atributos normais;
  - no 1×1, o revivido fica na reserva, e a troca o põe no tabuleiro;
  - com vaga mas sem hexágono livre, ele fica na reserva;
  - o revivido que entra não age na mesma rodada e age na próxima;
  - recusa a ação sem `team_index`, com um Ecobeast de pé, fora da equipe ou com ninguém caído;
  - o inimigo revivido que cai de novo não dá XP outra vez, e o `fainted` continua verdadeiro.
- [x] Testes do efeito Limpar estados (`server/src/domain/battle/effects.spec.ts` e, no tabuleiro, `revive.spec.ts`): tira o estado principal e os passageiros ruins, deixa o Revigorado, o Protegido e os atributos, e sem estado ruim sai o `effect_failed`.
- [x] Testes da IA (`board-ai.spec.ts`): ela revive o caído de maior nível, limpa o aliado envenenado antes do confuso e não usa o Chá de Ervas sem estado ruim.
- [x] Testes do `skill-draft` para o RF-14.
- [x] Os testes de unidade e e2e do servidor passam, menos as falhas que não são desta fase (veja o resultado), e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as duas Técnicas.
- [ ] No Testar técnica de 2×2, o Primeiros Socorros levanta o aliado que caiu, que entra perto da Pouchmend, e o Chá de Ervas tira o veneno de um aliado, com as frases do narrador.
- [ ] O dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids no banco e escrever a migração.
- [x] O Reviver no motor (recusas, entrada na vaga, reserva e XP), com os testes.
- [x] O Limpar estados, com os testes.
- [x] A IA, com os testes.
- [x] O `skill-draft` e o `CatalogValidator`.
- [x] A tela: a lista dos caídos, a mira do Chá, os eventos e o narrador.
- [x] A verificação.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-16:

- O lint, o typecheck e os 1708 testes de unidade do servidor passaram, com os 8 novos do `revive.spec.ts`, os 3 do Limpar estados no `effects.spec.ts`, os 3 da IA no `board-ai.spec.ts` e os 3 do `skill-draft.spec.ts`.
- A migração `healer_complete` foi aplicada em duas partes. Na primeira, o PP 3 do Primeiros Socorros bateu no CHECK de 5 a 40 do `max_pp`, depois de os tipos 14 e 15 já terem entrado (a migração não roda numa transação só). O PP virou 5 no arquivo, o resto foi aplicado pelo `prisma db execute` e a migração foi marcada como aplicada. O `GET /v1/catalog` devolve os tipos 14 e 15, as Técnicas 151 e 152, os efeitos 680 e 681 e os 3 learnsets.
- Nos e2e, passaram 947 de 953. Nenhuma das 6 falhas passa pelo código desta fase:
  - o `seed.e2e-spec.ts` (os learnsets do Nilu) e a peça 238 do mapa sorteado no `islands.e2e-spec.ts`, que já falhavam na [starter-skills/07](../starter-skills/07-fire-dash.md#resultado-da-verificação);
  - o `database.e2e-spec.ts` conta 131 tabelas, e não 128: as 3 novas são dos Primeiros passos da [hub-tour/03](../hub-tour/03-first-steps-server.md);
  - no `board-battle.e2e-spec.ts`, a captura com a equipe cheia estoura o limite de 5 s da transação do fim da luta (5,2 s), nas duas rodadas, com o banco remoto lento; o `battle-records.service.ts` não muda desde 2026-12-09;
  - o `items.e2e-spec.ts` (um 409) e o `arenas.e2e-spec.ts` (a chave estrangeira de `player_islands`) falharam na rodada inteira e passaram quando rodados de novo sozinhos.
- O jogo sem janela abriu sem aviso novo nos arquivos desta fase. Numa cena temporária com o código do jogo, já apagada, o catálogo baixado passou no `CatalogValidator`, a Técnica 151 é Reviver e a 152 não, o `open_revive` mostrou só os 2 caídos de uma equipe de 3 e emitiu o índice tocado, o voltar fechou o painel, o `status_cleansed` tirou os ícones e o narrador escreveu "Puffcoo não está mais envenenado nem confuso.".
- Não foi visto numa luta de verdade: a lista dos caídos na tela, a entrada do revivido no tabuleiro e a IA usando as duas. Fica para o dono, no último critério de aceite.
