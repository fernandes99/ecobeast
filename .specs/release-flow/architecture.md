# release-flow: arquitetura

O desenho que as fases da [release-flow](README.md) dividem: os dois ambientes, as branches, a migration de conteúdo, o lançamento e a correção urgente.

## Os dois ambientes

| | Produção | Dev |
| --- | --- | --- |
| Branch | `main` (e `hotfix/X.Y.Z`, que volta para ela) | `release/X.Y.Z` em andamento |
| Servidor | Render (`https://ecobeast.onrender.com`), publicado a cada push na `main` | `npm run start:dev` no PC (`http://localhost:3100`) |
| Banco | O projeto Supabase de hoje | Um projeto Supabase novo, só de dev |
| Quem usa | O APK gerado da `main` | O jogo rodando pelo editor do Godot (F5) e os e2e |
| Editores (F1, F2) | Desligados (`MAP_EDITOR_USER_IDS` vazia) | Ligados para o dono |
| Progresso | O dos jogadores | De teste, pode ser apagado à vontade |

O cliente não muda: no editor ele já usa o `localhost` (`ecobeast/api/base_url`), e no Android o Render (`base_url.android`), em `client/project.godot`. Como todo APK sai da `main`, o APK sempre fala com a produção.

O que muda no servidor é só o `.env`: no PC ele aponta para o projeto de dev (`DATABASE_URL`, `DIRECT_URL`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`), e no Render continua apontando para o de hoje. Os valores nunca vão para o git (o `server/.env.example` só ganha a explicação).

## As branches

```
main ──●────────────────●──────────●───────────────●──▶
     v0.1.0              \        v0.1.1           v0.2.0
        \                 \       /                /
         \                 hotfix/0.1.1           /
          \                        \             /
           release/0.2.0 ──●──●─────●(main)──●──●
```

- `main`: a produção. Só recebe merges de `release/*` e `hotfix/*`, nunca commit direto.
- `release/X.Y.Z`: nasce da `main` (`git switch -c release/0.2.0 main`). É onde todas as fases da versão são feitas, com um commit por fase, como hoje.
- `hotfix/X.Y.Z`: nasce da `main` para uma correção urgente na produção.
- Tag `vX.Y.Z`: na `main`, no commit do merge de cada lançamento.

## A migration de conteúdo

O conteúdo é tudo o que mora no banco e não é do jogador: o catálogo, as Técnicas, as ilhas, os Interiores, as Arenas e a Liga, os NPCs, as missões, os Domadores, os tipos de objeto e o que mais o F1, o F2 e o painel do Supabase gravam. A lista fechada das tabelas sai na fase 02.

O comando (nome proposto: `npm run content:migration`, em `server/`):

1. Lê as tabelas de conteúdo dos dois bancos: o de dev (`DATABASE_URL` do `.env`) e o de produção (uma variável só para ele, como `PROD_DATABASE_URL`, que fica só no `.env` do PC e nunca no Render nem no git).
2. Compara linha por linha, pelo id de cada tabela.
3. Escreve uma migration comum em `server/prisma/migrations/<data>_content_<X_Y_Z>/migration.sql`, com:
   - `INSERT ... ON CONFLICT (id) DO UPDATE` para o que é novo ou mudou;
   - `DELETE` para o que existe na produção e não existe mais no dev;
   - a ordem das tabelas respeitando as chaves estrangeiras (os pais antes dos filhos ao inserir, os filhos antes dos pais ao apagar).
4. Antes de escrever, procura nas tabelas do jogador da produção alguma linha que aponte para o que vai ser apagado (como `player_islands` e `island_discoveries` para uma ilha). Se achar, mostra o que é, não escreve o arquivo e espera o dono decidir.
5. Não muda nenhum dos dois bancos: só escreve o arquivo.

Como a migration insere ou atualiza pelo id, ela roda no banco de dev (onde os dados já existem) sem mudar nada. Assim, o `prisma migrate deploy` no dev registra que ela rodou, e as duas pontas ficam com o mesmo histórico de migrations.

Se nada de conteúdo mudou na release, o comando diz isso e não escreve arquivo.

## Lançar uma versão

Na `release/X.Y.Z`, com o trabalho pronto e testado no PC:

1. `cd server && npm run content:migration` e conferir o arquivo gerado.
2. `npm test && npm run test:e2e` contra o banco de dev.
3. Subir a versão do APK em `client/export_presets.cfg`: `version/name="X.Y.Z"` e `version/code` = `X*10000 + Y*100 + Z`.
4. Commit na release (`chore: lançamento X.Y.Z` ou junto da última fase).
5. Juntar na `main`: `git switch main && git merge --no-ff release/X.Y.Z`, e marcar `git tag vX.Y.Z`.
6. `git push origin main --tags`. O Render publica e o `prisma migrate deploy` aplica na produção as migrations de estrutura e a de conteúdo.
7. Conferir que o servidor subiu (`GET /v1/catalog` no Render) e gerar o APK da `main` pelo perfil "Android" do Godot.
8. Abrir a próxima: `git switch -c release/<próxima> main`.

## Correção urgente

1. `git switch -c hotfix/X.Y.Z main`, com o Z uma acima da versão em produção.
2. Corrigir, testar e subir a versão do APK.
3. `git switch main && git merge --no-ff hotfix/X.Y.Z && git tag vX.Y.Z && git push origin main --tags`.
4. Levar a correção para a release em andamento: `git switch release/<atual> && git merge main`.

Uma correção de conteúdo (uma ilha com um erro, por exemplo) é feita no F2 contra o banco de dev, e o hotfix leva a migration gerada pelo mesmo comando.

## Criar o banco de dev (fase 01)

1. Criar o projeto novo no painel do Supabase, na mesma região do de hoje.
2. Ligar o login pelo Google nele (Authentication > Providers), com a credencial do Google Cloud aceitando o endereço do projeto novo.
3. Trocar o `.env` do PC para o projeto novo e rodar `npx prisma migrate deploy` (as migrations todas, do zero).
4. Copiar uma vez o conteúdo da produção para o dev. Pode ser o próprio comando da fase 02 rodado ao contrário (produção → dev), ou um `pg_dump --data-only` só das tabelas de conteúdo. Decidir na fase.
5. Conferir se o `server/prisma/seed.ts` e o `recompute-island-hashes.ts` ainda são necessários num banco novo, e rodar o que for.
6. Rodar os e2e contra o dev. Eles deixam de mexer no banco que o APK usa (o "banco compartilhado" do commit `088e9acc`).
7. Pôr o id do dono, no projeto novo, em `MAP_EDITOR_USER_IDS` do `.env` do PC: os ids de usuário mudam de um projeto para o outro.
