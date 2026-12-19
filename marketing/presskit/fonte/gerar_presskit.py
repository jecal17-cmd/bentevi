"""Monta o presskit do BENTEVI: site estático em 6 idiomas + pacote .zip por idioma.

Uso:
  python3 gerar_presskit.py --capturas /pasta/capturas --videos /pasta/reels [--zips /pasta/saida] [--fontes /pasta/fontsource]
    --capturas: pasta com uma subpasta por idioma (pt, en, ja...), saída do teste de interface
                (godot --resolution 1920x1080 -- --smoke --shots=/pasta/<idioma> --lang=<idioma>)
    --videos:   pasta com bentevi-testadores-<idioma>-{vertical,horizontal}.mp4 (reel_teste.py)
    --zips:     onde gravar bentevi-presskit-<idioma>.zip (com os vídeos em resolução cheia)
Saída do site: marketing/presskit/site/ (index.html em inglês; pt.html, ja.html...). Pronto para o gh-pages em /presskit/.
Por que os vídeos do site são 720p: o site vai para o repositório; os arquivos cheios (≈10 MB cada) ficam só no zip.
"""
import sys, pathlib, shutil, subprocess, zipfile, html as H
from PIL import Image
from playwright.sync_api import sync_playwright
from textos_presskit import CONFIG, UI, PITCH, DESC, FEATURES, ABOUT, PRESS, CAPTURAS

AQUI = pathlib.Path(__file__).resolve().parent
REPO = AQUI.parents[2]
SITE = AQUI.parent / "site"
ART = REPO / "assets" / "art"
FONTS = REPO / "assets" / "fonts"
LANGS = ["en", "pt", "ja", "ko", "zh_CN", "zh_TW"]   # inglês primeiro: é o index.html
NOME = {"pt": "Português", "en": "English", "ja": "日本語", "ko": "한국어", "zh_CN": "简体中文", "zh_TW": "繁體中文"}
PAGE = {l: ("index.html" if l == "en" else f"{l}.html") for l in LANGS}
HTML_LANG = {"pt": "pt-BR", "en": "en", "ja": "ja", "ko": "ko", "zh_CN": "zh-Hans", "zh_TW": "zh-Hant"}
CJK = {"ja": "'Noto Serif JP','Hiragino Mincho ProN','Yu Mincho'", "ko": "'Noto Serif KR','Nanum Myeongjo'",
       "zh_CN": "'Noto Serif SC','Songti SC','SimSun'", "zh_TW": "'Noto Serif TC','Songti TC','PMingLiU'"}

def u(key, l):
    return UI[key][l]

def chrome(p):
    c = pathlib.Path("/opt/pw-browsers/chromium")
    return p.chromium.launch(executable_path=str(c)) if c.exists() else p.chromium.launch()

def logos(dest):
    """Logotipo em PNG transparente (claro e escuro) e a arte-chave com o logo."""
    css = f"""@font-face{{font-family:Crimson;font-weight:600;src:url({(FONTS/'CrimsonText-SemiBold.ttf').as_uri()})}}
@font-face{{font-family:Crimson;font-style:italic;src:url({(FONTS/'CrimsonText-Italic.ttf').as_uri()})}}
html,body{{margin:0;background:transparent}} .w{{font-family:Crimson;font-weight:600;letter-spacing:.28em;text-transform:uppercase;
font-size:220px;line-height:1;padding:40px 0 40px 60px;display:inline-flex;align-items:center;gap:50px}} .w img{{height:190px;flex:none}}"""
    with sync_playwright() as p:
        b = chrome(p)
        for nome, cor in (("logo-claro", "#efe4cc"), ("logo-escuro", "#2b221b")):
            pg = b.new_page(viewport={"width": 2600, "height": 320})
            # arquivo de verdade (não set_content): página em branco não pode abrir file:// da arte
            tmp = dest / f"_{nome}.html"
            tmp.write_text(f"<html><head><style>{css}</style></head><body><div class='w' style='color:{cor}'>"
                           f"<img src='{(ART/'bemtevi.png').as_uri()}'>Bentevi</div></body></html>", encoding="utf-8")
            pg.goto(tmp.as_uri())
            pg.wait_for_timeout(400)
            pg.locator(".w").screenshot(path=str(dest / f"{nome}.png"), omit_background=True); pg.close(); tmp.unlink()
        b.close()
    Image.open(ART / "capa.jpg").save(dest / "arte-capa-1920x1080.jpg", quality=92)
    shutil.copy(REPO / "docs/loja-play/icone-512.png", dest / "icone-512.png")
    shutil.copy(ART / "bemtevi.png", dest / "bem-te-vi.png")

