# 59. As Técnicas do ruvo com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [58-skill-vfx-batch-4](58-skill-vfx-batch-4.md)

## Contexto

Em 2026-12-12, o dono pediu as próximas 5 Técnicas do ruvo que ainda usavam o efeito antigo. O ruvo tinha 9 nessa situação. Claude deixou de fora as 4 com projétil (Fagulha, Faísca Rápida, Cometa de Brasa e Chama Espiral), porque o projétil voando ainda é o do kit antigo. As 5 restantes entraram aqui. Depois da prévia, o dono trocou o efeito da Fogueira e o estouro da Presa Ígnea.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Fogueira | Fogo | `explosions/fire-nova`, um anel de fogo que corre pelo chão | nos pés do alvo |
  | Fumaça Densa | Fogo | `smoke/soot-burst`, com o pivô no meio da nuvem | no meio do corpo |
  | Bafo Quente | Fogo | em quem usa, `fire/fire-breath` saindo da boca para a frente; em cada alvo, os 6 primeiros quadros de `fire/incinerate`, sumindo nos 2 últimos | a boca (o apoio do olho); os pés do alvo |
  | Presa Ígnea | Fogo | `melee/dagger-slash` e o mesmo virado de cabeça para baixo, as duas presas, e, 3 quadros depois, `shadow/blood-nova` | no meio do corpo |
  | Uivo | Instinto | `status/power-up-aura`, em quem usa | nos pés |

- **RF-02, a cor:** os efeitos de fogo do pacote ficam na cor original, que já é a do Fogo. As presas da Presa Ígnea usam a rampa `strong` do Fogo, e o `blood-nova` a rampa `bright`, que clareia as sombras para o estouro ficar vermelho e não marrom. O Uivo fica no marrom do Instinto.
- **RF-03:** o `incinerate` inteiro termina num corpo carbonizado, e por isso o Bafo Quente usa só as chamas do começo.

## Fora do escopo

- As 4 Técnicas de projétil do ruvo, que esperam um lote próprio com o projétil do PVFX Foundry.
- As Técnicas que o ruvo só aprende depois de evoluir (Mordida em Brasa, Couraça de Cinzas, Erupção Solar e Garra do Eclipse).

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`:
  - As 6 folhas novas no `SKILLS`, com o `bafo_quente_user`.
  - As camadas do `layers` aceitam um quinto item: `skip`, `flip`, `pivot`, e a cor só daquela camada (`element`, `strong`, `bright`).
  - A rampa do Elemento ganhou a opção `bright`.
- `res://screens/board_battle/skill_fx.gd`: as 6 entradas novas.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-5.html`, fora do git) mandada ao dono e aprovada depois das duas trocas.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada:
  - o anel de fogo nos pés do mantrock e a fuligem no seedlet;
  - o bafo saindo do ruvo e chegando ao seedlet, com as chamas subindo;
  - as presas e o estouro vermelho no arbornix;
  - as chamas marrons nos pés do ruvo.
- No editor, numa luta de teste (F5), usar as 5 Técnicas com o ruvo.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] As 6 folhas, a tabela e as opções das camadas.
- [ ] O dono conferir no jogo.
