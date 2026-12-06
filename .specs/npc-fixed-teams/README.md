# Npc fixed teams

O dono monta os Domadores fixos das ilhas pelo F2, sem abrir o painel do Supabase: marca um NPC posto no mapa como Domador, escolhe o formato da luta e monta a equipe.

## Contexto

Em 2026-11-28, o dono pediu para fazer a `npc-fixed-teams` do roadmap e, perguntado o que queria dela, respondeu: "Quero montar os Domadores pelo F2".

A base já existe, feita pela [auralis/04](../auralis/04-island-tamers.md):

- `tamers` liga um NPC do catálogo a uma ilha (`npc_id` único, `island_id`), com o formato da luta (`size`, de 1 a 3) e se ele conta para abrir a ilha seguinte (`counts_for_unlock`);
- `tamer_creatures` guarda a equipe fixa, até 6 Ecobeasts, cada um com a espécie e o nível. As Técnicas saem do nível, como nos Domadores sorteados;
- no jogo, a luta começa depois da última fala do NPC (`POST /v1/me/board-battle/island-tamer`), e os Mestres de Arena da [auralis/05](../auralis/05-arenas.md) são Domadores ligados a uma Arena (`arenas.boss_tamer_id`).

Só que tudo isso se edita pelo painel do Supabase. Nem o jogo nem o F2 leem essas tabelas.

## Decisões

| Decisão | Motivo |
| --- | --- |
| Só os NPCs do mapa da ilha; os das salas (os Mestres de Arena e os Domadores de treino) ficam para depois | Escolha do dono ("A, só o mapa da ilha"). O modo Interiores estava sendo mexido por outra sessão |
| A janela grava na hora, por rotas do editor (`/v1/editor/tamers`), como a Aparência e a Voz; o Ctrl+Z do mapa não a desfaz | Escolha do dono ("grava na hora"). O progresso guarda o id do Domador, e gravar junto com a ilha pediria reconciliar a cada publicação |
| A equipe continua só com a espécie e o nível | O dono só escolhe quem e em que nível, como na auralis/04. Decisão de Claude |
| Um botão Domador no painel do NPC abre uma janela com "Este NPC é um Domador", o formato, "Conta para abrir a ilha seguinte" e a equipe; Salvar grava tudo de uma vez, e Cancelar descarta | Aprovado pelo dono em 2026-11-28 |
| Desligar e salvar apaga o Domador e a equipe; se alguém já venceu, a janela pede confirmação com quantos jogadores venceram, e as vitórias somem junto, mas a ilha que abriu continua aberta | Aprovado pelo dono |
| O Mestre de Arena e o NPC que já é Domador de outra ilha aparecem só para ler, com o motivo | Apagar o Mestre apagaria a Arena (`onDelete: Cascade`); o `npc_id` é único em `tamers` |
| Na lista do painel, os Domadores ganham o selo "Domador" | Aprovado pelo dono como "· Domador"; virou selo, como "No mapa" e as missões |

## Fora do escopo

- Os Domadores das salas (modo Interiores) e a escolha do Mestre de cada Arena: vieram depois, pela [arena-editor](../arena-editor/).
- Escolher as Técnicas, o Temperamento, o Traço ou um apelido de cada Ecobeast da equipe.
- Desfazer pelo Ctrl+Z.
- Domadores com equipe fixa no mapa aleatório.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-editor-tamers](01-editor-tamers.md) | As rotas `/v1/editor/tamers` e a janela Domador da ferramenta NPC do F2 | concluída (aprovada pelo dono em 2026-12-05) |
