#!/usr/bin/env bash
# Devuelve la pantalla de bloqueo original de KDE
set -e
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin --delete
kwriteconfig6 --file kscreenlockerrc --group Greeter --group LnF --group General --key alwaysShowClock --delete
