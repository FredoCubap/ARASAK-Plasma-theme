#!/usr/bin/env bash
# Desde una consola (Ctrl+Alt+F3): quita el ojo y desbloquea tu sesión gráfica
"$(dirname "$(readlink -f "$0")")/volver.sh"
for s in $(loginctl list-sessions --no-legend | awk -v u="$USER" '$3 == u {print $1}'); do
    case $(loginctl show-session "$s" -p Type --value) in
        wayland|x11) loginctl unlock-session "$s" && echo "sesión $s desbloqueada; vuelve a la pantalla gráfica" ;;
    esac
done
