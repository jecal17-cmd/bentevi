# Análise: BENTEVI — versão 0.7.2 (local, não publicada)

**Fonte analisada:**
- código e APK 0.7.2 (code 21);
- teste de interface em português e japonês (capturas 50 a 68);
- os 592 testes de regra;
- a comparação lado a lado de cada cena do Cap. 4 com o seu zoom.

**Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.0.md`; a 0.7.1 foi só local e não teve análise própria.

**Objetivo:** o jogo está pronto para a demo do mês 6 e para o lançamento?

## Resumo executivo

O Capítulo 4 está com arte de verdade:
- 23 das 24 imagens previstas estão no jogo, com os ícones.
- As áreas de toque foram remedidas.
- A parede dos milagres de 1924 passou a ser tocada na própria arte.
- Os textos (tabela, bilhete, tábua, mineiro, batismo e Livro de Tombo) são escritos sobre a arte, nos 6 idiomas.

Os três pontos mais importantes:
1. **A parede dos milagres não bate entre a cena e o zoom.** A ordem dos ex-votos e a boneca são diferentes, e é justamente o objeto do puzzle.
2. **O texto do Livro de Tombo ficou pequeno no zoom.**
3. **Os Caps. 2 a 4 continuam liberados** no APK de teste.

## Notas (0 a 10)

| Dimensão | 0.7.0 | 0.7.2 | Por quê |
| --- | --- | --- | --- |
| Estrutura técnica | 8 | 8 | As áreas de texto sobre a arte ficam em constantes por zoom (`*_RECTS` em `logic_cap4.gd`). Um único desenho com quebra de linha serve aos 6 idiomas (`_draw_wrapped_on_art`, `zoom_panel.gd`). |
| Navegação | 8 | 8 | Sem mudança. |
| Completude funcional | 8 | 8 | Prólogo e 4 capítulos jogáveis; 21 de 31 nomes. |
| Usabilidade | 7 | 8 | O Cap. 4 tem arte, sem os retângulos com rótulo. A parede de 1924 é tocada na imagem. |
| Acessibilidade | 7 | 7 | O texto do Livro de Tombo no zoom ficou pequeno (item 3). |

## Comparação com a 0.7.0

| Item da 0.7.0 | Situação |
| --- | --- |
| 1. Cap. 4 com arte provisória | **Resolvido** em 23 de 24 imagens. O zoom da cortina de 1899 usa um recorte da cena (`logic_cap4.gd:432`, `fallback`). |
| 2. Parede de 1924 como lista de botões | **Resolvido**: 8 células de toque sobre a arte (`EX_VOTO_CELLS`, `logic_cap4.gd:66`). A de 1899 mostra só a arte. |
| 3. Cordas difíceis de seguir | **Melhorou**: as cordas terminam nos badalos pintados, e a da esquerda sobe reta até o sino grande. Só duas se cruzam. Falta medir no celular. |
| 4. Carta do coronel no limite do painel | Sem mudança. |
| 5. Caps. 2 a 4 liberados | **Pendente.** |
| Sinos do zoom fora da ordem da cena | **Novo e resolvido** na própria versão (prompt 118). |
| Texto pintado nos proclamas ("Marriage banns") | **Novo e resolvido** (prompt 121). |
| Cruz da porta do campanário latina, e não em T | **Resolvido em código** nas 4 cenas de 1924. A arte veio latina duas vezes. |
| Coerência entre cena e zoom | **Novo**: itens 1, 4, 5 e 6 abaixo. |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | Pistas visíveis. A parede de 1899 mostra o prego vazio no lugar da boneca. **Observado:** nas cenas de 1899 e 1924 do altar, a boneca e o prego ficam no mesmo lugar. **Inferido:** a ordem diferente no zoom pode fazer o jogador achar que os olhos "mudaram de lugar" (item 1). |
| Dicas | 13 de 13 etapas com 3 níveis (sem mudança). |
| Áreas de toque × arte | Remedidas nas 3 vistas, todas acima da barra de itens (y < 920). A pia fica quase toda atrás da barra, e o toque pega só a borda (`hotspots.gd:113`). Os pontos de nome escondidos mantêm 112 px. |
| Objetos que parecem tocáveis e não são | **Observado:** o quadro escuro da Virgem, na cena de 1924, e a janela alta não respondem ao toque. Os dois são cenário e não atrapalham. |
| Save | Sem mudança no `GameState`. |
| Regras fixas | Amarelo só na linha de Celeste (boneca, lacre, ícones da boneca e da carta). Sem texto pintado: os proclamas vieram com rabiscos ilegíveis, e o folheto do banco traz rabiscos que imitam letras. **Pendente de decisão:** a boneca pende do prego pela linha no pescoço e parece enforcada (cena, zoom e variantes). |
| 31 nomes | 21 de 31. |

## Desempenho

| Medida | 0.7.0 | 0.7.2 | Meta |
| --- | --- | --- | --- |
| APK (arm64) | 36,10 MiB | 38,79 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 12,6 MB | 15,4 MB (prólogo + 4 capítulos, cerca de 3 MB por capítulo) | ≤ 8 MB por capítulo ✔ |
| Testes | 592 | 592 | — |

A arte do Cap. 4 somou +2,7 MiB no APK, abaixo da estimativa de +5 a +7 MiB.

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Parede dos milagres: na cena, a fileira de baixo é menino, olhos, casinha e boneca; nos zooms 111 e 112, é olhos (numa plaquinha), menino, casinha e boneca. A boneca do zoom de 1924 é de pano; a da cena é de madeira, de vestido. | `parede_zoom_1899/1924.jpg` contra `nave_1924.jpg` | 2 | Baixo | Prompts 122 e 123; depois, remedir `EX_VOTO_CELLS`. |
| 2 | Caps. 2 a 4 liberados no APK de teste. | — | 3 (lançamento) | Médio | Desbloqueio pago antes do Cap. 2. |
| 3 | Texto do Livro de Tombo pequeno no zoom (cerca de 19 px na tela de 1920), porque as páginas da arte são estreitas e inclinadas. | `TOMBO_RECTS`, `logic_cap4.gd:64` | 2 | Baixo | Mostrar só o livro no zoom (recorte da arte com `region`), o que aumenta a página cerca de 1,4×. A página inteira também aparece em letra grande no painel da grade. |
| 4 | Zoom da cortina de 1899 sem arte própria; o recorte da cena é coerente, mas tem menos detalhe. | `logic_cap4.gd:432` | 1 | Baixo | Prompt 124. |
| 5 | A cruz de Lorena não aparece girada nem com o nicho aberto, embora o texto diga que "range e gira". | `confessionario_1924_nicho.jpg`, `fim_capela.jpg` | 1 | Baixo | Prompts 126 e 127. |
| 6 | A tabela de sinais na cena de 1899 é uma grade de colunas; no zoom, linhas pautadas. | `coro_1899.jpg` | 1 | Baixo | Prompt 125. |
| 7 | O texto dos encaixes diz "Ao pé da parede", mas na arte braços e pernas ficam pendurados na parede, abaixo dos ex-votos. | `logic_cap4.gd:309` | 1 | Baixo | Trocar por "Na parede, abaixo dos ex-votos," nos 6 idiomas. |
| 8 | O painel da grade desenha uma página própria, e não a arte do Livro de Tombo. | `grade_panel.gd:66` | 1 | Médio | Aceitável: a página precisa de grade de palavras exata. Reavaliar quando houver tempo. |
| 9 | A boneca parece enforcada. | cena 94, variantes, zoom 112, ícone | — | — | Decisão de tom, do usuário. |

## Plano de ação

1. **Ganhos rápidos:**
   - gerar os prompts 122 e 123 (parede) e o 124 (cortina);
   - aumentar o Livro de Tombo no zoom (item 3);
   - trocar "Ao pé da parede" (item 7).
2. **Próximo ciclo:**
   - desbloqueio pago antes do Cap. 2;
   - decidir o tom da boneca e o sobrenome de Manoel Bento.
3. **Antes do lançamento:**
   - revisão nativa das traduções do Cap. 4;
   - medir FPS e duração do Cap. 4 com jogadores (meta de 50 a 55 min);
   - declarar a arte gerada por IA na Steam.

## Limitações

- O FPS no celular não foi medido.
- As capturas vêm do Godot com tela virtual, não de um aparelho.
- A legibilidade do Livro de Tombo foi estimada pelo tamanho em pixels.
- A versão não foi publicada; a web não foi testada no navegador do celular.
