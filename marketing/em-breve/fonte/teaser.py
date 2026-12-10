"""Teaser vertical (1080x1920) do BENTEVI: arte do jogo + Gemini, narração ElevenLabs, sons do jogo."""
import subprocess, pathlib
from playwright.sync_api import sync_playwright
import gerar  # reaproveita CSS e marca

ART, EXTRA = gerar.ART, gerar.EXTRA
W, H, S = 1080, 1920, 1.12           # fundo renderizado 12% maior, para o zoom lento
TMP = pathlib.Path("/home/claude/mkt/teaser_tmp"); TMP.mkdir(exist_ok=True)
SND = "/home/claude/bentevi/assets/audio"
OFF = 0.8                              # atraso da narração

# (imagem, posição do recorte, zoom final, duração)
SEGS = [
    (f"{ART}/estacao_1924.jpg", "58% center", 1.07, 5.3),
    (f"{ART}/capa.jpg", "62% center", 1.08, 3.1),
    (f"{EXTRA}/poster_gemini.png", "center 30%", 1.07, 3.3),
    (f"{ART}/estacao_1899.jpg", "58% center", 1.07, 3.6),
    (f"{ART}/salao_1899.jpg", "42% center", 1.25, 2.1),
    (f"{ART}/coro_1924.jpg", "45% center", 1.08, 4.2),
    (f"{ART}/capa.jpg", "13% 62%", 1.10, 2.8),
    ("TITLE", "", 1.04, 5.0),
]
CAPS = [  # (início, fim, texto)
    (0.9, 4.0, "Minas Gerais, 1924."), (4.1, 5.9, "Uma estação vazia."),
    (6.2, 8.9, "Um casarão fechado<br>há 25 anos."),
    (9.2, 12.4, "Toda foto que eu revelo<br>mostra o mesmo dia…"),
    (12.5, 15.9, "<span class='y'>14 de agosto de 1899.</span>"),
    (16.1, 18.0, "E eu posso <i class='y'>entrar</i> nelas."),
    (18.3, 20.8, "31 homens morreram naquele dia."), (20.85, 22.3, "Ninguém se lembra por quê."),
    (22.8, 25.2, "Mas o pássaro <span class='y'>viu tudo</span>."),
]

def html(body, w, h, transparent=False):
    bg = "html,body{background:transparent!important}" if transparent else ""
    return f"<html><head><meta charset='utf-8'><style>:root{{--w:{w}px;--h:{h}px}}{gerar.BASE_CSS}{bg}</style></head><body>{body}</body></html>"

def bg_body(img, pos):
    if img == "TITLE":
        return f"""<div class="bg" style="background-image:url({ART}/capa.jpg);background-position:13% 62%;filter:brightness(.35) blur(2px)"></div>
<div class="vig"></div>
<div class="center" style="top:{int(700*S)}px"><div class="logo" style="font-size:{int(140*S)}px">Bentevi</div>
<div class="tag" style="font-size:{int(54*S)}px">O pássaro viu tudo.</div>
<div style="margin-top:{int(70*S)}px"><span class="breve" style="font-size:{int(46*S)}px">Em breve</span></div></div>
{gerar.marca(f"left:0;right:0;justify-content:center;bottom:{int(330*S)}px;font-size:{int(26*S)}px")}"""
    return f"""<div class="bg" style="background-image:url({img});background-position:{pos}"></div>
<div class="vig"></div><div class="fade-bot" style="height:34%"></div><div class="fade-top" style="height:18%"></div><div class="grain"></div>"""

def cap_body(t):
    return f"""<div class="center" style="bottom:430px;font-size:62px;line-height:1.25;padding:0 70px;
text-shadow:0 3px 14px #000,0 0 30px #000">{t}</div>"""

def render():
    with sync_playwright() as p:
        b = p.chromium.launch()
        def shot(body, w, h, path, transparent=False):
            f = TMP / (path.stem + ".html"); f.write_text(html(body, w, h, transparent))
            pg = b.new_page(viewport={"width": w, "height": h}); pg.goto(f"file://{f}"); pg.wait_for_timeout(400)
            pg.screenshot(path=str(path), omit_background=transparent); pg.close()
        for i, (img, pos, _, _) in enumerate(SEGS):
            shot(bg_body(img, pos), int(W*S), int(H*S), TMP / f"bg{i}.png")
        for i, (_, _, t) in enumerate(CAPS):
            shot(cap_body(t), W, H, TMP / f"cap{i}.png", transparent=True)
        b.close()

def video(out):
    XF = 0.5
    args, filt = ["ffmpeg", "-y"], []
    for i, (_, _, z, d) in enumerate(SEGS):
        L = d + (XF if i < len(SEGS) - 1 else 0)
        args += ["-loop", "1", "-t", f"{L}", "-framerate", "30", "-i", str(TMP / f"bg{i}.png")]
        # zoom lento: de 1/S até z/S do quadro renderizado, centralizado
        zs, ze = 1.0, z
        filt.append(f"[{i}:v]scale=w='trunc({W}*({zs}+({ze}-{zs})*t/{L})/2)*2':h='trunc({H}*({zs}+({ze}-{zs})*t/{L})/2)*2':eval=frame:flags=bicubic,"
                    f"crop={W}:{H},setsar=1,format=yuv420p,fps=30[s{i}]")
    # o scale acima reduz o quadro de 1.12x para ~1.0x..z; garantir que nunca fica menor que W×H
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
    # áudio
    ai = n + len(CAPS)
    snd = [("/home/claude/mkt/audio/narracao.mp3", OFF, 1.0),
           (f"{SND}/music_menu.ogg", 0, 0.22), (f"{SND}/music_menu.ogg", 16, 0.22),
           (f"{SND}/amb_1924.ogg", 0, 0.35), (f"{SND}/shutter.ogg", 12.2, 0.8), (f"{SND}/reveal.ogg", 12.5, 0.6),
           (f"{SND}/enter_past.ogg", 15.9, 0.8), (f"{SND}/sino_grande.ogg", 18.2, 0.7),
           (f"{SND}/bird.ogg", 22.5, 0.9), (f"{SND}/bird.ogg", 26.0, 0.7)]
    labels = []
    for j, (f, st, vol) in enumerate(snd):
        args += ["-i", f]
        ms = int(st * 1000)
        filt.append(f"[{ai+j}:a]aformat=sample_rates=44100:channel_layouts=stereo,volume={vol},adelay={ms}|{ms}[a{j}]")
        labels.append(f"[a{j}]")
    filt.append(f"{''.join(labels)}amix=inputs={len(labels)}:normalize=0:duration=longest,atrim=0:{total},afade=out:st={total-1.5}:d=1.5,"
                f"alimiter=limit=0.95[aout]")
    filt.append(f"[{cur}]fade=in:st=0:d=0.6,trim=0:{total}[vout]")
    args += ["-filter_complex", ";".join(filt), "-map", "[vout]", "-map", "[aout]",
             "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", "-profile:v", "high",
             "-c:a", "aac", "-b:a", "192k", "-ac", "2", "-movflags", "+faststart", "-t", f"{total}", out]
    subprocess.run(args, check=True)

if __name__ == "__main__":
    render()
    video("/home/claude/mkt/out/reels/bentevi-teaser-em-breve.mp4")
