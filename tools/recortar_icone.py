# Recorta os ícones do inventário (0.5.4). Uso: python3 tools/recortar_icone.py [nomes...]
#
# Com fonte (assets_src/items/<nome>.jpg, gerada no Nano Banana sobre fundo branco):
#   1. o modelo isnet (pacote rembg) separa o objeto do fundo, inclusive os buracos
#      internos (argola de chave, furo do bilhete);
#   2. papel claro, que o modelo deixa meio transparente, volta a ser opaco: dentro do
#      contorno do objeto, tudo que não tem a cor do fundo fica sólido;
#   3. a sombra (cinza neutro, mais escuro que o papel) é cortada;
#   4. na borda, a cor é "descontaminada" do branco, para não sobrar o halo de adesivo.
# Sem fonte (ícones da 0.3, só o PNG): os buracos de transparência dentro do objeto, que
# apareciam como manchas escuras, são preenchidos; buracos de verdade (branco puro) ficam.
import sys, pathlib, numpy as np, cv2
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "assets_src/items"
OUT = ROOT / "assets/art/items"
SIZE = 256
_session = None


def _rembg_mask(rgb):
    global _session
    from rembg import new_session, remove
    if _session is None:
        _session = new_session("isnet-general-use")
    m = remove(Image.fromarray(rgb), session=_session, only_mask=True)
    return np.asarray(m).astype(np.float32) / 255


def _fill(mask):
    """Preenche o contorno externo de uma máscara binária."""
    cs, _ = cv2.findContours(mask.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    out = np.zeros(mask.shape, np.uint8)
    cv2.drawContours(out, cs, -1, 1, -1)
    return out.astype(bool)


def _plate(rgb, fg):
    """Cor do fundo em cada ponto (o papel branco tem vinheta e textura)."""
    h, w = fg.shape
    small = cv2.resize(rgb, (256, 256), interpolation=cv2.INTER_AREA)
    ms = cv2.resize(cv2.dilate(fg.astype(np.uint8) * 255, np.ones((31, 31), np.uint8)), (256, 256), interpolation=cv2.INTER_NEAREST)
    p = cv2.inpaint(small, ms, 9, cv2.INPAINT_TELEA)
    return cv2.GaussianBlur(cv2.resize(p, (w, h), interpolation=cv2.INTER_CUBIC), (0, 0), 6).astype(np.float32)


## Papéis: a cor do papel é quase a do fundo, então o recorte vem do contorno desenhado.
DOCS = {"atestado", "atestado_branco", "atestados", "bilhete", "bilhete_ester", "carta", "receita", "telegrama"}
## Papéis com furo de verdade (o furo do bilhete de trem).
DOC_HOLES = {"bilhete"}
## Papéis cuja sombra o modelo confunde com o objeto (o pano da carta).
SOFT_SHADOW = {"carta": 70, "bilhete_ester": 130}  # limiar do traço a tinta


def from_source(path):
    rgb = np.asarray(Image.open(path).convert("RGB"))
    im = rgb.astype(np.float32)
    m = _rembg_mask(rgb)
    plate = _plate(rgb, m > 0.1)
    diff = np.abs(im - plate).max(axis=2)
    if path.stem in DOCS:
        ratio = im / np.maximum(plate, 1)
        lum = ratio.mean(axis=2)
        chroma = np.abs(ratio - lum[..., None]).max(axis=2)
        # Sombra: cinza neutro, mais escura que o papel e fora do contorno a tinta.
        shadow = (chroma < 0.03) & (lum > 0.6) & (lum < 0.975) & ((m < 0.3) | (path.stem in SOFT_SHADOW))
        if path.stem in SOFT_SHADOW:
            # Sombra larga e quente: o objeto é o polígono convexo do traço a tinta
            # (bem mais escuro que a sombra). Serve para papel dobrado e envelope.
            ys, xs = np.where(diff > SOFT_SHADOW[path.stem])
            hull = cv2.convexHull(np.stack([xs, ys], 1).astype(np.int32))
            sil = np.zeros(diff.shape, np.uint8)
            cv2.fillConvexPoly(sil, hull, 1)
            sil = sil.astype(bool)
        else:
            ink = ((diff > 14) & ~shadow) | (m > 0.5)
            sil = _fill(cv2.morphologyEx(ink.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((25, 25), np.uint8)))
        sil = cv2.morphologyEx(sil.astype(np.uint8), cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)).astype(bool)
        if path.stem in DOC_HOLES:
            n, lab, st, _ = cv2.connectedComponentsWithStats(((diff < 5) & sil).astype(np.uint8))
            for i in range(1, n):
                x, y, w, h, area = st[i]
                if 200 < area < 8000 and 0.6 < w / max(h, 1) < 1.6 and area > 0.55 * w * h:
                    sil[lab == i] = False
        a = cv2.GaussianBlur(sil.astype(np.float32), (5, 5), 0)
    else:
        # Objetos: o modelo já separa os buracos; o que ele deixou meio transparente
        # (papel da etiqueta, fita) fica sólido.
        a = np.clip((m - 0.15) / 0.35, 0, 1)
        a = cv2.GaussianBlur(a.astype(np.float32), (3, 3), 0)
    # Descontaminação: tira o branco do fundo das cores da borda.
    aa = np.maximum(a, 1e-3)[..., None]
    clean = np.clip((im - (1 - aa) * plate) / aa, 0, 255)
    rgb_out = np.where((a < 0.98)[..., None], clean, im).astype(np.uint8)
    return np.dstack([rgb_out, (np.clip(a, 0, 1) * 255).astype(np.uint8)])


def from_png(path):
    rgba = np.asarray(Image.open(path).convert("RGBA")).copy()
    a = rgba[..., 3]
    silhouette = _fill(cv2.morphologyEx((a > 30).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)))
    inner = cv2.erode(silhouette.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
    true_hole = (rgba[..., :3].min(axis=2) >= 252) & (a < 25)
    true_hole = cv2.dilate(true_hole.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool) & (a < 120)
    fix = inner & ~true_hole
    rgba[..., 3] = np.where(fix, 255, np.where(true_hole & inner, 0, a))
    return rgba


def save(rgba, name):
    ys, xs = np.where(rgba[..., 3] > 24)
    pad = 6
    h, w = rgba.shape[:2]
    crop = rgba[max(ys.min() - pad, 0):min(ys.max() + pad, h), max(xs.min() - pad, 0):min(xs.max() + pad, w)]
    img = Image.fromarray(crop, "RGBA")
    s = SIZE / max(img.size)
    img.resize((round(img.size[0] * s), round(img.size[1] * s)), Image.LANCZOS).save(OUT / f"{name}.png")


if __name__ == "__main__":
    names = sys.argv[1:] or sorted({p.stem for p in OUT.glob("*.png")} | {p.stem for p in SRC.glob("*.jpg")})
    for n in names:
        src = SRC / f"{n}.jpg"
        if src.exists():
            save(from_source(src), n)
            print("fonte", n)
        else:
            save(from_png(OUT / f"{n}.png"), n)
            print("png  ", n)
