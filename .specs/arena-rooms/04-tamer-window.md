# 04. A janela Domador refeita

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [03-venue-window-look](03-venue-window-look.md), [npc-fixed-teams/01](../npc-fixed-teams/01-editor-tamers.md)

## Contexto

Em 2026-12-01, o dono mandou uma captura da janela Domador aberta pela janela Arena / Liga, com a equipe em listas de espécie, os botões cortados na borda direita e nenhum rosto: "Melhore a interface e ux da equipe do domador na arena / liga: Quero enxergar o avatar dos ecobeasts e tudo mais, melhora tudo." Só o visual e o jeito de escolher mudam; o corpo do PUT, as rotas e as regras ficam como na [npc-fixed-teams/01](../npc-fixed-teams/01-editor-tamers.md).

## Requisitos

- **RF-01:** o topo é um cartão com a figura do NPC, o nome, o selo do papel (Mestre, Liga ou Outra ilha), o resumo (o formato, quantos Ecobeasts, os níveis e se conta para abrir) e a chave Domador. O aviso do Mestre, da Liga ou da outra ilha fica embaixo, em amarelo.
- **RF-02:** o formato é escolhido em três cartões (1×1, 2×2 e 3×3, com "N em campo"), ao lado da chave "Conta para abrir a ilha seguinte".
- **RF-03:** a equipe é uma grade de 2 colunas com os 6 lugares:
  - cada Ecobeast é um cartão com o rosto (o `CreatureFace`), o lugar, o nome, os ícones e os nomes dos Elementos, a soma dos atributos base, o selo "Em campo" nos primeiros do formato, o nível com − e + (Shift sobe ou desce 5) e a caixa para digitar (de 1 a 100), as setas ← → da ordem e o ×;
  - o primeiro lugar vazio é o "+ Adicionar Ecobeast", e os outros aparecem apagados;
  - o topo da equipe mostra "N de 6" e o nível médio, o menor e o maior.
- **RF-04:** tocar no rosto, ou no "+ Adicionar Ecobeast", abre a escolha da espécie: a busca pelo nome (Enter escolhe o primeiro), o filtro por Elemento (os ícones, com "Todos") e a grade dos rostos com o nome, com a espécie de agora acesa. O Ecobeast novo entra no nível do último da equipe.
- **RF-05:** com a chave desligada, a equipe fica apagada e o Salvar de um Domador que já existe vira "Tirar o Domador". Salvar ligado com a equipe vazia mostra "Adicione pelo menos um Ecobeast à equipe." sem chamar o servidor.

## Critérios de aceite

- [x] Uma cena temporária em `client/`, apagada no fim, desenha a janela do Mestre, a de um NPC que ainda não é Domador e a escolha, dentro de uma janela como a do F2 (1600×900, fonte 16), sem nada passar da borda.
- [x] Na mesma cena: trocar a espécie pela busca, adicionar pela escolha, o nível digitado acima de 100 parando em 100, a ordem, tirar e desligar dão o corpo e o botão esperados.
- [ ] O dono abre a janela no F2, pela Arena / Liga e pela ferramenta NPC, e salva uma equipe.

## Desenho técnico

- `client/tools/map_editor/tamer_window.gd`: a equipe vira `_team` (espécie e nível, na ordem), redesenhada pelo `_render_team`; `body`, `add_creature`, `move_creature`, `remove_creature`, `select_size` e `set_enabled` continuam com a mesma forma.
- `client/tools/map_editor/tamer_slot_card.gd` (`TamerSlotCard`): o cartão de um Ecobeast, com os sinais `species_requested`, `level_changed`, `moved` e `removed`.
- `client/tools/map_editor/species_picker.gd` (`SpeciesPicker`): a escolha da espécie, com o sinal `picked`; os cartões usam o `VenueWindow._style_toggle`.
- A janela cresce para 780×790.
