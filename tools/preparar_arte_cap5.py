# Ferramenta da 0.8.0: monta a arte do Capítulo 5 e das etapas novas do Capítulo 2 a partir
# das imagens recebidas (Nano Banana). Uso: python3 tools/preparar_arte_cap5.py <pasta>
# A pasta tem os arquivos com os nomes de RECEBIDAS (originais guardados em assets_src/cap5/).
#
# O que faz:
#  1. Cenas e zooms: redimensiona para 1920x1080 e grava em assets/art com o nome do jogo.
#  2. Variantes: alinha à cena base (SIFT + afim, como tools/alinhar_variante.py).
#  3. Quadro de chapas da guarita: a base de 1924 veio com o quadro 8 x 5 (prompt A2); as
#     variantes sem tábuas e com a grade aberta recebem esse pedaço da base.
#  4. Relógios do escritório: apaga os ponteiros pintados; o jogo desenha a hora.
#  5. Remendos (assets_src/remendos): o escritório de 1899 sem o carbureto e, no Cap. 2,
#     a tabela de vidros e a bandeja de frascos sobre o balcão atual de 1924 e 1899.
import sys, pathlib, shutil
import cv2, numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
ART = ROOT / "assets/art"
REM = ROOT / "assets_src/remendos"
SRC = pathlib.Path(sys.argv[1])

# nome no jogo: arquivo recebido
CENAS = {
    "bocamina_1924": "1-bocamina_1924_quadro_chapas.png",
    "bocamina_1899": "2-bocamina_1899_quadro_chapas.png",
    "escritorio_1924": "escritorio_1924.jpg",
    "escritorio_1899": "4-escritorio_1899_carbureto_novo.jpg",
    "galeria_1924": "galeria_1924.jpg",
    "galeria_1899": "galeria_1899.jpg",
    "quadro_chapas_zoom_1924": "quadro_chapas_1924.jpg",
    "quadro_chapas_zoom_1899": "quadro_chapas_1899.jpg",
    "regulamento_zoom_1899": "regulamento.jpg",
    "ponto_zoom_1899": "livro_ponto.jpg",
    "paiol_zoom_1899": "livro_paiol.jpg",
    "mapa_zoom_1899": "7-mapa_verdadeiro_zoom_1899.jpg",
    "apolice_zoom": "apolice.jpg",
    "recibo_zoom": "8-recibo_seguro_zoom_1899.jpg",
    "relogio_escritorio_zoom": "9-relogio_escritorio_zoom_1924.jpg",
    "galeria_nova_zoom": "6-galeria_nova_zoom_1924.jpg",
    "fim_mina": "5-fim_mina.jpg",
    "frascos_zoom_1924": "2-bandeja_frascos_zoom_1924.jpg",
    "tabela_vidros_zoom_1899": "10-tabela_vidros_zoom_1899.jpg",
}
# variante: (arquivo recebido, cena base)
VARIANTES = {
    "bocamina_1924_sem_tabuas": ("3-bocamina_1924_sem_tabuas_lacre.jpg", "bocamina_1924"),
    "bocamina_1924_grade_aberta": ("bocamina_1924_grade_aberta.jpg", "bocamina_1924"),
    "escritorio_1924_sem_lamparina": ("escritorio_1924_sem_lamparina.jpg", "escritorio_1924"),
    "galeria_1924_galeria2": ("galeria_1924_galeria2_aberta.jpg", "galeria_1924"),
    "laboratorio_1899": ("laboratorio_1899_limao_pena.jpg", "laboratorio_1899"),
}
# Quadro de chapas da guarita na cena da boca (x, y, w, h), copiado da base para as variantes.
QUADRO_GUARITA = (1560, 300, 180, 300)
# Relógio de parede do escritório: centro e raio do mostrador (medidos na base 1924).
RELOGIOS = {"escritorio_1924": (1227, 228, 58), "escritorio_1924_sem_lamparina": (1227, 228, 58),
            "escritorio_1899": (1228, 230, 58)}
# Remendos: nome: (arquivo editado, cena base, área x, y, w, h)
REMENDOS = {
    "escritorio_1899_sem_carbureto": ("escritorio_1899_sem_carbureto.jpg", "escritorio_1899", (40, 380, 200, 190)),
    "balcao_1924_tabela": ("balcao_1924_tabela_frascos.jpg", "balcao_1924", (1020, 100, 470, 430)),
    "balcao_1924_bandeja": ("balcao_1924_tabela_frascos.jpg", "balcao_1924", (55, 560, 540, 150)),
    "balcao_1899_tabela": ("1-balcao_1899_bandeja_frascos.jpg", "balcao_1899", (1020, 100, 470, 430)),
    "balcao_1899_bandeja": ("1-balcao_1899_bandeja_frascos.jpg", "balcao_1899", (55, 560, 540, 150)),
}
sift = cv2.SIFT_create(6000)


def ler(nome):
    im = cv2.imread(str(SRC / nome))
    if im.shape[1] != 1920:
        im = cv2.resize(im, (1920, 1080), interpolation=cv2.INTER_LANCZOS4)
    return im


