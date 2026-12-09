# bond

O Vínculo entre o Domador e cada Ecobeast (`creature_instances.bond`, de 0 a 255) passa a mudar com o jogo: sobe com as vitórias e os níveis e cai quando o Ecobeast desmaia. A evolução por Vínculo passa a valer, o que destrava o Hushling e o Snekit, e a categoria Equipáveis ganha um item que acelera o Vínculo.

- **Status:** em andamento (fase 01 concluída; na 02, falta o ícone do Pingente)

## Contexto

O GDD já prevê o Vínculo ("Amizade; pode gatilhar evolução") e a evolução por ele ("Bond ≥ 220 ao subir de nível"), marcada para depois do lançamento. Em 2026-11-20, o dono pediu que a serpente da [snekit-line](../snekit-line/README.md) evolua "através da amizade com o treinador + level (32)". Em 2026-12-06, ao pedir os [held-items](../held-items/README.md), pediu um item de "+5% de Vínculo", que ficou para cá.

O simulador de referência não tem amizade: lá a evolução só olha o nível (`.claude/skills/reference-simulator/references/findings.md`). Então a regra do Vínculo é toda do Ecobeast.

**Como está hoje:**

- Todo Ecobeast nasce com Vínculo 70 (`START_BOND` em `server/src/domain/rules/creature-factory.ts`), e nada o faz subir ou descer. No banco, os 205 Ecobeasts estão com 70.
- Só dois caminhos criam um Ecobeast do jogador: a captura (`battle-records.service.ts`) e o inicial (`player.service.ts`). Os dois usam o `createCreature`.
- O `evolutionOffer`, em `server/src/domain/progression/evolution.ts`, só aceita os gatilhos `level` e `time_of_day`, e só para quem subiu de nível. Quem o chama é o `planVictory` do `progression.service.ts`, a partir do `progressTeam` do fim da luta, que só roda na vitória.
- O catálogo tem o gatilho 3 (`bond`) e duas regras com ele: a 48 (Hushling para Echofrost, Vínculo 220, sem nível) e a 56 (Snekit para Venomaw, nível 32 e Vínculo 220). Hoje as duas nunca valem.
- A tela da Equipe (`client/screens/team/team_showcase.gd`) já mostra o Vínculo: um coração, a palavra "Vínculo", a porcentagem (`bond / 255`) e uma barra. O detalhe do Ecobeast não mostra.
- A categoria 5 (Equipáveis) tem os itens 19 e 20. O próximo id livre de `items` é o 21.

## Objetivos

1. O Vínculo sobe com as vitórias e os níveis, e cai quando o Ecobeast desmaia.
2. O capturado começa com um Vínculo sorteado, e o inicial começa mais alto.
3. A evolução por Vínculo vale, com a mesma oferta da evolução por nível.
4. O Vínculo aparece no detalhe do Ecobeast, igual à Equipe.
5. O Pingente do Afeto, um item equipável que aumenta cada ganho de Vínculo.

## Anti-objetivos

- Punir o jogador por guardar um Ecobeast no Santuário.
- Um aviso de Vínculo na tela do fim da luta.
- Um item de Vínculo que, por arredondamento, não faz nada.

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| Sobe +3 por vitória em que ele lutou, +1 por vitória em que estava na equipe sem lutar e +2 por nível subido, até 255 | A proposta de Claude ("Sim, essa"). De 70 a 220 são umas 35 vitórias lutando. No Snekit, quem segura a evolução é o nível 32 |
| Desmaiar numa luta tira 5, até 0, e quem desmaiou não ganha o bônus da vitória daquela luta. Perder a luta e ficar no Santuário não tiram nada | Proposta de Claude: recompensa quem cuida da equipe sem punir quem guarda um Ecobeast |
| O inicial começa com 120; o capturado, com um número sorteado de 40 a 120 | Pedido do dono |
| No detalhe do Ecobeast, uma linha "Vínculo" igual à da Equipe (coração, porcentagem e barra). Nada no fim da luta | Proposta de Claude: o mesmo visual nos dois lugares, sem encher a tela de resultado |
| A evolução por Vínculo vale ao subir de nível, com Vínculo ≥ `min_bond` e, se a regra tiver `min_level`, nível ≥ `min_level`. O Vínculo usado é o de depois da luta | O GDD diz "ao subir de nível", e o dono aprovou nível 32 mais Vínculo para o Snekit |
| O item é o Pingente do Afeto: +1 em cada ganho de Vínculo (não muda a perda), 1.500 moedas | 5% de um ganho de 3 arredonda para zero; +1 o jogador sente, sem quebrar a curva (umas 27 vitórias em vez de 35) |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Os capturados que já existem ficam com o Vínculo de hoje (70), sem sorteio | Não mexer no que o jogador já tem, a não ser no inicial |
| O inicial de cada Domador que já existe sobe para 120: o Ecobeast mais antigo dele (`caught_at`), se ainda tiver 70 | O banco não marca qual é o inicial, e ele foi o primeiro que cada Domador recebeu |
| Conta como vitória só o resultado `victory`. A captura (`captured`) e a fuga (`fled`) não dão o bônus da vitória, mas o desmaio nelas tira os 5 | Segue o XP, que também só vem na vitória |
| "Lutou" é ter enfrentado algum inimigo (estar no `foughtBy` de algum deles); "na equipe sem lutar" é estar no time da luta sem ter lutado nem desmaiado | É a mesma marca que divide o XP |
| O desmaio tira 5 uma vez por luta, mesmo se ele cair mais de uma vez. O +2 por nível vale mesmo para quem desmaiou | O nível veio do XP que ele ganhou antes de cair |
| Nada muda na luta de teste (`noRewards`), no modo deus do F3 (`godMode`) nem no competitivo, dos dois lados | São lutas sem recompensa, ou Ecobeasts de outro jogador; a luta competitiva já não grava HP nem XP do time do jogador |
| O +1 de quem estava no time sem lutar só vale para quem terminou de pé: quem já entrou desmaiado e não lutou não ganha nada | Ele não participou da luta |
| O sorteio do capturado é uniforme, de 40 a 120 com as duas pontas, no servidor | Pedido do dono, com o servidor como autoridade |
| O Pingente do Afeto é o item 21, `affection_pendant`, na coluna nova `items.bond_boost` (os pontos somados em cada ganho) | O padrão do `xp_boost` e do `end_turn_heal`: um item novo com esse efeito é só uma linha no painel |
| O ícone do Pingente vem do PixelLab, com o custo passado ao dono antes | Como os ícones da Fita e da Seiva |

## Fora do escopo

- O Vínculo mudar por outras fontes: curar no Refúgio, andar na exploração, Treino.
- Uma frase que muda com a faixa do Vínculo.
- O Vínculo nos selvagens e nos Domadores NPC (eles não guardam Vínculo).
- A Afinidade da [skill-tree](../skill-tree/README.md), que vai multiplicar o ganho: fica para ela, sobre a regra desta iniciativa.
- A evolução por Vínculo de quem está no nível 100: ele não sobe mais de nível, então não evolui. Nenhuma regra de hoje chega lá.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-bond-rules](01-bond-rules.md) | O servidor: o ganho e a perda no fim da luta, o começo sorteado e o do inicial, a evolução por Vínculo e o Pingente do Afeto | concluída |
| [02-bond-screen](02-bond-screen.md) | O jogo: a linha "Vínculo" no detalhe, o Pingente como equipável e o ícone dele | em andamento (a linha já existia; falta o ícone, que espera o ok do dono para as 10 gerações do PixelLab) |
