# Prompts dos ícones de Técnica que faltam

Em 2026-12-11 faltavam 28 das 138 Técnicas; em 2026-12-12 entraram a Fagulha e o Bafo Quente, nos 2 quadros vazios do lote 5. São 5 lotes, cada um numa imagem de 3 colunas e 2 linhas, lidas da esquerda para a direita e de cima para baixo. Cada prompt já vem completo: é só copiar o bloco inteiro de um lote.

Os ícones são **genéricos**: mostram o efeito, não um Ecobeast, porque a mesma Técnica serve para vários. No máximo aparece uma parte anônima do corpo (pelo, chifre, língua, asa) entrando pela borda, sem rosto.

## Padrão (o que o `cut_icons.gd` precisa)

- **Imagem:** paisagem 3:2, de 1264 × 848 (como as outras) ou maior, por exemplo 1536 × 1024. JPG, PNG ou WEBP.
- **Grade:** 3 colunas × 2 linhas de quadros **quadrados** e do mesmo tamanho.
- **Separação:** faixas de **preto puro** (#000000), retas, de 8 a 16 px, de ponta a ponta da imagem, entre os quadros e na borda de fora. O script acha os quadros por elas: uma faixa com degradê, sombra ou brilho atrapalha.
- **Quadro:** a cena vai até a borda (sem moldura, cantos arredondados ou margem), e nada importante encosta na borda, porque o recorte entra uns 6 px.
- **Saída:** cada quadro vira `client/assets/skills/<slug>.png` em 256 × 256, sem transparência, mostrado num círculo pequeno no botão da Técnica. Por isso o efeito fica no centro e grande, legível em 64 px.
- **Estilo:** pintura digital de ícone de habilidade de jogo de fantasia, com pincel suave, texturas pintadas, luz de contorno, cor forte do Elemento e o fundo um pouco mais escuro nas bordas. Nada de anime ou chibi.
- **Sem:** criaturas inteiras, rostos, texto, letras, números, símbolos de interface, pessoas, armas, ou qualquer coisa de franquia existente.

Depois de salvar a imagem em `art-source/skills/`, o recorte é:

```
godot --headless --path client -s ../art-source/skills/cut_icons.gd -- <imagem> <slug1> ... <slug6>
```

Um `-` no lugar do slug pula o quadro.

---

## Lote 1 — Arcano e Metal

Slugs: `olhar_do_veu vortice_do_portal teleporte estilhaco jato_de_escoria tempera`

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square fantasy game ability icons, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Each panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every panel: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Arcane, violet) A pair of huge glowing violet spiral "portal eyes" opening in the darkness, hypnotic rings of violet light spiraling out toward the viewer. Dark night background.
2. (Arcane, violet and gold) A big swirling violet-and-gold portal vortex, sucking pebbles, dust and leaves into its center in a straight stream. Dark starry background.
3. (Arcane, violet) Two small round violet rifts made of sparkling dust, one on the left and one on the right, with a stream of glittering violet particles arcing from one to the other, like something vanishing here and reappearing there. Dark violet background.
4. (Metal, steel and orange) A jagged red-hot iron shard flying straight toward the viewer, trailing sparks and thin smoke. Dark grey rocky background.
5. (Metal, orange slag) A thick jet of boiling orange-and-black molten slag blasting forward from the edge of the panel, heavy glowing droplets flying. Dark volcanic background.
6. (Metal, steel and orange) A curved riveted metal armor plate, half glowing red-hot and half hit by a splash of cold water bursting into white steam, the cooled part polished and gleaming with a bright highlight. Dark stone background with warm glow.
```

## Lote 2 — Metal, Volt e Gelo

Slugs: `metal_fundido guarda_de_ferro choque_de_pelo estatica investida_faiscante avalanche_estatica`

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square fantasy game ability icons, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Each panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every panel: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Metal, molten orange) Molten metal pouring down from above and spreading forward in a wide fan, the ground in front bursting into flames. Dark smoky background.
2. (Metal, steel grey) Heavy riveted iron plates snapping shut into a round protective dome, bright sparks bouncing off its surface as if blows just hit it, a warm orange glint on the steel. Dark background.
3. (Volt, yellow) A mass of fluffy fur entering from the side and bumping into the center, the fur crackling with yellow static sparks, a small electric impact flash. Dark blue background.
4. (Volt, yellow) Fluffy fur strands standing on end, releasing a burst of zigzag yellow electric discharges outward in every direction. Dark background.
5. (Volt, yellow) A fast charge seen as a bright streak of motion lines rushing forward, a long trail of yellow sparks behind it, ending in an electric impact flash. Dark background.
6. (Ice, icy blue) A wide fan of snow avalanching forward, full of tiny yellow electric sparks, the ground below turning to white frost. Cold blue background.
```

