# 51. Ícone, efeito e som das 28 Técnicas que faltavam

- **Status:** concluída (falta o dono ver e ouvir no jogo)
- **Depende de:** [39](39-glimshell-moth-skills-art.md) (o mesmo caminho) e [28](28-skill-projectiles.md) (a regra do projétil)

## Contexto

Em 2026-12-11, o dono pediu um prompt para gerar os ícones das Técnicas que faltavam, no mesmo padrão dos outros. Faltavam 28 das 138, dos ids 111 a 138. Claude escreveu 5 prompts, um por lote de 6 (o último com 4), em `art-source/skills/prompts_tecnicas_faltantes.md`.

A primeira versão mostrava o Ecobeast de cada Técnica. O dono recusou as imagens dela, porque muitas Técnicas vão servir a vários Ecobeasts. Os prompts passaram a pedir só o efeito, sem criatura nem rosto, com no máximo uma parte anônima do corpo entrando pela borda, em pintura e não em anime.

O dono mandou as imagens dos lotes 1 a 4 e pediu também o efeito, com o kit "Effect and FX Pixel All Free", o projétil das que mandam algo de longe e um som "bem característico" de cada uma.

| Lote | Imagem | Técnicas, na ordem de leitura |
| --- | --- | --- |
| 1 | `arcano_metal_icons.webp` | Olhar do Véu, Vórtice do Portal, Teleporte, Estilhaço, Jato de Escória, Têmpera |
| 2 | `metal_volt_gelo_icons.webp` | Metal Fundido, Guarda de Ferro, Choque de Pelo, Estática, Investida Faiscante, Avalanche Estática |
| 3 | `toxina_inseto_mente_icons.webp` | Língua Ácida, Pele de Néctar, Abraço da Flor, Pó Cintilante, Pó Animador, Ovação |
| 4 | `inseto_flora_vento_sombra_icons.webp` | Mel Grudento, Zumbido, Nuvem de Pólen, Chuva de Mel, Redemoinho, Mordida Sedenta |
| 5 | `mente_fogo_icons.webp` | Cabeçada Zen, Mantra Firme, Olhar Teimoso, Aura Serena (os quadros 5 e 6 ficaram com a Fagulha e o Bafo Quente da [starter-skills/01](../starter-skills/01-ruvo-fire-skills.md)) |

## Escopo

- Os 28 ícones, os efeitos, os projéteis e os sons.

## Fora do escopo

- Mudar os dados das Técnicas no catálogo, ou as marcas do chão (Chão em chamas, Geada, Poça Tóxica, Melado e Redemoinho), que já têm o desenho delas.

## Requisitos

- **RF-01:** Os ícones ficam em `res://assets/skills/<slug>.png`, com 256 × 256, recortados da imagem de cada lote em `art-source/skills/` pelo `cut_icons.gd`, sem retoque, e com mipmaps (`.claude/skills/creature-sprites/scripts/mipmaps.py`).
- **RF-02:** Os ícones são genéricos: mostram o efeito, sem um Ecobeast.
- **RF-03:** Claude escolheu o efeito de cada Técnica pela forma, numa folha de contato das 180 folhas do kit (_a revisar_), sem repetir uma folha que outra Técnica já usa na mesma linha de cor. A cor vem da linha do Elemento ([18](18-element-skill-effects.md)): por isso o mel do Inseto sai verde, e a Toxina e o Psíquico saem em rosa e violeta.

  | Técnica | Elemento | Folha | Forma |
  | --- | --- | --- | --- |
  | Olhar do Véu | Arcano | 15/711 | um anel que se enrola em espiral, como um olho hipnótico |
  | Vórtice do Portal | Arcano | 1/03 | um redemoinho que abre num anel de portal |
  | Teleporte | Arcano | 14/673 | pontos que se espalham e argolas que somem |
  | Estilhaço | Metal | 6/274 | lascas que se cruzam e voam |
  | Jato de Escória | Metal | 12/576 | um jato grosso que bate e respinga |
  | Têmpera | Metal | 14/674 | um hexágono de luz que se forma, como uma placa |
  | Metal Fundido | Metal | 11/527 | uma erupção que se espalha pelo chão |
  | Guarda de Ferro | Metal | 15/712 | um escudo de favos hexagonais que se monta |
  | Choque de Pelo | Volt | 10/485 | um estouro de faíscas no encontrão |
  | Estática | Volt | 4/197 | uma teia de raios que sai do centro |
  | Investida Faiscante | Volt | 9/448 | um estouro de faíscas para a frente |
  | Avalanche Estática | Gelo | 14/662 | uma nuvem de neve que se espalha |
  | Língua Ácida | Toxina | 11/516 | um chicote que estica |
  | Pele de Néctar | Toxina | 11/528 | uma cúpula de gosma que cobre e escorre |
  | Abraço da Flor | Toxina | 4/174 | uma flor que se fecha |
  | Pó Cintilante | Inseto | 7/335 | um cata-vento de pó que gira |
  | Pó Animador | Psíquico | 9/446 | uma estrela de brilho que se abre |
  | Ovação | Psíquico | 14/652 | uma explosão de raios, como fogos de festa |
  | Mel Grudento | Inseto | 10/466 | uma poça que se abre em ondas |
  | Zumbido | Inseto | 10/465 | arcos de som que se espalham |
  | Nuvem de Pólen | Flora | 1/25 | uma nuvem fofa que cresce |
  | Chuva de Mel | Inseto | 11/519 | gotas grossas que caem e se espalham |
  | Redemoinho | Vento | 6/295 | três braços de espiral girando |
  | Mordida Sedenta | Sombra | 2/64 | presas que se fecham |
  | Cabeçada Zen | Psíquico | 9/427 | um estouro com pontas que vira um anel |
  | Mantra Firme | Psíquico | 14/674 | um escudo hexagonal que se fecha |
  | Olhar Teimoso | Psíquico | 14/672 | um globo com órbita que vira um olho em crescente |
  | Aura Serena | Psíquico | 9/439 | um halo que gira em volta |

