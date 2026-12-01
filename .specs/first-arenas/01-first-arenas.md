# 01. A Arena Garra, a Arena Colmeia e o Mestre por último

- **Status:** concluída (falta o dono pôr os prédios em Liora e conferir no jogo)
- **Depende de:** [auralis/05](../auralis/05-arenas.md), [arena-rooms](../arena-rooms/)

## Contexto

Ver o [README](README.md).

## Decisões

| Decisão | Motivo |
| --- | --- |
| O Mestre de uma Arena recusa a luta enquanto o jogador não venceu os outros Domadores da ilha postos na sala dela: "Vença os Domadores da Arena antes: falta 1." (ou "faltam N") | O "serão realizados antes dos mestres" do dono; a sala já diz quem é de treino |
| A regra do Mestre vem antes do nível máximo da Arena | O jogador não chega no Mestre sem passar pelos de treino, que já barram o nível |
| Os de treino não contam para abrir a ilha seguinte (`counts_for_unlock` falso); os Mestres contam | A ilha já pede as Arenas, e o Mestre já pede os de treino |
| A Arena Colmeia usa o símbolo `flora` | Não há símbolo de Inseto entre os 15; a folha verde-amarela lembra a colmeia no campo |

## As Arenas

| Arena | Ordem | Sala | Insígnia | Domador | Equipe (1×1) |
| --- | --- | --- | --- | --- | --- |
| Arena Garra (Instinto) | 1 | 1169 | `beast`, #C8843A | Téo | Puffcoo 7, Snekit 8 |
| | | | | Marta | Hopling 8, Snekit 9 |
| | | | | Brígida (Mestra) | Hopling 10, Snekit 11, Snekit 12 |
| Arena Colmeia (Inseto) | 2 | 1171 | `flora`, #9BC53D | Lino | Bumbit 10, Prayling 11 |
| | | | | Vera | Budflit 11, Bumbit 12 |
| | | | | Davi | Prayling 11, Budflit 12 |
| | | | | Otávio (Mestre) | Bumbit 12, Prayling 13, Cheerwing 14 |

Os 7 são NPCs pessoas novos (`arena_teo` a `arena_otavio`), com a aparência, a voz e a fala padrão, postos nas salas: os de treino no campo e o Mestre no tapete. As salas ganham o nome da Arena.

## Requisitos

- **RF-01:** `trainersLeft` e `trainersFirstText` em `src/domain/arenas/trainers-first.ts`.
- **RF-02:** o `IslandTamersService.find` recusa o Mestre com 409 enquanto falta vencer um Domador de treino da sala.
- **RF-03:** a migration `first_arenas` cria os 7 NPCs, a aparência, os Domadores, as equipes, os NPCs nas salas e as 2 Arenas de Liora.

## Critérios de aceite

- [x] O teste de unidade da regra e o e2e `arenas` (o Mestre recusado antes do de treino).
- [x] O catálogo do jogo carrega sem erros com os 7 NPCs, todos com aparência.
- [ ] O dono põe em Liora 2 prédios de Arena ligados às salas Arena Garra e Arena Colmeia, publica e vence as duas.

## Como ligar no F2

No mapa de Liora, ponha 2 prédios de Arena (a Arena fortaleza ou a Arena coliseu), escolha a sala Arena Garra num e a Arena Colmeia no outro, no campo Sala, salve e publique. As Arenas já existem: a janela Arena / Liga mostra cada uma pronta.
