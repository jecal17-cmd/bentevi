"""Peças da campanha "Teste fechado" do BENTEVI, nos 6 idiomas (HTML -> JPG via Playwright).

Uso:  python3 gerar_teste.py [--fontes /pasta/fontsource] [idioma ...] [filtro ...]
  --fontes: pasta com os pacotes @fontsource/noto-serif-{jp,kr,sc,tc} já extraídos
            (npm pack @fontsource/noto-serif-jp; tar xzf ...). Sem ela, chinês, japonês e
            coreano saem sem a fonte serifada certa.
Saída: marketing/teste/<idioma>/{feed,stories,horizontal}/*.jpg
"""
import sys, pathlib, tempfile
from playwright.sync_api import sync_playwright

AQUI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI.parents[1] / "em-breve" / "fonte"))
import gerar as base  # BASE_CSS, marca(), caminhos da arte: mesmo visual da campanha "Em breve"
from textos import T, LANGS, FONTE_CJK

ART, EXTRA = base.ART, base.EXTRA
OUT = AQUI.parent
SRC = pathlib.Path(tempfile.mkdtemp(prefix="bentevi-teste-"))
FONTES = None   # pasta dos pacotes fontsource (definida na linha de comando)

def font_css(lang):
    """Folhas de estilo da Noto Serif do idioma (pesos 400 e 600) e a pilha de fontes."""
    if lang not in FONTE_CJK:
        return "", ""
    fam = FONTE_CJK[lang]
    pasta = {"ja": "jp", "ko": "kr", "zh_CN": "sc", "zh_TW": "tc"}[lang]
    links = ""
    if FONTES:
        pkg = pathlib.Path(FONTES) / f"fontsource-noto-serif-{pasta}" / "package"
        links = "".join(f"<link rel='stylesheet' href='{(pkg / f'{w}.css').as_uri()}'>" for w in (400, 600))
    # coreano quebra entre palavras; japonês e chinês em qualquer caractere, mas sem deixar pontuação sozinha
    brk = "word-break:keep-all;" if lang == "ko" else "line-break:strict;"
    return links, f"body{{font-family:Crimson,'{fam}',serif;{brk}}} .tag{{font-style:normal}} .logo{{font-family:Crimson,serif}}"

def L(key, lang):
    return T[key][lang]

def marca(pos):
    return base.marca(pos)

CJK_SCALE = {"pt": 1, "en": 1, "ja": .86, "ko": .88, "zh_CN": .9, "zh_TW": .9}  # CJK ocupa mais por caractere

PIECES = {}
def piece(name, w, h):
    def deco(fn):
        PIECES[name] = (w, h, fn)
        return fn
    return deco

def fs(px, lang):
    return f"{int(px * CJK_SCALE[lang])}px"

