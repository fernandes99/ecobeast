# energy — a energia do Domador

A energia limita quantas lutas o jogador faz seguidas. Cada luta contra um Ecobeast selvagem ou contra um Domador NPC gasta 1 ponto assim que começa. A energia vai até 10 e volta 1 ponto a cada 10 minutos. Com 0, o Explorar e o Desafiar ficam fechados até ela voltar, ou até o jogador recarregar com Pérolas.

- **Status:** implementada (spec aprovada pelo dono em 2026-12-11; falta ele conferir no jogo e revisar o preço e o teto)
- **Roadmap:** linha 117

## Contexto

Em 2026-12-09, o dono pôs no roadmap "a energia que limita quanto se joga seguido (como nos jogos mobile), com mais facilidade para quem paga". Em 2026-12-10, ele explicou o motivo: "A ideia aqui é fazer com que o jogador tenha um freio no jogo [...] Considerando que o jogo será online e eu vou ter um gasto para manter o servidor, vou precisar dessa mecanica de energia por enquanto e também para ir validando o jogo."

O que existe hoje:

- **As lutas que o jogador começa** passam por quatro rotas de `POST /v1/me/board-battle/`: `wild` (o selvagem, também o hostil que encosta), `tamer` (o Domador NPC do mapa sorteado), `island-tamer` (o Domador fixo de uma ilha, inclusive os das salas de Arena) e `challenge` (o Desafiar, aberto pela tela Viagem). A Liga (`/v1/me/league/fight`), a Glória (`board-battle/ranked`) e as lutas de teste (`board-battle`, `skill-test` e o modo deus) são outras rotas.
- **Explorar** começa por `POST /v1/me/exploration`, que gera um mapa sorteado novo ou abre uma ilha fixa.
- **O nível do Domador** sobe no fim da luta, pelo `TamerLevelService.award`, que hoje dá moedas e, nos múltiplos de 5, Esferas.
- **As Pérolas** ([premium-currency](../premium-currency/README.md)) já têm saldo e histórico no servidor (`players.pearls`, `pearl_ledger`, `changePearls`). A pílula da Home e a Loja em Pérolas ainda estão planejadas.
- **A tela da luta** já sabe mandar o jogador ao Hub no fim (`_exits_to_hub()` em `board_battle_screen.gd`, com o botão "Voltar ao Hub").

## O que o dono decidiu

| Decisão | Nas palavras dele, ou o motivo |
| --- | --- |
| Máximo de 10, com 1 ponto a cada 10 minutos | "a energia inicialmente vai aumentar a cada 10 minutos uma energia, e no maximo vamos ter até 10 de energia" |
| Cada luta gasta 1 ponto quando começa, termine como terminar | "toda a luta que for iniciada com ecobeast (até as que o usuário correu, capturou, ganhou ou perdeu vão contar), a ideia é que ao iniciar a luta já tenha uma energia gasta" |
| Só gastam as lutas contra selvagens e contra Domadores NPC, por enquanto | "Vamos gastar apenas no domadores NPC e a luta com os selvagens por enquanto." A Liga, a Glória e abrir um mapa novo ficam de fora |
| As lutas das Arenas (os Domadores de treino e o Mestre) também gastam | "Sim, gastam". Elas passam pela mesma rota dos Domadores das ilhas (`island-tamer`) |
| Com 0, o Explorar fica fechado | O dono escolheu essa entre três opções: explorar sem lutar, fechar o Explorar ou deixar as lutas forçadas de graça |
| Se a energia chega a 0 durante a exploração, o jogador volta ao Hub quando a luta acaba | Escolha do dono. Assim, o mapa nunca precisa de um modo "sem luta" |
| Subir de nível de Domador dá energia, mas só 5 | "Subir de nível de Domador, mas enche só 5 de energia" |
| Recarga direta com Pérolas | O dono escolheu a recarga direta (o "+" da pílula) em vez de um item de energia na Loja |
| O anúncio fica para a `monetization` | "e o anuncio, isso ai" |

## Objetivos

