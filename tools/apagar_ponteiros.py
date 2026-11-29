# Ferramenta da 0.5.2: apaga os ponteiros pintados nos relógios da parede (cena "relogios"),
# para o jogo desenhar a hora certa de cada época por cima. Uso: python3 apagar_ponteiros.py arquivo.jpg ...
# Centros e raios do mostrador em coordenadas 1920x1080 (iguais em 1924 e 1899).
import sys, cv2, numpy as np
CLOCKS = [(598, 218, 41), (814, 333, 41), (1001, 168, 40), (1017, 453, 40), (1222, 306, 40), (1557, 240, 45)]

def apagar(path):
    im = cv2.imread(path)
    g = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(np.float32)
    mask = np.zeros(g.shape, np.uint8)
    yy, xx = np.mgrid[0:g.shape[0], 0:g.shape[1]]
    for cx, cy, r in CLOCKS:
        d = np.hypot(xx - cx, yy - cy)
        ring = (d > r * 0.25) & (d < r)
        dial = np.median(g[ring])
        # ponteiro = traço bem mais escuro que o mostrador, dentro do anel dos números
        mask |= (((g < dial - 45) & (d <= r)) | (d <= 6)).astype(np.uint8)
    mask = cv2.dilate(mask * 255, np.ones((5, 5), np.uint8))
    out = cv2.inpaint(im, mask, 6, cv2.INPAINT_TELEA)
    cv2.imwrite(path, out, [cv2.IMWRITE_JPEG_QUALITY, 92])

for p in sys.argv[1:]:
    apagar(p)
