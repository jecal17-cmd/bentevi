# BENTEVI — prompts de coerência das cenas (0.7.5)

## Situação (03/12/2026, 19h)

Recebidas e no jogo: 129 a 141. Ajustes feitos ao aplicar:
- **129** (nova base): o mineiro veio com as duas pernas, e a parede veio sem a perna da botina remendada. Na base, o mineiro voltou a ser o de antes (sem a perna). A perna na parede ficou para o **142**.
- **131**: a tampa do apagador ficou na parede, parecendo um sino. Foi apagada em código. As velas acesas por engano ficaram de fora do remendo.
- **133 e 134**: a IA vestiu o mineiro inteiro (camisa e botas). Do 133 entrou só a cabeça; do 134, só o braço e a saída dele da parede.
- **135**: a IA tirou da parede a bota com espora, não a perna remendada. Do 135 entrou só a perna no mineiro.
- **141**: a pauta do zoom novo inclina −5° à esquerda e −6,5° à direita, e o texto acompanha.

**142** recebido e no jogo na 0.7.6. A IA pôs a perna no lugar do braço com o terço. Entrou só a peça, recortada e pendurada à direita da bota com espora; o braço com o terço continua na parede.

### 142. `nave_1924_perna_na_parede` — a perna da botina remendada no prego vazio · Remendo · EDITAR `base142_nave_1924.jpg` · 1920×1080, 16:9

Motivo: o encaixe pede "perna com a botina remendada", mas a parede não tem essa peça. No jogo, ela aparece pendurada até ser encaixada no mineiro.

Anexe: `base142_nave_1924.jpg` (a editar) e `ref133_mineiro_inteiro_1899.jpg` (referência).

```
Edit the first attached image (a small chapel at night in 1924). Keep everything exactly the same, pixel for pixel. Change only one thing: on the left wall, in the lowest row of loose votive pieces, there is an empty nail with a small cobweb between the wax leg with a bare foot and the tall riding boot. Hang on that empty nail one carved wooden leg wearing a worn work boot patched with an X of stitches, the same pale, old, dusty wood as the miner statue in the second attached image, the same size as the other pieces in the row. Do not touch the miner statue or anything else. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

Ao entrar: salvo em `assets_src/remendos/nave_1924_perna_na_parede.jpg` e rodo `tools/gerar_remendos.py`. O jogo já está pronto para ele (`"unless": "perna_posta"` em `ART_PATCHES`).

---

Revisão de coerência visual de todas as cenas (prólogo ao Cap. 4), feita sobre a arte e as capturas da 0.7.4. Do prólogo ao Cap. 3, cada item pego some da arte e cada gaveta ou porta aberta aparece aberta. **Os problemas estão no Capítulo 4.**

## O que muda na forma de montar a cena: remendos

Na nave de 1924, sete coisas mudam em qualquer ordem: o folheto, o apagador, a porta do campanário, a boneca e as três peças do mineiro. Com uma imagem inteira para cada combinação, seriam dezenas de imagens. Desde a 0.7.5, o jogo usa **remendos**:

- cada prompt abaixo edita a **mesma cena base** com **uma única mudança**;
- `tools/gerar_remendos.py` compara a edição com a base e guarda só o pedaço que mudou, com a borda suavizada;
- no jogo, cada pedaço aparece por cima da base quando a marca dele está ativa (`ART_PATCHES` em `hotspots.gd`), e todos se combinam.

Por isso, **edite sempre a cena base indicada, sem encadear**, salvo onde o prompt diz o contrário. O ideal é que **nada fora da mudança se mexa** (luz, enquadramento, cores). Se a IA mudar o enquadramento, eu alinho com `tools/alinhar_variante.py` antes de recortar.

**Onde salvar:** os resultados dos remendos vão para `assets_src/remendos/<nome>.jpg`. As cenas inteiras vão para `assets/art/<nome>.jpg`.

**Arquivos para anexar** (todos mandados na conversa):
- `base*.jpg`: a imagem que está no jogo hoje, a ser editada. Use estes, e não as cópias antigas: algumas cenas receberam retoques em código depois que você as gerou (por exemplo, a cruz em T na porta da nave de 1924).
- `ref*.jpg`: só referência visual, nunca a imagem a editar.
- **Anexe na ordem indicada**: primeiro a imagem a editar, depois a referência. Os prompts falam em "first attached image" e "second attached image".
- Nos prompts 130 a 136, a imagem a editar é o **resultado do 129** gerado por você, que ainda não existe aqui.

**Ordem:**
1. O **129** primeiro: ele vira a nova cena base da nave de 1924.
2. Do **130 ao 136**: edite todos o resultado do 129. A ordem entre eles não importa.
3. Do **137 ao 141**: independentes. O 141 é opcional.

---

### 129. `nave_1924.jpg` — as peças soltas na parede, iguais às opções do encaixe · Cena base · 1920×1080, 16:9

Motivo: o painel "Encaixes do mineiro" oferece três braços (erguendo a picareta, com um terço, mão aberta) e três pernas (botina remendada, pé descalço, bota com espora). A cena mostra só um braço e três pernas lisas, e nenhuma delas tem picareta ou botina.

Anexe: `base129_nave_1924.jpg` (a editar) e `ref133_mineiro_inteiro_1899.jpg` (referência).

```
Edit the first attached image (a small chapel at night in 1924). Keep everything exactly the same: the altar, the headless wooden miner statue, the saint, the candlestick, the door, the pew, the upper two rows of votive offerings on the left wall, the cold moonlight. Change only the lowest row of loose limbs on the left wall, just above the back of the pew: replace them with six smaller loose votive pieces, each hanging from its own nail, side by side in one row with even spacing: first three arms, then three legs. Arm 1: a carved wooden arm, bent and raised, its fist gripping a small miner's pickaxe, same pale wood as the miner statue in the second attached image. Arm 2: a wax arm whose hand holds a rosary. Arm 3: a wax arm ending in an open hand. Leg 1: a carved wooden leg wearing a worn work boot patched with an X of stitches, same pale wood as the miner statue. Leg 2: a wax leg with a bare foot. Leg 3: a wax leg in a tall riding boot with a spur. Old, dusty, cracked, with cobwebs, like the rest of the wall. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 130. `nave_1924_sem_folheto` — o banco sem o folheto · Remendo · EDITAR 129 · 1920×1080, 16:9

