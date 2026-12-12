# 06. Os sons das Técnicas novas

- **Status:** concluída (falta o dono ouvir no jogo)
- **Depende de:** [01](01-ruvo-fire-skills.md), [02](02-nilu-water-skills.md), [03](03-seedlet-thorn-skills.md) e [05](05-fire-water-fields.md)

## Contexto

As fases 1, 2, 3 e 5 deixaram o som das Técnicas novas fora do escopo, e a luta tocava só o som de dano nelas. Em 2026-12-12, depois dos ícones, o dono pediu os sons das Técnicas que ainda não tinham. Eram 15: as 11 desta iniciativa e as 4 da Kidzen, que ficam na [board-battle/51](../board-battle/51-generic-skill-icons.md).

## Escopo

- O som das 11 Técnicas novas dos iniciais, por síntese no `art-source/sounds/element_skills.py`, como os outros: sem gravação de terceiros.

## Fora do escopo

- Os sons das 4 Técnicas da Kidzen, que entram na tabela da board-battle/51.
- Mudar o jeito como a luta toca o som (`board_battle_screen.gd`, `_play_skill_sound`).

## Requisitos

- **RF-01:** Cada som fica em `res://assets/sounds/skills/<slug>.wav` (44,1 kHz, mono, 16 bits, pico de 0,7) e dura mais ou menos o efeito da Técnica (_a revisar_):

  | Técnica | Duração | Som |
  | --- | --- | --- |
  | Fagulha | 0,45 s | a faísca acendendo num estalinho, um zunido curto e fino e poucos estalos de brasa; mais baixa que as outras, por ser fraca |
  | Bafo Quente | 0,7 s | um bafo largo de ar quente, o fogo rugindo baixo dentro dele e a brasa estalando |
  | Fogueira | 0,95 s | o fogo pegando num sopro que sobe, a chama ardendo num ronco baixo e a lenha estalando |
  | Borrifo | 0,45 s | um chiado fino de spray e gotinhas agudas |
  | Estalo d'Água | 0,6 s | a pinça abrindo num rangido curto, fechando num estalo duplo seco e a água estourando |
  | Maré Vazante | 0,95 s | a água girando e sendo puxada num ralo que desce, e notas calmas que sobem com a vida voltando |
  | Ressaca | 0,75 s | a onda crescendo rente ao chão, o estouro da espuma e o baque de quem se atirou junto |
  | Quebra-Mar | 1,0 s | a onda gigante subindo num ronco, o estrondo grave nas pedras com um estalo de rocha e a espuma caindo |
  | Charco | 0,8 s | a água batendo no chão num tapa molhado, se espalhando num chiado baixo e as bolhas graves da poça |
  | Cerca de Espinhos | 0,85 s | a terra se abrindo num ronco baixo, os galhos rangendo enquanto sobem e os espinhos pipocando |
  | Mergulho da Fênix | 0,75 s | um assobio que desce rasgando o ar, as folhas chiando em volta e a pancada no chão |

## Critérios de aceite

- [x] As 11 Técnicas têm som, e toda Técnica do catálogo tem um arquivo de som.
- [x] O Godot importa os arquivos.
- [ ] O dono ouve as Técnicas numa luta (pelo Testar técnica do F1).

## Desenho técnico

**Alterar:** no `element_skills.py`, as funções e a tabela `SOUNDS`. **Criar:** os `.wav` e os `.import`. Nenhum código do jogo muda.

```bash
python -I art-source/sounds/element_skills.py <slugs>
godot --headless --path client --import
```

## Resultado da verificação

Em 2026-12-12, sem janela:

- Os 15 sons (os 11 daqui e os 4 da Kidzen) duram de 0,45 a 1,0 s, com pico de 0,7. O RMS fica entre 0,12 e 0,33, dentro da faixa dos de antes, e nenhum tem desvio de zero acima de 0,02.
- A Fagulha e a Fogueira saíram baixas na primeira versão (RMS 0,09 e 0,10), porque os estalos de brasa puxavam o pico. Os estalos baixaram e o corpo do som subiu.
- O desenho do volume no tempo de cada um bate com a tabela.
- Os 149 sons do catálogo têm o `.import`.
- **Falta o dono:** ouvir no jogo. Os sons não foram ouvidos aqui.
