# 02. Regra da casa, nível máximo e placa

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-badges](01-badges.md), [field-effects](../field-effects/)

## Contexto

Ver o [README](README.md) e a [arquitetura](architecture.md). Esta fase dá a cada Arena a regra da casa (as marcas no chão e o nível máximo, os dois opcionais), a avaliação da equipe contra o Mestre e a placa que aparece antes de entrar.

## Requisitos

- **RF-01:** a migration `arena_rules` cria:
  - `arenas.level_cap`, nulo ou de 1 a 100;
  - `arena_marks` (`arena_id`, `ground_effect_id`, `count` de 1 a 12);
  - `difficulty_bands`, com as 5 faixas da arquitetura.
- **RF-02:** as regras puras:
  - `arenaDifficulty`: a força dos N melhores de pé, vezes a vantagem de Elemento, sobre a força do Mestre, que dá a faixa;
  - `levelCapBlockers`: quem passa do máximo, desmaiado também;
  - `arenaMarkCells`: as marcas de preferência fora das casas de começo e dos vizinhos delas, sem repetir casa, com 99 rodadas; num tabuleiro pequeno, também nas vizinhas do começo desta luta, nunca na casa de começo.
- **RF-03:** o motor do tabuleiro aceita marcas de começo (`BoardOptions.marks`).
- **RF-04:** `progressCreature` aceita um nível máximo. Quem chega nele para ali, com o XP no começo do nível, e quem já está nele não ganha XP.
- **RF-05:** `GET /v1/me/interiors/:id/gate`.
  - Para a sala de uma Arena, devolve `kind: 'arena'`, o nome, o símbolo, a cor, o formato, `level_cap`, as marcas, `locked`, `won`, `rating` e `blockers`.
  - Para uma sala comum, devolve `kind: null`.
  - O Mestre é avaliado com os Genes 15, sem Treino nem Temperamento.
- **RF-06:** `GET /v1/me/badges` traz a `rating` de cada Arena que falta numa ilha aberta.
- **RF-07:** na sala de uma Arena com nível máximo:
  - a luta contra qualquer Domador dela dá 409 "<Ecobeast> passa do nível máximo desta Arena (<cap>)." quando há um bloqueador;
  - a luta começa com as marcas da Arena;
  - o XP para no máximo.
- **RF-08:** no jogo, tocar numa peça cuja sala é uma Arena abre a placa (`ArenaGatePanel`), com o símbolo, a regra, a avaliação na cor da faixa, os bloqueadores, Entrar e Voltar. Entrar fica desligado quando a sala está trancada ou há bloqueador. Numa sala comum, entra direto como hoje.

## Critérios de aceite

- [x] Os testes de unidade das três regras, do nível máximo do `progressCreature` e das marcas de começo do motor.
- [x] O e2e da regra da casa no `arenas.e2e-spec.ts` (depois do "Aplicar"): a placa, o 409 do nível máximo, as 3 marcas na luta e o XP parado.
- [x] Uma cena sem janela monta a placa com um bloqueador e o Entrar desligado.
- [ ] O dono confere uma Arena com regra no jogo.
