# Análise: BENTEVI — versão 0.6.1

Fonte analisada: código, as 18 imagens do Cap. 3 enviadas pelo Jean, capturas do teste automático (prólogo → fim do Cap. 3), APK 0.6.1 (code 14) e web no navegador · Objetivo: pronto para a demo do mês 6 e para o lançamento? · Data: 29/11/2026 · Comparação: `docs/analise-v0.6.0.md`

## Resumo executivo

O Capítulo 3 agora tem toda a arte: 6 cenas, 4 variantes, 7 zooms e 5 ícones, com as áreas de toque remedidas sobre as imagens. Nenhuma imagem falta: o script de conferência achou as 66 imagens referenciadas no código e os ícones dos 27 itens. Para o APK caber nos 35 MiB, as imagens passaram de WebP 78% para 65%, sem diferença visível. Os três pontos que mais pesam: (1) a margem do APK caiu para 0,45 MiB, então o Cap. 4 não cabe sem decidir a meta; (2) o desbloqueio pago segue ausente; (3) o dechado da cena não é igual ao do zoom (cosmético; prompts 80–82).

## Notas (0–10)

| Dimensão | Nota | 0.6.0 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8,5 | Correções de imagem em script (`tools/corrigir_cap3.py`), repetíveis |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 9 | 8 | Cap. 3 com arte completa |
| Usabilidade | 8,5 | 8,5 | Áreas de toque batem com a arte; textos do molde, do dechado e do manto caem nos espaços em branco |
| Acessibilidade | 7 | 7 | Sem mudança |
| Justiça dos puzzles | 8,5 | 8,5 | Pistas legíveis na arte; dechado da cena diferente do zoom (ver #3) |

## Comparação com a 0.6.0

| Item | Situação |
| --- | --- |
| Arte do Cap. 3 (prompts 62–79) | **Resolvido**: 18 de 18 imagens |
| Áreas de toque provisórias | **Resolvido**: remedidas nas 3 vistas, nas 6 costuras, nas 7 etiquetas, no manto e no molde |
| APK perto do limite | **Piorou e foi contido**: 36,96 MiB com a arte a 78% → 34,55 MiB a 65% |
| Bolso secreto aceita chute | Pendente (sev. 1) |
| Desbloqueio pago, inglês, aprovação do enredo da 0.6 | Pendentes |
| **Novo:** dechado e molde das cenas diferentes dos zooms | Prompts opcionais 80–83 |

## Ajustes feitos nas imagens recebidas

| Imagem | Problema | Ajuste |
| --- | --- | --- |
| Todas | 2576×1438 (não exatamente 16:9) | Recorte central para 16:9 e redução para 1920×1080 |
| 1899 e variantes (7) | Enquadramento levemente diferente da base | Alinhadas à cena de 1924 (erro médio < 1 px) |
| `bastidor_1899` | O lencinho veio com "J"; o roteiro pede "L" (Lúcia) | Letra apagada e "L" bordado em itálico, na mesma cor (`tools/corrigir_cap3.py`) |
| `costura_1899` | Carretéis vermelho, verde e azul na caixa (fora da paleta) | Cores levadas para sépia só naquela faixa |
| Folha de ícones | — | Recortada sem halo nem furos (conferida sobre vermelho) |

## Puzzle game

| Verificação | Resultado | Evidência |
| --- | --- | --- |
| Pistas visíveis | **Sim.** Molde, dechado, manto e tampa legíveis nas capturas 33, 35, 36 e 31 | `logic_cap3.gd` (`_molde`, `_dechado`, `_manto`); `zoom_panel.gd` (`MANTLE_AREA`) |
| Dedutível | Sim; o bolso ainda aceita chute (6 opções sem custo) | `logic_cap3.gd` `choose()` |
| Dicas | 8 etapas × 3 níveis | `content.gd` `c3_*` |
| Áreas de toque × arte | **Batem** (observado nas 6 cenas com a grade sobreposta). O nome escondido do pedal foi para a roda de ferro, porque o pedal fica embaixo da barra de itens | `hotspots.gd` (Cap. 3) |
| Objetos que parecem tocáveis e não são | A mala pequena de 1899 (baú) e o lampião (costura e manequim de 1899): sem efeito, cobertos por áreas vizinhas ou só decoração (inferido: baixo risco) | `bastidor_1899`, `manequim_1899` |
| Save | Sem mudança: cada ação grava na hora | `game_state.gd` `commit()` |
| Regras fixas | Amarelo só na linha de Celeste, no pássaro do dechado e no "L"; cenas até a borda; ícones sem moldura | Capturas 30–41 |
| Plano | Coerente com o desenho do Cap. 3 | `docs/cap3-quarto-de-costura.md` |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Margem do APK de 0,45 MiB: o Cap. 4 não cabe | `export_presets.cfg`, `tools/ajustar_importacao.py` | 3 | Baixo (decisão) | Decidir a meta (proposta: jogo completo ≤ 80 MB como App Bundle; web só com a demo). Baixar mais a qualidade ou a resolução já começa a aparecer na arte |
| 2 | Caps. 2 e 3 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 3 | Dechado das cenas com 10 motivos em 2 colunas; o zoom tem 7 em 1 coluna | `bastidor_1924`, `bastidor_1899`, `bastidor_1924_bau_aberto` | 2 | Baixo (arte) | Prompts 80–82 |
| 4 | Molde de 1899 da cena (vestido inteiro) diferente do zoom (peças soltas) | `manequim_1899` | 1 | Baixo (arte) | Prompt 83 |
| 5 | Gaiola aparece só na variante do baú aberto | `bastidor_1924_bau_aberto` | 1 | — | Manter: antecipa o epílogo. Some se o prompt 81 for gerado |
| 6 | Bolso secreto aceita chute | `logic_cap3.gd` | 1 | Baixo | Costura errada fica aberta na cena |
| 7 | Sem inglês | `content.gd` | 2 (lançamento) | Alto | Tabela de tradução antes da demo da Steam |

## Tamanho e desempenho

| Medida | 0.6.0 | 0.6.1 | Limite |
| --- | --- | --- | --- |
| APK | 33,98 MiB | 34,55 MiB (WebP 65%) | ≤ 35 ✔, margem de 0,45 |
| Composição do APK | — | motor 22,5 MiB · imagens 11,2 MiB (a 78%) · resto 2,7 MiB | — |
| Web (`index.pck`) | 9,8 MB | 10,4 MB (4 capítulos) | ≤ 8 MB por capítulo ✔ |
| Web no navegador | Sem erros | Sem erros no console (Chromium) | — |

## Limitações

- Sem aparelho real: FPS e tempo até a primeira cena não medidos.
- WebP 65% conferido em recortes ampliados no PC (sem diferença visível para 78%); falta olhar no celular.
- Esta sessão não tem permissão de escrita no GitHub: a 0.6.1 não foi publicada.
