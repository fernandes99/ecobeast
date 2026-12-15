# Cliente Godot

O jogo, em **Godot 4.7 com GDScript**. Esta pasta é o projeto Godot: `res://` aponta para `client/`. As regras gerais (specs, vocabulário, servidor como autoridade) estão no `CLAUDE.md` da raiz.

## Estrutura

```
res://
  core/autoload/   GameData (catálogo), Router (telas), Api (HTTP e sessão), Session (jogador e login), Music (música, no canal Music), BattleIntro (transição da luta), WorldClock (a hora do mundo), WorldWeather (o tempo do mundo), Story (as cenas da história e os Marcos), PearlStore (a compra de Pérolas pela Google Play), Tour (o tour do Hub com a Lupa)
  core/auth/       AuthSession (a sessão no aparelho) e AuthService (login pelo navegador)
  core/data/       leitura do catálogo (da API) e validação
  core/story/      StoryLibrary (lê res://story/scenes/), StoryValidator e StoryGraph (a Linha da história)
  core/net/        ApiResponse
  core/services/   Result, GameService e ApiGameService (as rotas do jogador)
  domain/models/   classes de dados (RefCounted, sem Node)
  ui/theme/        tema, paleta e fontes
  ui/components/   componentes reutilizáveis (.tscn + .gd)
  ui/icons/        ícones SVG da interface, brancos (a moeda é colorida), tingidos pelo tema ou por modulate
  screens/         uma pasta por tela; main/ é a cena raiz
  assets/          sprites e sons (creatures/<slug>/front.png); music/ tem as músicas e o compose.py que as gera
```

Detalhes em `.specs/foundation/architecture.md`.

## Regras do cliente

- **Camadas:** `domain/` não usa Node, autoload, arquivo nem `get_tree()` — são só classes de dados; as regras moram no servidor. Telas leem o catálogo pelo `GameData` e o estado do jogador pelo `Session`; nunca abrem JSON nem `user://`.
- **Telas não calculam regras.** HP máximo, técnicas, recompensas vêm prontos dos serviços.
- **Serviços** são chamados com `await` e devolvem `Result` (`ok`, `data`, `error`). Telas só falam com o `Session`, nunca com `GameService`; com `ok` falso, mostram `error` e deixam o jogador onde está.
- **Rede e sessão:** chamadas ao servidor passam pelo `Api.request` (só a `HttpDataSource` tem o seu próprio `HTTPRequest`), com `authenticated = true` nas rotas do jogador. O `Api` guarda a sessão em `user://session.json`, renova sozinho e emite `session_lost` quando o servidor a recusa. O login acontece só no navegador: nenhuma chave do Supabase entra no cliente.
- **Dados de design** (o catálogo) moram no banco do servidor. O jogo baixa tudo no boot por `GET /v1/catalog` (`HttpDataSource`), e as tabelas estão espelhadas em `core/data/catalog_schema.gd`. O jogo é só online: sem resposta do servidor, ele não entra.
- **GDScript tipado:** declaração sem tipo é erro de script no projeto. Arquivos em `snake_case`, classes em `PascalCase`, nós acessados por `%NomeUnico`.
- Textos do jogador direto nas cenas e scripts (sem `tr`).
- **Telas novas:** registrar o id em `Router.SCREENS` (`core/autoload/router.gd`); parâmetros chegam em `setup(params)` antes do `_ready`; o conteúdo fica dentro de um `SafeArea`; painel aberto por cima da tela se fecha no voltar via `handle_back() -> bool`. Componentes com `set_*()` aceitam ser chamados antes de entrar na árvore.
- **Visual:** paleta escura de `.specs/visual-theme/README.md`. Fontes e estilos vêm do tema (`ui/theme/main_theme.tres`): variações de texto `TitleLabel` (Figtree Black), `LogoLabel`, `SecondaryLabel`, `BoldLabel` e `DangerLabel`; botões `OutlineButton`, `DangerButton`, `TabButton` e `CurrentTabButton` (abas com ícone em cima); botão `IconButton`; painéis `AvatarPanel`, `PlayerPanel`, `CoinChip`, `SectionPanel`, `TabBarPanel`, `ElementPill`, `BannerPanel` e `NamePlatePanel`; barras `HpBar` e `XpBar`. Um painel inteiro tocável estende `TapPanel`. As telas azuis abertas pelo Hub (Loja, Refúgio, Ecobeasts, Mochila, Missões, Perfil, Batalha e o detalhe do Ecobeast) não usam essas variações: montam tudo por código com as peças do `ShopStyle`, o `HudStyleBox` e o rodapé `HudFooter`, nas cores de `UiPalette.HUD_*`. Antes de criar um componente, veja os que já existem, como o `CreatureFace` (o rosto num círculo), o `CreaturePortrait` (o corpo inteiro), o `StatRadar`, o `ItemIcon`, o `ElementIcon` e o `ElementBadge`, o `TamerSprite`, o `CreatureSprite` e o `CreatureIdle` (o idle de frente da folha da luta, ou o `front.png`). Toda pixel art da interface é um `PixelArtRect` (`ui/components/`) ou usa o `PixelSnap.zoom` (`ui/pixel_snap.gd`), com cada pixel da arte num número inteiro de pixels reais. Nenhuma cena ou script tem cor fixa: as da interface vêm de `UiPalette`, as de Elemento do catálogo, e um estilo que precisa mudar de cor por instância é copiado do tema (`duplicate`) antes de pintar. As cores do tema repetem as de `UiPalette`: mude as duas juntas. O detalhe (os componentes, os arquivos de arte e de onde saem, o Domador em camadas e o terreno do mapa) está em "Visual" no `client/SYSTEMS.md`.
- **Entrar na luta:** toda abertura da tela `board_battle` passa antes por `await BattleIntro.cover(foco, opponent)`. Se ele devolver `false`, não abra a luta.
- **Voltar para casa:** sempre pelo `Home.go()`, que usa o `Router.go_to`, porque o servidor guarda uma exploração só.
- **História:** uma cena nunca entrega item, moeda ou Ecobeast; o servidor só guarda os Marcos.
- **Arte gerada por script:** as músicas saem do `assets/music/compose.py` (mude a partitura lá e rode de novo), e o terreno e as peças dos `make_*` de cada pasta, citados no `client/SYSTEMS.md`. O `make_wardrobe.gd` não regrava as folhas listadas em `assets/tamer/hand_drawn.json`, que o dono edita à mão no F6.
- **Referência dos sistemas:** antes de mexer num destes, leia a seção dele no `client/SYSTEMS.md`: Visual, Ecobeasts do mapa, Domadores NPC do mapa, Bestiário, Entrar na luta, Música, Editor de roupas, Editor de ilhas, Zoom de Explorar, Ilhas, Dia e noite, Tempo, Névoa de Explorar, Desempenho de Explorar, Minimapa e mapa grande, História, Hub, Interface de Explorar, Competitivo, Apresentação do mapa sorteado, Ilha casa, Insígnias e Liga, Interiores, Vozes das falas, Papéis, Detalhe do Ecobeast, Interface da luta, Itens, Pérolas.
- Versione os arquivos `.uid` que o Godot cria ao lado dos scripts; `.godot/` fica fora do git.

