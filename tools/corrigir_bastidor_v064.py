# Ajustes das cenas do bastidor na 0.6.4. Uso: python3 tools/corrigir_bastidor_v064.py
#
# Entradas em assets_src/v064/: a cena nova do Nano Banana (prompt 87, já em 1920x1080)
# e, em antigos/, as cenas da 0.6.3 (base para o baú aberto e para a cena de 1899).
#
# Por que montar em código em vez de pedir outra imagem: o Nano Banana manteve o dechado
# com duas colunas (10 motivos) mesmo pedindo uma, e escreveu rabiscos no lugar dos nomes.
# O puzzle depende de 7 motivos numa coluna, iguais ao zoom; os nomes da cena precisam ser
# os mesmos do zoom. Então:
#   1. alinha a cena nova à antiga (áreas de toque no mesmo lugar);
#   2. apaga os rabiscos do manto e escreve os 31 nomes, na mesma grade do zoom (4 x 8),
#      com as letras do recado em amarelo;
#   3. monta o dechado a partir do zoom (dechado_zoom_1899): em 1899 com etiquetas e o
#      pássaro amarelo; em 1924 desbotado, só com os alfinetes;
#   4. o baú aberto é a cena nova com o baú aberto da versão antiga colado por cima.
import pathlib
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
ART = ROOT / "assets/art"
SRC = ROOT / "assets_src/v064"
OLD = SRC / "antigos"
FONT = str(ROOT / "assets/fonts/CrimsonText-Italic.ttf")

## Linho do quadro do dechado nas cenas (1920x1080), medido pela borda escura da moldura.
SAMPLER_INNER = (165, 162, 341, 451)
## Área dos nomes dentro da barra bordada do manto, acima da agulha.
MANTLE_TEXT = (752, 298, 1248, 566)
## Mesma cor de linha amarela do zoom (zoom_panel.gd, THREAD_YELLOW).
THREAD_YELLOW = (214, 160, 38)
INK = (52, 32, 20)
MINERS_FIRST = ["José", "Benedito", "Antônio", "Sebastião", "Joaquim", "Raimundo", "Francisco", "Manoel",
                "Luiz", "Pedro", "João", "Geraldo", "Cícero", "Domingos", "Tomás", "Vicente",
                "Expedito", "Olímpio", "Severino", "Belmiro", "Lázaro", "Inácio", "Zacarias", "Firmino",
                "Bernardino", "Agenor", "Hilário", "Teodoro", "Valdomiro", "Arlindo", "Cândido"]
MESSAGE = "sobamesa"


def read(p):
    return cv2.imread(str(p))


def align(img, base):
    # Mede só o que não mudou (fora do manto e do dechado).
    sift = cv2.SIFT_create(6000)
    gb, gv = (cv2.cvtColor(x, cv2.COLOR_BGR2GRAY) for x in (base, img))
    mask = np.full(gb.shape, 255, np.uint8)
    mask[100:760, 560:1440] = 0
    mask[100:540, 110:420] = 0
    kb, db = sift.detectAndCompute(gb, mask)
    kv, dv = sift.detectAndCompute(gv, mask)
    good = [a for a, b in cv2.BFMatcher().knnMatch(dv, db, k=2) if a.distance < 0.7 * b.distance]
    src = np.float32([kv[g.queryIdx].pt for g in good])
    dst = np.float32([kb[g.trainIdx].pt for g in good])
    m, _ = cv2.estimateAffine2D(src, dst, ransacReprojThreshold=4)
    return cv2.warpAffine(img, m, (1920, 1080), flags=cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE)


def marks():
    result, start = {}, 0
    for letter in MESSAGE:
        for n in range(start, len(MINERS_FIRST)):
            at = MINERS_FIRST[n].lower().find(letter)
            if at >= 0:
                result[n] = at
                start = n + 1
                break
    return result


