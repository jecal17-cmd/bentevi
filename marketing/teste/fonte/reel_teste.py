"""Reel "Procuram-se testadores" do BENTEVI nos 6 idiomas, vertical (9:16) e horizontal (16:9).

Sem narração, de propósito: a voz só existe em português (ElevenLabs) e reel é visto no mudo.
O texto na tela carrega a história; o som vem do próprio jogo (assets/audio).

Uso:  python3 reel_teste.py --fontes /pasta/fontsource --saida /pasta [idioma ...] [--so vertical|horizontal]
"""
import sys, pathlib, subprocess, tempfile
from playwright.sync_api import sync_playwright
import gerar_teste as G
from textos import T, REEL, REEL_TIMES, LANGS

ART = G.ART
SND = G.AQUI.parents[2] / "assets" / "audio"
S = 1.12   # fundo renderizado 12% maior, para o zoom lento

# (imagem, posição do recorte na vertical, zoom final, duração)
SEGS = [
    ("estacao_1924.jpg", "58% center", 1.07, 3.5),
    ("capa.jpg", "62% center", 1.08, 3.2),
    ("relogios_1924.jpg", "55% center", 1.10, 3.2),
    ("estacao_1899.jpg", "58% center", 1.07, 2.8),
    ("salao_1899.jpg", "42% center", 1.18, 2.6),
    ("frascos_zoom_1924.jpg", "50% center", 1.06, 1.6),
    ("parede_zoom.jpg", "45% center", 1.06, 1.5),
    ("viga_zoom.jpg", "50% center", 1.06, 1.6),
    ("FIM", "", 1.03, 5.5),
]
TRANS = {3: "fadewhite", 8: "fadeblack"}   # 1924 -> 1899 com clarão; o resto em fusão

def end_card(l, w, h):
    vert = h > w
    cta = T["cta"][l] if vert else T["cta_post"][l]
    k = S * (1.25 if vert else 1)   # no celular em pé, letra maior para ler sem pausar
    return f"""<div class="bg" style="background-image:url({ART}/capa.jpg);background-position:13% 62%;filter:brightness(.32) blur(2px)"></div>
<div class="vig"></div>
<div class="center" style="top:{int((560 if vert else 150)*S)}px;padding:0 {int(80*k)}px">
<div class="logo" style="font-size:{int(124*S)}px">Bentevi</div>
<div class="tag" style="font-size:{int(G.CJK_SCALE[l]*50*k)}px">{T['tag'][l]}</div>
<div style="margin-top:{int(60*k)}px"><span class="breve" style="font-size:{int(G.CJK_SCALE[l]*(30 if vert else 38)*k)}px;white-space:nowrap">{T['kicker'][l]}</span></div>
<div style="font-size:{int(G.CJK_SCALE[l]*70*k)}px;font-weight:600;line-height:1.18;margin:{int(36*k)}px 0 {int(20*k)}px">{T['title'][l]}</div>
<div style="font-size:{int(G.CJK_SCALE[l]*34*k)}px;color:#d8c9a8">{T['sub'][l]}</div>
<div class="y" style="font-size:{int(G.CJK_SCALE[l]*40*k)}px;margin-top:{int(30*k)}px">{cta}</div></div>
{G.marca(f"left:0;right:0;justify-content:center;bottom:{int((260 if vert else 70)*S)}px;font-size:{int(26*k)}px")}"""

def bg_body(img, pos, l, w, h):
    if img == "FIM":
        return end_card(l, w, h)
    if h > w:
        # Vertical: a arte do jogo é 16:9; cortar para 9:16 jogava fora dois terços da cena.
        # Ela aparece inteira, como uma fotografia, sobre um fundo desfocado da mesma imagem.
        W, H = int(w * S), int(h * S)
        ih = int(W * 9 / 16)
        top = int(H * 0.42 - ih / 2)
        return f"""<div class="bg" style="background-image:url({ART}/{img});filter:blur(28px) brightness(.35);transform:scale(1.1)"></div>
<div class="vig"></div>
<div style="position:absolute;left:0;top:{top}px;width:{W}px;height:{ih}px;background:url({ART}/{img}) center/cover;
 box-shadow:0 0 0 3px rgba(239,228,204,.18),0 30px 80px rgba(0,0,0,.85)"></div>
<div class="center" style="top:{int(H*0.10)}px"><div class="logo" style="font-size:{int(70*S)}px">Bentevi</div></div>
<div class="grain"></div>"""
    return f"""<div class="bg" style="background-image:url({ART}/{img});background-position:{pos}"></div>
<div class="vig"></div><div class="fade-bot" style="height:34%"></div><div class="fade-top" style="height:18%"></div><div class="grain"></div>"""

def cap_body(text, l, vert):
    size = int(G.CJK_SCALE[l] * (64 if vert else 56))
    bottom = 430 if vert else 120
    return f"""<div class="center" style="bottom:{bottom}px;font-size:{size}px;line-height:1.25;padding:0 70px;
text-shadow:0 3px 14px #000,0 0 30px #000">{text}</div>"""

