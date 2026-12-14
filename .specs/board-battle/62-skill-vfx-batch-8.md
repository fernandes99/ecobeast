# 62. O oitavo lote de Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [61-skill-vfx-batch-7](61-skill-vfx-batch-7.md)

## Contexto

Em 2026-12-13, o dono pediu mais 5 Técnicas. Claude escolheu as 5 que mais Ecobeasts aprendem entre as que faltavam, de novo sem projétil e sem marca no chão. O dono aprovou a prévia sem trocas.

## Requisitos

- **RF-01:** os efeitos, todos no meio do corpo:

  | Técnica | Elemento | Efeito do pacote |
  |---|---|---|
  | Casco Prismático | Luz | `holy/barrier-block`, em quem usa, com o pivô no centro do escudo (o do pacote fica no canto) |
  | Dança da Foice | Inseto | dois `melee/spin-slash`, o segundo virado e 5 quadros depois, em quem usa |
  | Emboscada | Inseto | `melee/quickdraw-slash` |
  | Garra de Pedra | Terra | `melee/shadow-claw` e, 3 quadros depois, `impacts/rock-shatter` com o pivô no meio da pedra |
  | Estalo d'Água | Água | dois `melee/dagger-slash` que se cruzam e, 3 quadros depois, `water/bubble-burst` |

- **RF-02, a cor:**
  - Casco Prismático: rampa `strong` da Luz.
  - Dança da Foice e Emboscada: rampa `strong` do Inseto.
  - Garra de Pedra: rampa `bright` da Terra nas garras; as pedras ficam com a cor do pacote.
  - Estalo d'Água: rampa `strong` da Água nos cortes; o estouro fica com a cor do pacote, que já é azul.

## Fora do escopo

- As Técnicas com projétil.
- As que deixam marca no chão.
- O Rasante, que avança em linha.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 5 folhas novas no `SKILLS`.
- `res://screens/board_battle/skill_fx.gd`: as 5 entradas novas.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-8.html`, fora do git) foi mandada ao dono e aprovada.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada:
  - o escudo de cristal na frente do ruvo;
  - os dois giros em volta do ruvo;
  - o risco e o corte no mantrock;
  - as garras e as pedras quebrando no seedlet;
  - os cortes cruzados e o estouro d'água no arbornix.
- No editor, numa luta de teste (F5), usar as 5 Técnicas.

## Tarefas

- [x] Mandar a prévia ao dono e aplicar só depois do ok.
- [x] Exportar as 5 folhas e preencher a tabela.
- [ ] O dono conferir no jogo.
