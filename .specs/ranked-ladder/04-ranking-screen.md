# 04. A tela do Ranking e o Como funciona

- **Status:** concluída (falta o dono conferir no jogo)
- **Prévia:** [mockups/2_ranking.png](mockups/2_ranking.png) e [mockups/3_como_funciona.png](mockups/3_como_funciona.png)
- **Depende de:** [02-leaderboard-route](02-leaderboard-route.md), [03-division-screens](03-division-screens.md)

## Contexto

O jogador precisa ver os melhores, se ver na lista mesmo longe do topo e ter um lugar que explica as divisões e a Glória.

## Escopo

- `client/screens/ranked/ranked_leaderboard_panel.gd` (novo, `RankedLeaderboardPanel`): a tela do Ranking, por cima da tela de Batalha, como o Histórico.
- `client/screens/ranked/ranked_rules_panel.gd` (novo, `RankedRulesPanel`): o painel Como funciona.
- `client/screens/ranked/ranked_screen.gd` (o botão no rodapé e o toque no cartão da Glória), o modelo do ranking e a chamada no `Session`.

## Fora do escopo

- Ver o perfil ou o time inteiro de outro jogador ao tocar na linha.

## Requisitos

- **RF-01 (a prévia):** antes de aplicar, Claude manda ao dono a prévia do Ranking (com você fora e dentro dos 50) e do Como funciona, com dados de mentira, e só aplica depois do ok.
- **RF-02 (abrir):** o rodapé da tela de Batalha ganha o botão Ranking (o troféu) entre o Voltar e o Histórico; tocar no cartão da Glória também abre o Ranking. O voltar do aparelho fecha.
- **RF-03 (a lista):** o fundo azul, o título "Ranking", o botão "?" e a lista que rola dos 50 primeiros. Cada linha tem a posição (o 1º, o 2º e o 3º com a medalha de ouro, de prata e de bronze), o nome, o escudo e o nome da divisão, os rostos do time (`CreatureFace`) e a Glória. A sua linha, se estiver na lista, tem o aro dourado.
- **RF-04 (a sua linha):** presa embaixo da lista, em cima do rodapé, sempre visível: a sua posição, "Você", o escudo, a divisão e a Glória; embaixo, "Faltam 12 de Glória para passar Rui." (pelo `ahead`, a diferença mais 1), ou "Você é o 1º!" em 1º. Com `me` nulo: "Monte o seu time de batalha para entrar no ranking.".
- **RF-05 (carregando e falha):** enquanto a rota responde, "Carregando..."; com falha, a mensagem em vermelho e o "Tentar de novo".
- **RF-06 (Como funciona):** o "?" abre um painel azul por cima, que rola, com:
  - a tabela das 5 divisões: o escudo, o nome, a faixa de Glória ("300 a 599", "1.200 ou mais") e "Uma derrota tira 60%";
  - as regras em frases curtas: cada divisão tem 3 degraus de 100 de Glória; vencer quem tem mais Glória rende mais, e perder para quem tem menos custa mais; quando o seu time defende e perde, você perde metade do que o atacante ganhou, também pela sua divisão; o VS mostra quanto a luta vale.
  - Os números saem do catálogo, não ficam escritos no jogo.

## Critérios de aceite

- [x] A prévia foi gerada, mas o dono pediu para seguir com todas as fases e revisar no fim.
- [x] O Ranking abre pelo rodapé e pelo cartão da Glória, e fecha pelo Voltar e pelo voltar do aparelho.
- [x] Um jogador fora dos 50 vê a sua linha presa embaixo, com a posição e o "Faltam N".
- [x] O Como funciona mostra as 5 divisões com as faixas e as porcentagens do catálogo.
- [x] O jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- O rodapé da tela de Batalha ficou com o Voltar, o Ranking e o Histórico (o `HudFooter` aceita 2 botões além do Voltar).
- A sua linha presa usa a mesma linha da lista, com "Você" no nome, o aro dourado e os rostos do seu time quando você está nos 50.
- As medalhas do 1º, do 2º e do 3º usam as cores do Ouro, da Prata e do Bronze do catálogo.
- No Como funciona, cada divisão mostra "Derrota: 40%", e uma das regras explica que a porcentagem é a parte da perda normal que a derrota tira.
- O voltar do aparelho fecha o Como funciona e, sem ele, o Ranking (`RankedLeaderboardPanel.handle_back`, chamado pela tela de Batalha).
