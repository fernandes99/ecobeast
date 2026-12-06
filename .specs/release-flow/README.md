# release-flow

Versões do app: a `main` vira a produção (o servidor no Render, o banco de produção e o APK que sai dela), e cada versão nova é construída numa branch `release/X.Y.Z`, testada só no PC contra um banco de dev. O conteúdo feito nos editores (F1 e F2) passa do dev para a produção por uma migration gerada por script.

Iniciativa **planejada**: o desenho foi fechado com o dono em 2026-12-06, mas ele vai implementar no futuro. As fases ainda não têm spec própria; o desenho técnico está no [architecture.md](architecture.md).

## Contexto

Em 2026-12-06, o dono pediu: "eu gostaria de começar a versionar as versões do app. O objetivo aqui é eu ter uma versão de apk de debug estável, que vai estar olhando para o servidor daquela versão. E ter uma outra versão que será trabalhada só em dev local".

Como estava nesse dia:

- **Um banco só.** O servidor no PC, os e2e e o servidor do Render (`https://ecobeast.onrender.com`) usam o mesmo projeto do Supabase. Qualquer migration feita no dia a dia já muda o banco que o APK usa.
- **Uma branch só.** Tudo vai direto na `main`, sem tags. O Render publica a pasta `server/` (ver as decisões globais no [roadmap.md](../roadmap.md)).
- **O cliente escolhe o servidor** em `client/project.godot`, pelo `ecobeast/api/base_url` (`http://localhost:3100`) e pelo `base_url.android` (o Render), lidos em `res://core/autoload/game_data.gd` e `res://core/autoload/api.gd`.
- **A versão do APK** está em `client/export_presets.cfg`: `version/name="0.1"` e `version/code=1`, com o APK saindo em `builds/ecobeast-debug.apk`.
- **O conteúdo dos editores só existe no banco.** As rotas de `server/src/editor/` gravam direto nas tabelas as ilhas, os Interiores, as Arenas e a Liga, os NPCs, as missões, os Domadores, as Técnicas e os tipos de objeto, sem nenhum arquivo no git. O mesmo vale para o que se edita à mão no painel do Supabase. Já as tabelas e os dados criados por migration (como os tempos do mundo e os Traços) estão em `server/prisma/migrations/`.

## Objetivos

1. Um APK estável, gerado da `main`, que conversa com o servidor e o banco da mesma versão e não quebra com o trabalho do dia a dia.
2. Um banco de dev separado, onde o trabalho de cada release é feito e testado no PC.
3. O conteúdo feito nos editores durante uma release chegando à produção junto com o código, por um arquivo no git.
4. Versões numeradas (`vX.Y.Z`) com tag na `main`, e um passo a passo de lançamento e de correção urgente.

## Anti-objetivos

- Mudar a `main` de papel: ela continua sendo onde o Render publica.
- Reformar os editores para salvar em arquivos (o caminho B, abaixo). Fica para depois, se a migration de conteúdo não bastar.
- Lojas, assinatura do APK de lançamento, ícones e iOS: são da iniciativa `release-pipeline` (17 no roadmap).
- Rodar o F2 contra o banco de produção.

## Decisões

Do dono, em 2026-12-06:

| Decisão | Motivo |
| --- | --- |
| A `main` é a produção, como hoje: o Render publica a `main` e todo APK é gerado dela | O APK estável sempre olha para o servidor da mesma versão |
| Cada versão nova é trabalhada numa branch `release/X.Y.Z`, que nasce da `main`; ela não usa o Render, usa o servidor no PC e o banco de dev | O dia a dia não encosta na produção |
| Quando a release está pronta, ela é juntada na `main` e as migrations rodam no banco de produção | Lançar é um merge |
| O banco de dev é um **segundo projeto do Supabase na nuvem**, e não o Supabase local pelo Docker | Nada para instalar (o PC não tem Docker nem WSL); o login pelo Google e o teste no celular funcionam como hoje |
| O progresso dos jogadores não precisa sobreviver às releases, por enquanto | Simplifica a primeira versão do fluxo. Mesmo assim, pelo desenho as migrations rodam por cima dos dados, e o progresso fica |
| O conteúdo dos editores vai para a produção como **migration no git**, gerada por um comando antes do merge | O conteúdo viaja com o merge como o código, sem reformar os editores |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e no `architecture.md`):

