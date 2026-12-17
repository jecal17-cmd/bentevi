"""Gera as peças "em breve" do BENTEVI com a arte do jogo (HTML -> PNG via Playwright)."""
import sys, pathlib, tempfile
from playwright.sync_api import sync_playwright

# Caminhos a partir deste arquivo: funciona em qualquer computador (antes eram fixos em /home/claude).
AQUI = pathlib.Path(__file__).resolve().parent
REPO = AQUI.parents[2]
ART = (REPO / "assets/art").as_uri()
EXTRA_DIR = AQUI.parent / "extra"
EXTRA = EXTRA_DIR.as_uri()
FONTS = (REPO / "assets/fonts").as_uri()
OUT = AQUI.parent   # grava em marketing/em-breve/feed, stories, play...
SRC = pathlib.Path(tempfile.mkdtemp(prefix="bentevi-pecas-"))

BASE_CSS = f"""
@font-face {{ font-family: Crimson; src: url({FONTS}/CrimsonText-Regular.ttf); }}
@font-face {{ font-family: Crimson; font-style: italic; src: url({FONTS}/CrimsonText-Italic.ttf); }}
@font-face {{ font-family: Crimson; font-weight: 600; src: url({FONTS}/CrimsonText-SemiBold.ttf); }}
* {{ margin:0; padding:0; box-sizing:border-box; }}
html,body {{ width:var(--w); height:var(--h); overflow:hidden; background:#140f0b; }}
body {{ font-family: Crimson, serif; color:#efe4cc; position:relative; }}
.bg {{ position:absolute; inset:0; background-size:cover; background-position:center; }}
.vig {{ position:absolute; inset:0; background: radial-gradient(ellipse at center, rgba(0,0,0,0) 35%, rgba(10,7,4,.85) 100%); }}
.grain {{ position:absolute; inset:0; opacity:.18; mix-blend-mode:overlay;
  background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='300' height='300'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.9' numOctaves='3'/></filter><rect width='300' height='300' filter='url(%23n)'/></svg>"); }}
.fade-top {{ position:absolute; left:0; right:0; top:0; height:42%; background:linear-gradient(#140f0b 10%, rgba(20,15,11,0)); }}
.fade-bot {{ position:absolute; left:0; right:0; bottom:0; height:48%; background:linear-gradient(rgba(20,15,11,0), #140f0b 78%); }}
.logo {{ font-weight:600; letter-spacing:.28em; text-transform:uppercase; color:#efe4cc; }}
.tag {{ font-style:italic; color:#b9a88a; }}
.y {{ color:#f2c230; }}
.breve {{ display:inline-block; border:2px solid #f2c230; color:#f2c230; letter-spacing:.35em;
  text-transform:uppercase; font-weight:600; padding:.35em 1.1em .3em 1.45em; }}
.marca {{ position:absolute; display:flex; align-items:center; gap:14px; color:#b9a88a; letter-spacing:.18em;
  text-transform:uppercase; font-size:24px; }}
.marca img {{ height:40px; }}
.center {{ position:absolute; left:0; right:0; text-align:center; }}
.lin {{ width:120px; height:2px; background:#8c7350; margin:0 auto; }}
.foto {{ position:absolute; background:#efe4cc; padding:18px 18px 70px; z-index:1; box-shadow:0 20px 50px rgba(0,0,0,.7); }}
.foto img {{ display:block; width:100%; height:calc(100% - 0px); object-fit:cover; }}
.foto .leg {{ position:absolute; z-index:2; left:0; right:0; bottom:16px; text-align:center; color:#2b221b; font-style:italic; font-size:34px; }}
.sepia {{ filter: sepia(.55) contrast(1.05) brightness(.95); }}
"""

def marca(pos):
    return f'<div class="marca" style="{pos}"><img src="{ART}/bemtevi.png">Bentevi Apps</div>'

PIECES = {}

def piece(name, w, h):
    def deco(fn):
        PIECES[name] = (w, h, fn)
        return fn
    return deco

# ---------------- FEED 1080x1350 ----------------
@piece("feed/01_o-passaro-viu-tudo", 1080, 1350)
def p01():
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg); background-position:4% center"></div>
<div class="fade-top"></div><div class="fade-bot"></div><div class="vig"></div>
<div class="center" style="top:90px"><div class="logo" style="font-size:118px">Bentevi</div>
<div class="tag" style="font-size:46px;margin-top:6px">O pássaro viu tudo.</div></div>
<div class="center" style="bottom:170px"><div style="font-size:34px;color:#efe4cc;line-height:1.35;margin-bottom:34px">
Um jogo de mistério e quebra-cabeças<br>em Minas Gerais, 1924.</div><span class="breve" style="font-size:40px">Em breve</span></div>
{marca("left:0;right:0;justify-content:center;bottom:60px")}"""

@piece("feed/02_toda-foto-mostra-o-mesmo-dia", 1080, 1350)
def p02():
    return f"""
