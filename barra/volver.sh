#!/usr/bin/env bash
# Devuelve la barra de tareas a como estaba antes del dock
set -e
cd "$(dirname "$(readlink -f "$0")")/antes"
systemctl --user stop plasma-plasmashell.service
cp plasma-org.kde.plasma.desktop-appletsrc plasmashellrc plasmarc ~/.config/
systemctl --user start plasma-plasmashell.service