## Lote 3 — Toxina, Inseto e Psíquico

Slugs: `lingua_acida pele_de_nectar abraco_da_flor po_cintilante po_animador ovacao`

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square fantasy game ability icons, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Each panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every panel: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Toxin, lime green) A long sticky pink tongue lashing out from the edge of the panel toward the viewer, dripping glowing lime-green acid. Dark swampy background.
2. (Toxin, lime and gold) A thick glistening coat of golden-lime nectar forming a protective shell, heavy drops sliding down it, small green sprouts growing from its surface. Soft dark green background.
3. (Toxin, lime and crimson) Big crimson-and-violet lily petals closing tight around the center like a crushing hug, lime nectar dripping down into a bubbling toxic puddle below. Dark background.
4. (Insect, lilac and sparkle) A cloud of shimmering lilac-and-pink glitter dust swirling forward in a dizzying spiral. Dark background.
5. (Psychic, pink and gold) A soft shower of sweet pink-and-gold dust whose glowing motes rise upward in a warm, uplifting light. Dark warm background.
6. (Psychic, pink and gold) A festive burst of colorful confetti and pink-gold sparkles raining down from above, like a cheering crowd. Dark background lit by the burst.
```

## Lote 4 — Inseto, Flora, Vento e Sombra

Slugs: `mel_grudento zumbido nuvem_de_polen chuva_de_mel redemoinho mordida_sedenta`

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square fantasy game ability icons, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Each panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every panel: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Insect, golden honey) A thick, glossy puddle of golden honey spread across the ground, long sticky strands stretching up from it, a leaf and a pebble stuck in it. Warm dark background.
2. (Insect, yellow and amber) A pair of translucent insect wings beating so fast they blur, rings of sound ripples spreading forward from them. Dark background.
3. (Flora, golden green) A dense golden cloud of pollen billowing forward, tiny glowing grains drifting in it. Dark green background.
4. (Insect, golden honey) Heavy globs of golden honey raining down from above and splattering on the ground. Warm dark background.
5. (Wind, pale teal) A whirling tornado of wind with three spiral arms, dust, grass blades and leaves spinning around it, the ground swirled beneath. Dark stormy background.
6. (Shadow, dark purple and crimson) Ghostly jaws made of dark purple-black smoke snapping shut in a bite, with small glowing crimson motes of life being drawn back out of the bite like a stream. Dark misty background.
```

## Lote 5 — Psíquico e Fogo

Slugs: `cabecada_zen mantra_firme olhar_teimoso aura_serena fagulha bafo_quente`

Os quadros 5 e 6 entraram em 2026-12-12, com a Fagulha e o Bafo Quente do Ruvo e do Snelt (`.specs/starter-skills/01-ruvo-fire-skills.md`). Gerado em 2026-12-12: `mente_fogo_icons.webp`.

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square fantasy game ability icons, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Each panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every icon: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Psychic, lilac) A pair of curled horns entering from the edge and striking forward in a precise headbutt, a calm lilac flash of psychic impact at the tips. Dark stone background.
2. (Psychic, lilac and stone) Floating stones with glowing lilac marks circling the center and forming a translucent shield of stone and lilac light. Dark mountain background.
3. (Psychic, lilac) A single glowing violet eye staring out of the darkness without blinking, a heavy pressure of lilac light weighing down from it. Dark background.
4. (Psychic, lilac and gold) A serene lilac aura glowing in the center, with a ring of floating stones and abstract glowing lilac marks (not letters) circling it. Calm dark sky background.
5. (Fire, orange and red) A single small bright spark of fire flying forward with a short glowing trail, a few tiny embers crackling off it. Dark background.
6. (Fire, orange and red) A short wide puff of hot breath fanning out forward in a triangle of heat shimmer and soft orange flame, coming from the edge of the panel. Dark smoky background.
```

## Lote 6 — Água (5 ícones)

Slugs: `borrifo estalo_d_agua mare_vazante ressaca quebra_mar -`

As Técnicas físicas de Água do Nilu e o Borrifo, de 2026-12-12 (`.specs/starter-skills/02-nilu-water-skills.md`). Gerado em 2026-12-12: `agua_icons.png`.

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square panels, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Panels 1 to 5 are fantasy game ability icons; panel 6 is only a plain soft dark-grey gradient (not black), with nothing in it. Each icon panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every icon: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Water, light blue) A light spray of small water droplets flying forward in a short fan, a few bright drops catching the light. Dark background.
2. (Water, blue and white) A big crab-like pincer entering from the edge and snapping shut, a sharp burst of water and a white shock ring bursting from the tips. Dark background.
3. (Water, deep blue and teal) A swirl of dark blue water spiraling inward, pulling small glowing teal motes of life toward the center like an ebbing tide. Dark sea background.
4. (Water, blue and white foam) A strong surging wave crashing forward low over the ground, white foam churning at its front. Dark stormy sea background.
5. (Water, deep blue and white) A gigantic wave smashing against dark rocks in a huge explosion of white spray and blue water. Dark stormy background.
6. Plain soft dark-grey gradient, empty.
```

