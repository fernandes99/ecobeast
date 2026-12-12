# 04. O Grovequill só de Flora

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [03-seedlet-thorn-skills](03-seedlet-thorn-skills.md)

## Contexto

O Grovequill, a forma do meio da linha do Seedlet, era Flora/Vento, como o Eagrow antes dele ([seedlet-line](../seedlet-line/README.md)). Ele é a ave-dinossauro sem asas, e na fase 3 já perdeu a Rasante por isso. Em 2026-12-12, o dono pediu: "Grovequill deve ser apenas do tipo planta, só vai receber o tipo vento no Arbornix".

## Escopo

- A migração `20270411000000_grovequill_flora`, que tira o Vento (slot 2) do Grovequill (8) em `species_elements`.

## Requisitos

- **RF-01:** O Grovequill fica só com a Flora (3) no slot 1. O Seedlet continua Flora, e o Arbornix continua Flora/Vento.
- **RF-02:** O learnset do Grovequill não muda: a Lufada Cortante (22) e o Vento a Favor (28) continuam nele, como Técnicas de outro Elemento, sem o bônus do Elemento na Lufada.

## Fora do escopo

- O rosto e as cores: o `CreatureFace` pinta o círculo pela cor dos Elementos do catálogo, então o Grovequill passa a ter o círculo inteiro verde sem mudar arquivo.
- Os Grovequill que os jogadores já têm: o Elemento é da espécie, então eles mudam junto.

## Critérios de aceite

- [x] O catálogo traz o Grovequill só com a Flora, e o Arbornix com a Flora e o Vento.
- [x] Os testes de unidade e os e2e do servidor tocados passam (o banco e o catálogo).
- [ ] O dono confere no jogo.
