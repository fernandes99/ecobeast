# 09. A busca nas listas, com Ctrl+F

- **Status:** concluída em 2026-12-12; falta o dono conferir no F1
- **Depende de:** [06-species-list](06-species-list.md) (as setas ↑ ↓ na lista)

## Contexto

Em 2026-12-12, o dono pediu: "coloque o ctrl + F para busca nas telas do f1 principalmente nas técnicas". A aba Técnicas já passa de 130 linhas, e achar uma Técnica pedia rolar a lista inteira.

## Escopo

- Um campo de busca no alto da lista de toda aba de lista e detalhe (`ListDetail`): Ecobeasts, Técnicas, Elementos, Biomas, Itens, Traços e Estados.
- O Ctrl+F na janela do F1 põe o cursor no campo da aba aberta.

## Fora do escopo

- Buscar dentro do detalhe ou nas abas sem lista (Resumo, Temperamentos e Geral).
- Filtros por Elemento, categoria ou papel em botões: a busca por texto já acha pelo nome do Elemento.

## Requisitos

- **RF-01:** O `ListDetail` ganha o campo de busca no alto da lista, antes dos botões da aba (Nova Técnica, Tabela de efetividade), com o texto "Buscar (Ctrl+F)" e o botão de limpar. Cada letra digitada esconde as linhas que não batem; as setas ↑ ↓ andam só pelas que ficaram.
- **RF-02:** Uma linha bate quando cada palavra da busca aparece no nome dela ou nas palavras extras da linha (`Row.keywords`), sem diferença de maiúscula e acento ("agua" acha "Água").
- **RF-03:** As palavras extras de cada aba:
  - **Técnicas:** o slug, o Elemento e a categoria ("fogo" lista as Técnicas de Fogo; "fogo esp" as de Fogo especiais);
  - **Ecobeasts:** o slug e os Elementos;
  - **Itens:** o slug e a categoria;
  - **Estados:** o slug, e "marca" nas marcas no chão;
  - **Elementos, Biomas e Traços:** o slug.
- **RF-04:** O Ctrl+F, em qualquer ponto da janela do F1, abre a aba no campo dela e seleciona o texto que já está lá. Numa aba sem lista, não faz nada.
- **RF-05:** Com o cursor no campo, o Enter abre a primeira linha que ficou (se a aberta sumiu da lista), as setas ↑ ↓ trocam a linha sem sair do campo, e o Esc limpa a busca; com o campo vazio, o Esc tira o cursor dele.
- **RF-06:** Sem nenhuma linha que bata, a lista mostra "Nada encontrado." A busca continua valendo quando a lista é refeita (ao salvar uma Técnica).

## Critérios de aceite

- [x] Na aba Técnicas, "garra" deixa só as Técnicas com "Garra" no nome, e "fogo" só as de Fogo.
- [x] "agua" acha as linhas com "Água", e uma busca sem resultado mostra "Nada encontrado."
- [x] O Ctrl+F põe o cursor no campo da aba aberta, e o Esc limpa.
- [ ] O dono confere no F1, nas Técnicas e nos Ecobeasts.

## Arquivos

- `client/tools/content_viewer/list_detail.gd`: o campo, o filtro, o `Row.keywords` e o `focus_search()`.
- `client/tools/content_viewer/content_viewer.gd`: o Ctrl+F.
- `skills_tab.gd`, `species_tab.gd`, `items_tab.gd`, `statuses_tab.gd`, `elements_tab.gd`, `biomes_tab.gd` e `traits_tab.gd`: as palavras extras.
