"""Teaser horizontal (1920x1080) do BENTEVI: mesma narração, legendas e sons do teaser vertical,
com a arte inteira na horizontal (as cenas do jogo já são 16:9, então nada é cortado)."""
import subprocess, pathlib, sys
from playwright.sync_api import sync_playwright

RAIZ = pathlib.Path(__file__).resolve().parents[3]          # raiz do repositório
MKT = RAIZ / "marketing/em-breve"
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import gerar
# gerar.py aponta para as pastas da sessão antiga; troca pelos caminhos do repositório
CSS = gerar.BASE_CSS.replace("/home/claude/bentevi", str(RAIZ))
ART, EXTRA = f"file://{RAIZ}/assets/art", f"file://{MKT}/extra"
MARCA = gerar.marca("").replace(gerar.ART, ART)

W, H, S = 1920, 1080, 1.12
TMP = pathlib.Path("/tmp/teaser_h"); TMP.mkdir(exist_ok=True)
SND = RAIZ / "assets/audio"
OFF = 0.8

# (imagem, foco do zoom x/y em 0..1, zoom final, duração) — mesmas durações do vertical,
# para a narração cair nos mesmos cortes. O pôster vertical virou a arte horizontal da câmera.
SEGS = [
    (f"{ART}/estacao_1924.jpg", (0.55, 0.5), 1.07, 5.3),
    (f"{ART}/capa.jpg", (0.6, 0.45), 1.08, 3.1),
    (f"{EXTRA}/camera_gemini.jpg", (0.4, 0.4), 1.07, 3.3),
    (f"{ART}/estacao_1899.jpg", (0.55, 0.5), 1.07, 3.6),
    (f"{ART}/salao_1899.jpg", (0.42, 0.5), 1.25, 2.1),
    (f"{ART}/coro_1924.jpg", (0.45, 0.5), 1.08, 4.2),
    (f"{ART}/capa.jpg", (0.12, 0.62), 1.18, 2.8),          # aproxima do bem-te-vi
    ("TITLE", (0.5, 0.5), 1.04, 5.0),
]
CAPS = [
    (0.9, 4.0, "Minas Gerais, 1924."), (4.1, 5.9, "Uma estação vazia."),
    (6.2, 8.9, "Um casarão fechado há 25 anos."),
    (9.2, 12.4, "Toda foto que eu revelo<br>mostra o mesmo dia…"),
    (12.5, 15.9, "<span class='y'>14 de agosto de 1899.</span>"),
    (16.1, 18.0, "E eu posso <i class='y'>entrar</i> nelas."),
    (18.3, 20.8, "31 homens morreram naquele dia."), (20.85, 22.3, "Ninguém se lembra por quê."),
    (22.8, 25.2, "Mas o pássaro <span class='y'>viu tudo</span>."),
]

def html(body, w, h, transparent=False):
    bg = "html,body{background:transparent!important}" if transparent else ""
    return f"<html><head><meta charset='utf-8'><style>:root{{--w:{w}px;--h:{h}px}}{CSS}{bg}</style></head><body>{body}</body></html>"

def bg_body(img):
    if img == "TITLE":
        marca = MARCA.replace('style=""', f'style="left:0;right:0;justify-content:center;bottom:{int(90*S)}px;font-size:{int(26*S)}px"')
        return f"""<div class="bg" style="background-image:url({ART}/capa.jpg);background-position:center;filter:brightness(.35) blur(2px)"></div>
<div class="vig"></div>
<div class="center" style="top:{int(330*S)}px"><div class="logo" style="font-size:{int(150*S)}px">Bentevi</div>
<div class="tag" style="font-size:{int(56*S)}px">O pássaro viu tudo.</div>
<div style="margin-top:{int(60*S)}px"><span class="breve" style="font-size:{int(44*S)}px">Em breve</span></div></div>
{marca}"""
    # imagem inteira (cover num quadro 16:9 da mesma proporção) e degradê só embaixo, atrás da legenda
    return f"""<div class="bg" style="background-image:url({img});background-position:center"></div>
<div class="vig"></div><div class="fade-bot" style="height:30%"></div><div class="grain"></div>"""

def cap_body(t):
    return f"""<div class="center" style="bottom:90px;font-size:60px;line-height:1.2;padding:0 160px;
text-shadow:0 3px 14px #000,0 0 30px #000">{t}</div>"""

