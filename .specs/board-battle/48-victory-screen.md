# 48. A tela de vitória

- **Status:** em andamento (as 3 etapas feitas; os sons aprovados pelo dono em 2026-12-07 pelos `.wav`; a tela ele ainda confere jogando)
- **Depende de:** [47](47-battle-blue-hud.md) e do padrão azul (`ShopStyle`, `HudStyleBox`, `RankedStyle`)

## Contexto

Em 2026-12-07, o dono pediu para "mostrar essa vitória melhor e mais bonita, um barulho para moeda ganha e também do exp ganho", em etapas, com "a melhor experiência possível".

Até aqui, a barra de XP enchia no cartão do Ecobeast, as moedas eram só uma frase no histórico, e o pé da tela mostrava "Você venceu!" com o Voltar. Só a luta competitiva tinha uma tela de resultado (`RankedResult`).

As referências pesquisadas pedem:

- a barra de XP enchendo aos poucos, com um brilho e uma pausa ao subir de nível;
- os números contando e pulsando;
- um toque que adianta tudo, porque a vitória se repete centenas de vezes.

Uma prévia renderizada sobre a luta foi aprovada pelo dono ("Pode implementar").

## Etapas

1. **A tela** (esta fase).
2. **Os sons:** a moeda tilintando a cada passo da contagem, subindo de tom, com um som maior no fim; o XP subindo junto com a barra; um acorde ao subir de nível. Os sons saem de scripts Python, como o `make_success_sound.py`, e o dono ouve os `.wav` antes.
3. **O resto da sequência:** encaixar na tela a subida de nível, a Evolução e a Técnica nova, que hoje aparecem depois, e os outros finais (a captura, a Arena e a Liga com a própria faixa).

## Requisitos (etapa 1)

- **RF-01, quando aparece:** no fim de uma luta vencida (`victory`), fora da luta competitiva e do teste de Técnica. A derrota, a fuga e a captura continuam como estão.
- **RF-02, o fundo:** a luta fica escurecida, com raios dourados girando devagar, um brilho dourado em cima e confete caindo.
- **RF-03, a faixa:** "VITÓRIA!", na faixa dourada da `RankedResult`, que entra pulando. Embaixo dela vem o resumo:
  - contra um Domador: "Você venceu <nome>!";
  - contra selvagens: "Você venceu a luta contra Galecrest!" (ou "contra Galecrest e Ruvo").
- **RF-04, a equipe:** um cartão azul com uma linha por Ecobeast que ganhou XP:
  - o rosto, o nome, a pílula do nível e o "+48 XP";
  - a barra de XP enchendo do ponto de antes até o novo;
  - ao passar do fim, a barra brilha, o nível sobe na pílula, a etiqueta dourada "SUBIU DE NÍVEL!" aparece, e a barra recomeça do zero.
- **RF-05, as recompensas:** dois cartões lado a lado:
  - as moedas da luta inteira (a soma dos eventos `coins_gained`), contando até "+120", com "MOEDAS" embaixo;
  - o XP do Domador contando até "+35 XP", com "DOMADOR · NV 4" embaixo (ou "NV 4 → 5" quando ele sobe).
  - Um cartão sem nada a mostrar não aparece.
- **RF-06, os avisos:** as linhas extras de hoje (a Arena vencida, a Liga, os Marcos e a ilha liberada) ficam embaixo dos cartões.
- **RF-07, a ordem:** a faixa pula; depois o XP de cada Ecobeast, um de cada vez; depois as moedas; depois o Domador; por fim o Continuar dourado aparece.
- **RF-08, o toque:** tocar na tela durante a animação a adianta para o fim. O Continuar só aparece no fim.
- **RF-09, o Continuar:** toca as telas de hoje, na ordem: a subida de nível (com a Evolução e as Técnicas) de cada Ecobeast que subiu e a do Domador. Depois sai da luta, como o Voltar.

## Requisitos (etapa 2)

