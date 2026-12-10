# 03. A divisão na tela de Batalha, no VS e no resultado

- **Status:** concluída (falta o dono conferir no jogo)
- **Prévia:** [mockups/1_batalha.png](mockups/1_batalha.png), [mockups/4_vs.png](mockups/4_vs.png), [mockups/5_resultado_subiu.png](mockups/5_resultado_subiu.png) e [mockups/6_resultado_caiu.png](mockups/6_resultado_caiu.png)
- **Depende de:** [01-divisions-rules](01-divisions-rules.md), [competitive/06](../competitive/06-ranked-blue.md)

## Contexto

Com a divisão e o `stake` vindo do servidor, o jogo mostra onde o jogador está, quanto falta para o próximo degrau, quanto a luta vale e quando ele sobe ou cai.

## Escopo

- `client/screens/ranked/ranked_style.gd` (o escudo da divisão), `ranked_screen.gd` (o cartão da Glória), `ranked_match_card.gd` (o VS) e `ranked_result.gd` (o resultado).
- Os modelos do competitivo em `client/domain/models/` e as chamadas do `Session`.

## Fora do escopo

- A tela do Ranking e o botão dela ([04](04-ranking-screen.md)).

## Requisitos

- **RF-01 (a prévia):** antes de aplicar, Claude manda ao dono a prévia das três telas com dados de mentira (o cartão da Glória, o VS e o resultado subindo e caindo de divisão), e só aplica depois do ok.
- **RF-02 (o escudo):** `RankedStyle.division_badge(division_id, step, side)` desenha o escudo na `color_hex` da divisão, com o aro mais escuro e o III, o II ou o I no meio, em branco com contorno.
- **RF-03 (o cartão da Glória):** o escudo da divisão, o nome com o degrau ("Prata II") e a Glória; embaixo, a barra do degrau e "40 / 100 até a Prata I" (a Glória menos o `step_min`, sobre o tamanho do degrau). No Diamante I, sem barra: "A divisão mais alta.". As Vitórias e as Defesas continuam.
- **RF-04 (o VS):** entre "Iniciando batalha..." e a barra dos 5 s, "Vitória +34 · Derrota −26", com o +34 em verde e o −26 em vermelho, pelo `stake` da busca.
- **RF-05 (o resultado):** com `division_before` diferente de `division`, embaixo do cartão da Glória entra uma faixa com o escudo novo e "Subiu para Prata III!" (dourada) ou "Caiu para Bronze I" (vermelha), que entra depois da Glória terminar de contar.

## Critérios de aceite

- [x] A prévia foi gerada, mas o dono pediu para seguir com todas as fases e revisar no fim ("Pode seguir com todas as fases, no final eu reviso").
- [x] Um jogador com 440 de Glória vê "Prata II" e "40 / 100 até Prata I"; um com 1.450, "Diamante I" e "A divisão mais alta.".
- [x] O VS mostra o `stake` que a busca devolveu.
- [x] A vitória que passa de 290 para 320 mostra "Subiu para Prata III!"; a luta que não muda de divisão não mostra a faixa.
- [x] O jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- A prévia saiu de uma cena temporária que pôs as telas num `SubViewport` de 720 × 1280, com um serviço de mentira no `Session` e o catálogo de uma cópia do servidor; a cena foi apagada. As capturas estão em `mockups/`.
- O texto da barra ficou sem o artigo ("40 / 100 até Prata I"), porque o artigo muda com a divisão (o Ouro, a Prata).
- O cartão da Glória mostra a divisão na linha de baixo do número ("GLÓRIA · PRATA II"); o escudo da insígnia `arena` saiu do cartão e do resultado, trocado pelo `DivisionBadge` (`screens/ranked/division_badge.gd`).
- O jogo descobre se subiu ou caiu pela ordem das divisões no catálogo (a `min_glory`) e pelo degrau; quem decide a divisão continua sendo o servidor.