- **RF-04:** Ganham projétil, pela regra da [28](28-skill-projectiles.md), as quatro Técnicas de dano que lançam algo: o Estilhaço ("atira uma lasca", 12/579), o Jato de Escória ("cospe um jato", 12/578), o Pó Cintilante ("joga um pó", 12/579) e a Chuva de Mel ("lança uma chuva de mel", 12/578). Não ganham projétil:
  - as de contato: Choque de Pelo, Investida Faiscante, Língua Ácida, Abraço da Flor e Mordida Sedenta;
  - as que acontecem em volta do alvo ou cobrem uma área com marca no chão: Vórtice do Portal, Metal Fundido, Avalanche Estática, Zumbido e Redemoinho;
  - as de suporte e de estado: Olhar do Véu, Teleporte, Têmpera, Guarda de Ferro, Estática, Pele de Néctar, Pó Animador, Ovação, Mel Grudento e Nuvem de Pólen.
- **RF-05:** O som de cada Técnica é feito por síntese no `element_skills.py`, sem gravação de terceiros (_a revisar_):

  | Técnica | Duração | Som |
  | --- | --- | --- |
  | Olhar do Véu | 1,0 s | um zumbido grave que abre, duas notas que se afastam devagar (o transe) e um tremor que gira |
  | Vórtice do Portal | 0,9 s | o portal abrindo num estalo, o ar sugado num rugido que gira cada vez mais rápido e um baque ao fechar |
  | Teleporte | 0,9 s | um chiado que sobe e some de repente, um instante de silêncio e notas que descem ao reaparecer |
  | Estilhaço | 0,5 s | o ferro se partindo num estalo metálico, a lasca zunindo e o metal tilintando |
  | Jato de Escória | 0,75 s | uma golfada grossa, o jato fervendo em bolhas e as gotas pesadas chiando |
  | Têmpera | 1,0 s | o metal esquentando, a água fria virando vapor e o metal pronto tinindo como sino |
  | Metal Fundido | 0,9 s | a porta da fornalha rangendo, o metal despejado num ronco grosso e o chão pegando fogo |
  | Guarda de Ferro | 1,0 s | as placas se fechando em três batidas de metal e o escudo vibrando |
  | Choque de Pelo | 0,55 s | o pelo esfregando, o esbarrão abafado e a estática estalando |
  | Estática | 0,75 s | o pelo arrepiando num chiado que cresce, a carga zumbindo e três estalos secos |
  | Investida Faiscante | 0,6 s | passos rápidos com faíscas, o zumbido da corrida subindo e o encontrão elétrico |
  | Avalanche Estática | 0,9 s | o cristal tilintando, a neve despencando num ronco com faíscas e a geada cristalizando |
  | Língua Ácida | 0,55 s | a boca abrindo molhada, a língua num chicote úmido, o tapa grudento e a gosma chiando |
  | Pele de Néctar | 0,9 s | o néctar escorrendo em glups lentos, notas doces que sobem e os brotos farfalhando |
  | Abraço da Flor | 0,75 s | as pétalas fechando num sopro, o aperto num rangido abafado e o néctar borbulhando na poça |
  | Pó Cintilante | 0,6 s | um bater de asas, o pó num chiado brilhante e notas tontas que sobem e descem |
  | Pó Animador | 0,8 s | um sopro doce e um arpejo maior que sobe até um acorde alegre |
  | Ovação | 1,0 s | uma fanfarra curta, palmas de plateia e confete tilintando |
  | Mel Grudento | 0,8 s | o mel escorrendo grosso e lento, glups graves e fios grudentos se soltando |
  | Zumbido | 0,8 s | as asas acelerando até um zumbido de abelha grave e áspero |
  | Nuvem de Pólen | 0,8 s | o pelo sacudindo, um sopro macio que se espalha e grãozinhos caindo |
  | Chuva de Mel | 0,7 s | o mel lançado num sopro e gotas grossas caindo em respingos graves |
  | Redemoinho | 0,8 s | o vento girando num assobio em ondas, com folhas batendo |
  | Mordida Sedenta | 0,7 s | um sopro sombrio, as presas estalando, a vida sugada num gole e um pulso de coração |
  | Cabeçada Zen | 0,8 s | o avanço num sopro curto, os chifres batendo num estalo seco com um baque e um sino calmo que fica soando |
  | Mantra Firme | 1,0 s | um canto grave e firme que cresce, três pedras se encaixando e o escudo fechando num acorde de sino |
  | Olhar Teimoso | 0,85 s | um zumbido grave que pesa e desce, uma nota alta parada que não pisca e uma pressão que aperta no fim |
  | Aura Serena | 1,0 s | um acorde macio que se abre, um sopro que gira como as pedras e sininhos que caem devagar |

