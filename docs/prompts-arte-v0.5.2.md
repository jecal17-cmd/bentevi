# BENTEVI — prompts da 0.5.2: relógios iguais à cena

Os zooms de relógio não batiam com as cenas: modelos, numerais e posições diferentes. A parede dos cinco relógios já foi corrigida no código (o zoom agora é um recorte da própria cena). Faltam o relógio de pêndulo e o relógio da plataforma, que precisam de imagem nova.

**Como usar:** anexe no Nano Banana a imagem de referência indicada (vai junto com este arquivo, na pasta `referencias/`) e cole o prompt. A referência é um recorte da cena do jogo; assim o relógio sai do mesmo modelo.

---

### 55. `pendulo_zoom.jpg` — mostrador do relógio de pêndulo · 1024×1024, 1:1

Referência: `ref_pendulo.jpg` (recorte do relógio de pêndulo da parede, já sem ponteiros).

```
Use the attached image as the exact reference for the clock: the same tall pendulum clock, the same round cream dial with the same Arabic numerals 1 to 12 in the same hand-lettered style, the same faint crescent-moon shape on the dial and the same dark carved wooden frame around it. Draw a straight-on close-up of this dial: perfectly frontal, perfectly round, centered, the ring of numerals filling about 85% of the image height, a strip of the dark wooden case visible around it. No hands at all — only a small brass center pin. Two small dark winding holes on the dial, one at the left of center and one at the right, both below the center pin. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, dim candlelight from the left. No yellow, no people, no text other than the numerals 1 to 12, no Roman numerals. Full-bleed: the painting fills the whole canvas edge to edge, no paper margin, no white border, no frame around the picture. Square 1:1, 1024x1024.
```

### 56. `relogio_zoom.jpg` — relógio da plataforma (prólogo) · 1920×1080, 16:9

Referência: `ref_relogio_estacao.jpg` (recorte do relógio da plataforma em 1924).

```
Use the attached image as the exact reference for the clock: the same round railway platform clock hanging from the same black wrought-iron scroll bracket, the same thick dark case, the same cream dial with the same Arabic numerals 1 to 12 in the same style. Draw a close-up of this clock, seen straight-on, centered, the dial filling about 75% of the image height, the top of the iron bracket visible above it and a dusky cloudy sky softly blurred behind. The hands are stopped at 3:17: the short hour hand just past the 3, the long minute hand a little past the 3 as well, at the 17-minute mark. A single small pale feather is tucked under the bottom rim of the case; only its tip has the same warm yellow as a great kiskadee's breast. No bird in the picture. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette. No other yellow, no people, no text other than the numerals 1 to 12, no Roman numerals. Full-bleed: the painting fills the whole canvas edge to edge, no paper margin, no white border, no frame around the picture. 16:9, 1920x1080.
```

### 57 (opcional). `parede_zoom.jpg` — a parede dos cinco relógios, mais nítida · 1920×1080, 16:9

Referência: `ref_parede.jpg` (recorte da parede, já sem ponteiros). Hoje o zoom usa esse recorte ampliado, que fica um pouco borrado. Esta imagem só melhora a nitidez; o jogo funciona sem ela.

```
Edit the attached image. Keep the composition exactly the same: every clock in exactly the same position, size and shape, the same five clock models, the same wallpaper, the same cracks and the same candle at the bottom left. Redraw it with more detail and crisper ink lines, as a close-up illustration. The dials stay without hands — only a small center pin on each. Do not add plaques, labels or any text other than the numerals already on the dials. Hand-drawn 2D illustration, sepia ink lines with soft watercolor wash, muted brown, cream and charcoal palette, dim candlelight from the left. No yellow, no people. Full-bleed: the painting fills the whole canvas edge to edge, no paper margin, no white border, no frame. 16:9, 1920x1080.
```

---

## Ainda pendentes da lista anterior

- **36** `estacao_1924_carruagem.jpg`, **39** `relogios_1924_pendulo_aberto.jpg`, **40** `relogios_1899_sem_chave.jpg` e **44** `balcao_1924_balanca.jpg` (arquivo `prompts-arte-v0.5.0-variantes.md`).
- Nos prompts 39 e 40, os ponteiros pintados são apagados por mim depois (`tools/apagar_ponteiros.py`); não precisa pedir relógio sem ponteiros.
