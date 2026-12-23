#!/usr/bin/env bash
# Vuelve al tema oscuro de Warp, al perfil anterior de Konsole y al prompt de siempre
set -e
S=$HOME/.config/warp-terminal/settings.toml
[ -f "$S" ] && sed -i 's/^theme = { custom = { name = "Óptica".*/theme = "dark"/' "$S"
kwriteconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile SkynetRedBlack.profile
sed -i '/^# Prompt Óptica$/d; /optica\/prompt.sh/d' ~/.bashrc
