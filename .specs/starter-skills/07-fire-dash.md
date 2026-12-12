# 07. A Arrancada Flamejante

- **Status:** concluída (falta o dono conferir no jogo e mandar a imagem do ícone)
- **Depende de:** [05-fire-water-fields](05-fire-water-fields.md), as marcas no chão da [board-battle](../board-battle/) ([35](../board-battle/35-ground-mark-effects.md) e [54](../board-battle/54-ground-mark-vfx.md)) e os efeitos do PVFX Foundry ([55](../board-battle/55-skill-vfx.md))

## Contexto

Em 2026-12-12, o dono pediu uma Técnica de Fogo parecida com um "Fire dash", com o efeito `fire/fire-dash` do PVFX Foundry e um som. Na ideia dele, o Ecobeast avança até 2 hexágonos para a frente e deixa um rastro de hexágonos em chamas para trás. Os Ecobeasts por onde ele passa tomam dano.

Hoje nenhuma Técnica move quem a usa. O Teleporte ([veilmoth-line/03](../veilmoth-line/03-teleport.md)) move o alvo e criou o efeito `teleport`. Esta fase cria o efeito `dash` (Avançar), também ligado a uma Técnica pelo `skill_effects`. Assim o F1 pode montar outras Técnicas de avanço depois.

O nome, os números e quem aprende foram escolhas de Claude e estão _a revisar_. O dono só pediu "algo parecido com Fire dash, em português".

## Requisitos

**O catálogo**

- **RF-01:** O tipo de efeito 13 de `effect_types`, `dash` ("Avançar").
- **RF-02:** A Técnica 150, `arrancada_flamejante` ("Arrancada Flamejante"), de Fogo (1). Os números:
  - Física, poder 55, precisão 100, PP 15, cooldown 2, prioridade 0, um golpe e com contato.
  - Alvo Inimigo, área Linha reta, alcance 2, atravessa (`pierces`).
  - Marca Chão em chamas (1) por 4 vezes.
  - O efeito 679 de `skill_effects`: Avançar (13), em si mesmo (2), com 100%.

  Descrição: "Dispara em linha reta até um hexágono livre a até 2 de distância e acerta quem estiver no caminho. Deixa o chão em chamas por onde passou."

- **RF-03:** O Ruvo, o Ruvak e o Ruvaroth aprendem a Arrancada no nível 26 (método 1), entre o Cometa de Brasa (22) e a Chama Espiral (31 e 34). A linha do Snelt não aprende, porque é de lesmas.

**A regra no servidor**

- **RF-04:** Numa Técnica com o efeito Avançar, o `target` da ação é o hexágono de chegada. Ele precisa:
  - estar em linha reta a partir de onde o autor está depois de andar nesta vez, a 1 ou 2 hexágonos (o alcance da Técnica);
  - estar no tabuleiro, como todos os hexágonos do caminho;
  - estar sem ninguém de pé. Pode ter uma marca no chão.

  Senão, as recusas são as de hoje: "A linha só anda em linha reta.", "Esse hexágono está fora do alcance." e a nova "Esse hexágono não está livre.". Sem `target`, a recusa é "Escolha o alvo.", mesmo com um inimigo só.
- **RF-05:** O caminho é o hexágono entre a saída e a chegada (com alcance 2). Ele pode ter um Ecobeast de qualquer lado, que é atravessado.
- **RF-06:** Quem está Atordoado ou Preso não avança. As recusas são "Atordoado: não dá para avançar nesta vez." e "Preso: não dá para avançar nesta vez.".
- **RF-07:** A ordem do que acontece:
  1. o `skill_used`, que gasta o PP e começa o countdown, com `cells` = o caminho e a chegada;
  2. o evento novo `dashed`, com `side`, `position`, `from`, `to` e `path` (o caminho e a chegada), e o autor passa para a chegada;
  3. o golpe em cada inimigo de pé no caminho, pelas regras de hoje: precisão, dano, Protegido, contato e o resto. Os aliados atravessados não tomam dano;
  4. a marca Chão em chamas no hexágono de saída e no caminho, sem a chegada. Ela fica embaixo do inimigo atravessado, mas não embaixo do aliado.

  No fim da vez, as marcas agem como hoje: quem ficou no caminho, em cima do fogo, se queima.