<div class="bg" style="background:#1a140f"></div>
<div class="center" style="top:70px"><div class="tag" style="font-size:38px">Toda foto que ela revela</div>
<div style="font-size:56px;font-weight:600;margin-top:4px">mostra o mesmo dia.</div></div>
<div class="foto" style="left:90px;top:250px;width:620px;height:430px;transform:rotate(-4deg)">
  <img src="{ART}/estacao_1924.jpg" style="height:342px"><div class="leg">1924</div></div>
<div class="foto" style="left:360px;top:690px;width:620px;height:430px;transform:rotate(3deg)">
  <img src="{ART}/estacao_1899.jpg"><div class="leg">14 de agosto de 1899</div></div>
<div class="center" style="bottom:120px;font-size:46px">E ela pode <span class="y" style="font-style:italic">entrar</span> nelas.</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:45px")}"""

@piece("feed/03_bilhete-de-1899", 1080, 1350)
def p03():
    return f"""
<div class="bg" style="background-image:url({ART}/estacao_1899.jpg); filter:blur(3px) brightness(.45)"></div>
<div class="vig"></div>
<div class="center" style="top:90px;font-size:40px;line-height:1.35;padding:0 90px">
Lúcia Vaz chegou em 1924<br>para investigar um casarão.</div>
<div style="position:absolute;left:120px;right:120px;top:330px;height:560px;background:url({ART}/grade_pagina.jpg) center/cover;
 box-shadow:0 25px 60px rgba(0,0,0,.8);transform:rotate(-2deg);color:#2b221b;padding:60px 70px;font-size:40px;line-height:1.5">
 <div style="letter-spacing:.2em;font-size:28px;text-transform:uppercase;border-bottom:2px solid #8c7350;padding-bottom:12px;margin-bottom:26px">Estrada de Ferro Oeste de Minas</div>
 Rio de Janeiro → São Lázaro das Cinzas<br>14 de agosto de 1899<br><br>
 <b>Passageira: Lúcia Vaz, 7 anos.</b></div>
<div class="center" style="bottom:150px;font-size:54px;font-weight:600;padding:0 80px;line-height:1.2">
Então por que o nome dela<br>está num bilhete <span class="y">de 1899</span>?</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:55px")}"""

@piece("feed/04_31-mineiros", 1080, 1350)
def p04():
    return f"""
<div class="bg" style="background-image:url({ART}/coro_1924.jpg); background-position:45% center"></div>
<div class="vig"></div><div class="fade-bot" style="height:70%"></div>
<div class="center" style="top:520px"><div style="font-size:300px;font-weight:600;line-height:.9" class="y">31</div>
<div style="font-size:56px;font-weight:600;margin-top:10px">mineiros. Um mesmo dia.</div>
<div class="tag" style="font-size:42px;margin-top:20px">Ninguém se lembra por quê.</div></div>
<div class="center" style="bottom:140px"><span class="breve" style="font-size:32px">Em breve</span></div>
{marca("left:0;right:0;justify-content:center;bottom:50px")}"""

@piece("feed/05_voce-resolveria", 1080, 1350)
def p05():
    return f"""
<div class="bg" style="background-image:url({ART}/bilheteria_1899.jpg); filter:brightness(.4) blur(2px)"></div>
<div class="vig"></div>
<div class="center" style="top:80px"><div class="tag" style="font-size:40px">Quebra-cabeça nº 1</div>
<div style="font-size:66px;font-weight:600">Você resolveria?</div></div>
<div style="position:absolute;left:110px;right:110px;top:290px;height:520px;background:#e9dcbc;color:#2b221b;
 box-shadow:0 25px 60px rgba(0,0,0,.8);transform:rotate(1.5deg);padding:56px 64px;font-family:'Courier New',monospace;font-size:30px;line-height:1.55;letter-spacing:.04em">
 TELEGRAMMA · S. LÁZARO DAS CINZAS<br>14 AGO 1899<br><br>
 O CARRO DO CASARÃO SÓ VEM AO SINAL DE SEMPRE PT<br>
 <span style="background:rgba(242,194,48,.55)">O APITO REPETE O SINO DA MATRIZ PT</span><br>
 NINGUÉM SOBE SEM O CARRO PT</div>
<div class="center" style="top:880px;font-size:42px;line-height:1.35;padding:0 100px">
O sino não toca há 25 anos.<br>Como você descobriria o sinal?</div>
<div class="center" style="bottom:130px;font-size:34px" class="tag"><span class="tag">Responda nos comentários 👇</span></div>
{marca("left:0;right:0;justify-content:center;bottom:50px")}"""