def capturas(src, dest, l):
    """Copia as capturas escolhidas do idioma como JPG 1920x1080 (as de 1280 também servem: são ampliadas)."""
    out = []
    pasta = pathlib.Path(src) / l
    for i, nome in enumerate(CAPTURAS, 1):
        f = pasta / f"{nome}.png"
        if not f.exists():
            continue
        im = Image.open(f).convert("RGB")
        if im.width < 1920:
            im = im.resize((1920, 1080), Image.LANCZOS)
        d = dest / f"{i:02d}_{nome}.jpg"; d.parent.mkdir(parents=True, exist_ok=True)
        im.save(d, quality=88); out.append(d)
    return out

def video_site(src, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src), "-vf", "scale=-2:720", "-c:v", "libx264",
                    "-crf", "27", "-preset", "slow", "-c:a", "aac", "-b:a", "96k", "-movflags", "+faststart", str(dest)], check=True)

def release_txt(l):
    t, corpo = PRESS[l]
    linhas = [f"- {u('developer', l)}: Bentevi Apps ({u('based', l)})"]
    for k in ("release", "platforms", "price", "genre", "length", "languages"):
        linhas.append(f"- {u(k, l)}: {u(k + '_v', l).replace('<br>', ' ')}")
    linhas += [f"- {u('play_web', l)}: {CONFIG['web']}", f"- {u('play_group', l)}: {CONFIG['grupo']}", f"- {u('play_test', l)}: {CONFIG['teste']}",
               f"- {u('contact', l)}: {CONFIG['email']}"]
    return f"{t}\n\n{corpo}\n\n{u('factsheet', l)}\n" + "\n".join(linhas) + f"\n\n{u('about', l)}\n{ABOUT[l]}\n"

