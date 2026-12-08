# Ecobeast — contexto do projeto

Jogo mobile (Android/iOS, retrato) inspirado no Pokémon Simulator 4.5 (Birdiesoft, 2004): capturar, treinar e batalhar criaturas por menus e batalhas por turnos, sem mundo aberto. O jogo é **só online**, com o servidor decidindo as regras. O catálogo (`GET /v1/catalog`) e o jogador (`/v1/me`) já vêm do servidor, com login pelo Google; o progresso só existe no banco.

## Monorepo

```
.specs/     specs de todo o projeto (cliente e servidor)
GDD.md      regras, fórmulas e conteúdo
TELAS.md    as 16 telas do protótipo
client/     o jogo: Godot 4.7 com GDScript (regras em client/CLAUDE.md)
server/     a API: NestJS + Prisma sobre o Supabase (Postgres, Auth, Storage) (regras em server/CLAUDE.md)
```

O Godot fala **só com o NestJS**, nunca com o banco nem com a API automática do Supabase. Decisões da stack em `.specs/roadmap.md`; layout do repositório em `.specs/foundation/architecture.md`.

O dono do projeto é iniciante em Godot: explique conceitos do motor (cenas, nós, autoloads, `class_name`, sinais) quando aparecerem pela primeira vez.

## Comece pelas specs

Toda entrega nasce de uma spec em `.specs/`. Antes de implementar, leia:

1. `.specs/README.md` — convenção, regras e a ordem das fases do MVP.
2. O `README.md` e o `architecture.md` da iniciativa.
3. A spec da fase (`NN-assunto.md`).

A spec é a fonte da verdade. Se a implementação precisar divergir, atualize a spec no mesmo commit e diga o motivo. Documentos de design: `GDD.md` (regras, fórmulas, conteúdo) e `TELAS.md` (as 16 telas do protótipo).

## Regras de todo o projeto

- **Nunca** usar nomes, termos ou visuais do Pokémon no jogo. Use o vocabulário de `.specs/glossary.md`: Ecobeast, Domador, Semente de Vínculo, Bestiário, Elemento, Técnica, Traço, Temperamento, Genes, Treino, Santuário, Arena, Prismático, Ancestral, Evolução, Refúgio.
- **O servidor é a autoridade:** regras de jogo (stats, dano, captura, recompensas) são decididas pelo servidor; o cliente só exibe.
- **Dados de design** são tabelas relacionais (ids estáveis, FKs `<singular>_id`), descritas em `.specs/game-data/architecture.md`. Moram no banco (schema `ecobeasts`) e se editam pelo painel do Supabase. O estado do jogador guarda só ids do catálogo.
- Textos do jogador em pt-BR. A exceção são os nomes de Ecobeast, que não ficam em português e precisam ser entendidos em qualquer país. Eles podem juntar duas palavras, menos as linhas do Ruvo e do Nilu, que usam palavras inventadas.
- Toda arte de construção e de decoração de cidade segue o guia de estilo `.specs/town-art/style-guide.md`.
- Sem segredos no repositório (chaves do Supabase, senhas, tokens).
- Um commit por fase; commits só de spec usam `chore`, os de implementação `feat` ou `fix`.

## Onde o jogo está

O MVP de estrutura e todas as iniciativas seguintes estão no [`.specs/history.md`](.specs/history.md), uma por parágrafo, com os nomes técnicos e o que falta o dono conferir. O que vem depois está no `.specs/roadmap.md`.

Em resumo: o jogo é só online, com login pelo Google, e abre no Hub (a Home com a ilha, a equipe, o Explorar e a Batalha, e as abas Loja, Refúgio, Ecobeasts e Mochila). Explorar abre um mapa hexagonal sorteado pelo servidor ou uma ilha fixa feita no editor, com névoa, dia e noite, Ecobeasts selvagens e Domadores NPC, e a luta é por turnos num tabuleiro de hexágonos. Já existem captura, progressão (XP, nível, Técnicas e Evolução), Bestiário, Arenas e Liga, missões, salas de prédios, o nível do Domador e o competitivo (Glória). As ferramentas de desenvolvimento abrem com o jogo rodando pelo editor do Godot: F1 (catálogo e Técnicas), F2 (editor de ilhas e Interiores), F3 (debug da luta), F4 (debug de Explorar), F5 (debug do Hub: moedas e luta de teste) e F6 (editor de roupas).

- **Antes de mexer num sistema,** procure o nome dele no `.specs/history.md` e, no cliente, no `client/SYSTEMS.md`, e leia a pasta da iniciativa em `.specs/`.
- **Ao concluir uma iniciativa ou uma fase,** o parágrafo dela vai para o fim do `.specs/history.md`, e a referência de um sistema do cliente para o `client/SYSTEMS.md`. Este arquivo só ganha uma linha nova se for uma regra que vale em qualquer tarefa.
