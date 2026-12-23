#!/usr/bin/env bash
# Tema "Óptica" para KDE Plasma 6.
#   ./instalar.sh               todo (sin sudo)
#   ./instalar.sh --sin-dock    no toca los paneles
#   ./instalar.sh --solo-copiar solo copia archivos
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "No uses sudo aquí: se instala en tu usuario."; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
S="$HOME/.local/share"
mkdir -p "$S/applications" "$HOME/.icons"
cp -a home/.local/share/. "$S/"
cp -a home/.icons/. "$HOME/.icons/"
# Docker trae el icono con ruta fija: se le pone el nuestro
if [[ -f /usr/share/applications/docker-desktop.desktop ]]; then
  sed 's|^Icon=.*|Icon=docker-desktop|' /usr/share/applications/docker-desktop.desktop > "$S/applications/docker-desktop.desktop"
fi
rm -f "$HOME/.cache/icon-cache.kcache"
[[ ${1:-} == --solo-copiar ]] && { echo "Archivos copiados."; exit 0; }

B="$HOME/optica-panel-anterior-$(date +%Y%m%d-%H%M%S)"; mkdir "$B"
for f in plasma-org.kde.plasma.desktop-appletsrc plasmashellrc plasmarc kdeglobals kwinrc konsolerc; do
  [[ -f $HOME/.config/$f ]] && cp "$HOME/.config/$f" "$B/"
done
js() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }

kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete
plasma-apply-colorscheme SkynetRedBlackVivo
plasma-apply-desktoptheme Optica
plasma-apply-cursortheme Breeze_Dark_Red --size 32
"$(find /usr/lib /usr/libexec -name plasma-changeicons -type f 2>/dev/null | head -1)" SkynetRedBlack-Vivo
kwriteconfig6 --file ksplashrc --group KSplash --key Theme com.fredo.optica
kwriteconfig6 --file kdeglobals --group Sounds --key Theme Cyberdyne-System-Sounds
kwriteconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile SkynetRedBlack.profile
[[ ${1:-} == --sin-dock ]] || js "$(cat dock.js)"
js 'panels().forEach(p=>p.widgets().forEach(w=>{if(w.type=="org.kde.plasma.kickoff"){w.currentConfigGroup=["General"];w.writeConfig("icon","fredo-optica")}})); desktops().forEach(d=>d.wallpaperPlugin="com.fredo.anillo")'
# Bordes y animación de ventanas. Si KWin no los admite, el resto sigue adelante
./ventanas/aplicar.sh || echo "No se pudieron activar los bordes de ventana: ejecuta $PWD/ventanas/volver.sh"
./glitch/aplicar.sh || { echo "No se pudo activar el glitch: se deja la animación de KDE"; ./glitch/volver.sh || true; }
./terminal/aplicar.sh || echo "No se pudo activar la terminal: ejecuta $PWD/terminal/volver.sh"
kbuildsycoca6 >/dev/null 2>&1 || true
systemctl --user restart plasma-plasmashell.service
echo "Listo. Configuración anterior guardada en $B"
echo "Inicio de sesión: sudo $PWD/sddm/instalar.sh"
# El bloqueo no se activa solo: primero hay que comprobar que abre con tu contraseña
echo "Pantalla de bloqueo: prueba con $PWD/bloqueo/probar.sh y, si desbloquea, ejecuta $PWD/bloqueo/aplicar.sh"
echo "WhatsApp: en Whatsie, Ajustes > Apariencia > Custom CSS, elige $PWD/whatsapp/optica-whatsapp.css"
