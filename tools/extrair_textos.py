#!/usr/bin/env python3
"""Extrai os textos do jogo para locale/bentevi.pot e confere as traduções.

O texto em português, escrito no código, é a chave de tradução (msgid). Por isso
não há tabela de IDs para manter: basta escrever o texto em português e rodar
este script, que lista o que ainda falta traduzir em cada idioma.

Uso:
  python3 tools/extrair_textos.py            # gera o .pot e mostra o que falta
  python3 tools/extrair_textos.py --estrito  # sai com erro se faltar tradução
"""
import glob
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LOCALE = RAIZ / "locale"
IDIOMAS = ["en", "zh_CN", "zh_TW", "ja", "ko"]

# Arquivos que só têm nomes técnicos (estilos, barramentos de som, caminhos).
IGNORAR_ARQUIVOS = {"theme_factory.gd", "audio.gd", "art.gd", "scene_art.gd", "ripple.gd", "clock_face.gd"}
# Textos com cara de frase que não aparecem na tela.
IGNORAR = {
    "Hotspot", "SelectedButton", "Button", "Label", "Music", "SFX", "GL Compatibility",
    "%dh%02d", "BENTEVI", "Bentevi Apps", "L-E-T-E", "…", "Não foi possível salvar: %s",
    # Compra no app: nome do plugin e aviso que só vai para o log.
    "GodotGooglePlayBilling", "Confirmação da compra falhou: %s", "v%s · Bentevi Apps",
    # Nomes dos outros jogos (Content.OTHER_GAMES): iguais em todos os idiomas.
    "Quitanda Zen", "Vertente", "Cobertura", "Correnteza", "Lume: o Canto Perdido", "Ler Brincando",
    # Códigos de idioma e nomes de sistema.
    "pt_BR", "zh_CN", "zh_TW", "TW", "HK", "MO", "Hant", "Windows", "macOS", "Linux",
    "Português", "English", "Language", " · Language", "%s:  %s",
    # Iguais em todos os idiomas: nomes próprios pintados na arte, latim, números romanos,
    # letras do cadeado, códigos de puzzle e o que vem pintado no rótulo.
    "Joaquim", "Ester", "Augusto", "Celeste", "L.", "A. M.", "37 gr.", "† 14 · VIII · 1899",
    "Lírio-Cravo-Rosa", "SOBAMESA", "linha ", "— C.", "Lactuca", "Passiflora", "Erythrina", "Melissa", "Tilia", "Humulus", "Eschscholzia",
    "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII",
    # Capítulo 4: números romanos das abas do genuflexório, código das cordas e a assinatura do bilhete.
    "II", "III", "IV", "VI", "VII", "VIII", "IX", "X", "Grande-Pequeno-Médio", "— J. M.",
}
IGNORAR |= set("ABCDEFGHIJLMNOPRSTUV")
STRING = re.compile(r'"((?:[^"\\\n]|\\.)*)"')


def gd_unescape(s: str) -> str:
    return re.sub(r'\\(.)', lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def po_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t")


def po_unescape(s: str) -> str:
    return re.sub(r'\\(.)', lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def traduzivel(s: str) -> bool:
    if s in IGNORAR or s.startswith(("res://", "user://")):
        return False
    letras = re.sub(r"%[-0-9.]*[sdf]", "", s)
    if not re.search(r"[A-Za-zÀ-ÿ]", letras):
        return False
    # ids e chaves: tudo minúsculo, sem espaço nem acento.
    return bool(re.search(r"[A-ZÀ-ÿ ]", s))


def extrair() -> dict:
    textos: dict = {}
    for f in sorted(glob.glob(str(RAIZ / "scripts/**/*.gd"), recursive=True)):
        p = pathlib.Path(f)
        if "debug" in p.parts or p.name in IGNORAR_ARQUIVOS:
            continue
        for n, linha in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if linha.lstrip().startswith("#"):
                continue
            for bruto in STRING.findall(linha.split(" # ")[0]):
                s = gd_unescape(bruto)
                if traduzivel(s):
                    textos.setdefault(s, []).append(f"{p.relative_to(RAIZ)}:{n}")
    return textos


def ler_po(caminho: pathlib.Path) -> dict:
    """Lê um .po simples (msgid/msgstr numa linha cada, como este script grava)."""
    trad, msgid = {}, None
    if not caminho.exists():
        return trad
    for linha in caminho.read_text(encoding="utf-8").splitlines():
        linha = linha[3:] if linha.startswith("#~ ") else linha
        if linha.startswith("msgid "):
            msgid = po_unescape(linha[7:-1])
        elif linha.startswith("msgstr ") and msgid:
            v = po_unescape(linha[8:-1])
            if v:
                trad[msgid] = v
            msgid = None
    return trad


def gravar_po(caminho: pathlib.Path, idioma: str, textos: dict, trad: dict) -> None:
    cab = ['msgid ""', 'msgstr ""', '"Content-Type: text/plain; charset=UTF-8\\n"']
    if idioma:
        cab.append(f'"Language: {idioma}\\n"')
    linhas = cab + [""]
    for s, onde in textos.items():
        linhas.append("#: " + " ".join(onde[:3]))
        linhas.append(f'msgid "{po_escape(s)}"')
        linhas.append(f'msgstr "{po_escape(trad.get(s, ""))}"')
        linhas.append("")
    # Traduções de textos que saíram do código ficam guardadas como obsoletas (#~):
    # o Godot as ignora, mas voltam sozinhas se o texto voltar.
    for s in [s for s in trad if s not in textos]:
        linhas += [f'#~ msgid "{po_escape(s)}"', f'#~ msgstr "{po_escape(trad[s])}"', ""]
    caminho.write_text("\n".join(linhas), encoding="utf-8")


def conferir_formato(s: str, t: str) -> bool:
    """A tradução precisa ter os mesmos %s/%d, na mesma ordem, senão o jogo quebra."""
    fmt = re.compile(r"%[-0-9.]*[sdf]")
    return fmt.findall(s) == fmt.findall(t)


def main() -> int:
    LOCALE.mkdir(exist_ok=True)
    textos = extrair()
    gravar_po(LOCALE / "bentevi.pot", "", textos, {})
    falhou = False
    print(f"{len(textos)} textos em português.")
    for idioma in IDIOMAS:
        caminho = LOCALE / f"{idioma}.po"
        trad = ler_po(caminho)
        faltam = [s for s in textos if s not in trad]
        ruins = [s for s in textos if s in trad and not conferir_formato(s, trad[s])]
        sobras = [s for s in trad if s not in textos]
        gravar_po(caminho, idioma, textos, trad)
        print(f"  {idioma:6s} faltam {len(faltam):3d} · formato errado {len(ruins)} · sem uso {len(sobras)}")
        for s in ruins:
            print(f"    formato: {s!r}")
        if faltam or ruins:
            falhou = True
    return 1 if (falhou and "--estrito" in sys.argv) else 0


if __name__ == "__main__":
    sys.exit(main())
