# 03. Explorar toca a lista

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01](01-music-data.md)

## Contexto

Com a lista de cada hexágono no mapa, Explorar troca a música conforme o Domador anda ([architecture](architecture.md#no-jogo)).

## Requisitos

- **RF-01:** `Music.play_list(slugs)` toca uma música sorteada da lista, numa cópia do stream com `loop = false`. Quando ela acaba, sorteia outra, nunca a mesma de antes se a lista tiver 2 ou mais.
- **RF-02:** Se a música que toca já é da lista nova, nada muda. Senão, a de agora some e a nova entra, em 1,5 s.
- **RF-03:** A tela Explorar numa ilha chama `play_list` com a lista do hexágono do Domador sempre que ele muda de hexágono, ao abrir o mapa e ao voltar da luta. Hexágono sem lista toca a `explore.ogg` (`play_explore`), com a mesma troca suave.
- **RF-04:** Um slug sem arquivo é pulado (com um aviso no console), e uma lista sem nenhum arquivo toca a `explore.ogg`.
- **RF-05:** O mapa sorteado, a luta, a vitória e a Home não mudam.

## Critérios de aceite

- [ ] Numa ilha com a cidade e o campo pintados, andar da cidade para o campo troca a música suavemente, e voltar troca de novo.
- [ ] Parado na cidade, quando a música acaba, entra a outra da lista.
- [ ] Depois de uma luta, volta a música da lista do hexágono.
- [x] Uma cena sem janela conferiu o `play_list` (a lista toca, a mesma lista não troca, a lista vazia volta à música de Explorar com a troca suave, o fim de uma puxa a próxima e a luta limpa a lista) e o `ExplorationMap.music_of`, e a tela Explorar compila.

## Notas da implementação

- Voltar para a lista de antes no meio da troca inverte a troca (`Music._reverse`): a música que sumia volta de onde estava, sem recomeçar.
- O mapa sorteado continua chamando o `play_explore` direto, sem a troca de 1,5 s, e entra em 1 s na volta da luta, como antes.
- Depois de uma luta, a lista recomeça com uma música sorteada, que pode ser a mesma de antes, do começo.

## Desenho técnico

- **Alterar:** `client/core/autoload/music.gd`, `client/screens/exploration/exploration_screen.gd` e o `MapData` (ou onde o mapa de Explorar é lido) com o `music`.

## Tarefas

- [x] O `Music` com a lista e a troca suave.
- [x] A tela Explorar chamando pela lista do hexágono.
