# 02. O Vínculo no jogo

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [01-bond-rules](01-bond-rules.md), [creature-details](../creature-details/README.md) (o detalhe do Ecobeast) e [held-items/02](../held-items/02-held-screen.md) (os equipáveis no jogo)

## Contexto

Ver o [README](README.md). A regra está toda no servidor ([01](01-bond-rules.md)). O cliente mostra o Vínculo que o `/v1/me` manda (o `CreatureInstance` já lê o `bond`) e o Pingente como equipável.

## Requisitos

- **RF-01:** O detalhe do Ecobeast (`creature_details`) mostra a linha "Vínculo". _Já estava pronta ao implementar esta fase: o detalhe azul da [creature-details/04](../creature-details/04-blue-details.md), aprovado pelo dono, trouxe no `CreatureHeroCard` a grade do XP, do HP e do Vínculo, com o coração, a palavra, a barra em `UiPalette.HUD_BOND` e o número `bond/255` (a Equipe mostra a porcentagem). Nada mudou no detalhe; se o dono quiser a porcentagem também ali, é uma troca de texto._
- **RF-02:** Sem mudança no detalhe, a prévia não foi necessária.
- **RF-03:** O `Item` lê `bond_boost`, e o `can_hold()` fica verdadeiro com ele. O `catalog_schema.gd` já tem a coluna desde a [01](01-bond-rules.md).
- **RF-04:** O ícone `assets/items/affection_pendant.png`, de 32×32, no padrão do [item-icons](../item-icons/README.md), gerado no PixelLab e acabado pelo `assets/items/tidy.py`, como os da Fita e da Seiva. Antes de gerar, Claude passa ao dono o custo em gerações e espera o ok.
- **RF-05:** Nada muda na tela do fim da luta nem na evolução: a oferta de evolução por Vínculo chega pelo mesmo caminho da evolução por nível.

## Critérios de aceite

- [x] O catálogo abre sem erro no `CatalogValidator`, com o item 21.
- [x] No detalhe, a linha "Vínculo" mostra o Vínculo e a barra (como número `bond/255`; a Equipe mostra a porcentagem).
- [ ] Na Loja, o Pingente do Afeto está nos Equipáveis, com o ícone; no detalhe, ele aparece no painel de equipar.
- [ ] Depois de uma luta vencida, a porcentagem do Ecobeast que lutou sobe na Equipe e no detalhe.
- [ ] Um Hushling com Vínculo 220 que sobe de nível recebe a oferta de evolução.
- [x] O projeto abre sem erros nem avisos de script novos.
- [x] O dono aprovou a prévia (não houve, porque o detalhe não mudou).
- [ ] O dono confere no jogo.

## Desenho técnico

- `domain/models/item.gd`: `bond_boost` e o `can_hold()`.
- Uma peça em `ui/components/` (ou em `screens/team/`, se só as duas telas a usarem) com o coração, a palavra, a porcentagem e a barra, tirada do `team_showcase.gd`.
- `screens/creature_details/`: a linha "Vínculo", no estilo da tela.
- O PNG do Pingente.
- `client/SYSTEMS.md`: o Vínculo na Equipe e no detalhe.

## Verificação

- `godot --headless --path client --editor --quit` e `godot --headless -d --path client --quit-after 60`, comparando os avisos com os de antes.

## Tarefas

- [x] O `Item` com `bond_boost`.
- [x] A linha "Vínculo" no detalhe (já existia).
- [x] O custo do ícone, o ok do dono, a geração e a escolha do candidato.
- [x] O `SYSTEMS.md`.

## Notas da implementação

- **O ícone vem do PixelLab** (2026-12-09, com o ok do dono para as 10 gerações): uma chamada de `create_1_direction_object` em 32×32 com 8 ícones atuais de referência e `max_colors` 16 deu 64 candidatos do coração-pingente; o dono escolheu o 12 (o coração rosa no aro dourado com asinhas e a argola), guardado na conta com a etiqueta `ecobeast-item-icons` e acabado pelo `tidy.py`.
