# 58. O quarto lote de Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [57-skill-vfx-batch-3](57-skill-vfx-batch-3.md)

## Contexto

Em 2026-12-12, o dono pediu mais 5 Técnicas, no mesmo processo da [56](56-skill-vfx-batch-2.md): Claude escolhe os efeitos na cor do Elemento e mostra uma prévia antes de aplicar. Claude escolheu as 5 Técnicas que mais Ecobeasts aprendem, fora as já feitas, as com projétil, a Fogueira (deixa fogo no chão, que é o sistema das marcas) e o Bafo Quente (acerta uma área em triângulo). Na prévia, o dono pediu que a Maré Restauradora juntasse dois efeitos, para passar também a ideia de cura. Ele também trocou o nome da Palavra Guardada por um mais genérico: Foco Restaurador.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Seiva Vital | Flora | `shadow/soul-drain`, com o pivô onde a energia sai, que corre até quem usa | no meio do corpo do alvo |
  | Maré Restauradora | Água | `movement/water-dive-splash` e, 3 quadros depois, `ui/loot-beam` por 20 quadros, sumindo nos 5 últimos, juntos num efeito só, em quem usa | nos pés |
  | Foco Restaurador | Psíquico | `holy/purify`, em quem usa | nos pés |
  | Tempestade de Pétalas | Flora | `nature/leaf-storm`, com o pivô no nó das folhas | no meio do corpo |
  | Brotar | Flora | `nature/bloom-heal`, em quem recebe (o aliado ou quem usa) | nos pés |

- **RF-02, a cor:** a rampa do Elemento da [56](56-skill-vfx-batch-2.md). A Seiva Vital usa a rampa `strong` da Flora. A Tempestade de Pétalas e o Brotar ficam na cor original do pacote, que já é verde, como a Garra de Espinho da [57](57-skill-vfx-batch-3.md).
- **RF-03, o nome:** a Técnica `palavra_guardada` passa a se chamar Foco Restaurador, com a descrição "Concentra a mente e recupera metade do HP máximo.". A troca foi feita no banco. O slug não muda, para o ícone, o efeito e o som continuarem os mesmos. As specs antigas guardam o nome de antes.

## Fora do escopo

- A Fogueira e o Bafo Quente, que ficam para um lote à parte.
- As outras Técnicas, que vêm em próximos pedidos do dono.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 5 folhas novas no `SKILLS` e a edição `layers`, que junta efeitos num quadro só, alinhados pelo pivô.
- `res://screens/board_battle/skill_fx.gd`: as 5 entradas novas.
- No banco, `ecobeasts.skills`: o nome e a descrição da `palavra_guardada`.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-4.html`, fora do git) mandada ao dono e aprovada depois da troca da Maré Restauradora.
- O catálogo do servidor (`GET /v1/catalog`) devolve o nome e a descrição novos.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada: a energia saindo do mantrock até o ruvo, a água e a luz no ruvo, a estrela e o anel no ruvo, as folhas no arbornix e a flor nos pés do ruvo.
- No editor, numa luta de teste (F5), usar as 5 Técnicas.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] As 5 folhas, a tabela e as camadas no exportador.
- [x] O nome novo no banco.
- [ ] O dono conferir no jogo.
