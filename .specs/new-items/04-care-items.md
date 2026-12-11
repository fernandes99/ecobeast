# 04. Os itens de cuidado

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [01-battle-consumables](01-battle-consumables.md), [progression](../progression/README.md)

## Contexto

Os itens desta fase mudam o Ecobeast para sempre, fora da luta: XP, pontos de Treino, Temperamento e uma Técnica de volta. Hoje nenhuma regra soma pontos de Treino; os Grãos são o primeiro jeito de ganhá-los.

## Escopo

- A migration: as colunas `xp_amount`, `training_points`, `rerolls_temperament` e `relearns_skill`, e os itens 35 a 40, sem `price`. Os espelhos do catálogo.
- As regras em `domain/items/care-items.ts` (novo), com testes de unidade, e os campos novos do `POST /v1/me/items/use`.
- No jogo: a Mochila do Hub com as escolhas de cada item e os 6 ícones.

## Fora do escopo

- Os Pergaminhos e as Pedras (fase 05).
- Usar esses itens na luta.

## Requisitos

- **RF-01 (Bala de Experiência):** soma `xp_amount` ao XP do Ecobeast pelo mesmo caminho do XP da luta: sobe de nível, recalcula os atributos, aprende Técnicas, oferece a Evolução e refaz a soma do time do competitivo (`refreshTeamLevelSum`). No nível máximo, "Não teria efeito.". A resposta traz o mesmo resumo da luta (níveis, Técnicas e Evolução), e o jogo mostra as mesmas telas de comemoração.
- **RF-02 (Grãos de Treino):** soma `training_points` no atributo de `stat_id`, até 252; os atributos são recalculados. Só os 6 atributos de fora da luta (sem Precisão e Evasão). No teto: "Esse atributo já está no máximo.".
- **RF-03 (Erva do Temperamento):** sorteia um Temperamento diferente do atual e recalcula os atributos. A resposta traz o antigo e o novo.
- **RF-04 (Flor da Memória):** com `skill_id` uma Técnica que a espécie aprende num nível até o atual e que o Ecobeast não sabe, e com `forget_slot` a vaga a trocar (ou uma vaga vazia), ensina a Técnica com o PP cheio. Sem Técnica para lembrar: "Ele não tem Técnica para lembrar.".
- **RF-05 (a conferência do valor):** antes de gravar, conferir as Balas com as curvas de XP (`growth_rates`) e dizer ao dono quantos níveis cada uma dá no nível 10, no 30 e no 50.
- **RF-06 (o jogo):** a prévia renderizada vai ao dono antes de aplicar. As escolhas: a lista de atributos com o Treino atual e o teto para os Grãos; a lista de Técnicas que dá para lembrar, com o detalhe, e depois a escolha de qual esquecer, como na progression, para a Flor; um aviso com o Temperamento antigo e o novo para a Erva. Os 6 ícones do PixelLab, escolhidos pelo dono.

## Critérios de aceite

- [ ] Os testes de unidade cobrem os 4 efeitos e as recusas.
- [ ] Um e2e usa a Bala e vê o nível subir, e usa os Grãos e vê o Treino somar, lendo os valores do catálogo.
- [ ] O dono aprovou a prévia e os ícones (os ícones, sim; a prévia das escolhas não foi feita).
- [ ] Lint, tipos, unidade e e2e passam; o jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- A migration `new_items_care` cria `xp_amount`, `training_points`, `rerolls_temperament` e `relearns_skill` e os itens 35 a 40. O `CareItemsService` responde pelo mesmo `POST /v1/me/items/use`, com `stat_id`, `skill_id` e `forget_slot` quando o item pede escolha, e devolve o `care` com o nível antes e depois, as Técnicas e a Evolução.
- As escolhas da Mochila usam a lista de opções que já existia no painel, sem estilo novo; não houve prévia separada.
- As Balas ficam fracas nos níveis altos: a Grande (4.000 XP) dá 6 a 8 níveis no nível 10, 1 no 30 e nenhum no 50. Os valores mudam no painel.
