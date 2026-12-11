# Epílogo — A Gaiola (desenho, 0.9.0)

O backlog só dizia "Roteiro, puzzles e os 4 últimos nomes". Este roteiro foi escrito a partir das pistas já plantadas nos capítulos 1 a 5 (pavio às 3h00, morte às 3h17, atestado de Augusto às 2h40, cláusula IV, linha amarela, bem-te-vi na gaiola) e **ainda precisa da aprovação do Jean**. Regras em `scripts/game/logic_epilogo.gd`; textos em `content.gd`; áreas de toque em `hotspots.gd`.

**De madrugada, Lúcia volta da mina ao casarão com o relatório da perícia em branco. Descobre que o cocheiro Damião Ramos é o antigo apontador que acendeu o pavio a mando do coronel, que o coronel não morreu às 2h40 do atestado mas às 3h17, quando o bem-te-vi cantou, e que o ouro da galeria nova saía por fora dos livros. Assina o relatório com três nomes e solta o pássaro da gaiola do poço. Celeste fala pela primeira vez em 25 anos: "Lu."** 11 etapas, 6 puzzles. Duração-alvo: 25 a 35 min. 3 vistas.

## Vistas (anel: cocheira → quarto do coronel → poço velho)

| Vista | 1924 | 1899 |
| --- | --- | --- |
| Cocheira (`cocheira`, início) | Carruagem com o cocheiro dentro; arreios; um chapéu de feltro no prego; banco com a caixa de lata de cadeado; portão trancado para o quintal | Carruagem nova; quatro chapéus sobre plaquinhas (Tonho, Dr. Augusto, D. Ramos, Bastião); banco vazio |
| Quarto do coronel (`quarto`) | Cama arrumada com fita de luto; gaiola vazia; mesinha com vidro de dedaleira; relógio de parede parado em 2h40; escrivaninha fechada | Escrivaninha aberta com balança e livro do ouro; relógio andando; vela acesa |
| Poço velho (`poco`, trancado até abrir o portão) | Torre do poço com a gaiola presa no alto; sarilho sem manivela; boca do poço | Placa nova de sinais no poste do sino; lampião aceso |

## Etapas (ordem das dicas)

| # | Marca | Tipo | Solução |
| --- | --- | --- | --- |
| 1 | `caixa_aberta` | Cadeado de 3 dígitos | Tampa: "A hora que não esqueço." O pavio foi aceso às 3h00 (Cap. 5) → 3-0-0 → vale de uma pepita assinado "J. M." |
| 2 | `chapeu_certo` | Comparação de épocas | O chapéu do prego (feltro amassado, aba virada, pena cinza) × os quatro chapéus de 1899 → "D. Ramos, apontador" |
| 3 | `cocheiro_falou` | Uso de item | Vale na carruagem, depois de saber quem ele foi → Damião confessa e entrega a manivela do sarilho |
| 4 | `leu_gotas` | Leitura | Vidro de dedaleira na mesinha: "10 gotas às 2h40. — A." |
| 5 | `hora_morte` | Relógio | O único relógio da casa fora de 3h17 está na hora do atestado (2h40). Acertar em 3h17 → bilhete de Ester + chave do portão |
| 6 | `portao_aberto` | Uso de item | Chave no portão da cocheira → abre o poço |
| 7 | `leu_sinais` | Leitura (1899) | Placa do sarilho: 1 batida, soltar a trava, 3 batidas, girar a manivela, frear |
| 8 | `gaiola_desceu` | Sequência | Com a manivela, no sarilho, na ordem da placa → a gaiola desce com o ninho do bem-te-vi |
| 9 | `leu_livro_ouro` | Leitura (1899) | Livro do ouro na escrivaninha: 10 libras desviadas; "a D. R., uma pepita" |
| 10 | `relatorio_ok` | Dedução (3 perguntas) | Na escrivaninha de 1924, com o relatório: provocou = Joaquim Monteverde; acendeu = Damião Ramos; atestou = Augusto Monteverde. Só aceita depois das provas (marcas 3, 5 e 9) |
| 11 | `passaro_solto` | Evento | Abrir a portinhola da gaiola do poço com o relatório assinado |

Fim: `passaro_solto`. Tela final "Fim" com a linha extra do manto dos nomes quando os 31 foram achados; botões Menu e Créditos. O fim do Cap. 5 agora leva ao epílogo ("Seguir para o casarão").

## Escolhas de roteiro (para o Jean revisar)

- **Cocheiro = Damião Ramos, ex-apontador.** Liga a pepita na boca do coronel (velório, Cap. 1) ao fósforo das 3h00 (Cap. 5). Ele guardou a manivela desde 1899 "para ninguém mais descer".
- **Hora da morte.** Augusto deu a dedaleira às 2h40 e pôs 2h40 no atestado; o coronel morreu às 3h17, quando o bem-te-vi cantou e ele acordou gritando os nomes. Bate com "Os relógios não mentem" e com todos os relógios em 3h17.
- **Relatório com três nomes**, e a cláusula IV anula a indenização de 1899: fecha a trama do seguro aberta no Cap. 5.
- **Celeste fala "Lu."** no fim: a promessa do Cap. 3 (ela não fala desde 1899).

## Proteções contra travar

- Cadeado, chapéus, relógio, sarilho e relatório: erro só gera uma frase; nada se perde.
- O cocheiro só fala com o vale **e** com o chapéu identificado; antes disso, diz que não sabe ler.
- O relatório recusa nomes enquanto faltar prova (confissão, hora da morte ou livro do ouro).
- A gaiola só abre depois do relatório; antes, Lúcia diz que quer terminar o relatório.

## Nomes (28 a 31 → 31 de 31)

28 Teodoro Nunes (estribo da carruagem, cocheira 1924) · 29 Valdomiro Assis (batente da janela, quarto 1899) · 30 Arlindo Prates (perna da torre, poço 1899) · 31 Cândido Mendes (mureta do poço, 1924). Cada um com marca na arte (`NAME_MARKS`).

## Arte

Gerada no Gemini (Nano Banana) em 11/12/2026, pelo Chrome, no mesmo estilo de aquarela e nanquim. Originais em `assets_src/epilogo/`; no jogo, 1920×1080 JPG 90%. Ponteiros do relógio do quarto apagados nas duas épocas (o jogo desenha a hora, `OVERLAYS` → `bedroom_clock`); o zoom do relógio já veio sem ponteiros. Variante `poco_1924_gaiola_baixa` feita por edição da cena do poço. Caixa de lata posta no banco (e não no chão) para não ficar sob a barra de inventário. Ícones na folha 11 (`assets_src/folhas/folha11_epilogo.png`), recortados com fundo verde. Prompts em `docs/prompts-arte-v0.9.0.md`.
