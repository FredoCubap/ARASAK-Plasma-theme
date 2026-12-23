#!/usr/bin/env python3
"""Genera el fondo animado 'com.fredo.anillo' a partir del fondo Arasaka."""
import json, math, pathlib, subprocess
home = pathlib.Path.home()
SRC = home / '.local/share/wallpapers/SkynetRedBlack/arasaka.png'
OUT = home / '.local/share/plasma/wallpapers/com.fredo.anillo'
UI = OUT / 'contents/ui'; UI.mkdir(parents=True, exist_ok=True)
CX, CY, C = 835.5, 455, 280          # centro del anillo en la imagen; centro del SVG
RED, MID = '#E40314', '#96030D'

HERE = pathlib.Path(__file__).resolve().parent
(OUT / 'contents/config').mkdir(parents=True, exist_ok=True)

# Variantes con la misma distribución: imagen y emblema inferior (centro y radios)
VARIANTS = {'kiroshi': (836, 713, 40, 35), 'zetatech': (836, 708, 29, 29)}
for name, (ex, ey, rx, ry) in VARIANTS.items():
    src = str(HERE / 'arte' / f'{name}.png')
    # emblema recortado en elipse, a tamaño de imagen, para que quede por encima de los anillos
    subprocess.run(['magick', src, '-crop', '1671x941+0+0', '+repage', '(', '-size', '1671x941', 'xc:black', '-fill', 'white',
        '-draw', f'ellipse {ex},{ey} {rx},{ry} 0,360', ')', '-alpha', 'off', '-compose', 'CopyOpacity', '-composite',
        '-crop', f'{2*rx+2}x{2*ry+2}+{ex-rx-1}+{ey-ry-1}', '+repage', str(UI / f'logo-{name}.png')], check=True)
    # base sin el anillo dibujado
    subprocess.run(['magick', src, '-crop', '1671x941+0+0', '+repage', '-fill', 'none', '-stroke', '#000', '-strokewidth', '57',
        '-draw', f'circle {CX},{CY} {CX+241},{CY}', str(UI / f'base-{name}.png')], check=True)

# base: anillo estático borrado, logo inferior conservado
subprocess.run(['magick', str(SRC), '(', '-clone', '0', '-crop', '56x50+808+690', '+repage', ')',
    '(', '-clone', '0', '-fill', 'none', '-stroke', '#000', '-strokewidth', '52', '-draw', f'circle {CX},{CY} {CX+239},{CY}', ')',
    '-delete', '0', '+swap', '-geometry', '+808+690', '-composite', str(UI / 'base.png')], check=True)

def pt(r, a):
    a = math.radians(a)
    return f'{C + r*math.cos(a):.1f},{C + r*math.sin(a):.1f}'
def arc(r, a, b, w, color=RED):
    return f'<path d="M{pt(r,a)} A{r} {r} 0 {int(b-a > 180)} 1 {pt(r,b)}" fill="none" stroke="{color}" stroke-width="{w}"/>'
def svg(name, body):
    (UI / name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="560" height="560">{body}</svg>')

# interior: aro fino con muescas
svg('r1.svg', arc(221, 5, 85, 2) + arc(221, 95, 265, 2) + arc(221, 275, 355, 2) + arc(218, 20, 50, 1, MID) + arc(218, 200, 230, 1, MID))
# medio: los cuatro arcos gruesos
svg('r2.svg', ''.join(arc(233, a, b, 4) for a, b in ((-80, -22), (22, 80), (100, 158), (202, 260))) + arc(240, 40, 70, 1.5, MID) + arc(240, 220, 250, 1.5, MID))
# exterior: aro, bloques de marcas y marcador
ticks = ''.join(f'<path d="M{pt(246,a)} L{pt(262,a)}" stroke="{RED}" stroke-width="{w}"/>'
    for base in (0, 180) for a, w in ((base-9, 3), (base-6.5, 2), (base-3, 6), (base, 7), (base+3.5, 5), (base+7, 3), (base+9.5, 6)))
svg('r3.svg', arc(251, 14, 166, 2) + arc(251, 194, 258, 2) + arc(251, 282, 346, 2) + ticks + arc(247, 265, 275, 9))

(OUT / 'metadata.json').write_text(json.dumps({'KPackageStructure': 'Plasma/Wallpaper',
    'KPlugin': {'Id': 'com.fredo.anillo', 'Name': 'Óptica: anillo giratorio', 'Version': '1.0', 'License': 'MIT'},
    'X-Plasma-API-Minimum-Version': '6.0'}, ensure_ascii=False, indent=2))
for f in ('main.qml', 'Hud.qml', 'config.qml'):
    (UI / f).write_text((HERE / f).read_text())
(OUT / 'contents/config/main.xml').write_text((HERE / 'config/main.xml').read_text())
print('generado', OUT)

# logo recortado en círculo, para que quede por encima de los anillos
subprocess.run(['magick', str(SRC), '-crop', '56x56+808+691', '+repage', '(', '-size', '56x56', 'xc:black', '-fill', 'white',
    '-draw', 'circle 27.5,27.5 27.5,2', ')', '-alpha', 'off', '-compose', 'CopyOpacity', '-composite', str(UI / 'logo.png')], check=True)
