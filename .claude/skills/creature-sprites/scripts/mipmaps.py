"""Liga os mipmaps no .import das imagens que o jogo mostra reduzidas (ui-pixel-scale/01).

Rode na raiz do repositório depois do `godot --headless --path client --import`, e importe de novo
se ele disser que mudou algum arquivo.
"""

import sys
from pathlib import Path

PATTERNS = ["assets/creatures/*/front.png.import", "assets/creatures/*/face.png.import", "assets/skills/*.png.import"]
OFF = "mipmaps/generate=false"
ON = "mipmaps/generate=true"


def main() -> int:
    client = Path(__file__).resolve().parents[4] / "client"
    changed = 0
    for pattern in PATTERNS:
        for path in sorted(client.glob(pattern)):
            text = path.read_text(encoding="utf-8")
            if OFF in text:
                path.write_text(text.replace(OFF, ON), encoding="utf-8", newline="\n")
                changed += 1
    print(f"{changed} arquivo(s) com mipmaps ligados agora")
    return 0


if __name__ == "__main__":
    sys.exit(main())
