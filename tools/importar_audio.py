#!/usr/bin/env python3
"""Importa a trilha e os efeitos gerados no ElevenLabs (fluxo "BENTEVI — trilha e efeitos").

O nó "Juntar trilha e efeitos num arquivo" do fluxo entrega um só MP3 com os 20 sons
na ordem de NOMES, separados por 3 s de silêncio. Um arquivo só porque a sessão não
consegue baixar do ElevenLabs: o usuário baixa e manda, e aqui ele é cortado.

Uso: python3 tools/importar_audio.py bentevi_audio.mp3
Saída: assets/audio/<nome>.ogg (substitui os sons sintetizados de gen_audio.py; os
sinos e os apitos do prólogo continuam sintetizados, porque o puzzle depende da altura
exata de cada um). O original fica em assets_src/audio/.
Precisa de numpy e ffmpeg com libvorbis.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import wave

import numpy as np

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "audio")
SRC = os.path.join(ROOT, "assets_src", "audio")
SR = 44100

# Mesma ordem das entradas a01..a20 do nó que junta os sons.
NOMES = ["music_menu", "amb_1924", "amb_1899",
         "drawer", "lock_open", "lock_fail", "pickup", "page", "shutter", "reveal",
         "enter_past", "leave_past", "bird", "whistle", "match", "coffin", "chime",
         "name", "balanca", "pilao"]
MUSICAS = {"music_menu", "amb_1924", "amb_1899"}
# Fundo mais baixo que o menu, para os efeitos e o texto não brigarem com a música.
ALVO_DB = {"music_menu": -16.0, "amb_1924": -22.0, "amb_1899": -22.0}
CROSSFADE = 4.0


def ler(path: str) -> np.ndarray:
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "a.wav")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", path, "-ac", "2", "-ar", str(SR), wav], check=True)
        with wave.open(wav) as w:
            data = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16)
    return data.reshape(-1, 2).astype(np.float32) / 32768.0


def gravar_ogg(x: np.ndarray, path: str, mono: bool) -> None:
    if mono:
        x = x.mean(axis=1, keepdims=True)
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "a.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(pcm.shape[1])
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        # Qualidade 3 (~110 kbps estéreo) mantém a web e o APK dentro da meta de tamanho.
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "3", path], check=True)


def cortar(x: np.ndarray) -> list:
    """Divide nos silêncios de pelo menos 2,5 s (os separadores de 3 s do nó)."""
    nivel = np.abs(x).max(axis=1)
    janela = int(SR * 0.05)
    n = len(nivel) // janela
    alto = nivel[: n * janela].reshape(n, janela).max(axis=1) > 10 ** (-60 / 20)
    pedacos, inicio, quietos = [], None, 0
    for i, a in enumerate(alto):
        if a:
            if inicio is None:
                inicio = i
            quietos = 0
        elif inicio is not None:
            quietos += 1
            if quietos * 0.05 >= 2.5:
                pedacos.append(x[inicio * janela:(i - quietos + 1) * janela])
                inicio, quietos = None, 0
    if inicio is not None:
        pedacos.append(x[inicio * janela:])
    return pedacos


def rms_db(x: np.ndarray) -> float:
    return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)


def laco(x: np.ndarray) -> np.ndarray:
    """O fim entra em fade sobre o começo: a música volta ao início sem emenda audível."""
    n = int(SR * CROSSFADE)
    if len(x) < 3 * n:
        return x
    t = np.linspace(0, 1, n)[:, None]
    cabeca = x[:n] * np.sqrt(t) + x[-n:] * np.sqrt(1 - t)
    return np.concatenate([cabeca, x[n:-n]])


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    x = ler(sys.argv[1])
    pedacos = cortar(x)
    if len(pedacos) != len(NOMES):
        sys.exit(f"Esperava {len(NOMES)} sons, achei {len(pedacos)}. Confira o arquivo do nó.")
    os.makedirs(SRC, exist_ok=True)
    shutil.copy(sys.argv[1], os.path.join(SRC, "elevenlabs_trilha_efeitos.mp3"))
    for nome, p in zip(NOMES, pedacos):
        if nome in MUSICAS:
            p = p * 10 ** ((ALVO_DB[nome] - rms_db(p)) / 20)
            p = laco(p)
        else:
            # Pico em -3 dB: os efeitos ficam no mesmo volume entre si.
            p = p * (10 ** (-3 / 20) / max(np.abs(p).max(), 1e-6))
        destino = os.path.join(OUT, nome + ".ogg")
        gravar_ogg(p, destino, mono=nome not in MUSICAS)
        print(f"{nome}: {len(p) / SR:.1f} s, {os.path.getsize(destino) / 1024:.0f} KiB")


if __name__ == "__main__":
    main()
