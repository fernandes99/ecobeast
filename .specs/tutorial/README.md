# Tutorial

O primeiro contato do jogador com a luta e com a captura, guiado pela **Lupa**, uma pesquisadora de Ecobeasts alegre e curiosa. Logo depois de escolher o inicial, um bando de 3 selvagens aparece na ilha do Hub, a Lupa empresta 2 Ecobeasts dela e os dois lutam juntos uma luta 3×3 com roteiro, em que ela mostra o que cada botão faz. O último do bando fica fraco, e ela ensina a Fruta e a Semente nele. No fim, ela leva o capturado para estudar, e o jogador cai na Home só com o inicial.

O tutorial é **só exibição**: nada dele vai para a conta. O servidor guarda apenas um Marco, `tutorial_concluido`.

## Contexto

Em 2026-12-11, o dono pediu: "No inicio do jogo, eu quero ter um tutorial depois que o jogador cria o personagem e escolhe o ecobeast. Eu quero que ter um tutorial da batalha com um roteiro e mostrando uma batalha de 3x3 pré definida com os passos sabe? que vai mostrando quais botões fazem cada coisa. E depois um outro tutorial mostrando a mecanica das frutas e das sementes para pegar um ecobeast". Ele também quis "um personagem [...] que vai se apresentar para o jogador e ela que vai dando contexto e tutorial para o jogo", e mandou a arte dela: uma folha com expressões, poses e sprites (`art-source/guide/sheet_v1.webp`) e 5 bustos em alta, com fundo transparente (`art-source/guide/bust_*.webp`).

Hoje o jogador novo vê a abertura (6 falas da narração, sem personagem, [hub-start/07](../hub-start/07-opening.md)), cria o Domador, escolhe o inicial na ilha do Hub ([hub-start/06](../hub-start/06-starter-island.md)), ouve os parabéns e cai na Home sem saber lutar nem capturar. A [onboarding](../onboarding/) tinha deixado "tutorial, história ou personagem guia" fora do escopo.

As referências que guiaram a conversa: o Clash Royale (as primeiras lutas com roteiro, a tela escurecida, a mãozinha e só o botão certo funcionando), uma luta 3 contra 3 de parceiros emprestados logo no começo, o AFK Arena (lutas guiadas com vitória garantida) e os guias com personalidade de outros jogos (falas curtas, um rosto que reage). A regra geral: ensinar fazendo, uma ação por vez, pouco texto antes de jogar.

## Quem usa

O jogador novo, uma vez, logo depois da escolha do inicial. Quem já jogava antes desta iniciativa nunca vê o tutorial.

## Objetivos

1. O jogador novo sai do tutorial sabendo andar no tabuleiro, usar uma Técnica num alvo, entender a vantagem de Elemento, a espera das Técnicas, usar a Mochila, passar a vez, lançar uma Fruta e uma Semente.
2. A luta e a captura acontecem sempre igual, sem sorte e sem como perder, em uns 3 minutos.
3. Nada do tutorial muda a conta: o jogador sai com o mesmo inicial, o mesmo XP, as mesmas moedas, a mesma Mochila, o mesmo Bestiário e os mesmos contadores com que entrou. Só ganha o Marco `tutorial_concluido`.
4. A Lupa tem rosto, nome e voz, e as expressões dela acompanham o que ela diz.

## Não objetivos

- Ensinar o Hub, a Loja, o Refúgio, Explorar, as Arenas ou o competitivo. Dicas na hora em que cada parte abre podem vir depois, numa iniciativa própria, com a Lupa.
- O Trocar. No 3×3 os 3 Ecobeasts de cada lado já estão no tabuleiro, e não sobra ninguém no banco para trocar.
- A Lupa andando pelas ilhas, com missões ou como NPC do mapa.

## Anti-objetivos

O tutorial falhou, mesmo funcionando, se:

- Ele der ou tirar qualquer coisa da conta (XP, moedas, itens, Vínculo, Bestiário, contadores, Glória, o Ecobeast capturado).
- O jogador puder perder, travar ou ver um resultado diferente do roteiro.
- Ele virar um muro de texto: cada fala cabe na caixa, e o jogador age a cada poucas falas.
- Ele lembrar os professores da série que inspirou o jogo (o nome de árvore, o laboratório com 3 pokébolas na mesa). A Lupa é pesquisadora de campo.

## Como funciona

