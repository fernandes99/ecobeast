# 20. A tela Ecobeasts nova

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [18-blue-hud](18-blue-hud.md) (a paleta azul) e [creature-roles/02](../creature-roles/02-role-in-catalog.md) (o papel no catálogo)
- **Prévia aprovada:** [mockups/ecobeasts-screen.png](mockups/ecobeasts-screen.png)

## Contexto

Em 2026-12-05, o dono mandou três exemplos de tela de coleção e pediu "um resultado parecido com esse, mas seguindo a identidade visual que estamos seguindo no hub". Ele também mudou a barra de baixo: "não será mais uma tab, cada link ali vai abrir uma tela nova com a opção de voltar. Mas vamos migrar aos poucos, primeiro vamos focar nessa tela de ecobeasts".

Sobre as estrelas, ele disse: "a ideia das estrelas é só uma sugestão para a gente ter uma forma de classificar os ecos que tem os IVs bons. Também queria comunicar de forma sutil a natureza dele".

A tela de hoje (`screens/team/team_screen.gd`) mostra os 6 da equipe em linhas no tema escuro antigo, com o arrastar para mudar a ordem e o painel de ações ao tocar. Ela fica dentro do Hub como uma aba.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A lista mostra só a equipe (6) | "Só a equipe." |
| O Vínculo aparece no destaque; o cartão mostra a barra de HP | "deixe o vínculo na arte grande pelo menos" |
| O selo do papel entra já | "eu quero com o selo agora", o que pediu a [creature-roles/02](../creature-roles/02-role-in-catalog.md) antes desta fase |
| O papel no catálogo e a tela em duas fases | Escolheu o caminho A: o banco primeiro, depois a tela |
| A prévia segue como está | "Pode seguir" |
| O cartão mostra o XP, de forma discreta | "Eu quero também exibir na lista o exp de forma discreta", com o pedido de melhorar a lista vendo referências; aprovou a prévia do cartão novo |

## Escolhas de Claude (_a revisar_)

- **As estrelas** seguem a faixa dos Genes que o servidor já manda: Comum 1, Incomum 2, Raro 3, Épico 4 e Excepcional 5.
- **O Temperamento** fica só no destaque, numa linha pequena. O cartão não mostra nada dele.
- **O Vínculo** aparece em porcentagem (`bond / 255`, arredondado), com o coração e uma barra rosa. Hoje ele é 70 para todos (27%), até a iniciativa `bond` fazer ele mudar.
- **Os ícones dos papéis** são desenhados por código, nas formas da prévia (o escudo, a cruz, a espiral, as espadas e o punho), até o dono querer outros.
- **O "Guardar"** do destaque faz o que o "Mandar para o Santuário" faz hoje.

## Requisitos

### A navegação

- **RF-01:** o botão Ecobeasts da barra do Hub abre a tela por cima do Hub (`Router.push(&"team")`), em vez de trocar a página dentro dele. A aba Home continua marcada na barra.
- **RF-02:** a tela sempre tem o Voltar, e o Voltar do aparelho também volta. O modo de aba da tela (`in_tab`) sai.
- **RF-03:** as outras abas (Loja, Refúgio e Mochila) continuam como estão.

### O topo

- **RF-04:** o Voltar ficou no rodapé desde a [23-blue-footer](23-blue-footer.md). Antes, era um quadrado de 76 px com cantos de 22, a 32 px da esquerda: o miolo `HUD_BLUE_DISC`, o contorno `HUD_NAVY_DEEP` e o aro `HUD_BLUE`, com a seta `HUD_ICE`.
- **RF-05:** o título "Ecobeasts" fica no meio, em Nunito Black 44 `HUD_ICE`.
- **RF-06:** a pílula da direita mostra "N / 6", com quantos da equipe estão ocupados. Ela tem a borda `HUD_BLUE_BRIGHT` e o miolo `HUD_COIN_FILL`, no estilo da pílula das moedas.
- **RF-07:** o fundo da tela é um degradê de `HUD_NAVY_DEEP`, no alto, para `HUD_NAVY`, embaixo.

### O destaque

