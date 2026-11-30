# Análise: BENTEVI — versão 0.6.5

Fonte analisada: código e APK 0.6.5 (code 18), capturas do teste de interface (35a e 35c, cenas do bastidor) e as imagens 89–93 do Jean. · Data: 29/11/2026 · Comparação: `docs/analise-v0.6.4.md`

## Resumo executivo

As três cenas do bastidor vieram do Nano Banana (prompts 89–93) e substituíram as montagens em código da 0.6.4. Agora o dechado tem 7 motivos numa coluna nas três cenas, igual ao zoom. A mala de 1899 tem uma tampa só. O manto de 1924 vem liso, e o jogo escreve os 31 nomes por cima com o mesmo desenho do zoom (`scripts/ui/mantle_names.gd`). Assim, cena e zoom não podem mais divergir, nem nos outros idiomas. Nada mudou no enredo nem nas soluções.

## Comparação com a 0.6.4

| Item | Situação |
| --- | --- |
| Montagens em código das cenas do bastidor (dechado, nomes, baú aberto) | **Resolvido**: arte do Nano Banana; `tools/corrigir_bastidor_v064.py` removido |
| #4 Nomes do manto na cena com cara de impressos | **Igual**: continuam desenhados pelo jogo, agora pelo mesmo código do zoom. Foi escolha: cena e zoom sempre iguais |
| #5 Corte reto na tampa do baú aberto | **Resolvido**: a imagem 91 tem o baú aberto inteiro |
| **Novo (aviso do Jean):** mala de 1899 com duas tampas | **Resolvido**: imagem 93 |
| Traduções sem revisão nativa, acróstico, desbloqueio pago, declaração de IA na Steam | Pendentes |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | Cena e zoom mostram os mesmos 7 motivos e os mesmos nomes e letras amarelas (observado em 35a, 35c e 36). |
| Áreas de toque × arte | As cenas foram alinhadas à base com uma diferença menor que 1%. Dechado, manto, baú e cadeira continuam dentro das áreas de toque (`hotspots.gd`, "bastidor"). **Observado.** |
| Dicas e save | Sem mudança. Os 463 testes passam, e o teste de interface vai até o fim do Cap. 3. |
| Regras fixas | O amarelo fica só no pássaro do dechado e no "L" (1899) e nas letras do recado (1924). As cenas vão até a borda. |

## Desempenho

| Medida | 0.6.4 | 0.6.5 | Meta |
| --- | --- | --- | --- |
| APK (arm64) | 35,92 MiB | 35,86 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 12,2 MB | 12,2 MB (prólogo + 3 capítulos) | ≤ 8 MB por capítulo ✔ |

## Plano de ação

1. **Ganhos rápidos:** aprovar o acróstico traduzido; opcional 83 (molde da cena igual ao zoom).
2. **Próximo ciclo:** desbloqueio pago; Capítulo 4.
3. **Antes do lançamento:** revisão nativa das traduções; declarar a arte gerada por IA na Steam.

## Limitações

O FPS no celular não foi medido. As capturas vêm do Godot com tela virtual.
