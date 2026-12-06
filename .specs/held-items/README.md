# held-items

Os itens equipáveis: cada Ecobeast pode segurar 1 item, que age sozinho enquanto ele estiver com o item. Começa com 2 itens na Loja: um que dá mais XP e um que cura um pouco no fim de cada vez dele na luta.

## Contexto

Em 2026-12-06, o dono pediu: "os ecobeast vão poder equipar itens também", com 3 itens para começar: +5% de XP, +5% de Vínculo e 1/16 da vida recuperado no fim de cada turno. O motivo, nas palavras dele: "para dar mais estratégia nas lutas e na progressão".

O item de Vínculo ficou para a iniciativa [bond](../bond/README.md), por decisão do dono: hoje o Vínculo não muda (todo Ecobeast nasce com 70 e fica assim), e um item que multiplica um ganho que não existe seria vendido sem fazer nada.

O que já existe e os itens equipáveis usam:

- A coluna `creature_instances.held_item_id`, criada na migration `init` com `CHECK (held_item_id IS NULL)` e a nota "FK futura: items". O `/v1/me` já manda `held_item_id` em cada Ecobeast, e o `CreatureInstance` do cliente já lê o campo.
- A cura do Brotando no fim da vez de quem tem o efeito (`applySproutHeal`, em `server/src/domain/battle/status.ts`), chamada pelo `endVez` do `board-engine.ts` logo depois do dano de status.
- O XP da luta: cada inimigo derrubado dá XP, dividido entre quem lutou contra ele (`awardXp`, em `server/src/domain/battle/experience.ts`).
- O padrão das [Frutas](../berries/README.md): o efeito do item é uma coluna da tabela `items` (`capture_boost`), nula nos itens que não têm o efeito.
- A luta lê a equipe por `toCombatant` (`server/src/battle/battle.mapper.ts`), também para o time do outro Domador no competitivo.

## Objetivos

1. Equipar, trocar e tirar o item de um Ecobeast, fora da luta, pelo detalhe do Ecobeast.
2. A categoria nova "Equipáveis" na Loja, com 2 itens.
3. Fita do Aprendiz: +5% no XP que o Ecobeast ganha na luta.
4. Seiva Restauradora: 1/16 do HP máximo no fim de cada vez dele na luta.
5. O item à vista: no detalhe, na equipe e na linha do histórico da luta quando ele age.

## Anti-objetivos

- Trocar de item no meio da luta.
- Um Ecobeast com mais de um item.
- Itens equipáveis que precisam de código novo a cada item: um item novo com um efeito que já existe é só uma linha no painel.

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| Os Ecobeasts podem segurar itens | "Para dar mais estratégia nas lutas e na progressão" |
| +5% de XP e 1/16 da vida no fim da vez | Pedido do dono |
| O item de +5% de Vínculo fica para a [bond](../bond/README.md) | Hoje o Vínculo não muda. Lá, decidir também se o bônus é em porcentagem ou em pontos: 5% de um ganho de 3 arredonda para zero |
| O desenho deste README e das fases | Aprovado pelo dono ("Pode escrever") |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| 1 item por Ecobeast, no `held_item_id` que já existe | A coluna nasceu para isso |
| Equipar tira 1 item da Mochila, e tirar devolve. Trocar devolve o antigo | O item é um objeto só: não dá para equipar a mesma Fita em dois Ecobeasts |
| Só fora da luta, pelo detalhe do Ecobeast | A escolha do item faz parte de montar a equipe antes de lutar |
| O item fica com o Ecobeast no Santuário e na Evolução | O jogador não perde o item por guardar ou evoluir |
| Soltar um Ecobeast devolve o item para a Mochila | O jogador não perde o item por engano |
| Valem em toda luta do jogador: selvagem, Domador, Arena, Liga e competitivo | É o objetivo: estratégia nas lutas |
| No competitivo, o time do outro Domador também luta com os itens dele; o Domador sombra não tem item | O time do outro Domador é uma cópia de Ecobeasts de verdade, lida pelo mesmo `toCombatant` |
| Selvagens e Domadores NPC lutam sem item, por enquanto | Fica para depois, com a escolha de quais itens cada um teria |
| Categoria 5, `held`, "Equipáveis" | O próximo id livre de `item_categories` |
| Fita do Aprendiz (`apprentice_ribbon`, id 19): × 1,05 no XP, 1.500 moedas | O item é comprado uma vez e dura para sempre, então custa mais que as Esferas (100 a 600). O valor e o preço mudam pelo painel |
| Seiva Restauradora (`restoring_sap`, id 20): 1/16 do HP máximo, 2.000 moedas | Idem, um degrau acima por agir em toda vez |
| Uma coluna por efeito: `xp_boost` (multiplicador) e `end_turn_heal` (o divisor do HP máximo: 16 cura 1/16) | O padrão do `capture_boost` das Frutas |
| A cura acontece depois do dano de status e da cura do Brotando, com no mínimo 1 HP, e não age com o HP cheio nem com ele caído | Segue a cura do Brotando |
| O bônus de XP é sobre a parte de cada um, arredondado para baixo | O XP já é dividido entre quem lutou |
| Os 2 ícones desenhados por script, no padrão de 32×32 do `item-icons` | O PixelLab gasta gerações, e o dono aprova cada gasto. A troca fica para quando ele quiser |
| A cor da categoria é um dourado, `#E0B84A` | Separa das Sementes (ciano), da Cura (vermelho), da Missão (roxo) e das Frutas (laranja) |
| O visual do item no detalhe e na equipe passa por uma prévia renderizada antes de entrar no jogo | O dono pede prévia antes de mudar a interface |

## Fora do escopo

- O item de Vínculo ([bond](../bond/README.md)).
- Itens nos selvagens e nos Domadores NPC.
- Equipar pela Mochila ou pela tela da equipe (só pelo detalhe).
- Itens equipáveis que mudam atributos, Técnicas ou o Elemento.
- Os ícones do PixelLab.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-held-rules](01-held-rules.md) | O servidor: a categoria, as colunas, os 2 itens, a rota de equipar e os dois efeitos na luta | concluída; o dono conferiu no jogo |
| [02-held-screen](02-held-screen.md) | O jogo: equipar no detalhe, o ícone na equipe, a cura na luta, os ícones e a cor da categoria | concluída; o dono conferiu no jogo |
