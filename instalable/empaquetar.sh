#!/usr/bin/env bash
# Rehace optica-completo.tar.gz con las piezas del repositorio.
# Los iconos, cursores, sonidos y colores se conservan del paquete anterior.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
repo=$(dirname "$PWD")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
tar xzf optica-completo.tar.gz -C "$tmp"
o=$tmp/optica; S=$o/home/.local/share

cp instalar.sh "$o/"
cp "$repo/barra/dock.js" "$o/"
cp -r "$repo/sddm/." "$o/sddm/"
cp "$repo/splash/Splash.qml" "$S/plasma/look-and-feel/com.fredo.optica/contents/splash/"
cp "$repo/fondo-animado/main.qml" "$repo/fondo-animado/Hud.qml" "$S/plasma/wallpapers/com.fredo.anillo/contents/ui/"
# iconos propios de aplicaciones; los de Concretum Vault son personales y no van
for i in "$repo"/iconos/*.svg; do
  [[ $(basename "$i") == concretum-* ]] || cp "$i" "$S/icons/SkynetRedBlack-Vivo/scalable/apps/"
done
for d in ventanas glitch bloqueo terminal whatsapp; do
  rm -rf "${o:?}/$d"; mkdir "$o/$d"
  tar c -C "$repo/$d" --exclude=antes --exclude=__pycache__ . | tar x -C "$o/$d"
done

# Las piezas nuevas van también ya generadas, para que --solo-copiar las incluya
HOME=$o/home python3 "$repo/ventanas/build.py"
python3 "$o/glitch/build.py"
mkdir -p "$S/kwin/effects"; rm -rf "$S/kwin/effects/optica_glitch"
cp -r "$o/glitch/optica_glitch" "$S/kwin/effects/"
HOME=$o/home "$o/bloqueo/instalar.sh"

# estilo de Plasma: barra/build.py parte de una base, que aquí es el del paquete anterior
mkdir -p "$tmp/base/.local/share/plasma/desktoptheme"
cp -r "$S/plasma/desktoptheme/Optica" "$tmp/base/.local/share/plasma/desktoptheme/SkynetRedBlack"
HOME=$tmp/base python3 "$repo/barra/build.py"
rm -rf "$S/plasma/desktoptheme/Optica"
cp -r "$tmp/base/.local/share/plasma/desktoptheme/Optica" "$S/plasma/desktoptheme/"

tar czf nuevo.tar.gz --owner=0 --group=0 --sort=name -C "$tmp" optica
mv nuevo.tar.gz optica-completo.tar.gz
sha256sum optica-completo.tar.gz > SHA256SUMS
