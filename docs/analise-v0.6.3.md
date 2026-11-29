# Análise: BENTEVI — versão 0.6.3

Fonte analisada: código e APK 0.6.3 (code 16). · Data: 29/11/2026 · Comparação: `docs/analise-v0.6.2.md`

## Resumo executivo

Versão de ajuste, sem mudança de jogo. A meta do APK subiu de 35 MiB para 80 MB, por decisão do Jean. Com 35,53 MiB, sobram cerca de 41 MiB para os Caps. 4 e 5, o epílogo e a trilha. Os créditos não prometem mais arte desenhada à mão, porque não há orçamento para isso agora. Eles passam a dizer "Arte gerada com inteligência artificial (Nano Banana)" nos 6 idiomas. A arte à mão ficou no backlog, para reavaliar a cada versão.

## Comparação com a 0.6.2

| Item | Situação |
| --- | --- |
| APK acima da meta (35,53 de 35 MiB) | **Resolvido**: meta de 80 MB |
| Créditos prometiam arte final à mão | **Resolvido**: texto novo nos 6 idiomas; arte à mão no backlog |
| Revisão nativa das traduções, acróstico SOB A MESA, desbloqueio pago | Pendentes |
| **Novo:** com folga de tamanho, as cenas podem voltar a WebP 78% | Opcional (+2,5 MiB, mais nitidez) |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Traduções sem revisão humana | `locale/*.po` | 3 (lançamento) | Médio (custo) | Revisão nativa, começando por japonês e chinês |
| 2 | Caps. 2 e 3 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 3 | Acróstico SOB A MESA fora do português | `logic_cap3.gd` | 2 | Baixo | Aprovar a tradução escrita junto |
| 4 | A Steam exige declarar o conteúdo gerado por IA | Página da loja | 2 (lançamento) | Baixo | Declarar a arte gerada por IA ao cadastrar o jogo |

## Desempenho

| Medida | 0.6.2 | 0.6.3 | Meta |
| --- | --- | --- | --- |
| APK (arm64) | 35,53 MiB | 35,53 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 11,9 MB | 11,9 MB (4 capítulos) | ≤ 8 MB por capítulo ✔ |