## Editando dados do catálogo

- O catálogo se edita no banco, pelo Table Editor do Supabase (schema `ecobeasts`). As Técnicas também se editam e se criam pelo F1, na aba Técnicas (`SkillForm`, `.specs/skill-editor/`), com a conta em `MAP_EDITOR_USER_IDS`. A mudança chega ao jogo na próxima abertura, em até 1 minuto (o servidor guarda o catálogo montado por 60 s).
- As colunas, tipos, chaves e FKs estão em `core/data/catalog_schema.gd`, espelho de `.specs/game-data/architecture.md` e de `server/prisma/schema.prisma`. Tabela ou coluna nova muda os três no mesmo commit, com a migration.
- Ids são estáveis: nunca renumere nem reaproveite.
- O `CatalogValidator` confere o catálogo baixado a cada abertura. Um erro aparece na tela "Erro nos dados do jogo", com a lista, e no console.
- `server/prisma/seed-data/` é só a foto da carga inicial do banco; não é editada.
- A última cópia baixada fica em `user://catalog_cache.json` (no Windows, `%APPDATA%\Godot\app_userdata\Ecobeast\`) e serve só para o servidor responder `304` quando nada mudou.

## Comandos

O executável do Godot está em `C:\Godot\` (use a versão `_console` na linha de comando). Da raiz do repositório:

```bash
# o servidor precisa estar no ar: o jogo baixa o catálogo dele
cd server && npm run start:dev

# rodar o jogo sem janela por alguns frames (confere erros de script)
godot --headless --path client --quit-after 30

# o mesmo, mostrando também os avisos de script (-d liga o depurador)
godot --headless -d --path client --quit-after 60
```

O endereço da API é a configuração `ecobeast/api/base_url` do `project.godot` (padrão `http://localhost:3100`). No editor do Godot, abra (ou importe) o arquivo `client/project.godot`.

Depois de criar uma classe nova (`class_name`), abra o projeto no editor uma vez (ou rode `godot --headless --path client --editor --quit`) para o cache de classes ser atualizado; o modo `--script` depende dele.
