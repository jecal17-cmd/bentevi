# Análise: BENTEVI — versão 0.5.0 (prólogo, Capítulo 1 e Capítulo 2)

Fonte analisada: código-fonte (`scripts/`), 31 capturas do teste automático pela interface (`--smoke --shots`), APK 0.5.0 (code 7) e build web · Objetivo: o jogo está pronto para a demo do mês 6 e para o lançamento? · Data: 28/11/2026 · Comparação: `docs/analise-prototipo.md` (0.3.1/0.4.0)

## Resumo executivo

A 0.5.0 deixa o prólogo e o Capítulo 1 mais longos (+4 e +3 quebra-cabeças obrigatórios) e torna o Capítulo 2 — A Botica jogável do começo ao fim, ainda com arte provisória. As regras passam em 215 verificações e o passeio completo pela interface (prólogo → Cap. 1 → Cap. 2) termina sem falhas. Para a demo, os três pontos mais importantes são: **(1)** cenas que mudam de estado sem arte própria (mala, recado, porta, caixão, escaninhos) e um conflito de arte no espelho de 1899; **(2)** o Capítulo 2 fica liberado de graça no celular, contra o modelo de negócio; **(3)** nenhum texto novo tem versão em inglês.

## Notas (0–10)

| Dimensão | Nota | Antes | Justificativa curta |
| --- | --- | --- | --- |
| Estrutura técnica | 8,5 | 8 | `main.gd` dividido (494 → 392 linhas; painéis em `modals.gd`); nomes de mineiros num só lugar (`names.gd`); 215 testes de regra |
| Navegação | 8 | 8 | Mesmo anel de vistas; o Cap. 2 entra pela porta aberta no Cap. 1 |
| Completude funcional | 7,5 | 7 | 3 capítulos jogáveis; Cap. 2 sem arte; variantes de cena faltando |
| Usabilidade | 7,5 | 7 | 4 tipos novos de quebra-cabeça (grade, apito, balança, almofariz) com botões ≥ 48 dp |
| Acessibilidade | 6,5 | 6 | O sinal do sino e do apito também aparece em texto (traço/ponto), então dá para jogar sem som |
| Justiça dos puzzles | 8 | — | Toda pista nova está na cena ou no caderno; dois puzzles admitem tentativa e erro (ver #6) |

## Comparação com a análise anterior

- **Resolvido:** `main.gd` dividido (item 9 da análise anterior). Barra de inventário não estoura a tela com mais de 8 itens (a largura dos espaços se ajusta).
- **Continua pendente:** caderno separado por capítulo (item 8).
- **Novo:** problemas 1–8 abaixo, quase todos de arte e de modelo de negócio.
- **Nada piorou** nos itens já corrigidos (confirmação ao apagar o jogo salvo, voltar do Android, toque de 48 dp, tamanho do APK).

## Estrutura

Godot 4.5, GDScript, renderizador Compatibility. Regras em `scripts/game/` (sem interface, testáveis), interface em `scripts/ui/`.

```
scripts/game/  content.gd · hotspots.gd · logic.gd · logic_prologo.gd · logic_cap1.gd · logic_cap2.gd (novo) · names.gd (novo)
scripts/ui/    main.gd (HUD, cena, transições) · modals.gd (novo: painéis) · menus.gd
scripts/ui/panels/  + choice_panel · sequence_panel · balance_panel · mortar_panel (novos); lock_panel aceita símbolos
```

Mapa de telas (novidades em **negrito**):

```
Título ─ Continuar / Novo jogo / Capítulos (Prólogo, 1, **2**, 3 em breve) / Configurações / Créditos
  └─ Cena (anel de vistas, 1924 ⇄ 1899)
       ├─ Item · Nome · Zoom (**cartão de papel legível**) · Cadeado (**números, flores, letras**)
       ├─ **Grade de escolha** (escaninhos) · **Apito** (curto/longo) · **Balança** · **Almofariz**
       ├─ Álbum → Câmara escura → dentro da foto
       └─ Fim de capítulo → Menu / **Seguir para a botica**
```

## Funcionalidades

| Funcionalidade | Categoria | Status | Evidência |
| --- | --- | --- | --- |
| Prólogo: pinça → telegrama no fogo de 1899 | Conteúdo | Completa | `logic_prologo.gd` `_fogao` |
| Prólogo: sino da matriz de 1899 (longo, curto, curto, longo) | Conteúdo | Completa (som sintetizado) | `logic_prologo.gd` `igreja`, `assets/audio/sino_sinal.ogg` |
| Prólogo: escaninho XIV → apito | Conteúdo | Completa — zoom sem arte | `logic_prologo.gd` `choose` |
| Prólogo: apito nos trilhos chama a carruagem (novo final) | Conteúdo | Completa | `logic_prologo.gd` `try_sequence` |
| Cap. 1: cartão da coroa → aparador de flores → chavinha → gaveta de cima | Conteúdo | Completa — zoom do aparador sem arte | `logic_cap1.gd` `_try_flowers` |
| Cap. 1: chave da porta em 1899 → porta de 1924 | Conteúdo | Completa — sem variante de arte | `logic_cap1.gd` `_porta` |
| Cap. 2 — A Botica (3 vistas, 6 etapas, 3 nomes) | Conteúdo | Parcial — arte provisória desenhada em código | `logic_cap2.gd`, `hotspots.gd` |
| Variantes de cena por estado | Arte | Parcial — código pronto, imagens faltando | `hotspots.gd` `ART_VARIANTS` |
| Desbloqueio pago após o Cap. 1 | Monetização | Ausente | `menus.gd` `show_chapters` |
| Textos em inglês | Conteúdo | Ausente | `content.gd` |

Duração estimada (inferida pelo número de etapas, não medida): prólogo 12–15 min (antes ~6), Cap. 1 35–45 min (antes 30), Cap. 2 30–40 min.

## Quebra-cabeças: justiça, dicas e toque

| Puzzle | Pista visível? | Dedutível? | Dicas 3 níveis |
| --- | --- | --- | --- |
| Escaninho XIV | Sim: "Assento 14" (bilhete) e 14 no avesso da carta | Sim — mas 8 portas admitem tentativa | Sim (`escaninho`) |
| Telegrama | Sim: papel queimando no fogo de 1899; a pinça vem na mala | Sim | Sim (`telegrama`) |
| Sino → apito | Sim: som + texto + caderno; o telegrama liga um ao outro | Sim | Sim (`sino`, `apito`) |
| Aparador de flores | Sim: plaquinha "Saudades eternas" = fita da coroa; cartão dá a flor de cada um | Sim, em 2 passos | Sim (`c1_aparador`) |
| Porta | Sim: texto de 1899 cita a chave na fechadura | Sim | Sim (`c1_porta`) |
| Herbário LETE | Sim: receita (PT) + herbário de 1899 (PT → latim) | Sim | Sim (`c2_herbario`) |
| Balança 37 g | Sim: rótulo de 1899 | Sim — e por tentativa, porque a balança mostra o lado | Sim (`c2_balanca`) |
| Almofariz | Sim: receita (ordem) + registro de 1899 (3 colheres) | Sim | Sim (`c2_cha`, `c2_dose`) |

Observado: todas as 27 etapas têm 3 dicas (teste `test_content`). Todos os alvos de item existem como área de toque (mesmo teste).

## Problemas

| # | Problema | Onde | Sev. | Esforço | Recomendação |
| --- | --- | --- | --- | --- | --- |
| 1 | **Arte contradiz o texto:** em `espelho_1899` a porta aparece fechada, mas o jogo diz "aberta, com a chave na fechadura" (observado na imagem) | `logic_cap1.gd` `_porta`; `assets/art/espelho_1899.jpg` | 3 | Baixo | Gerar `espelho_1899` de novo, com a porta entreaberta e a chave (prompt 7) |
| 2 | **Cenas não mudam:** mala continua fechada, recado continua no aparador, porta continua fechada, caixão aberto é um retângulo escuro desenhado em código | `hotspots.gd` `ART_VARIANTS`, `OVERLAYS` | 3 | Baixo (só arte) | Prompts 2, 3 e 8–12; o código já troca a imagem quando o arquivo existir |
| 3 | **Capítulo 2 grátis no celular**, contra a regra "grátis até o fim do Cap. 1" | `menus.gd` `show_chapters`, `_on_chapter_end_choice` | 3 para lançamento · 0 para teste | Médio | Antes da loja: tela de desbloqueio (US$ 3,99) ao seguir para a botica; na demo da Steam, exportar com o Cap. 2 travado |
| 4 | **Cap. 2 com arte provisória**: caixas com moldura e rótulo, contra a regra "sem moldura" | `scene_art.gd` `_draw` | 2 (some com a arte) | Alto (arte) | Prompts 16–21; depois remedir as áreas de toque como na 0.3 |
| 5 | **Escaninhos sem arte de zoom:** a cena mostra 8 nichos sem número; os números romanos só existem nos botões | `logic_prologo.gd` `escaninhos`; `choice_panel.gd` | 2 | Baixo | Prompt 1 (zoom com plaquinhas de latão); o painel já mostra a imagem quando ela existir |
| 6 | Escaninho e balança admitem tentativa e erro (8 portas; balança mostra o lado) | `choice_panel.gd`, `balance_panel.gd` | 1 | Baixo | Aceitável para o gênero; se o teste com jogadores mostrar força bruta, só mostrar o lado da balança depois de 3 tentativas |
| 7 | **Sem inglês** para nenhum texto (nem os antigos) | `content.gd`, `logic_*.gd` | 2 para lançamento | Alto | Extrair textos para tabela de tradução (`.csv` do Godot) antes do Cap. 3 |
| 8 | Ao equilibrar a balança, a tela do item novo cobria os pratos na hora | `modals.gd` `on_item_added` | 1 | Baixo | **Corrigido na 0.5.0:** o item espera 0,9 s |

## Save

Observado: toda ação passa por `GameState.commit()`, que grava o arquivo na hora (`game_state.gd`). Fechar o app ou trocar de app no meio do capítulo não perde nada. As marcas novas (ex.: `carruagem_chamada`, `porta_aberta`) entram no mesmo arquivo, então saves antigos continuam abrindo. Inferido: quem tinha um save no meio do Cap. 1 da 0.4 vai precisar abrir a porta antes do fim do capítulo — não trava, só acrescenta a etapa.

## Consistência com as regras fixas e o plano

- Acento amarelo só no bem-te-vi; seleção em creme (painéis novos usam `SelectedButton`): **ok** (observado nas capturas 07b, 23).
- Toque mínimo 48 dp: botões novos com 96–130 px de altura na tela de 1080 px: **ok**.
- Voltar do Android fecha os painéis novos (caem no caso genérico de `on_back`): **ok** (observado no código).
- Enredo: nada foi mudado; foram **acrescentados** detalhes que precisam de aprovação — telegrama assinado "J. M." (o coronel), sino como sinal, livro de condolências no aparador, xícara de criança em 1899 ("o passado resiste") e o cheiro do chá que Lúcia reconhece. Soluções antigas iguais; a gaveta de cima agora pede a chavinha antes de dar os fósforos.
- Nomes dos mineiros: 12 de 31 escondidos (eram 8).

## Desempenho e tamanho

| Medida | 0.4.1 | 0.5.0 | Limite |
| --- | --- | --- | --- |
| APK (arm64) | 31 MB | 31,4 MB | ≤ 35 MB ✔ |
| Web, pacote de conteúdo (`index.pck`) | ~6 MB | 7,2 MB | ≤ 8 MB por capítulo ✔ |
| Web, motor (`index.wasm`, comprimido) | 8,9 MB | 8,9 MB | — |

Tempo até a primeira cena e FPS no celular: não medidos (sem aparelho).

## Plano de ação

1. **Ganhos rápidos (fazer já):** gerar as imagens dos prompts 1–3 e 7–12 (só arte; o código já está pronto) — resolve #1, #2 e #5. (#8 já corrigido.)
2. **Próximo ciclo:** arte do Capítulo 2 (prompts 16–31) e remedição das áreas de toque; tabela de tradução para o inglês; caderno por capítulo.
3. **Antes da loja:** desbloqueio pago após o Cap. 1 e build da demo com o Cap. 2 travado (#3). Teste com 5 jogadores medindo tempo por puzzle e uso de dicas — é o que confirma se o prólogo e o Cap. 1 ficaram no ritmo certo.

## Limitações da análise

- Sem aparelho real: FPS, tempo de abertura e bateria não medidos; a duração dos capítulos é estimativa.
- Capturas feitas em 1920×1080 num servidor sem GPU (renderização por software).
- Prints do usuário não foram enviados nesta versão; a análise visual usa só as capturas automáticas.
