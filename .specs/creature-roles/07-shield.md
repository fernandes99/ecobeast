# 07. O Escudo

- **Status:** concluída, em 2026-12-18 (falta o dono conferir no jogo)
- **Depende de:** [README](README.md) (os papéis), a [fase 6](06-around-area.md) (a área em volta) e o motor da [board-battle](../board-battle/)

## Contexto

O README da creature-roles pede, para o Suporte **Protetor**, "um escudo que absorve dano" (🆕 Escudo). É a fase 7 do [README](README.md#fases).

O que existe hoje e importa aqui:

- **Proteções:**
  - o **Protegido** (`protect`: a Casca Fechada e a Guarda de Ferro) bloqueia todo golpe até a próxima vez de quem usou, e só serve para o próprio Ecobeast;
  - o **Guardado** (fase 4, o Escudo Vivo) põe um guarda-costas para receber o golpe no lugar de um aliado;
  - o resto são buffs de Defesa e Def. Especial: o Mantra Firme e a Aura Serena da Summitra, e o Halo Protetor do Prismback.

  Nada absorve só uma parte do dano.
- **O HP cai em seis lugares do motor:**
  - o golpe (`strikeAll`, em `battle/actions.ts`);
  - o recuo (`hurtAuthor`, em `battle/effects.ts`);
  - o golpe da confusão e o dano do estado no fim da vez (`battle/status.ts`);
  - a marca no chão (`board/marks.ts`);
  - a batida do Empurrar e do Puxar (`board/displacement.ts`).
- **O que some na troca** fica no `clearVolatile` (`battle/status.ts`), e **o que o jogo vê** de cada Ecobeast sai do `battle.mapper.ts`.
- **Os Ecobeasts envolvidos:**
  - a **Summitra** (53, Psíquico/Terra), a Suporte Protetor do catálogo, com o secundário Controlador Enfraquecedor;
  - o **Prismback** (35, Luz), Guardião Muralha, com o Protetor como secundário (o Halo Protetor).

## Decisões

Do dono, em 2026-12-17:

| Decisão | Motivo |
| --- | --- |
| O tamanho do escudo é uma **fração do HP máximo de quem recebe**, no `percent` do efeito | Simples e previsível, como as curas, e cresce com o nível |
| O escudo **dura até quebrar**, sem prazo | O mais simples de entender. Pode ser posto antes do perigo |
| O escudo segura **todo dano**: o golpe, o recuo, o golpe da confusão, o veneno e a queimadura, a marca no chão e a batida | Uma regra só: o escudo vai antes do HP |
| Os escudos **somam, com um teto de 50%** do HP máximo de quem recebe | Usar de novo recarrega o escudo, sem virar um HP extra sem fim |
| Três Técnicas novas: o **Escudo de Rocha** e a **Égide** na Summitra, e o **Véu de Luz** no Prismback | A Summitra ganha a Técnica principal do Protetor e uma versão para o time, e o Prismback reforça o secundário |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O escudo é um tipo de efeito novo, o Escudo (18, `shield`), e não um estado de `status_conditions` | É um número que vai baixando, e não um estado que vem e vai. Assim ele também não ocupa o lugar do estado principal |
| O escudo **some na troca e ao cair**, como o Provocado e o Guardado (o `clearVolatile`). Na luta seguinte, ninguém começa com escudo | Ele é da luta, e não do Ecobeast |
| A conta: o escudo ganho é `floor(HP máximo × percent / 100)`, pelo menos 1, e o total fica no teto. Se o escudo já está no teto, a Técnica sai e não dá nada, com "X já está com o escudo cheio." | Igual à cura, que não passa do HP máximo |
| **O dano vai primeiro no escudo**, e só o que sobra vai no HP. Um golpe que quebra o escudo e passa tira o resto do HP no mesmo golpe | É o que "absorver" quer dizer |
| O **dreno** e o **recuo** contam o dano todo do golpe, o do escudo e o do HP | O golpe acertou com toda a força. O escudo é da defesa, e não muda o que quem atacou fez |
| O item que **aguenta com 1 de HP** (`endureHit`) vale só para a parte que vai no HP | Ele segura o HP, e o escudo vai antes |
| Contra o Protegido, nada muda: o golpe é bloqueado e não chega ao escudo | O Protegido vem antes de tudo |
| **Sem ícone novo.** A barra de vida ganha uma faixa clara depois do HP, no cartão e em cima do Ecobeast no tabuleiro. O Guardado já usa um escudo como ícone, e dois escudos confundiriam | A faixa mostra o tamanho do escudo, e um ícone não mostraria. A **prévia da faixa vai para o dono antes de ser aplicada** |
| O número que sobe no golpe mostra o dano todo (o do escudo e o do HP), e a barra tira primeiro da faixa | O jogador vê a força do golpe e, pela barra, quanto o escudo segurou |
| Os números, os nomes, os níveis e as descrições das três Técnicas | Um primeiro chute, editável no painel |

Do dono, em 2026-12-18, depois da prévia: o escudo é uma **linha em cima da barra de vida**, e não uma faixa depois do HP. Com o HP cheio não há espaço depois dele, e a faixa por cima do fim do HP faria a vida parecer menor.

Ajustes da implementação (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| Os campos `absorbed` e `shield` só vêm no evento de HP quando o escudo segurou parte do dano | Sem escudo, os eventos ficam iguais aos de antes, e o jogo lê o `shield` só quando ele vem |
| O F1 não confere a categoria: a regra é o alvo Si mesmo ou Meu time, com a frase "O efeito Escudo só vai numa Técnica com o alvo Si mesmo ou Meu time." | O F1 não conhece as categorias pelo nome, e uma Técnica nesses alvos já não causa dano |
| No tabuleiro, a linha tem 2 linhas de pixel com a borda da barra, e os ícones de estado subiram a altura dela, com ou sem escudo. No cartão, é uma linha fina de 4 px sem trilho, em cima do `HpBar` | Os ícones não pulam quando o escudo aparece, e o cartão não muda de altura |

## Requisitos

**O catálogo**

- **RF-01:** O tipo de efeito novo em `effect_types`: 18, `shield`, "Escudo". O tamanho vai no `percent` (de 1 a 100, a regra do banco de hoje).
- **RF-02:** As Técnicas novas, todas de Suporte (3), com poder 0, precisão 0, prioridade 0, crítico 0, um golpe, sem contato, sem atravessar e sem marca:

  | id | slug | name | Elemento | Alvo | Área | Alcance | PP | Cooldown | Escudo |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 160 | `escudo_de_rocha` | Escudo de Rocha | Terra (5) | Meu time (4) | Um alvo (1) | 2 | 10 | 3 | 25% |
  | 161 | `egide` | Égide | Psíquico (10) | Meu time (4) | Em volta (4) | 1 | 5 | 4 | 15% |
  | 162 | `veu_de_luz` | Véu de Luz | Luz (12) | Meu time (4) | Um alvo (1) | 1 | 10 | 3 | 20% |

  Descrições:
  - **Escudo de Rocha:** "Ergue placas de pedra em volta de um aliado a até 2 hexágonos, ou de si mesma, e cruza os braços como quem diz que dali ninguém passa. Dá um escudo de um quarto do HP, que segura todo dano até quebrar."
  - **Égide:** "Fecha os olhos e firma o pensamento até o ar em volta endurecer. Ela e os aliados ao lado ganham um escudo de 15% do HP, que segura todo dano até quebrar."
  - **Véu de Luz:** "Abre o casco e espalha uma luz que gruda em si mesmo ou num aliado ao lado. Dá um escudo de um quinto do HP, que segura todo dano até quebrar."

  Os efeitos 689, 690 e 691: Escudo (18), com 100% de chance e o `percent` da tabela.
- **RF-03:** Os learnsets novos (método 1):
  - a Summitra (53): o Escudo de Rocha no nível 30 e a Égide no 46;
  - o Prismback (35): o Véu de Luz no nível 30.

**O escudo**

- **RF-04:** Uma Técnica com o Escudo dá a cada atingido um escudo de `floor(HP máximo × percent / 100)`, pelo menos 1. Ele soma ao que o atingido já tem, até o teto de 50% do HP máximo dele.
  - Evento `shielded` (`side`, `position`, `amount` ganho e `shield` total).
  - No teto, a Técnica sai e não dá nada, com o evento `shield_full`.
- **RF-05:** Todo dano que tiraria HP vai primeiro no escudo: o golpe, o recuo, o golpe da confusão, o dano do estado no fim da vez, a marca no chão e a batida do Empurrar e do Puxar. Só o que sobra vai no HP.
  - Os eventos de hoje continuam saindo, com o `damage` (ou o `amount`) sendo o dano todo, e ganham dois campos: o `absorbed` (quanto o escudo segurou) e o `shield` (o escudo que sobrou).
  - O `hp` continua sendo o HP depois.
  - Quando o escudo chega a 0, sai o evento `shield_broken`.
- **RF-06:** O dreno e o recuo contam o dano todo do golpe. O item que aguenta com 1 de HP vale só para a parte que vai no HP. O Protegido bloqueia o golpe antes do escudo.
- **RF-07:** O escudo some na troca, ao cair e ao ser revivido (o `clearVolatile`). Não passa para a luta seguinte.
- **RF-08:** O `battle.mapper.ts` manda o `shield` de cada Ecobeast que o jogo vê, como faz com o HP.

**A IA**

- **RF-09:** A IA usa uma Técnica com o Escudo:
  - num alvo: no aliado ao alcance (ou nela mesma) que ainda tem espaço até o teto, e entre eles no de menor `(HP + escudo) / HP máximo`; no empate, ela mesma;
  - em volta: quando alguém da área tem espaço até o teto.

  Sem ninguém com espaço, ela não usa.

**O F1**

- **RF-10:** O `skill-draft` e o `CatalogValidator` aceitam o Escudo só:
  - com o `percent` (de 1 a 100): "O efeito X precisa de o %." (a frase de hoje);
  - uma vez na Técnica: "O efeito Escudo vai uma vez só na Técnica.";
  - numa Técnica de Suporte, com o alvo Si mesmo ou Meu time: "O efeito Escudo só vai numa Técnica de Suporte, no alvo Si mesmo ou Meu time.".

**A tela da luta**

- **RF-11:** O cartão e o `BoardHpBar` do tabuleiro mostram o escudo numa linha clara em cima da barra de vida, do tamanho do escudo em relação ao HP máximo (a escolha do dono depois da prévia). No dano, a linha encolhe. A cor nova é a `UiPalette.SHIELD` (#B8E6FF).
- **RF-12:** O narrador diz:
  - "%s ganhou um escudo." no `shielded`;
  - "%s já está com o escudo cheio." no `shield_full`;
  - "O escudo de %s quebrou!" no `shield_broken`.

  O número que sobe no golpe é o dano todo.

## Fora do escopo

- Um escudo que segura só um tipo de dano (o físico ou o especial).
- Um escudo com prazo, ou que explode e machuca quando quebra.
- Mudar o Protegido, o Guardado ou outras Técnicas.
- O ícone, o efeito visual e o som das três Técnicas, como nas fases 3 a 6.

## Desenho técnico

**Servidor**

- A migração `20270428000000_shield`, com SQL à mão e `migrate deploy`, depois de conferir os maiores ids no banco e o nome da última migração: o tipo 18, as Técnicas 160 a 162, os efeitos 689 a 691 e os learnsets, com o `setval` das sequências.
- `server/src/domain/battle/shield.ts` (novo):
  - `SHIELD_EFFECT`, o teto `SHIELD_CAP = 0.5`;
  - `grantShield(context, spot, percent)` (RF-04);
  - `absorb(creature, amount): { absorbed, lost }`, que tira do escudo e diz quanto vai no HP;
  - `shieldBroken(context, spot)`.
- Os seis lugares onde o HP cai passam pelo `absorb` e põem o `absorbed` e o `shield` no evento (RF-05). O `strikeAll` devolve o dano todo para o dreno e o recuo (RF-06).
- `battle/effects.ts`: o `shield` entra no `applyEffects` como a cura, no alvo de uma Técnica do time.
- `battle/types.ts`: o `shieldHp?: number` no `Combatant` e os eventos novos. `battle/status.ts`: o `clearVolatile` tira o escudo.
- `battle/battle.mapper.ts` e `battle.dto.ts`: o `shield` (RF-08).
- `board/board-ai.ts`: o RF-09.
- `skills/skill-draft.ts`: o RF-10.
- `.specs/board-battle/architecture.md`: o efeito e os eventos.

**Jogo**

- `client/core/data/catalog_schema.gd` e `catalog_validator.gd`: o `shield` e o RF-10.
- O `BattleCreature` ganha o `shield`. O `HpBar` e o `BoardHpBar` ganham a faixa (RF-11), depois da prévia aprovada.
- `client/screens/board_battle/board_battle_screen.gd`: o `shield` dos eventos de HP e as frases (RF-12).
- `client/SYSTEMS.md`: o escudo em "Interface da luta".

## Verificação

```bash
cd server && npx prisma migrate deploy && npm run lint && npm run typecheck && npm test && npm run test:e2e
godot --headless -d --path client --quit-after 240
```

Depois, no F1, o Testar técnica de 2×2 com as três Técnicas.

## Critérios de aceite

- [x] Testes de unidade do escudo (`server/src/domain/battle/shield.spec.ts` e no tabuleiro):
  - a Técnica dá `floor(HP máximo × percent / 100)`, soma ao que já tem e para no teto de 50%; no teto, sai o `shield_full`;
  - o golpe tira primeiro do escudo; o que quebra o escudo tira o resto do HP; o `absorbed` e o `shield` vêm no evento, e o `shield_broken` quando chega a 0;
  - o veneno, a queimadura, o recuo, o golpe da confusão, a marca no chão e a batida também tiram do escudo;
  - o dreno conta o dano todo; o item que aguenta com 1 de HP vale só no HP; o Protegido bloqueia antes;
  - o escudo some na troca e ao cair;
  - a Égide dá o escudo a ela e aos aliados em volta.
- [x] Testes da IA (`board-ai.spec.ts`): ela põe o escudo no aliado com espaço e de menor `(HP + escudo) / HP máximo`, e não usa a Técnica com todos no teto.
- [x] Testes do `skill-draft` para o RF-10.
- [x] O `battle.mapper.spec.ts` confere o `shield`.
- [x] Os testes de unidade e e2e do servidor passam, e o jogo sem janela abre sem erro, com o `CatalogValidator` aceitando as três Técnicas.
- [x] A prévia aprovada pelo dono (a linha em cima da barra).
- [ ] No Testar técnica de 2×2, as três Técnicas dão o escudo, a linha aparece e encolhe no dano, e o narrador fala o escudo ganho e o quebrado.
- [ ] O dono conferir no jogo.

## Resultado da verificação

Em 2026-12-18: a migração `20270428000000_shield` aplicada no banco; `npm run lint` e `npm run typecheck` limpos; 1785 testes de unidade passando (10 no `shield.spec.ts`, 2 da batida e da marca no `displacement.spec.ts`, 1 da Égide no `around.spec.ts`, 2 no `board-ai.spec.ts`, 2 no `skill-draft.spec.ts` e 1 no `battle.mapper.spec.ts`). O jogo sem janela abre sem erro nem aviso novo, com o `CatalogValidator` aceitando as três Técnicas, e uma cena temporária conferiu as três no catálogo, o `shield` do `BattleCreature`, o `BoardHpBar.set_shield` e a tela compilando. Os e2e: 948 de 953 passam; as falhas são 4 de antes desta fase (o `seed.e2e` dos learnsets do Nilu, a peça 238 das ilhas, as 131 tabelas do `database.e2e` e as Arenas), mais um tempo esgotado no `archipelago.e2e`, que passa sozinho (10 de 10). O Testar técnica de 2×2 fica para o dono conferir no jogo.

## Tarefas

- [x] Conferir os maiores ids e a última migração no banco, e escrever a migração.
- [x] O `shield.ts` e o escudo nos seis lugares onde o HP cai, com os testes.
- [x] O mapper, a IA e o `skill-draft`, com os testes.
- [x] O `CatalogValidator` e o schema do jogo.
- [x] A prévia da faixa para o dono.
- [x] A tela: a faixa nas barras e o narrador.
- [x] A verificação.
- [ ] O dono conferir no jogo.