## Lote 7 — Flora, Fogo e Água (4 ícones)

Slugs: `cerca_de_espinhos mergulho_da_fenix fogueira charco - -`

A Cerca de Espinhos e o Mergulho da Fênix da linha do Seedlet, de 2026-12-12 (`.specs/starter-skills/03-seedlet-thorn-skills.md`). A Fogueira e o Charco, as Técnicas de campo do Ruvo e do Nilu (`.specs/starter-skills/05-fire-water-fields.md`), entraram nos quadros 3 e 4. Gerado em 2026-12-12: `flora_fogo_agua_icons.png`.

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square panels, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Panels 1 to 4 are fantasy game ability icons; panels 5 and 6 are only a plain soft dark-grey gradient (not black), with nothing in them. Each icon panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for every icon: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icons must be GENERIC: they show the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Flora, deep green) A thick bramble of sharp thorny vines bursting up out of the ground in a tight cluster, glowing green light between the thorns. Dark forest-floor background.
2. (Flora, green and gold) A streak of golden leaves diving down diagonally like a comet, sharp leaf blades flaring around a bright green-gold core. Dark sky background.
3. (Fire, orange and red) A small campfire of glowing embers and low flames burning on a patch of cracked ground, sparks rising. Dark night background.
4. (Water, light blue) A shallow round puddle of water spreading over the ground, small ripples and a few splashing drops in it. Dark background.
5. Plain soft dark-grey gradient, empty.
6. Plain soft dark-grey gradient, empty.
```

## Lote 8 — Arrancada Flamejante (1 ícone)

Slugs: `arrancada_flamejante - - - - -`

A Arrancada Flamejante do Ruvo, de 2026-12-12 (`.specs/starter-skills/07-fire-dash.md`), no quadro 1.

```
Create ONE landscape image (3:2, 1536x1024) containing a grid of 6 square panels, 3 columns x 2 rows, all panels the same size. Separate the panels with straight solid pure-black (#000000) gutters about 12 px wide that run the full width and height of the image, plus a solid pure-black outer border. Panel 1 is a fantasy game ability icon; panels 2 to 6 are only a plain soft dark-grey gradient (not black), with nothing in them. The icon panel is a full-bleed painted scene that reaches the panel edge: no frames, no rounded corners, no inner margins.

Style for the icon: hand-painted digital illustration, like a spell/ability icon of a fantasy RPG. Painterly brushwork with textured surfaces, strong rim light, rich saturated colors of the element, slightly darker vignette toward the edges. NOT anime, NOT chibi, NOT cartoon.
The icon must be GENERIC: it shows the magical effect itself, because many different creatures can use the same ability. Do NOT draw any creature, character, animal or face. At most, an anonymous body part (fur, claw, horn, tongue, wing) may enter from the edge of the panel, with no face. One clear effect, big and centered, readable even when shrunk to 64 px. No text, no letters, no numbers, no UI symbols, no humans, no weapons.

Panels, left to right, top to bottom:

1. (Fire, orange and red) A blazing streak of fire dashing forward low over the ground from left to right, a bright white-yellow head at the front and a trail of tall flames burning on the cracked ground behind it, sparks flying. Dark night background.
2. Plain soft dark-grey gradient, empty.
3. Plain soft dark-grey gradient, empty.
4. Plain soft dark-grey gradient, empty.
5. Plain soft dark-grey gradient, empty.
6. Plain soft dark-grey gradient, empty.
```
