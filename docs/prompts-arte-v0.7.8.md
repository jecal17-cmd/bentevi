# BENTEVI — zooms que não batem com a cena (0.7.8)

Revisão de 06/12/2026: cada um dos 27 zooms comparado com o recorte da cena que o abre (área de toque em `hotspots.gd`), mais as capturas do teste de interface com o texto por cima.

Referências e imagens-base para anexar: pasta `prompts-0.7.8/` do projeto (`ref1NN_*_cena.jpg` = recorte da cena; `base_*.jpg` = imagem exata que está no jogo). **Ordem dos anexos: primeiro a imagem a editar, depois a referência.**

## Resultado da comparação

| # | Zoom | Situação | Prioridade |
|---|---|---|---|
| 1 | Coroa (`coroa_zoom` + 3 variantes) | **Não bate.** Cena: arranjo em pé num cavalete, flores mistas, fita na diagonal. Zoom: coroa redonda de lírios sobre mesa, com cruz atrás. | Alta |
| 2 | Caixão (`caixao_zoom`) | **Não bate.** Cena: espelho de fechadura ornamentado. Zoom: placa de latão retangular com 3 encaixes. | Alta |
| 3 | Molde (`molde_zoom_1899`) | **Não bate.** Cena: folha em pé com vestidinho de criança desenhado e uma faixa lisa. Zoom: folha deitada com moldes de corpete adulto e fita métrica. O texto do zoom fala em "menina, 7 anos", o que reforça a cena. | Alta |
| 4 | Tábua votiva (`tabua_zoom_1899`) | **Não bate.** Cena: mineiro barbudo ajoelhado ao ar livre, menina rezando, santa com auréola no alto, quadro em pé. Zoom: mineiro dentro do túnel segurando a mão da menina, santa coroada à direita, quadro deitado. | Alta |
| 5 | Tabela de sinais (`tabela_zoom_1899`) | **Não bate.** Cena: papel em pé (retrato). Zoom: papel deitado (paisagem). | Média |
| 6 | Livro de Batismos (`batismo_zoom`) | **Cor não bate.** Cena: cômoda à luz de vela, tons quentes. Zoom: parede de pedra azul-acinzentada (foge do sépia). | Média |
| 7 | Livro de Tombo (`tombo_zoom`) | **Cor não bate.** Fundo azul frio (foge do sépia) e estante diferente da cena. | Média |
| 8 | Parede dos milagres 1924 (`parede_zoom_1924`) | Ordem e peças certas, mas a metade direita tem névoa azul (foge do sépia). | Média |
| 9 | Livro de registro (`registro_zoom_1899`) | Mesmo livro, mas laranja saturado demais perto da cena. | Baixa |
| 10 | Viga dos sinos (`viga_zoom`) | Mesma ordem dos sinos; zoom claro, sinos com manchas e janela iluminada; cena escura. | Baixa |
| 11 | Escaninhos (`escaninhos_zoom`) | Zoom tem plaquinhas XI–XVIII; a cena não tem. | Baixa (opcional) |
| 12 | Herbário, tampa dos carretéis | Detalhes pequenos na cena (plantas e símbolos genéricos); o zoom é o que vale para o puzzle. | Sem prompt |
| — | Relógio da estação, parede dos relógios, pêndulo, balança, frasco, vestido, dechado, manto, cordas, mineiro, parede dos milagres 1899, cortina, menina | **Batem.** | — |

## Texto sobre as imagens

- **Tabela de sinais:** as linhas pintadas cortavam as letras ao meio. **Corrigido no código:** cada linha de texto agora se apoia numa linha da pauta (`TABELA_RULES` em `logic_cap4.gd`, modo `rules` em `zoom_panel.gd`). Conferido em português e japonês. Se o 153 entrar, as linhas são medidas de novo.
- **Livro de Batismos e Livro de Tombo:** o texto é inclinado com a página, mas cruza a pauta pintada, que tem outro espaçamento. Os prompts 154 e 155 pedem páginas **sem pauta**, o que resolve sem mexer no texto.
- **Livro de Tombo:** letra pequena (pendência antiga). Com o 155 em página lisa, dá para aumentar a área do texto.
- **Viga:** o rótulo "Meio" encosta na corda do meio. Menor; fica para quando entrar o 158.
- Demais textos (herbário, registro, molde, dechado, manto, bilhete das cordas, relógios, batismo) estão dentro do papel e legíveis.

