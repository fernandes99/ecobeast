# 09. As taxas pela raridade

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [08-clod-rarity](08-clod-rarity.md), [lume-line/03](../lume-line/03-noclume-rarity.md), [glimshell-line/03](../glimshell-line/03-glimshell-rarity.md), [fuzzap-line/03](../fuzzap-line/03-fuzzap-rarity.md), [budflit-line/03](../budflit-line/03-galafly-rarity.md), [bumbit-line/03](../bumbit-line/03-bloomarch-rarity.md)

## Contexto

Em 2026-11-28, o dono trocou a raridade de 10 Ecobeasts (as fases acima). A raridade é só o rótulo do catálogo: quem decide o quanto um Ecobeast aparece é a taxa de cada bioma (`species_biomes.rate`, o peso dele no sorteio do bioma, multiplicado pela zona) e quem decide o quanto é fácil de capturar é a `capture_rate`. O dono pediu: "atualize todas as taxas deles também para alguma taxa que faça sentido para o nome da raridade".

## A escala

Escolha de Claude (_a revisar_), tirada das linhas que o catálogo já tem (a Puffcoo, o Snekit e o Snelt para Comum, o Lume, o Prayling e o Hopling para Incomum, o Tidebud para Raro e o Veilmoth para Épico). O nascimento é a taxa no melhor bioma; os outros biomas ficam na mesma proporção de antes.

| Raridade | 1ª forma | 2ª forma | Forma final | Captura (1ª, 2ª, final) |
| --- | --- | --- | --- | --- |
| Comum | 30 a 60 | perto de 10 | 2 a 4 | 75, 45, 30 |
| Incomum | 20 a 35 | 6 a 12 | 2 a 3 | 55, 35, 25 |
| Raro | 10 a 15 | 4 a 6 | 1 a 2 | 40, 25, 15 |
| Épico | perto de 10 | — | 1 a 2 | 25, 15 |

Numa linha de duas formas, a segunda usa a coluna da forma final. Os 9 iniciais são Raros mas nascem muito mais, de propósito, e ficam fora da escala.

## Escopo

A migration `rarity_rates`, só nos 10 Ecobeasts que mudaram de raridade:

| Ecobeast | Raridade | Captura | Biomas antes | Biomas agora |
| --- | --- | --- | --- | --- |
| Clod | Comum | 45 → 75 | Pedra 40, Colina 35, Deserto 50… | igual (já é de Comum) |
| Ingot | Raro | 45 → 15 | Pedra 5, Montanha 10, Deserto 5 | 1, 2, 1 |
| Noclume | Raro | 45 → 15 | Boreal 3 | 1 |
| Glimshell | Raro | 45 → 40 | Pedra 20, Praia 15 | 12, 8 |
| Lumoshell | Raro | 45 → 25 | Pedra 6, Praia 4 | 4, 2 |
| Prismback | Raro | 45 → 15 | Pedra 2, Praia 1 | 1, 1 |
| Fuzzap | Raro | 75 → 40 | Montanha 10, Neve 40, Geleira 20 | 3, 12, 6 |
| Blizzvolt | Raro | 35 → 15 | Montanha 3, Neve 10, Geleira 6 | 1, 3, 2 |
| Galafly | Incomum | 25 (igual) | Planície 3, Colina 1 | 2, 1 |
| Bloomarch | Incomum | 25 (igual) | Planície 3, Colina 1 | 2, 1 |

## Fora do escopo

- As zonas (`species_biome_zones`), que seguem multiplicando a taxa como antes.
- Os outros Ecobeasts: os que já estavam fora da escala (como o Crag, Incomum com Pedra 25 e Montanha 25) ficam para quando o dono pedir.

## Requisitos

- **RF-01:** Os 10 Ecobeasts têm a `capture_rate` e as taxas de bioma da tabela acima. Nenhum bioma ganha ou perde linha.

## Critérios de aceite

- [x] O banco tem as taxas da tabela.
- [ ] No jogo, o Fuzzap e o Glimshell aparecem bem menos que antes, e a captura dos Raros finais fica difícil.

## Verificação

Em 2026-11-28, a migration foi aplicada no banco (`prisma db execute` e `migrate resolve --applied`, só ela), e a consulta deu as taxas da tabela.
