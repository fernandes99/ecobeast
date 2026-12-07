# 04. O detalhe azul do Ecobeast, numa página que rola

- **Status:** concluída (aprovada pelo dono em 2026-12-07)
- **Depende de:** [02-details-screen](02-details-screen.md), [03-genes-tab](03-genes-tab.md), [hub-start/30-profile-screen](../hub-start/30-profile-screen.md) (a página que rola e as peças do `ProfileStyle`) e [competitive/06-ranked-blue](../competitive/06-ranked-blue.md) (o painel por cima do `RankedStyle`)
- **Substitui:** o visual da 02 e da 03 (o tema escuro, o topo fixo e as 4 abas sem rolagem) e as decisões "Treino fica de fora" e "Linha evolutiva (entra no `codex`)" do README
- **Prévia:** [mockups/blue-details-1.png](mockups/blue-details-1.png) (a página, de cima a baixo) e [mockups/blue-details-2.png](mockups/blue-details-2.png) (a Técnica, o Item, o Apelido e o Soltar)

## Contexto

Em 2026-12-07, o dono pediu: "Vamos fazer agora na tela de detalhes do ecobeast, seguindo mais uma vez o mesmo padrão das outras telas, qualquer sugestões e acrescimos de ideia, pesquise referencias, quero deixar ela melhor e mais bonita."

O detalhe era a última tela aberta pela equipe ainda no tema escuro, com 4 abas. As referências de jogos de criaturas (Temtem com o Temdeck, Jurassic World Alive, os simuladores de monstros no mobile) mostram a criatura grande no alto, os números em blocos que se leem de relance, a linha evolutiva com a forma atual marcada e a troca para o vizinho da equipe sem voltar para a lista.

Claude propôs dois leiautes: (A) uma página que rola, como o Perfil; (B) o topo fixo e as abas, só repintadas. O dono escolheu o **A**, com 7 acréscimos.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A tela segue o padrão das telas azuis | "seguindo mais uma vez o mesmo padrão das outras telas" |
| Uma página que rola, sem abas | Ele escolheu "A: página que rola" |
| A linha evolutiva, a Origem, a troca de Ecobeast e o Treino nos atributos | Ele marcou os 4 do primeiro grupo de acréscimos |
| O Vínculo, o papel na luta e a Técnica por cima | Ele marcou os 3 do segundo grupo |
| O topo continua com o `front.png` | Ele não marcou o idle da luta no topo |
| Sem a dica das formas "???" na Evolução | "é obvio isso, não precisa trazer em texto" |
| A forma nunca vista ganha contraste | "os sinais de ??? não ta contrastando, melhore esse bloco" |
| O que a evolução pede fica em segredo | "quero deixar em segredo o nv ou o que é preciso para evoluir o ecobeast" |
| O nível, o XP, o HP e o Vínculo do topo alinhados numa grade | "essa parte aqui ta toda desalinhada, consegue pensar em uma maneira de deixar melhor?" |
| Os Genes também no topo, com a qualidade e a soma | "lá no topo eu queria também algum detalhe que mostre se aquele eco tem bons genes ou não e numero de genes que ele tem." |
| Um ícone de DNA no lugar da palavra "Genes", o do Phosphor (`ui/icons/dna.svg`, licença MIT) | "em vez de escrever genes, vamos ter um icone"; entre os 3 testados, ele escolheu "O 2" |
| A tela está certa e pode ir para o jogo | "pode aplicar tudo certo, pode dar como OK, faça os commits e pushes" |

## Escolhas de Claude (_a revisar_)

- **O título fixo diz onde o Ecobeast está:** "Equipe · 2 de 3" ou "Santuário · 5 de 40", na ordem do `Session.player.party` ou do `Session.storage`.
- **Anterior e Próximo ficam no rodapé** e dão a volta na lista (do último vai para o primeiro). Deslizar o cartão do topo para os lados faz o mesmo. Com um só Ecobeast na lista, os dois ficam apagados.
- **A Origem mostra o que o servidor já manda:** a data da captura (`caught_at`), "Você" ou "Outro Domador" (`original_player_id`), os biomas onde a espécie vive e o Prismático. A zona da captura fica de fora: `caught_zone_id` ainda chega vazio.
- **A linha evolutiva lê o Bestiário** (`Session.load_codex()`): a forma vista e não capturada é a sombra; a nunca vista é um círculo escuro com o aro azul e um "?" claro, com o nome "???". A forma atual tem o nome em dourado e "você está aqui". Enquanto o Bestiário não chega, ou se ele falhar, todas aparecem.
- **O Treino entra na tabela dos Genes,** com o número e a barrinha de cada atributo (0 a 252) e o total no pé ("244 de 510"). Os Genes no máximo (31) ganham a barra dourada.
- **O Item abre o painel dos equipáveis** de antes, agora azul, pelo botão Equipar ou Trocar da linha.

## Requisitos

