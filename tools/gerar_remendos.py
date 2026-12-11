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
	# Prompt 142: a IA pôs a perna remendada no lugar do braço com o terço, e não no prego vazio.
	# Recorte só da peça (contorno escuro sobre a parede) e levada para a direita da bota com espora.
	"nave_1924_perna_na_parede": ("nave_1924", [(245, 530, 110, 205)], {"peca": True, "desloca": (412, -30)}),
	"coro_1924_cabeca_caida": ("coro_1924", [(560, 740, 900, 240)]),
	# Cap. 1 (0.7.7): gavetas, aparador, recado, porta e caixão abrem em qualquer ordem.
	"relogios_1924_gaveta_cima": ("relogios_1924", [(0, 600, 640, 158)]),
	"relogios_1924_comoda_aberta": ("relogios_1924", [(0, 760, 640, 220)]),
	"relogios_1924_pendulo_aberto": ("relogios_1924", [(1360, 760, 520, 220)]),
	"espelho_1924_sem_recado": ("espelho_1924", [(700, 560, 300, 140)]),
	"espelho_1924_aparador_aberto": ("espelho_1924", [(440, 640, 840, 300)]),
	"espelho_1924_porta_aberta": ("espelho_1924", [(1290, 60, 560, 900)]),
	"salao_1924_caixao_aberto": ("salao_1924_velas", [(560, 560, 960, 330)]),
	# Cap. 2: a receita pode ficar na bancada depois de abrir a escrivaninha.
	"laboratorio_1924_sem_receita": ("laboratorio_1924", [(1000, 480, 400, 180)]),
	"laboratorio_1924_escrivaninha": ("laboratorio_1924", [(0, 380, 700, 540)]),
	"laboratorio_1924_pilao": ("laboratorio_1924", [(740, 340, 280, 280)]),
	"coro_1924_tombo_aberto": ("coro_1924", [(1300, 450, 620, 470)]),
	# 0.8.0 (tools/preparar_arte_cap5.py prepara as edições alinhadas).
	"escritorio_1899_sem_carbureto": ("escritorio_1899", [(40, 380, 200, 190)]),
	# Cap. 2: tabela de vidros e bandeja de frascos sobre o balcão atual (a cena nova veio com outro tom).
	"balcao_1924_tabela": ("balcao_1924", [(1035, 112, 425, 400)]),
	"balcao_1924_bandeja": ("balcao_1924", [(55, 560, 540, 150)]),
	"balcao_1899_tabela": ("balcao_1899", [(1035, 112, 425, 400)]),
	"balcao_1899_bandeja": ("balcao_1899", [(55, 560, 540, 150)]),
	# 0.9.1. Epílogo: a caixa de lata, o portão e a gaiola abrem em qualquer ordem (edições do Gemini).
	"cocheira_1924_caixa_aberta": ("cocheira_1924", [(820, 615, 270, 225)]),
	# Portão aberto: inclui o chão, para sumir a sombra das grades do portão fechado.
	"cocheira_1924_portao_aberto": ("cocheira_1924", [(1370, 425, 470, 465)]),
	"poco_1924_gaiola_aberta": ("poco_1924_gaiola_baixa", [(975, 650, 265, 215)]),
}

LIMIAR = 28      # diferença mínima (0-255) para contar como mudança; abaixo é ruído do JPEG
MIN_AREA = 600   # manchas menores que isso são ruído
MARGEM = 10      # px a mais em volta da mudança
SUAVE = 4        # desfoque da borda


def recortar_peca(nome: str, areas, opcoes) -> str | None:
	"""Recorta uma peça desenhada sobre parede lisa e a desenha em outro lugar.

	Serve quando a IA pôs a peça no lugar errado: a máscara vem do contraste com a parede
	(não da diferença com a base), e "desloca" muda a posição.
	"""
	src = SRC / (nome + ".jpg")
	if not src.exists():
		return None
	img = Image.open(src).convert("RGB")
	x, y, w, h = areas[0]
	crop = img.crop((x, y, x + w, y + h))
	lum = np.asarray(crop.convert("L")).astype(int)
	fundo = np.median(np.concatenate([lum[:, :4].ravel(), lum[:, -4:].ravel()]))
	m = lum < fundo - 18
	m = ndimage.binary_closing(m, iterations=3)
	m = ndimage.binary_fill_holes(m)
	lab, n = ndimage.label(m)
	if n == 0:
		print(f"{nome}: peça não encontrada")
		return None
	sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
	m = lab == (int(np.argmax(sizes)) + 1)
	# Sem margem: a parede de origem é mais clara que a de destino e faria um halo.
	m = ndimage.binary_erosion(m, iterations=1)
	alpha = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
	rgba = crop.convert("RGBA")
	rgba.putalpha(alpha)
	OUT.mkdir(exist_ok=True)
	rgba.save(OUT / (nome + ".png"), optimize=True)
	dx, dy = opcoes.get("desloca", (0, 0))
	print(f"{nome}: peça {w}x{h} levada para ({x + dx}, {y + dy})")
	return f'\t"{nome}": Vector2({x + dx}, {y + dy}),'


def gerar(nome: str, base: str, areas, opcoes=None) -> str | None:
	if opcoes and opcoes.get("peca"):
		return recortar_peca(nome, areas, opcoes)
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
