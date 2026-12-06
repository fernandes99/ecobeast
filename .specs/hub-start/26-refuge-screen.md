# 26. O Refúgio azul

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [22-shop-screen](22-shop-screen.md) (o banner e o botão dourado), [23-blue-footer](23-blue-footer.md) (o rodapé) e [25-bag-screen](25-bag-screen.md)
- **Substitui:** o Refúgio creme da [14-tab-pages](14-tab-pages.md)
- **Prévia:** [mockups/refuge-screen.png](mockups/refuge-screen.png)

## Contexto

Em 2026-12-06, depois da Mochila azul, o dono pediu: "Agora faz o Refúgio no mesmo padrão", e aprovou a prévia ("Pode aplicar"). O Refúgio era a última aba do Hub que abria dentro dele, no creme do `HudPage`, com a lista da equipe e o Curar todos.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| O Refúgio segue o padrão das telas azuis | "Agora faz o Refúgio no mesmo padrão" |

## Escolhas de Claude (_a revisar_)

- **Sem as moedas no topo:** curar é grátis.
- **O banner do descanso** fica no lugar do destaque da Loja, com o coração do ícone da aba, a etiqueta "GRÁTIS" e o Curar todos dourado.
- **Um cartão próprio para a equipe** (`RefugeRow`), em vez do da tela Ecobeasts: o Refúgio precisa do PP e do estado, e não das estrelas nem do papel.
- **O selo à direita** de cada cartão é só um sinal, sem toque: o "+" vermelho de quem precisa de cura e o ✓ verde de quem está pronto.
- **O botão Ecobeasts do rodapé** volta para a tela Ecobeasts quando o Refúgio foi aberto por ela.
- **As páginas de aba saem do Hub:** sem nenhuma aba abrindo dentro dele, a Home fica sempre marcada, e o `HudPage` e o fundo escuro da barra saem.

## Requisitos

- **RF-01 (a navegação):** a aba Refúgio abre a tela por cima do Hub, como as outras; a ação `refuge` de uma construção de Explorar abre a mesma tela.
- **RF-02 (o topo):** o fundo em degradê e o título "Refúgio" no meio.
- **RF-03 (o banner):** 300 px, com o aro na cor da Cura (`SHOP_CATEGORY_COLORS["heal"]`), o ícone da aba sobre os raios e o brilho, "GRÁTIS", "Descansar", "Recupera o HP, o PP e os estados de toda a equipe." e o botão dourado. O botão diz "Curar todos" com alguém para curar, "Equipe já curada" (apagado) sem ninguém e "Curando..." enquanto espera; ele passa pelo `LeagueGuard` antes de chamar o `Session.heal_team`.
- **RF-04 (a mensagem):** "Equipe curada!" em verde embaixo do banner depois da cura, ou o erro do servidor em vermelho.
- **RF-05 (a equipe):** o título "Equipe" e, à direita, "Todos prontos", "1 precisa de cura" ou "N precisam de cura"; embaixo, um `RefugeRow` por Ecobeast da equipe, que rola até 16 px acima do rodapé. O cartão tem o degradê do 1º Elemento, o rosto com o anel de HP e o selo do nível, o nome, a etiqueta do estado, as barras de HP (verde, laranja ou vermelha, como o anel) e de PP com os números, e o selo à direita.
- **RF-06 (depois da cura):** os cartões se atualizam no lugar, e o anel de HP enche.
- **RF-07 (o rodapé):** o `HudFooter` com o Voltar e a Ecobeasts.

## Critérios de aceite

- [x] A tela fica como a prévia, com os dados reais (conferido na captura).
- [ ] O dono confere no celular, curando a equipe.

## Como ficou

- A tela é `screens/heal_station/heal_station_screen.gd`, montada por código, e o cartão é o `RefugeRow` (`refuge_row.gd`), com o `RefugeRow.needs_healing`, a mesma conta que acende o botão. O `HealCreatureRow` saiu.
- O Hub perdeu o `_select`, o `_open_page` e o fundo da barra (`TabBackground`): toda aba que não é a Home faz `Router.push`. O `HudPage` (`ui/theme/hud_page.gd`) saiu, sem mais uso.
