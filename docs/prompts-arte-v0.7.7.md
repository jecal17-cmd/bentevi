# BENTEVI — prompts da grade de Cardano em arte (0.7.7)

**Situação:** 143, 144 e 145 recebidas e no jogo (03/12/2026).

Hoje a grade sobre a página do Livro de Tombo é feita de retângulos lisos (`ref143_grade_hoje.jpg`) e destoa do resto do jogo. O painel já está pronto para usar arte em três peças. Enquanto as imagens não chegam, ele continua com o desenho liso.

**Por que três peças, e não uma imagem da grade com furos:** os furos ficam sobre palavras diferentes em cada idioma (cada tradução marca as suas), e a grade gira. Por isso o jogo:
- desenha a página e as palavras;
- recorta a madeira célula por célula, deixando os furos abertos;
- gira a plaquinha com a cruz junto com a grade.

**Referência para as três:** `ref143_grade_item.png`, o ícone da grade no inventário. A madeira e a cruz devem ser as mesmas.

---

### 143. `grade_pagina.jpg` — a página do Livro de Tombo, lisa · Painel · 1920×1080, 16:9 (o jogo usa a faixa central 2:1)

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. A single page of an old parish register seen perfectly flat from directly above, filling the whole canvas edge to edge: aged cream paper with soft brown stains, faint horizontal ruled lines, slightly darker edges. No book binding, no spine, no other page, no table, no hands. No writing, no text, no letters, no numbers, no crosses or symbols. Even, soft light. Full-bleed: the paper fills the whole canvas, no margin, no white border, no frame, no vignette. 16:9, 1920x1080.
```

### 144. `grade_madeira.jpg` — a madeira da grade, lisa · Painel · 1920×1080, 16:9

Anexe: `ref143_grade_item.png` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. A flat, plain wooden board seen perfectly from directly above, filling the whole canvas edge to edge, made of the same pale, weathered, grayish-brown wood as the wooden grille in the attached image: visible long grain running horizontally, small knots, scratches and worn spots, thin dark ink lines for the grain. Even, soft light, no strong shadows. No holes, no carvings, no crosses, no frame, no nails, no objects. No text, no letters, no numbers. Full-bleed: the wood fills the whole canvas, no margin, no white border, no vignette. 16:9, 1920x1080.
```

### 145. `grade_cruz.png` — a plaquinha com a cruz de duas travessas · Peça · 1024×1024, 1:1, fundo verde

Anexe: `ref143_grade_item.png` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. A single small rounded wooden tab, the same pale weathered wood as the top of the wooden grille in the attached image, seen flat from the front, with a double-barred cross (cross of Lorraine) carved into it, exactly like the cross on the attached grille. The tab is centered and fills about 70% of the canvas. Background: flat pure green #00FF00, completely uniform. No shadow on the background, no other objects, no text, no letters, no numbers. 1:1, 1024x1024.
```

---

**Ao receber:**
- **143 e 144:** recortar a faixa 2:1 do meio e salvar em `assets/art/grade_pagina.jpg` e `assets/art/grade_madeira.jpg`.
- **145:** tirar o verde e salvar em `assets/art/grade_cruz.png`, com transparência.
- O painel (`scripts/ui/panels/grade_panel.gd`) usa as três sozinho.