## Critérios de aceite

- [x] As 24 Técnicas dos lotes 1 a 4 têm ícone, efeito e som, e as quatro que lançam algo têm o projétil.
- [x] O Godot importa os arquivos, e o jogo abre sem erros de script.
- [x] O ícone e o som do lote 5 (Cabeçada Zen, Mantra Firme, Olhar Teimoso e Aura Serena), em 2026-12-12.
- [x] O efeito do lote 5, em 2026-12-12. Nenhuma das quatro ganha projétil: a Cabeçada Zen é de contato, e as outras três são de suporte e de estado.
- [ ] O dono vê e ouve as Técnicas numa luta (pelo Testar técnica do F1).

## Desenho técnico

**Criar:**

- As imagens dos lotes em `art-source/skills/`.
- Os ícones, os efeitos, os projéteis e os sons, com os `.import`.

**Alterar:**

- No `cut_effects.gd`, as linhas do `EFFECTS` e do `PROJECTILES`.
- No `element_skills.py`, as funções e a tabela `SOUNDS`.

Nenhum código do jogo muda.

```bash
godot --headless --path client -s ../art-source/skills/cut_icons.gd -- <imagem> <6 slugs>
godot --headless --path client -s res://assets/effects/skills/cut_effects.gd -- "<pasta Free do kit>" <slugs>
python -I art-source/sounds/element_skills.py <slugs>
godot --headless --path client --import
```

## Resultado da verificação

Em 2026-12-11, sem janela, para os lotes 1 a 4:

- **Arquivos:**
  - Os 24 ícones têm 256 × 256, com mipmaps.
  - Os 24 efeitos têm de 8 a 21 quadros, e os 4 projéteis têm 14 (a 579) e 11 (a 578).
  - Os 24 sons duram de 0,5 a 1,0 s, com pico de 0,7, e o volume médio (RMS) fica entre 0,13 e 0,33, dentro da faixa dos de antes (0,07 a 0,38).
  - Uma imagem com cada ícone, 7 quadros do efeito e o projétil foi mandada ao dono.
- **Projeto:** o jogo sem janela abre sem erros de script.
- **Falta o dono:** ver os efeitos e ouvir os sons no jogo. Os sons não foram ouvidos aqui.

Em 2026-12-12, os 4 efeitos do lote 5 têm de 8 a 18 quadros, e uma prévia deles foi conferida aqui.

Em 2026-12-12, sem janela, para o ícone e o som do lote 5: os 4 ícones têm 256 × 256, com mipmaps, e os 4 sons duram de 0,8 a 1,0 s, com pico de 0,7 e RMS entre 0,18 e 0,33. Os sons não foram ouvidos aqui.
