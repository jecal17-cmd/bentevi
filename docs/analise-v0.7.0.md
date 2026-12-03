# Análise: BENTEVI — versão 0.7.0

Fonte analisada: código e APK 0.7.0 (code 19), teste de interface em português, inglês e japonês (capturas 50 a 68) e os 592 testes de regra. · Data: 03/12/2026 · Comparação: `docs/analise-v0.6.5.md` · Objetivo: o jogo está pronto para a demo do mês 6 e para o lançamento?

## Resumo executivo

O Capítulo 4 — A Capela está jogável do começo ao fim, com arte provisória: 13 etapas, 9 puzzles de dedução de 9 tipos diferentes e 3 ramos. Não há tabela + ordem nem chave tirada de 1899, os padrões que se repetiam. Os três ajustes aprovados na revisão de 29/11 entraram (dicas do Cap. 1, menina do Cap. 3, canhoto da passagem). Os textos novos estão nos 6 idiomas, e a grade do confessionário funciona em todos, conferida por teste. O que falta para o Cap. 4 parecer pronto é a arte (prompts 94–117); para a demo, nada mudou: o Cap. 1 continua com arte final.

## Notas (0 a 10)

| Dimensão | 0.6.5 | 0.7.0 | Por quê |
| --- | --- | --- | --- |
| Estrutura técnica | 8 | 8 | Cap. 4 em arquivo próprio (`logic_cap4.gd`, 598 linhas); a grade de Cardano saiu da interface para `scripts/game/cardan.gd`, testável sem tela |
| Navegação | 8 | 8 | Primeira vista travada (campanário), com frase e som; o voltar do Android fecha os dois painéis novos |
| Completude funcional | 7 | 8 | Prólogo + 4 capítulos jogáveis; 21 de 31 nomes |
| Usabilidade | 7 | 7 | Painéis novos com botões ≥ 112 px; o Cap. 4 ainda tem retângulos com rótulos no lugar da arte |
| Acessibilidade | 7 | 7 | Sinos e cordas pelo tamanho e pelo nome, não só pelo som; partes do mineiro e cruzes pela forma |

## Comparação com a 0.6.5

| Item | Situação |
| --- | --- |
| Cap. 1: quatro puzzles antes da primeira foto, seguindo as dicas | **Resolvido**: espelho e cômoda logo depois da coroa (`logic_cap1.gd`, `stage`) |
| Cap. 3: menina vista antes do vestidinho "L. V." | **Resolvido**: só depois do baú (`logic_cap3.gd`, `_sob_mesa`) |
| Passagem de 15/08 contraditória entre Caps. 1 e 3 | **Resolvido**: a do aparador é a volta de Celeste; no bolso, o canhoto (`content.gd`, item `passagem`) |
| Capítulo 4 | **Novo**: jogável, arte provisória |
| Fim do Cap. 3 | **Mudou**: segue para a capela, em vez de "em breve" |
| Acróstico traduzido, revisão nativa, desbloqueio pago, declaração de IA na Steam | Pendentes |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | Toda pista está numa foto de 1899, numa cena de 1924 ou no caderno. O 31 e a idade de Lúcia já estão no caderno quando se começa pelo menu (`Cap3.apply_completed` novo). **Observado** nos testes `test_chapter4_walkthrough` |
| Sem tentativa e erro | Dedução em todos; o ponto mais frágil é o VII (furtar) contra o X (cobiçar), resolvido pelo entalhe "o que ele fez, não o que desejou". **Inferido**: confirmar com jogadores |
| Dicas | 13 de 13 etapas com 3 níveis; a ordem deixa a confissão por último (`test_content`) |
| Áreas de toque × arte | Retângulos provisórios, sem arte. Remedir quando as imagens 94–117 chegarem |
| Travas | Empurrar a chave sem o folheto embaixo não acontece; nenhum erro perde item; as 3 chapas são necessárias e a do campanário só existe depois da porta. **Observado** nos testes |
| Save | As marcas novas usam o mesmo `GameState`; começar o Cap. 4 pelo menu monta o estado dos capítulos anteriores. **Observado** |
| Regras fixas | Amarelo só na linha de Celeste (boneca, lacre); seleção das abas em creme; toques ≥ 48 dp; sem texto pintado na arte prevista |
| 31 nomes | 21 de 31; sobram 10 para o Cap. 5 e o Epílogo |

## Desempenho

| Medida | 0.6.5 | 0.7.0 | Meta |
| --- | --- | --- | --- |
| APK (arm64) | 35,86 MiB | 36,10 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 12,2 MB | 12,6 MB (prólogo + 4 capítulos) | ≤ 8 MB por capítulo ✔ |
| Fontes CJK recortadas | 0,63 MB | 0,73 MB | — |
| Testes | 463 | 592 | — |

O Cap. 4 ainda não tem imagens; com cerca de 24 imagens em WebP 65%, a estimativa é de +5 a +7 MiB no APK (**inferido** pelo Cap. 3).

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | Cap. 4 com arte provisória: retângulos com rótulos em português, também nos outros idiomas | `hotspots.gd` ("nave", "coro", "confessionario"); captura 50 | 2 | Médio | Gerar 94–117 e remedir |
| 2 | Na parede dos milagres de 1924, a diferença é uma lista de botões; em 1899, uma lista em papel. O puzzle fica mais fácil do que o pensado | `logic_cap4.gd`, `_parede`; capturas 58 | 2 | Baixo | Com o zoom 112, usar a arte com células de toque, como os escaninhos do prólogo |
| 3 | Seguir as cordas na tela pequena pode ser difícil para quem enxerga pouco | `zoom_panel.gd`, `_draw_ropes` | 1 | Baixo | Medir no celular; a dica 3 dá a resposta |
| 4 | A carta do coronel já ocupa o painel inteiro em português | captura 67 | 1 | Baixo | Não alongar o texto; conferir em alemão, se um dia entrar |
| 5 | Caps. 2 a 4 liberados no APK de teste | — | 3 (lançamento) | Médio | Desbloqueio pago antes do Cap. 2 |

## Plano de ação

1. **Ganhos rápidos:** gerar as imagens 94–117; decidir o sobrenome do mineiro Manoel Bento.
2. **Próximo ciclo:** arte do Cap. 4 com áreas de toque remedidas e a parede dos milagres por células; desbloqueio pago.
3. **Antes do lançamento:** revisão nativa das traduções (agora com o Cap. 4); declarar a arte gerada por IA na Steam; medir FPS e tempo de jogo com 5 jogadores (o Cap. 4 deve durar 50 a 55 min).

## Limitações

O FPS no celular não foi medido. As capturas vêm do Godot com tela virtual. As traduções do Cap. 4 são minhas e ainda não passaram por falantes nativos.
