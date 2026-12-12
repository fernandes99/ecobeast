# 02. O Brotando vira Revigorado

- **Status:** concluída em 2026-12-12; falta o dono conferir no jogo
- **Depende de:** [01-status-text](01-status-text.md), [field-effects](../field-effects/) (o estado 11)

## Contexto

Em 2026-12-12, o dono pediu um nome mais genérico para o estado Brotando, "para ser usado em outras skills além do brotar e pele de néctar". O nome também destoava dos outros estados, todos no particípio ou adjetivo (Queimado, Encharcado, Atordoado), e não no gerúndio. O dono escolheu **Revigorado**, e que o id interno mudasse junto (`sprouting` → `invigorated`), para o código acompanhar as Técnicas novas.

A regra não muda: recupera 1/16 do HP máximo no fim de cada vez, por 5 vezes.

## Requisitos

- **RF-01:** A migração `20270418000000_invigorated_status` muda a linha 11 de `status_conditions` para `slug = 'invigorated'` e `name = 'Revigorado'` e troca "Brotando" por "Revigorado" nas descrições das Técnicas (a Pele de Néctar, id 123: "… e deixa quem usou Revigorado."). A descrição do estado fica a mesma.
- **RF-02:** No servidor, o `Combatant.sproutingTurns` vira `invigoratedTurns`, o campo da vista `sprouting` vira `invigorated`, o `status` do evento `status_heal` passa a ser `"invigorated"`, e `applySproutHeal` vira `applyInvigoratedHeal`. Uma luta salva antes desta fase, ainda com `sproutingTurns`, conta 0 vezes, como toda luta antiga sem o campo: o Ecobeast perde o resto da cura daquela luta.
- **RF-03:** No jogo, a chave `sprouting` vira `invigorated` no `BattleCreature`, no `BattleStatuses`, na `UiPalette.STATUS_COLORS`, no `StatusIcons` e no `CreatureAura` (o efeito passa a ser `assets/effects/status/invigorated.png`, a mesma arte). O ícone (o broto) e o efeito no corpo (os pontinhos verdes) ficam como estão.
- **RF-04:** As falas do histórico passam a usar o nome do catálogo, como os outros estados: "<Ecobeast> ficou revigorado." ao aplicar e "<Ecobeast> recuperou <N> de HP: revigorado." na cura do fim da vez, no formato do dano de status ("perdeu <N> de HP: queimado.").
- **RF-05:** Os três tutoriais gravados (`client/tutorial/battle_*.json`), o `record-tutorial.ts` e o `exportar_efeitos.py` usam a chave nova.
- **RF-06:** As specs que descrevem o estado (o GDD, a `board-battle/architecture.md`, as `field-effects`, `held-items`, `nectoad-line`, `hopling-line`, `berries`, `creature-roles` e a [01](01-status-text.md)) passam a dizer Revigorado. Os parágrafos antigos do `history.md`, os planos em `docs/` e as migrações já aplicadas ficam como foram escritos.

## Critérios de aceite

- [x] Nenhum `sprouting` nem "Brotando" sobra em `server/src`, `server/scripts` e `client/` (o verbo "brotando" das Técnicas de espinhos e raízes fica).
- [x] Os testes do servidor passam, com o teste do estado curando por 5 vezes com o nome novo.
- [x] O jogo carrega a tela da luta sem erro, com o `invigorated.png` importado.
- [ ] O dono confere no jogo a Pele de Néctar ou o Brotar: o ícone, o efeito, "ficou revigorado" e a cura no histórico.
