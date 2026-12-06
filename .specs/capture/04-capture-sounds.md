# 04. Os sons da captura

- **Status:** concluída (aprovada pelo dono em 2026-12-06)
- **Depende de:** [03-seed-roots](03-seed-roots.md)

## Contexto

Em 2026-12-06, depois da [03](03-seed-roots.md), o dono pediu: "vamos fazer agora a parte do som dessa captura". Os sons da luta saem por síntese em Python, um gerador em `art-source/sounds/` ([board-battle 19](../board-battle/19-element-skill-sounds.md)), e a captura segue o mesmo caminho.

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| Cinco sons, um por momento da animação: a Semente, as raízes, cada tentativa de se soltar, a quebra e a flor | Claude | Cada um toca junto do movimento que ele acompanha |
| Por síntese, em `art-source/sounds/capture.py`, com as peças do `element_skills.py` | Claude | O mesmo caminho dos outros sons da luta, sem gravação de terceiros e sem custo |
| O `element_skills.py` só gera os sons quando roda direto (`if __name__ == "__main__"`) | Claude | Assim o `capture.py` importa as peças sem regerar as Técnicas |
| Cada som num tocador próprio, filho do Ecobeast, no canal `Sfx` | Claude | Os sons se sobrepõem (a última tentativa e a quebra), e somem com o Ecobeast |

## Requisitos

- **RF-01:** `python -I art-source/sounds/capture.py` escreve em `client/assets/sounds/capture/` (44,1 kHz, mono, 16 bits, pico em 0,7, com a seed fixa por som):

  | Som | Duração | Quando toca | O que é |
  | --- | --- | --- | --- |
  | `seed` | 1 s | A Semente começa a cair | Um assobio que desce, um "toc" de madeira no chão e a terra engolindo a Semente |
  | `roots` | 1,1 s | As raízes começam a crescer | Um baque abafado da terra rompendo, a madeira rangendo enquanto sobe e as folhas farfalhando |
  | `struggle` | 0,65 s | Cada tentativa de se soltar | As raízes rangendo esticadas e as folhas chacoalhando no ritmo do tremor |
  | `snap` | 0,8 s | As raízes quebram (fuga) | Dois estalos secos de galho, a madeira lascando e os pedaços caindo |
  | `bloom` | 1,1 s | A flor abre (captura) | Um "pop" de folha e notas suaves que sobem num acorde maior, com um brilho no fim |

- **RF-02:** A `CaptureRoots` toca cada som no momento da tabela, no canal `Sfx` (`AudioSettings.SFX_BUS`).

## Critérios de aceite

- [x] Os 5 arquivos existem, no formato dos outros sons da luta.
- [x] Gravada com o Movie Maker, a captura e a fuga tocam cada som junto do movimento.
- [x] O dono ouviu nos vídeos e aprovou ("Ficaram bons").

## Tarefas

- [x] O gerador e os 5 sons (RF-01).
- [x] Os sons na `CaptureRoots` (RF-02).
- [x] Atualizar o README da iniciativa, o `client/SYSTEMS.md` e o `history.md` depois do ok do dono.