@piece("feed/06_relogios", 1080, 1350)
def p06():
    return f"""
<div class="bg" style="background-image:url({ART}/relogios_1924.jpg); background-position:62% center"></div>
<div class="fade-top" style="height:38%"></div><div class="fade-bot" style="height:42%"></div><div class="vig"></div>
<div class="center" style="top:80px;font-size:52px;font-weight:600;line-height:1.2;padding:0 80px">
Há 25 anos ninguém<br>dá corda nos relógios desta casa.</div>
<div class="center" style="bottom:150px"><div class="tag" style="font-size:44px;margin-bottom:28px">Em 1899, eles ainda andavam.</div>
<span class="breve" style="font-size:32px">Em breve</span></div>
{marca("left:0;right:0;justify-content:center;bottom:50px")}"""

# ---------------- STORIES 1080x1920 ----------------
@piece("stories/s1_em-breve", 1080, 1920)
def s1():
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg); background-position:12% center"></div>
<div class="fade-top" style="height:40%"></div><div class="fade-bot" style="height:50%"></div><div class="vig"></div>
<div class="center" style="top:260px"><div class="logo" style="font-size:130px">Bentevi</div>
<div class="tag" style="font-size:52px">O pássaro viu tudo.</div>
<div style="font-size:40px;line-height:1.4;margin-top:50px">Entre nas fotos.<br>Mude o passado.<br>Descubra o que aconteceu em 1899.</div></div>
<div class="center" style="bottom:330px">
<span class="breve" style="font-size:46px">Em breve</span></div>
{marca("left:0;right:0;justify-content:center;bottom:200px")}"""

@piece("stories/s2_enquete-entraria-na-foto", 1080, 1920)
def s2():
    return f"""
<div class="bg" style="background:#1a140f"></div>
<div class="center" style="top:230px;font-size:64px;font-weight:600;line-height:1.2;padding:0 90px">Se você pudesse<br>entrar numa foto antiga…</div>
<div class="foto" style="left:140px;top:520px;width:800px;height:560px;transform:rotate(-3deg)">
  <img src="{ART}/salao_1899.jpg"><div class="leg">14 de agosto de 1899</div></div>
<div class="center" style="top:1200px;font-size:52px">…você <span class="y">entraria</span>?</div>
<div class="center" style="top:1330px;font-size:30px;color:#8c7350;letter-spacing:.2em">[ COLE AQUI O ADESIVO DE ENQUETE ]</div>
<div class="grain"></div>
{marca("left:0;right:0;justify-content:center;bottom:190px")}"""

@piece("stories/s3_ative-o-lembrete", 1080, 1920)
def s3():
    return f"""
<div class="bg" style="background-image:url({ART}/carruagem.jpg); background-position:center"></div>
<div class="fade-top" style="height:45%"></div><div class="fade-bot" style="height:55%"></div><div class="vig"></div>
<div class="center" style="top:250px;font-size:58px;font-weight:600;line-height:1.25;padding:0 90px">A carruagem só vem<br>ao sinal de sempre.</div>
<div class="center" style="top:470px" ><span class="tag" style="font-size:44px">Não perca a partida.</span></div>
<div class="center" style="bottom:420px"><div class="logo" style="font-size:96px">Bentevi</div>
<div style="font-size:36px;margin-top:14px">Ative o lembrete de lançamento 🔔</div></div>
<div class="center" style="bottom:300px;font-size:30px;color:#8c7350;letter-spacing:.2em">[ ADESIVO DE CONTAGEM REGRESSIVA ]</div>
{marca("left:0;right:0;justify-content:center;bottom:190px")}"""

@piece("stories/s4_poster-gemini", 1080, 1920)
def s4():
    return f"""
