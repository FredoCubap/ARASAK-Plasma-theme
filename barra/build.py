#!/usr/bin/env python3
"""Estilo de Plasma 'Optica': copia de SkynetRedBlack con marco de panel e indicadores propios."""
import pathlib, shutil
D = pathlib.Path.home() / '.local/share/plasma/desktoptheme'
src, out = D / 'SkynetRedBlack', D / 'Optica'
shutil.copytree(src, out, dirs_exist_ok=True, ignore=shutil.ignore_patterns('*.orig'))
m = out / 'metadata.desktop'
m.write_text(m.read_text().replace('SkynetRedBlack', 'Optica'))
(out / 'widgets').mkdir(exist_ok=True)

def rect(x, y, w, h, c, o=1):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}" fill-opacity="{o}"/>'

def frame(prefix, ox, oy, s, parts):
    """9 piezas. parts(nombre) -> formas en coordenadas locales de la pieza."""
    pos = {'topleft': (0, 0), 'top': (s, 0), 'topright': (2*s, 0), 'left': (0, s), 'center': (s, s),
           'right': (2*s, s), 'bottomleft': (0, 2*s), 'bottom': (s, 2*s), 'bottomright': (2*s, 2*s)}
    return ''.join(f'<g id="{prefix}{n}" transform="translate({ox+x},{oy+y})">{rect(0,0,s,s,"#000",0)}{parts(n)}</g>'
                   for n, (x, y) in pos.items())

def save(name, body):
    (out / 'widgets' / name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400">{body}</svg>\n')

# ---- marco del panel: esquinas cortadas arriba-izquierda y abajo-derecha ----
S, BG, RED, MID = 14, '#060404', '#E40314', '#96030D'
def panel(n):
    fill = {'topleft': f'<path d="M{S} 0V{S}H0Z" fill="{BG}"/><path d="M{S} 0V2L2 {S}H0Z" fill="{RED}"/>',
            'bottomright': f'<path d="M0 0H{S}L0 {S}Z" fill="{BG}"/><path d="M{S} 0L0 {S}V{S-2}L{S-2} 0Z" fill="{RED}"/>'}
    if n in fill:
        return fill[n]
    o = rect(0, 0, S, S, BG)
    if 'top' in n: o += rect(0, 0, S, 1.5, MID)
    if 'bottom' in n: o += rect(0, S-1.5, S, 1.5, MID)
    if 'left' in n: o += rect(0, 0, 1.5, S, MID)
    if 'right' in n: o += rect(S-1.5, 0, 1.5, S, MID)
    if n == 'topright': o += rect(0, 0, S, 3, RED) + rect(S-3, 0, 3, S, RED)
    if n == 'bottomleft': o += rect(0, S-3, S, 3, RED) + rect(0, 0, 3, S, RED)
    return o
hints = ''.join(f'<rect id="hint-{s}-margin" x="{200+i*20}" y="0" width="6" height="6" fill="none"/>'
                for i, s in enumerate(('top', 'bottom', 'left', 'right')))
save('panel-background.svg', frame('', 0, 0, S, panel) + hints)

# ---- avisos, volumen y menús emergentes: mismo marco que el panel ----
def popup(n):
    """Contorno opaco de la pieza, para que KWin recorte la ventana igual que el dibujo."""
    if n == 'topleft': return f'<path d="M{S} 0V{S}H0Z" fill="#000"/>'
    if n == 'bottomright': return f'<path d="M0 0H{S}L0 {S}Z" fill="#000"/>'
    return rect(0, 0, S, S, '#000')
def hint(m):
    return ''.join(f'<rect id="hint-{s}-margin" x="{200+i*20}" y="0" width="{m}" height="{m}" fill="#000" fill-opacity="0"/>'
                   for i, s in enumerate(('top', 'bottom', 'left', 'right')))
for base in ('', 'translucent', 'solid'):   # Plasma elige carpeta según la transparencia activa
    for name, m in (('dialogs/background.svg', 8), ('widgets/tooltip.svg', 6)):
        f = out / base / name
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400">{frame("", 0, 0, S, panel)}'
                     f'{frame("mask-", 0, 100, S, popup)}{hint(m)}</svg>\n')

# ---- barras de progreso y volumen ----
def bar(fill, edge):
    def parts(n):
        o = rect(0, 0, 3, 3, fill)
        for side, r in (('top', (0, 0, 3, 1)), ('bottom', (0, 2, 3, 1)), ('left', (0, 0, 1, 3)), ('right', (2, 0, 1, 3))):
            if side in n: o += rect(*r, edge)
        return o
    return parts
save('bar_meter_horizontal.svg', frame('bar-inactive-', 0, 0, 3, bar('#1a0506', MID)) + frame('bar-active-', 0, 20, 3, bar(RED, RED))
     + '<rect id="hint-bar-size" x="100" y="0" width="8" height="8" fill="none"/>')

# ---- indicadores de tareas ----
T = 8
def state(bg, bg_o, bar, bar_h, corners=None):
    def parts(n):
        o = rect(0, 0, T, T, bg, bg_o)
        if 'bottom' in n and bar: o += rect(0, T-bar_h, T, bar_h, bar)
        if corners:
            if n == 'topleft': o += rect(0, 0, T, 2, corners) + rect(0, 0, 2, T, corners)
            if n == 'topright': o += rect(0, 0, T, 2, corners) + rect(T-2, 0, 2, T, corners)
        return o
    return parts
body = ''
for i, (name, p) in enumerate((
        ('normal', state(MID, .12, MID, 2)), ('focus', state(MID, .38, RED, 3, RED)),
        ('hover', state(MID, .25, RED, 2, '#7D9095')), ('minimized', state('#000', 0, '#38474A', 2)),
        ('attention', state(RED, .6, '#ffffff', 3, '#ffffff')), ('progress', state(RED, .35, None, 0)))):
    body += frame(name + '-', 0, i*40, T, p)
save('tasks.svg', body)
print('estilo generado en', out)
