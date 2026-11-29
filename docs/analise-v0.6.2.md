# Análise: BENTEVI — versão 0.6.2

Fonte analisada: código, as 3 imagens em inglês enviadas pelo Jean, capturas do teste automático (prólogo → fim do Cap. 3) em português, inglês, japonês, coreano e chinês simplificado e tradicional, APK 0.6.2 (code 15) e web. · Objetivo: pronto para a demo do mês 6 e para o lançamento? · Data: 29/11/2026 · Comparação: `docs/analise-v0.6.1.md`

## Resumo executivo

O jogo agora tem seis idiomas: português, inglês, chinês simplificado e tradicional, japonês e coreano, cobrindo os 693 textos do prólogo ao fim do Cap. 3. Ele abre no idioma do aparelho e o jogador troca em Configurações. As imagens com texto pintado (coroa e frasco) usam a versão em inglês fora do português. O teste automático joga o capítulo inteiro em cada idioma, e o teste de regras falha se faltar tradução de item, dica, vista ou capítulo. Os três pontos que mais pesam: (1) o APK passou dos 35 MiB por 0,53 MiB; (2) as traduções são minhas e precisam de revisão por falantes nativos antes do lançamento; (3) o acróstico "SOB A MESA" só funciona em português, por isso as outras línguas trazem a tradução junto ("sob a mesa", em português: "debaixo da mesa"). Essa solução precisa da sua aprovação.

## Notas (0–10)

| Dimensão | Nota | 0.6.1 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 9 | 8,5 | Texto em português como chave, extrator com conferência de `%s`/`%d`, fonte recortada por script |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 9 | 9 | Seis idiomas |
| Usabilidade | 8,5 | 8,5 | Idioma do aparelho na primeira abertura; textos de etiqueta encolhem para caber |
| Acessibilidade | 7 | 7 | Sem mudança |
| Justiça dos puzzles | 8 | 8,5 | Fora do português, o acróstico depende da tradução escrita junto (ver #3) |

## Comparação com a 0.6.1

| Item | Situação |
| --- | --- |
| Inglês e versões EN das imagens com texto | **Resolvido**: 6 idiomas; coroa (com e sem medalha) e frasco em inglês |
| Margem do APK | **Piorou**: 34,55 → 35,53 MiB (fontes CJK em WOFF2, 0,63 MB; 3 imagens EN; traduções). Com as fontes em TTF dava 36,8 |
| Bolso secreto aceita chute | Pendente (sev. 1) |
| Desbloqueio pago, aprovação do enredo da 0.6, prompts 80–83 | Pendentes |
| **Novo:** acróstico SOB A MESA fora do português | Tradução escrita junto, aguardando aprovação |
| **Novo:** quebra de linha em chinês e japonês corta palavras latinas (ex.: "Augus-to") | Sev. 1 |

## Puzzle game, por idioma

| Verificação | Resultado | Evidência |
| --- | --- | --- |
| Pistas visíveis | Sim nos 6 idiomas. Os nomes próprios ficam no alfabeto latino, como na arte (relógios, fita, manto) | Capturas 11, 12, 35, 36 em cada idioma |
| Coroa → fechadura de flores | A plaquinha diz "Forever missed", como a fita em inglês. Nos idiomas asiáticos, a frase vem com a tradução entre parênteses | `locale/*.po` |
| Cadeado L-E-T-E | Funciona em todos: a receita usa o nome popular traduzido e o herbário mostra o latim | Captura 21 em japonês |
| Carretéis | Botões, etiquetas do dechado e encaixes traduzidos; a etiqueta encolhe a letra se a tradução não couber | `zoom_panel.gd` `_draw_on_art`, `spool_panel.gd` |
| Acróstico do manto | Letras amarelas iguais (nomes em português). Nota e dicas explicam "sob a mesa = debaixo da mesa" | `content.gd` `c3_manto`, nota em `logic_cap3.gd` `_manto` |
| Dicas | 100% traduzidas (teste `test_languages`) | `tests/run_tests.gd` |
| Save | Sem mudança. Notas montadas com números ficam no idioma em que foram escritas (inferido: baixo impacto) | `game_state.gd` `add_note` |
| Regras fixas | Sem mudança de cores ou molduras | Capturas |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | APK com 35,53 MiB, acima da meta de 35 | `export_presets.cfg` | 3 | Baixo (decisão) | Decidir a meta (proposta: ≤ 80 MB como App Bundle) |
| 2 | Traduções feitas por IA, sem revisão humana | `locale/*.po` | 3 (lançamento) | Médio (custo) | Revisão por falante nativo de cada idioma; os `.po` abrem em qualquer ferramenta de tradução (Poedit, Crowdin) |
| 3 | Acróstico SOB A MESA só se lê em português | `logic_cap3.gd` `MANTLE_MESSAGE` | 2 | Baixo | Aprovar a tradução escrita junto. Outra opção: Lúcia traduz em voz alta ao ler o manto |
| 4 | Caps. 2 e 3 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 5 | Chinês e japonês podem quebrar nomes latinos no meio da palavra | `theme_factory.gd` `wrap_mode()` | 1 | Médio | Incluir os dados de quebra de linha do ICU (+1 a 2 MB) só se a revisão nativa reclamar |
| 6 | Notas com número ("Nome 3 de 31") não mudam se o jogador trocar de idioma no meio do jogo | `names.gd`, `logic_cap2.gd`, `logic_cap3.gd` | 1 | Médio | Guardar o molde e os valores na nota em vez do texto pronto |

## Desempenho

| Medida | 0.6.1 | 0.6.2 |
| --- | --- | --- |
| APK (arm64) | 34,55 MiB | 35,53 MiB |
| Web (`index.pck`) | 10,4 MB | 11,9 MB |
| Fontes CJK (4 idiomas, WOFF2) | — | 0,63 MB |

Tempo até a primeira cena e FPS: sem mudança esperada (as fontes de apoio só carregam no idioma que as usa). Não medido em aparelho real.

## Ganhos rápidos
1. Decidir a meta de tamanho (#1).
2. Aprovar a tradução escrita junto do acróstico (#3).
3. Contratar a revisão nativa do japonês e do chinês primeiro: são os maiores mercados do gênero (#2).
