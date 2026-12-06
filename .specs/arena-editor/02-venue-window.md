# 02. A janela Arena / Liga do F2

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-venue-api](01-venue-api.md)

## Contexto

Ver o [README](README.md). Esta fase põe no F2 o botão e a janela que usam as rotas da [01](01-venue-api.md).

## Requisitos

- **RF-01:** o botão **Arena / Liga** fica no painel da peça escolhida, ao lado do campo Sala:
  - fica ligado com uma sala escolhida e a ilha já salva;
  - desligado, mostra no tooltip "Escolha uma sala" ou "Salve a ilha antes";
  - ao abrir, pede o GET da 01.
- **RF-02:** a janela (`VenueWindow`, em `client/tools/map_editor/`) tem no topo três botões de escolha: **Nada**, **Arena** e **Liga**. A escolha mostra o formulário dela.
  - **Arena:**
    - **Nome** e **Ordem na ilha**. As ordens já usadas aparecem embaixo ("1: Arena da Brasa").
    - **Símbolo:** uma grade com os 15 desenhos de `assets/ui/badges/`, pelo `BadgeIcon`, pintados com a cor de agora. O escolhido fica marcado.
    - **Cor:** um seletor de cor, com a prévia grande da insígnia.
    - **Nível máximo:** uma chave e o número, de 1 a 100.
    - **Marcas no chão:** uma lista em que cada linha tem a marca (as `ground_effects` do catálogo) e o número de casas, de 1 a 12, com o botão remover. Embaixo, Adicionar marca. Uma marca já usada não aparece de novo.
    - **Mestre:** uma lista com os NPCs da sala.
    - Com `orphans`, em cima do formulário, o botão "Mover a Arena <nome> para esta sala" (uma linha por Arena sem prédio), que preenche o formulário com os dados dela e manda o `move_arena_id` ao salvar.
  - **Liga:**
    - **Nome**;
    - **Insígnias pedidas**, 12 por padrão;
    - cinco listas, Guardião 1 a 4 e Campeão, com os NPCs da sala. Um NPC escolhido numa lista some das outras.
    - Com `other_league`, a escolha Liga fica desligada, com "Já existe a Liga <nome>".
  - **NPCs da sala:** embaixo das três escolhas, a lista dos NPCs da sala.
    - Cada um mostra o nome e o selo "Domador · N Ecobeasts", "Domador de <outra ilha>" ou "Sem equipe".
    - O botão **Domador** abre a `TamerWindow` de hoje com a ilha aberta. Ao salvar ali, a lista se atualiza.
    - Na Arena e na Liga, o NPC escolhido que ainda não é Domador com equipe fica em vermelho, e o Salvar mostra o motivo antes de mandar.
    - Sem NPCs na sala, a lista diz "Ponha os NPCs nesta sala pelo modo Interiores".
- **RF-03:** **Salvar** manda o PUT, e **Cancelar** fecha sem gravar.
  - Se o servidor responde com o que se perde, a janela pergunta com o texto dele e manda de novo com `confirm_loss`.
  - Outros erros aparecem em vermelho na janela, que continua aberta.
  - Depois de salvar, a mensagem da barra de baixo do F2 diz "Arena salva", "Liga salva" ou "Prédio sem Arena".
- **RF-04:** a `TamerWindow`:
  - **o Mestre e os 5 da Liga:** deixa de ser só leitura para eles e mostra a nota "Mestre da Arena <nome>" ou "Da Liga <nome>";
  - **desligar:** a chave "Este NPC é um Domador" fica desligada para eles, com a dica "tire pela janela Arena / Liga".
- **RF-05:** a janela usa o tema do editor e o `UiPalette`, sem cor fixa, a não ser a cor da insígnia que o dono escolhe.

## Critérios de aceite

- [x] Uma cena sem janela (pasta temporária em `client/`, apagada no fim) confere:
  - o botão desligado sem sala;
  - a janela montando a Arena e a Liga a partir de um corpo de GET de exemplo;
  - o corpo do PUT de cada escolha;
  - a marca repetida que não aparece;
  - o NPC escolhido sumindo das outras listas da Liga.
- [x] `godot --headless -d --path client --quit-after 240` roda sem erro de script novo.
- [ ] O dono monta uma Arena e a Liga pelo F2 e joga.

## Tarefas

- [x] O `VenueWindow` e os métodos do `EditorApi` (`venue` e `save_venue`).
- [x] O botão no `ObjectPanel`.
- [x] A `TamerWindow` com o Mestre e a Liga.
- [x] Atualizar os `CLAUDE.md`, o roadmap e o índice das specs no fim.
