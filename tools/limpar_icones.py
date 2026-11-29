# Ferramenta da 0.5.3: tira o halo branco ("adesivo de papel") dos ícones do inventário.
# Para cada PNG em assets/art/items: põe sobre branco, segmenta o objeto com o modelo
# isnet-general-use (pacote rembg), fica com a menor das duas transparências, apaga a
# franja clara da borda puxando a cor de dentro do objeto e recorta justo, com 6 px de folga.
# Uso: python3 tools/limpar_icones.py [nomes...]   (sem nomes: todos)
# Papéis e objetos claros (o modelo os confunde com o fundo branco) só perdem a franja.
import sys, pathlib, numpy as np, cv2
from PIL import Image
from rembg import new_session, remove

ITEMS = pathlib.Path(__file__).resolve().parent.parent / "assets/art/items"
session = new_session("isnet-general-use")
# Itens de papel ou muito claros: o modelo os apaga junto com o fundo.
CLAROS = {"atestado_branco", "bilhete_ester", "chave_escrivaninha", "pinca", "receita", "carta", "atestado", "telegrama", "bilhete"}

def limpar(path):
    src = Image.open(path).convert("RGBA")
    w, h = src.size
    big = src.resize((w * 4, h * 4), Image.LANCZOS)
    white = Image.new("RGBA", big.size, (255, 255, 255, 255))
    white.alpha_composite(big)
    rgba = np.asarray(src).astype(np.float32)
    if path.stem in CLAROS:
        mask = np.ones((h, w), np.float32)
    else:
        mask = np.asarray(remove(white.convert("RGB"), session=session, only_mask=True)).astype(np.float32) / 255
        mask = cv2.resize(mask, (w, h), interpolation=cv2.INTER_AREA)
    a = np.minimum(rgba[..., 3] / 255, mask)
    # A borda clara é o papel que sobrou: corta 1 px e suaviza
    a = cv2.erode(a, np.ones((3, 3), np.uint8))
    a = cv2.GaussianBlur(a, (3, 3), 0)
    # Cor da borda vem de dentro do objeto (sem franja branca)
    inner = (cv2.erode((a > 0.97).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0)
    rgb = rgba[..., :3].astype(np.uint8)
    fill = cv2.inpaint(rgb, (~inner).astype(np.uint8) * 255, 4, cv2.INPAINT_TELEA)
    edge = (a > 0.01) & ~inner
    rgb = np.where(edge[..., None], fill, rgb)
    out = np.dstack([rgb, (a * 255).astype(np.uint8)])
    ys, xs = np.where(out[..., 3] > 24)
    pad = 6
    x0, x1 = max(xs.min() - pad, 0), min(xs.max() + pad, w)
    y0, y1 = max(ys.min() - pad, 0), min(ys.max() + pad, h)
    img = Image.fromarray(out[y0:y1, x0:x1], "RGBA")
    s = 256 / max(img.size)
    img = img.resize((round(img.size[0] * s), round(img.size[1] * s)), Image.LANCZOS)
    img.save(path)

names = sys.argv[1:] or [p.stem for p in ITEMS.glob("*.png")]
for n in names:
    limpar(ITEMS / f"{n}.png")
    print("ok", n)
