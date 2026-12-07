# 02. O Vínculo no jogo

- **Status:** não começada
- **Depende de:** [01-bond-rules](01-bond-rules.md), [creature-details](../creature-details/README.md) (o detalhe do Ecobeast) e [held-items/02](../held-items/02-held-screen.md) (os equipáveis no jogo)

## Contexto

Ver o [README](README.md). A regra está toda no servidor ([01](01-bond-rules.md)). O cliente mostra o Vínculo que o `/v1/me` manda (o `CreatureInstance` já lê o `bond`) e o Pingente como equipável.

## Requisitos

- **RF-01:** O detalhe do Ecobeast (`creature_details`) ganha uma linha "Vínculo" igual à da tela da Equipe (`team_showcase.gd`): o coração, a palavra "Vínculo", a porcentagem (`bond / 255`, arredondada) e a barra, nas cores `UiPalette.HUD_BOND` e `HUD_TRACK`. O desenho do coração e da barra vira uma peça só, usada pelas duas telas, para não ficar duplicado.
- **RF-02:** Antes de mudar o detalhe, Claude manda ao dono uma prévia renderizada e só aplica depois do ok.
- **RF-03:** O `Item` lê `bond_boost`, e o `can_hold()` fica verdadeiro com ele. O `catalog_schema.gd` já tem a coluna desde a [01](01-bond-rules.md).
- **RF-04:** O ícone `assets/items/affection_pendant.png`, de 32×32, no padrão do [item-icons](../item-icons/README.md), gerado no PixelLab e acabado pelo `assets/items/tidy.py`, como os da Fita e da Seiva. Antes de gerar, Claude passa ao dono o custo em gerações e espera o ok.
- **RF-05:** Nada muda na tela do fim da luta nem na evolução: a oferta de evolução por Vínculo chega pelo mesmo caminho da evolução por nível.

## Critérios de aceite

- [ ] O catálogo abre sem erro no `CatalogValidator`, com o item 21.
- [ ] No detalhe, a linha "Vínculo" mostra a mesma porcentagem e a mesma barra da Equipe.
- [ ] Na Loja, o Pingente do Afeto está nos Equipáveis, com o ícone; no detalhe, ele aparece no painel de equipar.
- [ ] Depois de uma luta vencida, a porcentagem do Ecobeast que lutou sobe na Equipe e no detalhe.
- [ ] Um Hushling com Vínculo 220 que sobe de nível recebe a oferta de evolução.
- [ ] O projeto abre sem erros nem avisos de script novos.
- [ ] O dono aprovou a prévia.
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

- [ ] O `Item` com `bond_boost`.
- [ ] A prévia da linha "Vínculo" no detalhe, e o ok do dono.
- [ ] A peça compartilhada e a linha no detalhe.
- [ ] O custo do ícone, o ok do dono, a geração e a escolha do candidato.
- [ ] O `SYSTEMS.md`.
