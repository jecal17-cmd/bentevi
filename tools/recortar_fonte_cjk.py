#!/usr/bin/env python3
"""Gera as fontes de apoio do chinês, japonês e coreano, só com os caracteres do jogo.

A Noto Serif CJK inteira tem dezenas de MB por idioma; recortada nos caracteres que as
traduções usam, cai para 100–200 KB em WOFF2. Rode de novo sempre que um .po mudar.

Origem das fontes: pacotes npm @fontsource/noto-serif-{sc,tc,jp,kr} (licença OFL),
que trazem a fonte em fatias .woff2. Uso:
  for r in sc tc jp kr; do npm pack @fontsource/noto-serif-$r@5.3.2; done
(a versão 6.0.0 vem com a fonte incompleta: faltam sinais como ！ e ， no chinês tradicional)
  python3 tools/recortar_fonte_cjk.py /pasta/com/os/tgz
"""
import pathlib
import sys
import tarfile
import tempfile

from fontTools import subset
from fontTools.merge import Merger
from fontTools.ttLib import TTFont

RAIZ = pathlib.Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "assets/fonts/cjk"
IDIOMAS = {"zh_CN": ("sc", "NotoSerifSC"), "zh_TW": ("tc", "NotoSerifTC"), "ja": ("jp", "NotoSerifJP"), "ko": ("kr", "NotoSerifKR")}
# Pontuação e sinais que podem surgir em textos montados (números, setas, aspas).
EXTRA = "，。、：；！？「」『』（）《》〈〉“”‘’…—–·・→ 　0123456789%"

sys.path.insert(0, str(RAIZ / "tools"))
import extrair_textos as E  # noqa: E402


def caracteres(idioma: str) -> set:
    trad = E.ler_po(E.LOCALE / f"{idioma}.po")
    return {c for t in trad.values() for c in t} | set(EXTRA)


def main(pasta: str) -> None:
    SAIDA.mkdir(parents=True, exist_ok=True)
    for idioma, (pacote, nome) in IDIOMAS.items():
        alvo = {ord(c) for c in caracteres(idioma) if ord(c) > 0x7F}
        tgz = next(pathlib.Path(pasta).glob(f"fontsource-noto-serif-{pacote}-*.tgz"))
        with tempfile.TemporaryDirectory() as tmp, tarfile.open(tgz) as tar:
            fatias = [m for m in tar.getmembers() if m.name.endswith("-400-normal.woff2")]
            tar.extractall(tmp, members=fatias, filter="data")
            pecas = []
            for m in fatias:
                f = TTFont(pathlib.Path(tmp) / m.name)
                uteis = alvo & set(f.getBestCmap())
                if not uteis:
                    continue
                opts = subset.Options()
                opts.layout_features = ["*"]
                opts.name_IDs = ["*"]
                opts.notdef_outline = True
                opts.hinting = False  # a fonte é desenhada em tamanho grande; hinting só pesa
                s = subset.Subsetter(opts)
                s.populate(unicodes=uteis)
                s.subset(f)
                f.flavor = None
                p = pathlib.Path(tmp) / f"peca{len(pecas)}.ttf"
                f.save(p)
                pecas.append(str(p))
            fonte = Merger().merge(pecas)
            # WOFF2 ocupa um quarto do TTF; o Godot lê direto.
            fonte.flavor = "woff2"
            destino = SAIDA / f"{nome}-bentevi.woff2"
            fonte.save(destino)
            faltam = alvo - set(TTFont(destino).getBestCmap())
            print(f"{idioma}: {len(alvo)} caracteres, {len(pecas)} fatias, {destino.stat().st_size // 1024} KB"
                  + (f", sem glifo: {''.join(sorted(map(chr, faltam)))}" if faltam else ""))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
