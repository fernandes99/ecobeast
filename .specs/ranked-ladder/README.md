# ranked-ladder

As divisões e o ranking do competitivo. A Glória passa a ter cinco divisões, cada uma em três degraus (Bronze III a Diamante I), e a derrota tira uma parte da Glória que muda com a divisão: pouco nas primeiras e mais nas últimas. A tela de Batalha mostra a divisão e quanto falta para o próximo degrau, o VS mostra quanto se ganha e quanto se perde, o resultado avisa quando se sobe ou se cai, e o Ranking lista os melhores com a sua posição sempre à vista. Não há temporadas.

## Contexto

Em 2026-12-09, o dono pediu: "vamos fazer agora o ranked-ladder". A linha do roadmap trazia o ranking dos melhores em Glória, as divisões e as temporadas.

Sobre o porquê, o dono disse: "Eu quero que ele sinta que pode estar no ranking e se esforce e entenda as mecanicas para conseguir ganahr no competitivo. Além de ter um motivo de jogar as batalhas e subir de divisão." E sobre as temporadas: "Não vamos ter temporadas por agora."

O que existe hoje (a [competitive](../competitive/README.md)):

- **A Glória** mora em `ranked_profiles.glory`, com o índice em (`glory`, `team_level_sum`). Começa em 0 e nunca fica negativa.
- **A conta** (`server/src/domain/ranked/glory.ts`): `gloryStake` dá 30 entre iguais, de 5 a 60; o atacante ganha `win` ou perde `loss`; o defensor vencido perde `floor(win / 2)`; o Domador sombra não perde nada. O fim da luta (`RankedService.close`) usa a Glória dos dois na hora do fim.
- **A tela de Batalha** ([competitive/06](../competitive/06-ranked-blue.md)): o cartão dourado da Glória, o time, o Buscar batalha e o rodapé com o Voltar e o Histórico; a busca, o VS e a tela de resultado com a Glória contando.

## Objetivos

1. Uma meta sempre perto: o próximo degrau fica a 100 de Glória, umas 3 ou 4 vitórias.
2. Subir no começo é fácil e ficar no alto é difícil: quem vence metade das lutas sobe sozinho até a Platina e para ali; no Diamante só fica quem vence mais da metade.
3. O jogador se ver no ranking, mesmo longe do topo.
4. O jogador entender por que ganhou ou perdeu cada ponto.

## Fora do escopo

- As temporadas (do dono). A Glória não volta a zero.
- As recompensas por divisão ou por posição (a `ranked-rewards`, no roadmap).
- O ranking por amigos, por região ou por Elemento.
- Mudar a busca: ela continua pela Glória e pelo nível, sem olhar a divisão.
- O Domador sombra mais forte nas divisões altas. Se as lutas contra ele levarem qualquer um ao Diamante, isso vira uma iniciativa própria.

## Anti-objetivos

- O jogador ter medo de lutar por cair de divisão no começo.
- Uma divisão alta que qualquer um alcança só por jogar muito.
- O número que o VS promete ser diferente do que a luta dá.
- O ranking pesar quando a base crescer.

## Abordagens

| Abordagem | O que é | Por que não (ou sim) |
| --- | --- | --- |
| A. A divisão segue a Glória | Faixas fixas de Glória; cai de divisão quem sai da faixa | Simples, mas cair por uma derrota azarada no começo frustra |
| B. Faixas fixas com piso | Ao chegar a uma divisão, a Glória não desce abaixo do começo dela | Proposta de Claude. O dono gostou das faixas, mas quis que ainda desse para cair |
| **B do dono. Faixas fixas e a derrota pesando pela divisão** | Faixas fixas, sem piso; a derrota tira uma porcentagem da perda normal que cresce com a divisão (40% no Bronze até 125% no Diamante) | **Escolhida pelo dono**: "ainda vai poder cair de faixa, mas para cada faixa ele vai perder menos glória, assim fica mais dificil descer nas faixas iniciais e mais facil nas faixas finais, só os melhores vão ficar nas faixas finais" |
| C. A divisão pela posição | Os 10% melhores são Ouro, e assim por diante | Com poucos jogadores, a divisão pularia sem o jogador fazer nada |

## As divisões

| Divisão | Glória | Uma derrota tira |
| --- | --- | --- |
| Bronze III, II, I | 0 a 299 | 40% da perda normal |
| Prata III, II, I | 300 a 599 | 60% |
| Ouro III, II, I | 600 a 899 | 80% |
| Platina III, II, I | 900 a 1.199 | 100% (a conta de hoje) |
| Diamante III, II, I | 1.200 em diante | 125% |

