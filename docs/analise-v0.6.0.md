# Análise: BENTEVI — versão 0.6.0

Fonte analisada: código, capturas do teste automático (prólogo → fim do Cap. 3), APK 0.6.0 (code 13) e web no navegador · Objetivo: pronto para a demo do mês 6 e para o lançamento? · Data: 29/11/2026 · Comparação: `docs/analise-v0.5.3.md` (+ adendo 0.5.4) · Sem prints novos do Jean nesta versão.

## Resumo executivo

O Capítulo 3 — O Quarto de Costura está jogável de ponta a ponta, com arte provisória: 8 etapas em dois ramos paralelos, 4 nomes novos (16 de 31), dicas e caderno completos. A demo (prólogo + Cap. 1) não mudou e continua pronta em regras e arte. Os três pontos que mais pesam agora: (1) **decidir a meta de tamanho antes da arte do Cap. 3**, porque o APK está a 1 MiB do limite de 35; (2) aprovar os detalhes de enredo novos; (3) o desbloqueio pago, que segue ausente (Caps. 2 e 3 grátis no celular).

## Notas (0–10)

| Dimensão | Nota | 0.5.3 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8,5 | Capítulo novo seguiu o padrão (regras em `logic_cap3.gd`, um painel por arquivo); 286 testes de regra + teste de interface até o fim do Cap. 3 |
| Navegação | 8 | 8 | Fim do Cap. 2 agora segue para o 3; lista de capítulos rola com 7 itens |
| Completude funcional | 8 | 9 | Cap. 3 inteiro, mas sem arte (18 imagens pendentes) |
| Usabilidade | 8,5 | 8,5 | Painel novo segue o padrão; pontos de nome do Cap. 3 com 112 px |
| Acessibilidade | 7 | 6,5 | Puzzle de cor resolvido por nomes, não por cor; letras amarelas do manto em negrito e com contorno |
| Justiça dos puzzles | 8,5 | 9 | Cap. 3 dedutível, mas o bolso secreto aceita tentativa e erro (6 opções, sem custo) |

## Comparação com a 0.5.3

| Item | Situação |
| --- | --- |
| Zoom do relógio da plataforma (prompt 56) | **Resolvido** na 0.5.4 |
| Quatro ícones antigos com manchas (58–61) | **Resolvido** na 0.5.5 (ícones refeitos sobre verde) |
| Margem do APK curta | **Piorou na prática:** 33,98 MiB hoje, e a arte do Cap. 3 ainda não entrou |
| Capítulo 2 grátis no celular | Pendente — agora o Cap. 3 também |
| Inglês | Pendente; o Cap. 3 acrescenta ~70 textos novos sem versão em inglês |
| **Novo:** Capítulo 3 com arte provisória | Prompts 62–79 entregues |
| **Novo:** detalhes de enredo a aprovar | Ver `docs/cap3-quarto-de-costura.md` |

## Estrutura

- Godot 4.5, GDScript, renderizador Compatibility. Regras sem interface (`scripts/game/`), painéis (`scripts/ui/panels/`), conteúdo e áreas de toque separados.
- Arquivos novos: `logic_cap3.gd` (322 linhas), `spool_panel.gd` (91). Alterados: `logic.gd` (despacho), `content.gd` (3 vistas, 5 itens, 4 nomes, 24 dicas), `hotspots.gd`, `zoom_panel.gd` (manto), `modals.gd`, `menus.gd`, `logic_cap2.gd` (`apply_completed`).
- Mapa do Cap. 3: `Mesa da máquina ⇄ Manequim ⇄ Manto dos nomes` (anel), cada um em 1924 e 1899; painéis: escolha (costuras), carretéis, zooms (tampa, molde, dechado, manto, menina), item.

## Puzzle game

