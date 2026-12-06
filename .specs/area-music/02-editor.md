# 02. As músicas no F2

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01](01-music-data.md)

## Contexto

O dono escolhe as músicas no editor de ilhas: na própria área de Ecobeasts, ou pintando áreas de música, uma camada que não depende das áreas de Ecobeasts.

## Requisitos

- **RF-01:** O painel da área de Ecobeasts (`area_panel.gd`) ganha a seção Músicas: uma linha por música do catálogo, com a caixa de marcar, o nome e o ▶, que toca a música no barramento `Music` e para ao tocar de novo ou ao fechar o painel. A ordem das marcadas é a do catálogo.
- **RF-02:** A ferramenta Música, ao lado da Área, com o mesmo jeito: a lista das áreas de música (nome, cor e a mesma seção Músicas do RF-01), Nova área, Apagar área, e pintar e apagar com o pincel nos hexágonos. Pintar um hexágono troca a área de música dele, e as áreas de Ecobeasts não mudam.
- **RF-03:** As Camadas ganham Música, que mostra a cor da área de música por cima de cada hexágono, como a camada das áreas.
- **RF-04:** Toda mudança entra no desfazer, e a ilha marca que tem mudanças para salvar.
- **RF-05:** Uma área de música sem nenhuma música mostra o aviso e não deixa salvar, com a mensagem do servidor.

## Critérios de aceite

- [ ] No F2, marcar 2 músicas numa área de Ecobeasts, salvar e abrir de novo mostra as 2 marcadas.
- [ ] Criar a área de música Cidade, pintar a vila, ouvir pelo ▶ e salvar; Ctrl+Z desfaz a pintura.
- [ ] A camada Música mostra a cidade pintada.
- [x] Os scripts do F2 compilam, e uma cena sem janela conferiu o rascunho com as áreas de música, o desfazer de um hexágono e o apagar de uma área de música com o Ctrl+Z.

## Notas da implementação

- A camada Música começa desligada nas Camadas e liga sozinha enquanto a ferramenta Música está aberta, como a Zona. As áreas de música são desenhadas em listras, para não se confundir com as áreas de Ecobeasts.
- O desfazer de um hexágono ganhou o 8º campo (a área de música); o de 7 campos continua aceito.

## Desenho técnico

- **Alterar:** `client/tools/map_editor/area_panel.gd`, `editor_tools.gd`, `map_editor.gd`, `island_draft.gd`, `editor_canvas.gd` e a lista das Camadas.
- **Criar:** `client/tools/map_editor/sound_area_panel.gd` e o ícone da ferramenta em `icons/`.

## Tarefas

- [x] O rascunho do editor com `tracks`, `sound` e `soundAreas`.
- [x] A seção Músicas no painel da área.
- [x] A ferramenta Música e a camada.
