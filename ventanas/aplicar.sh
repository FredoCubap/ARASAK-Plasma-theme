#!/usr/bin/env bash
# Genera la decoración Optica y la activa en KWin
set -e
python3 "$(dirname "$(readlink -f "$0")")/build.py"
k() { kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "$@"; }
k library org.kde.kwin.aurorae
k theme __aurorae__svg__Optica
k BorderSizeAuto false
k BorderSize Normal
k ButtonsOnLeft M
qdbus6 org.kde.KWin /KWin reconfigure
