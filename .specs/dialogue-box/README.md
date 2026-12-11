# dialogue-box

A caixa de fala fora da luta fica maior e mais fácil de ler: letra grande, o nome de quem fala numa plaquinha em cima da caixa e a seta de "continua" no canto.

- **Status:** em andamento
- **Depende de:** [dialogue-voices](../dialogue-voices/), [story](../story/), [island-npcs](../island-npcs/)

## Contexto

Em 2026-12-11, o dono pediu: "Bora melhorar a caixa de dialogo, ta muito pequena as letras, podemos reformular ela? (menos na luta, durante a luta ta ok)". A caixa (`TamerGreetingPanel`) escrevia em 24 px numa tela de 720 de largura, com o balão de fala à esquerda e o nome de quem fala colado no texto ("Mestra Ilda: …"). Ela é a mesma em Explorar, nas salas, na chegada do Hub, na apresentação de Explorar e na prévia da voz do F2.

## Abordagens consideradas

| Abordagem | Troca | Escolha |
| --- | --- | --- |
| **A, azul da luta** | O mesmo azul dos painéis da luta, o jogo com uma cara só | **escolhida pelo dono** |
| B, clara | Fundo creme e texto escuro, o maior contraste, a caixa clássica de RPG | descartada |

O dono viu as duas numa prévia renderizada no Godot, ao lado da caixa de hoje, e escolheu a A.

Depois, ele achou os botões de escolha "bem ruins" ao lado da caixa nova (22 px, fonte fina) e viu outra prévia:

| Abordagem | Troca | Escolha |
| --- | --- | --- |
| A, botões grandes | Os botões azuis de hoje com letra de 30 px em negrito e 84 px de altura | descartada |
| **B, menu de RPG** | As opções juntas num painel como a caixa, à direita, com a setinha dourada e o texto à esquerda | **escolhida pelo dono** |

## Objetivos

1. O texto da fala em 34 px, em negrito com contorno, lido sem esforço no celular.
2. O nome de quem fala numa plaquinha sobre a borda de cima, fora do texto; a narração não tem plaquinha.
3. A caixa com altura mínima fixa, para não pular de tamanho entre uma fala e outra.

## Antiobjetivos

- Mudar a caixa da luta (o registro da `BoardBattleScreen`).
- A plaquinha cobrir os botões de escolha logo acima da caixa.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| O nome chega por um parâmetro novo, `say(texto, voz, nome)`, e não lido do "Nome: " do texto | Uma fala pode ter dois-pontos no meio |
| O espaço da plaquinha fica dentro da caixa, com a borda desenhada mais abaixo (`expand_margin_top` negativo) | A plaquinha não invade o que está em cima, como as escolhas |
| As cores e o estilo ficam no `BattleTheme` (`DIALOG` e `NAME_TAG`) | São as mesmas da luta, sem cor nova |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-bigger-box](01-bigger-box.md) | A caixa nova e o nome separado nas chamadas | em andamento |
| 2 | [02-choice-menu](02-choice-menu.md) | As escolhas num menu como a caixa | em andamento |
