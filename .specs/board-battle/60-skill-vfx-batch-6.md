# 60. O sexto lote de Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [59-skill-vfx-ruvo](59-skill-vfx-ruvo.md)

## Contexto

Em 2026-12-12, o dono pediu mais 5 Técnicas. Claude escolheu as 5 que mais Ecobeasts aprendem entre as que faltavam, deixando de fora as com projétil, as que deixam marca no chão (Nuvem de Penas e Poça Tóxica) e o Rasante, que avança em linha. Este lote traz os primeiros efeitos de Luz, Gelo e Inseto. Depois da prévia, o dono trocou o efeito da Geada Silenciosa.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Cochilo | Instinto | em quem usa, 14 quadros de `status/sleep`, sumindo nos 4 últimos; depois, também em quem usa, 16 quadros de `holy/regen-aura`, sumindo nos 4 últimos | a cabeça; os pés |
  | Garra do Eclipse | Sombra | `melee/shadow-claw` e, 4 quadros depois, `shadow/shadow-burst` | no meio do corpo |
  | Halo Protetor | Luz | 20 quadros de `holy/shield-bubble`, aparecendo nos 3 primeiros e sumindo nos 6 últimos, em quem recebe | nos pés |
  | Geada Silenciosa | Gelo | `holy/angel-feathers`, o halo e as penas que caem | na cabeça do alvo |
  | Golpe de Foice | Inseto | `melee/scythe-reap` | no meio do corpo |

- **RF-02, a cor:**
  - O Cochilo fica no marrom do Instinto.
  - Os outros usam a rampa do Elemento: a Garra do Eclipse com a `bright` da Sombra (com a rampa normal, a estrela ficava quase preta), o Halo Protetor com a `strong` da Luz, a Geada Silenciosa com a normal do Gelo e o Golpe de Foice com a `strong` do Inseto.

## Fora do escopo

- A Nuvem de Penas, a Poça Tóxica e a Poça d'Água, que deixam marca no chão.
- O Rasante, que avança em linha como a Arrancada Flamejante.
- As Técnicas com projétil.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 6 folhas novas no `SKILLS` (com a `cochilo_user`) e o `fade_in` nas camadas, que faz uma camada aparecer aos poucos.
- `res://screens/board_battle/skill_fx.gd`: as 6 entradas novas.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-6.html`, fora do git) mandada ao dono e aprovada depois da troca da Geada Silenciosa.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada:
  - os Z sobre o ruvo e o brilho nos pés dele;
  - as garras e a estrela escura no mantrock;
  - a bolha de luz no ruvo;
  - o halo e as penas sobre o arbornix;
  - a foice no seedlet.
- No editor, numa luta de teste (F5), usar as 5 Técnicas.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] As 6 folhas, a tabela e o `fade_in`.
- [ ] O dono conferir no jogo.