- **RF-08:** é um cartão de 656 × 476, com cantos de 32, abaixo do topo. Ele mostra o Ecobeast escolhido, que começa sendo o líder.
- **RF-09:** o fundo tem o azul do cartão com dois brilhos redondos, um na cor de cada Elemento (um só, se ele tiver um Elemento), e o `front.png` grande no meio, com sombra.
- **RF-10:** no canto de cima à esquerda ficam os ícones dos Elementos, de 48 px. No canto de cima à direita fica a pílula "Guardar".
- **RF-11:** embaixo, sobre um degradê escuro, ficam:
  - o nome, em Nunito Black 52;
  - "Nv. N" em dourado (`HUD_GOLD`);
  - a linha do Temperamento: o nome, o "▲" verde com o nome curto do atributo que ele sobe e o "▼" vermelho com o do atributo que ele desce. Um Temperamento neutro, que sobe e desce o mesmo atributo, mostra só o nome.
- **RF-12:** na direita, embaixo, ficam "♥ Vínculo N%" e a barra fina rosa, e abaixo deles "Detalhes ›" em `HUD_BLUE_BRIGHT`.
- **RF-13:** tocar no destaque, fora do "Guardar", abre a tela do Ecobeast (`creature_details`).
- **RF-14:** o "Guardar" manda o Ecobeast para o Santuário, com as mesmas regras de hoje: a pergunta da Liga (`LeagueGuard`) e o aviso "A equipe precisa de ao menos 1 Ecobeast." quando ele é o único. Depois de guardar, o destaque passa para o líder.

### Os cartões

- **RF-15:** os 6 cartões têm 656 × 108, a 12 px um do outro, com cantos de 26, o contorno `HUD_NAVY_DEEP` e o degrau escuro embaixo.
- **RF-16:** o fundo de cada cartão é um degradê da cor do primeiro Elemento (a cerca de 45%) para `HUD_NAVY`.
- **RF-17:** cada cartão mostra:
  - o rosto num disco de 90 px, e o selo do nível da Home no canto. O aro do disco é o XP: o trilho `HUD_BLUE_DISC` e um arco `XP_LINE` que enche no sentido horário, a partir do alto, até o próximo nível (`xp_ratio`). No nível máximo, o aro fica todo em `HUD_GOLD`. O número do XP fica só no detalhe;
  - o nome, em Nunito Black 30;
  - as 5 estrelas, com as da faixa dos Genes em dourado e as outras apagadas;
  - os ícones dos Elementos, de 30 px;
  - a barra de HP fina, do verde ao laranja e ao vermelho, como a de hoje, com "atual/máximo" em `HUD_DIM` no fim, numa largura fixa, para as barras terminarem juntas;
  - na direita, o selo do papel: um medalhão redondo com o ícone e o aro na cor da família (`ROLE_COLORS`), com o nome dela embaixo, na mesma cor (Guardião, Suporte, Controlador, Atacante ou Lutador).
- **RF-18:** o cartão do Ecobeast que está no destaque ganha a borda e o brilho `HUD_BLUE_BRIGHT`. O líder (o primeiro de pé) ganha a etiqueta "LÍDER", dourada, ao lado do nome.
- **RF-19:** o estado (envenenado, desmaiado e os outros) continua aparecendo como hoje, numa pílula ao lado das estrelas.
- **RF-20:** tocar num cartão passa aquele Ecobeast para o destaque. O painel de ações (`CreatureActionsPanel`) sai desta tela.
- **RF-21:** segurar e arrastar muda a ordem, como hoje. O destaque continua no mesmo Ecobeast depois de mudar a ordem.
- **RF-22:** uma vaga vazia é um cartão tracejado, com um disco tracejado com "+" no lugar do rosto, "Vaga livre" e "Toque para trazer do Santuário". Tocar nela abre o Santuário.

### O rodapé

- **RF-23:** desde a [23-blue-footer](23-blue-footer.md), o rodapé com o Voltar, o Santuário e o Bestiário. Antes, eram dois botões lado a lado, Santuário e Bestiário, com 84 px de altura, a 40 px do pé (mais a área segura), no estilo do Voltar.

