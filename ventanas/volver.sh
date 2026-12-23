#!/usr/bin/env bash
# Quita la decoración Optica y vuelve a los bordes de Breeze (no toca el resto de kwinrc)
set -e
for key in library theme BorderSizeAuto BorderSize ButtonsOnLeft; do
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "$key" --delete
done
qdbus6 org.kde.KWin /KWin reconfigure
