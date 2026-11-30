# 08. Os rostos de velho e a cor do rosto

- **Status:** concluída (falta o dono conferir na Aparência)
- **Depende de:** [07](07-pixellab-wardrobe.md)

## Contexto

Em 2026-11-30, o dono pediu um rosto "que lembre um velho" no corpo do PixelLab, com uma prévia antes das animações. Viu a prévia (as sobrancelhas grossas e caídas, os olhos meio fechados, as rugas, o nariz e o bigode) e pediu: "Pode fazer dois, com bigode e sem. Também queria que tivesse o controle dos bigodes (seria a mesma parte do rosto, e os lugares que puderem inserir cor customizada, nesse caso é o bigode, mas no futuro também o olho e etc... vão usar esse campo de cor)."

## Escopo

- O lugar Rosto ganha a cor, como o Cabelo: as paletas de cabelo, aplicadas às cinzas-chave que o rosto tiver.
- Dois rostos novos, Velho e Velho de bigode, com as sobrancelhas e o bigode nas cinzas-chave.

## Fora do escopo

- Os olhos coloridos: os Rostos 1 a 3 continuam sem cinza-chave, e a cor não muda nada neles por enquanto.
- A criança: os rostos novos só têm a folha de adulto (como toda peça nova desde a fase 2).
- Paletas próprias do rosto: o rosto usa as de cabelo.

## Requisitos

- **RF-01:** A migration `face_color` muda o `palette_kind` do lugar 1 (`face`) para `hair` e dá cor a todo rosto já vestido (`player_appearance_parts` e `npc_appearance_parts`, `palette_id` nulo no lugar 1): a do cabelo que a mesma pessoa veste, ou a paleta 2 (Castanho) sem cabelo. O seed (`appearance_slots.json` e `npc_appearance_parts.json`) segue a mesma regra.
- **RF-02:** A mesma migration cria as peças 33 (`face_old`, "Velho") e 34 (`face_old_stache`, "Velho de bigode"), no lugar 1, de todos os corpos e sem `hair_cut`; o seed (`appearance_parts.json`) tem as mesmas linhas.
- **RF-03:** O Domador criado pelo servidor nasce com o Rosto 1 na paleta 2 (`DEFAULT_FACE`).
- **RF-04:** O `from_pixellab.py` desenha os dois rostos (`FACES`: `old` e `old_stache`) sobre os olhos de `EYES`, só sobre a pele, nas 3 vistas com olho, na cor do contorno: o olho caído de 2 pixels (as 2 linhas de baixo da faixa) e a sobrancelha grossa em cima dele, de 3 pixels, caindo 1 pixel para o lado de fora; as rugas e o nariz em marrom meio transparente (escurecem qualquer pele): o pé de galinha no canto de fora, a olheira embaixo do olho, duas rugas na testa e o nariz de 2 pixels entre os olhos. O Velho de bigode tem ainda o bigode de 2 linhas embaixo do nariz, com as pontas e o meio de baixo mais escuros, e a boca embaixo. A sobrancelha usa as cinzas-chave 180 e 80, e o bigode, 230 e 130, que viram as cores do cabelo pela paleta do rosto. `... --only face_old face=face_old` e `... --only face_old_stache face=face_old_stache` gravam os dois, e o Correndo segue a cabeça, como os outros rostos.
- **RF-05:** A Aparência (o `TamerEditor`, também no botão Aparência da ferramenta NPC do F2) mostra a Cor no lugar Rosto. Vestir uma peça de um lugar com cor, sem cor escolhida antes, usa a paleta da peça vestida que tiver o mesmo tipo (o rosto pega a cor do cabelo); sem nenhuma, a primeira do tipo. Ao abrir, a peça de um lugar com cor que vem sem cor ganha a cor pela mesma regra.
- **RF-06:** O `hand_drawn.json` ganha os dois rostos.

## Critérios de aceite

- [ ] Na Aparência, o Velho e o Velho de bigode aparecem no Rosto, e trocar a Cor do rosto muda a sobrancelha e o bigode.
- [ ] O Domador de antes continua igual, com o rosto na cor do cabelo dele.
- [ ] Os NPCs pessoas abrem sem o erro "precisa de uma paleta hair".

## Desenho técnico

- `server/prisma/migrations/<data>_face_color/migration.sql`, `server/prisma/seed-data/` (`appearance_slots.json`, `appearance_parts.json` e `npc_appearance_parts.json`), `server/src/player/player.service.ts`, `server/src/catalog/catalog-tables.spec.ts`, `server/src/domain/appearance/appearance.spec.ts` e os e2e que mandam o rosto sem cor (`player.e2e-spec.ts` e `npcs-editor.e2e-spec.ts`).
- `client/assets/tamer/from_pixellab.py` (`FACES`, `face_images`), `client/assets/tamer/parts/face_old/` e `face_old_stache/`, `client/assets/tamer/hand_drawn.json`.
- `client/ui/components/tamer_editor.gd` (a cor ao vestir e ao abrir).
- `.specs/tamer-appearance/architecture.md` (a tabela dos lugares).

## Verificação

Os testes do servidor (`lint`, `typecheck`, `test` e os e2e da aparência), o `--check-only` do `tamer_editor.gd` e uma cena temporária que monta o `TamerSprite` com o Velho de bigode e o cabelo Branco, fotografada.

## Tarefas

- [x] A migration, o seed e o servidor.
- [x] Os dois rostos no script.
- [x] A cor na Aparência.
- [x] A foto no jogo.

## Notas

- A migration já foi aplicada no banco (`prisma migrate deploy`).
- O teste da Colina (`map-generator.spec.ts`, rolling-hills/01) estourou os 5 s com a suíte inteira e passa sozinho; não tem relação com esta fase.
