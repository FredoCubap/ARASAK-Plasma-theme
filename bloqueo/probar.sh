#!/usr/bin/env bash
# Abre la pantalla de bloqueo en modo de prueba, sin bloquear ni cambiar la configuración.
# Se cierra al escribir la contraseña correcta o, si no, sola a los 60 segundos.
"$(dirname "$(readlink -f "$0")")/instalar.sh" || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp ~/.config/kdeglobals "$tmp/"
kwriteconfig6 --file "$tmp/kscreenlockerrc" --group Greeter --key WallpaperPlugin com.fredo.ojo
kwriteconfig6 --file "$tmp/kscreenlockerrc" --group Greeter --group LnF --group General --key alwaysShowClock false
XDG_CONFIG_HOME=$tmp timeout 60 /usr/lib/x86_64-linux-gnu/libexec/kscreenlocker_greet --testing 2>/dev/null
case $? in
    0) echo "Desbloqueo correcto: ya puedes ejecutar aplicar.sh" ;;
    124) echo "Se cerró por tiempo, sin desbloquear" ;;
    *) echo "La prueba terminó con un error: no ejecutes aplicar.sh" ;;
esac