- **RF-10, a contagem das moedas:** cada passo toca o tilintar curto (`coin_tick.wav`). O tom sobe de 1 a 1,6 vez conforme a contagem avança. No fim toca a moeda com brilho (`coin_total.wav`).
- **RF-11, o XP:** cada passo da barra de cada Ecobeast, e da contagem do XP do Domador, toca o bipe suave (`xp_tick.wav`), com o tom subindo do mesmo jeito.
- **RF-12, o nível:** quando a barra passa do fim, toca o arpejo com o acorde (`level_up.wav`).
- **RF-13, o ritmo:** no máximo um passo a cada 55 ms em cada som, mesmo com o toque adiantando a animação.
- Os sons vão pelo canal dos efeitos (`AudioSettings.SFX_BUS`), que obedece ao volume dos efeitos das Configurações.

## Requisitos (etapa 3)

- **RF-14, o nível na hora:** quando a barra de um Ecobeast passa do fim pela última vez, a tela de vitória pausa.
  - Por cima dela tocam as telas de hoje: a subida de nível, a Evolução (com o Bestiário) e as Técnicas novas.
  - Depois a contagem continua de onde parou.
  - Se ele evoluiu, a linha dele mostra o rosto e o nome novos.
  - O toque que adianta a animação não pula essas telas.
- **RF-15, o nível do Domador:** quando a contagem do XP do Domador termina e ele subiu de nível, a tela pausa para a tela do nível do Domador e depois continua.
- **RF-16, o Continuar:** só sai da luta, porque as telas de nível já tocaram (substitui o RF-09).
- **RF-17, a captura:** a captura também abre a tela, com a faixa "CAPTURA!" e o rosto grande do Ecobeast capturado embaixo dela.
  - O resumo diz para onde ele foi: "Galecrest entrou na equipe." ou "Galecrest foi para o Santuário.".
  - O XP, as moedas e o Domador vêm como na vitória (substitui a parte da captura no RF-01).
- **RF-18, a Arena e a Liga:**
  - a Insígnia conquistada e a linha da Liga ficam em destaque, em dourado e maiores, logo depois dos cartões;
  - o campeão da Liga ganha a faixa "CAMPEÃO!".
  - Os outros avisos (Marcos e ilha nova) continuam embaixo, em cinza.

## Fora do escopo

- O total de moedas do jogador: o `Session` só se atualiza depois de sair da luta.
- A barra do XP do Domador: o servidor não manda o XP atual dele no fim da luta.

## Desenho técnico

- **`VictoryResult`** (`screens/board_battle/victory_result.gd`, `class_name`): um `Control` montado por código, como a `RankedResult`.
  - `open(headline, members, coins, tamer, extra)`, em que cada membro é um `Dictionary` com `species_id`, `name`, `level_before`, `level_after`, `ratio_before`, `ratio_after` e `xp`.
  - Emite `continue_pressed`.
  - Uma só animação (`Tween`) toca a sequência. O toque aumenta a velocidade dela.
- **`board_battle_screen.gd`:**
  - soma as moedas no `coins_gained` (`_coins_won`);
  - no fim vencido, monta os membros pelo `progression`, abre a `VictoryResult` e espera o Continuar;
  - os sinais `level_reached(index)` e `tamer_leveled` pausam a animação. A tela da luta toca o `_celebrate_level` (que devolve a espécie e o nome do fim, para a linha trocar depois da Evolução) ou a tela do nível do Domador, e chama `resume()`;
  - a `VictoryResult` fica por baixo das telas de nível (`move_child`);
  - o Continuar só sai.
- **A faixa e o destaque:** `ribbon_text` ("VITÓRIA!", "CAPTURA!" ou "CAMPEÃO!") e `hero_species_id` (o rosto grande da captura) são definidos antes do `open`; o `open` recebe `highlights` (as linhas douradas) além de `extra`.
- **Os sons:** `client/assets/sounds/victory/make_victory_sounds.py` gera os 4 `.wav` com a biblioteca padrão do Python, no chip do `success.wav`. A `VictoryResult` tem um `AudioStreamPlayer` para cada contagem e um para os toques maiores. O `_tick` limita o ritmo e sobe o `pitch_scale`.
- **A faixa:** o desenho da `RankedResult` passa a ser `RankedResult.draw_ribbon(canvas, won)`, que as duas usam.

## Verificação

- Prints renderizados da tela no meio da contagem e no fim, sem servidor de luta.
- Os scripts carregam sem erro novo.
- **Com o dono:** uma vitória contra um selvagem e uma contra um Domador.
