# Análise: BENTEVI — versão 0.6.4

Fonte analisada: código e APK 0.6.4 (code 17), capturas do teste de interface (`--smoke --shots`) e os prints do Jean da 0.6.3. · Data: 29/11/2026 · Comparação: `docs/analise-v0.6.3.md`

## Resumo executivo

Versão de coerência entre cena e zoom, apontada pelos prints do Jean:

- **Livro de registro:** foi redesenhado visto de cima, e o texto agora fica dentro das páginas.
- **Balança:** o desenho de linhas douradas deu lugar a peças da própria arte. O travessão gira e balança ao soltar, e os pratos ficam pendurados nas pontas.
- **Manto:** a cena mostra o manto esticado, com os mesmos 31 nomes e as mesmas letras amarelas do zoom. No zoom, a letra amarela perdeu o contorno grosso: ficou com contorno fino e três pontinhos embaixo.
- **Dechado:** passou a ter uma coluna de 7 motivos nas três cenas do bastidor, igual ao zoom. Antes eram 10 motivos em 2 colunas.

Nada mudou no enredo nem nas soluções.

## Comparação com a 0.6.3

| Item | Situação |
| --- | --- |
| Texto do livro fora da página (print 1) | **Resolvido**: livro visto de cima; texto em `Rect2(485, 250, 465, 330)` e `Rect2(1000, 250, 580, 220)` (`logic_cap2.gd:93`) |
| Balança do zoom diferente da cena, com dourado que concorre com o amarelo (print 2) | **Resolvido**: fundo + 9 peças recortadas (`balance_panel.gd`, `assets/art/balanca/`) |
| Letras amarelas do manto feias e quase ilegíveis (print 3) | **Resolvido**: itálico igual aos outros nomes, contorno fino e três pontos embaixo (`zoom_panel.gd`, `_draw_mantle`) |
| Cena do manto com rabiscos e estrelinhas laranja (print 4) | **Resolvido**: manto esticado com os 31 nomes reais (`tools/corrigir_bastidor_v064.py`) |
| Dechado da cena com 2 colunas e zoom com 1 (aviso do Jean) | **Resolvido**: 7 motivos numa coluna em 1899, 1924 e baú aberto |
| Opcionais 80–83 (dechado e molde iguais ao zoom) | 80–82 **resolvidos** por esta versão; 83 (molde) continua opcional |
| Revisão nativa das traduções, acróstico SOB A MESA, desbloqueio pago, declaração de IA na Steam | Pendentes |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | **Melhorou.** Antes, a cena mostrava 10 motivos (dois deles repetidos: flor e folha), e um jogador atento podia achar que havia mais de uma "flor". Agora cena e zoom mostram os mesmos 7 (observado nas capturas 35a e 35c). |
| Dicas | Sem mudança: as dicas do Cap. 2 (balança e registro) e do Cap. 3 (dechado e manto) continuam valendo, porque as soluções não mudaram. |
| Áreas de toque × arte | O manto ocupa x 685–1320 na cena nova. A área de toque (`hotspots.gd`, "manto": 560–1420) inclui os dois postes do bastidor. Não atrapalha, porque tocar no bastidor e tocar no manto é a mesma intenção. **Observado.** |
| Save | Sem mudança no save. Os 463 testes passam. |
| Regras fixas | O amarelo fica só na linha de Celeste e no bem-te-vi; o dourado da balança saiu. As cenas continuam sem moldura nem margem. |
| Desempenho | Ver a tabela abaixo. O FPS no celular não foi medido. |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Traduções sem revisão humana | `locale/*.po` | 3 (lançamento) | Médio (custo) | Revisão nativa, começando por japonês e chinês |
| 2 | Caps. 2 e 3 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 3 | Acróstico SOB A MESA fora do português | `logic_cap3.gd` | 2 | Baixo | Aprovar a tradução escrita junto |
| 4 | **Novo:** na cena, os nomes do manto usam a fonte do jogo, mais "impressa" que bordada | `bastidor_1924*.jpg` | 1 | Baixo | Aceitar, ou pedir ao Nano Banana uma textura de ponto por cima. **Inferido** (impressão visual) |
| 5 | **Novo:** no baú aberto, a ponta esquerda da tampa sai com um corte reto de poucos pixels, onde estava a gaiola da variante antiga | `bastidor_1924_bau_aberto.jpg` (x 40–130, y 612) | 1 | Baixo | Se incomodar, gerar o prompt 88 no Nano Banana a partir da cena nova |
| 6 | ~~A faixa "Pende para…" cobria a gavetinha da base~~ | `balance_panel.gd`, `_draw_scale` | 1 | Baixo | **Corrigido nesta versão**: a faixa foi para o alto do quadro |
| 7 | A Steam exige declarar o conteúdo gerado por IA | Página da loja | 2 (lançamento) | Baixo | Declarar ao cadastrar o jogo |

## Desempenho

| Medida | 0.6.3 | 0.6.4 | Meta |
| --- | --- | --- | --- |
| APK (arm64) | 35,53 MiB | 35,92 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 11,9 MB | 12,2 MB (prólogo + 3 capítulos) | ≤ 8 MB por capítulo ✔ |

## Plano de ação

1. **Ganhos rápidos:** aprovar o acróstico traduzido (#3); decidir se os itens #4 e #5 incomodam.
2. **Próximo ciclo:** desbloqueio pago (#2); Capítulo 4.
3. **Antes do lançamento:** revisão nativa das traduções (#1) e declaração de IA na Steam (#7).

## Limitações

- O FPS e o tempo até a primeira cena não foram medidos em celular. As capturas vêm do Godot com tela virtual.
- As capturas 35a e 35c foram tiradas durante o efeito de entrar na foto, por isso estão clareadas.
