# 30. O Perfil azul

- **Status:** concluída (aprovada pelo dono em 2026-12-07)
- **Depende de:** [player-stats/03](../player-stats/03-profile-screen.md) (os números), [20-ecobeasts-screen](20-ecobeasts-screen.md) (o cartão de destaque), [23-blue-footer](23-blue-footer.md) (o rodapé) e [28-quest-screen](28-quest-screen.md) (as pílulas e o detalhe por cima)
- **Substitui:** o leiaute da [player-stats/03](../player-stats/03-profile-screen.md) (o topo em `SectionPanel`, os 3 destaques, as abas `DebugTabs` e os botões empilhados)
- **Prévia:** [mockups/profile-screen.png](mockups/profile-screen.png)

## Contexto

Em 2026-12-06, o dono pediu: "Vamos agora fazer a tela de perfil do jogador seguindo o design que temos das outras telas que fizemos, vamos melhorar todas essa tela de perfil, se precisar mudar algo ou acrescentar, pode fazer, pesquise referencias e tudo mais, quero deixar ela mais bonita e melhor."

O Perfil era a última tela aberta pelo Hub ainda no tema escuro antigo: o Domador num quadro pequeno, 3 números, as abas de depuração com linhas "nome … valor" e os botões Aparência e Voltar empilhados. O parceiro e as insígnias ficavam escondidos em abas, e a Glória do competitivo não aparecia.

As referências de perfil de jogo mobile (Clash Royale, Brawl Stars, Mobile Legends, jogos de criaturas) repetem um cartão de identidade no topo (o personagem, o nome, o título e o nível), um personagem favorito em destaque, muitas vezes o mais usado, uma vitrine de insígnias e os números em blocos com ícone, não em tabela.

Claude propôs dois caminhos: (A) uma página que rola, com o cartão grande, os destaques, a faixa de insígnias e os números por pílula; (B) o cartão menor fixo no topo, com as pílulas Resumo, Números e Insígnias, sem rolar. O dono escolheu o A e, depois, aprovou a prévia ("Pode aplicar").

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| O Perfil segue o padrão das telas azuis | "seguindo o design que temos das outras telas" |
| Uma página que rola, com o cartão grande no topo | Ele escolheu "A: página que rola" |
| A tela fica como a prévia | "Pode aplicar" |
| O parceiro é o idle de frente da folha da luta, e o `front.png` para quem ainda não tem essa folha | Ele pediu "o iddle de frente do eco" no lugar do `front.png`; a folha do mapa, ampliada, não dava para reconhecer, e ele escolheu "continue com o front png mesmo" para esses |

## Escolhas de Claude (_a revisar_)

- **O parceiro sobe para o cartão,** ao lado do Domador: é o "favorito pelo uso" das referências, e o dado já existe (`partner` de `GET /v1/me/counters`). A aba Ecobeasts sai; o XP ganho vai para a Geral.
- **A Glória** aparece numa pílula dourada no canto do cartão, lida pelo `Session.load_ranked()`; sem resposta, a pílula some.
- **4 destaques** em vez de 3: Vitórias, Capturas, Bestiário (capturadas / espécies do catálogo) e Tempo jogado, cada um com um ícone.
- **A faixa de insígnias** mostra as insígnias da Liga em ordem, coloridas as ganhas e em silhueta as que faltam, com "N de 12" e a barra; tocar abre o Estojo num detalhe por cima (o `BadgeCasePanel`, no estilo do detalhe das Missões), com a grade, os marcos e o Hall da Fama. O `BadgeCaseView` antigo sai.
- **As pílulas Luta, Captura, Mapa e Geral** trocam o cartão de números embaixo. A Luta abre com o anel da taxa de vitória; a Captura ganha barras por Elemento (o ícone e a cor dele) e as 4 partes do dia com o ícone; o Mapa, a barra dos biomas pisados.
- **O rodapé** é o `HudFooter` com o Voltar e a Aparência.
- **A página inteira rola** entre o título e o rodapé, com o degradê de sumir em cima do rodapé, como nas Missões. Isso derruba o critério "sem rolar a página" da player-stats/03.

## Requisitos

