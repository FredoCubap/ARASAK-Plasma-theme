#!/usr/bin/env python3
"""Paleta Óptica para Warp y Konsole desde una sola tabla. Genera los archivos junto a este script."""
import pathlib, subprocess, tempfile
D = pathlib.Path(__file__).resolve().parent
IMG = D.parent / 'sddm/fredo-optica/images'
BG, FG, ACCENT = '#060404', '#e6dcdc', '#e40314'
# El rojo queda para los errores; el resto se distingue sin salirse del tono apagado
NAMES = ('black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white')
NORMAL = ('#241315', '#ff3b46', '#86bfa4', '#e0a458', '#86a8c2', '#d07a98', '#7fb5bd', '#d5caca')
BRIGHT = ('#76868a', '#ff7a82', '#b2dcc8', '#ffc987', '#b3cde0', '#eba6bd', '#acd8de', '#ffffff')

# ---- fondo: el ojo muy tenue, abajo a la derecha ----
# (Chrome, porque ImageMagick no dibuja los trazos de estos SVG)
layers = ''.join(f'<img src="{(IMG / n).as_uri()}.svg">' for n in ('hud', 'iris_base', 'ring_out', 'ring_in', 'core', 'lid_top', 'lid_bot'))
with tempfile.TemporaryDirectory() as t:
    html = pathlib.Path(t, 'ojo.html')
    html.write_text(f'<body style="margin:0;background:{BG}"><style>img{{position:absolute;width:900px;right:40px;bottom:50px}}</style>'
                    f'<div style="opacity:.15">{layers}</div>')
    subprocess.run(['google-chrome', '--headless=new', f'--user-data-dir={t}/perfil', '--no-first-run', '--hide-scrollbars', '--allow-file-access-from-files',
                    '--window-size=1920,1080', f'--screenshot={t}/ojo.png', html.as_uri()], check=True, capture_output=True, timeout=60)
    subprocess.run(['magick', f'{t}/ojo.png', '-quality', '92', str(D / 'optica-ojo.jpg')], check=True)

# ---- Warp ----
block = lambda cs: '\n'.join(f"    {n}: '{c}'" for n, c in zip(NAMES, cs))
(D / 'optica.yaml').write_text(f"""name: Óptica
accent: '{ACCENT}'
cursor: '{ACCENT}'
background: '{BG}'
foreground: '{FG}'
details: darker
background_image:
  path: optica-ojo.jpg
  opacity: 100
terminal_colors:
  normal:
{block(NORMAL)}
  bright:
{block(BRIGHT)}
""")

# ---- Konsole ----
rgb = lambda h: ','.join(str(int(h[i:i+2], 16)) for i in (1, 3, 5))
dim = lambda h: ','.join(str(int(int(h[i:i+2], 16) * .65)) for i in (1, 3, 5))
out = ''.join(f'[{n}]\nColor={rgb(a)}\n\n[{n}Intense]\nColor={rgb(b)}\n\n[{n}Faint]\nColor={dim(a)}\n\n'
              for n, a, b in [('Background', BG, BG), ('Foreground', FG, '#ffffff')] + [(f'Color{i}', a, b) for i, (a, b) in enumerate(zip(NORMAL, BRIGHT))])
(D / 'Optica.colorscheme').write_text(out + '[General]\nDescription=Óptica\nOpacity=1\nBlur=false\n')
(D / 'Optica.profile').write_text(f"""[Appearance]
ColorScheme=Optica
Font=Hack,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

[Cursor Options]
CursorShape=0
CustomCursorColor={rgb(ACCENT)}
CustomCursorTextColor=255,255,255
UseCustomCursorColor=true

[General]
Name=Optica
Parent=FALLBACK/

[Scrolling]
HistoryMode=1
HistorySize=10000

[Terminal Features]
BlinkingCursorEnabled=true
""")
print('terminal generada en', D)
