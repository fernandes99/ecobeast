# tamer-looks

Mais opções de aparência para o Domador e os NPCs pessoas, no guarda-roupa provisório gerado pelo `make_wardrobe.gd`.

## Contexto

Em 2026-11-24, o dono pediu: "Vamos agora melhorar as aparências do personagem. Vamos começar pelo rosto. Hoje temos 2 rostos, crie mais 3." O rosto é uma peça do lugar `face` (`appearance_parts`), sem paleta, desenhada por código sobre o template da Eris Esra, no adulto e na criança.

## Objetivos

1. Mais rostos para escolher na tela Aparência e no botão Aparência da ferramenta NPC do F2.
2. As outras partes da aparência, uma de cada vez, nas próximas fases.

## Anti-objetivos

- O jeito de montar o Domador não muda: corpo, peças em camadas e as cores-chave trocadas pela paleta.
- As peças de antes não mudam, pixel a pixel.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| A partir da fase 2, as peças novas só têm a folha de adulto, e a criança não as mostra | Pedido do dono |
| Na fase 7, as 2 cores novas de cada paleta (o brilho e a sombra funda) são calculadas no jogo, sem colunas novas no banco | Dá para ver a arte nova sem migration; se o dono quiser escolhê-las, viram colunas de `palettes` |
| Uma peça ou um corpo editado à mão entra no `assets/tamer/hand_drawn.json`, que o `make_wardrobe.gd` lê e deixa de gravar (a fase 4 começou com a lista `HAND_DRAWN` no script; a fase 5 a trocou pelo arquivo, que o F6 escreve) | O script gera todas as peças de uma vez e apagaria a edição |
| A Saia longa é só do corpo Feminino, como a Saia | Segue a regra da peça que já existe; o dono a libera pelo painel se quiser |
| Os rostos novos se chamam "Rosto 3" a "Rosto 7", como os de antes | A tela Aparência mostra a miniatura, e os nomes seguem os que já existem |
| Na fase 8, o rosto usa as paletas de cabelo, sem um tipo novo | O bigode e a sobrancelha combinam com o cabelo, e as cores de cabelo também servem para os olhos depois |
| Os 3 primeiros rostos são os olhos brilhantes, as sardas e os olhos semicerrados; os 2 seguintes, os olhos fechados de alegria (arco e ^) da imagem do dono | Cada um muda o rosto de um jeito que se lê em 25 pixels de altura, e também na criança |
| Na fase 10, o Andando é só dos NPCs que passeiam devagar; o jogador, a 130 px/s, continua correndo | No ritmo do Andando, o passo do jogador deslizaria no chão |
| Na fase 10, o tipo da peça no Andando sai da medida no Parado, sem uma lista de peças | O dono quer mandar só o Parado de uma peça nova |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-faces](01-faces.md) | Os rostos 3 a 7 | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-bottoms](02-bottoms.md) | A Saia longa, a Calça capri e a Calça boca de sino | concluída; as 3 saíram na fase 6 |
| 3 | [03-shoes](03-shoes.md) | O Tênis e a Bota sem o pixel faltando, a Galocha e o Sapato | concluída (falta aplicar a migration) |
| 4 | [04-pants-run](04-pants-run.md) | A Calça certa na corrida e a lista `HAND_DRAWN` das peças editadas à mão | concluída (aprovada pelo dono em 2026-12-05) |
| 5 | [05-wardrobe-editor](05-wardrobe-editor.md) | O editor de roupas no F6, pixel a pixel, com o salvar por peça ([plano](05-wardrobe-editor-plan.md)) | concluída (aprovada pelo dono em 2026-12-05) |
| 6 | [06-fewer-parts](06-fewer-parts.md) | Saem o cabelo Comprido, a Jaqueta, a Regata, a Saia longa, a Calça capri e a Calça boca de sino | concluída (falta aplicar a migration) |
| 7 | [07-pixellab-wardrobe](07-pixellab-wardrobe.md) | O corpo, o Curto, a Camiseta e a Calça do PixelLab, em quadros de 48 e 6 cinzas-chave, com o Parado que respira e o Correndo do PixelLab, o Rosto 1 com os olhos desenhados à parte e as outras peças de adulto no backup | concluída (aprovada pelo dono em 2026-12-05) |
| 8 | [08-face-color](08-face-color.md) | O Velho e o Velho de bigode, e a cor do rosto (as paletas de cabelo nas cinzas-chave do rosto) | concluída (aprovada pelo dono em 2026-12-05) |
| 9 | [09-expressive-faces](09-expressive-faces.md) | Os Olhos coloridos, os Olhos com cílios, o Bravo, a Piscadinha e os Óculos | concluída (aprovada pelo dono em 2026-12-05) |
| 10 | [10-walk](10-walk.md) | O Andando do corpo e de todas as peças de adulto, pelo `walk_from_idle.py` a partir do Parado, e os NPCs andando | concluída (conferida pelo dono em 2026-12-08) |
