# Análise: BENTEVI — versão 0.5.1 (arte do Capítulo 2 e das variantes)

Fonte analisada: código (`scripts/`), 30 imagens novas do Nano Banana, 31 capturas do teste automático, APK 0.5.1 (code 8) e build web · Objetivo: pronto para a demo do mês 6 e para o lançamento? · Data: 28/11/2026 · Comparação: `docs/analise-v0.5.0.md`

## Resumo executivo

A 0.5.1 coloca a arte em todo o Capítulo 2 (6 cenas, 4 zooms, fim de capítulo, 5 ícones), nas variantes do Capítulo 1 e do prólogo e nos ícones novos. As áreas de toque da Botica foram remedidas sobre a arte. As regras continuam passando (215 verificações) e o passeio completo vai até o fim do Capítulo 2. Os três pontos mais importantes agora: **(1)** o APK chegou a 34,0 MiB, perto do limite de 35; **(2)** o Capítulo 2 continua grátis no celular; **(3)** faltam o ícone do telegrama e as 17 variantes dos prompts 32–48.

## Notas (0–10)

| Dimensão | Nota | 0.5.0 | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8,5 | Variantes de arte com várias condições; padrão de importação com perda no projeto |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 8 | 7,5 | Capítulo 2 com arte; sem caixas provisórias |
| Usabilidade | 8 | 7,5 | Escaninhos tocáveis direto na imagem; textos de rótulo e livro escritos sobre o papel pintado |
| Acessibilidade | 6,5 | 6,5 | Sem mudança |
| Justiça dos puzzles | 8,5 | 8 | A sombra no escaninho XIV agora aponta o lugar certo; números romanos visíveis na imagem |

## Comparação com a 0.5.0

| # da 0.5.0 | Situação |
| --- | --- |
| 1 — porta do espelho de 1899 fechada na arte | **Resolvido:** arte nova com a porta aberta e a chave; variante sem a chave |
| 2 — cenas que não mudavam | **Resolvido em parte:** mala aberta, gaveta aberta, recado retirado, porta aberta, velas acesas e caixão aberto já trocam a imagem. Faltam as variantes dos prompts 32–48 |
| 3 — Capítulo 2 grátis no celular | Pendente |
| 4 — Capítulo 2 com arte provisória | **Resolvido** |
| 5 — escaninhos sem arte | **Resolvido:** zoom com números gravados nas plaquinhas e toque direto em cada nicho |
| 6 — tentativa e erro (escaninho, balança) | Sem mudança (aceitável) |
| 7 — sem inglês | Pendente |
| 8 — item cobria a balança | Resolvido na 0.5.0 |

## Ajustes feitos nas imagens recebidas

Observado em cada arquivo, antes de entrar no jogo:

| Imagem | Problema | Ajuste |
| --- | --- | --- |
| Mala aberta e gaveta aberta (bilheteria 1924) | Margem de papel e moldura fina, como as cenas antigas antes da 0.3.1 | Alinhadas ponto a ponto com a cena atual e cortadas no mesmo enquadramento (sem margem) |
| Variantes do espelho, salão e bilheteria (8) | Geradas em 1376×768, em escala diferente da cena base | Alinhadas automaticamente com a base (erro médio < 1 px) e salvas em 1920×1080, para as áreas de toque continuarem no lugar |
| Cenas e zooms do Capítulo 2 | 1376×768, proporção um pouco mais larga que 16:9 | Corte de 5 px nas laterais e ampliação para 1920×1080 |
| `laboratorio_1924` | A mão de pilão aparecia no almofariz, mas ela só é achada depois, na escrivaninha | Pilão apagado da imagem (a de 1899 continua com ele) |
| `escaninhos_zoom` | A sombra do objeto ficou no XIII; o apito está no XIV. Plaquinhas sem número | Nichos XIII e XIV trocados; numerais XI–XVIII gravados nas plaquinhas |
| Ícones (10) | Fundo de papel e sombra | Fundo e sombra removidos; etiqueta da chave da escrivaninha preenchida à mão |

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | **APK em 34,0 MiB, perto do limite de 35.** As imagens novas entraram sem compressão (62 MiB no primeiro build) | `assets/art/*.jpg.import`, `project.godot` | 3 | Baixo | **Corrigido em parte:** WebP 85% em todas as cenas, zooms limitados a 1280 px e padrão do projeto ajustado. O Cap. 3 não cabe: antes dele, decidir entre Android App Bundle com entrega por capítulo ou qualidade 75% |
| 2 | **Fins de capítulo empurravam os botões para fora da tela** quando ganharam ilustração | `story_panel.gd` | 4 | Baixo | **Corrigido:** a ilustração encolhe até o painel caber |
| 3 | Capítulo 2 grátis no celular | `menus.gd` | 3 (lançamento) | Médio | Desbloqueio de US$ 3,99 antes da Botica; demo da Steam com o Cap. 2 travado |
| 4 | Ícone do atestado em branco com texto falso legível ("Ulgerkage...") | `items/atestado_branco.png` | 1 | Baixo | Gerar de novo pedindo "no readable words" ou aceitar (só aparece em tamanho pequeno) |
| 5 | Relógios do fim do Capítulo 1 marcam 3h00, não 3h17 | `fim_velorio.jpg` | 1 | Baixo | Aceitável; corrigir na arte final desenhada à mão |
| 6 | Falta o ícone do telegrama (prompt 5) | `items/telegrama.png` | 1 | Baixo | Gerar; hoje aparece o ícone genérico de documento |
| 7 | Textos de 1899 citavam Augusto presente, mas as cenas não têm pessoas | `logic_cap2.gd` | 1 | Baixo | **Corrigido:** "A tinta ainda está fresca", "um conta-gotas ainda pinga", "um vestido claro passa" |
| 8 | Sem inglês | `content.gd`, `logic_*.gd` | 2 (lançamento) | Alto | Tabela de tradução antes do Cap. 3 |

## Áreas de toque do Capítulo 2 (remedidas)

Medidas sobre a arte de 1924; as cenas de 1899 coincidem (alinhamento automático: deslocamento < 0,3 px). Todos os alvos têm mais de 48 dp. Os nomes escondidos ficam em lugares coerentes com o texto: riscado no tampo do balcão, etiqueta de uma gavetinha e as contas a lápis na parede do laboratório, que já estão pintadas na arte.

## Desempenho e tamanho

| Medida | 0.5.0 | 0.5.1 | Limite |
| --- | --- | --- | --- |
| APK (arm64) | 31,4 MiB | 34,0 MiB | ≤ 35 ✔ (margem de 1 MiB) |
| Web, conteúdo (`index.pck`) | 7,2 MB | 9,9 MB (3 capítulos ≈ 3,3 MB cada) | ≤ 8 MB por capítulo ✔ |
| Texturas das cenas | — | 7,7 MB | — |

## Plano de ação

1. **Ganhos rápidos:** gerar o ícone do telegrama (prompt 5) e as variantes 32–48; decidir sobre o ícone do atestado.
2. **Próximo ciclo:** estratégia de tamanho para o Cap. 3 (App Bundle por capítulo ou qualidade 75%); tabela de tradução; caderno por capítulo.
3. **Antes da loja:** desbloqueio pago e build da demo; teste com 5 jogadores.

## Limitações da análise

- Sem aparelho real: FPS e tempo de abertura não medidos.
- A versão 0.5.1 ainda não foi enviada ao GitHub (sem permissão de escrita nesta sessão).
