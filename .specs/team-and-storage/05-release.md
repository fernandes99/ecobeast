# 05. Soltar um Ecobeast

- **Status:** concluída (aprovada pelo dono em 2026-12-06)
- **Depende de:** [01-team-api](01-team-api.md) e [hub-start/20-ecobeasts-screen](../hub-start/20-ecobeasts-screen.md)

## Contexto

O jogador não consegue se desfazer de um Ecobeast: a equipe e o Santuário só crescem. O dono pediu a opção de soltar, só na tela de detalhes, e recusada quando o jogador tem 1 Ecobeast só.

## Escopo

- A rota que solta um Ecobeast, da equipe ou do Santuário.
- O botão Soltar na tela de detalhes, com a confirmação.

## Fora do escopo

- Soltar pela lista Ecobeasts, pelo Santuário ou pela tela Equipe.
- Soltar vários de uma vez.
- Vender um Ecobeast, ou ganhar algo ao soltar.
- Desfazer: quem foi solto não volta.

## Decisões

| Decisão | Motivo |
| --- | --- |
| Só a tela de detalhes oferece soltar | Pedido do dono |
| Com 1 Ecobeast só, não dá para soltar | Pedido do dono |
| O último da equipe não pode ser solto, mesmo com Ecobeasts no Santuário | É a regra do `store`: a equipe nunca fica sem Ecobeast. Com 1 Ecobeast só, ele é o último da equipe, então essa regra já cobre o pedido do dono |
| Um Ecobeast do time da Glória não pode ser solto | O time tem sempre 3, e a busca e a defesa contam com isso. O jogador troca o time antes |
| Soltar apaga o Ecobeast do banco, e o Bestiário continua igual | O capturado do Bestiário conta a espécie, não o Ecobeast |
| A confirmação mostra o nome e avisa que ele não volta | Soltar não se desfaz |
| Soltar sai sem recompensa | Pedido simples; vender fica fora do escopo |

## Requisitos

- **RF-01:** `POST /v1/me/team/release` com `{ "uid" }` apaga o Ecobeast do Domador, esteja ele na equipe ou no Santuário, e responde `200 { "player" }`.
- **RF-02:** Soltar o último Ecobeast da equipe é recusado com `400` "A equipe precisa de ao menos 1 Ecobeast.", sem mudar nada.
- **RF-03:** Soltar um Ecobeast do time da Glória é recusado com `400` "Esse Ecobeast está no time da Glória. Troque o time antes.", sem mudar nada.
- **RF-04:** Um uid inexistente, malformado ou de outro Domador dá `404` "Ecobeast não encontrado."
- **RF-05:** Sem Domador, a rota responde `409` "Crie seu Domador primeiro."
- **RF-06:** Soltar da equipe deixa a vaga dele livre, sem mexer nas outras, e encerra a tentativa da Liga, como o `store`.
- **RF-07:** Soltar descarta a batalha aberta, sem gravar nada dela. Um pedido recusado não descarta.
- **RF-08:** O Bestiário não muda.
- **RF-09:** Dois pedidos ao mesmo tempo nunca deixam a equipe sem ninguém, pela mesma trava das outras rotas.
- **RF-10:** A tela de detalhes ganha o botão Soltar, embaixo das abas, visível em todas elas.
- **RF-11:** Se o Ecobeast é o último da equipe, o botão fica desativado, com a linha "O último Ecobeast da equipe não pode ser solto." embaixo dele.
- **RF-12:** Tocar em Soltar abre a confirmação "Soltar <nome>?", com "Ele vai embora e não volta mais.", e os botões Soltar e Cancelar.
- **RF-13:** Confirmado, o jogo chama a rota, relê a equipe e o Santuário e volta para a tela anterior. Uma recusa do servidor aparece na própria confirmação.
- **RF-14:** O voltar do aparelho fecha a confirmação antes de sair da tela.
- **RF-15:** Soltar da equipe com uma tentativa da Liga aberta pede o aviso do `LeagueGuard` antes de chamar a rota, como guardar.

## Critérios de aceite

- [x] Soltar um Ecobeast da equipe o tira de `GET /v1/me`, e a vaga dele fica livre.
- [x] Soltar um Ecobeast do Santuário o tira de `GET /v1/me/storage`.
- [x] Soltar o único Ecobeast da equipe dá `400`, mesmo com Ecobeasts no Santuário.
- [x] Soltar um Ecobeast do time da Glória dá `400`, sem mudar nada.
- [x] Um Ecobeast de outro Domador ou um uid malformado dá `404`.
- [x] Sem Domador, a rota dá `409`.
- [x] Uma batalha aberta some depois de soltar, e continua depois de uma recusa.
- [x] O Bestiário continua com a espécie capturada.
- [x] Dois `release` ao mesmo tempo com 2 Ecobeasts na equipe deixam 1 na equipe.
- [x] No jogo, o botão Soltar aparece nos detalhes e fica desativado no último da equipe.
- [x] No jogo, Cancelar e o voltar fecham a confirmação sem soltar.
- [x] No jogo, soltar volta para a tela anterior, e o Ecobeast some da lista.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam.

## Desenho técnico

**Alterar**

- `server/src/team/team.service.ts`: `release(userId, uid)`, dentro do `changeTeam`, com as recusas antes de descartar a batalha.
- `server/src/team/team.controller.ts` e `team.dto.ts`: a rota e o corpo `ReleaseBodyDto`, no OpenAPI.
- `server/test/team.e2e-spec.ts`: os casos acima.
- `client/core/services/game_service.gd` e `api_game_service.gd`: `release_creature(uid)`.
- `client/core/autoload/session.gd`: `release_creature(uid)`, pelo `_apply_team_change`.
- `client/screens/creature_details/creature_details_screen.tscn` e `.gd`: o botão, a linha do último, a confirmação e o `LeagueGuard`.

**Criar**

- `client/screens/creature_details/release_panel.tscn` e `.gd`: a confirmação, no molde do `NicknamePanel`.

A linha do Ecobeast é apagada com `delete`. Os atributos, as Técnicas e a vaga no time da Glória têm `onDelete: Cascade`, mas a vaga da Glória nunca chega a ser apagada, porque o RF-03 recusa antes.

## Verificação

```bash
cd server && npm run lint && npm run typecheck && npm test && npm run test:e2e
```

Passos do dono: abrir os detalhes de um Ecobeast que não seja o último da equipe, tocar em Soltar, cancelar, tocar de novo e confirmar; ver que ele sumiu da lista. Abrir o último da equipe e ver o botão desativado.

## Tarefas

- [x] Testes e2e de `release`; ver falhar; implementar (RF-01 a RF-09).
- [x] OpenAPI.
- [x] Cliente: serviço, `Session`, botão e confirmação (RF-10 a RF-14).
- [x] Marcar esta spec e a tabela do README; commit.

## Decisões da implementação

- **O aviso da Liga:** a spec não previa, mas soltar da equipe encerra a tentativa da Liga, como guardar. O `LeagueGuard` pergunta depois da confirmação, e recusar fecha a confirmação sem soltar (RF-15).
- **Conferência:** os 10 testes e2e novos falharam antes da rota e passaram depois. O cliente foi conferido sem janela: as cenas compilam, a confirmação abre com o nome e o voltar a fecha. O dono testou no jogo e aprovou em 2026-12-06.