def alinhar(var, base):
    gb = cv2.cvtColor(base, cv2.COLOR_BGR2GRAY); gv = cv2.cvtColor(var, cv2.COLOR_BGR2GRAY)
    kb, db = sift.detectAndCompute(gb, None); kv, dv = sift.detectAndCompute(gv, None)
    m = cv2.BFMatcher().knnMatch(dv, db, k=2)
    good = [a for a, b in m if a.distance < 0.7 * b.distance]
    src = np.float32([kv[g.queryIdx].pt for g in good]); dst = np.float32([kb[g.trainIdx].pt for g in good])
    M, inl = cv2.estimateAffine2D(src, dst, ransacReprojThreshold=4)
    err = np.linalg.norm((src[inl.ravel() == 1] @ M[:, :2].T + M[:, 2]) - dst[inl.ravel() == 1], axis=1).mean()
    return cv2.warpAffine(var, M, (1920, 1080), flags=cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE), int(inl.sum()), err


def salvar(nome, im):
    cv2.imwrite(str(ART / f"{nome}.jpg"), im, [cv2.IMWRITE_JPEG_QUALITY, 90])


def apagar_ponteiros(im, cx, cy, r):
    g = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(np.float32)
    yy, xx = np.mgrid[0:g.shape[0], 0:g.shape[1]]
    d = np.hypot(xx - cx, yy - cy)
    ang = (np.degrees(np.arctan2(yy - cy, xx - cx)) + 360) % 30
    # Os traços das horas (no anel de fora, a cada 30 graus) ficam protegidos.
    traco = (d > r * 0.66) & ((ang < 5) | (ang > 25))
    dentro = (d < r * 0.92) & ~traco
    dial = np.median(g[(d > r * 0.3) & (d < r * 0.6)])
    mask = (((g < dial - 35) & dentro) | (d <= 8)).astype(np.uint8) * 255
    mask = cv2.dilate(mask, np.ones((5, 5), np.uint8)) & (~traco * 255).astype(np.uint8)
    return cv2.inpaint(im, mask, 5, cv2.INPAINT_TELEA)


base = {}
for nome, arq in CENAS.items():
    base[nome] = ler(arq)
for nome, (arq, b) in VARIANTES.items():
    if b not in base:
        base[b] = cv2.imread(str(ART / f"{b}.jpg"))
    im, n, err = alinhar(ler(arq), base[b])
    print(f"{nome:32s} pontos={n:4d} erro={err:.2f}")
    if nome.startswith("bocamina_1924"):
        x, y, w, h = QUADRO_GUARITA
        im[y:y + h, x:x + w] = base["bocamina_1924"][y:y + h, x:x + w]
    base[nome] = im
for nome, c in RELOGIOS.items():
    if c:
        base[nome] = apagar_ponteiros(base[nome], *c)
for nome in list(CENAS) + list(VARIANTES):
    salvar(nome, base[nome])

REM.mkdir(exist_ok=True)
for nome, (arq, b, area) in REMENDOS.items():
    alvo = base.get(b)
    if alvo is None:
        alvo = cv2.imread(str(ART / f"{b}.jpg"))
    im, n, err = alinhar(ler(arq), alvo)
    print(f"remendo {nome:24s} pontos={n:4d} erro={err:.2f}")
    if nome == "balcao_1924_bandeja":
        # A cena nova de 1924 veio mais clara: o pedaço recebe a média e o contraste da cena atual (Lab).
        x, y, w, h = area
        a = cv2.cvtColor(im[y:y + h, x:x + w], cv2.COLOR_BGR2LAB).astype(np.float32)
        b = cv2.cvtColor(alvo[y:y + h, x:x + w], cv2.COLOR_BGR2LAB).astype(np.float32)
        for c in range(3):
            a[..., c] = (a[..., c] - a[..., c].mean()) / (a[..., c].std() + 1e-6) * b[..., c].std() + b[..., c].mean()
        im[y:y + h, x:x + w] = cv2.cvtColor(np.clip(a, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR)
    if nome.startswith("balcao_1924_tabela"):
        # Em 1924 a tabela está mofada: menos contraste, puxada para o tom da parede.
        x, y, w, h = area
        pedaco = im[y:y + h, x:x + w].astype(np.float32)
        base_a = alvo[y:y + h, x:x + w].astype(np.float32)
        pedaco *= base_a.mean(axis=(0, 1)) / pedaco.mean(axis=(0, 1))
        parede = cv2.GaussianBlur(base_a, (0, 0), 25)
        im[y:y + h, x:x + w] = np.clip(pedaco * 0.7 + parede * 0.3, 0, 255).astype(np.uint8)
    cv2.imwrite(str(REM / f"{nome}.jpg"), im, [cv2.IMWRITE_JPEG_QUALITY, 92])

guarda = ROOT / "assets_src/cap5"
guarda.mkdir(exist_ok=True)
for f in SRC.iterdir():
    shutil.copy(f, guarda / f.name)
