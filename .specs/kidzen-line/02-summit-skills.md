# 02. As Técnicas da cabra do cume

- **Status:** concluída (falta o dono conferir no Testar técnica)
- **Depende de:** [01-kidzen-line](01-kidzen-line.md)

## Contexto

O Psíquico não tem nenhuma Técnica Física, e as de Suporte dele são a cura de si (Palavra Guardada) e as que sobem o ataque de um aliado (Pó Animador e Ovação). Só a Atadura Firme (Instinto) e o Halo Protetor (Luz) sobem as defesas de um aliado. Claude propôs quatro Técnicas, sem regra nova no motor, para sustentar o papel de Suporte Protetor com Enfraquecedor de secundário ([README](README.md#papel)):

- a cabeçada que pode atordoar;
- o mantra que endurece um aliado;
- o olhar que tira a vontade de atacar de um inimigo;
- na forma final, a aura que protege muito um aliado.

Os números são _a revisar_.

## Escopo

- A migração `20270226000001_summit_skills`, com linhas novas em `skills`, `skill_effects` e `species_skills`.

## Requisitos

- **RF-01:** Quatro Técnicas de Psíquico (10), com prioridade 0, um golpe e área de um alvo:

  | id | slug | name | Categoria | Alvo | Poder | Precisão | Alcance | Contato | PP | Cooldown |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 132 | `cabecada_zen` | Cabeçada Zen | Física | Inimigo | 70 | 95 | 1 | sim | 15 | 1 |
  | 133 | `mantra_firme` | Mantra Firme | Suporte | Meu time | 0 | 0 | 2 | não | 15 | 2 |
  | 134 | `olhar_teimoso` | Olhar Teimoso | Suporte | Inimigo | 0 | 100 | 3 | não | 20 | 2 |
  | 135 | `aura_serena` | Aura Serena | Suporte | Meu time | 0 | 0 | 3 | não | 5 | 4 |

  Descrições:
  - **Cabeçada Zen:** "Esvazia a mente e dá uma cabeçada certeira com os chifres. Pode deixar o alvo Atordoado."
  - **Mantra Firme:** "Repete um mantra junto de um aliado a até 2 hexágonos, ou de si mesmo. Aumenta muito a Defesa."
  - **Olhar Teimoso:** "Encara um inimigo a até 3 hexágonos sem piscar, até ele perder a vontade de brigar. Diminui o Ataque e o Ataque Especial dele."
  - **Aura Serena:** "Envolve um aliado a até 3 hexágonos, ou a si mesmo, com a calma do cume e um anel de pedras. Aumenta muito a Defesa Especial e um pouco a Defesa."

- **RF-02:** Os efeitos em `skill_effects`, de 94 a 99. Os que sobem atributo vão no alvo Meu time (4), como os do Pó Animador, e os que baixam vão no alvo Inimigo (1):

  | id | Técnica | Efeito | Detalhe | Chance |
  | --- | --- | --- | --- | --- |
  | 94 | Cabeçada Zen | Aplicar status (1) | Atordoado (9) | 20% |
  | 95 | Mantra Firme | Alterar atributo (2) | Defesa +2 | 100% |
  | 96 | Olhar Teimoso | Alterar atributo (2) | Ataque −1 | 100% |
  | 97 | Olhar Teimoso | Alterar atributo (2) | Ataque Especial −1 | 100% |
  | 98 | Aura Serena | Alterar atributo (2) | Defesa Especial +2 | 100% |
  | 99 | Aura Serena | Alterar atributo (2) | Defesa +1 | 100% |

- **RF-03:** Os learnsets novos, além dos da [fase 1](01-kidzen-line.md). A Summitra aprende a Aura Serena ao evoluir (método 2, nível 0):

  | Nível | Kidzen | Mantrock | Summitra |
  | --- | --- | --- | --- |
  | 0 (ao evoluir) | — | — | Aura Serena |
  | 6 | Cabeçada Zen | Cabeçada Zen | Cabeçada Zen |
  | 13 | Olhar Teimoso | Olhar Teimoso | Olhar Teimoso |
  | 18 | — | Mantra Firme | Mantra Firme |
  | 42 | — | — | Aura Serena |

## Fora do escopo

- Uma Aura Serena em área, para todos os aliados de uma vez.
- O ícone, o efeito e o som das quatro Técnicas.

## Critérios de aceite

- [x] O `CatalogValidator` aceita as Técnicas novas (o jogo sem janela abre sem erro).
- [ ] O F1 as mostra na aba Técnicas, e o Testar técnica num 2×2 usa o Mantra Firme e a Aura Serena num aliado, que sobe as defesas, e o Olhar Teimoso num inimigo, que baixa os ataques.
- [x] Os testes de unidade e os e2e do servidor passam, menos as falhas antigas.