# ---------------- FEED 1080x1350 ----------------
@piece("feed/01_procuram-se-testadores", 1080, 1350)
def f1(l):
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg); background-position:4% center; top:-230px; bottom:230px; -webkit-mask-image:linear-gradient(#000 70%, transparent 100%)"></div>
<div class="fade-top" style="height:30%"></div><div class="fade-bot" style="height:52%"></div><div class="vig"></div>
<div class="center" style="top:60px"><div class="logo" style="font-size:104px">Bentevi</div>
<div class="tag" style="font-size:{fs(42,l)};margin-top:2px">{L('tag',l)}</div></div>
<div class="center" style="bottom:120px;padding:0 70px">
<span class="breve" style="font-size:{fs(34,l)}">{L('kicker',l)}</span>
<div style="font-size:{fs(66,l)};font-weight:600;line-height:1.18;margin:30px 0 22px">{L('title',l)}</div>
<div style="font-size:{fs(32,l)};color:#d8c9a8">{L('sub',l)}</div>
<div class="y" style="font-size:{fs(36,l)};margin-top:26px;letter-spacing:.06em">↗ {L('cta',l)}</div></div>
{marca("left:0;right:0;justify-content:center;bottom:50px")}"""

@piece("feed/02_fotografe-revele-entre", 1080, 1350)
def f2(l):
    return f"""
<div class="bg" style="background:#1a140f"></div>
<div class="center" style="top:70px;font-size:{fs(64,l)};font-weight:600">{L('mech',l)}</div>
<div class="foto" style="left:90px;top:220px;width:620px;height:430px;transform:rotate(-4deg)">
  <img src="{ART}/estacao_1924.jpg" style="height:342px"><div class="leg" style="font-size:{fs(34,l)}">{L('y1924',l)}</div></div>
<div class="foto" style="left:360px;top:660px;width:620px;height:430px;transform:rotate(3deg)">
  <img src="{ART}/estacao_1899.jpg" style="height:342px"><div class="leg" style="font-size:{fs(34,l)}">{L('y1899',l)}</div></div>
<div class="center" style="bottom:120px;font-size:{fs(44,l)};line-height:1.25">{L('mech_bot',l)}</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:40px")}"""

@piece("feed/03_quebra-cabecas-de-deducao", 1080, 1350)
def f3(l):
    tiles = ["balanca_zoom.jpg", "parede_zoom.jpg", "viga_zoom.jpg", "escaninhos_zoom.jpg"]
    pos = [(70, 300, -2), (560, 290, 2), (70, 700, 1.5), (560, 690, -1.5)]
    imgs = "".join(f"""<div style="position:absolute;left:{x}px;top:{y}px;width:450px;height:330px;transform:rotate({r}deg);
 border:10px solid #efe4cc;box-shadow:0 16px 40px rgba(0,0,0,.7);background:url({ART}/{t}) center/cover"></div>"""
                   for t, (x, y, r) in zip(tiles, pos))
    return f"""
<div class="bg" style="background:#1a140f"></div>
<div class="center" style="top:80px"><div class="logo" style="font-size:60px">Bentevi</div>
<div style="font-size:{fs(60,l)};font-weight:600;margin-top:16px">{L('puz_title',l)}</div></div>
{imgs}
<div class="center" style="bottom:120px;font-size:{fs(44,l)};line-height:1.3">{L('puz_sub',l)}</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:40px")}"""

def passos(l, top, gap, size):
    out = ""
    for i, k in enumerate(["step1", "step2", "step3"]):
        out += f"""<div style="position:absolute;left:120px;right:100px;top:{top + i*gap}px;display:flex;align-items:center;gap:44px">
<div style="flex:none;width:120px;height:120px;border:3px solid #f2c230;border-radius:50%;color:#f2c230;font-size:72px;
 font-weight:600;display:flex;align-items:center;justify-content:center;padding-bottom:6px">{i+1}</div>
<div style="font-size:{fs(size,l)};line-height:1.25">{L(k,l)}</div></div>"""
    return out

@piece("feed/04_como-virar-testador", 1080, 1350)
def f4(l):
    return f"""
<div class="bg" style="background-image:url({ART}/estacao_1924.jpg); filter:brightness(.28) blur(3px)"></div><div class="vig"></div>
<div class="center" style="top:80px"><div class="logo" style="font-size:60px">Bentevi</div>
<div style="font-size:{fs(62,l)};font-weight:600;margin-top:16px">{L('how_title',l)}</div></div>
{passos(l, 330, 210, 48)}
<div class="center" style="bottom:140px;font-size:{fs(36,l)};line-height:1.35;color:#d8c9a8;padding:0 80px">{L('how_note',l)}</div>
{marca("left:0;right:0;justify-content:center;bottom:50px")}"""

# ---------------- STORIES 1080x1920 ----------------
@piece("stories/s1_procuram-se-testadores", 1080, 1920)
def s1(l):
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg); background-position:12% center; top:-400px; bottom:400px; -webkit-mask-image:linear-gradient(#000 70%, transparent 100%)"></div>
<div class="fade-top" style="height:22%"></div><div class="fade-bot" style="height:52%"></div><div class="vig"></div>
<div class="center" style="top:170px"><div class="logo" style="font-size:124px">Bentevi</div>
<div class="tag" style="font-size:{fs(50,l)}">{L('tag',l)}</div></div>
<div class="center" style="bottom:330px;padding:0 80px">
<span class="breve" style="font-size:{fs(36,l)};white-space:nowrap">{L('kicker',l)}</span>
<div style="font-size:{fs(76,l)};font-weight:600;line-height:1.18;margin:40px 0 26px">{L('title',l)}</div>
<div style="font-size:{fs(36,l)};color:#d8c9a8">{L('sub',l)}</div>
<div style="font-size:{fs(30,l)};color:#8c7350;letter-spacing:.2em;margin-top:60px">[ LINK ]</div></div>
{marca("left:0;right:0;justify-content:center;bottom:190px")}"""

@piece("stories/s2_como-virar-testador", 1080, 1920)
def s2(l):
    return f"""
<div class="bg" style="background-image:url({ART}/estacao_1899.jpg); background-position:60% center; filter:brightness(.3) blur(3px)"></div><div class="vig"></div>
<div class="center" style="top:250px"><div class="logo" style="font-size:72px">Bentevi</div>
<div style="font-size:{fs(70,l)};font-weight:600;margin-top:20px">{L('how_title',l)}</div></div>
{passos(l, 600, 250, 54)}
<div class="center" style="bottom:420px;font-size:{fs(40,l)};line-height:1.35;color:#d8c9a8;padding:0 80px">{L('how_note',l)}</div>
<div class="center" style="bottom:300px;font-size:30px;color:#8c7350;letter-spacing:.2em">[ LINK ]</div>
{marca("left:0;right:0;justify-content:center;bottom:190px")}"""

# ---------------- HORIZONTAL 1920x1080 (X, Reddit, Discord, Facebook, imprensa) ----------------
@piece("horizontal/h1_procuram-se-testadores", 1920, 1080)
def h1(l):
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg)"></div>
<div style="position:absolute;inset:0;background:linear-gradient(90deg, rgba(20,15,11,0) 25%, rgba(20,15,11,.93) 62%)"></div>
<div style="position:absolute;right:90px;top:0;bottom:0;width:860px;display:flex;flex-direction:column;justify-content:center;align-items:center;text-align:center">
<div class="logo" style="font-size:110px">Bentevi</div><div class="tag" style="font-size:{fs(44,l)}">{L('tag',l)}</div>
<div style="margin-top:56px"><span class="breve" style="font-size:{fs(34,l)}">{L('kicker',l)}</span></div>
<div style="font-size:{fs(64,l)};font-weight:600;line-height:1.18;margin:34px 0 22px">{L('title',l)}</div>
<div style="font-size:{fs(32,l)};color:#d8c9a8">{L('sub',l)}</div>
<div class="y" style="font-size:{fs(32,l)};margin-top:30px">→ {L('cta_post',l)}</div></div>"""

@piece("horizontal/h2_fotografe-revele-entre", 1920, 1080)
def h2(l):
    return f"""
<div class="bg" style="background:#1a140f"></div>
<div class="foto" style="left:120px;top:230px;width:760px;height:520px;transform:rotate(-3deg)">
  <img src="{ART}/estacao_1924.jpg" style="height:432px"><div class="leg" style="font-size:{fs(34,l)}">{L('y1924',l)}</div></div>
<div class="foto" style="left:1040px;top:250px;width:760px;height:520px;transform:rotate(2.5deg)">
  <img src="{ART}/estacao_1899.jpg" style="height:432px"><div class="leg" style="font-size:{fs(34,l)}">{L('y1899',l)}</div></div>
<div class="center" style="top:60px;font-size:{fs(64,l)};font-weight:600">{L('mech',l)}</div>
<div class="center" style="bottom:110px;font-size:{fs(40,l)}">{L('mech_bot',l).replace('<br>',' ')}</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:36px")}"""

def render(langs, only=None):
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path="/opt/pw-browsers/chromium") if pathlib.Path("/opt/pw-browsers/chromium").exists() else p.chromium.launch()
        for l in langs:
            links, css = font_css(l)
            for name, (w, h, fn) in PIECES.items():
                if only and not any(o in name for o in only):
                    continue
                html = (f"<html lang='{l.replace('_','-')}'><head><meta charset='utf-8'>{links}<style>:root{{--w:{w}px;--h:{h}px}}"
                        f"{base.BASE_CSS}{css}</style></head><body>{fn(l)}</body></html>")
                src = SRC / f"{l}_{name.replace('/','_')}.html"; src.write_text(html, encoding="utf-8")
                pg = b.new_page(viewport={"width": w, "height": h})
                pg.goto(src.as_uri()); pg.evaluate("document.fonts.ready"); pg.wait_for_timeout(700)
                dest = OUT / l / f"{name}.jpg"; dest.parent.mkdir(parents=True, exist_ok=True)
                pg.screenshot(path=str(dest), type="jpeg", quality=90); pg.close(); print("ok", dest)
        b.close()

if __name__ == "__main__":
    args = sys.argv[1:]
    if "--fontes" in args:
        i = args.index("--fontes"); FONTES = args[i + 1]; del args[i:i + 2]
    langs = [a for a in args if a in LANGS] or LANGS
    only = [a for a in args if a not in LANGS] or None
    render(langs, only)
