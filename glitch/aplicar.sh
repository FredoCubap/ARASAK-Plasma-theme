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
# KDE memoriza la lista de efectos durante el primer medio minuto de sesión:
# si acabas de entrar, KWin aún no ve el nuestro y hay que insistir.
for i in $(seq 40); do
    fx loadEffect optica_glitch >/dev/null
    [ "$(fx isEffectLoaded optica_glitch)" = true ] && { echo "glitch activo"; exit 0; }
    [ "$i" = 1 ] && echo "Esperando a que KWin vea el glitch (hasta 40 s)..."
    sleep 1
done
echo "KWin no pudo cargar el glitch; ejecuta volver.sh"
exit 1
