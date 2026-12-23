#!/usr/bin/env bash
# Copia el ojo como fondo disponible. No lo activa.
set -e
cd "$(dirname "$(readlink -f "$0")")"
dst=~/.local/share/plasma/wallpapers/com.fredo.ojo
mkdir -p "$dst/contents/ui"
cp metadata.json "$dst/"
cp main.qml ../sddm/fredo-optica/Terminal.qml "$dst/contents/ui/"
cp -r ../sddm/fredo-optica/images "$dst/contents/ui/"