- **RF-01 (o topo):** o fundo azul, o título fixo (RF-11) e, na página que rola, o cartão do topo (`CreatureHeroCard`): o `front.png` sobre o brilho do Elemento e a sombra; no alto à esquerda, a pílula do papel na luta (o ícone, "Atacante · Veloz", na cor do papel) e a etiqueta dourada "✦ PRISMÁTICO"; no alto à direita, os Elementos e, embaixo deles, a pílula dos Genes (o ícone do DNA, a soma e as 5 estrelas da faixa; a partir de 4 estrelas, o DNA e a borda ficam dourados); embaixo, o selo do nível (o aro dourado, "NV" e o número), o nome (com a espécie embaixo, se tiver apelido) e o lápis do apelido; e uma grade de 3 linhas com as mesmas colunas (o ícone e o nome, a barra, o valor à direita): XP (a estrela azul, "faltam 1.100" ou "máximo"), HP (a cruz verde, a barra na cor do HP, "71/96") e Vínculo (o coração, a barra rosa, "168/255").
- **RF-02 (Sobre):** a descrição da espécie e as linhas Temperamento, Traço (com a descrição embaixo), Item (o ícone, o nome ou "Nenhum", e o botão Equipar ou Trocar) e Gênero.
- **RF-03 (Atributos):** o hexágono dos stats (`StatRadar`, agora azul), com o ▲ verde e o ▼ vermelho do Temperamento, e a nota "Ousado: +10% em Atq, −10% em Atq.E" (ou "sem efeito nos atributos").
- **RF-04 (Genes e Treino):** a soma dos Genes grande, "de 186", as 5 estrelas e o nome da faixa; a tabela com o atributo, o valor (com o ▲ ou o ▼), os Genes (o número e a barrinha) e o Treino (o número e a barrinha verde); e "Treino somado: 244 de 510, ganho ao vencer lutas".
- **RF-05 (Técnicas):** "2 de 3" no título e um cartão por Técnica: o ícone do Elemento, o nome, "Especial · Poder 40 · Prec. 100" (ou "Nunca erra"), "PP 3/25" (vermelho com 25% ou menos) e a barrinha; o lugar vazio é "Vazio". Tocar num cartão abre a Técnica por cima (RF-06).
- **RF-06 (a Técnica por cima):** o ícone do Elemento, o nome, "Fogo · Especial", a descrição, 6 blocos (Poder, Precisão, PP, Recarga, Alcance e Alvo), "Recarregando: pronta em 2 turnos." quando há recarga, e o Fechar. O voltar do aparelho fecha.
- **RF-07 (Evolução):** a linha da espécie com os rostos (`CreatureFace`), só a seta entre eles (o nível, a hora, o item ou o Vínculo que a evolução pede ficam em segredo), e o "ou" entre os galhos; "Não evolui." numa linha de uma forma só. Sem texto explicando o "???", que se entende sozinho.
- **RF-08 (Origem):** Capturado em, Domador original, Onde vive (quebrando a linha) e, se for, Raridade "Prismático" em dourado.
- **RF-09 (Soltar):** o botão vermelho no fim da página; apagado, com a dica "O último Ecobeast da equipe não pode ser solto.", quando é o último da equipe. As regras da 02 continuam (o `LeagueGuard`, o painel de confirmação e o voltar depois de soltar).
- **RF-10 (os painéis):** o Apelido, o Item e o Soltar continuam nas cenas deles, pintados de azul: o fundo escurecido, o cartão azul, o título branco, o campo escuro com a borda azul, o botão principal dourado (vermelho no Soltar) e os outros azuis.
- **RF-11 (o rodapé):** o `HudFooter` com o Voltar, "‹ Anterior" e "Próximo ›". Trocar de Ecobeast volta a página para o alto.

## Critérios de aceite

- [x] A tela fica como a prévia, com dados de mentira (conferido na captura).
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo, abrindo pela Home, pela Equipe e pelo Santuário ("pode aplicar tudo certo, pode dar como OK").

## Arquivos

- `client/screens/creature_details/creature_details_screen.gd` (refeito) e `.tscn` (só a raiz): a página.
- `client/screens/creature_details/creature_hero_card.gd` (novo): o cartão do topo.
- `client/screens/creature_details/skill_panel.gd` (novo): a Técnica por cima.
- `client/screens/creature_details/details_style.gd` (novo): a barra fina, o coração, as estrelas, o botão redondo e a pintura azul dos painéis.
- `nickname_panel.gd`, `held_item_panel.gd` e `release_panel.gd`: pintados de azul no `_ready`.
- `client/ui/components/stat_radar.gd`: nas cores azuis (só o detalhe o usa).
- `client/ui/icons/dna.svg` (novo): o ícone dos Genes, do Phosphor Icons, com o crédito e a licença MIT no comentário.
- Saem `skill_row.gd`/`.tscn` e `gene_row.gd`/`.tscn`, que ficam sem uso.

## Como ficou

- A prévia saiu de uma cena temporária que pôs a tela num `SubViewport` de 720 × 1280, com um serviço de mentira para o Bestiário e o catálogo da cópia guardada; a cena foi apagada.
- O dono pediu 5 ajustes na prévia, todos registrados nas decisões: sem a dica do "???", o "???" com contraste, as condições da evolução em segredo, a grade alinhada do nível, XP, HP e Vínculo, e os Genes no topo com o ícone do DNA. As estrelas apagadas do detalhe ganharam o contorno claro (`DetailsStyle.stars`); as da lista da Equipe continuam como estavam.
- O Bestiário continua mostrando as condições da evolução ("nv. 16"); esconder lá também fica para outra fase, se o dono quiser.
- O Prismático aparece só quando `is_prismatic` é verdadeiro, e o servidor ainda cria todo Ecobeast com `false`.