def render(l, w, h, tmp, browser):
    vert = h > w
    links, css = G.font_css(l)
    def shot(body, W, H, path, transparent=False):
        bgc = "html,body{background:transparent!important}" if transparent else ""
        f = tmp / (path.stem + ".html")
        f.write_text(f"<html><head><meta charset='utf-8'>{links}<style>:root{{--w:{W}px;--h:{H}px}}{G.base.BASE_CSS}{css}{bgc}</style></head><body>{body}</body></html>", encoding="utf-8")
        pg = browser.new_page(viewport={"width": W, "height": H}); pg.goto(f.as_uri())
        pg.evaluate("document.fonts.ready"); pg.wait_for_timeout(500)
        pg.screenshot(path=str(path), omit_background=transparent); pg.close()
    for i, (img, pos, _, _) in enumerate(SEGS):
        shot(bg_body(img, pos, l, w, h), int(w * S), int(h * S), tmp / f"bg{i}.png")
    for i, (key, _, _) in enumerate(REEL_TIMES):
        shot(cap_body(REEL[key][l], l, vert), w, h, tmp / f"cap{i}.png", transparent=True)

def video(w, h, tmp, out):
    XF = 0.5
    args, filt = ["ffmpeg", "-y", "-loglevel", "error"], []
    for i, (_, _, z, d) in enumerate(SEGS):
        if h > w:
            z = 1 + (z - 1) * 0.4   # vertical: zoom curto, para a cena não perder as bordas
        L = d + (XF if i < len(SEGS) - 1 else 0)
        args += ["-loop", "1", "-t", f"{L}", "-framerate", "30", "-i", str(tmp / f"bg{i}.png")]
        filt.append(f"[{i}:v]scale=w='trunc({w}*(1+({z}-1)*t/{L})/2)*2':h='trunc({h}*(1+({z}-1)*t/{L})/2)*2':eval=frame:flags=bicubic,"
                    f"crop={w}:{h},setsar=1,format=yuv420p,fps=30[s{i}]")
    cur, t = "s0", 0.0
    for i in range(1, len(SEGS)):
        t += SEGS[i - 1][3]
        filt.append(f"[{cur}][s{i}]xfade=transition={TRANS.get(i, 'fade')}:duration={XF}:offset={t:.2f}[x{i}]"); cur = f"x{i}"
    n, total = len(SEGS), sum(s[3] for s in SEGS)
    for k, (_, a, e) in enumerate(REEL_TIMES):
        args += ["-loop", "1", "-framerate", "30", "-t", f"{total}", "-i", str(tmp / f"cap{k}.png")]
        filt.append(f"[{n+k}:v]format=rgba,fade=in:st={a}:d=0.3:alpha=1,fade=out:st={e-0.3}:d=0.3:alpha=1[c{k}]")
        filt.append(f"[{cur}][c{k}]overlay=0:0:enable='between(t,{a},{e})'[o{k}]"); cur = f"o{k}"
    ai = n + len(REEL_TIMES)
    # momentos do som casam com os cortes: obturador e revelação antes do clarão, entrada no passado no salão
    snd = [("music_menu.ogg", 0, 0.30), ("amb_1924.ogg", 0, 0.30), ("tick.ogg", 6.9, 0.5),
           ("shutter.ogg", 9.3, 0.8), ("reveal.ogg", 9.6, 0.6), ("enter_past.ogg", 12.5, 0.8),
           ("pickup.ogg", 15.4, 0.6), ("chime.ogg", 16.9, 0.5), ("sino_grande.ogg", 18.3, 0.6),
           ("bird.ogg", 20.4, 0.9), ("bird.ogg", 23.2, 0.7)]
    labels = []
    for j, (f, st, vol) in enumerate(snd):
        args += ["-i", str(SND / f)]
        ms = int(st * 1000)
        filt.append(f"[{ai+j}:a]aformat=sample_rates=44100:channel_layouts=stereo,volume={vol},adelay={ms}|{ms}[a{j}]")
        labels.append(f"[a{j}]")
    filt.append(f"{''.join(labels)}amix=inputs={len(labels)}:normalize=0:duration=longest,atrim=0:{total},"
                f"afade=out:st={total-1.5}:d=1.5,alimiter=limit=0.95[aout]")
    filt.append(f"[{cur}]fade=in:st=0:d=0.6,trim=0:{total}[vout]")
    args += ["-filter_complex", ";".join(filt), "-map", "[vout]", "-map", "[aout]",
             "-c:v", "libx264", "-preset", "medium", "-crf", "21", "-pix_fmt", "yuv420p", "-profile:v", "high",
             "-c:a", "aac", "-b:a", "160k", "-ac", "2", "-movflags", "+faststart", "-t", f"{total}", str(out)]
    subprocess.run(args, check=True)

if __name__ == "__main__":
    a = sys.argv[1:]
    def opt(name, default=None):
        if name in a:
            i = a.index(name); v = a[i + 1]; del a[i:i + 2]; return v
        return default
    G.FONTES = opt("--fontes")
    saida = pathlib.Path(opt("--saida", str(G.OUT / "reels")))
    so = opt("--so")
    langs = [x for x in a if x in LANGS] or LANGS
    formatos = [("vertical", 1080, 1920), ("horizontal", 1920, 1080)]
    if so:
        formatos = [f for f in formatos if f[0] == so]
    with sync_playwright() as p:
        chrome = pathlib.Path("/opt/pw-browsers/chromium")
        b = p.chromium.launch(executable_path=str(chrome)) if chrome.exists() else p.chromium.launch()
        for l in langs:
            for nome, w, h in formatos:
                tmp = pathlib.Path(tempfile.mkdtemp(prefix=f"reel-{l}-{nome}-"))
                render(l, w, h, tmp, b)
                out = saida / f"bentevi-testadores-{l}-{nome}.mp4"; out.parent.mkdir(parents=True, exist_ok=True)
                video(w, h, tmp, out); print("ok", out)
        b.close()