def redo_mantle(img):
    x0, y0, x1, y1 = MANTLE_TEXT
    # Apaga a tinta: tudo que é bem mais escuro que o linho em volta.
    g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.int16)
    bg = cv2.medianBlur(g.astype(np.uint8), 31).astype(np.int16)
    ink = np.zeros(g.shape, np.uint8)
    ink[y0 - 10:y1, x0 - 6:x1 + 6] = ((bg - g) > 14)[y0 - 10:y1, x0 - 6:x1 + 6]
    ink = cv2.dilate(ink, np.ones((5, 5), np.uint8))
    out = cv2.inpaint(img, ink * 255, 6, cv2.INPAINT_TELEA)
    # Os nomes, em 4 colunas por 8 linhas, como o jogo desenha no zoom (coluna por coluna).
    k = 4
    w, h = (x1 - x0) * k, (y1 - y0) * k
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cols, rows = 4, 8
    cw, ch = w / cols, h / rows
    fs = int(min(ch * 0.62, cw * 0.2))
    font = ImageFont.truetype(FONT, fs)
    mk = marks()
    for i, name in enumerate(MINERS_FIRST):
        col, row = i // rows, i % rows
        width = sum(font.getlength(c) for c in name)
        x = cw * col + (cw - width) / 2
        y = ch * (row + 0.5) - fs * 0.55
        for c_i, c in enumerate(name):
            color = THREAD_YELLOW if mk.get(i) == c_i else INK
            d.text((x, y), c, font=font, fill=color + (225,))
            x += font.getlength(c)
    layer = layer.resize(((x1 - x0), (y1 - y0)), Image.LANCZOS)
    base = Image.fromarray(cv2.cvtColor(out, cv2.COLOR_BGR2RGB)).convert("RGBA")
    base.alpha_composite(layer, (x0, y0))
    return cv2.cvtColor(np.asarray(base.convert("RGB")), cv2.COLOR_RGB2BGR)


def sampler_card(era):
    # Monta o linho do dechado em escala do zoom e reduz no fim (bordas mais suaves).
    z = read(ART / "dechado_zoom_1899.jpg")
    W, H, shift = 571, 929, 71
    # Fundo: o linho limpo entre os motivos e as etiquetas (mesma luz das faixas coladas).
    linen = z[shift:shift + H, 822:942]
    card = np.concatenate([linen, linen[:, ::-1]] * 3, axis=1)[:, :W].copy()

    def paste(sx0, sx1, dx0):
        strip = z[shift:shift + H, sx0:sx1].astype(np.float32)
        a = np.ones(strip.shape[:2], np.float32)
        f = 14
        ramp = np.linspace(0, 1, f)
        a[:, :f] *= ramp
        a[:, -f:] *= ramp[::-1]
        dst = card[:, dx0:dx0 + strip.shape[1]].astype(np.float32)
        card[:, dx0:dx0 + strip.shape[1]] = (strip * a[..., None] + dst * (1 - a[..., None])).astype(np.uint8)

    paste(640, 820, 15)
    if era == 1899:
        paste(945, 1272, 220)
    else:
        # As etiquetas sumiram; ficou só o alfinete de cada uma.
        for i in range(7):
            c = (250, int(182.5 + 119.5 * i - shift))
            cv2.circle(card, c, 9, (70, 78, 92), -1, cv2.LINE_AA)
            cv2.circle(card, (c[0] - 3, c[1] - 3), 3, (170, 180, 190), -1, cv2.LINE_AA)
        gray = cv2.cvtColor(card, cv2.COLOR_BGR2GRAY)
        card = cv2.cvtColor(gray, cv2.COLOR_GRAY2BGR)
    return card


def put_sampler(img, era):
    x0, y0, x1, y1 = SAMPLER_INNER
    w, h = x1 - x0, y1 - y0
    card = cv2.resize(sampler_card(era), (w, h), interpolation=cv2.INTER_AREA).astype(np.float32)
    # Luz e cor do linho original (sombra da moldura, poeira): mapa bem desfocado,
    # grande o bastante para apagar os motivos antigos.
    region = img[y0:y1, x0:x1].astype(np.float32)
    bright = cv2.dilate(region, np.ones((15, 15), np.uint8))
    illum = cv2.GaussianBlur(bright, (0, 0), 18) * 0.97
    # O cartão também é achatado pela própria luz: as faixas copiadas do zoom e o linho
    # repetido têm tons um pouco diferentes, e isso aparecia como listras verticais.
    own = cv2.GaussianBlur(cv2.dilate(card, np.ones((15, 15), np.uint8)), (0, 0), 18)
    out = np.clip(card / np.maximum(own, 1) * illum, 0, 255)
    a = np.ones((h, w), np.float32)
    f = 3
    ramp = np.linspace(0, 1, f)
    a[:, :f] *= ramp
    a[:, -f:] *= ramp[::-1]
    a[:f, :] *= ramp[:, None]
    a[-f:, :] *= ramp[::-1, None]
    img[y0:y1, x0:x1] = (out * a[..., None] + region * (1 - a[..., None])).astype(np.uint8)
    return img