---

Estilo base usado em todos: *Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette.* Amarelo só no peito do bem-te-vi (nenhum destes leva amarelo). Saída 1920×1080, 16:9, sangrando até a borda.

### 146. `coroa_zoom.jpg` — arranjo fúnebre igual ao da cena, com a medalha · Zoom · 1920×1080, 16:9

Anexe: `ref146_coroa_cena.jpg` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, 1924 Brazilian wake. Close-up of the same standing funeral flower spray as in the attached image: a tall, roughly oval arrangement of lilies, carnations and roses with dark palm and fern leaves, standing on a thin wooden easel against a stained cream plaster wall. A wide cream satin ribbon crosses the arrangement diagonally from upper right to lower left, exactly as in the attached image. On the ribbon, in elegant dark brown serif lettering, two lines: "Saudades eternas" and below it "Ester, Augusto e Celeste". Pinned among the flowers on the left, a small oval silver medal with a tower engraved on it, hanging from a short ribbon. The spray fills about 75% of the frame height, centered. Soft side light, quiet and mournful. No cross, no table, no candles, no people. No other text. Full-bleed: no frame, no border, no paper margin, no vignette. 16:9, 1920x1080.
```

### 147. `coroa_zoom_sem_medalha.jpg` · Zoom · 1920×1080, 16:9

Anexe: o resultado do 146 (imagem a editar).

```
Edit the attached image. Remove only the small oval silver medal and its short ribbon from among the flowers, and fill that spot with the same flowers and leaves around it. Keep everything else exactly the same: the arrangement, the easel, the wall, the light and the ribbon text "Saudades eternas / Ester, Augusto e Celeste" letter by letter. 16:9, 1920x1080.
```

### 148. `coroa_zoom_en.jpg` · Zoom · 1920×1080, 16:9

Anexe: o resultado do 146 (imagem a editar).

```
Edit the attached image. Change only the lettering on the satin ribbon to two lines in the same dark brown serif style, size and position: "Forever missed" and below it "Ester, Augusto and Celeste". Keep everything else exactly the same, including the silver medal. 16:9, 1920x1080.
```

### 149. `coroa_zoom_sem_medalha_en.jpg` · Zoom · 1920×1080, 16:9

Anexe: o resultado do 147 (imagem a editar).

```
Edit the attached image. Change only the lettering on the satin ribbon to two lines in the same dark brown serif style, size and position: "Forever missed" and below it "Ester, Augusto and Celeste". Keep everything else exactly the same. 16:9, 1920x1080.
```

### 150. `caixao_zoom.jpg` — fecho do caixão igual ao da cena · Zoom · 1920×1080, 16:9

Anexe: `base_caixao_zoom.jpg` (imagem a editar) e `ref150_caixao_cena.jpg` (referência).

```
Edit the first attached image. Replace the rectangular brass plate with the ornate brass keyhole escutcheon seen on the coffin in the second image (scrolled baroque shape with a leaf crest on top and a keyhole), large and centered on the dark coffin wood. Directly below the escutcheon, set into the wood in a horizontal row, keep three small round brass-rimmed recesses with a tower, a crutch and a rising sun engraved inside, the same as in the first image. Keep the dark wood grain, the lid edge at the top and the lighting. Sepia ink lines with soft watercolor wash, muted brown and charcoal palette. No text. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 151. `molde_zoom_1899.jpg` — molde igual ao da cena · Zoom · 1920×1080, 16:9

