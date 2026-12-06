# 04. A fonte Figtree

- **Status:** concluída (aprovada pelo dono em 2026-12-06)
- **Depende de:** [01-dark-theme](01-dark-theme.md)
- **Substitui:** a Nunito da fase 01

## Contexto

Em 2026-12-06, o dono quis "explorar novas fontes" e pediu para testar três, uma delas a Figtree, a fonte do Figma do Hub. Ele viu uma prévia renderizada no Godot com a Nunito de hoje, a Figtree, a Fredoka e a Lilita One, nos textos da Home (o nome, o nível, as moedas, um Ecobeast, um botão e um texto corrido), e escolheu a Figtree.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A Figtree substitui a Nunito no jogo inteiro | Escolhida entre quatro na prévia |

## Escolhas de Claude (_a revisar_)

- **Os mesmos três pesos:** regular (400), negrito (700) e o "Black" (900), com os mesmos papéis de antes. A Figtree variável vai de 300 a 900.
- **A Nunito sai do projeto:** nada mais a usa.

## Requisitos

- **RF-01 (o arquivo):** `res://ui/theme/fonts/Figtree-Variable.ttf`, do repositório do Google Fonts (`ofl/figtree/Figtree[wght].ttf`), com a licença OFL dela em `OFL.txt`.
- **RF-02 (os pesos):** `figtree_regular.tres`, `figtree_bold.tres` e `figtree_black.tres`, `FontVariation`s de peso 400, 700 e 900, no lugar das `nunito_*.tres`. O tema (`main_theme.tres`) e os scripts que carregam a fonte direto passam a usá-las.
- **RF-03 (o que sai):** o `Nunito-Variable.ttf` e as `nunito_*.tres`.

## Critérios de aceite

- [x] Nenhum arquivo do cliente cita a Nunito.
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo.

## Arquivos

- `client/ui/theme/fonts/`: a fonte, a licença e as três `FontVariation`s.
- `client/ui/theme/main_theme.tres` e os scripts com `preload` da fonte.
