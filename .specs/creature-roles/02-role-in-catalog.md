# 02. O papel no catálogo

- **Status:** concluída (falta o dono conferir no F1 alguns papéis contra as specs das linhas)
- **Depende de:** [README](README.md) (os papéis e os subpapéis)
- **Libera:** a tela Ecobeasts nova ([hub-start/20](../hub-start/20-ecobeasts-screen.md)), que mostra o papel no cartão

## Contexto

Até aqui, o papel de cada Ecobeast estava só nas specs: neste README e na seção "Papel" de cada linha. O banco não sabia de nada. Em 2026-12-05, ao redesenhar a tela Ecobeasts, o dono pediu o selo do papel em cada cartão ("eu quero com o selo agora"), e isso pede o papel no catálogo.

## Objetivo

O papel principal de cada espécie mora no banco, vem no catálogo para o jogo e aparece no F1. Nenhuma regra de jogo lê o papel: ele continua só um desenho, como o README decidiu.

## Fora do escopo

- O papel secundário e o segundo eixo (físico ou especial, rápido ou lento): continuam só nas specs.
- O papel no Bestiário: entra depois, se o dono quiser.
- Editar o papel pelo F1: ele se edita pelo painel do Supabase, como o resto do catálogo.
- Mudar o papel de um Ecobeast que já existe: o banco registra o que as specs já dizem.

## Requisitos

### Banco (schema `ecobeasts`)

- **RF-01 (`roles`):** a tabela nova tem `id`, `slug` (`^[a-z0-9_]+$`, único), `name` e `sort_order` (único), no mesmo formato de `rarities`. Ela recebe as 5 famílias, nesta ordem:

| `sort_order` | `slug` | `name` |
| --- | --- | --- |
| 1 | `guardian` | Guardião |
| 2 | `support` | Suporte |
| 3 | `controller` | Controlador |
| 4 | `attacker` | Atacante |
| 5 | `fighter` | Lutador |

- **RF-02 (`sub_roles`):** a tabela nova tem `id`, `slug` (único), `name`, `role_id` (FK para `roles`, `RESTRICT`) e `sort_order`. Ela recebe os 16 subpapéis do README, inclusive os que ainda dependem de uma regra nova (🆕), para nenhuma linha futura precisar de migração:

| Família | Subpapéis (`slug`: `name`) |
| --- | --- |
| Guardião | `wall`: Muralha, `taunter`: Provocador, `bodyguard`: Guarda-costas |
| Suporte | `healer`: Curandeiro, `protector`: Protetor, `inspirer`: Inspirador |
| Controlador | `weakener`: Enfraquecedor, `disruptor`: Perturbador, `architect`: Arquiteto, `positioner`: Posicionador |
| Atacante | `swift`: Veloz, `cannon`: Canhão, `sniper`: Atirador |
| Lutador | `brawler`: Brigão, `counter`: Contra-atacador, `initiator`: Iniciador |

- **RF-03 (`species.sub_role_id`):** a espécie ganha `sub_role_id`, uma FK obrigatória para `sub_roles` (`RESTRICT`). A família vem do subpapel. Assim, a espécie não pode ter um subpapel de uma família e a família de outra.
- **RF-04 (o preenchimento):** a migração preenche todas as espécies do banco antes de tornar a coluna obrigatória:
  - A forma final recebe o papel principal da tabela "Os papéis de hoje" do README ou, para as linhas que vieram depois, o da seção "Papel" da spec da linha.
  - As outras formas recebem o papel da forma final da linha delas. Se a linha se divide, recebem o da primeira forma final pela ordem do `id`.
  - Uma linha que nenhuma spec declara recebe o papel calculado pela regra de atributos do README, e ela é anotada em "Os papéis de hoje" com "(pela regra, sem spec)".
  - Quando uma linha está entre dois papéis, como o Venomaw, "entre Veloz e Lutador", vale o primeiro citado.

### Servidor

- **RF-05:** o `GET /v1/catalog` passa a mandar as tabelas `roles` e `sub_roles` (as duas em `catalog-tables.ts`) e o `sub_role_id` de cada espécie, com tudo documentado no OpenAPI.
- **RF-06:** os testes do catálogo conferem que toda espécie tem um `sub_role_id` que existe.

### Jogo

- **RF-07:** o `CatalogSchema` e os modelos do cliente leem `roles`, `sub_roles` e `CreatureSpecies.sub_role_id`. O `Catalog` responde qual é o papel e qual é o subpapel de uma espécie.
- **RF-08 (F1):** a aba de espécies do F1 mostra "Papel: Atacante Veloz" no detalhe da espécie.

### Specs e skill

- **RF-09:** "Os papéis de hoje" do README passa a dizer que o banco é a fonte, e a regra para toda linha nova ganha um passo: a migração da linha preenche o `sub_role_id`.
- **RF-10:** a skill `catalog-balance` passa a ler o papel do catálogo, e não mais da tabela do README.

## Critérios de aceite

- [x] As tabelas `roles` e `sub_roles` existem com as 5 famílias e os 16 subpapéis.
- [x] Toda espécie do banco tem um `sub_role_id`, e a coluna é obrigatória.
- [x] O `GET /v1/catalog` traz os papéis, e os testes do servidor passam.
- [ ] O F1 mostra o papel de cada espécie, e o dono confere alguns contra as specs das linhas.
- [x] O jogo abre normalmente com o catálogo novo.

## Como ficou

- O `sort_order` de `sub_roles` é único na tabela toda (1 a 16, na ordem das famílias), como o de `roles`, e não recomeça em cada família: assim a ordem dos subpapéis também é estável.
- A migração dá o papel das 21 formas finais pelo slug e passa às outras formas pela cadeia do `evolves_from_species_id`; nenhuma linha precisou da regra de atributos, porque todas as formas finais estão em "Os papéis de hoje".
- O `server/prisma/seed-data/` ganhou `roles.json` e `sub_roles.json`, e as 9 espécies do `species.json` ganharam o `sub_role_id`, porque o teste do `CATALOG_TABLES` pede um JSON por tabela e o seed precisa da coluna obrigatória.
- O `Catalog` responde com `get_species_role` e `get_species_sub_role` (também no `GameData`), e o F1 mostra "Papel: Atacante Veloz" abaixo dos Elementos e da raridade.

## Arquivos

- `server/prisma/schema.prisma`: os modelos `Role` e `SubRole` e `Species.subRoleId`.
- `server/prisma/migrations/20270313000000_species_roles/migration.sql`: o SQL à mão, com o preenchimento, aplicado com `migrate deploy` (sem `migrate dev`).
- `server/src/catalog/catalog-tables.ts` e os testes do catálogo.
- `client/core/data/catalog_schema.gd`, `client/domain/models/creature_species.gd`, os modelos novos `role.gd` e `sub_role.gd` e o `Catalog`.
- `client/tools/content_viewer/species_tab.gd`.
- `.specs/creature-roles/README.md` e `.claude/skills/catalog-balance/`.