### Peças

- **RF-24:** o ícone do papel é um componente desenhado por código (`RoleIcon`), com as cores em `UiPalette.ROLE_COLORS` pelo `slug` da família.
- **RF-25:** quantas estrelas cada faixa dos Genes vale fica em `UiPalette.GENE_RANK_STARS`, pelo `slug`.

## Fora do escopo

- A Loja, o Refúgio e a Mochila como telas próprias: cada uma vem depois, com prévia.
- O Santuário e o Bestiário na paleta azul.
- O Vínculo mudando no jogo (iniciativa `bond`).
- Filtros e contagem da coleção inteira.

## Critérios de aceite

- [x] O botão Ecobeasts do Hub abre a tela nova, e o Voltar volta para a Home.
- [x] A tela fica como a prévia, com os dados reais da equipe.
- [x] Tocar num cartão troca o destaque, e tocar no destaque abre o detalhe.
- [x] O "Guardar", o arrastar e a vaga livre funcionam como antes.
- [x] As estrelas batem com a faixa dos Genes do detalhe, e o selo bate com o papel do F1.
- [ ] O dono confere no celular.

## Como ficou

- A tela é montada por código, como as peças da Home azul: o `TeamShowcase` (o destaque), o `TeamRow` (o cartão, com a cena só com o nó raiz) e o topo e o rodapé no `team_screen.gd`. As cores novas estão em `UiPalette` (`HUD_SHOWCASE`, `HUD_TRACK`, `HUD_STAR_OFF`, `HUD_UP`, `HUD_DOWN`, `HUD_BOND`, `HUD_DIM`, `HUD_GLOW_ALPHA`, `ROLE_COLORS` e `GENE_RANK_STARS`).
- **Telas baixas:** a prévia tem 720 × 1560, mas o jogo também roda em 720 × 1280. Nelas, o destaque encolhe até 300 px de altura (a arte fica acima do nome) e, se ainda faltar espaço, os cartões encolhem até 88 px (`TeamScreen._fit`). Em 1560, fica igual à prévia.
- O "▲", o "▼" e o "♥" são desenhados por código, porque a Nunito não tem esses sinais; o "›" vem da fonte.
- O Voltar e os botões do rodapé usam o `HudStyleBox` (o contorno `HUD_NAVY_DEEP`, o aro `HUD_BLUE` e o miolo `HUD_BLUE_DISC`), com o ícone e o nome juntos no meio; o Santuário usa o ícone da casa, como o "Guardar", e o Bestiário o de sempre (`codex.svg`).
- O "Guardar" com um Ecobeast só na equipe mostra o aviso "A equipe precisa de ao menos 1 Ecobeast." embaixo da lista, no lugar do painel de ações, que saiu.
- **O cartão revisto** (depois da primeira versão, a pedido do dono, com as referências de listas de coleção: a imagem forte na esquerda, os mesmos dados no mesmo lugar em todo cartão e o progresso em volta do retrato): o aro do rosto virou o XP, a barra de HP ganhou os números, a pílula larga do papel virou o medalhão (a barra de HP ficou mais comprida), o "LÍDER" virou a etiqueta ao lado do nome, o cartão ganhou um brilho leve no alto e a vaga livre ganhou o disco "+" e a linha de ajuda. As estrelas e os Elementos se ajustam à altura do cartão (`TeamRow._layout`).
- A aba da barra ganhou a chave `push` em `HubScreen.TABS`: com ela, o botão faz `Router.push` em vez de trocar a página. A Loja, o Refúgio e a Mochila continuam com o `in_tab`.

## Arquivos

- `client/screens/team/team_screen.gd` e `.tscn`: o destaque, os cartões e o rodapé.
- `client/screens/team/team_row.gd` e `.tscn`: o cartão novo.
- `client/screens/team/team_showcase.gd` (novo): o destaque.
- `client/ui/components/role_icon.gd` (novo).
- `client/ui/theme/palette.gd`: `ROLE_COLORS` e `GENE_RANK_STARS`.
- `client/screens/hub/hub_screen.gd`: o botão Ecobeasts passa a abrir a tela.
