#!/usr/bin/env bash
# Gera o APK de teste (ou o AAB da Google Play) assinado com a chave fixa.
# Uso: GODOT=/caminho/godot KEYSTORE=/caminho/bentevi-teste.keystore tools/build_android.sh
#      FORMATO=aab ... tools/build_android.sh   # AAB para a faixa de teste interno
# A chave NÃO fica no repositório. Antes de cada nova versão, aumente
# version/code no preset "Android" de export_presets.cfg.
# Desde a 0.10.0 o export usa o build Gradle (exigido pelo plugin da compra no app):
# antes do primeiro build, instale o modelo (Projeto > Instalar modelo de build do Android,
# ou "godot --headless --install-android-build-template") e tenha o SDK do Android configurado.
set -euo pipefail
cd "$(dirname "$0")/.."

: "${GODOT:?defina GODOT com o caminho do executável do Godot 4.5}"
: "${KEYSTORE:?defina KEYSTORE com o caminho de bentevi-teste.keystore}"
SIGNER="${SIGNER:-tools/uber-apk-signer.jar}"
KS_PASS="${KS_PASS:-bentevi-teste}"

if [ ! -f "$SIGNER" ]; then
  curl -sSL -o "$SIGNER" https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar
fi

code=$(grep -A40 '^\[preset.1.options\]' export_presets.cfg | grep '^version/code=' | cut -d= -f2)
name=$(grep -A40 '^\[preset.1.options\]' export_presets.cfg | grep '^version/name=' | cut -d= -f2 | tr -d '"')

mkdir -p build/android

if [ "${FORMATO:-apk}" = "aab" ]; then
  # O preset fica em APK; só durante este export ele vira AAB.
  cp export_presets.cfg /tmp/export_presets.cfg.bak
  trap 'cp /tmp/export_presets.cfg.bak export_presets.cfg' EXIT
  sed -i '/^\[preset.1.options\]/,/^\[/ s/^gradle_build\/export_format=0/gradle_build\/export_format=1/' export_presets.cfg
  "$GODOT" --headless --export-release "Android" build/android/bentevi-unsigned.aab
  jarsigner -keystore "$KEYSTORE" -storepass "$KS_PASS" -keypass "$KS_PASS" \
    -signedjar "build/android/bentevi-${name}-v${code}.aab" build/android/bentevi-unsigned.aab bentevi
  jarsigner -verify "build/android/bentevi-${name}-v${code}.aab" > /dev/null
  echo "Pronto: build/android/bentevi-${name}-v${code}.aab"
  exit 0
fi

"$GODOT" --headless --export-release "Android" build/android/bentevi-unsigned.apk
rm -rf build/android/signed
java -jar "$SIGNER" --apks build/android/bentevi-unsigned.apk \
  --ks "$KEYSTORE" --ksAlias bentevi --ksPass "$KS_PASS" --ksKeyPass "$KS_PASS" \
  --out build/android/signed
cp build/android/signed/*-aligned-signed.apk "build/android/bentevi-${name}-v${code}.apk"
echo "Pronto: build/android/bentevi-${name}-v${code}.apk"