| Decisão | Motivo |
| --- | --- |
| O projeto Supabase de hoje vira a **produção**, e o novo vira o **dev** | O Render não muda, e o progresso que já existe fica onde está; o dev nasce das migrations mais uma cópia única do conteúdo da produção |
| A migration de conteúdo traz só a diferença entre o dev e a produção, e insere ou atualiza pelo id | Arquivo pequeno a cada release; no banco de dev, onde os dados já existem, ela roda sem mudar nada |
| Se a migration for apagar algo que um jogador da produção usa (uma ilha descoberta, uma missão em andamento), o comando avisa e não escreve o arquivo | Não quebrar o progresso de ninguém sem o dono decidir |
| O Render roda `prisma migrate deploy` a cada deploy da `main` | Juntar na `main` já aplica tudo, sem passo manual esquecível |
| `X.Y.Z`: Z sobe numa correção urgente, Y numa release com novidades e X num marco grande | O padrão de versões mais conhecido (semver) |
| O `version/code` do Android vem da versão: `X*10000 + Y*100 + Z` (a `0.2.0` é 200) | Sobe sempre e sai da versão, sem contador à parte |
| Correção urgente: branch `hotfix/X.Y.Z` saída da `main`, juntada de volta nela, e depois a `main` juntada na release em andamento | A correção chega à produção sem levar junto a release pela metade |
| Primeira versão: o estado da `main` quando a iniciativa começar vira a `v0.1.0`, e o trabalho novo segue na `release/0.2.0` | Um ponto de partida claro |

### Caminhos considerados

| Caminho | Como | Por que não (ou não agora) |
| --- | --- | --- |
| Uma branch `release/X.Y.Z` por versão lançada, com o Render apontando para a da versão atual | `main` seguiria sendo o dia a dia | O dono preferiu a `main` como produção e as releases como o lugar de trabalho |
| `develop` fixa + `main` estável (git-flow) | Uma branch de trabalho para sempre | Quase igual ao escolhido, mas a release com número deixa claro o que vai em cada versão |
| Só tags, sem branches | Marcar a `main` | Sem lugar para corrigir uma versão sem levar o trabalho novo junto |
| Supabase local pelo Docker | `supabase start` no PC | Precisa de WSL, Docker Desktop (2 a 4 GB de RAM) e configurar o Google à mão para o endereço local. Dá para trocar depois sem mudar as branches |
| Script que copia as tabelas de conteúdo do dev para a produção | Cópia direta no lançamento | Cega: não fica no git o que mudou |
| (B) Editores salvando em arquivos (um JSON por ilha) que o servidor carrega | Conteúdo como código | Reforma em todos os editores; uma iniciativa à parte, se um dia valer a pena |

## Fora do escopo

- O APK de lançamento assinado e as lojas (`release-pipeline`).
- Ambiente de homologação na nuvem para as releases (um terceiro servidor). As releases são testadas no PC.

## Pré-requisitos

Nenhuma iniciativa. Precisa de acesso do dono ao painel do Supabase (para criar o projeto de dev), ao painel do Render e ao Google Cloud (para o login pelo Google no projeto de dev).

## Fases

| Fase | Assunto | Status |
| --- | --- | --- |
| 01 | `dev-database`: o projeto Supabase de dev, com as migrations e a cópia única do conteúdo da produção; o login pelo Google nele; o `.env` do PC e os e2e apontando para ele | planejada |
| 02 | `content-migration`: o comando que compara o conteúdo do dev com o da produção e escreve a migration de conteúdo | planejada |
| 03 | `deploy-migrations`: o Render rodando `prisma migrate deploy` a cada deploy da `main`, e as variáveis de produção conferidas | planejada |
| 04 | `versions-and-branches`: a versão no APK, as tags, o passo a passo de lançamento e de correção urgente, a regra nova no `CLAUDE.md`, a `v0.1.0` e a `release/0.2.0` | planejada |
| 05 | `client-version-check` (proposta): o servidor diz a versão mínima do app, e um APK antigo pede para atualizar | proposta |

## Dúvidas em aberto

1. **Como o Render está configurado hoje?** Se ele publica a cada push na `main`, qual é o comando de build, e se o plano dele permite um passo antes do deploy (o "pre-deploy command" não existe no plano grátis; no grátis, o `migrate deploy` entra no comando de build). Conferir no painel na fase 03.
2. **Quais tabelas são conteúdo.** A proposta é: toda tabela do schema `ecobeasts` que não é do jogador. A fase 02 lista as duas metades e o dono confere.
3. **Testar uma release no celular.** O dono disse que todo APK sai da `main`. Se um dia quiser testar a release no celular, dá para criar um segundo perfil de exportação ("Android Dev") com uma *feature tag* própria que aponta para o IP do PC. Fica para quando ele pedir.
4. **APK antigo depois de uma release.** Quem ainda tem o APK da versão anterior vai falar com o servidor novo e pode quebrar. A fase 05 resolve com uma versão mínima; até lá, cada release pede gerar e instalar o APK novo.
5. **Outras sessões na mesma pasta.** As sessões do Claude dividem esta pasta e o mesmo git. Trocar de branch muda para todas. A regra da fase 04 precisa dizer em que branch elas trabalham (a release em andamento) e que ninguém faz commit direto na `main`.
