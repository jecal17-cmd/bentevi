# Análise: BENTEVI — versão 0.7.3 (local, não publicada)

- **Fonte analisada:** código e APK 0.7.3 (code 22), teste de interface em português (capturas 50 a 68 e a nova 52b), 592 testes de regra.
- **Data:** 03/12/2026.
- **Comparação:** `docs/analise-v0.7.2.md`.
- **Objetivo:** o jogo está pronto para a demo do mês 6 e para o lançamento?

## Resumo executivo

Entraram três imagens de coerência:
- o zoom da cortina de 1899 (124);
- a tabela pautada na cena de 1899 (125);
- o fim do capítulo com a cruz girada (127).

O texto agora acompanha o papel inclinado: o bilhete das cordas e as duas páginas do Livro de Tombo. As notas não mudam; a de usabilidade fica mais firme.

Pendências desta frente: a parede dos milagres, que precisa de 122 e 123 juntos, e a cruz girada na cena (126).

## Comparação com a 0.7.2

| Item da 0.7.2 | Situação |
| --- | --- |
| 1. Parede dos milagres: ordem e boneca diferentes entre cena e zoom | **Em andamento.** O 122 chegou certo, mas fica guardado até o 123. Entrar sozinho criaria uma diferença entre os dois zooms, que é o que o jogador compara. |
| 2. Caps. 2 a 4 liberados | Pendente. |
| 3. Livro de Tombo com letra pequena | **Melhorou.** O texto gira com as linhas de cada página (`angles` em `logic_cap4.gd`, `_draw_wrapped_on_art` em `zoom_panel.gd`), e a página da direita ficou maior. Para letra maior ainda: prompt opcional 128. |
| 4. Zoom da cortina sem arte própria | **Resolvido** (124): botas por baixo da cortina, batina sob a porta, grade entre os lados, como na cena. |
| 5. Cruz de Lorena sem girar | **Metade:** o fim já mostra a cruz deitada (127). A variante da cena (126) falta. |
| 6. Tabela de 1899 em grade | **Resolvido** (125). |
| 7. "Ao pé da parede" | Pendente. |
| Texto reto sobre papel torto (bilhete das cordas, Tombo) | **Novo e resolvido:** rotação por retângulo. Captura 52b. |
| Imagem recusada | **Novo.** O confessionário de 1899 com rabiscos amarelos nos proclamas quebra a regra do único acento amarelo e não entrou. |

## Itens próprios de puzzle game

- **Justiça dos puzzles e dicas:** sem mudança desde a 0.7.2.
- **Áreas de toque:** a cena nova de 1899 do campanário está alinhada à de 1924, com deslocamento menor que 1 px. Por isso as áreas valem para as duas.

## Desempenho

| Medida | 0.7.2 | 0.7.3 | Meta |
| --- | --- | --- | --- |
| APK | 38,79 MiB | 38,83 MiB | ≤ 80 MB ✔ |

## Plano de ação

1. **Ganhos rápidos:** prompts 123 e 126; trocar "Ao pé da parede" nos 6 idiomas.
2. **Próximo ciclo:** desbloqueio pago antes do Cap. 2.
3. **Opcional:** prompt 128 (Tombo visto de cima).

## Limitações

- O FPS não foi medido.
- As capturas vêm da tela virtual do Godot.
- A rotação do texto foi conferida em português; o japonês usa a mesma área, mas não foi capturado nesta versão.
