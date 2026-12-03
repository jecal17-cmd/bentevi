# Análise: BENTEVI — versão 0.7.7

**Fonte:** código e capturas `56_mineiro_1899` e `66_grade_certa`. **Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.6.md`.

## Resumo

As duas decisões em aberto foram resolvidas pelo usuário e aplicadas.

1. **Lista do mineiro de 1899 na legenda.** Antes ela aparecia escrita solta na parede do zoom, o único texto do jogo sem papel. Agora fica abaixo da descrição, com as três peças separadas por "·". As traduções são as mesmas de antes, nos 6 idiomas (`logic_cap4.gd`, `_mineiro`). Um teste novo confere que a lista está na legenda.
2. **Grade de Cardano em arte.** O painel já usa página, madeira e plaquinha com a cruz assim que as imagens existirem (`grade_panel.gd`). A madeira é recortada célula por célula, porque os furos mudam com o idioma e a grade gira; cada furo ganha uma sombra por dentro, como um corte. Sem as imagens, fica o desenho liso de antes. Prompts 143–145 em `docs/prompts-arte-v0.7.7.md`.

3. **Grade em arte (143–145 recebidas):** página, madeira e plaquinha com a cruz estão no jogo. A grade ganhou margem para a plaquinha caber em qualquer lado depois de girar.
4. **Cap. 1, achados do usuário:**
   - **Espelho:** abrir a porta mostrava também o aparador aberto.
   - **Parede dos relógios:** abrir a gaveta do código mostrava também a gaveta de cima aberta, que pede a chavinha.

   **Causa:** as imagens inteiras supunham uma ordem (aparador antes da porta; gaveta de cima antes da do código; velas antes do caixão), mas o jogo não obriga essa ordem.

   **Correção:** essas cenas passaram a usar remendos: um pedaço por mudança, que se combinam em qualquer ordem (`ART_PATCHES`):
   - Espelho: recado, aparador e porta.
   - Relógios: gaveta de cima, gaveta do código e pêndulo.
   - Salão: caixão aberto, com ou sem as velas.

   Laboratório: receita, escrivaninha e pilão (ver abaixo). O recado volta a ficar tocável com a porta aberta, porque agora a arte o mostra. Saíram 7 imagens inteiras (`espelho_1924_aparador_sem_recado` apagada; as outras viraram fontes de remendo).

## Revisão de ordem (inferido a partir do código)

As demais variantes inteiras seguem uma ordem garantida pelos puzzles:
- **Bilheteria:** a gaveta só abre com a chave de 1899, e a chave só vem depois da câmera, que sai da mala.
- **Laboratório:** o pilão só aparece depois da escrivaninha.
- **Costura:** a caixa de carretéis só abre depois do bolso, que pede a tesoura.

Uma ordem que não dependia de um puzzle: **no laboratório, dava para abrir a escrivaninha antes de pegar a receita**, e a receita sumia da arte. Corrigido do mesmo jeito: receita, escrivaninha e pilão viraram remendos.

## Comparação com a 0.7.6

| Item | Situação |
| --- | --- |
| Texto solto na parede no zoom do mineiro | **Resolvido** |
| Grade desenhada em código | **Resolvido** (143–145) |
| Variantes do Cap. 1 que supunham uma ordem | **Resolvido** (remendos) |

## Justiça dos puzzles

A pista do mineiro continua visível e completa, agora na legenda. Ela se lê melhor no celular: a letra da legenda é maior que a do texto em tinta clara sobre a parede.

## Números

- 649 testes + teste de interface. APK 39,3 MiB; web 15,2 MiB.
- APK e web: ver o plano.