Motivo: o folheto da missa de sétimo dia é pego no banco e usado na porta, mas continua pintado no banco até o fim do capítulo.

Anexe: o resultado do 129 (a editar).

```
Edit the attached image. Keep everything exactly the same, pixel for pixel. Change only one thing: remove the small folded paper leaflet lying on the seat of the wooden pew in the lower left, so the seat is bare, dusty wood. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 131. `nave_1924_sem_apagador` — a parede sem o apagador de velas · Remendo · EDITAR 129 · 1920×1080, 16:9

Motivo: o apagador é pego ao lado do castiçal e usado na fechadura, mas continua pendurado na parede.

Anexe: o resultado do 129 (a editar).

```
Edit the attached image. Keep everything exactly the same, pixel for pixel. Change only one thing: remove the long brass candle snuffer (a thin rod with a small bell-shaped cap at the bottom) hanging on the wall to the right of the tall candlestick. Leave only the small empty iron hook on the wall where it hung, and plain wall below it. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 132. `nave_1924_campanario_aberto` — a porta do campanário aberta · Remendo · EDITAR 129 · 1920×1080, 16:9

Motivo: o texto diz "Abro o campanário" e a vista do campanário fica liberada, mas na nave a porta continua fechada. Em 1899 ela aparece aberta, com a escada subindo no escuro.

Anexe: o resultado do 129 (a editar) e `ref132_porta_aberta_1899.jpg` (referência).