1. **A abertura com a Lupa.** As 6 falas da narração de hoje viram falas dela, com o nome na plaquinha, o busto e a voz dela. Ela se apresenta na primeira ("Oi! Eu sou a Lupa..."), conta do Arquipélago e dos Ecobeasts e pede para o jogador se descrever antes da criação. Os parabéns depois da escolha também são dela, comentando o inicial. O Pular da abertura continua.
2. **O bando chega.** Depois dos parabéns, 3 Budflit aparecem agitados na ilha do Hub. A Lupa se preocupa, empresta 2 Ecobeasts dela ("pega esses dois, eu te ajudo daqui!") e a luta abre com a abertura de sempre (o zoom pixelado e a música de selvagem).
3. **A luta 3×3, passo a passo.** Os passos estão abaixo. Em cada passo, a Lupa fala, a tela escurece, só o alvo fica aceso, uma mãozinha aponta para ele e só ele aceita o toque. O inimigo age sozinho, com a Lupa comentando.
4. **A captura.** Dois do bando desmaiam, e o último fica fraco. A Lupa pede para não derrubar ("quero estudar ele!"). O jogador abre a Mochila, lança a Fruta, abre a Mochila de novo e lança a Semente. As raízes prendem o Budflit, e ele tenta se soltar 3 vezes e fica.
5. **O fim.** A faixa "CAPTURA!" aparece sem XP nem moedas. A Lupa comemora, diz que vai levar o Budflit para o laboratório estudar, pega de volta os 2 emprestados e se despede. O jogo grava o Marco `tutorial_concluido` e abre a Home.
6. **O Pular.** Do bando chegando até o fim, um botão Pular no canto de cima pergunta "Pular o tutorial?". Ao confirmar, grava o Marco e abre a Home.
7. **Fechar no meio.** Sem o Marco, o tutorial recomeça na chegada do bando na próxima vez que o Hub abrir.

### Os passos da luta

| # | O que a Lupa ensina | O alvo aceso | O que o jogador faz |
| --- | --- | --- | --- |
| 1 | A vez: o mais rápido age primeiro, e a faixa "Vez do..." mostra quem age do outro lado | O cartão do Ecobeast da vez | Toca para seguir |
| 2 | Andar 1 hexágono | O hexágono certo | Toca nele |
| 3 | Técnica: escolher o cartão e o alvo, com o alcance aceso | O cartão e depois o inimigo | Toca nos dois |
| 4 | O Elemento: o emprestado de vantagem acerta "Muito eficaz!" | O cartão e o inimigo | Toca nos dois |
| 5 | A vez do inimigo | Nada; a Lupa comenta | Assiste |
| 6 | O PP e a espera da Técnica forte | O cartão com a espera | Toca para seguir |
| 7 | A Mochila: um Tônico cura quem apanhou | A Mochila, o Tônico e o aliado | Toca nos três |
| 8 | Passar a vez | O Passar | Toca nele |
| 9 | Fim da luta: 2 desmaiam, a Lupa pede para não derrubar o último | Nada | Toca para seguir |
| 10 | A Fruta deixa a captura mais fácil | A Mochila, a Fruta e o Budflit | Toca nos três |
| 11 | A Semente captura | A Mochila, a Semente e o Budflit | Toca nos três |

Os 3 aliados agem toda rodada, mas o jogador só toca nas vezes da tabela. As outras vezes dos aliados o tutorial joga sozinho, como as do bando, com a Lupa comentando quando vale. A ordem exata, quem age em cada vez e os números ficam no roteiro (veja a [arquitetura](architecture.md)).

## Decisões

Tomadas com o dono do projeto:

| Decisão | Motivo |
| --- | --- |
| A guia é a Lupa, uma pesquisadora de Ecobeasts alegre e curiosa, com a arte do dono | "ela é uma pesquisadora de Ecobeasts, alegre e curiosa"; o nome foi escolhido entre sugestões |
| A luta é o inicial e 2 Ecobeasts emprestados da Lupa contra um bando selvagem de 3 | "gostei do bando virando a captura" |
| O último do bando vira o tutorial da Fruta e da Semente, na mesma luta | Idem |
| Tudo travado: escurece, só o alvo da vez funciona, com a mãozinha | Escolha A do dono; curto, sempre igual, sem erro |
| Tem o botão Pular | Pedido do dono |
| Nada do tutorial vai para a conta, e todo cálculo é fixo | "nada do tutorial vai consolidar na conta do usuário, exp, dinheiro e etc. Será só exibição e tutorial mesmo" |
| O servidor só guarda um Marco por conta | "Quero usar o mínimo do servidor aqui" |
| A arquitetura A: o roteiro no jogo, o servidor quase de fora | Escolha do dono (veja Abordagens) |

Tomadas na conversa ou no desenho, corrigíveis (ao mudar uma, atualize aqui e nas fases afetadas):