Anexe: `ref151_molde_cena.jpg` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, 1899. Close-up of the same brown kraft sewing pattern sheet as in the attached image, pinned to a damask wallpaper with many small dressmaker pins. Seen up close: the sheet fills the whole width of the frame and runs off the top and bottom edges. On the left half, the pencil drawing of a small girl's dress with a round collar, puffed short sleeves, gathered skirt and dashed seam lines, as in the attached image. On the right half, a long blank strip of lighter paper pinned over the sheet, completely empty, ready for handwriting. No writing, no letters, no numbers, no measuring tape. Soft light. Full-bleed: no frame, no border, no margin, no vignette. 16:9, 1920x1080.
```

### 152. `tabua_zoom_1899.jpg` — tábua votiva igual à da cena · Zoom · 1920×1080, 16:9

Anexe: `ref152_tabua_cena.jpg` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, 1899 Brazilian folk ex-voto. Close-up of the same small framed votive painting as in the attached image, upright, in a thin dark wooden frame hanging from a nail, filling the full height of the frame and centered, with the plain wall on both sides. Inside, the same naive scene: on the left a bearded miner in a hat with a lamp, kneeling on one knee on a hillside with his hands together; on the right a small girl in a simple dress, praying; above them, in soft clouds, a female saint with a halo holding a small tower. At the bottom of the painting, a plain blank cream band for a caption, completely empty. No writing, no letters, no numbers. Full-bleed: no extra border, no margin, no vignette. 16:9, 1920x1080.
```

### 153. `tabela_zoom_1899.jpg` — tabela de sinais em pé · Zoom · 1920×1080, 16:9

Anexe: `ref153_tabela_cena.jpg` (referência).

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, 1899. Close-up of the same tall sheet of ruled cream paper as in the attached image, nailed to a wall of dark vertical wooden planks with small round nails at the corners. Seen up close: the sheet is upright (portrait), takes about 60% of the frame width, centered; its top edge with the two nails is visible and the lower part of the sheet runs off the bottom of the frame. About 12 evenly spaced thin horizontal ruled lines across the paper. Warm, dim candle light. No writing, no letters, no numbers. Full-bleed: no frame, no border, no margin, no vignette. 16:9, 1920x1080.
```

### 154. `batismo_zoom.jpg` — luz e cômoda da cena, páginas lisas · Zoom · 1920×1080, 16:9

Anexe: `base_batismo_zoom.jpg` (imagem a editar) e `ref154_batismo_cena.jpg` (referência).

```
Edit the first attached image. Keep the open book, its position, size, angle and the small holy card exactly as they are. Change only: (1) the background wall and the furniture under the book to the warm wooden chest of drawers and warm plaster wall of the second image, lit by a candle, in sepia and warm brown tones, no blue or grey; (2) the pages become plain aged cream paper with no ruled lines. No writing on the pages, no letters, no numbers. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 155. `tombo_zoom.jpg` — sépia, estante da cena, páginas lisas · Zoom · 1920×1080, 16:9

Anexe: `base_tombo_zoom.jpg` (imagem a editar) e `ref155_tombo_cena.jpg` (referência).

```
Edit the first attached image. Keep the open book, its position, size and angle, and the open brass clasp hanging below it exactly as they are. Change only: (1) the colors to warm sepia, brown and charcoal like the second image, removing all blue; (2) the lectern under the book to the same rough slanted wooden lectern of the second image; (3) the pages become plain aged cream paper with no ruled lines. No writing on the pages, no letters, no numbers. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 156. `parede_zoom_1924.jpg` — tirar a névoa azul · Zoom · 1920×1080, 16:9

Anexe: `base_parede_zoom_1924.jpg` (imagem a editar).

```
Edit the attached image. Remove the cold blue mist and blue tint on the right side, so the whole wall has the same warm sepia, cream and brown tones as the left side. Keep every ex-voto, nail, cobweb, rust stain and the little doll exactly where they are. No text. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 157. `registro_zoom_1899.jpg` — menos laranja · Zoom · 1920×1080, 16:9 · Baixa

Anexe: `base_registro_zoom_1899.jpg` (imagem a editar).

