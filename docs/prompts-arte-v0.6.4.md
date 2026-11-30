# BENTEVI — prompts de ajuste da arte (0.6.4)

5 imagens (84 a 88) para corrigir o que não casa com a cena nem com o jogo. Numeração continua a da 0.6.x.

**Situação (0.6.4):** 84, 85, 86 e 87 recebidos e no jogo. O 87 veio com o dechado ainda em 2 colunas e com rabiscos no lugar dos nomes; o dechado (1 coluna, igual ao zoom), os 31 nomes e o baú aberto (88) foram montados em código por `tools/corrigir_bastidor_v064.py`. O 88 só precisa ser gerado se o corte da tampa do baú incomodar.

| # | Arquivo | Problema | Correção |
|---|---|---|---|
| 84 | `registro_zoom_1899.jpg` | O livro está inclinado e o jogo escreve o texto reto: as linhas saem da página. | Livro visto de cima, páginas retas e sem pauta. O texto continua no código (6 idiomas). |
| 85 | `balanca_zoom.jpg` | O fundo não tem balança; o jogo desenha uma balança de linhas douradas, diferente da cena (e o dourado concorre com o amarelo único). | Fundo com a base e a coluna da mesma balança da cena. |
| 86 | `assets_src/folhas/folha6_balanca.jpg` | — | As peças que se movem (travessão, prato, frasco, 6 pesos) em fundo verde. O jogo inclina o travessão e pendura os pratos. |
| 87 | `bastidor_1924.jpg` | O manto da cena tem rabiscos e estrelinhas laranja; o zoom mostra outro tecido. | Manto esticado no bastidor, igual ao zoom, com fileiras de pontos escuros ilegíveis e sem amarelo. Aproveita para pôr o dechado com 7 motivos (antigo opcional 80). |
| 88 | `bastidor_1924_bau_aberto.jpg` | Mesma cena, com o manto antigo. | Refazer a partir do resultado do 87. |

As letras amarelas do zoom do manto são desenhadas pelo jogo, não pela arte: a correção é no código (ver o fim deste documento).

**Ordem:** 84, 85 e 86 são independentes. O 88 sai do resultado do 87.

**Saída do Nano Banana:** 2576×1438 serve; eu recorto para 16:9 e reduzo para 1920×1080. Mande sempre a imagem no tamanho original.

---

### 84. `registro_zoom_1899.jpg` — livro de registro visto de cima · 1920×1080, 16:9

Anexe a imagem atual `registro_zoom_1899.jpg` como referência de estilo.

```
Use the attached image only as a reference for the drawing style, the wooden table and the warm lamplight; change the camera completely. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm oil-lamp light, the night of 14 August 1899 in an old apothecary's laboratory in rural Minas Gerais, Brazil. Strict top-down view, the camera exactly perpendicular to the table: a large open apothecary's ledger lies perfectly flat in the center, squared to the image, with no perspective and no tilt, filling about 80% of the width and 85% of the height. The two open pages are clean, flat, perfectly rectangular areas whose edges run parallel to the image borders, with only a soft shadow along the central gutter. The paper is aged cream, completely blank: no ruled lines, no writing, no marks, only a single thin faded brown margin line running down near the left edge of each page. Worn dark leather cover visible around the pages. On the dark wooden table around the book: at the lower left corner, a small square glass inkwell with a brass lid and a wooden dip pen lying beside it; at the upper right corner, partly outside the frame, a small plain white child's porcelain teacup with a thin brown rim on its saucer, full of tea, a faint wisp of steam. No yellow anywhere. No people, no text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

---

### 85. `balanca_zoom.jpg` — fundo da balança (sem travessão e sem pratos) · 1920×1080, 16:9

Anexe `ref_balanca_85_86.jpg` (recorte da balança da cena `balcao_1924.jpg`, que te envio junto).

O painel do jogo é quase quadrado e corta as laterais: tudo o que importa precisa ficar nos 60% centrais da largura.

```
Use the attached image as the reference for the apothecary balance: the same object, the same design and the same materials, now in close-up. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, dusty and quiet, an abandoned pharmacy counter in rural Minas Gerais, Brazil, 1924. Straight-on frontal view at counter height. In the exact horizontal center, the stand of the balance on the worn wooden counter: a low, wide rectangular plinth of dull antique brass with a small closed drawer in its front face, and a slender turned brass column rising from its center. The column ends at the top in the same small claw-shaped finial as in the reference; just below the finial, at about one third from the top of the image, is the empty pivot block where the beam would cross. The beam and the two pans with their tall U-shaped hangers have been removed: nothing crosses the column, nothing hangs from it. The base sits in the lower quarter of the image. On both sides of the column, wide empty space above the counter, with only the softly blurred background. Behind, out of focus, shelves of dusty amber apothecary bottles and jars with cobwebs. All metal is dull, darkened antique brass in brownish sepia tones — not shiny gold, not yellow. Keep the column, the base and everything important inside the central 60% of the image width. No yellow anywhere. No people, no text, no letters, no numbers, no labels with writing. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

---

### 86. `assets_src/folhas/folha6_balanca.jpg` — peças da balança em fundo verde · 1920×1080, 16:9

