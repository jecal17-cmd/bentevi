# Ferramenta da 0.5.2: garante a compressão certa nas imagens (o padrão do project.godot
# não foi aplicado pelo Godot às imagens novas). Rodar depois de "godot --headless --import"
# e importar de novo. Cenas: WebP 65% (era 78%; baixou para caber nos 35 MiB, meta que subiu para 80 MB na 0.6.3). Zooms e ilustrações de painel: no máximo 1280 px.
import glob, re, pathlib
ART = pathlib.Path(__file__).resolve().parent.parent / "assets/art"
ZOOMS = ("_zoom", "fim_", "frasco_zoom", "registro_zoom", "herbario_livro", "menina_")
for f in glob.glob(str(ART / "*.jpg.import")):
    s = open(f).read()
    s = re.sub(r"^compress/mode=\d+", "compress/mode=1", s, flags=re.M)
    s = re.sub(r"^compress/lossy_quality=.*", "compress/lossy_quality=0.65", s, flags=re.M)
    name = pathlib.Path(f).name
    if any(z in name for z in ZOOMS):
        s = re.sub(r"^process/size_limit=\d+", "process/size_limit=1280", s, flags=re.M)
    open(f, "w").write(s)
