# Análise: BENTEVI — versão 0.7.8

**Fonte:** código e capturas do teste de interface (português e japonês), com foco em `01c_abertura`, `02_bilheteria_1924`, `11_coroa`, `16b_caixao_duas_medalhas`, `24a_registro_1899`, `33_molde_1899`, `52_tabela_1899`, `53_viga_cordas`, `56b_tabua_1899`, `58_parede_1924`, `61_batismo` e `64_tombo`. **Data:** 06/12/2026. **Comparação:** `docs/analise-v0.7.7.md`.

## O que mudou

1. **Abertura do jogo:** 4 quadros com movimento lento e legenda (`intro_panel.gd`), com "Pular" e o voltar do Android. Roda só no "Novo jogo" do prólogo.
2. **Zooms que não batiam com a cena (prompts 146–158):** coroa (4 versões), fecho do caixão, molde, tábua votiva, tabela de sinais, batismo, tombo, parede de 1924, registro e viga. As imagens que eram edições da anterior foram alinhadas a ela, então as áreas de texto e de toque continuam valendo. Molde, tábua e tabela têm composição nova e foram medidos de novo.
3. **Tábua votiva:** a faixa da legenda veio baixa (105 px) para 5 linhas. No corte, a pintura foi encolhida 12% na vertical e a faixa ficou 70% mais alta, sem marca visível. O texto agora quebra linha numa área só (`TABUA_RECTS`, `logic_cap4.gd:66`).
4. **Plaquinhas nos escaninhos (159 e 160):** só a prateleira foi recortada e aplicada nas 7 variantes da bilheteria. A chave de 1899 não entrou no recorte.
5. **Toque no telegrama (achado do usuário):** em 1899 o nome escondido do fogão (`nome_fogao`) ficava por cima da porta aberta e da carta. Por isso, o toque na carta abria o nome em vez do fogão. Agora um ponto de toque do fogão cobre a carta e fica por cima, e o nome foi para a portinhola de baixo (`hotspots.gd:18-21`). Um teste novo confere isso.
6. **Som:** 3 músicas e 17 efeitos do ElevenLabs no lugar dos sintetizados (`tools/importar_audio.py`). Sinos e apitos do prólogo continuam sintetizados, porque o puzzle depende da altura do som.
7. **Ícone:** proposta B (olho com a menina) no ícone adaptativo do Android, no ícone do projeto (web) e em 512 px para a Google Play.

## Comparação com a 0.7.7

| Item | Situação |
| --- | --- |
| Zooms da coroa, caixão, molde e tábua diferentes da cena | **Resolvido** |
| Tabela deitada na arte, em pé na cena | **Resolvido** |
| Fundo azul no batismo, no tombo e na parede de 1924 | **Resolvido** |
| Texto do batismo e do tombo cruzando a pauta pintada | **Resolvido** (páginas lisas) |
| Letra pequena no Livro de Tombo | **Continua** (menor, mas legível no print) |
| Toque no telegrama abria o nome escondido | **Resolvido** (novo achado) |
| Ícone padrão (círculo branco no Android 8+) | **Resolvido** |
| Tamanho da web | **Piorou:** 15,2 → 20,0 MiB (+4,4 MiB de música) |

## Puzzle game

- **Justiça dos puzzles:** as pistas não mudaram de lugar. O fecho do caixão agora é igual na cena e no zoom, e as medalhas caem nos encaixes pintados (observado em `16b`). A tabela de sinais em pé repete a cena, com cada linha de texto apoiada na pauta (observado em pt e ja).
- **Dicas:** sem puzzle novo; a cobertura é a mesma da 0.7.7.
- **Áreas de toque:** a falha do telegrama foi a única encontrada. Pode haver o mesmo caso em outra cena (um nome escondido por cima de um objeto). Isso é inferido e não foi conferido cena por cena: vale um teste que procure pontos escondidos sobre objetos.
- **Save:** a abertura não grava nada. O jogo só começa a salvar depois dela.
- **Regras fixas:** sem amarelo novo (só o peito do pássaro, no ícone); zooms sem moldura nem margem; o "Pular" tem 48 dp.

## Ganhos rápidos (impacto × esforço)

1. **Web mais leve (alto × baixo):** as duas músicas de fundo somam 2,8 MiB. Baixar a qualidade de q3 para q1 tira uns 1,5 MiB; a diferença deve ser pequena no alto-falante do celular (a conferir de ouvido). É uma linha em `tools/importar_audio.py`.
2. **Ícone da web (médio × baixo):** o `index.icon.png` tem 425 KiB porque é o PNG de 512 px. Uma versão de 256 px fica com uns 100 KiB.
3. **Teste de pontos escondidos (médio × baixo):** procurar em todas as cenas ponto escondido em cima de objeto, como no fogão.
4. **Letra do Tombo (médio × médio):** a página agora é lisa, então dá para aumentar `TOMBO_RECTS`.

## Números

- 651 testes ok + teste de interface (pt e ja).
- APK 45,9 MiB (limite 80). Web 20,0 MiB no total para prólogo + 4 capítulos, ~4 MiB por capítulo (limite 8).
