# Análise: BENTEVI — versão 0.5.3

Fonte analisada: código, 6 imagens novas, capturas do teste automático (prólogo → fim do Cap. 2), APK 0.5.3 (code 10) · Objetivo: pronto para a demo do mês 6? · Data: 29/11/2026 · Comparação: `docs/analise-v0.5.2.md`

## Resumo executivo

Entraram as últimas variantes de cena (carruagem, balança equilibrada, gavetinha do pêndulo, 1899 sem a chave de corda), o mostrador novo do relógio de pêndulo e a parede dos relógios redesenhada. As medalhas agora encaixam nas aberturas do caixão e os ícones perderam o halo branco. Principais pendências: zoom do relógio da plataforma (prompt 56), quatro ícones antigos com manchas (58–61), Capítulo 2 grátis no celular e inglês.

## Notas (0–10)

| Dimensão | Nota | 0.5.2 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8,5 | Nova ferramenta `tools/limpar_icones.py` |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 9 | 8,5 | Todas as cenas que mudam no jogo têm imagem própria |
| Usabilidade | 8,5 | 8 | Relógio de pêndulo e parede iguais à cena; medalhas legíveis no caixão |
| Acessibilidade | 6,5 | 6,5 | Sem mudança |
| Justiça dos puzzles | 9 | 9 | Sem mudança |

## Comparação com a 0.5.2

| Item | Situação |
| --- | --- |
| Variantes 36, 39, 40, 44 | **Resolvido** |
| Zoom do relógio de pêndulo com outro modelo | **Resolvido** (prompt 55) |
| Parede dos relógios borrada no zoom | **Resolvido** em 1924 (prompt 57); 1899 continua usando o recorte da cena |
| Zoom do relógio da plataforma com outro modelo | Pendente (prompt 56) |
| Capítulo 2 grátis no celular / inglês | Pendentes |

## Ajustes feitos nas imagens recebidas

| Imagem | Problema | Ajuste |
| --- | --- | --- |
| Gavetinha do pêndulo aberta (39) | A gaveta de cima da cômoda aparecia fechada, mas a essa altura já foi aberta | Gaveta de cima copiada da variante 37 |
| Carruagem (36) | Relógio da plataforma em 3h00 | Mostrador trocado pelo da cena original (3h17) |
| Variantes 39 e 40 | Ponteiros pintados | Apagados; o jogo desenha a hora |
| Todas | Escala e margem diferentes da cena base | Alinhadas à cena base |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Medalhas maiores que as aberturas e deslocadas para baixo | `zoom_panel.gd` (caixão) | 2 | Baixo | **Corrigido:** só o disco da medalha, do diâmetro da abertura, centrado em coordenadas da arte |
| 2 | Ícones com halo branco, com cara de adesivo | `assets/art/items/*.png` | 2 | Baixo | **Corrigido:** `tools/limpar_icones.py` (segmentação + remoção da franja) |
| 3 | Quatro ícones antigos com manchas pretas (bilhete, carta, recado, atestado) | `assets/art/items/` | 1 | Baixo (arte) | Prompts 58–61 |
| 4 | Mostrador do pêndulo cortado dos lados no painel | `clock_set_panel.gd` | 2 | Baixo | **Corrigido:** área do mostrador fixa em 520×520 |
| 5 | Zoom do relógio da plataforma com outro modelo | `relogio_zoom.jpg` | 2 | Baixo (arte) | Prompt 56 |
| 6 | Capítulo 2 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 7 | Sem inglês | `content.gd` e imagens com texto | 2 (lançamento) | Alto | Tabela de tradução + 52-EN e 54-EN |

## Tamanho

| Medida | 0.5.2 | 0.5.3 | Limite |
| --- | --- | --- | --- |
| APK | 33,3 MiB | 34,1 MiB | ≤ 35 ✔ (margem de 0,9 MiB) |
| Web, conteúdo | 8,7 MB | 9,5 MB (3 capítulos) | ≤ 8 MB por capítulo ✔ |

A margem do APK voltou a ficar curta. Antes do Capítulo 3, decidir entre Android App Bundle com entrega por capítulo ou reduzir as cenas para 1600 px de largura.

## Limitações

- Sem aparelho real: FPS e tempo de abertura não medidos.
- 0.5.0 a 0.5.3 ainda não estão no GitHub (sem permissão de escrita nesta sessão).

## Adendo 0.5.4 (code 11, 29/11/2026)

- **Ícones (sev. 2, resolvido):** a limpeza da 0.5.3 deixou dois defeitos: buracos que deviam ser vazios ficaram brancos (argola e etiqueta da chave da escrivaninha) e os ícones da 0.3 tinham "manchas" que eram, na verdade, furos de transparência mostrando o fundo escuro (medalhas, bilhete, carta, pepita). O recorte foi refeito a partir das imagens originais, guardadas em `assets_src/items/`: o modelo de segmentação separa os buracos reais; papel claro volta a ser sólido pelo contorno a tinta; a sombra é cortada. Nos ícones da 0.3 sem original, os furos internos foram fechados e só a argola das medalhas ficou vazada. Conferido sobre fundo vermelho, que denuncia qualquer furo ou halo.
- **Relógio da plataforma (sev. 2, resolvido):** zoom novo, mesmo modelo da cena.
- **Tamanho:** APK e web medidos após a troca (ver resumo da entrega).
