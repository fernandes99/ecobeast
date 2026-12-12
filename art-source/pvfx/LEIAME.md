# Efeitos PVFX Foundry

Pacote de efeitos em pixel art (PVFX Foundry 1.3, da Studio Deimos, licença CC0), guardado para usar depois nas Técnicas.

- `foundry-1.3/` é o pacote original sem nenhuma mudança: 353 efeitos, 147 variantes de cor e as versões legadas (0.10.0, 1.0.0 e 1.2.0). Leia `foundry-1.3/IMPORTING.md` e `foundry-1.3/importers/godot4/pvfx_import.gd` na hora de levar um efeito para o jogo.
- `catalogo.html` mostra todos os efeitos animados. Abra com dois cliques; ele lê o `catalogo-dados.js` ao lado.
- `catalogo-dados.js` é gerado pelo `gerar_catalogo.py` a partir do `pack.json` do pacote. Para atualizar depois de trocar o pacote, rode `python -I gerar_catalogo.py` dentro desta pasta.
