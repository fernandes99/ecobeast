# kidzen-line

Uma linha nova de três formas, a cabra montesa meditadora: o **Kidzen** e o **Mantrock** (Psíquico) e a **Summitra** (Psíquico/Terra). É a primeira linha que começa em Psíquico, o primeiro Suporte Protetor e o primeiro Ecobeast pensado para a Montanha. O Kidzen e o Mantrock são Incomuns, e a Summitra é Rara.

## Contexto

Em 2026-11-28, o dono pediu o próximo Ecobeast. A skill `catalog-balance` mostrou:

- Psíquico é o único Elemento que nunca começa uma linha. Ele só aparece como 2º, no Echofrost, no Noclume e na Galafly, e não tem nenhuma Técnica Física.
- Nenhuma forma final é Suporte Protetor ([creature-roles](../creature-roles/README.md#os-papéis-de-hoje)), e o Suporte tem 2 de 20 formas finais, contra o alvo de 15%.
- A Montanha tem a menor soma de taxas entre os biomas de terra (95), sem nenhuma linha que nasça principalmente nela.
- O Terra começa uma linha só (o Clod).

Claude recomendou primeiro uma água-viva Psíquica, e o dono não gostou. Depois, Claude propôs 6 animais Psíquicos (capivara, cabra montesa, elefante, polvo, camaleão e bicho-preguiça), e o dono escolheu a cabra montesa. Em seguida, ele mandou a imagem da linha, gerada numa IA, guardada em `art-source/kidzen/line.webp`, com fundo branco e as três formas da esquerda para a direita:

- **Kidzen:** o cabrito sentado de pernas cruzadas, meditando com um olho fechado e o outro espiando, de pelo bege e marrom, com os chifres curvos em caracol, as orelhas caídas, a gola creme, a marca lilás na testa e uma pedrinha e os traços lilases flutuando em volta.
- **Mantrock:** a cabra jovem de pé, de olhar sério e olho violeta, com os chifres curvados para trás, a gola creme, as pedras grudadas nas patas e várias pedras flutuando com os traços lilases.
- **Summitra:** a cabra adulta de olhos violeta abertos e queixo erguido, sobre uma laje de pedra, com os chifres longos em arco, a juba creme, a gola dourada com a gema lilás, as faixas douradas nas patas, as placas de pedra no corpo e o anel de pedras e de runas lilases atrás.

Em 2026-12-08, o dono mandou a imagem da linha de novo, com a Summitra de olhos abertos, e pediu para trocar só ela. A imagem fica em `art-source/kidzen/line_v2.webp`, e o Kidzen e o Mantrock continuam vindo da `line.webp`.

## Objetivos

1. As espécies 51 a 53, com os Elementos, os atributos, os Traços, as duas evoluções, o learnset, os biomas, as zonas e as partes do dia.
2. Os `front.png`, recortados da imagem do dono, e os `face.png`.
3. As folhas `idle.png` e `walk.png` do mapa, pela skill `creature-sprites`.
4. As quatro Técnicas da [fase 2](02-summit-skills.md), que sustentam o papel. Uma delas é a primeira Técnica Física de Psíquico.

## Anti-objetivos

- Regra nova no motor da luta. As Técnicas usam o dano, o Atordoado e a mudança de atributo num aliado e num inimigo, que já existem.
- Um Traço novo que proteja os aliados vizinhos, porque pediria uma regra nova.

## Papel

Pela regra da [creature-roles](../creature-roles/README.md#regras-para-toda-linha-nova):

| | |
| --- | --- |
| **Papel principal** | Suporte Protetor |
| **Secundário** | Controlador Enfraquecedor (Olhar Teimoso) |
| **Segundo eixo** | físico (cobre a Defesa), médio (Velocidade 85 na Summitra) |
| **Atributos** | (HP 95 + Def 110) / 2 = 102,5, ou seja, 27,5 acima do maior ataque (75) |
| **Traço** | Casca Dura: não recebe golpes críticos. Fica firme no lugar enquanto protege |
| **As 3 melhores Técnicas** | Aura Serena (sobe muito a Def. Especial e um pouco a Defesa de um aliado), Mantra Firme (sobe muito a Defesa de um aliado) e Olhar Teimoso (baixa o Ataque e o Ataque Especial de um inimigo) |

Do learnset da Summitra, 5 de 9 Técnicas são de Suporte (55%), acima dos 40% da regra.

## A criatura

Uma cabra montesa de chifres em espiral, que medita nas pedras do alto do penhasco.

- **Kidzen:** o cabritinho de pelo creme, com os chifres em botão e uma mancha lilás na testa. Fica de olhos fechados fingindo meditar como os mais velhos, mas espia com um olho só e não aguenta ficar parado por muito tempo.
- **Mantrock:** a cabra jovem, com os chifres já curvados e a barbicha. Tem algumas pedrinhas flutuando em volta dos chifres. É teimosa: quando decide ficar na frente de um aliado, não sai dali por nada.
- **Summitra:** a cabra adulta, com os chifres longos em espiral e a pelagem longa e clara com as marcas lilás. Tem um anel de pedras flutuando atrás da cabeça, que vira escudo para quem está perto. Fala pouco e não se apressa, e quem fica do lado dela se sente seguro.

O temperamento muda na evolução: do filhote impaciente que imita os mais velhos ao mestre sereno do cume. Nenhum Ecobeast de hoje é estoico. A Pouchmend é rabugenta, a Galafly é festeira e o Glimshell é sonolento.

## Decisões

Do dono, em 2026-11-28:

| Decisão | Motivo |
| --- | --- |
| Uma linha que começa em Psíquico | Ele pediu "mais ideias para psiquico" |
| A cabra montesa meditadora | "vamos com a cabra montesa" |
| A arte da imagem dele | "Bora fazer dele, já tenho a arte aqui" |
| O Kidzen e o Mantrock Incomuns e a Summitra Rara | "kidzen e mantrock será incomum e o summitra é raro" |

Escolhas de Claude (_a revisar_; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Os nomes Kidzen, Mantrock e Summitra | Kid (cabrito) + zen, mantra + rock e summit (cume) + mantra. Não são palavras em português e se entendem em qualquer país |
| Três formas, Psíquico, Psíquico e Psíquico/Terra | Uma linha Psíquica pura até a final, que ganha o Terra das pedras flutuando |
| Totais 300, 400 e 520, com o HP e a Defesa altos e a Velocidade média | Um Suporte que aguenta o lado físico, ao contrário da Galafly, que aguenta o especial |
| Crescimento Médio, XP 52, 138 e 220 | Como o Budflit, a outra linha de Suporte de três formas |
| Captura 55, 35 e 15, o Kidzen com 25 na Montanha e 15 na Pedra e a Summitra com 2 e 1 | A escala por raridade da [game-data/09](../game-data/09-rarity-rates.md), Incomum no Kidzen e no Mantrock e Raro na Summitra; o dono mandou ajustar ("Sim, ajuste") e depois alinhar à escala ("Sim, alinhe") |
| As evoluções nos níveis 16 e 34 | Um pouco depois do Budflit, para o Suporte da Montanha chegar no meio do jogo |
| Casca Dura (4) no slot 1 e Brisa Ligeira (6) oculto no slot 3 | Firme no lugar, com o vento do alto da montanha no oculto |
| Nasce na Montanha e na Pedra (o Kidzen com 25 e 15), o dobro no Rochedo, de Manhã, de Tarde e no Final de tarde | Medita ao sol no alto. Fecha a Montanha e a Pedra, e à Noite ela dorme |
| A altura de 0,5 m, 0,9 m e 1,4 m e o peso de 8 kg, 35 kg e 90 kg | Do cabritinho de colo à cabra adulta, maior que o Domador de chifre |

## Fora do escopo

- As folhas da luta (`battle/`) e o `call.wav`.
- Os ícones, os efeitos e os sons das Técnicas novas.
- Pôr a linha nas áreas das ilhas, que o dono faz pelo F2.
- Uma Técnica de área que proteja todos os aliados de uma vez, que pediria conferir o alvo no motor.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-kidzen-line](01-kidzen-line.md) | As três espécies, os `front.png`, os `face.png` e as folhas do mapa | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-summit-skills](02-summit-skills.md) | Quatro Técnicas novas nos learnsets | concluída (aprovada pelo dono em 2026-12-05) |
