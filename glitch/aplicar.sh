#!/usr/bin/env bash
# Instala el glitch y lo activa en lugar del efecto "scale" de KWin
set -e
cd "$(dirname "$(readlink -f "$0")")"
python3 build.py
dst=~/.local/share/kwin/effects/optica_glitch
mkdir -p "$dst"
cp -r optica_glitch/. "$dst/"
kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key optica_glitchEnabled true
fx() { qdbus6 org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2"; }
fx unloadEffect scale
fx unloadEffect optica_glitch
[ "$(fx loadEffect optica_glitch)" = true ] || { echo "KWin no pudo cargar el glitch; ejecuta volver.sh"; exit 1; }
echo "glitch activo"
