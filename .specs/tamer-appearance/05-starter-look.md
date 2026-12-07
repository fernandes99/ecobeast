# 05. O visual inicial

- **Status:** concluída
- **Depende de:** [04-starter-wardrobe](04-starter-wardrobe.md)

## Contexto

O Domador novo nascia só com o rosto, de roupa íntima, e a tela Aparência abria assim na entrada. O dono quer que ele já nasça vestido.

## Escopo

- O `POST /v1/me` cria o Domador com o visual inicial abaixo, que a tela Aparência mostra na primeira vez.

| Lugar | Peça | Cor |
| --- | --- | --- |
| Rosto | Rosto 1 (1) | Castanho (2) |
| Cabelo | Espetado (4) | Castanho (2) |
| Chapéu | Boné (7) | Vermelho (16) |
| Parte de cima | Camiseta (10) | Vermelho (16) |
| Parte de baixo | Calça (13) | Preto (22) |
| Calçado | Tênis (16) | Branco (24) |

Corpo 1 e a primeira pele, como antes.

## Fora do escopo

- Quem já tem Domador continua com a aparência que tem.
- Um visual inicial por corpo: as peças servem nos dois.

## Requisitos

- **RF-01:** O Domador novo nasce com as 6 peças da tabela, nas cores da tabela.
- **RF-02:** A tela Aparência da entrada abre com esse visual, porque lê a aparência do jogador.

## Critérios de aceite

- [x] Um Domador novo vem com o corpo 1, a pele 1 e as 6 peças da tabela.
- [ ] O dono confere a tela Aparência na entrada com uma conta nova.

## Desenho técnico

- `STARTER_LOOK` em `server/src/player/player.service.ts`, com os ids estáveis do catálogo (lugar, peça e paleta).

## Verificação

- `npm run test:e2e` (o `player.e2e-spec.ts`, com o `STARTER_APPEARANCE`).
