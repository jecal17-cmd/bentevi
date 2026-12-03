# Análise: BENTEVI — versão 0.7.4

**Fonte analisada:**
- código e APK 0.7.4 (code 23);
- teste de interface em português, com as capturas 50 a 68 e a 52b;
- os 592 testes de regra.

**Data:** 03/12/2026. **Comparação:** `docs/analise-v0.7.3.md`. É a primeira versão publicada desde a 0.7.0; as versões 0.7.1 a 0.7.3 ficaram só locais.

**Objetivo:** saber se o jogo está pronto para a demo do mês 6 e para o lançamento.

## Resumo executivo

O Capítulo 4 está com arte completa, e cena e zoom batem entre si:
- 25 imagens e 8 ícones;
- parede dos milagres na mesma ordem nas cenas e nos dois zooms, com a mesma boneca;
- nicho aberto no confessionário de 1924;
- texto dos encaixes corrigido nos 6 idiomas.

O problema grave que resta é o desbloqueio pago, que ainda não existe.

## Notas (0 a 10)

| Dimensão | 0.7.0 | 0.7.4 | Por quê |
| --- | --- | --- | --- |
| Estrutura técnica | 8 | 8 | Áreas de texto e ângulos por zoom ficam em constantes; um só desenho de texto serve aos 6 idiomas |
| Navegação | 8 | 8 | Sem mudança |
| Completude funcional | 8 | 8 | Prólogo + 4 capítulos; 21 de 31 nomes |
| Usabilidade | 7 | 8 | Arte em todo o Cap. 4; parede tocada na imagem; texto acompanha o papel inclinado |
| Acessibilidade | 7 | 7 | O texto do Livro de Tombo continua menor que o dos outros zooms (prompt opcional 128) |

## Comparação com a 0.7.3

| Item | Situação |
| --- | --- |
| Parede dos milagres diferente entre cena e zoom | **Resolvido** (122 e 123). Células remedidas em `EX_VOTO_CELLS` (`logic_cap4.gd:69`). |
| Cruz de Lorena e nicho | **Resolvido em parte** (126): o nicho aparece aberto, com a névoa. A cruz, porém, continua de pé na cena; só o fim (127) a mostra deitada. Inconsistência leve (sev. 1). |
| "Ao pé da parede" | **Resolvido**: virou "Na parede, mais abaixo" nos 6 idiomas. |
| Caps. 2 a 4 liberados | **Pendente** (sev. 3 para o lançamento). |
| Tombo com letra menor | **Pendente opcional** (prompt 128). |

## Itens próprios de puzzle game

| Verificação | Resultado |
| --- | --- |
| Justiça dos puzzles | Na parede, 1899 tem um prego vazio onde 1924 tem a boneca, nas cenas e nos zooms. **Observado** nas capturas 58 e nas imagens. |
| Dicas | 13 de 13 etapas. |
| Áreas de toque | As 3 vistas e as 8 células da parede foram medidas sobre a arte final. A pia continua quase atrás da barra de itens. |
| Regras fixas | Amarelo só na linha de Celeste. **Inferido:** o zoom de 1924 tem luar azulado à direita, mais frio que o resto; não fere a regra do amarelo. |
| Pendente de decisão | Boneca pendurada pela linha no pescoço (parece enforcada). |

## Desempenho

| Medida | 0.7.0 | 0.7.4 | Meta |
| --- | --- | --- | --- |
| APK | 36,10 MiB | 38,82 MiB | ≤ 80 MB ✔ |
| Web (`index.pck`) | 12,6 MB | 15,4 MB (prólogo + 4 capítulos) | ≤ 8 MB por capítulo ✔ |

## Plano de ação

1. **Próximo ciclo:**
   - desbloqueio pago antes do Cap. 2;
   - decidir o tom da boneca e o sobrenome de Manoel Bento.
2. **Opcional:**
   - prompt 128 (Tombo visto de cima);
   - cruz deitada também na cena do nicho.
3. **Antes do lançamento:**
   - revisão nativa das traduções;
   - medir FPS e a duração do Cap. 4 com jogadores.

## Limitações

- O FPS no celular não foi medido.
- As capturas vêm da tela virtual do Godot.
- A publicação na web não pode ser aberta desta sessão.