def page(l, shots, tem_video):
    font = f"Crimson,{CJK[l]},serif" if l in CJK else "Crimson,Georgia,serif"
    nav = " · ".join(f"<a href='{PAGE[x]}'{' class=on' if x == l else ''}>{NOME[x]}</a>" for x in LANGS)
    ficha = "".join(f"<dt>{u(k, l)}</dt><dd>{u(k + '_v', l)}</dd>" for k in ("release", "platforms", "price", "genre", "length", "languages"))
    feats = "".join(f"<li>{f}</li>" for f in FEATURES[l])
    desc = "".join(f"<p>{p}</p>" for p in DESC[l])
    galeria = "".join(f"<a href='capturas/{l}/{s.name}'><img loading=lazy src='capturas/{l}/{s.name}' alt=''></a>" for s in shots)
    video = (f"<video controls preload=metadata poster='img/arte-capa-1920x1080.jpg' src='videos/bentevi-testadores-{l}-720p.mp4'></video>"
             if tem_video else "")
    t, corpo = PRESS[l]
    corpo = "".join(f"<p>{p}</p>" for p in corpo.split("\n\n"))
    return f"""<!DOCTYPE html>
<html lang="{HTML_LANG[l]}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>BENTEVI · Presskit · {NOME[l]}</title>
<meta name="description" content="{H.escape(PITCH[l])}">
<meta property="og:title" content="BENTEVI · Presskit"><meta property="og:description" content="{H.escape(PITCH[l])}">
<meta property="og:image" content="img/arte-capa-1920x1080.jpg">
<link rel="icon" href="img/icone-512.png">
<style>
@font-face{{font-family:Crimson;src:url(fonts/CrimsonText-Regular.ttf)}}
@font-face{{font-family:Crimson;font-style:italic;src:url(fonts/CrimsonText-Italic.ttf)}}
@font-face{{font-family:Crimson;font-weight:600;src:url(fonts/CrimsonText-SemiBold.ttf)}}
*{{box-sizing:border-box}} body{{margin:0;background:#140f0b;color:#efe4cc;font-family:{font};font-size:19px;line-height:1.6}}
a{{color:#efe4cc}} .y{{color:#f2c230}} nav{{text-align:center;padding:14px;font-size:16px;color:#8c7350}}
nav a{{color:#b9a88a;text-decoration:none}} nav a.on{{color:#efe4cc;border-bottom:1px solid #efe4cc}}
header{{position:relative;min-height:62vh;background:url(img/arte-capa-1920x1080.jpg) center/cover;display:flex;align-items:flex-end}}
header:after{{content:"";position:absolute;inset:0;background:linear-gradient(rgba(20,15,11,0) 35%,#140f0b)}}
header div{{position:relative;z-index:1;width:100%;text-align:center;padding:0 20px 40px}}
header img{{max-width:min(620px,90%)}} header p{{font-style:italic;color:#d8c9a8;font-size:22px;margin:.4em 0 0}}
main{{max-width:1080px;margin:0 auto;padding:10px 22px 60px}} h2{{font-weight:600;font-size:28px;margin:48px 0 12px;
border-bottom:1px solid #4a3b2c;padding-bottom:6px}} .grid{{display:grid;grid-template-columns:320px 1fr;gap:40px}}
dl{{margin:0}} dt{{color:#b9a88a;font-size:15px;letter-spacing:.08em;text-transform:uppercase;margin-top:14px}} dd{{margin:2px 0 0}}
ul{{padding-left:1.1em}} li{{margin:.35em 0}} .btn{{display:inline-block;border:1px solid #efe4cc;padding:.4em 1em;margin:.3em .4em .3em 0;text-decoration:none}}
.btn.y{{border-color:#f2c230;color:#f2c230}} .shots{{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:12px}}
.shots img{{width:100%;display:block;border:1px solid #4a3b2c}} video{{width:100%;border:1px solid #4a3b2c;background:#000}}
.assets{{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:14px}} .assets a{{display:block;padding:12px;
border:1px solid #4a3b2c;text-decoration:none;font-size:16px}} .assets img{{width:100%;height:120px;object-fit:contain;display:block;margin-bottom:8px}}
.pr{{background:#1d1610;border:1px solid #4a3b2c;padding:6px 22px}} footer{{text-align:center;color:#8c7350;font-size:15px;padding:30px}}
@media(max-width:760px){{.grid{{grid-template-columns:1fr}}}}
</style></head><body>
<nav>{nav}</nav>
<header><div><img src="img/logo-claro.png" alt="BENTEVI"><p>{PITCH[l]}</p></div></header>
<main>
<p style="text-align:center"><a class="btn y" href="bentevi-presskit-{l}.zip">{u('download', l)}</a>
<a class="btn" href="{CONFIG['web']}">{u('play_web', l)}</a><a class="btn" href="{CONFIG['grupo']}">{u('play_group', l)}</a><a class="btn" href="{CONFIG['teste']}">{u('play_test', l)}</a></p>
<div class="grid"><section><h2>{u('factsheet', l)}</h2><dl>
<dt>{u('developer', l)}</dt><dd>Bentevi Apps ({u('based', l)})</dd>{ficha}
<dt>{u('engine', l)}</dt><dd>Godot 4.5</dd>
<dt>{u('contact', l)}</dt><dd><a href="mailto:{CONFIG['email']}">{CONFIG['email']}</a></dd></dl></section>
<section><h2>{u('description', l)}</h2>{desc}<h2>{u('features', l)}</h2><ul>{feats}</ul></section></div>
<h2>{u('videos', l)}</h2>{video}
<p style="font-size:16px;color:#b9a88a">{u('trailer_test', l)} · {u('teaser_pt', l)}: .zip</p>
<h2>{u('screens', l)}</h2><div class="shots">{galeria}</div>
<h2>{u('logos', l)}</h2><div class="assets">
<a href="img/logo-claro.png" style="background:#2b221b"><img src="img/logo-claro.png" alt="">logo-claro.png</a>
<a href="img/logo-escuro.png" style="background:#efe4cc;color:#2b221b"><img src="img/logo-escuro.png" alt="">logo-escuro.png</a>
<a href="img/icone-512.png"><img src="img/icone-512.png" alt="">icone-512.png</a>
<a href="img/arte-capa-1920x1080.jpg"><img src="img/arte-capa-1920x1080.jpg" alt="">arte-capa-1920x1080.jpg</a>
<a href="img/bem-te-vi.png"><img src="img/bem-te-vi.png" alt="">bem-te-vi.png</a></div>
<h2>{u('release_pr', l)}</h2><div class="pr"><h3>{t}</h3>{corpo}<p><a href="release-{l}.txt">release-{l}.txt</a></p></div>
<h2>{u('about', l)}</h2><p>{ABOUT[l]}</p>
<h2>{u('credits', l)}</h2><p>{u('credits_v', l)}</p>
<p style="color:#b9a88a">{u('use', l)}</p>
</main><footer>© 2026 Bentevi Apps</footer></body></html>"""

