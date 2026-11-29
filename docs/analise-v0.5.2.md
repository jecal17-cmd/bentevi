# Análise: BENTEVI — versão 0.5.2 (correções de arte e relógios)

Fonte analisada: código (`scripts/`), 19 imagens novas do Nano Banana, 38 capturas do teste automático (prólogo → fim do Cap. 2), APK 0.5.2 (code 9) · Objetivo: pronto para a demo do mês 6? · Data: 29/11/2026 · Comparação: `docs/analise-v0.5.1.md`

## Resumo executivo

A 0.5.2 corrige o que incomodava na 0.5.1: o texto da coroa e do rótulo do frasco agora vem pintado na imagem; a medalha some da coroa; as medalhas no caixão aparecem como as do inventário; os ícones do telegrama e do atestado e o fim do Cap. 1 foram trocados; entraram 15 variantes de cena. A parede dos relógios ganhou consistência: o zoom virou recorte da própria cena e a hora de cada época é desenhada nos dois. Os três pontos principais agora: **(1)** os zooms do relógio de pêndulo e do relógio da plataforma continuam com outro modelo de relógio (prompts 55 e 56); **(2)** Capítulo 2 grátis no celular; **(3)** sem inglês.

## A parede dos relógios: o que estava errado e a minha opinião

**Observado:** a cena e o zoom eram duas ilustrações independentes. Na cena, os cinco relógios estão espalhados pela parede (um de pêndulo no alto à esquerda, quatro redondos, um com moldura ornamentada); no zoom, eram cinco relógios lado a lado, de outros modelos, com algarismos romanos. Pior: a cena de 1899 mostrava todos em 3h00, enquanto o zoom de 1899 mostrava cada um numa hora — e as horas de 1899 são pista do jogo.

**Opinião:** o zoom tem de ser a mesma parede vista de perto; senão o jogador não sabe qual relógio é de quem, e a sensação de "lugar real" que a Rusty Lake passa se perde. Por isso:
- apaguei os ponteiros pintados nas cenas de 1924 e 1899 (`tools/apagar_ponteiros.py`) e o jogo desenha a hora certa de cada época, na cena e no zoom;
- o zoom é um recorte da própria cena, com uma plaquinha de latão sob cada relógio (Joaquim, Ester, Augusto, Celeste, "L."); a cena mostra as mesmas plaquinhas, sem nome legível;
- o relógio de pêndulo da cena também passou a mostrar a hora: 3h17 em 1924, 2h40 depois de acertado, 9h40 em 1899.

O custo é nitidez: o recorte é ampliado e fica um pouco mais macio. O prompt 57 (opcional) resolve isso sem mudar posições. O mesmo problema existe no **relógio de pêndulo** (zoom com romanos e mostrador oval; cena com arábicos e lua) e no **relógio da plataforma** (zoom de parede, romanos e vidro rachado; cena pendurada no poste, arábicos): prompts 55 e 56, com recortes da cena como referência.

## Notas (0–10)

| Dimensão | Nota | 0.5.1 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8,5 | Ferramentas de arte versionadas (`alinhar_variante`, `recortar_icone`, `apagar_ponteiros`, `ajustar_importacao`) |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 8,5 | 8 | 15 variantes novas: cenas mudam quando algo é pego ou aberto |
| Usabilidade | 8 | 8 | Textos legíveis dentro da arte; medalhas reconhecíveis no caixão |
| Acessibilidade | 6,5 | 6,5 | Sem mudança |
| Justiça dos puzzles | 9 | 8,5 | Horas de 1899 iguais na cena e no zoom; relógio de cada nome identificável |

## Comparação com a 0.5.1

| Item | Situação |
| --- | --- |
| Texto da coroa fora da fita | **Resolvido:** texto pintado na arte; o código não escreve mais por cima |
| Medalha continua na coroa | **Resolvido:** `coroa_zoom_sem_medalha` depois de pegar |
| Rótulo do frasco cortado | **Resolvido:** rótulo pintado na arte |
| Ícones do telegrama e do atestado | **Resolvido** |
| Fim do Cap. 1 em 3h00 | **Resolvido** (prompt 51) |
| Medalhas do caixão como círculos cinza | **Resolvido:** ícones do inventário nos encaixes |
| Variantes 32–48 | **Quase todas:** faltam 36, 39, 40 e 44 |
| APK perto do limite | **Melhorou:** 33,3 MiB (era 34,0) com WebP 78% |
| Capítulo 2 grátis no celular | Pendente |
| Inglês | Pendente; textos pintados (coroa, frasco) vão precisar de versão EN da imagem |

## Ajustes feitos nas imagens recebidas

| Imagem | Problema | Ajuste |
| --- | --- | --- |
| 15 variantes | Tamanho e escala diferentes da cena base; bilheteria e relógios com margem de papel | Alinhadas à base (erro médio < 2 px) e cortadas no enquadramento da cena |
| Laboratório 1924 (papel retirado e escrivaninha aberta) | A mão de pilão voltou a aparecer no almofariz | Almofariz substituído pelo da cena base, sem o pilão |
| Cômoda com a gaveta do meio aberta | A gaveta de cima aparecia fechada, mas no jogo ela já foi aberta antes | Gaveta de cima aberta copiada da outra variante |
| Relógios (cena 1924, 1899 e variantes) | Ponteiros pintados em 3h00 | Ponteiros apagados; o jogo desenha a hora certa |
| Bilheteria com a mala (1 imagem) | Feita a partir da cena de 1924; em 1899 a mala não existe | Descartada (as outras quatro de 1899 estão certas) |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Zoom do relógio de pêndulo com outro modelo (romanos, oval) | `pendulo_zoom.jpg`, `clock_set_panel.gd` | 2 | Baixo (arte) | Prompt 55 |
| 2 | Zoom do relógio da plataforma com outro modelo (de parede, romanos) | `relogio_zoom.jpg`, prólogo | 2 | Baixo (arte) | Prompt 56 |
| 3 | Zoom da parede um pouco borrado (recorte ampliado ~2×) | `logic_cap1.gd` `_parede` | 1 | Baixo (arte) | Prompt 57, opcional |
| 4 | O padrão de compressão do `project.godot` não era aplicado às imagens novas | `.import` | 2 | Baixo | **Corrigido:** `tools/ajustar_importacao.py` força WebP 78% e zooms até 1280 px |
| 5 | Capítulo 2 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 |
| 6 | Sem inglês | `content.gd` e imagens com texto | 2 (lançamento) | Alto | Tabela de tradução + versões EN da coroa e do frasco |

## Desempenho e tamanho

| Medida | 0.5.1 | 0.5.2 | Limite |
| --- | --- | --- | --- |
| APK (arm64) | 34,0 MiB | 33,3 MiB | ≤ 35 ✔ |
| Web, conteúdo | 9,9 MB | 8,7 MB (3 capítulos) | ≤ 8 MB por capítulo ✔ |

## Plano de ação

1. **Já:** prompts 55 e 56 (e o 57 se quiser a parede mais nítida); variantes 36, 39, 40 e 44.
2. **Próximo ciclo:** imagens dos cadeados e da balança; tabela de tradução.
3. **Antes da loja:** desbloqueio pago; demo da Steam com o Cap. 2 travado; teste com 5 jogadores.

## Limitações da análise

- Sem aparelho real: FPS e tempo de abertura não medidos.
- 0.5.0 a 0.5.2 ainda não estão no GitHub (sem permissão de escrita nesta sessão).
