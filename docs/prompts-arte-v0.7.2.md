# BENTEVI — prompts de coerência do Capítulo 4 (0.7.2)

Na 0.7.2 entraram no jogo: a cena 94 (`nave_1924`), os proclamas sem escrita (121), a viga com os sinos na ordem da cena (118), o Livro de Tombo (114), o fim do capítulo (116) e a folha de ícones 7 (117).

**Ficaram de fora:**
- **115, o zoom da cortina.** As botas estão vazias, na frente da cortina, e falta a barra da batina. A grade está na porta do padre. Até chegar o 124, o jogo continua usando um recorte da cena de 1899.
- **119 e 120, a cena do altar em 1899.** Os olhos de prata foram para o prego onde, em 1924, fica a boneca. Isso confunde justamente o puzzle de "o que chegou depois". A tábua votiva continuou colorida nas duas tentativas. Mantive a versão retocada da 0.7.1, com os olhos no mesmo lugar de 1924 e a tábua em sépia.

Os prompts abaixo corrigem o que ainda não bate entre a cena e o zoom. **Uma mudança por prompt.** As referências estão nos arquivos `ref*.jpg` que mandei junto; anexe a que o prompt indicar.

**Ordem:** 122 → 123 (o 123 edita o resultado do 122); 124, 125, 126 e 127 são independentes.

---

### 122. `parede_zoom_1899.jpg` — parede dos milagres, 1899, na ordem da cena — EDITAR 111 · Zoom · 1920×1080, 16:9

Motivo: na cena, a fileira de baixo é menino de cera, par de olhos, casinha e boneca. No zoom, os olhos (numa plaquinha) vêm primeiro. Quem compara cena e zoom vê objetos trocados de lugar.

Anexe: o seu `parede_zoom_1899.jpg` (imagem 111) e `ref122_parede_cena_1924.jpg`.

```
Edit the first attached image (a close-up of a chapel wall with votive offerings). Keep the style, the lighting, the wall and the top row exactly the same (wax head, wax hand, wax leg, tin heart). Change only the bottom row so that it follows the same order as the second attached image, from left to right: the small wax boy, then a pair of small silver votive eyes hanging together from one nail on a thin wire (two separate eyes, no plaque, as in the second image), then the little wooden house, then one empty nail at the end of the row. Same spacing between the four positions as the top row. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm candlelight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 123. `parede_zoom_1924.jpg` — parede dos milagres, 1924, a mesma boneca da cena — EDITAR 122 · Zoom · 1920×1080, 16:9

Motivo: além da ordem, a boneca do zoom 112 é de pano, com rosto costurado. A da cena é de madeira entalhada, de vestido e cabelo comprido. O jogador precisa reconhecer que é a mesma boneca.

Anexe: o resultado do 122 e `ref122_parede_cena_1924.jpg`.

```
Edit the first attached image. Keep every offering exactly where it is, but make it 25 years older: dusty, cracked wax, rusty nails, cobwebs, cold moonlight instead of candlelight. On the empty nail at the end of the bottom row, hang a small carved wooden doll of a girl, identical to the doll in the second attached image: long hair, a simple carved dress, with a single loop of warm yellow thread around its neck — the only yellow in the picture. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 124. `confessionario_zoom_1899.jpg` — zoom da cortina, 1899 · Zoom · 1920×1080, 16:9

Motivo: na cena de 1899, as botas aparecem por baixo da cortina fechada (há alguém lá dentro), e a barra da batina aparece por baixo da porta do padre. No 115, as botas estão vazias, na frente da cortina, sem a batina, e as bordas vieram com margem de papel.