<div class="bg" style="background-image:url({EXTRA}/poster_gemini.png)"></div>
<div class="fade-top" style="height:28%"></div><div class="fade-bot" style="height:30%"></div>
<div class="center" style="top:150px"><div class="logo" style="font-size:120px">Bentevi</div>
<div class="tag" style="font-size:48px">O pássaro viu tudo.</div></div>
<div class="center" style="bottom:280px"><span class="breve" style="font-size:44px">Em breve</span></div>
{marca("left:0;right:0;justify-content:center;bottom:170px")}"""

# ---------------- PLAY / CAPAS ----------------
@piece("play/feature-graphic_1024x500", 1024, 500)
def g1():
    return f"""
<div class="bg" style="background-image:url({ART}/capa.jpg); background-position:center 40%"></div>
<div style="position:absolute;inset:0;background:linear-gradient(90deg, rgba(20,15,11,0) 30%, rgba(20,15,11,.92) 70%)"></div>
<div style="position:absolute;right:60px;top:0;bottom:0;display:flex;flex-direction:column;justify-content:center;align-items:center;width:440px">
<div class="logo" style="font-size:78px">Bentevi</div><div class="tag" style="font-size:34px">O pássaro viu tudo.</div></div>"""

@piece("play/capa-youtube_2560x1440", 2560, 1440)
def g2():
    return f"""
<div class="bg" style="background-image:url({ART}/estacao_1924.jpg)"></div><div class="vig"></div>
<div style="position:absolute;inset:0;background:rgba(20,15,11,.35)"></div>
<div class="center" style="top:560px"><div class="logo" style="font-size:150px">Bentevi</div>
<div class="tag" style="font-size:60px">O pássaro viu tudo · <span class="y">Em breve</span></div></div>"""

def render(only=None):
    with sync_playwright() as p:
        b = p.chromium.launch()
        for name, (w, h, fn) in PIECES.items():
            if only and not any(o in name for o in only):
                continue
            if "gemini" in name and not (EXTRA_DIR / "poster_gemini.png").exists():
                continue
            html = f"<html><head><meta charset='utf-8'><style>:root{{--w:{w}px;--h:{h}px}}{BASE_CSS}</style></head><body>{fn()}</body></html>"
            src = SRC / f"{name.replace('/','_')}.html"; src.write_text(html, encoding="utf-8")
            pg = b.new_page(viewport={"width": w, "height": h})
            pg.goto(src.as_uri()); pg.wait_for_timeout(500)
            dest = OUT / f"{name}.png"; dest.parent.mkdir(parents=True, exist_ok=True)
            pg.screenshot(path=str(dest)); pg.close(); print("ok", dest)
        b.close()


@piece("feed/07_ela-segura-1899", 1080, 1350)
def p07():
    return f"""
<div class="bg" style="background-image:url({EXTRA}/poster_gemini.png); background-position:center 8%"></div>
<div class="fade-top" style="height:30%"></div><div class="fade-bot" style="height:34%"></div>
<div class="center" style="top:70px"><div class="logo" style="font-size:100px">Bentevi</div>
<div class="tag" style="font-size:42px">O pássaro viu tudo.</div></div>
<div class="center" style="bottom:150px;font-size:40px;line-height:1.3">Fotografe. Revele. <span class="y">Entre</span>.</div>
{marca("left:0;right:0;justify-content:center;bottom:55px")}"""

@piece("play/feature-graphic-camera_1024x500", 1024, 500)
def g3():
    return f"""
<div class="bg" style="background-image:url({EXTRA}/camera_gemini.jpg); background-position:left center"></div>
<div style="position:absolute;inset:0;background:linear-gradient(90deg, rgba(20,15,11,0) 40%, rgba(20,15,11,.85) 78%)"></div>
<div style="position:absolute;right:40px;top:0;bottom:0;display:flex;flex-direction:column;justify-content:center;align-items:center;width:400px">
<div class="logo" style="font-size:74px">Bentevi</div><div class="tag" style="font-size:32px">O pássaro viu tudo.</div></div>"""

@piece("play/capa-youtube-camera_2560x1440", 2560, 1440)
def g4():
    return f"""
<div class="bg" style="background-image:url({EXTRA}/camera_gemini.jpg)"></div>
<div style="position:absolute;inset:0;background:linear-gradient(90deg, rgba(20,15,11,0) 35%, rgba(20,15,11,.8) 75%)"></div>
<div style="position:absolute;right:300px;top:0;bottom:0;display:flex;flex-direction:column;justify-content:center;align-items:center">
<div class="logo" style="font-size:150px">Bentevi</div><div class="tag" style="font-size:60px">O pássaro viu tudo · <span class="y">Em breve</span></div></div>"""

if __name__ == "__main__":
    render(sys.argv[1:] or None)
