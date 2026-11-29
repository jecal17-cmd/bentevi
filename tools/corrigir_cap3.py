# Correções pontuais da arte do Cap. 3 (0.6.1), aplicadas sobre as imagens já alinhadas:
#  - bastidor_1899: o Nano Banana bordou "J" no lencinho; o roteiro pede "L" (Lúcia).
#  - costura_1899: carretéis vermelho, verde e azul na caixa; a paleta só admite sépia + amarelo.
import cv2, numpy as np, pathlib
from PIL import Image, ImageDraw, ImageFont
ROOT = pathlib.Path(__file__).resolve().parent.parent
ART = ROOT / "assets/art"

# 1. Lencinho: apaga a letra (pixels dourados) e borda um L em itálico, na mesma cor.
p = ART / "bastidor_1899.jpg"
img = cv2.imread(str(p))
x, y, w, h = 1100, 270, 80, 95
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
mask = np.zeros(img.shape[:2], np.uint8)
roi = hsv[y:y + h, x:x + w]
mask[y:y + h, x:x + w] = ((roi[..., 1] > 45) & (roi[..., 0] >= 10) & (roi[..., 0] <= 35)).astype(np.uint8) * 255
mask = cv2.dilate(mask, np.ones((5, 5), np.uint8))
img = cv2.inpaint(img, mask, 6, cv2.INPAINT_TELEA)
pil = Image.fromarray(cv2.cvtColor(img, cv2.COLOR_BGR2RGB))
font = ImageFont.truetype(str(ROOT / "assets/fonts/CrimsonText-Italic.ttf"), 64)
ImageDraw.Draw(pil).text((1122, 278), "L", font=font, fill=(200, 160, 80))
pil.save(p, quality=90)

# 2. Carretéis da caixa: tira a cor de tudo que não for sépia ou amarelo.
p = ART / "costura_1899.jpg"
img = cv2.imread(str(p))
x, y, w, h = 1235, 455, 255, 55
hsv = cv2.cvtColor(img[y:y + h, x:x + w], cv2.COLOR_BGR2HSV).astype(np.int16)
off = (hsv[..., 0] < 8) | (hsv[..., 0] > 26)
hsv[..., 0] = np.where(off, 18, hsv[..., 0])
hsv[..., 1] = np.where(off, np.minimum(hsv[..., 1], 40), hsv[..., 1])
img[y:y + h, x:x + w] = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR)
cv2.imwrite(str(p), img, [cv2.IMWRITE_JPEG_QUALITY, 90])
print("ok")
