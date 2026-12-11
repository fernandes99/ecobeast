# 05. Os Pergaminhos e as Pedras de Evolução

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [04-care-items](04-care-items.md) (a escolha de qual Técnica esquecer pela Mochila)

## Contexto

O dono aprovou 3 Técnicas para os Pergaminhos e escolheu 5 evoluções que passam a pedir uma Pedra ([architecture](architecture.md)). A tabela `evolutions` já tem o gatilho `item` e a coluna `item_id`, presa a nulo até agora.

## Escopo

- A migration: as 3 Técnicas (com os efeitos em `skill_effects`), a coluna `teaches_skill_id`, os itens 41 a 48, sem `price`, a FK de `evolutions.item_id` no lugar do `CHECK (item_id IS NULL)` e as 5 evoluções trocadas para o gatilho `item`. Os espelhos do catálogo.
- As regras em `domain/items/care-items.ts`, com testes de unidade.
- No jogo: os ícones das 3 Técnicas e dos 8 itens, e a Evolução aberta pela Mochila.

## Fora do escopo

- As Pedras dos outros 10 Elementos, que chegam com as linhas novas.
- Outras Técnicas de Pergaminho.

## Requisitos

- **RF-01 (as Técnicas):** Redemoinho, Mordida Sedenta e Guarda de Ferro, com os números da arquitetura, sem linha em `species_skills` (ninguém aprende por nível).
- **RF-02 (Pergaminho):** ensina `teaches_skill_id` com `forget_slot`, como a Flor da Memória. Um Ecobeast sem o Elemento da Técnica entre os seus: "Só um Ecobeast de Vento aprende esta Técnica." (com o Elemento da Técnica). Quem já sabe: "Ele já sabe esta Técnica.".
- **RF-03 (Pedra):** usar a Pedra num Ecobeast procura uma evolução dele com aquele `item_id`; com o `min_level` e o `min_bond` cumpridos, ele evolui na hora, pelo mesmo caminho da Evolução de hoje (o Bestiário, as Técnicas da espécie nova e a soma do competitivo). Sem evolução com a Pedra: "Esta Pedra não faz efeito nele."; com nível ou Vínculo abaixo: "Ele ainda precisa de nível 32." ou "Ele ainda precisa de mais Vínculo.", e o item não é gasto.
- **RF-04 (as evoluções de hoje):** as 5 linhas deixam de evoluir por nível; um Ecobeast dessas espécies que já passou do nível continua igual até receber a Pedra.
- **RF-05 (o jogo):** a Mochila mostra, ao escolher o Ecobeast, quem pode usar o Pergaminho ou a Pedra (os outros apagados, com o motivo). Usar a Pedra abre a tela de Evolução que já existe. O detalhe da espécie no Bestiário mostra a Pedra no lugar do nível. Os ícones vêm do PixelLab e passam pelo dono.

## Critérios de aceite

- [ ] Os testes de unidade cobrem o Pergaminho e a Pedra, com as recusas.
- [ ] Um e2e usa a Pedra da Flora num Nectoad de nível 22 e vê o Toxbloom, e vê a recusa no nível 21.
- [ ] As 3 Técnicas funcionam na luta de teste (o F3).
- [x] O dono escolheu os ícones.
- [ ] Lint, tipos, unidade e e2e passam; o jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- A migration `new_items_scrolls_stones` cria as 3 Técnicas (136 a 138), a coluna `teaches_skill_id`, os itens 41 a 48, a FK de `evolutions.item_id` e as 5 evoluções por item. Ela também renomeia os itens 35 a 37 para "Bala de Experiência Pequena", "Média" e "Grande".
- A Pedra evolui pelo `ProgressionService.evolveWithItem`, e o item volta para a Mochila se a Evolução falhar. No jogo, a `EvolutionOverlay.play_done` mostra só a animação, sem cancelar.
- O Item do jogo ganhou `teaches_skill_id` e `evolves`, marcado pelo catálogo quando alguma evolução usa o item.
