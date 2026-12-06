# 05. A Liga no Hub

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [04-league](04-league.md)

## Requisitos

- **RF-01:** `GET /v1/me/badges` traz `league`, nula sem Liga. Ela tem o nome, `badges`, `required_badges`, `locked`, `ready`, os membros, a tentativa, a avaliação contra o Campeão, `champion` e `wins`.
- **RF-02:** o menu do Explorar da Home ganha a terceira opção, **Liga**, que abre a tela `league` com:
  - "Faltam N insígnias" ou "Liga aberta";
  - os 4 Guardiões e o Campeão, com ▶ no da vez e ✓ nos vencidos;
  - a avaliação;
  - o título de Campeão;
  - Mochila, Desistir (com tentativa) e Desafiar (desligado com a Liga trancada).
  
  Sem a Liga montada, ela diz "A Liga ainda não foi montada.".

## Critérios de aceite

- [x] Uma cena sem janela confere que a tela compila e que o modelo lê a Liga.
- [ ] O dono confere a tela.

## Notas da implementação

- A Liga entrou como opção do menu do Explorar, e não como mais um botão na Home, para não apertar a Home; o desenho deixava o lugar para quem constrói.
