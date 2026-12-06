# 06. A chegada na ilha do Hub

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [05-island-walk](05-island-walk.md)

## Contexto

Em 2026-11-29, o dono pediu: "estou pensando em apresentar eles 3 na ilha do hub (com cada um deles em um hexagono) e usuário tem que ir até um deles para escolher. Isso será a primeira coisa que vai acontecer, nenhuma das opções do hub vai ficar em amostra. Quando o usuário clicar em um dos hexagonos deles, deve mostrar a imagem de front dele e mais as opções de confirmar a escolha ou não. Deve ter uma descrição breve de cada um deles (usar a descrição), os tipos e etc." Depois da escolha, "vai tocar um som de sucesso, e depois uma mensagem de dialogo", e, antes de tudo, "dentro do hub a edição do domador e o nome dele".

Até aqui, o jogador novo passava por duas telas soltas antes do Hub: a Aparência com o nome (`appearance` com `onboarding`) e a escolha de 1 entre 3 em cartões (`starter_select`).

## Escopo

- `client/core/home.gd` (sem ilha casa, o `Home.start()` abre sempre o Hub).
- `client/screens/hub/` (`hub_screen.gd`, `hub_island.gd` e um `hub_arrival.gd` novo).
- `client/screens/starter_select/` (`confirm_panel.gd` e `.tscn`: a descrição e os Elementos).
- `client/assets/sounds/ui/` (o `success.wav` e o `make_success_sound.py` que o gera).

O servidor não muda: o nome, a aparência e o inicial já têm rotas.

## Requisitos

**A chegada**

- **RF-01:** Sem ilha casa, o `Home.start()` abre o Hub para todo jogador. Com o Domador sem nome ou sem inicial, o Hub começa na chegada: o topo, a placa da parte do dia, a fileira da equipe, o Explorar, a barra de abas e a etiqueta do Ecobeast ficam escondidos até o fim dela. O Voltar do aparelho fecha o painel aberto e, sem painel, não faz nada.
- **RF-02:** Sem nome, a chegada abre primeiro a criação do Domador por cima da ilha (o `TamerCreatorPanel`, com o nome e a aparência), na metade de baixo da tela, e o Domador da ilha veste cada mudança. A câmera põe o Domador no meio da parte de cima, que fica livre. O "Pronto" grava o nome e a aparência, e a chegada segue para a escolha.

**A escolha na ilha**

- **RF-03:** Os 3 iniciais (`starter_options`, na ordem do catálogo) ficam parados na ilha, cada um num hexágono da linha de trás (`HubIsland.STARTER_HEXES`), virados para a frente e sem plantas no hexágono nem nos dois da frente dele. O Domador não passa pelos hexágonos deles. Em cima, um texto pede: "Escolha o seu primeiro Ecobeast".
- **RF-04:** Tocar num inicial, no corpo dele ou no hexágono, leva o Domador pelo caminho mais curto até um hexágono vizinho ao dele. Na chegada, o Domador se vira para ele e abre o painel de confirmação. Se o Domador já está ao lado, o painel abre na hora. Tocar em outro lugar no meio do caminho troca o destino e cancela o painel.
- **RF-05:** O painel mostra o `front.png` do inicial, o nome, os Elementos (um ou dois), a descrição do catálogo (`species.description`), o aviso de que a escolha não se desfaz e os botões Escolher e Voltar. O Voltar, ou um toque fora do painel, o fecha, e o jogador continua andando pela ilha. A tela `starter_select` usa o mesmo painel.

**Depois da escolha**

- **RF-06:** O Escolher chama o `Session.choose_starter`. Se der certo, toca o som de sucesso (`assets/sounds/ui/success.wav`, no canal `Sfx`), os outros dois somem num brilho, e o escolhido passa a seguir o Domador, saindo do hexágono dele. Se der errado, o painel mostra o erro e continua aberto.
- **RF-07:** Logo depois, a caixa de fala (`TamerGreetingPanel`, com a voz da narração) mostra: "Parabéns pelo seu primeiro Ecobeast, {nome}! Ele é único, só seu, e o primeiro a gente nunca esquece. A partir de agora começa a sua aventura Ecobeast!" Tocar nela no fim fecha a fala, e a interface do Hub aparece aos poucos.
- **RF-08:** O som é um jingle curto de chip de videogame antigo, gerado pelo `make_success_sound.py` (só a biblioteca padrão do Python, e rodar de novo dá o mesmo arquivo).

**O que fica**

- **RF-09:** Quem já tem nome e inicial abre o Hub como antes, sem a chegada. A Aparência continua aberta pelo Perfil, e a `starter_select`, pelo passo `choose_starter` das cenas da história.

## Fora do escopo

- Arte nova para os iniciais, o painel ou a ilha.
- Mudar a regra do inicial no servidor.
- Uma fala para cada inicial.

## Critérios de aceite

- [ ] Um jogador novo cria o Domador por cima da ilha, anda até um inicial e o escolhe, ouve o som e lê a fala, e o Hub aparece com o escolhido seguindo o Domador.
- [ ] O Voltar do painel deixa o jogador andar e escolher outro.
- [ ] Quem já tem inicial abre o Hub sem a chegada.
- [x] O jogo sem janela abre sem erro de script.

## Verificação

```bash
python client/assets/sounds/ui/make_success_sound.py
godot --headless -d --path client --quit-after 240
```

Depois, no jogo, com uma conta nova (ou o Apagar progresso das Configurações): criar o Domador, abrir e fechar o painel de um inicial e escolher outro.

## Tarefas

- [x] O `Home.start()` sempre no Hub, e a interface escondida na chegada.
- [x] A criação do Domador por cima da ilha.
- [x] Os iniciais na ilha, o andar até eles e o painel com a descrição e os Elementos.
- [x] O som de sucesso, a fala e a volta da interface.
- [x] Atualizar o `CLAUDE.md`, o `client/CLAUDE.md`, o `TELAS.md` e o README da iniciativa.
- [x] A verificação.
