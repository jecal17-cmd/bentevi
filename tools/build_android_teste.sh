#!/usr/bin/env bash
# Gera o APK de teste com todos os capítulos liberados (preset "Android Teste").
# Uso: GODOT=/caminho/godot KEYSTORE=/caminho/bentevi-teste.keystore tools/build_android_teste.sh
# Usa outro pacote (com.benteviapps.bentevi.teste): instala ao lado do jogo normal e não
# mexe no progresso dele. Não serve para a Google Play.
set -euo pipefail
cd "$(dirname "$0")/.."

: "${GODOT:?defina GODOT com o caminho do executável do Godot 4.5}"
: "${KEYSTORE:?defina KEYSTORE com o caminho de bentevi-teste.keystore}"
SIGNER="${SIGNER:-tools/uber-apk-signer.jar}"
KS_PASS="${KS_PASS:-bentevi-teste}"
OUT=build/android-teste

if [ ! -f "$SIGNER" ]; then
  curl -fsSL -o "$SIGNER" https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar
fi

opcoes=$(sed -n '/^\[preset.2.options\]/,$p' export_presets.cfg)
code=$(grep '^version/code=' <<<"$opcoes" | cut -d= -f2)
name=$(grep '^version/name=' <<<"$opcoes" | cut -d= -f2 | tr -d '"')

# O plugin da Google Play exige o build Gradle e o SDK do Android. Sem compra no app de
# teste, ele sai só durante este export e o modelo pronto do Godot basta.
copia=$(mktemp)
cp project.godot "$copia"
trap 'cp "$copia" project.godot; rm -f "$copia"' EXIT
sed -i 's#^enabled=PackedStringArray("res://addons/GodotGooglePlayBilling/plugin.cfg")#enabled=PackedStringArray()#' project.godot

rm -rf "$OUT"
mkdir -p "$OUT/signed"
"$GODOT" --headless --export-release "Android Teste" "$OUT/bentevi-teste-unsigned.apk"
java -jar "$SIGNER" --apks "$OUT/bentevi-teste-unsigned.apk" \
  --ks "$KEYSTORE" --ksAlias bentevi --ksPass "$KS_PASS" --ksKeyPass "$KS_PASS" \
  --out "$OUT/signed"
cp "$OUT"/signed/*-aligned-signed.apk "$OUT/bentevi-${name}-v${code}-capitulos-liberados.apk"
echo "Pronto: $OUT/bentevi-${name}-v${code}-capitulos-liberados.apk"