- **RF-01 (o topo):** o fundo em degradê de `HUD_NAVY_DEEP` para `HUD_NAVY` e o título "Perfil" no meio, fixos.
- **RF-02 (o cartão do Domador):** o `ProfileHeroCard`, no estilo do `TeamShowcase` (o degradê `HUD_SHOWCASE` → `HUD_NAVY`, o contorno escuro com o degrau e a sombra embaixo):
  - o Domador em pixel (o `TamerSprite`, em pixels inteiros pelo `PixelSnap`) sobre um brilho azul e a sombra no chão; com parceiro, o Domador à esquerda e o parceiro à direita (o idle de frente da folha da luta, animado e em pixels inteiros; sem ela, o `front.png`), sobre o brilho da cor do Elemento principal, com "Parceiro · N lutas" embaixo; sem parceiro, o Domador no meio;
  - no alto à esquerda, a etiqueta dourada "CAMPEÃO DA LIGA" quando é campeão; no alto à direita, a pílula da Glória (o escudo e o número);
  - embaixo, sobre a sombra: o nome grande, o selo redondo do nível (como o da Home), a barra de XP e "atual / próximo XP" (ou "Nível máximo"), e "Domador desde DD/MM/AAAA".
- **RF-03 (os destaques):** 4 blocos lado a lado (o cartão da Loja em azul), cada um com o ícone, o número grande e o nome: Vitórias (as espadas), Capturas (a Esfera de Vínculo), Bestiário ("capturadas/total", o livro) e Tempo ("37h", o relógio desenhado).
- **RF-04 (as insígnias):** o título "INSÍGNIAS" com "N de 12 ›" à direita e um cartão com as insígnias da Liga numa fileira (até 6 por linha) e a barra até a Liga; tocar abre o `BadgeCasePanel`. Sem Arena no catálogo, o cartão mostra "As Arenas aparecem quando o Arquipélago abrir.".
- **RF-05 (os números):** o título "ESTATÍSTICAS", as pílulas Luta, Captura, Mapa e Geral (Luta aberta) e um cartão com as linhas da pílula, cada linha com o nome à esquerda e o valor à direita, separadas por um filete:
  - **Luta:** o anel da taxa de vitória (verde sobre o trilho, com o % no meio, ou "—"), ao lado de Vitórias contra selvagens, Vitórias contra Domadores e Derrotas;
  - **Captura:** Capturas, Sementes usadas, Na primeira Semente, Espécies vistas e Espécies capturadas; depois "POR ELEMENTO", uma barra por Elemento com captura (o ícone, a barra na cor do Elemento, proporcional à maior, e o número), e "POR PARTE DO DIA", as 4 partes com o ícone e o número;
  - **Mapa:** Hexágonos andados, Mapas explorados e Biomas pisados com a barra "N de M";
  - **Geral:** Tempo jogado ("37h 12min"), Dias jogados, Dias seguidos, XP ganho pelos Ecobeasts, Moedas (com a moeda), Moedas ganhas, Moedas gastas e Curas no Refúgio.
- **RF-06 (carregando e erro):** enquanto os números chegam, os valores mostram "…"; se a leitura falhar, o cartão de números mostra a mensagem do servidor em vermelho, e o resto do Perfil continua. As regras de número, tempo e taxa da player-stats/03 (RF-04 a RF-06) continuam.
- **RF-07 (o rodapé e o voltar):** o `HudFooter` com o Voltar e a Aparência (`Router.push(&"appearance")`); o Voltar do aparelho fecha o Estojo e, depois, a tela.

## Critérios de aceite

- [x] A tela fica como a prévia, com dados de mentira (conferido na captura).
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo ("ta tudo conferido, pode dar o OK").

## Arquivos

- `client/screens/profile/profile_screen.gd` e `.tscn` (refeitos, montados por código).
- `client/screens/profile/profile_hero_card.gd` (novo): o cartão do Domador.
- `client/screens/profile/profile_style.gd` (novo): os blocos, o cartão, o título da seção, a linha, a barra, o anel e o relógio.
- `client/screens/profile/badge_case_panel.gd` (novo): o Estojo por cima.
- `client/ui/components/badge_case_view.gd` (sai); o `milestone_text` vai para o `BadgeCasePanel`.
- `client/screens/board_battle/board_battle_screen.gd`: passa a chamar `BadgeCasePanel.milestone_text`.

## Como ficou

- A prévia saiu de uma cena temporária que pôs a tela num `SubViewport` de 720 × 1280, com um `ApiGameService` de mentira no `Session` e o catálogo da cópia guardada; a cena foi apagada.
- O leiaute roda também no fim do `_ready`, porque o primeiro `resized` chega antes da conexão.
- As cores do livro e do relógio são `UiPalette.PROFILE_*`; o aro do relógio usa a moeda (`HUD_COIN`) e a pedra do livro o `HUD_GOLD`.