def render():
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path="/opt/pw-browsers/chromium")  # navegador já instalado na máquina
        def shot(body, w, h, path, transparent=False):
            f = TMP / (path.stem + ".html"); f.write_text(html(body, w, h, transparent))
            pg = b.new_page(viewport={"width": w, "height": h}); pg.goto(f"file://{f}"); pg.wait_for_timeout(500)
            pg.screenshot(path=str(path), omit_background=transparent); pg.close()
        for i, (img, *_ ) in enumerate(SEGS):
            shot(bg_body(img), int(W*S), int(H*S), TMP / f"bg{i}.png")
        for i, (_, _, t) in enumerate(CAPS):
            shot(cap_body(t), W, H, TMP / f"cap{i}.png", transparent=True)
        b.close()

def video(out):
    XF = 0.5
    args, filt = ["ffmpeg", "-y"], []
    for i, (_, (fx, fy), z, d) in enumerate(SEGS):
        L = d + (XF if i < len(SEGS) - 1 else 0)
        args += ["-loop", "1", "-t", f"{L}", "-framerate", "30", "-i", str(TMP / f"bg{i}.png")]
        # zoom lento de 1.0 a z, recortando em volta do ponto de foco (fx, fy)
        k = f"(1+({z}-1)*t/{L})"
        filt.append(f"[{i}:v]scale=w='trunc({W}*{k}/2)*2':h='trunc({H}*{k}/2)*2':eval=frame:flags=bicubic,"
                    f"crop={W}:{H}:x='(iw-{W})*{fx}':y='(ih-{H})*{fy}',setsar=1,format=yuv420p,fps=30[s{i}]")
    cur, t = "s0", 0.0
    for i in range(1, len(SEGS)):
        t += SEGS[i - 1][3]
        trans = "fadewhite" if i == 3 else ("circleclose" if i == 7 else "fade")
        filt.append(f"[{cur}][s{i}]xfade=transition={trans}:duration={XF}:offset={t:.2f}[x{i}]"); cur = f"x{i}"
    n = len(SEGS)
    for k, (a, e, _) in enumerate(CAPS):
        args += ["-loop", "1", "-framerate", "30", "-t", "31", "-i", str(TMP / f"cap{k}.png")]
        filt.append(f"[{n+k}:v]format=rgba,fade=in:st={a}:d=0.3:alpha=1,fade=out:st={e-0.3}:d=0.3:alpha=1[c{k}]")
        filt.append(f"[{cur}][c{k}]overlay=0:0:shortest=0:enable='between(t,{a},{e})'[o{k}]"); cur = f"o{k}"
    total = sum(s[3] for s in SEGS)
    ai = n + len(CAPS)
    snd = [(MKT / "audio/narracao.mp3", OFF, 1.0),
           (SND / "music_menu.ogg", 0, 0.22), (SND / "music_menu.ogg", 16, 0.22),
           (SND / "amb_1924.ogg", 0, 0.35), (SND / "shutter.ogg", 12.2, 0.8), (SND / "reveal.ogg", 12.5, 0.6),
           (SND / "enter_past.ogg", 15.9, 0.8), (SND / "sino_grande.ogg", 18.2, 0.7),
           (SND / "bird.ogg", 22.5, 0.9), (SND / "bird.ogg", 26.0, 0.7)]
    labels = []
    for j, (f, st, vol) in enumerate(snd):
        args += ["-i", str(f)]
        ms = int(st * 1000)
        filt.append(f"[{ai+j}:a]aformat=sample_rates=44100:channel_layouts=stereo,volume={vol},adelay={ms}|{ms}[a{j}]")
        labels.append(f"[a{j}]")
    filt.append(f"{''.join(labels)}amix=inputs={len(labels)}:normalize=0:duration=longest,atrim=0:{total},afade=out:st={total-1.5}:d=1.5,"
                f"alimiter=limit=0.95[aout]")
    filt.append(f"[{cur}]fade=in:st=0:d=0.6,trim=0:{total}[vout]")
    args += ["-filter_complex", ";".join(filt), "-map", "[vout]", "-map", "[aout]",
             "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p", "-profile:v", "high",
             "-c:a", "aac", "-b:a", "192k", "-ac", "2", "-movflags", "+faststart", "-t", f"{total}", str(out)]
    subprocess.run(args, check=True)

if __name__ == "__main__":
    render()
    video(MKT / "youtube/bentevi-teaser-em-breve-16x9.mp4")