Cada degrau tem 100 de Glória; o Diamante I vai de 1.400 para cima. A vitória não muda. Entre iguais, uma vitória dá 30 e uma derrota tira 12 no Bronze, 30 na Platina e 38 no Diamante.

## O desenho

A tela de Batalha, com a divisão no cartão da Glória e o Ranking no rodapé:

```
┌────────────────────────────┐
│           Batalha          │
│ ╭────────────────────────╮ │
│ │ (🛡II) Prata II     440 │ │  o escudo na cor da divisão
│ │ ▓▓▓▓▓▓░░░░ 40 / 100    │ │  até a Prata I
│ ╰────────────────────────╯ │
│        TIME DE BATALHA     │
│      ...                   │
│     [ BUSCAR BATALHA ]     │
│ (←)    (🏆 Ranking) (📜)   │
└────────────────────────────┘
```

O Ranking, com a sua linha presa embaixo:

```
┌────────────────────────────┐
│ Ranking                (?) │
│ 🥇 1  Tomás   Diamante I 1.612 │
│ 🥈 2  Lia     Diamante II 1.388│
│ 🥉 3  Davi    Diamante III 1.240│
│    4  ...                  │
│ ────────────────────────── │
│   27  Você  Prata II  440  │
│ Faltam 12 para passar Rui  │
│ (←)                        │
└────────────────────────────┘
```

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| Sem temporadas, por enquanto | "Não vamos ter temporadas por agora." |
| Divisões por faixas fixas de Glória, que dá para perder | "vamos de B, mais ainda vai poder cair de faixa" |
| A derrota tira menos nas primeiras divisões e mais nas últimas | "para cada faixa ele vai perder menos glória [...] só os melhores vão ficar nas faixas finais" |
| O ranking com os melhores e a sua posição, o "+34 / −26" no VS e o aviso de subir ou cair no resultado | Aceitos no desenho de 2026-12-09 ("pode escrever a spec") |

## Escolhas de Claude (_a revisar_)

| Decisão | Motivo |
| --- | --- |
| Os nomes Bronze, Prata, Ouro, Platina e Diamante, com três degraus de 100 de Glória (III, II e I) | Do roadmap ("Bronze, Prata..."); degraus de 100 dão uma meta a 3 ou 4 vitórias |
| As porcentagens 40, 60, 80, 100 e 125 | Quem vence metade das lutas para na Platina, onde ganhar e perder empatam; acima, perde mais do que ganha |
| A perda do defensor vencido também usa a porcentagem da divisão dele | A regra vale para todos os lados, e ninguém nas primeiras divisões é derrubado por ataques |
| Toda perda é de pelo menos 1 | A derrota nunca sai de graça |
| As divisões são uma tabela do catálogo (`ranked_divisions`), editável pelo painel do Supabase | São dados de design, como os níveis do Domador |
| A conta do fim usa a Glória dos dois guardada na hora da busca, e o VS mostra o que a luta vale | O número que o VS promete é o que a luta dá, mesmo se alguém atacou o defensor no meio |
| O ranking lista os 50 melhores com o time completo; empates dividem a posição | Basta para ver o topo; quem não tem time não aparece na busca, então também não no ranking |
| A sua linha fica presa embaixo, com "Faltam N para passar Fulano" | O jogador vê que dá para subir e quem está logo à frente |
| O botão "?" do Ranking abre "Como funciona", com as divisões, as faixas, as porcentagens e as regras da Glória | O dono quer que o jogador entenda as regras |
| O escudo da divisão é desenhado pelo código, na cor da divisão e com o III, o II ou o I | Sem gastar o PixelLab agora; um ícone desenhado pode vir depois |
| A Glória dos jogadores de hoje fica como está | A divisão é calculada pela Glória, e ninguém perde nada |

## Fases

| # | Fase | Assunto | Status |
| - | --- | --- | --- |
| 1 | [01-divisions-rules](01-divisions-rules.md) | O catálogo `ranked_divisions`, a divisão pela Glória, a derrota pesando pela divisão, a conta pela Glória da busca e a divisão no perfil, na busca e no fim | concluída |
| 2 | [02-leaderboard-route](02-leaderboard-route.md) | A rota do Ranking: os 50 melhores, a sua posição e quem está logo à frente | concluída |
| 3 | [03-division-screens](03-division-screens.md) | A divisão no cartão da Glória, o "+34 / −26" no VS e o subir ou cair no resultado | concluída (falta o dono conferir) |
| 4 | [04-ranking-screen](04-ranking-screen.md) | A tela do Ranking, com a sua linha presa, e o "Como funciona" | concluída (falta o dono conferir) |