def empacotar(z, l, shots, vid_src, teaser):
    z.parent.mkdir(parents=True, exist_ok=True)
    raiz = f"bentevi-presskit-{l}"
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.write(SITE / f"release-{l}.txt", f"{raiz}/release-{l}.txt")
        for f in sorted((SITE / "img").iterdir()):
            zf.write(f, f"{raiz}/logo-e-arte/{f.name}")
        for s in shots:
            zf.write(s, f"{raiz}/capturas/{s.name}")
        if vid_src:
            for fmt in ("horizontal", "vertical"):
                v = pathlib.Path(vid_src) / f"bentevi-testadores-{l}-{fmt}.mp4"
                if v.exists():
                    zf.write(v, f"{raiz}/videos/{v.name}", compress_type=zipfile.ZIP_STORED)
        if teaser and teaser.exists():
            zf.write(teaser, f"{raiz}/videos/teaser-em-breve-pt.mp4", compress_type=zipfile.ZIP_STORED)
    return z

def main():
    a = sys.argv[1:]
    def opt(n, d=None):
        if n in a:
            i = a.index(n); v = a[i + 1]; del a[i:i + 2]; return v
        return d
    cap_src, vid_src, zips = opt("--capturas"), opt("--videos"), opt("--zips")
    for sub in ("img", "fonts", "capturas", "videos"):
        (SITE / sub).mkdir(parents=True, exist_ok=True)
    for f in ("CrimsonText-Regular.ttf", "CrimsonText-Italic.ttf", "CrimsonText-SemiBold.ttf", "OFL.txt"):
        shutil.copy(FONTS / f, SITE / "fonts" / f)
    logos(SITE / "img")
    teaser = REPO / "marketing/em-breve/reels/bentevi-teaser-em-breve.mp4"
    for l in LANGS:
        shots = capturas(cap_src, SITE / "capturas" / l, l) if cap_src else []
        hv = pathlib.Path(vid_src or "/nada") / f"bentevi-testadores-{l}-horizontal.mp4"
        if hv.exists():
            video_site(hv, SITE / "videos" / f"bentevi-testadores-{l}-720p.mp4")
        (SITE / f"release-{l}.txt").write_text(release_txt(l), encoding="utf-8")
        (SITE / PAGE[l]).write_text(page(l, shots, hv.exists()), encoding="utf-8")
        # site: zip leve, sem vídeos (o site vai para o repositório); pasta do projeto: zip completo
        empacotar(SITE / f"bentevi-presskit-{l}.zip", l, shots, None, None)
        if zips:
            z = empacotar(pathlib.Path(zips) / f"bentevi-presskit-{l}-completo.zip", l, shots, vid_src, teaser)
            print("zip", z)
        print("ok", l, len(shots), "capturas")

if __name__ == "__main__":
    main()
