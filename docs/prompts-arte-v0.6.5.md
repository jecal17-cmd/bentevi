# BENTEVI — prompts do bastidor (0.6.5)

5 imagens (89 a 93) para refazer no Nano Banana as cenas do bastidor. Elas substituem as montagens em código da 0.6.4 (dechado, nomes e baú aberto); depois que chegarem, `tools/corrigir_bastidor_v064.py` sai do projeto.

| # | Arquivo | Corrige |
|---|---|---|
| 89 | `bastidor_1924.jpg` | Dechado com 7 motivos numa coluna, igual ao zoom |
| 90 | `bastidor_1924.jpg` | Centro do manto liso: o jogo escreve os 31 nomes por cima, como já faz no zoom |
| 91 | `bastidor_1924_bau_aberto.jpg` | Baú aberto com uma tampa só |
| 92 | `bastidor_1899.jpg` | Dechado com 7 motivos e etiquetas dentro do quadro, igual ao zoom |
| 93 | `bastidor_1899.jpg` | Baú com uma tampa só (hoje parece ter duas: a aberta e a frente de uma tampa fechada) |

**Situação:** 89–93 recebidos e no jogo na 0.6.5 (usados: 90, 91 e 93; o 89 e o 92 foram etapas intermediárias).

**Uma mudança por edição:** quando o pedido junta duas mudanças, o Nano Banana costuma fazer só uma. Por isso cada prompt muda uma coisa, e o seguinte edita o resultado do anterior.

**Ordem:** 89 → 90 → 91 (cada um edita o resultado do anterior). 92 → 93.

**Referências para anexar** (enviadas junto): `ref_87_bastidor_1924.jpg` (a cena que você gerou no 87), `ref_dechado_zoom_1899.jpg`, `ref_manto_zoom.jpg` e `ref_bastidor_1899.jpg` (a cena de 1899 atual, sem montagem).

**Saída:** 2576×1438 serve; eu recorto para 16:9, reduzo para 1920×1080 e alinho à cena base.

---

### 89. `bastidor_1924.jpg` — EDITAR `ref_87_bastidor_1924.jpg` (dechado) · 1920×1080, 16:9

Anexe 1ª `ref_87_bastidor_1924.jpg` e 2ª `ref_dechado_zoom_1899.jpg`.

```
Edit the first attached image. Keep everything exactly the same — composition, camera, lighting, the mantle on the standing frame, the armchair, the closed trunk, every object in the same place and size. Change only what is embroidered inside the small dark wooden picture frame on the wall at the upper left. Copy the layout of the sampler in the second attached image: exactly seven small embroidered motifs in ONE single vertical column on the left half of the linen, evenly spaced from top to bottom, in this order — a small bird, a crescent moon, a five-petal flower, a single leaf, a five-pointed star, a cross, a heart. There is no second column of motifs: the right half of the linen is empty except for one small empty pin beside each motif, seven pins in a column. No paper tags. All seven motifs are faded to the same dusty sepia color, the bird included — the bird is not yellow. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, dusk, cobwebs. No yellow anywhere. No people, no text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

### 90. `bastidor_1924.jpg` — EDITAR o resultado do 89 (manto liso) · 1920×1080, 16:9

Anexe 1ª a imagem gerada no 89 e 2ª `ref_manto_zoom.jpg`.

```
Edit the first attached image. Keep everything exactly the same — composition, camera, lighting, the sampler on the wall, the armchair, the trunk, the standing frame and the mantle's outline, its embroidered border and the needle, every object in the same place and size. Change only the inside of the mantle: erase all the lines of handwriting and stitching inside the embroidered border. The whole area inside the border becomes plain, smooth, empty cream linen with only the faint weave of the fabric, exactly like the center of the mantle in the second attached image. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No yellow anywhere. No people, no text, no letters, no numbers, no names, no scribbles. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

### 91. `bastidor_1924_bau_aberto.jpg` — EDITAR o resultado do 90 (baú aberto) · 1920×1080, 16:9

Anexe a imagem gerada no 90.

```
Edit the attached image. Keep everything exactly the same — composition, camera, lighting, the mantle, the sampler, the armchair, every object in the same place and size. Change only the travel trunk on the floor at the lower left: it is now open. It is one single trunk with one single lid. The lid is hinged at the back edge and swung up and back, leaning against the wall, showing its lining of faded patterned paper. The body below is an open box: its top rim is a straight open edge, and its front is one plain flat panel with leather straps and the brass clasp just below the rim — no second lid, no lid seam, no closed lid shape anywhere on the body. Inside the open body, only crumpled white tissue paper. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No yellow anywhere. No people, no text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

### 92. `bastidor_1899.jpg` — EDITAR `ref_bastidor_1899.jpg` (dechado com etiquetas) · 1920×1080, 16:9

Anexe 1ª `ref_bastidor_1899.jpg` e 2ª `ref_dechado_zoom_1899.jpg`.

```
Edit the first attached image. Keep everything exactly the same — composition, camera, warm lamplight, the empty standing frame with the small hoop and handkerchief, the armchair, the trunks, every object in the same place and size. Change only the small framed sampler on the wall at the upper left. Remove the large paper tags that hang outside the frame. Inside the frame, copy the layout of the sampler in the second attached image: exactly seven small embroidered motifs in ONE single vertical column on the left half of the linen, evenly spaced from top to bottom — a small bird, a crescent moon, a five-petal flower, a single leaf, a five-pointed star, a cross, a heart. The bird is stitched in warm yellow thread; the other six motifs are in sepia tones. There is no second column of motifs: on the right half of the linen, beside each motif, one small blank rectangular paper tag pinned flat, seven tags in a column, all inside the frame. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm and new. The yellow bird and the yellow initial on the handkerchief are the only yellow. No people, no text, no letters, no numbers on the tags. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

### 93. `bastidor_1899.jpg` — EDITAR o resultado do 92 (baú com uma tampa) · 1920×1080, 16:9

Anexe a imagem gerada no 92.

```
Edit the attached image. Keep everything exactly the same — composition, camera, lighting, the sampler, the standing frame with the hoop and handkerchief, the armchair, the small closed child's suitcase on the floor, every object in the same place and size. Change only the large open travel trunk at the lower left, which now looks like it has two lids. Redraw it as one single open trunk with one single lid: the lid is hinged at the back edge and swung up and back, leaning against the wall, showing its clean pale lining. The body below is an open, empty box: its top rim is a straight open edge, and its front is one plain flat panel with leather straps and the brass clasp just below the rim — no second lid, no horizontal lid seam across the front, no closed lid shape anywhere on the body. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm and new. The yellow bird on the sampler and the yellow initial on the handkerchief stay the only yellow. No people, no text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no frame around the picture, no vignette, no signature, no watermark. 16:9, 1920x1080.
```

---

## Depois que as imagens chegarem (eu faço)

1. Recortar, reduzir e alinhar 89–93 às cenas base (`tools/alinhar_variante.py`).
2. Desenhar os 31 nomes do manto na cena de 1924 em código, na mesma grade e cor do zoom (como os ponteiros dos relógios). Assim cena e zoom ficam sempre iguais, inclusive nos outros idiomas.
3. Tirar `tools/corrigir_bastidor_v064.py` e as cópias em `assets_src/v064/antigos/`.
4. Remedir as áreas de toque do bastidor e fechar a 0.6.5 (testes, APK, web, análise).