- **RF-08:** A IA usa a Arrancada quando ela acerta algum Ecobeast do jogador. Ela escolhe a chegada que acerta mais deles, depois a que acerta o alvo dela, e no empate a primeira na ordem das direções. Atordoada ou Presa, ela não a usa.

**O F1**

- **RF-09:** O editor de Técnicas (`skill-draft.ts`) e o `CatalogValidator` aceitam o efeito Avançar só numa Técnica com o alvo Inimigo e a área Linha reta. O efeito não usa nenhuma coluna, menos o alvo, que é opcional. O Testar técnica funciona com a Arrancada.

**A tela da luta**

- **RF-10:** Escolher a Arrancada acende os hexágonos livres em linha reta, a 1 ou 2 de quem usa, com o caminho no tabuleiro. Tocar num deles manda a ação. Tocar fora cancela, como nas outras Técnicas.
- **RF-11:** No `skill_used`, o Ecobeast não faz o avanço curto de golpe. No `dashed`:
  - o som da Técnica toca;
  - o efeito `fire/fire-dash` do pacote corre pelo caminho, da saída até a chegada. A base das chamas segue a reta, e as chamas ficam em pé;
  - o Ecobeast desliza da saída até a chegada junto com a cabeça do fogo, olhando para onde vai.

  Depois vêm os golpes, com o piscar e o número de hoje, sem outro efeito no alvo. Em seguida o Chão em chamas aparece no rastro.
- **RF-12:** O narrador não diz nada a mais no `dashed`: a frase "{Nome} usou Arrancada Flamejante." já conta o avanço.
- **RF-13:** O som `arrancada_flamejante.wav`, feito pelo `art-source/sounds/element_skills.py`: um sopro de fogo que acelera e passa, com estalos de brasa no fim.

## Fora do escopo

- O ícone da Técnica. Claude manda o prompt, o dono gera a imagem e Claude corta, como nos lotes da [board-battle/51](../board-battle/51-generic-skill-icons.md).
- Outra espécie aprendendo a Arrancada.
- O Rastro Tóxico (`toxic_trail`) no avanço: o fogo da Arrancada já cobre o mesmo rastro.

## Desenho técnico

**Servidor**

- A migração `20270419000000_fire_dash`, com SQL à mão e `migrate deploy`: o efeito, a Técnica, o efeito dela e os learnsets.
- `server/src/domain/board/areas.ts`: `DASH_EFFECT`, `isDash` e o `dashArea`. Ele devolve `cells` (o caminho e a chegada), `foes` (os inimigos de pé no caminho), `trail` (a saída e o caminho) e `destination`. O próprio autor conta como livre, porque na conferência ele ainda está onde andou.
- `server/src/domain/board/board-engine.ts`:
  - o `actionRefusal` recusa o Atordoado e o Preso (RF-06);
  - o `defaultAim` não mira sozinho;
  - o `useSkill` move o autor e manda o `dashed` antes dos golpes, e põe as marcas no `trail`.
- `server/src/domain/battle/types.ts`: o evento `dashed`.
- `server/src/domain/board/board-ai.ts`: a escolha do RF-08, no `attackFrom`.
- `server/src/domain/skills/skill-draft.ts`: o `dash` no `EFFECT_PARAMS` e a regra do RF-09.
- `.specs/board-battle/architecture.md`: o `dashed` na tabela de eventos.
- `server/test/support/board-play.ts`: o golpe dos e2e pula a Técnica de avanço e a que ainda espera.

**Jogo**