Anexe o mesmo recorte do 85. Um prato só: o jogo usa a mesma imagem nos dois lados. A ordem importa (o recorte lê da esquerda para a direita, de cima para baixo): travessão; prato, frasco; os 6 pesos do menor para o maior.

```
Use the attached image as the reference for the apothecary balance and its weights: same design and materials. Nine separate objects laid out on a perfectly flat, uniform pure green background (#00FF00, chroma-key green), in three rows, all seen straight from the front. Top row: 1) the balance beam alone — a long horizontal ornate bar of dull antique brass, perfectly straight and level, about two thirds of the image width, tapering from the center toward the tips like in the reference, with a small pivot block in the middle and a small round eye at each tip. Middle row, left to right: 2) one hanging scale pan exactly like the reference — a shallow round dish of dull antique brass seen from the front, held by a tall rigid U-shaped brass hanger (two thin straight rods rising from the rim and meeting in a small hook ring at the top), the whole piece about half the image height; 3) a small dark amber-brown glass medicine bottle with a cork stopper and a plain blank paper label. Bottom row, left to right, all standing upright on the same baseline: 4) to 9) six cylindrical apothecary weights of dull antique brass, each with a small round knob on top, in six clearly different sizes from tiny to large (1, 2, 5, 10, 20 and 50 grams), smallest on the left. Each object is whole, with wide gaps of green between them; no object touches another or the edge of the image. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette; the brass is brownish and darkened — not shiny gold, not yellow. No shadows at all, no cast shadow on the green, no reflections, no green tint on the objects. Absolutely no letters, no words, no numbers, nothing stamped on the weights. No people, no frame, no border. 16:9, 1920x1080.
```

---

### 87. `bastidor_1924.jpg` — EDITAR `bastidor_1924.jpg` (manto igual ao zoom) · 1920×1080, 16:9

Anexe duas imagens: 1ª `bastidor_1924.jpg` (a cena atual) e 2ª `manto_zoom.jpg` (o zoom do manto).

```
Edit the first attached image. Keep the same composition, camera, lighting, room, armchair, closed trunk, window and the standing wooden embroidery frame exactly in the same place and size. Change only two things. 1) The mantle: remove the loose cloth hanging over the top bar and the scribbled writing on it. Instead, the cream linen mantle is now stretched flat and taut inside the large standing wooden frame, tied to its bars with cords, exactly like the close-up in the second attached image: the same wide embroidered border of small dark mourning motifs (tiny crosses, miner's lamps, pickaxes and laurel leaves) around its edges, and a needle with dark thread stuck in the lower border. Inside the border, four neat columns of eight short rows of small dark-brown embroidered stitches; from this distance they read only as tidy rows of tiny stitches — not letters, not handwriting, not scribbles. No yellow on the mantle, no stars, no sparkles, no orange marks. 2) The small framed embroidery sampler on the wall at the upper left: it now shows exactly seven small embroidered motifs in a single vertical column, evenly spaced from top to bottom — a small bird, a crescent moon, a five-petal flower, a single leaf, a five-pointed star, a cross, a heart — all faded to the same dusty sepia color, with one empty pin to the right of each motif. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, dusk, cobwebs, a stopped stillness. No yellow anywhere in the picture. No people, no readable text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

---

### 88. `bastidor_1924_bau_aberto.jpg` — EDITAR o resultado do 87 · 1920×1080, 16:9

Anexe a imagem gerada no 87.

```
Edit the attached image. Keep everything exactly the same — composition, camera, lighting, the mantle on the frame, the sampler, the armchair, every object in the same place and size. Change only the travel trunk on the floor at the lower left: its lid is now open, leaning back against the wall, the inside lined with faded patterned paper and holding only crumpled white tissue paper, empty. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No yellow anywhere. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame around the picture, no vignette. 16:9, 1920x1080.
```

---

## Depois que as imagens chegarem (eu faço)

1. **Livro (84):** medir a página esquerda e passar a nova área para `logic_cap2.gd` (hoje `Rect2(300, 220, 720, 520)`), com o texto em linhas espaçadas como pauta.
2. **Balança (85 + 86):** recortar a folha 6 (registrar em `FOLHAS` do `tools/recortar_icone.py`, com recorte maior que os 256 px dos ícones); refazer `balance_panel.gd` para desenhar as peças: travessão girando no pivô da coluna (animação curta ao soltar), pratos sempre na vertical presos às pontas, frasco no prato esquerdo, pesos escolhidos no direito. Sai o desenho de linhas douradas.
3. **Manto (87 + 88):** alinhar com `tools/alinhar_variante.py` e remedir as áreas de toque do bastidor; conferir `bastidor_1899.jpg` (mesmo bastidor).
4. **Letras amarelas do zoom do manto (código, sem imagem nova):** hoje o jogo troca a letra para negrito e põe um contorno escuro grosso (`zoom_panel.gd`, `_draw_mantle`). Proposta: mesma fonte itálica dos outros nomes, sem negrito; amarelo de linha de bordado um pouco mais fechado, para ter contraste no linho; contorno fino de ponto atrás em sépia (como se borda de verdade); um pequeno traço de pontos amarelos sob a letra, para não depender só da cor; e nomes um pouco maiores.
5. WebP 65% (`tools/ajustar_importacao.py`), teste no navegador, APK, análise `docs/analise-v0.6.4.md` e plano atualizado.
