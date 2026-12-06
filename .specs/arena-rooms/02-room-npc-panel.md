# 02. O painel dos NPCs da sala

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-arena-rooms](01-arena-rooms.md), [npc-fixed-teams](../npc-fixed-teams/), [arena-editor](../arena-editor/)

## Contexto

Em 2026-11-30, o dono pediu: "a criação de NPC dentro dos interiores deve estar mais completa, preciso poder criar, editar e remover um NPC no painel das salas. Também preciso editar como domador e tudo que preciso para criar os domadores e o mestre por lá... E também preciso que seja com uma interface bonita e um UX bom para isso."

Até aqui, a ferramenta NPC do modo Interiores só tinha uma lista do catálogo, a fala e a ação. O Domador e o Mestre de uma sala só se faziam pelo mapa da ilha, pela janela Arena / Liga do prédio.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui):

| Decisão | Motivo |
| --- | --- |
| O Domador de um NPC da sala é da ilha cujo prédio abre a sala (`GET /v1/editor/interiors/:id/islands`); com mais de uma, o painel mostra uma lista, e sem nenhuma ele explica como ligar a sala a um prédio | O Domador fixo é de uma ilha (`tamers.island_id`), e o jogo só deixa lutar com o NPC posto numa sala que um prédio da ilha abre |
| O Mestre se marca pela mesma janela Arena / Liga do mapa (`VenueWindow`), aberta também pelo cartão da sala, que salva a sala antes | A regra da Arena (o símbolo, a ordem, o nível máximo e as marcas) já mora nela; uma janela só para as duas portas |
| O Domador se edita pela mesma `TamerWindow` da ferramenta NPC do mapa | O formato, o "conta para abrir" e a equipe já moram nela |
| A Aparência e a Voz saem do `NpcPanel` para `NpcAppearanceWindow` e `NpcVoiceRow`, usados pelos dois painéis | O mesmo comportamento nos dois lugares, sem copiar código |
| O NPC posto ganha a fala padrão do catálogo e nenhuma ação; a fala e a ação se editam depois, no cartão do NPC escolhido | Um clique põe o NPC, e o cartão dele aparece na hora para ajustar |

## Requisitos

- **RF-01:** `GET /v1/editor/interiors/:id/islands` devolve `{ islands: [{ id, name }] }`, as ilhas com uma peça no rascunho salvo ou no mapa publicado com `interior_id` igual à sala, por id; 404 para a sala que não existe.
- **RF-02:** a ferramenta NPC do modo Interiores mostra, numa coluna com rolagem, os cartões:
  - **Esta sala:** a ilha dos Domadores (o nome, a lista com mais de uma ou o aviso sem nenhuma), a situação ("Arena: <nome> · Mestre: <NPC>", "Liga: <nome>" ou "Sala comum") e o botão Arena / Liga…, que salva a sala com mudanças antes de abrir a `VenueWindow`.
  - **NPCs nesta sala (N):** uma linha por NPC posto, com a figura, o nome, a primeira fala (ou "Sem fala") e o selo de quem luta (Mestre e os lugares da Liga em amarelo, "Domador · N" em vermelho); o clique escolhe o NPC na sala.
  - **NPC escolhido** (com a borda de destaque): a figura, o nome, a descrição e o quadrado; Editar no catálogo e Aparência (só pessoa); a fala, com o botão Fala padrão; a voz e o Ouvir; a ação depois da última fala; o bloco Luta, com o papel, o formato e a equipe, e o botão Tornar Domador ou Editar Domador; e Tirar da sala (Delete).
  - **Pôr um NPC:** o `NpcCatalogForm` (+ Novo NPC, Editar e Excluir do catálogo), a busca e a lista do catálogo, com o selo "Na sala"; o NPC escolhido é o que o próximo clique num quadrado livre põe.
- **RF-03:** o clique na sala sem NPC escolhido no catálogo avisa "Escolha um NPC em "Pôr um NPC" antes.".
- **RF-04:** depois de salvar a sala, da janela Domador ou da janela Arena / Liga, os selos e o cartão da sala se atualizam.

## Critérios de aceite

- [x] O e2e `interiors` confere a rota das ilhas da sala, com nenhuma, duas e a sala que não existe.
- [x] Uma cena sem janela (pasta temporária em `client/`, apagada no fim) desenha o painel com o catálogo do servidor, uma sala com 3 NPCs, o Mestre e um Domador.
- [ ] O dono cria um NPC, põe na sala, faz dele Domador, marca a sala como Arena com ele de Mestre e luta no jogo.

## Desenho técnico

- `server/src/editor/interiors-editor.*`: a rota, o `InteriorIslandsDto` e o `islands` do serviço (o nome pelo `islandName` dos Domadores).
- `client/tools/interior_editor/interior_npc_panel.gd`: o painel, que lê a sala pelo `current_room` (o desfazer troca o objeto) e pede o salvar pelo `save_room`.
- `client/tools/interior_editor/interior_editor.gd`: os sinais do painel (`select_requested`, `remove_requested`, `message` e `catalog_changed`) e o `set_room` ao abrir e ao salvar.
- `client/tools/map_editor/`: `NpcAppearanceWindow`, `NpcVoiceRow`, `EditorApi.interior_islands`, `NpcCatalogForm.open_form`, e no `NpcListRow` o `place_word`, o `set_tamer_label` e o `set_subtitle`.