- `client/domain/rules/board_geometry.gd`: o `dash_targets`.
- `client/domain/models/skill.gd`: o `is_dash`.
- `client/screens/board_battle/board_battle_screen.gd`: os alvos (RF-10), o `skill_used` sem avanço curto e o `dashed` (RF-11).
- `client/screens/board_battle/board_view.gd`: o `dash`, que desliza o Ecobeast e desenha o efeito com a base na reta do caminho.
- `client/screens/board_battle/skill_fx.gd`: a entrada `arrancada_flamejante_dash`. O arquivo tem esse nome, e não o da Técnica, para o golpe no alvo não tocar o efeito de novo.
- `art-source/pvfx/exportar_efeitos.py`: a tira `arrancada_flamejante_dash`.
- `client/core/data/catalog_schema.gd` (`EFFECT_PARAMS`) e `client/core/data/catalog_validator.gd`: o RF-09.
- `art-source/sounds/element_skills.py`: o som do RF-13.

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica com a Arrancada.

## Critérios de aceite

- [x] Testes de unidade do motor (`server/src/domain/board/dash.spec.ts`):
  - avança 1 e 2 hexágonos, e o autor fica na chegada;
  - acerta o inimigo do caminho e não o aliado;
  - põe o Chão em chamas na saída e no caminho, e não na chegada nem embaixo do aliado;
  - recusa a chegada ocupada, fora da reta, fora do alcance, a ação sem alvo e quem está Atordoado ou Preso;
  - aceita como caminho o hexágono de onde o autor saiu ao andar.
- [x] Teste da IA: ela avança por cima de um Ecobeast do jogador, e Presa não avança.
- [x] Testes do `skill-draft` para a regra do RF-09.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro.
- [ ] No Testar técnica, a Arrancada atravessa o inimigo, com o fogo correndo, o som, o golpe e o rastro em chamas.

## Tarefas

- [x] Conferir os maiores ids no banco e escrever a migração.
- [x] O `dashArea`, o `dashed` e as recusas no motor, com os testes.
- [x] A IA, com o teste.
- [x] O `skill-draft` e o `CatalogValidator`.
- [x] A tela: os alvos, o deslizar e o efeito.
- [x] O som.
- [x] A verificação.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-12:

- O lint, o typecheck e os 1682 testes de unidade do servidor passaram, com os 10 novos do `dash.spec.ts` e os 2 do `skill-draft`.
- Nos e2e, passaram 934 de 938. A Arrancada derrubou a luta com o lado emprestado (`debug-panels/02`). Com ela no nível 26, o Ruvo de nível 100 ficou com outras 4 Técnicas, e a da vaga 1 tem espera. O ajudante `test/support/board-play.ts` agora usa a primeira Técnica pronta que não seja de avanço, e o arquivo `board-battle.e2e-spec.ts` passou inteiro (34), assim como os 11 arquivos que usam o mesmo ajudante (81). Sobraram 2 falhas que não são desta fase: o `seed.e2e-spec.ts` (os learnsets do Nilu, mudados na [fase 2](02-nilu-water-skills.md)) e a peça 238 do mapa sorteado no `islands.e2e-spec.ts`, da `more-zones`.
- A migração foi aplicada no banco, e o `GET /v1/catalog` devolve a Técnica 150, o efeito 679 e o tipo 13.
- O jogo sem janela abriu sem aviso novo, com o `CatalogValidator` aceitando a Arrancada.
- Numa cena temporária com o código do jogo, já apagada, o Ruvo avançou 2 hexágonos na diagonal e o Ruvak 2 na reta, com o fogo correndo da saída até a chegada e o Ecobeast deslizando junto. Na reta, o fogo fica largo. Na diagonal, ele vira um risco mais fino, porque as chamas continuam em pé.
- O som tem pico 0,7 e RMS 0,14, como os outros: o baque de acender, o sopro que passa em 0,2 s e os estalos do rastro até 0,9 s.
- Não foi visto numa luta de verdade: a escolha dos alvos, os golpes no caminho e o Chão em chamas depois. Fica para o dono, no último critério de aceite.
