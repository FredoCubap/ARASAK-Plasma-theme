#!/usr/bin/env bash
# Activa el ojo en la pantalla de bloqueo
set -e
"$(dirname "$(readlink -f "$0")")/instalar.sh"
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin com.fredo.ojo
kwriteconfig6 --file kscreenlockerrc --group Greeter --group LnF --group General --key alwaysShowClock false
echo "ojo activo en la pantalla de bloqueo"
