# 07. XP mais rápido no começo

- **Status:** concluída
- **Depende de:** [01-xp-and-levels](01-xp-and-levels.md), [architecture.md](architecture.md)

## Contexto

O dono jogou com um Ruvo de nível 5, venceu 3 selvagens de nível 2 e 3 e não subiu de nível. Com a fórmula de antes, `floor(xp_base × nível do inimigo ÷ 7)`, essas 3 vitórias davam 17 + 25 + 25 = 67 XP, e do nível 5 para o 6 faltam 91. O problema é maior no começo porque, com a equipe baixa, o servidor sorteia os selvagens abaixo dela: com a equipe no nível 5, eles nascem do nível 1 ao 9, em volta do 4 ([biome-encounters](../biome-encounters/)).

O dono escolheu, entre as opções simuladas, somar 3 ao nível do inimigo na conta. O +3 pesa muito contra um selvagem de nível 2 e quase nada contra um de nível 40, então o começo acelera e o resto do jogo muda pouco.

## Escopo

- Servidor: a fórmula nova no `xpYield` e os testes que conferem o XP.
- Documentos: o GDD e o `architecture.md` da progression.

## Fora do escopo

- A curva de XP por nível (`n³` e os multiplicadores Rápido, Médio e Lento): não muda, então quem está no meio de um nível não perde nada.
- Um fator aleatório no XP: o dono preferiu sem, porque o sorteio do nível do selvagem já varia o bastante.
- O XP do Domador: ele continua sendo 10% do XP bruto dos inimigos derrubados ([tamer-level](../tamer-level/)), então sobe junto com a fórmula nova. _A revisar_.

## Requisitos

- **RF-01:** `xpYield(xp_base, nível do inimigo) = floor(xp_base × (nível do inimigo + 3) ÷ 7)`. O bônus de 1,5× contra Domador NPC, a divisão entre quem lutou e o resto da regra não mudam.

Vitórias sozinho para subir 1 nível (crescimento Médio, selvagens de forma básica com xp_base 60, na média dos níveis que o servidor sorteia para a equipe):

| Nível | Antes | Agora |
| --- | --- | --- |
| 3 | 1,2 | 0,7 |
| 5 | 2,5 | 1,5 |
| 7 | 3,3 | 2,2 |
| 10 | 4,9 | 3,5 |
| 15 | 7,0 | 5,6 |
| 20 | 9,8 | 8,2 |
| 30 | 14,2 | 12,5 |

No exemplo do dono, os selvagens de nível 2, 3 e 3 dão 42 + 51 + 51 = 144 XP, mais do que os 91 para o nível 6.

## Critérios de aceite

- [x] `xpYield(62, 5)` dá 70, `xpYield(62, 15)` dá 159 e `xpYield(142, 35)` dá 770.
- [x] Vencer 3 selvagens de nível 2 e 3 sobe um Ruvo do nível 5 para o 6.
- [x] Testes unitários e e2e passam, com `typecheck` e `lint` sem erros.