1. Um freio que o servidor controla: nenhuma luta contra selvagem ou Domador NPC começa sem gastar 1 ponto, e nenhum cliente consegue lutar sem energia.
2. O jogador sempre sabe quanta energia tem e quanto falta para o próximo ponto.
3. Quando a energia acaba, o jogador entende o motivo e vê as duas saídas: esperar ou recarregar.
4. Números para validar o jogo: quantas lutas cada jogador faz e quanta energia compra.
5. Os valores (máximo, tempo, bônus do nível, recarga e preço) mudam pelo painel do Supabase, sem publicar o app de novo.

## Fora do escopo

- **Gastar energia na Liga, na Glória ou ao abrir um mapa.** Pode entrar depois, mudando só as rotas.
- **O anúncio recompensado** fica para a `monetization` (roadmap 119).
- **Ganhar energia por missão, baú ou presente.**
- **Itens de energia** na Mochila ou na Loja: o dono escolheu a recarga direta.
- **Avisar o jogador quando a energia enche.** É uma notificação do celular, que o jogo ainda não tem.

## Anti-objetivos

- O cliente decidir quanto de energia o jogador tem.
- Duas lutas começadas ao mesmo tempo gastarem o mesmo ponto.
- O jogador perder energia numa luta que o servidor recusou (posição errada, sem equipe).
- O jogador ficar preso num mapa sem poder lutar nem sair.
- Pagar e a energia não chegar, ou a energia chegar sem descontar as Pérolas.

## Abordagens

**Como guardar a energia.** Há um caminho só que faz sentido. O `players` guarda o saldo e a hora a partir da qual o tempo conta, e o servidor calcula o tempo recarregado toda vez que lê ou gasta. Um trabalho no servidor somando 1 ponto a cada 10 minutos para cada jogador custaria servidor à toa, e o Render dorme quando ninguém está usando.

**Como as Pérolas viram energia:**

| Abordagem | O que é | Por que não (ou sim) |
| --- | --- | --- |
| **A. Item de energia** | Um item na Loja, comprado com Pérolas e usado pela Mochila | Também poderia vir de missão ou de anúncio, mas comprar e usar são dois passos |
| **B. Recarga direta** | O "+" da pílula de energia abre "+10 de energia por N Pérolas", numa rota própria | **Escolhida pelo dono.** É o padrão dos jogos mobile, com um toque só |

**Onde a energia acaba.** O dono comparou três caminhos: explorar sem lutar, fechar o Explorar com 0, ou as lutas forçadas acontecerem de graça. Ele escolheu fechar o Explorar com 0 e mandar o jogador ao Hub quando a luta deixa a energia em 0.

## O desenho

O topo da Home, com a pílula de energia ao lado das moedas. O visual final sai da prévia da [fase 2](02-energy-hud.md):

```
┌────────────────────────────────┐
│ (perfil)  [● 1.250 +] [ϟ 7/10 +] ⚙
│                        +1 em 06:12
```

Ao tocar no Explorar ou no Desafiar com 0 de energia:

```
╭──────────────────────────────╮
│        Sem energia           │
│  +1 de energia em 08:41      │
│  [ Recarregar: +10 por ◌ 20 ]│
│           Fechar             │
╰──────────────────────────────╯
```

No fim de uma luta que deixou a energia em 0, o resultado mostra "Sem energia." e oferece só o botão "Voltar ao Hub".

## Fases

| # | Fase | O que entrega | Status |
| --- | --- | --- | --- |
| 01 | [energy-balance](01-energy-balance.md) | O saldo, o tempo, o gasto nas quatro rotas, o Explorar fechado com 0, os +5 do nível, os contadores e a rota de teste | implementada |
| 02 | [energy-hud](02-energy-hud.md) | A pílula na Home (com prévia antes), o aviso "Sem energia", o Explorar e o Desafiar apagados, a volta ao Hub e os botões do F5 | implementada |
| 03 | [energy-refill](03-energy-refill.md) | A recarga com Pérolas: a rota, o "+" da pílula e o botão no aviso | implementada |

Desenho comum em [architecture.md](architecture.md).

## Em aberto

- **O preço da recarga** (20 Pérolas por +10) e o teto de 99 são _a revisar_ pelo dono. Os dois ficam no `energy_rules`.
- **Mostrar a energia em Explorar**, por exemplo o custo no cartão Enfrentar, fica para depois de o dono testar a fase 2.
