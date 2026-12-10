# Capítulo 5 — A Mina da Aurora (desenho, 0.8.0)

Aprovado pelo Jean em 10/12/2026 (doc "BENTEVI — Capítulo 5: A Mina da Aurora (roteiro e puzzles)"). Regras em `scripts/game/logic_cap5.gd`; textos em `content.gd`; áreas de toque em `hotspots.gd`.

**Lúcia entra na mina, acende uma lamparina de carbureto, descobre que a chapa 14 (do pai) entrou fora da escala, audita o livro do paiol, acerta o relógio pela hora do último fogo, prova a fraude do seguro e, na galeria de 1899, lembra do que viu.** 13 etapas, 7 puzzles de dedução, 3 ramos. Duração-alvo: 50 a 60 min. 3 vistas, 3 chapas.

## Vistas (anel: boca da mina → escritório → galeria)

| Vista | 1924 | 1899 |
| --- | --- | --- |
| Boca da mina (`bocamina`, início) | Grade com tábuas em X, corrente e cadeado; lacre com linha amarela; vagonete tombado (pé de cabra); guarita com o quadro de chapas (9 penduradas) e o relógio de ponto; bica d'água | Grade aberta, cavalo amarrado; regulamento das lamparinas pregado na guarita; quadro com 10 chapas (a 14 ainda pendurada) |
| Escritório (`escritorio`) | Prateleira de lamparinas; lata de carbureto virado cal; rolo de pavio; mapa falso na parede; relógio de parede parado (3h17); mesa com gaveta trancada | Carbureto novo; livro de ponto (escala da noite); livro do paiol; mapa verdadeiro a lápis na mesa; relógio andando (2h55) |
| Galeria (`galeria`, trancada até a grade abrir; escura até a lamparina acesa) | Bocas I, II e III com tábuas; galeria nova murada | Placas Galeria I/II/III; casaco do pai num prego; marmita; pavio correndo até a galeria nova |

## Etapas (ordem das dicas)

| # | Marca | Tipo | Solução |
| --- | --- | --- | --- |
| 1 | `pe_de_cabra_pego` | Achar item | Vagonete tombado |
| 2 | `tabuas_soltas` | Uso de item | Pé de cabra nas tábuas da grade |
| 3 | `grade_aberta` | Seguir a pista | Puxar a linha amarela do lacre (chave + retalho) → chave na grade |
| 4 | `carbureto_pego` | Diferença entre épocas | O carbureto de 1924 virou cal; o de 1899 serve |
| 5 | `lamparina_acesa` | Sequência (regulamento) | Carbureto embaixo → água em cima → gotejador → pederneira, na bica |
| 6 | `pai_entrou` | Dedução cruzada | Escala (30 chapas) × quadro de 1924: o único gancho vazio fora da escala é o 14 |
| 7 | `auditoria_ok` | Auditoria de saldo | Livro do paiol: a linha "14/08, 2h45" (12 bananas + 8,5 m de pavio) não fecha |
| 8 | `hora_pavio` | Cálculo | Pavio lento 2 min/m × 8,5 m = 17 min antes das 3h17 → relógio em 3h00 (chave da mesa) |
| 9 | `clausula_ok` | Perícia | Apólice × recibo × carta do coronel → cláusula IV, sinistro provocado |
| 10 | `boca_certa` | Mapa | Mapa verdadeiro: a travessa sai da Galeria II (pé de cabra só ali; na III a chama da lamparina fica de pé) |
| 11 | `chapas_achadas` | Evento | No fim da travessa, as chapas passadas pelo buraco da alvenaria; chapa 14 |
| 12 | `casaco_pai` | Leitura (1899) | Casaco do pai: bilhete de Tomás |
| 13 | `lembranca` | Evento (1899) | Puxar o pavio: a lembrança de Lúcia |

Fim: `lembranca` + `auditoria_ok` + `clausula_ok`, fora da foto. Pavio às 3h00, cartão de ponto às 3h01: o pai sabia e entrou para tirar os homens (`pai_sabia`).

## Capítulo 2 — ramo novo (0.8.0)

| Marca | Tipo | Solução |
| --- | --- | --- |
| `frasco_lacrado` | Tato / tabela | Tabela de vidros de 1899 (liso, canelado, losangos, caneluras e losangos) → bandeja de 1924: o 8º frasco (caneluras e losangos, arsênico lacrado) → bilhete do coronel "Para a menina. Hoje. — J. M." |
| `leu_resposta` | Tinta invisível | Bilhete sobre o alambique de 1899 (limão ao lado): "Não. Dei a ela o chá. Esquecer basta. — A." |

O fim do Cap. 2 passa a exigir `cha_pronto` e `leu_resposta`.

## Proteções contra travar

- Sem luz, a galeria não se fotografa e a chapa não se gasta.
- Lamparina, quadro, paiol, relógio e cláusula: erro só gera uma frase; nada se perde (carbureto incluso).
- O pé de cabra fica no inventário: serve nas tábuas da grade e na Galeria II.
- O quadro só aponta o 14 depois de ler a escala.

## Nomes (21 a 26 → 27 de 31)

21 Inácio Rocha (roda do vagonete, boca 1924) · 22 Zacarias Lopes (poste do cavalo, boca 1899) · 23 Firmino Teles (banco da guarita, boca 1924) · 24 Bernardino Reis (parede do escritório, 1924) · 25 Agenor Dias (tampa da marmita, galeria 1899) · 26 Hilário Campos (vagonete da galeria, 1924).

## Arte

Imagens recebidas em 10/12/2026 (originais em `assets_src/cap5/`), preparadas por `tools/preparar_arte_cap5.py`: 1920×1080, variantes alinhadas por SIFT, ponteiros do relógio do escritório apagados (o jogo desenha a hora), quadro da guarita copiado entre variantes. Remendos do balcão (tabela e bandeja) e do carbureto em `tools/gerar_remendos.py`. Ícones nas folhas 8, 9 e 10 (`tools/recortar_icone.py`).