def remove_outside_tags(img99, ref24):
    # Em 1899 as etiquetas antigas penduravam para fora do quadro. O mesmo trecho de parede
    # e moldura vem da cena de 1924 (mesmo enquadramento), com a cor de 1899.
    x0, y0, x1, y1 = 318, 150, 460, 492
    a = img99[y0:y1, x0:x1].astype(np.float32)
    b = ref24[y0:y1, x0:x1].astype(np.float32)
    ring = np.ones(a.shape[:2], bool)
    ring[8:-8, 8:-8] = False
    gain = a[ring].mean(0) / np.maximum(b[ring].mean(0), 1)
    b = np.clip(b * gain, 0, 255)
    alpha = np.ones(a.shape[:2], np.float32)
    f = 24
    ramp = np.linspace(0, 1, f)
    alpha[:, -f:] *= ramp[::-1]
    alpha[:f, :] *= ramp[:, None]
    alpha[-f:, :] *= ramp[::-1, None]
    img99[y0:y1, x0:x1] = (b * alpha[..., None] + a * (1 - alpha[..., None])).astype(np.uint8)
    return img99


def open_trunk(base24):
    old24, oldopen = read(OLD / "bastidor_1924.jpg"), read(OLD / "bastidor_1924_bau_aberto.jpg")
    diff = cv2.absdiff(cv2.GaussianBlur(old24, (9, 9), 0), cv2.GaussianBlur(oldopen, (9, 9), 0)).max(axis=2)
    m = np.zeros(diff.shape, np.uint8)
    m[560:1080, 0:620] = (diff > 26)[560:1080, 0:620]
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((31, 31), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    keep = np.zeros_like(m)
    for i in range(1, n):
        if st[i, cv2.CC_STAT_AREA] > 4000:
            keep[lab == i] = 1
    # Preenche os buracos (forro da tampa com o mesmo tom da parede não aparecia na diferença).
    cs, _ = cv2.findContours(keep, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    keep = cv2.drawContours(np.zeros_like(keep), cs, -1, 1, -1)
    keep = cv2.dilate(keep, np.ones((15, 15), np.uint8))
    a = cv2.GaussianBlur(keep.astype(np.float32), (0, 0), 5)
    # A gaiola fica atrás da tampa: só some o que estiver fora dela (à esquerda e acima).
    a[:760, :40] = 0
    a[:612, :130] = 0
    a = a[..., None]
    return (oldopen * a + base24 * (1 - a)).astype(np.uint8)


if __name__ == "__main__":
    old24 = read(OLD / "bastidor_1924.jpg")
    new24 = align(read(SRC / "bastidor_1924_novo.jpg"), old24)
    new24 = redo_mantle(new24)
    new24 = put_sampler(new24, 1924)
    cv2.imwrite(str(ART / "bastidor_1924.jpg"), new24, [cv2.IMWRITE_JPEG_QUALITY, 92])
    cv2.imwrite(str(ART / "bastidor_1924_bau_aberto.jpg"), open_trunk(new24), [cv2.IMWRITE_JPEG_QUALITY, 92])
    s99 = remove_outside_tags(read(OLD / "bastidor_1899.jpg"), new24)
    cv2.imwrite(str(ART / "bastidor_1899.jpg"), put_sampler(s99, 1899), [cv2.IMWRITE_JPEG_QUALITY, 92])
    print("ok: bastidor_1924, bastidor_1924_bau_aberto, bastidor_1899")
