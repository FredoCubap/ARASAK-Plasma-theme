#!/usr/bin/env python3
"""Genera el splash 'com.fredo.optica' (ojo cibernético) en ~/.local/share/plasma/look-and-feel."""
import json, math, pathlib

OUT = pathlib.Path.home() / '.local/share/plasma/look-and-feel/com.fredo.optica'
IMG = OUT / 'contents/splash/images'
IMG.mkdir(parents=True, exist_ok=True)
BG, DARK, MID, RED, STEEL, LIGHT = '#060404', '#5F0308', '#96030D', '#E40314', '#38474A', '#7D9095'

def pt(r, a):
    a = math.radians(a)
    return f'{400 + r * math.cos(a):.1f},{300 + r * math.sin(a):.1f}'

def arc(r, a, b, color, w, extra=''):
    return (f'<path d="M{pt(r,a)} A{r} {r} 0 {int(b-a > 180)} 1 {pt(r,b)}" '
            f'fill="none" stroke="{color}" stroke-width="{w}" {extra}/>')

def ticks(r1, r2, n, color, w, every=0, long=0):
    return ''.join(f'<path d="M{pt(r1 - (long if every and i % every == 0 else 0), i*360/n)} L{pt(r2, i*360/n)}" '
                   f'stroke="{color}" stroke-width="{w}"/>' for i in range(n))

def svg(name, body):
    (IMG / name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="800" height="600" viewBox="0 0 800 600">{body}</svg>\n')

def lids(c1, c2, c3, c4):
    top = (f'<path fill="{c1}" d="M40 300 170 178 345 142 600 126 770 40 685 190 760 300 620 214 520 172 400 158 270 178 150 232Z"/>'
           f'<path fill="{c2}" d="M150 232 270 178 400 158 520 172 620 214 690 258 600 236 505 198 400 185 285 200Z"/>'
           f'<path fill="{c3}" d="M196 158 345 120 560 108 540 118 350 132Z M600 126 770 40 640 140Z"/>'
           f'<g stroke="{BG}" stroke-width="4" fill="none"><path d="M250 162 290 186M430 141 445 168M565 133 545 180M655 100 640 175"/></g>'
           f'<g stroke="{c4}" stroke-width="2" fill="none"><path d="M90 262 185 190 345 153 590 138 730 70"/>'
           f'<path d="M620 92h60l30-30M300 112l-40-28h-90"/></g>')
    bot = (f'<path fill="{c1}" d="M55 320 200 385 345 432 520 420 640 370 745 300 700 395 560 462 470 470 430 545 385 468 230 430Z"/>'
           f'<path fill="{c2}" d="M150 368 270 418 400 440 520 420 640 370 690 342 620 400 505 448 390 458 270 440Z"/>'
           f'<g stroke="{BG}" stroke-width="4" fill="none"><path d="M235 396 210 428M345 431 338 462M560 402 585 452"/></g>'
           f'<g stroke="{c4}" stroke-width="2" fill="none"><path d="M95 362 228 448 372 478 430 575 482 488 575 478 715 405"/>'
           f'<path d="M575 500h70l26 24h70"/></g>')
    return top, bot

top, bot = lids(RED, MID, DARK, STEEL)
svg('lid_top.svg', top); svg('lid_bot.svg', bot)
gtop, gbot = lids(LIGHT, STEEL, STEEL, STEEL)
svg('ghost.svg', gtop + gbot)

# iris: fondo, anillo exterior (gira), anillo interior (gira al revés), núcleo fijo
svg('iris_base.svg', f'<circle cx="400" cy="300" r="128" fill="#110203"/><circle cx="400" cy="300" r="126" fill="none" stroke="{DARK}" stroke-width="3"/>'
    + ticks(58, 96, 72, DARK, 1.5))
svg('ring_out.svg', arc(116, 8, 108, RED, 12) + arc(116, 128, 228, RED, 12) + arc(116, 248, 348, MID, 12)
    + ticks(98, 106, 90, LIGHT, 1.5, 9, 6) + arc(122, 112, 124, LIGHT, 4) + arc(122, 232, 244, LIGHT, 4))
blades = ''.join(f'<path fill="{MID if i % 2 else DARK}" d="M{pt(86,i*45+4)} L{pt(86,i*45+38)} L{pt(56,i*45+30)} L{pt(56,i*45+12)}Z"/>' for i in range(8))
svg('ring_in.svg', blades + arc(91, 0, 70, RED, 3) + arc(91, 180, 250, RED, 3) + arc(52, 20, 340, STEEL, 2, 'stroke-dasharray="14 6"'))
svg('core.svg', f'<circle cx="400" cy="300" r="42" fill="{BG}"/>'
    + arc(40, 125, 235, RED, 8) + arc(40, -55, 55, RED, 8) + arc(30, 140, 220, MID, 3) + arc(30, -40, 40, MID, 3))

# HUD de fondo, con los colores grises del wallpaper
hud = arc(250, 150, 210, STEEL, 2) + arc(250, -30, 30, STEEL, 2) + arc(272, 160, 200, DARK, 10) + arc(272, -20, 20, DARK, 10)
hud += f'<g stroke="{MID}" stroke-width="3" fill="none"><path d="M30 90V30h60M710 30h60v60M770 510v60h-60M90 570H30v-60"/></g>'
hud += f'<g stroke="{STEEL}" stroke-width="1.5" fill="none"><path d="M0 300h55M745 300h55M400 0v55M400 560v40"/></g>'
svg('hud.svg', hud)

(OUT / 'metadata.json').write_text(json.dumps({
    'KPackageStructure': 'Plasma/LookAndFeel',
    'KPlugin': {'Id': 'com.fredo.optica', 'Name': 'Óptica Fredo', 'Description': 'Pantalla de carga: ojo cibernético con glitches', 'Version': '1.0', 'License': 'MIT'},
    'X-Plasma-APIVersion': '2'}, ensure_ascii=False, indent=2))

(OUT / 'contents/splash/Splash.qml').write_text((pathlib.Path(__file__).parent / 'Splash.qml').read_text())
print('generado en', OUT)

# contents/defaults: hace que aparezca además como tema global
(OUT / 'contents/defaults').write_text("""[kdeglobals][General]
ColorScheme=SkynetRedBlackVivo

[kdeglobals][Icons]
Theme=SkynetRedBlack-Vivo

[kdeglobals][Sounds]
Theme=Cyberdyne-System-Sounds

[plasmarc][Theme]
name=SkynetRedBlack

[kcminputrc][Mouse]
cursorTheme=Breeze_Dark_Red

[ksplashrc][KSplash]
Theme=com.fredo.optica
""")
