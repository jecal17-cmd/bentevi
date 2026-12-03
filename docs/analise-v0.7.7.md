# Análise: BENTEVI — versão 0.7.7

**Fonte:** código e capturas `56_mineiro_1899` e `66_grade_certa`. **Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.6.md`.

## Resumo

As duas decisões em aberto foram resolvidas pelo usuário e aplicadas.

1. **Lista do mineiro de 1899 na legenda.** Antes ela aparecia escrita solta na parede do zoom, o único texto do jogo sem papel. Agora fica abaixo da descrição, com as três peças separadas por "·". As traduções são as mesmas de antes, nos 6 idiomas (`logic_cap4.gd`, `_mineiro`). Um teste novo confere que a lista está na legenda.
2. **Grade de Cardano em arte.** O painel já usa página, madeira e plaquinha com a cruz assim que as imagens existirem (`grade_panel.gd`). A madeira é recortada célula por célula, porque os furos mudam com o idioma e a grade gira; cada furo ganha uma sombra por dentro, como um corte. Sem as imagens, fica o desenho liso de antes. Prompts 143–145 em `docs/prompts-arte-v0.7.7.md`.

## Comparação com a 0.7.6

| Item | Situação |
| --- | --- |
| Texto solto na parede no zoom do mineiro | **Resolvido** |
| Grade desenhada em código | **Em andamento:** código pronto; aguardando 143–145 |

## Justiça dos puzzles

A pista do mineiro continua visível e completa, agora na legenda. Ela se lê melhor no celular: a letra da legenda é maior que a do texto em tinta clara sobre a parede.

## Números

- 629 testes + teste de interface.
- APK e web: ver o plano.