```
Edit the first attached image. Keep everything exactly the same, pixel for pixel. Change only the tall wooden door on the far right wall: show it standing open, swung inward into the dark, exactly as the open door in the second attached image, revealing a narrow stone staircase going up into darkness. The painted cross on the door is no longer visible because the door faces the inside. Same door frame, same position, same size. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

Ao entrar: tiro o toque da cruz em T com a porta aberta (`"unless": "campanario_aberto"` em `cruz_tau`).

### 133. `nave_1924_cabeca` — o mineiro com a cabeça · Remendo · EDITAR 129 · 1920×1080, 16:9

Motivo: o mineiro só aparecia inteiro depois das três peças. Encaixar a cabeça e voltar para a cena mostrava o boneco ainda sem cabeça. Com os remendos, cada peça aparece na hora.

Anexe: o resultado do 129 (a editar) e `ref133_mineiro_inteiro_1899.jpg` (referência).

```
Edit the first attached image. Keep everything exactly the same, pixel for pixel, including the missing arm and the missing leg of the wooden miner statue next to the altar. Change only one thing: put a carved wooden head on the statue's empty neck, the same head as the miner in the second attached image: a calm man's face with a miner's helmet with a small round lamp on the front, same pale, old, dusty wood as the body. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 134. `nave_1924_braco` — o braço da picareta sai da parede e vai para o mineiro · Remendo · EDITAR 129 · 1920×1080, 16:9

Anexe: o resultado do 129 (a editar) e `ref133_mineiro_inteiro_1899.jpg` (referência).

```
Edit the first attached image. Keep everything exactly the same, pixel for pixel, including the statue's missing head and missing leg. Change only one thing: the carved wooden arm gripping a small pickaxe, hanging on the left wall in the lowest row, is gone (leave its empty nail), and that same arm is now attached to the wooden miner statue next to the altar, at the shoulder on the right side of the picture, raised high and holding the pickaxe exactly as in the second attached image. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 135. `nave_1924_perna` — a perna da botina remendada sai da parede e vai para o mineiro · Remendo · EDITAR 129 · 1920×1080, 16:9

Anexe: o resultado do 129 (a editar) e `ref133_mineiro_inteiro_1899.jpg` (referência).

```
Edit the first attached image. Keep everything exactly the same, pixel for pixel, including the statue's missing head and missing arm. Change only one thing: the carved wooden leg wearing a work boot patched with an X of stitches, hanging on the left wall in the lowest row, is gone (leave its empty nail), and that same leg is now attached to the wooden miner statue next to the altar, in the empty place of its missing leg (on the right side of the picture), standing on the wooden base, as in the second attached image. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 136. `nave_1924_peito_aberto` — o peito do mineiro aberto e vazio · Remendo · EDITAR 129 · 1920×1080, 16:9

Motivo: com o mineiro montado, uma tampa do peito se solta e a chave sai. Hoje isso vem da arte da 0.7.1, em que o corpo do mineiro é outro (camisa em vez do peito nu, a segunda perna vira um toco) e não bate com a base.

Anexe: o resultado do 129 (a editar).

```
Edit the attached image. Keep everything exactly the same, pixel for pixel, including the statue's missing head, arm and leg. Change only one thing: on the chest of the wooden miner statue next to the altar, a small square wooden lid is open on a tiny hinge, showing a small empty hollow compartment inside the chest. Same pale, old, dusty wood. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold moonlight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

Quando 133 a 136 entrarem, o remendo provisório do mineiro montado (arte da 0.7.1) sai, e `mineiro_montado` passa a usar `nave_1924_peito_aberto`.

---

### 137. `nave_1899.jpg` — um terço no banco, como diz o texto · Cena · EDITAR a cena atual · 1920×1080, 16:9

Motivo: em 1899, o texto do banco diz "Num deles, um terço esquecido", mas a arte mostra um papel dobrado (o mesmo lugar do folheto de 1924). Parece que o folheto já estava lá.

Anexe: `base137_nave_1899.jpg` (a editar).

```
Edit the attached image (the same small chapel in 1899, warm candlelight). Keep everything exactly the same. Change only one thing: replace the folded paper lying on the seat of the wooden pew in the lower left with a forgotten rosary: dark wooden beads and a small cross, loosely coiled on the seat. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm candlelight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 138. `coro_1924_tombo_aberto` — o Livro de Tombo aberto na estante · Remendo · EDITAR `coro_1924.jpg` · 1920×1080, 16:9

Motivo: o fecho do livro é aberto com a chavinha, e o zoom mostra o livro aberto com o fecho pendurado, mas na cena ele continua fechado e trancado.

Anexe: `base138_coro_1924.jpg` (a editar) e `ref138_tombo_aberto_zoom.jpg` (referência).

