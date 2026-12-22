#!/usr/bin/env bash
# Instala y activa el tema de SDDM "fredo-optica". Ejecutar con: sudo ./instalar.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Ejecútalo con sudo"; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
install -d /usr/share/sddm/themes/fredo-optica /etc/sddm.conf.d
cp -r fredo-optica/. /usr/share/sddm/themes/fredo-optica/
chmod -R a+rX /usr/share/sddm/themes/fredo-optica
printf '[General]\nInputMethod=\n\n[Theme]\nCurrent=fredo-optica\n' > /etc/sddm.conf.d/zz-fredo-optica.conf
echo "Instalado. Se verá al cerrar sesión o reiniciar."
echo "Para quitarlo: sudo rm /etc/sddm.conf.d/zz-fredo-optica.conf"
