#!/usr/bin/env bash
# Quita el glitch y devuelve el efecto "scale" de KWin
set -e
kwriteconfig6 --file kwinrc --group Plugins --key optica_glitchEnabled --delete
kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled --delete
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect optica_glitch
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect scale
