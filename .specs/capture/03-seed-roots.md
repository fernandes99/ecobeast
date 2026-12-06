# 03. A Semente e as raízes

- **Status:** concluída (falta o dono conferir no celular)
- **Depende de:** [02-capture-screen](02-capture-screen.md) e [item-icons 04](../item-icons/04-pixellab.md)

## Contexto

Em 2026-12-06, o dono quis repensar a Esfera, que lembrava demais a referência. Claude sugeriu objetos (Semente, Laço, Amuleto, Apito, Oferenda) e gestos; o dono escolheu a Semente e só a mudança visual e de nome: "não vamos mexer no algoritmo". Ele mesmo descreveu a captura nova: "vai ter as raízes que vão prender o ecobeast no hexágono e ele vai balançar tentando se soltar até 3x, e se conseguirmos capturar ele vai ficar preso, se não ele vai se soltar". Claude mostrou dois GIFs gravados no tabuleiro (a captura e a fuga), e o dono aprovou ("Aprovo, pode aplicar").

Claude avisou que as 3 tentativas lembram o ritmo das tremidas da referência, que a [02](02-capture-screen.md) tinha tirado de propósito, e sugeriu variar o número na captura também; o dono manteve as 3.

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| A Esfera vira Semente: Semente de Vínculo, Semente Reforçada e Semente Suprema, na categoria Sementes | Dono | "Gostei da Semente" |
| Só o nome, a arte e a animação mudam: a fórmula, o bônus, os preços e a resposta do servidor ficam iguais | Dono | "não vamos mexer no algoritmo" |
| A captura acontece no tabuleiro, no hexágono do Ecobeast, sem a tela por cima nem o anel | Dono | "raízes que vão prender o ecobeast no hexágono" |
| A Semente cai aos pés dele e afunda; as raízes saem da terra e enrolam o corpo, sem cobrir o rosto | Claude, aprovado na prévia | O Ecobeast continua reconhecível enquanto luta |
| Ele tenta se soltar 3 vezes; capturado, fica preso, as raízes brilham e abre uma flor | Dono | "até 3x, e se conseguirmos capturar ele vai ficar preso" |
| Na fuga, as raízes quebram numa das 3 tentativas, sorteada pelo cliente | Claude | O servidor só diz se deu certo; a tentativa é só o efeito |
| Os slugs (`bond_sphere`, `spheres_used`...) e os nomes no código (`capture_bonus`, `CaptureItem`) não mudam | Claude | Ids e slugs são estáveis, e o jogador não os vê |
| A semente da animação é uma só, desenhada por código, menor que o ícone | Claude | O ícone de 32×32 ficaria do tamanho do Ecobeast no tabuleiro |
| Os 3 ícones vêm do PixelLab, no estilo dos outros 16 | Dono | Aprovou junto com a prévia |

## Requisitos

**Nomes**

- **RF-01:** No banco, os itens 1, 2 e 3 se chamam Semente de Vínculo, Semente Reforçada e Semente Suprema, com as descrições "A semente básica para capturar um Ecobeast.", "Captura com mais facilidade que a Semente de Vínculo." e "A semente mais forte: captura com o dobro de facilidade.".
- **RF-02:** A categoria 1 se chama Sementes, e os contadores 5 e 6, Sementes usadas e Na primeira Semente.
- **RF-03:** Os textos do cliente que diziam Esfera dizem Semente (a Mochila vazia e o perfil).

**Ícones**

- **RF-04:** `assets/items/bond_sphere.png`, `reinforced_sphere.png` e `supreme_sphere.png` são as Sementes do PixelLab, em 32×32, passadas pelo `tidy.py`.

**Animação**

- **RF-05:** O evento `capture_attempted` toca a captura no hexágono do alvo: a Semente cai aos pés dele e afunda soltando terra, e as raízes crescem do chão.
- **RF-06:** As raízes de trás ficam atrás do Ecobeast, as da frente na frente; as de cima acompanham o corpo quando ele balança.
- **RF-07:** Ele tenta se soltar com um tremor; entre as tentativas há uma pausa.
- **RF-08:** Capturado: 3 tentativas, as raízes clareiam, uma flor abre na ponta e sobe "Capturado!" em verde. Ele fica preso até o fim da luta.
- **RF-09:** Escapou: na tentativa sorteada (1 a 3), as raízes quebram e caem, ele dá um pulinho e sobe "Escapou!" em vermelho; as raízes somem.
- **RF-10:** A animação dura perto de 5 s com captura; o resto do turno (o histórico e os eventos do inimigo) só aparece depois.
- **RF-11:** A tela por cima (`CaptureOverlay`) e o anel (`CaptureRing`) saem do projeto.
- **RF-12:** As cores das raízes, da terra, das folhas, da flor e da semente ficam no `UiPalette`.

## Critérios de aceite

- [x] O banco não tem mais nenhum texto com "Esfera" (conferido coluna por coluna no schema `ecobeasts`), e os textos do cliente e do servidor também não.
- [x] Com captura, o Ecobeast fica preso pelas raízes, com a flor (gravado com o Movie Maker).
- [x] Com fuga, as raízes quebram e somem (gravado). O inimigo agir depois vem do `await` no `_show_turn`, como antes; não foi visto numa luta de verdade.
- [x] A animação funciona com e sem as folhas da espécie (o Ruvo e o Hopling, gravados).
- [x] O projeto abre sem erros, e os arquivos novos não dão avisos de script.
- [ ] O dono confere no celular.

## Desenho técnico

**Criar**

- `server/prisma/migrations/<data>_seed_names/migration.sql`: os `UPDATE` de RF-01 e RF-02.
- `client/screens/board_battle/capture_roots.gd`: `CaptureRoots`, um `Node2D` que desenha as raízes, a terra, a semente e a flor em pixels do tabuleiro (cada pixel um quadrado, com o contorno `#1E1428`), com uma instância atrás e outra na frente.

**Alterar**

- `BoardView`: `capture(key, success)`, aguardada com `await`, que monta as duas `CaptureRoots` em volta do Ecobeast e toca a sequência.
- `board_battle_screen.gd` e `.tscn`: `capture_attempted` chama a `capture` do tabuleiro; sai o `CaptureOverlay`.
- `UiPalette`: as cores da captura.
- `bag_screen.gd` e `profile_screen.gd`: os textos.
- `server/prisma/seed-data/`: não muda (é a foto da carga inicial).

**Apagar**

`capture_overlay.gd`, `.tscn`, `capture_ring.gd` e os `.uid`.

## Verificação

Uma cena temporária grava a captura e a fuga com o Movie Maker do Godot, com e sem as folhas da espécie. O dono confere no celular.

## Tarefas

- [x] Migration dos nomes e textos do cliente (RF-01 a RF-03).
- [x] Ícones (RF-04): os candidatos 4, 28 e 62 de uma geração de 64, com a etiqueta `ecobeast-item-icons`; a Suprema perdeu um brilho solto, e a Reforçada uma cor, para ficar em 16.
- [x] `CaptureRoots` e `BoardView.capture` (RF-05 a RF-12). As raízes são filhas do Ecobeast (`token`), e as de trás usam `show_behind_parent`; num `front.png`, maior, a grossura dobra. O texto do resultado sobe pelo `float_number`.
- [x] Remover o temporário; atualizar o glossário, o GDD, o TELAS, o README da iniciativa, o `CLAUDE.md`, o `client/SYSTEMS.md` e o `history.md`.
