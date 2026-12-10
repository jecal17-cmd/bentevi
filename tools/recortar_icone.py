# Recorta os ícones do inventário a partir das folhas com fundo verde (0.5.5).
# Uso: python3 tools/recortar_icone.py
#
# Cada folha em assets_src/folhas/ tem vários objetos sobre verde puro (#00FF00),
# lidos da esquerda para a direita, de cima para baixo (ordem em FOLHAS).
#   1. transparência pela cor: quanto mais verde que vermelho/azul, mais transparente;
#   2. "despill": tira o reflexo verde da borda e de partes semitransparentes (fumaça, fita);
#   3. cada objeto é separado pelas faixas de verde entre eles (peças soltas do mesmo
#      objeto, como a etiqueta da chave, se juntam pela proximidade);
#   4. recorte justo com folga de 6 px, lado maior com 256 px.
import pathlib, numpy as np, cv2
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "assets_src/folhas"
OUT = ROOT / "assets/art/items"
SIZE = 256
FOLHAS = {
    "folha1_medalhas.jpg": ["medalha_torre", "medalha_muleta", "medalha_sol", "pepita"],
    "folha2_camera_chaves.jpg": ["camera", "chave", "chave_corda", "fosforos"],
    "folha3_objetos.jpg": ["apito", "chave_escrivaninha", "chave_porta", "chavinha", "mao_pilao", "pinca"],
    "folha4_papeis.jpg": ["atestado", "atestado_branco", "atestados", "bilhete",
                          "bilhete_ester", "carta", "receita", "telegrama"],
    # Capítulo 3 (prompt 79 de docs/prompts-arte-v0.6.0.md).
    "folha5_costura.jpg": ["tesoura", "carretel_amarelo", "passagem", "chave_bau", "vestido_menina"],
    # Capítulo 4 (prompt 117 de docs/prompts-arte-v0.7.0.md).
    "folha7_capela.jpg": ["folheto", "apagador", "cabeca", "chave_cruz", "boneca", "chave_fecho", "grade", "carta_coronel"],
    # Capítulo 5 (0.8.0). Nomes com "_" no começo são objetos da folha que não viram ícone.
    "folha8_mina.png": ["pe_de_cabra", "_retalho_liso", "chave_grade", "carbureto", "lamparina", "lamparina_acesa",
                        "_placa", "_chave", "bilhete_tomas", "recibo", "chapa_14", "apolice"],
    "folha9_mina.png": ["chave_mesa", "cartao_14", "retalho"],
    # Capítulo 2, etapas novas (0.8.0): só o bilhete dobrado vira ícone.
    "folha10_botica.png": ["_cartas", "bilhete_jm", "_limao", "_pena", "_frasco", "_tabela"],
}
## Folhas de peças de painel (não ícones): mesma escala para todas as peças da folha,
## para manter o tamanho de uma em relação à outra. Saem em assets/art/<pasta>/.
PECAS = {
    # Balança da botica (prompt 86 de docs/prompts-arte-v0.6.4.md).
    "folha6_balanca.jpg": ("balanca", 0.772, ["travessao", "prato", "frasco",
                                              "peso_1", "peso_2", "peso_5", "peso_10", "peso_20", "peso_50"]),
}
## Excesso de verde (G - max(R, B)) a partir do qual o pixel é fundo puro, e até onde é objeto.
GREEN_BG = 150.0
GREEN_FG = 25.0


def key(rgb):
    im = rgb.astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    excess = g - np.maximum(r, b)
    a = 1 - np.clip((excess - GREEN_FG) / (GREEN_BG - GREEN_FG), 0, 1)
    # Despill: o verde nunca passa do maior dos outros dois canais.
    g2 = np.minimum(g, np.maximum(r, b) * 1.02)
    # Na borda e no que é fino (corrente, barbante, fumaça) o verde vaza mais: corta até a média.
    g2 = np.where(a < 0.97, np.minimum(g2, (r + b) / 2 + 4), g2)
    out = np.dstack([r, g2, b])
    return out.clip(0, 255).astype(np.uint8), a


def split(a, count):
    solid = (a > 0.5).astype(np.uint8)
    h, w = solid.shape
    k = max(9, int(min(h, w) * 0.012)) | 1
    grown = cv2.dilate(solid, np.ones((k, k), np.uint8))
    n, lab, st, cen = cv2.connectedComponentsWithStats(grown)
    comps = sorted(range(1, n), key=lambda i: -st[i, cv2.CC_STAT_AREA])[:count]
    if len(comps) != count:
        raise SystemExit(f"esperava {count} objetos, achei {len(comps)}")
    # Linhas: agrupa pelo centro vertical; dentro da linha, da esquerda para a direita.
    comps.sort(key=lambda i: cen[i][1])
    rows, row = [], [comps[0]]
    for i in comps[1:]:
        if abs(cen[i][1] - np.mean([cen[j][1] for j in row])) < h * 0.2:
            row.append(i)
        else:
            rows.append(row)
            row = [i]
    rows.append(row)
    ordered = [i for r in rows for i in sorted(r, key=lambda j: cen[j][0])]
    return [(lab == i) for i in ordered]


def save(rgb, a, region, name, out=OUT, scale=None):
    alpha = np.where(region, a, 0)
    ys, xs = np.where(alpha > 0.1)
    pad = 6
    h, w = alpha.shape
    y0, y1 = max(ys.min() - pad, 0), min(ys.max() + pad, h)
    x0, x1 = max(xs.min() - pad, 0), min(xs.max() + pad, w)
    rgba = np.dstack([rgb, (alpha * 255).astype(np.uint8)])[y0:y1, x0:x1]
    img = Image.fromarray(rgba, "RGBA")
    s = scale if scale else SIZE / max(img.size)
    img.resize((round(img.size[0] * s), round(img.size[1] * s)), Image.LANCZOS).save(out / f"{name}.png")


if __name__ == "__main__":
    for sheet, names in FOLHAS.items():
        if not (SRC / sheet).exists():
            print(sheet, "-> ainda não chegou; pulando")
            continue
        rgb, a = key(np.asarray(Image.open(SRC / sheet).convert("RGB")))
        for region, name in zip(split(a, len(names)), names):
            if name.startswith("_"):
                continue
            save(rgb, a, region, name)
            print(sheet, "->", name)
    for sheet, (folder, scale, names) in PECAS.items():
        if not (SRC / sheet).exists():
            print(sheet, "-> ainda não chegou; pulando")
            continue
        out = ROOT / "assets/art" / folder
        out.mkdir(exist_ok=True)
        rgb, a = key(np.asarray(Image.open(SRC / sheet).convert("RGB")))
        for region, name in zip(split(a, len(names)), names):
            save(rgb, a, region, name, out, scale)
            print(sheet, "->", folder + "/" + name)
