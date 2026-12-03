# Análise: BENTEVI — versão 0.7.5 (revisão de coerência visual)

**Fonte analisada:**
- código da 0.7.4 com as correções desta versão;
- as 198 imagens de `assets/art/`, comparadas base × variantes de cada cena, do prólogo ao Cap. 4;
- 72 capturas do teste de interface (uma nova: `58b_nave_remendos`);
- print do usuário do Livro de Batismos (03/12/2026).

**Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.4.md`.

**Objetivo:** foco na coerência estética (arte × estado do jogo × texto), com o mesmo critério de sempre: pronto para a demo do mês 6 e para o lançamento?

## Resumo executivo

Do prólogo ao Cap. 3 a arte acompanha o estado do jogo: todo item pego some e toda gaveta ou porta aberta aparece aberta. O Cap. 4 tinha **9 incoerências entre arte, estado e texto**. As principais:
- o texto do batismo não acompanhava a inclinação da página;
- o folheto e o apagador continuavam na cena depois de pegos;
- a porta do campanário continuava fechada depois de aberta;
- o mineiro só mudava na arte com as três peças encaixadas, e o corpo dele muda entre a base e o montado.

O texto do batismo e a combinação de estados foram resolvidos em código. As demais correções dependem dos prompts 129 a 141 (`docs/prompts-arte-v0.7.5.md`).

## Notas (0 a 10)

| Dimensão | 0.7.4 | 0.7.5 | Por quê |
| --- | --- | --- | --- |
| Estrutura técnica | 8 | 9 | Remendos: mudanças independentes se combinam sem uma imagem por combinação (`ART_PATCHES`) |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 8 | 8 | Sem mudança |
| Usabilidade | 8 | 8 | Batismo legível na pauta; a coerência da nave depende das imagens |
| Acessibilidade | 7 | 7 | Sem mudança |

## Coerência visual — achados

| # | Problema | Onde (evidência) | Sev. | Esforço | Situação |
| --- | --- | --- | --- | --- | --- |
| 1 | Texto do batismo reto sobre páginas inclinadas (−5,5° e −3°) | print do usuário; `logic_cap4.gd` `baptism_record` | 2 | Baixo | **Corrigido** (`BATISMO_ANGLES`) |
| 2 | Folheto continua no banco depois de pego e usado | `nave_1924.jpg`; `logic_cap4.gd` `_bancos` | 2 | Baixo | Prompt 130 |
| 3 | Apagador continua pendurado depois de pego | `nave_1924.jpg`; `_castical` | 2 | Baixo | Prompt 131 |
| 4 | Porta do campanário fechada na nave depois de "Abro o campanário" | nenhuma variante com `campanario_aberto` | 3 | Baixo | Prompt 132 |
| 5 | Peças do mineiro só aparecem com as três encaixadas; cabeça posta e cena ainda sem cabeça | `ART_VARIANTS` só tinha `mineiro_montado` | 2 | Médio | Mecanismo pronto; prompts 133–135 |
| 6 | O mineiro montado não é a base com peças: o peito nu vira camisa e o pé descalço vira toco | `nave_1924` × `nave_1924_mineiro_montado` (recorte comparado) | 2 | Baixo | Prompt 136 |
| 7 | O painel de encaixes oferece 3 braços e 3 pernas descritos, mas a parede mostra 1 braço e 3 pernas lisas, sem picareta nem botina | `MINER_PARTS` × arte | 3 (justiça do puzzle) | Baixo | Prompt 129 |
| 8 | Em 1899 o texto fala em "um terço esquecido", mas a arte mostra um papel no lugar do folheto | `_bancos(past)` × `nave_1899.jpg` | 1 | Baixo | Prompt 137 |
| 9 | Livro de Tombo fechado e trancado na cena depois de aberto | `coro_1924.jpg`; `tombo_aberto` sem arte | 1 | Baixo | Prompt 138 |
| 10 | Nicho: cruz de pé (o fim a mostra deitada), nicho fora do lugar e duas sombras de cruz na parede (as outras cenas têm uma) | `confessionario_1924_nicho.jpg` × `_portinhola` | 2 | Baixo | Prompt 139 (substitui o 126) |
| 11 | Em 1899 o texto diz "Livro de Batismos, aberto e seco", mas a arte mostra o livro fechado | `_comoda(past)` × `confessionario_1899.jpg` | 1 | Baixo | Prompt 140 |
| 12 | Zoom do batismo numa mesa de tábuas sob janela; na cena o livro está na cômoda, junto à parede de pedra | `batismo_zoom.jpg` × `confessionario_1924.jpg` | 1 | Baixo | Prompt 141 (opcional) |
| 13 | Recado de Ester: a arte da porta aberta não tem o recado, mas o toque continuava lá se ele não fosse pego | `espelho_1924_porta_aberta.jpg`; `hotspots.gd` | 1 | Baixo | **Corrigido** (`unless`) |

**Conferido e coerente (observado):**
- **Prólogo:** mala, gaveta, chave, telegrama, bilhete e carruagem.
- **Cap. 1:** recado, aparador, porta, fósforos, cômoda, pêndulo, chave de corda, velas e caixão.
- **Cap. 2:** receita, balança, armário, escrivaninha e pilão.
- **Cap. 3:** tesoura, caixa de carretéis, bolso e baú. O branco no baú é o papel de seda do texto, não o vestidinho.
- **Cap. 4:** boneca, pano do sino e portinhola.
- Zooms com texto pintado em papel inclinado: bilhete das cordas, Tombo e, agora, batismo. Os outros (herbário, registro, frasco, molde, dechado, tabela e tábua) estão retos na arte.

**Inferido, para decidir:**
- **Zoom do mineiro de 1899:** a lista ("Chapéu com lamparina…") aparece escrita solta na parede, fora de qualquer papel. É o único texto do jogo sem suporte físico. Sugestão: passar a lista para a legenda.
- **Grade de Cardano** (capturas 65 e 66): é desenhada em código, com retângulos lisos, e destoa da arte à mão. Uma arte da grade de madeira sobre a página daria o mesmo puzzle com o acabamento das outras cenas.

## Comparação com a 0.7.4

| Item | Situação |
| --- | --- |
| Cruz deitada também na cena do nicho | Pendente → prompt 139 |
| Desbloqueio pago antes do Cap. 2 | Pendente (sev. 3 para o lançamento) |
| Tombo com letra menor (128) | Pendente, opcional |
| Boneca pendurada pelo pescoço | Pendente de decisão |
| **Novo** | Itens 2 a 13 acima |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | **Item 7:** a resposta do encaixe ("braço erguendo a picareta", "perna com a botina remendada") se deduz do zoom de 1899, mas não há essas peças na parede de 1924. Com o 129, a escolha passa a ser vista na cena. |
| Dicas | 13 de 13 etapas, sem mudança. |
| Áreas de toque | Sem mudança. Quando o 132 entrar, a cruz em T sai com a porta aberta. |
| Save | Os remendos dependem só das marcas já salvas; nada novo a gravar. |
| Regras fixas | Os prompts pedem amarelo só onde já existe (linha de Celeste, peito do bem-te-vi). |

## Desempenho

- **Remendos:** 3 PNG com 352 KB no total. Saiu uma imagem inteira (`nave_1924_mineiro_sem_boneca`), e as outras três (`nave_1924_sem_boneca`, `nave_1924_mineiro_montado` e `coro_1924_cabeca_caida`) viraram fonte em `assets_src/remendos/`, fora do APK.
- **APK e web:** sem build nesta rodada. O build sai junto com as imagens, e a previsão é ficar menor que o da 0.7.4.

## Plano de ação

1. **Já:**
   - gerar os prompts 129 a 140;
   - ao recebê-los: rodar `tools/gerar_remendos.py`, ligar a cruz em T à porta, trocar o remendo do mineiro montado pelo peito aberto, fazer o build e publicar.
2. **Próximo ciclo:**
   - desbloqueio pago;
   - lista do mineiro de 1899 na legenda;
   - decisão sobre a boneca.
3. **Oportunidade:** arte da grade de Cardano.

## Limitações

- O FPS no celular não foi medido.
- O APK não foi gerado nesta rodada.
- Os ângulos do batismo foram medidos nas linhas pautadas da arte, que têm perspectiva: a pauta de cima inclina um pouco mais que a de baixo, e usei a média.
