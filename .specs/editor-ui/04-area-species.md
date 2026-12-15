# 04. Os Ecobeasts das áreas

- **Status:** concluída (falta o dono conferir no F2)
- **Depende de:** [map-editor/04](../map-editor/04-buildings-and-areas.md), [day-phase-spawns](../day-phase-spawns/) e [creature-roles](../creature-roles/)

## Contexto

Em 2026-12-15, o dono pediu: "Eu quero que melhore a interface do f2 em areas, onde mostra os ecobeasts das áreas. preciso que fique mais facil entender como tá os ecobeasts de cada área, tmabém preciso que fique mais simples adicionar novos ecobeasts com o catalogo mais organizado, com dados de cada ecobeasts, com parte de filtro para adicionar um ecobeast e tudo mais..."

O que pesa na ferramenta Área hoje (o `AreaPanel`, na coluna de 430 px do F2):

- **O Peso não diz a chance.** O servidor sorteia pelo peso dividido pela soma dos pesos (`pickWeighted`). Uma área com o Puffcoo em 1000 e outros três em 1 dá ao Puffcoo 99,7% dos sorteios, e o painel só mostra os números.
- **A hora não aparece.** O servidor só sorteia os Ecobeasts da parte do dia da entrada (`areasBornIn`, day-phase-spawns). Uma área pode ficar vazia à noite sem nenhum aviso.
- **Adicionar exige saber o nome.** O campo "Adicionar espécie" busca pelo nome e mostra 6 linhas de texto, sem rosto, Elemento nem dado.

Claude mostrou a prévia clicável (`art-source/map-editor/previa-areas.html`, com o catálogo de verdade), e o dono respondeu: "Sim, implementar".

## Escopo

- O `AreaPanel` (`client/tools/map_editor/area_panel.gd`) e classes novas na mesma pasta.
- Nada muda no servidor, nas rotas, no rascunho da ilha nem no sorteio.

## Requisitos

### A lista das áreas

- **RF-01:** Cada área da lista é uma linha com a cor, o nome, "N hex · N espécies" (ou "sem espécies", em amarelo, que também marca a área sem hexágono) e, embaixo, uma barra fina com a chance de cada Ecobeast na cor do primeiro Elemento dele.

### Quem nasce aqui

- **RF-02:** Abaixo do número de Ecobeasts da área, o quadro "Quem nasce aqui" mostra:
  - no cabeçalho, "N hex · Níveis a–b";
  - uma barra com a chance de cada Ecobeast (peso ÷ soma dos pesos), na cor do Elemento e com o rosto quando o pedaço cabe;
  - as 4 partes do dia (`day_phases`), cada uma com os rostos de quem nasce nela; sem ninguém, o quadro ganha a borda vermelha e "ninguém". A dica do mouse dá a chance de cada um naquela parte do dia (a mesma divisão, só entre quem nasce nela).
- **RF-03:** Avisos embaixo, em amarelo ou vermelho: a parte do dia sem Ecobeast (vermelho); um Ecobeast com 80% ou mais dos sorteios quando há outros (amarelo); o nível mínimo acima do máximo (vermelho); a área sem espécie ou sem hexágono pintado (vermelho).

### O cartão de cada Ecobeast

- **RF-04:** Cada Ecobeast da área é um cartão com o rosto, o número e o nome, os ícones de Elemento, a raridade (na cor da raridade), as 4 letras das partes do dia (acesas nas que ele nasce), o grupo ("grupo 1–2", `herd_min`–`herd_max`), a chance em % grande com uma barra fina, o × e os campos Peso e Nível de–a como hoje.
- **RF-05:** Digitar no Peso atualiza as chances dos cartões, a barra do quadro e a lista sem refazer os cartões (o cursor fica no campo).

### A janela do catálogo

- **RF-06:** A busca antiga dá lugar ao botão "+ Adicionar Ecobeasts", que abre a `AreaSpeciesWindow` (uma janela dentro do F2, exclusiva), com o título "Adicionar Ecobeasts · <área>".
- **RF-07:** À esquerda, os filtros: busca pelo nome ou número (ignora maiúsculas e acentos), Elemento (os ícones, pode mais de um), raridade, família de papel (`roles`), parte do dia, forma (1ª, 2ª ou 3ª da linha), "Esconder os que já estão na área" e "Limpar filtros". Dentro de um grupo, o filtro aceita quem tem qualquer uma das opções marcadas; entre grupos, precisa caber em todos.
- **RF-08:** No meio, "N de M Ecobeasts", a ordem (Número, Nome, Raridade, Força base) e a grade de células: rosto, nome, número, ícones de Elemento e o ponto da raridade. Os que já estão na área ficam apagados, com "na área", e não podem ser marcados.
- **RF-09:** Um clique marca e desmarca (pode vários); duplo clique adiciona só aquele na hora e fecha; Enter na busca marca o primeiro mostrado que não está na área; Esc fecha.
- **RF-10:** À direita, o detalhe de quem está sob o mouse (ou do último clicado): o `front.png`, nome e número, Elementos com o nome, raridade, "Já está nesta área.", papel e subpapel, partes do dia, grupo, captura, hostil (vai atrás do Domador, hostile-creatures), os stats base com barras e o total, e a linha evolutiva com os rostos e o nível de cada Evolução; clicar num rosto da linha mostra aquele.
- **RF-11:** Embaixo, os rostos dos marcados, "Entram com" Peso e Nível de–a (começam em 10 e 2–5 e lembram os últimos até o jogo fechar), Cancelar e "Adicionar N". Adicionar entra na área num só passo do desfazer.

## Escolhas de Claude

| Decisão | Motivo |
| --- | --- |
| As cores da raridade são uma constante em `UiPalette` (`RARITY_COLORS`, pelo slug) | `rarities` não tem cor no catálogo, e a cor só serve ao editor; mudar o catálogo seria uma migration para algo que só o F2 mostra |
| As letras das partes do dia usam `UiPalette.HUD_PHASE_COLORS` | São as cores que Explorar já usa para as partes do dia |
| A ordem dos cartões continua a da área, não pela chance | Ordenar pela chance faria o cartão pular enquanto o peso é digitado |
| O × fica na linha de cima do cartão e as etiquetas quebram linha | Assim o cartão cabe em 365 px, dentro da coluna do F2 |
| O `SpeciesPicker` (janela do Domador) continua como está | Ele escolhe um só, sem os dados da área; juntar os dois complicaria o simples |

## Como conferir

1. F2 → Jogo → Área numa ilha com áreas: a lista tem a barra de cada área; o quadro mostra a barra de chances, as 4 partes do dia e os avisos.
2. Mudar um Peso atualiza o % de todos os cartões sem perder o cursor; Ctrl+Z desfaz.
3. "+ Adicionar Ecobeasts": os filtros combinam, os que já estão na área aparecem apagados, a direita mostra quem está sob o mouse, e "Adicionar 3" põe os três com o Peso e o Nível do rodapé, desfeitos num só Ctrl+Z.
4. Uma área só com Ecobeasts da noite mostra a Manhã, a Tarde e o Final de tarde em vermelho.
