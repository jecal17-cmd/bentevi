# Capítulo 4 — A Capela (desenho, 0.7.0)

Aprovado pelo Jean em 29 e 30/11/2026 (doc "BENTEVI — Revisão da ordem dos puzzles e roteiro do Cap. 4"). Regras em `scripts/game/logic_cap4.gd`; textos em `content.gd`.

**Lúcia abre o campanário, dobra os sinos pelos 31, monta o mineiro de madeira do pai, descobre que Celeste é sua madrinha e lê a confissão do coronel.** 13 etapas, 9 puzzles de dedução de 9 tipos, 3 ramos. Duração-alvo: 50 a 55 min. 3 vistas, 3 chapas, todas necessárias.

## Vistas

| Vista | 1924 | 1899 |
| --- | --- | --- |
| Altar (`nave`, início) | Santa Bárbara de olhos de vidro; parede dos milagres (8 ex-votos, entre eles a boneca); tronco oco do mineiro; tábua votiva escurecida; bancos com o folheto da missa de 7º dia; castiçal com o apagador; porta do campanário (cruz em tau, chave do lado de dentro); pia com cruz grega; cruz latina no altar | Mineiro inteiro; tábua votiva legível; parede com 7 ex-votos (sem a boneca); vela com cartão (nome 20) |
| Campanário (`coro`, trancado até a etapa 1) | Três cordas cruzadas na viga; tabela mofada; estante com o Livro de Tombo (fecho de latão); escada (nome 17) | Cordas amarradas com o bilhete "nenhum sino hoje"; tabela legível; estante vazia |
| Confessionário (`confessionario`) | Portinhola do padre (fechadura em cruz); cruz de Lorena no alto; genuflexório com 10 abas; cômoda com o Livro de Batismos | Cortinas fechadas, botas e batina; a voz; proclamas (nome 18) |

## Etapas (ordem das dicas)

| # | Marca | Tipo | Solução |
| --- | --- | --- | --- |
| 1 | `campanario_aberto` | Combinação de itens | Folheto sob a porta, apagador na fechadura, tocar na porta |
| 2 | `leu_tabela` | Leitura (1899) | Tabela de sinais |
| 3 | `cordas_ok` | Seguir o caminho | Esquerda = grande, meio = pequeno, direita = médio |
| 4 | `dobre_ok` | Contagem | Grande ×3, pequeno, médio (31 mortos) → cabeça |
| 5 | `mineiro_montado` | Montagem por comparação | Cabeça + braço com a picareta + perna com a botina remendada → chave da cruz |
| 6 | `boneca_pega` | Diferença entre épocas | A boneca de madeira (não estava em 1899) |
| 7 | `batismo_lido` | Cronologia | Dezembro de 1891 (dia de Santa Bárbara + 7 anos em 14/08/1899) |
| 8 | `ouviu_voz` | Evento (1899) | Cortina do penitente; "Abrir a cortina" → o passado resiste |
| 9 | `exame_ok` | Dedução pela história | Abas V, VII, VIII → chave do fecho |
| 10 | `leu_tombo` | Leitura | Chave do fecho na estante |
| 11 | `portinhola_aberta` | Uso de item | Chave da cruz → grade |
| 12 | `leu_grade` | Sobreposição | Grade sobre a página, cruz para cima: "A ORDEM FOI DELE. ESTÁ ATRÁS DA CRUZ." |
| 13 | `nicho_aberto` | Comparação de formas | Cruz de Lorena do confessionário → carta do coronel |

Fim: `nicho_aberto` + `batismo_lido` + `ouviu_voz`.

## Proteções contra travar

- Empurrar a chave sem o folheto embaixo: Lúcia não faz (a chave cairia fora de alcance).
- Encaixe errado no mineiro, ex-voto errado, mês errado, abas erradas: só uma frase; nada se perde.
- As 3 chapas: a do campanário só existe depois da porta; as três fotos são necessárias.

## Grade de Cardano (`scripts/game/cardan.gd`)

A página do Livro de Tombo vira um quadrado de palavras. As palavras entre colchetes na tradução da página são os furos com a cruz para cima. Girar a grade gira os furos. Cada idioma marca as próprias palavras; `tests/run_tests.gd` confere, em cada idioma, que os furos formam a frase traduzida.

## Nomes (16 a 20 → 21 de 31)

16 Expedito Gomes (perna de cera, altar 1924) · 17 Olímpio Barbosa (corrimão, campanário 1924) · 18 Severino Matos (proclamas, confessionário 1899) · 19 Belmiro Castro (dentro da portinhola, depois de aberta) · 20 Lázaro Santana (vela, altar 1899).

## Enredo novo (aprovado)

Tomás Vaz sobreviveu a 1897 e ofereceu o ex-voto do próprio corpo; Padre Bento escondeu a cabeça no sino grande; a carta do coronel era "para abrir depois da minha morte" e o padre não o absolveu; o lacre foi colado com linha amarela (pista para o Cap. 5); Lúcia nasceu em 4/12/1891 e foi batizada na capela, com o Padre Bento e Celeste como padrinhos; a cruz de Lorena é a marca do Padre Bento.
