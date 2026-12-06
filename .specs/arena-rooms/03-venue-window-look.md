# 03. A janela Arena / Liga refeita

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02-room-npc-panel](02-room-npc-panel.md), [arena-editor/02](../arena-editor/02-venue-window.md)

## Contexto

Em 2026-11-30, o dono mandou uma captura da janela Arena / Liga com os símbolos da insígnia por cima uns dos outros, a cor espremida e a chave do nível máximo dentro de um botão: "A interface da arena está muito ruim. Melhore ela." Só o visual muda; o estado, o corpo do PUT e as regras do formulário ficam como na [arena-editor/02](../arena-editor/02-venue-window.md).

## Requisitos

- **RF-01:** o topo tem três cartões de escolha, Nada, Arena e Liga, cada um com o título e uma frase, e a borda acesa no escolhido.
- **RF-02:** a Arena fica em duas colunas:
  - à esquerda, os cartões Identidade (o nome, a ordem e as ordens já usadas), Regras da casa (a chave Nível máximo com o número ao lado, apagado quando desligada, as marcas com o ✕ e o "+ Adicionar marca") e Mestre (a lista, a situação em verde "Pronto: Domador · N Ecobeasts" ou em vermelho o que falta, e o botão Equipe do Mestre);
  - à direita, o cartão Insígnia: a prévia grande com o nome e o símbolo, a cor e a grade 5×3 dos símbolos em quadrados de 60 px, com o nome de cada um na dica e a borda acesa no escolhido.
- **RF-03:** a Liga tem os cartões Liga (o nome e as insígnias pedidas) e Os 5 da Liga (Guardião 1 a 4 e Campeão).
- **RF-04:** Nada mostra um cartão que explica a sala comum.
- **RF-05:** embaixo, o cartão NPCs da sala, com a figura, o nome, o selo do papel (Mestre ou o lugar na Liga), a equipe (ou, em vermelho, o que falta) e o botão Equipe; e o rodapé com o erro, Cancelar e Salvar.

## Critérios de aceite

- [x] Uma cena sem janela (pasta temporária em `client/`, apagada no fim) desenha a Arena, a parte de baixo dela e a Liga com dados de exemplo e o catálogo do servidor.
- [ ] O dono abre a janela no F2, pelo mapa e pela sala, e salva uma Arena.

## Desenho técnico

- `client/tools/map_editor/venue_window.gd`: o `_build` em cartões (`_card`, `_field`, `_note`, `_chip`, `_choice_button`, `_symbol_button` e `_style_toggle`), o `_render_boss` e o `_role`; o `BadgeIcon` da grade perde o tamanho mínimo, para caber no quadrado.
