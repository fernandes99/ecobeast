# 04. Os sons do alerta

- **Status:** concluída (falta o dono ouvir no jogo)
- **Depende de:** [03-hostile-chase](03-hostile-chase.md) (o `HostileWatch`) e [creature-sounds](../creature-sounds/README.md) (o `call.wav` de cada Ecobeast)

## Contexto

Ver o [README](README.md). Em 2026-12-07, depois de testar os hostis, o dono pediu "um som de quando ele entrar em alerta e um som do proprio eco quando entra em alerta", para "deixar algo bem bacana", com prévia antes. Claude mandou 3 alertas no chip de videogame antigo dos sons dos Ecobeasts (o "di-DING!", o "fuiip!" e o "tan-tan!"), cada um seguido do grito dos 6 hostis, e o dono escolheu o B, o "fuiip!": um estalo e um assobio que sobe rápido, como um susto.

O som de cada Ecobeast já existe (`res://assets/creatures/<slug>/call.wav`, [creature-sounds/03](../creature-sounds/03-all-calls.md)), mas ainda não tocava em nenhum lugar do jogo. É aqui que ele toca pela primeira vez.

## Escopo

- O som do alerta, gerado por script.
- O alerta e o grito do Ecobeast quando o "!" amarelo aparece.

## Fora do escopo

- Som na perseguição (o "!" vermelho), no "?" ou na luta.
- Tocar o `call.wav` em outros lugares (ao selecionar, ao entrar na luta): continua fora, como no README da creature-sounds.
- Mudar o barulho dos selvagens (`CreatureNoise`).

## Requisitos

- **RF-01:** O alerta é o `res://assets/sounds/ui/alert.wav`, gerado por `res://assets/sounds/ui/make_alert_sound.py` (só a biblioteca padrão do Python; rodar de novo dá o mesmo arquivo): um estalo de ruído de 30 ms e um pulso que sobe de 520 a 2100 Hz em 0,16 s, com a oitava de baixo em triângulo, e um agudo de 2100 Hz que se apaga, tudo no chip dos sons dos Ecobeasts (44,1 kHz, mono, 16 bits, 4 amostras por passo, 64 degraus de volume).
- **RF-02:** Quando um hostil vai de `IDLE` para `WARN`, o `HostileWatch` toca o alerta e, `CALL_DELAY` (0,3 s) depois, o `call.wav` da espécie dele. Os dois saem de um `AudioStreamPlayer2D` filho do sprite, no canal `Sfx`, com o lado da tela pelo `panning_strength` e sem perder volume com a distância (como o `CreatureNoise`).
- **RF-03:** Um hostil não toca de novo antes de `SOUND_GAP` (10 s) desde o último alerta dele, para o Domador que entra e sai da visão não ouvir o som em sequência. O "!" aparece do mesmo jeito.
- **RF-04:** Sem o `call.wav` da espécie, toca só o alerta, sem aviso no console. Se o sprite sai do mapa antes do grito, o grito não toca.

## Critérios de aceite

- [x] A prévia do alerta B com o grito dos 6 hostis, aprovada pelo dono no chat (2026-12-07).
- [ ] Chegando a 3 hexágonos de um hostil, o "fuiip!" toca junto do "!" amarelo e, logo depois, o grito dele, do lado da tela em que ele está.
- [ ] Saindo e voltando à visão em menos de 10 s, o "!" reaparece sem som.
- [x] O `make_alert_sound.py` gera o mesmo `alert.wav` ao rodar de novo.
- [x] O projeto abre no editor sem erros nem avisos de script.

## Desenho técnico

- `res://assets/sounds/ui/make_alert_sound.py` e `alert.wav`: o RF-01.
- `res://screens/exploration/hostile_watch.gd`: o `slug` e o último alerta no `Watch`, um relógio que anda no `update` e o `_play_alert`, com as constantes `ALERT_SOUND`, `CALL_PATH`, `CALL_DELAY` e `SOUND_GAP`.

## Verificação

```powershell
python -I client/assets/sounds/ui/make_alert_sound.py
```

Depois, no jogo, com um hostil perto (o F4 tem o "Spawn hostil").

## Tarefas

- [x] O gerador e o `alert.wav`.
- [x] O som no `HostileWatch`.
- [x] O `client/SYSTEMS.md` e o `.specs/history.md`.
