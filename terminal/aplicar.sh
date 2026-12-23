#!/usr/bin/env bash
# Instala y activa la paleta Óptica en Warp y Konsole, y el prompt en Bash
set -e
cd "$(dirname "$(readlink -f "$0")")"
bak=antes; mkdir -p "$bak"
W=${XDG_DATA_HOME:-$HOME/.local/share}/warp-terminal/themes
S=$HOME/.config/warp-terminal/settings.toml
mkdir -p "$W" ~/.local/share/konsole ~/.config/optica
cp optica.yaml optica-ojo.jpg "$W/"
cp Optica.colorscheme Optica.profile ~/.local/share/konsole/
cp prompt.sh ~/.config/optica/
if [ -f "$S" ]; then
    cp -n "$S" "$bak/" || true
    python3 - "$S" "$W/optica.yaml" <<'P' || echo "Warp se queda como estaba; sigo con Konsole y Bash"
import os, re, sys, tomllib
p, theme = sys.argv[1:]
s = open(p).read()
line = f'theme = {{ custom = {{ name = "Óptica", path = "{theme}" }} }}'
# Se cambia solo esa línea. Warp usa TOML 1.1, que tomllib no entiende entero,
# así que se valida lo que se escribe y no el archivo completo.
tomllib.loads(line)
rows, inside, done = s.split('\n'), False, False
for i, r in enumerate(rows):
    if r.startswith('['): inside = r.strip() == '[appearance.themes]'
    elif inside and re.match(r'theme\s*=', r): rows[i] = line; done = True
if not done:
    sys.exit('No encuentro el tema en settings.toml: elige "Óptica" en los ajustes de Warp')
s = '\n'.join(rows)
open(p + '.tmp', 'w').write(s); os.replace(p + '.tmp', p)
P
fi
cp -n ~/.config/konsolerc "$bak/" 2>/dev/null || true
kwriteconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile Optica.profile
cp -n ~/.bashrc "$bak/bashrc" 2>/dev/null || true
grep -q 'optica/prompt.sh' ~/.bashrc 2>/dev/null || printf '\n# Prompt Óptica\n[ -f ~/.config/optica/prompt.sh ] && . ~/.config/optica/prompt.sh\n' >> ~/.bashrc
echo "terminal Óptica activa: Warp al momento; Konsole en ventanas nuevas"