```
Edit the attached image. Make the colors calmer and closer to sepia: less orange and less saturation on the table and the light, muted brown, cream and charcoal. Keep the open book, the teacup, the inkwell and the pen exactly where they are, and keep the pages blank. No text. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 158. `viga_zoom.jpg` — viga escura como na cena · Zoom · 1920×1080, 16:9 · Baixa

Anexe: `base_viga_zoom.jpg` (imagem a editar) e `ref158_viga_cena.jpg` (referência).

```
Edit the first attached image. Keep the three bells, their sizes, order (largest on the left, smallest on the right) and positions exactly. Change only the mood to match the second image: dark bell tower interior in charcoal and deep brown, the bells in dark aged bronze without bright spots, and no lit window behind them. No ropes, no text. Full-bleed, no frame, no margin. 16:9, 1920x1080.
```

### 159 e 160. Plaquinhas nos escaninhos da cena · Cena (remendo) · 1920×1080, 16:9 · Opcional

Anexe: `base_bilheteria_1924.jpg` (159) ou `base_bilheteria_1899.jpg` (160), cada um sozinho.

```
Edit the attached image. Change only the wooden pigeonhole shelf on the back wall: add a tiny brass name plate under each of the eight pigeonholes, centered, like small horizontal rectangles, with no readable text. Keep everything else in the image exactly the same, pixel for pixel. 16:9, 1920x1080.
```

---

**Ao receber:** recortar a 16:9 e reduzir a 1920×1080; `tools/ajustar_importacao.py`. 146–149 substituem as quatro imagens da coroa (o texto da fita continua pintado; a faixa do texto no zoom não muda). 150: conferir as áreas dos encaixes (`overlay: "slots"`). 151: remedir o retângulo do texto (`Rect2(1060, 160, 760, 720)` em `logic_cap3.gd`) sobre a faixa lisa. 152: remedir a faixa da legenda. 153: medir de novo `TABELA_RULES` e `TABELA_RECT`. 154 e 155: alinhar à base atual (`tools/alinhar_variante.py`), para `BATISMO_RECTS` e `TOMBO_RECTS` continuarem valendo. 159 e 160 entram como remendos (`ART_PATCHES`), só na área da prateleira.

---

## Ícone das lojas (pedido de 06/12/2026)

Ideia: o ícone é visto em 1 cm de tela, ao lado de dezenas de outros coloridos. O que faz parar o dedo aqui é o **contraste**: um quadro quase todo escuro em sépia e carvão, com um único ponto amarelo vivo (o peito do bem-te-vi), mais um detalhe estranho que levanta uma pergunta. O pássaro olha direto para quem vê ("o pássaro viu tudo").

**161 gera 4 propostas numa imagem só** (economiza o limite). Você escolhe uma e o **162** gera a escolhida em tamanho final.

### 161. Folha com 4 propostas de ícone · 2048×2048, 1:1

Anexe: `ref161_capa.jpg` (referência de estilo).

```
A 2x2 grid of four separate square app icon concepts for a dark mystery puzzle game, each in its own square with a thin gap of plain dark background between them. Same style in all four as the attached image: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, charcoal and deep brown palette, almost everything dark and desaturated. The ONLY color in each icon is the bright yellow breast of a great kiskadee bird (black head, white eyebrow stripe, yellow belly). Each icon is a bold, simple composition readable at very small size, with one large central subject:
1. top left: close-up of the kiskadee's head and yellow breast, staring straight at the viewer with one intense eye, a faint reflection of a small girl's silhouette in its eye;
2. top right: the kiskadee perched on top of an old round pocket watch stopped at 3:17, cracked glass;
3. bottom left: the kiskadee perched on the corner of an old sepia photograph whose edges are burning away into darkness;
4. bottom right: the kiskadee inside an open antique birdcage, the cage door hanging open, dark empty room behind.
No text, no letters, no numbers other than the watch dial, no logos, no rounded-corner frame, no border, no white background. 1:1, 2048x2048.
```

### 162. `icone_loja.png` — a proposta escolhida, final · 1024×1024, 1:1

Anexe: a folha do 161 (referência). Troque **[N]** pelo número da proposta escolhida.

```
Recreate icon concept number [N] from the attached 2x2 grid as a single, finished square app icon, filling the whole canvas edge to edge. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, charcoal and deep brown palette; the only color is the bright yellow breast of the great kiskadee. Keep the main subject large and centered, with a clear silhouette and strong contrast so it reads at 48 pixels. Keep the important parts inside the central 80% of the canvas, because stores round the corners. No text, no letters, no logos, no frame, no border, no rounded corners, no white background, no vignette to the edges. 1:1, 1024x1024.
```

**Ao receber o 162:** gero a partir dele o ícone do Android (adaptativo, com o pássaro na zona segura), o da web e o de 512 px da Google Play; o da Steam (capsule) é outro formato e fica para depois.