| Decisão | Motivo |
| --- | --- |
| A Lupa fala a abertura e os parabéns, no lugar da narração | Ela se apresenta logo, e a narração sem rosto deixa de existir no começo |
| O busto aparece em cima da caixa de fala, à esquerda, e muda por fala | É onde a arte rende mais; a caixa já tem a plaquinha do nome |
| Os 5 bustos que existem bastam (neutra, animada, explicando, curiosa e surpresa) | Cobrem o roteiro; a Preocupada e a Rindo da folha podem vir depois no mesmo formato |
| A Lupa aparece só pelo busto, sem sprite andando na ilha | O sprite da folha tem 4 direções e é pequeno; o Domador anda em 8 |
| O Trocar fica fora | No 3×3 não sobra ninguém no banco |
| O bando é de 3 Budflit | O inseto Comum do campo florido do começo, que combina com a ilha do Hub |
| Os 2 emprestados são o Glimshell (Luz, o jabuti de cristal sonolento) e o Hopling (Instinto, a canguru médica) | A Luz é muito eficaz contra o Inseto (GDD) e dá o passo 4; os dois formam a equipe de campo de uma pesquisadora, nenhum é de linha de inicial, e o dono pode trocar antes da gravação (trocar depois obriga a gravar de novo) |
| As vezes dos aliados fora dos passos são jogadas sozinhas | Mantém os 3 minutos e o jogador só toca no que aprende |
| A fila de quem age não ganha um desenho novo; o passo 1 ensina pela faixa "Vez do..." e pelo cartão da vez | A tela não desenha a fila hoje, e interface nova pede prévia antes |
| O inicial entra com o nível, a vida e as Técnicas do roteiro, não os dele de verdade; o roteiro tem 3 versões só das vezes do inicial | O cálculo é fixo, e cada inicial tem outras Técnicas |
| O capturado vai com a Lupa para o laboratório, e os emprestados voltam para ela | Nada vai para a conta, e isso cabe na história dela |
| A faixa "CAPTURA!" aparece sem XP nem moedas, e não há presentes | Nada vai para a conta |
| O Marco é gravado só no fim ou no Pular; fechar no meio recomeça da chegada do bando | Sem estado no meio, nada para guardar |
| Uma migration só de dados dá o Marco `tutorial_concluido` a quem já tem Ecobeast | Quem já joga não deve ver o tutorial; o mesmo caminho do `introducao_pulada` da [liora-intro](../liora-intro/) |
| A voz da Lupa é uma das vozes que já existem, a mais aguda e rápida | Não mexe no banco; uma voz própria pode vir depois |
| A gravação sai de um script de desenvolvimento que roda o motor da luta do servidor, não da luta de teste do F5 | A luta do F5 não tem Mochila, põe todos no mesmo nível, esconde a tela de vitória e não captura; o motor, com a sorte controlada, dá respostas coerentes (fila, Velocidade, eficácia) para cada inicial. O servidor do jogo não muda |

## Abordagens

Três jeitos foram considerados para fazer a luta sair sempre igual:

| Abordagem | Como | Troca |
| --- | --- | --- |
| **A. O roteiro no jogo (escolhida)** | A luta é uma gravação: o jogo guarda o tabuleiro e as respostas de cada vez, e a tela da luta lê do roteiro em vez de perguntar ao servidor. Um diretor do tutorial trava os toques e mostra a Lupa. O servidor só recebe o Marco | O servidor não muda; o texto e os passos se mudam num arquivo só. Como nada vai para a conta, não há o que proteger no servidor |
| B. O servidor controla cada passo | Um tipo de luta de tutorial no servidor, com o roteiro lá e as jogadas fora de ordem recusadas | O mais seguro, mas o roteiro fica nos dois lados, e cada mudança de fala mexe nos dois. Sem nada em jogo, não compensa |
| C. As cenas da história dentro da luta | Ensinar o `StoryPlayer` e o F2 a tocar passos na tela da luta | Daria para editar no F2, mas as cenas vivem na tela de Explorar, e levá-las para a luta é maior que o próprio tutorial |

A primeira versão da A, antes do dono decidir que nada vai para a conta, tinha uma luta de tutorial no servidor com o capturado entrando na equipe. O dono trocou por "só exibição", e a luta passou a ser uma gravação no jogo.

## Fora do escopo

- Dicas na hora em que cada parte do jogo abre (Loja, Refúgio, Explorar, Arenas, competitivo, o Trocar).
- A Lupa como NPC do mapa, com sprite andando, e as poses de corpo inteiro.
- Uma voz própria da Lupa.
- Medir onde os jogadores desistem do tutorial (analytics).

## Pré-requisitos

- [hub-start/06](../hub-start/06-starter-island.md) e [07](../hub-start/07-opening.md) (a chegada e a abertura), [board-battle](../board-battle/) (a tela da luta), [capture](../capture/) e [berries](../berries/) (a Semente e a Fruta), [story](../story/) (os Marcos) e [dialogue-box](../dialogue-box/) (a caixa de fala com a plaquinha).

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-lupa](01-lupa.md) | O busto na caixa de fala, a arte da Lupa no jogo e a abertura e os parabéns falados por ela | concluída; falta o dono conferir no jogo |
| [02-recorded-battle](02-recorded-battle.md) | O script que grava as 3 lutas (uma por inicial) pelo motor do servidor e a tela da luta tocando a gravação, sem o servidor | concluída; falta o dono conferir no jogo |
| [03-tutorial-director](03-tutorial-director.md) | O diretor: o escurecer, a mãozinha, os toques travados e o roteiro dos passos da luta e da captura | concluída; falta o dono conferir no jogo |
| [04-tutorial-flow](04-tutorial-flow.md) | A chegada do bando no Hub, o Pular, o fim com a Lupa, o Marco e a migration de quem já joga | concluída; falta o dono conferir no jogo |