Anexe: `ref124_confessionario_cena_1899.jpg`.

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, eerie and quiet, warm candlelight. Close-up of the lower half of the carved wooden confessional in the attached image, seen straight on, at night in 1899: on the left, the penitent's heavy curtain hangs closed down to the floor, and the toes of a pair of polished black riding boots stick out from under its hem, as if a man is standing behind it; on the right, the priest's narrow closed wooden door with its cross-shaped keyhole, and the hem of a black cassock showing on the floor under the door. Between the two sides, on the carved post, a small square wooden lattice window at head height. Same carved jacaranda wood, curtain fabric and door panels as in the attached image. A feeling that someone is whispering. No people visible, no text, no letters, no numbers. Full-bleed: the painting fills the whole canvas edge to edge — no paper margin, no white border, no torn edges, no vignette, no frame. 16:9, 1920x1080.
```

### 125. `coro_1899.jpg` — campanário, 1899: tabela com linhas, não com grade — EDITAR 98 · Cena · 1920×1080, 16:9

Motivo: na cena, a folha da parede é uma grade de colunas, como uma planilha. No zoom 107 ela tem só linhas pautadas, onde o jogo escreve os sinais.

Anexe: o seu `coro_1899.jpg` (imagem 98).

```
Edit the attached image. Keep everything exactly the same. Change only the sheet of paper nailed to the planks on the left wall: remove the vertical lines of the grid, so the clean cream sheet shows only faint horizontal ruled lines, like lined writing paper, with no writing. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 126. `confessionario_1924_nicho.jpg` — confessionário, a cruz girada e o nicho aberto — EDITAR 104 · Variante · 1920×1080, 16:9

Motivo: o texto diz que a cruz de duas travessas range e gira e que sai um vento frio do nicho. No 105, a cruz continua de pé e o nicho não aparece.

Anexe: o seu `confessionario_1924_portinhola.jpg` (imagem 104).

```
Edit the attached image. Keep everything exactly the same. Change only the carved Cross of Lorraine at the top of the confessional: it is now turned 90 degrees on a pivot at its center, lying sideways, and where its lower part stood there is a small open dark square niche carved into the crest of the booth, empty, with a thin wisp of cold mist drifting out of it. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 127. `fim_capela.jpg` — fim do Capítulo 4: a cruz girada — EDITAR 116 · Cena · 1920×1080, 16:9

Motivo: no 116, a cruz está de pé e o nicho fica numa moldura abaixo dela. A imagem fica no jogo como está; este ajuste só deixa o fim igual ao momento da cena (cruz girada, nicho logo atrás dela).

Anexe: o seu `fim_capela.jpg` (imagem 116) e `ref127_cruz_cena_1924.jpg`.

```
Edit the first attached image. Keep everything exactly the same, including the letter with the yellow stitches, the mist and the candle. Change only the carved Cross of Lorraine above the niche: it is turned 90 degrees on a pivot at its center and now lies sideways across the top of the niche, as if it had just been rotated to open it. Same Cross of Lorraine shape as in the second attached image. Same style: hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No people, no readable text. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

---

## Situação em 03/12/2026, 15h40 (0.7.3)

| Prompt | Situação |
| --- | --- |
| 122 parede 1899 | **Recebido e aprovado**, guardado em `assets_src/cap4_aguardando/`. Só entra junto com o 123: com um zoom novo e o outro velho, os olhos mudariam de lugar entre 1899 e 1924, que é exatamente o que o jogador compara. |
| 123 parede 1924 | **Falta.** Edite o 122 (anexe `ref123_parede_zoom_1899_nova.jpg`) e `ref122_parede_cena_1924.jpg`. |
| 124 cortina | **No jogo.** |
| 125 tabela pautada | **No jogo.** |
| 126 cruz girada na cena | **Falta.** A imagem que chegou (nicho vazio, cruz de pé) foi feita sobre o fim do capítulo, não sobre a cena. Anexe `ref126_confessionario_1924_portinhola.jpg`, a cena inteira. |
| 127 fim com a cruz girada | **No jogo.** |
| Confessionário 1899 com rabiscos amarelos | **Recusado:** amarelo nos proclamas quebra a regra do único acento amarelo. Segue a versão da 0.7.2. |

**Textos em páginas inclinadas:** continuam desenhados pelo jogo (seis idiomas), e não pintados. Desde a 0.7.3 o texto gira junto com o papel: o bilhete das cordas (−22°) e as duas páginas do Livro de Tombo (−12° e −6°). Não é preciso refazer essas imagens.

### 128 (opcional). `tombo_zoom.jpg` — Livro de Tombo visto de cima · Zoom · 1920×1080, 16:9

Só se quiser letra maior no Tombo: com o livro de frente, as páginas ocupam mais da tela e o texto cresce cerca de 1,4×.

```
Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, eerie and quiet. A large leather-bound chronicle book lying open flat, seen straight from directly above, the two pages facing the viewer squarely with no perspective tilt, filling most of the picture; its brass clasp hangs open at the side; the dark wooden top of a lectern shows around the book; moonlight. Both pages are blank cream paper with only faint horizontal ruled lines and wide margins. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```