| Verificação | Resultado | Evidência |
| --- | --- | --- |
| Toda pista visível na cena ou no caderno | **Sim.** Molde, dechado, tampa e manto vão para o caderno ao serem vistos | `logic_cap3.gd` (`_molde`, `_dechado`, `_caixa`, `_manto`) |
| Solução dedutível | **Sim**, com uma ressalva: o bolso secreto tem 6 opções sem custo; dá para acertar no chute | `logic_cap3.gd`, `choose()` |
| Dicas cobrem todas as etapas | **Sim**, 8 etapas × 3 níveis; teste confere | `content.gd` (`c3_*`), `tests/run_tests.gd` |
| Áreas de toque batem com a arte | **Não verificável:** arte provisória. Os prompts pedem as mesmas posições; remedir quando a arte chegar | `hotspots.gd` |
| Save no meio do capítulo, ao fechar e ao trocar de app | **Sim** (observado no código): cada mudança grava em disco na hora; começar o Cap. 3 pelo menu reconstrói os capítulos anteriores | `game_state.gd` `commit()`; teste "começar pelo menu conta os capítulos anteriores" |
| Consistência com as regras fixas | **Sim.** Amarelo só na linha de Celeste e no pássaro do dechado; seleção em creme; voltar do Android fecha o painel novo; botões ≥ 112 px | `spool_panel.gd`, `main.gd` `on_back` |
| Consistência com o plano | **Sim:** bordado-cifra, carretéis por cor, manequim com bolsos, menina sob a mesa, mandada ao Rio, "a menina é Lúcia". 16 de 31 nomes | `docs/cap3-quarto-de-costura.md` |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | A arte do Cap. 3 deve passar o APK de 35 MiB (hoje 33,98; 18 imagens ≈ +4 a 5 MiB, inferido pela média das cenas atuais) | `export_presets.cfg`, `assets/art/` | 3 | Baixo (decisão) | Decidir antes de importar a arte: subir a meta (jogo completo ≤ 80 MB como App Bundle; web só com a demo) ou cenas a 1600 px |
| 2 | Caps. 2 e 3 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 ao terminar o Cap. 1 |
| 3 | Detalhes de enredo novos sem aprovação (passagem de 15/08, vestidinho no baú, a máquina que abafa o choro) | `logic_cap3.gd`, `content.gd`, `menus.gd` | 2 | Baixo | Aprovar ou ajustar; os textos estão concentrados nesses três arquivos |
| 4 | Bolso secreto aceita chute (6 opções) | `logic_cap3.gd` `choose()` | 1 | Baixo | Opcional: cada costura errada descosturada fica aberta na arte (o jogador vê que errou e não repete), ou reduzir para 4 opções |
| 5 | O manto mostra os 31 primeiros nomes de uma vez, o que tira parte da surpresa da coleção | `_manto()` | 1 | — | Observação de design: a coleção continua exigindo achar cada ponto (nome completo, idade e ofício). Manter, salvo opinião contrária |
| 6 | Pontos de nome dos capítulos anteriores abaixo de 112 px de altura (ex.: `nome_cavalete` 60 px) | `hotspots.gd` | 1 | Baixo | Os do Cap. 3 já foram feitos com 112 px; ajustar os antigos quando remedir a arte |
| 7 | Sem inglês | `content.gd` | 2 (lançamento) | Alto | Tabela de tradução antes da demo da Steam |

## Plano de ação

1. **Ganhos rápidos:** decidir a meta de tamanho (1); aprovar o enredo novo (3); gerar os prompts 62–79.
2. **Próximo ciclo:** importar a arte do Cap. 3, remedir áreas de toque; desbloqueio pago (2); começar a tabela de inglês (7).
3. **Oportunidades:** a cena da menina debaixo da mesa é o momento mais forte até aqui — bom candidato a captura de tela da loja e a teaser da lista de desejos.

## Tamanho e desempenho

| Medida | 0.5.3 | 0.6.0 | Limite |
| --- | --- | --- | --- |
| APK | 34,1 MiB | 33,98 MiB | ≤ 35 ✔ (margem de 1 MiB, sem a arte do Cap. 3) |
| Web, conteúdo (`index.pck`) | 9,5 MB | 9,8 MB (4 capítulos, o 3 sem arte) | ≤ 8 MB por capítulo ✔ |
| Web no navegador | — | Abre sem erros no console (Chromium, teste automático) | — |

## Limitações

- Sem aparelho real: FPS e tempo até a primeira cena não medidos.
- Arte do Cap. 3 provisória: áreas de toque e legibilidade sobre a arte final não verificadas.
- **0.6.0 não está no GitHub:** esta sessão não recebeu permissão de escrita no repositório; a web publicada continua na 0.5.5.
