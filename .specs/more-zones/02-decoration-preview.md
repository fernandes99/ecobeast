# 02. A prévia das decorações novas

- **Status:** planejada
- **Depende de:** [nature-variety](../nature-variety/) (o traço das decorações)

## Contexto

Ver o [README](README.md#contexto). O dono quer ver todas as decorações novas e validar antes de elas entrarem no jogo. Esta fase só desenha e mostra: nada entra na folha do jogo, nas receitas nem no catálogo.

## Escopo

- O script que desenha os tipos novos da [tabela do README](README.md#as-decorações-novas).
- A arte das peças soltas novas: o casco do Naufrágio (fase 05) e as pedras gigantes do mar (fase 06).
- As prévias mandadas ao dono no chat, e as rodadas de ajuste até ele aprovar.

## Fora do escopo

- Gravar a arte em `decorations.png` ou nas folhas das peças (fase 03 em diante).

## Requisitos

- **RF-01:** `res://assets/terrain/make_zones.py` (Python com Pillow) desenha os tipos novos com o traço das decorações de hoje: o contorno, a luz de cima à esquerda, a sombra (12, 26, 18, 72), 4 variantes por tipo e a célula de 48×64 com o pé no ponto (24, 60). Ele reaproveita as funções de `make_nature.py` (`tree`, `blob`, `trunk`, `facet_rock`, `blades` e as outras) em vez de copiar.
- **RF-02:** Com `--preview <pasta>`, o script não toca em `decorations.png` e grava, na pasta dada (fora do repositório):
  - uma folha por grupo de zona, com as 4 variantes de cada tipo ampliadas 4 vezes pelo vizinho mais próximo, sobre o chão do bioma, e o nome do tipo embaixo;
  - uma cena de cada zona: 7 hexágonos do chão do bioma com as decorações sorteadas pela receita proposta da zona, ao lado de um hexágono da Comum do mesmo bioma, para comparar.
- **RF-03:** As árvores com fruta (`fruit_tree`, `yellow_fruit_tree`) e a árvore em flor (`blossom_tree`) partem das 4 variantes da `tree` de hoje, lidas da linha 0 de `decorations.png` (a arte dela não tem script), com as frutas ou as flores pintadas por cima da copa. A forma da copa fica a mesma, para o Pomar silvestre parecer a Planície.
- **RF-04:** O casco do Naufrágio e as pedras gigantes do mar são desenhados no tamanho de peça solta, como as pedras da [giant-rocks](../giant-rocks/), e vão na prévia com uma régua do tamanho do Domador ao lado. O casco é desenhado virado para um lado, para o espelho o virar para o outro.
- **RF-05:** As prévias vão para o dono em rodadas, um grupo por vez, nesta ordem: Planície (Pomar e Brejo), Boreal e Colina, Pedra e Montanha, Deserto e Neve, água (Recife, Recife fundo, Nenúfares), Naufrágio, pedras do mar. Cada rodada espera a resposta do dono antes da seguinte.
- **RF-06:** O dono aprova, pede ajuste ou recusa cada tipo. Um tipo recusado sai da tabela do README, e a receita da zona dele é refeita sem ele; uma zona que perde toda a arte nova volta para a conversa com o dono.
- **RF-07:** A tabela abaixo guarda o resultado, tipo por tipo, com a data do ok.

| Tipo | Situação |
| --- | --- |
| (preenchida durante a fase) | |

## Critérios de aceite

- [ ] Todo tipo novo e toda peça nova do README tem um ok do dono, um ajuste feito e aprovado ou uma recusa anotada na tabela.
- [ ] Rodar `make_zones.py --preview` duas vezes dá as mesmas imagens.
- [ ] `decorations.png` não muda nesta fase.

## Desenho técnico

- `res://assets/terrain/make_zones.py`, importando de `make_nature.py` (e de `make_sea.py` para a água).
- As prévias numa pasta temporária, mandadas pelo chat; só o script e esta spec entram no commit.

## Tarefas

- [ ] O script com o modo `--preview`.
- [ ] As 7 rodadas de prévia, com os ajustes.
- [ ] A tabela de resultado preenchida.
