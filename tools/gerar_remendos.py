# Ferramenta da 0.7.5: recorta "remendos" de arte para mudanças independentes numa cena.
#
# Por quê: na nave de 1924, folheto, apagador, porta, boneca e as peças do mineiro mudam
# em qualquer ordem. Uma imagem inteira por combinação seriam dezenas de imagens. Com
# remendos, cada mudança vem de UMA edição da cena base (só aquela mudança), e o jogo
# desenha por cima da base apenas os pedaços cujas marcas estão ativas.
#
# Como: compara a imagem editada com a base, fica só com o que mudou (dentro da área
# indicada), suaviza a borda e salva um PNG com transparência em assets/art/remendos/.
# Grava as posições em scripts/ui/remendos_pos.gd.
#
# Uso: python3 tools/gerar_remendos.py   (precisa de numpy, scipy e Pillow)
# A imagem editada fica em assets_src/remendos/<nome>.jpg, alinhada à base
# (tools/alinhar_variante.py antes, se a IA mexeu no enquadramento).
import pathlib
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "assets_src/remendos"
ART = ROOT / "assets/art"
OUT = ART / "remendos"
POS = ROOT / "scripts/ui/remendos_pos.gd"

# nome do remendo: (cena base, área onde a mudança pode estar: x, y, largura, altura)
# nome do remendo: (cena base, áreas onde a mudança pode estar: lista de x, y, largura, altura).
# Áreas justas de propósito: a IA às vezes muda mais do que o pedido (0.7.5: a cabeça veio com
# camisa e botas), e só o que está dentro da área entra no remendo.
REMENDOS = {
	"nave_1924_sem_boneca": ("nave_1924", [(445, 335, 95, 225)]),
	"nave_1924_sem_folheto": ("nave_1924", [(100, 760, 700, 320)]),
	# O apagador sem as velas: a edição acendeu as velas do castiçal ao lado.
	"nave_1924_sem_apagador": ("nave_1924", [(850, 280, 110, 400)]),
	"nave_1924_campanario_aberto": ("nave_1924", [(1680, 40, 240, 1040)]),
	"nave_1924_cabeca": ("nave_1924", [(1260, 480, 160, 150)]),
	# Braço: sai da parede (fileira de baixo, à esquerda) e aparece erguido no mineiro.
	"nave_1924_braco": ("nave_1924", [(40, 460, 330, 320), (1365, 460, 170, 230)]),
	# Perna: só a da direita do mineiro (a edição calçou as duas e tirou a bota errada da parede).
	"nave_1924_perna": ("nave_1924", [(1322, 700, 100, 270)]),
	"nave_1924_peito_aberto": ("nave_1924", [(1190, 640, 150, 190)]),
	# Prompt 142: a perna da botina remendada no prego vazio da parede (aparece até ser encaixada).
	"nave_1924_perna_na_parede": ("nave_1924", [(420, 500, 200, 300)]),
	"coro_1924_cabeca_caida": ("coro_1924", [(560, 740, 900, 240)]),
	"coro_1924_tombo_aberto": ("coro_1924", [(1300, 450, 620, 470)]),
}

LIMIAR = 28      # diferença mínima (0-255) para contar como mudança; abaixo é ruído do JPEG
MIN_AREA = 600   # manchas menores que isso são ruído
MARGEM = 10      # px a mais em volta da mudança
SUAVE = 4        # desfoque da borda


def gerar(nome: str, base: str, areas) -> str | None:
	src = SRC / (nome + ".jpg")
	if not src.exists():
		return None
	a = np.asarray(Image.open(ART / (base + ".jpg")).convert("RGB")).astype(int)
	b_img = Image.open(src).convert("RGB")
	if b_img.size != (a.shape[1], a.shape[0]):
		b_img = b_img.resize((a.shape[1], a.shape[0]), Image.LANCZOS)
	b = np.asarray(b_img).astype(int)
	diff = np.abs(a - b).max(axis=2) > LIMIAR
	limite = np.zeros_like(diff)
	for x, y, w, h in areas:
		limite[y:y + h, x:x + w] = True
	diff &= limite
	diff = ndimage.binary_opening(diff, iterations=1)
	lab, n = ndimage.label(ndimage.binary_dilation(diff, iterations=3))
	sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
	keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= MIN_AREA])
	if not keep.any():
		print(f"{nome}: nenhuma mudança encontrada")
		return None
	mask = ndimage.binary_fill_holes(ndimage.binary_dilation(keep, iterations=MARGEM)) & ndimage.binary_dilation(limite, iterations=MARGEM)
	ys, xs = np.where(mask)
	x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
	alpha = Image.fromarray((mask[y0:y1, x0:x1] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(SUAVE))
	rgba = b_img.crop((x0, y0, x1, y1)).convert("RGBA")
	rgba.putalpha(alpha)
	OUT.mkdir(exist_ok=True)
	rgba.save(OUT / (nome + ".png"), optimize=True)
	print(f"{nome}: {x1 - x0}x{y1 - y0} em ({x0}, {y0})")
	return f'\t"{nome}": Vector2({x0}, {y0}),'


linhas = [l for l in (gerar(n, *v) for n, v in REMENDOS.items()) if l]
POS.write_text("extends RefCounted\n## Gerado por tools/gerar_remendos.py: canto superior esquerdo de cada remendo,\n"
	"## em pixels da tela de referência 1920x1080. Não editar à mão.\n\nconst POS := {\n" + "\n".join(linhas) + "\n}\n")