```
Edit the first attached image (a dark bell tower room in 1924). Keep everything exactly the same, pixel for pixel. Change only one thing: the big old book on the slanted wooden lectern in the lower right is now lying open on the lectern, its two thick yellowed pages showing faint lines of handwriting, and its brass clasp hanging loose and unlocked, as in the second attached image. Same lectern, same position, same lighting. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold gray light. No people, no readable text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 139. `confessionario_1924_nicho.jpg` — a cruz girada, o nicho aberto e uma só sombra · Variante · EDITAR `confessionario_1924_portinhola.jpg` · 1920×1080, 16:9

Motivo (pendente desde a 0.7.2, item 126):
- na cena do nicho, a cruz de duas travessas continua de pé, enquanto o texto e o fim do capítulo a mostram girada;
- o nicho aparece no canto da cimalha, e não atrás da cruz;
- a parede ganhou uma segunda sombra de cruz, e as outras cenas do confessionário têm só uma.

Anexe: `base139_confessionario_1924_portinhola.jpg` (a editar) e `ref139_cruz_girada_fim.jpg` (referência).

```
Edit the first attached image. Keep everything exactly the same, pixel for pixel: the confessional with its open priest's door, the curtain, the chest of drawers with the closed book, the kneeler, the notice on the wall, and the single faint shadow of a double-barred cross on the wall to the left. Change only the carved double-barred cross on top of the confessional: it has turned a quarter turn and now lies on its side, as in the second attached image, uncovering a small dark square niche carved into the crest of the confessional, right behind where the cross stood. A thin wisp of cold air drifts out of the empty niche. The niche is empty. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, cold daylight. No people, no text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 140. `confessionario_1899.jpg` — o Livro de Batismos aberto na cômoda · Cena · EDITAR a cena atual · 1920×1080, 16:9

Motivo: em 1899, o texto da cômoda diz "Em cima, o Livro de Batismos, aberto e seco", mas a arte mostra o livro fechado.

Anexe: `base140_confessionario_1899.jpg` (a editar) e `ref140_livro_batismos_aberto.jpg` (referência).

```
Edit the first attached image (a confessional in a small chapel in 1899, warm candlelight). Keep everything exactly the same. Change only one thing: the big book lying on top of the chest of drawers on the left, next to the candle, is now lying open, showing two pages with faint ruled lines and a few lines of brown handwriting, like the open register in the second attached image. Same position on the chest. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, warm candlelight. No people, no readable text, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

### 141. (opcional) `batismo_zoom.jpg` — o livro em cima da cômoda, não numa mesa com janela · Zoom · EDITAR o zoom atual · 1920×1080, 16:9

Motivo: o livro está na cômoda de gavetas encostada na parede de pedra. No zoom, ele aparece numa mesa de tábuas, sob uma janela. O jogo continua escrevendo o texto nas páginas. Mantenha as páginas e a pauta no mesmo lugar, para o texto continuar alinhado.

Anexe: `base141_batismo_zoom.jpg` (a editar) e `ref141_comoda_1924.jpg` (referência).

```
Edit the first attached image (an open old register book seen from above, with a small holy card of Saint Barbara between the pages). Keep the book, its blank ruled pages, the holy card, the camera angle and the position of everything exactly the same. Change only what is around the book: it now rests on the polished dark wooden top of the chest of drawers from the second attached image, with a bit of its carved edge visible at the bottom, and behind it a cold gray stone wall instead of the window and the plank table. Same cold daylight. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No people, no text on the pages, no letters, no numbers. Full-bleed, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

---

## Corrigido em código nesta versão (sem imagem nova)

- **Livro de Batismos:** o texto agora gira com a pauta de cada página (−5,5° e −3°, medidos nas linhas da arte; `BATISMO_ANGLES` em `logic_cap4.gd`).
- **Remendos:** a boneca pega, o mineiro montado e o pano caído no campanário passaram a ser remendos. A cena da boneca pega e do mineiro montado agora se combina em qualquer ordem. Saiu a imagem `nave_1924_mineiro_sem_boneca` (−1 imagem inteira).
- **Recado de Ester:** a arte da porta aberta não tem o recado. Com a porta aberta, o toque do recado some (`"unless"` nas áreas de toque). Ele é opcional.
