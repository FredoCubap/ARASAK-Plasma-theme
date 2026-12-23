#!/usr/bin/env python3
"""Decoración de ventanas 'Optica' para Aurorae (KWin 6): marco con esquina cortada y botones propios."""
import pathlib
out = pathlib.Path.home() / '.local/share/aurorae/themes/Optica'
out.mkdir(parents=True, exist_ok=True)

BG, RED, MID, STEEL, GREY = '#060404', '#E40314', '#96030D', '#38474A', '#7D9095'
P, C = 18, 14            # resplandor exterior y corte de la esquina
S = P + C                # lado de cada pieza de esquina
SIDE, BOTTOM = 2, 3      # grosor de los bordes

def rect(x, y, w, h, c, o=1):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}" fill-opacity="{o:.4f}"/>'

def path(d, c, o=1):
    return f'<path d="{d}" fill="{c}" fill-opacity="{o:.4f}"/>'

def shape(n, d):
    """Contorno de la pieza n, desplazado d px hacia fuera del marco."""
    a, b = P - d, C + d   # inicio del contorno; largo hasta el borde interior de la pieza
    if n == 'topleft':
        k = S - d * (2 ** .5 - 1)
        return f'M{a} {S}V{k:.3f}L{k:.3f} {a}H{S}V{S}Z'
    if n == 'topright':
        return f'M0 {a}H{C}' + (f'A{d} {d} 0 0 1 {b} {P}' if d else '') + f'V{S}H0Z'
    if n == 'bottomleft':
        return f'M{a} 0V{C}' + (f'A{d} {d} 0 0 0 {P} {b}' if d else '') + f'H{S}V0Z'
    if n == 'bottomright':
        return f'M0 0H{b}V{C}' + (f'A{d} {d} 0 0 1 {C} {b}' if d else '') + 'H0Z'
    return {'top': f'M0 {a}H{S}V{S}H0Z', 'bottom': f'M0 0H{S}V{b}H0Z',
            'left': f'M{a} 0H{S}V{S}H{a}Z', 'right': f'M0 0H{b}V{S}H0Z',
            'center': f'M0 0H{S}V{S}H0Z'}[n]

def piece(n, line, accent, glow, strength):
    o = ''
    if n != 'center':
        o += ''.join(path(shape(n, d), glow, 2 * strength * (1 - d / P) / P) for d in range(P - 1, 0, -1))
    o += path(shape(n, 0), BG)
    if n == 'topleft':
        return o + path(f'M{P} {S}L{S} {P}V{P+3}L{P+3} {S}Z', accent)
    if n == 'top': o += rect(0, P, S, 1, line)
    if n == 'bottom': o += rect(0, C - 1, S, 1, line)
    if n == 'left': o += rect(P, 0, 1, S, line)
    if n == 'right': o += rect(C - 1, 0, 1, S, line)
    if n == 'topright': o += rect(0, P, C, 2, accent) + rect(C - 2, P, 2, C, accent)
    if n == 'bottomleft': o += rect(P, C - BOTTOM, C, BOTTOM, accent) + rect(P, 0, SIDE, C, accent)
    if n == 'bottomright': o += rect(0, C - 1, C, 1, line) + rect(C - 1, 0, 1, C, line)
    return o

POS = {'topleft': (0, 0), 'top': (S, 0), 'topright': (2*S, 0), 'left': (0, S), 'center': (S, S),
       'right': (2*S, S), 'bottomleft': (0, 2*S), 'bottom': (S, 2*S), 'bottomright': (2*S, 2*S)}

def frame(prefix, oy, *style):
    # el rect transparente fija el tamaño exacto de cada pieza
    return ''.join(f'<g id="{prefix}-{n}" transform="translate({x},{oy+y})">{rect(0,0,S,S,"#000",0)}{piece(n,*style)}</g>'
                   for n, (x, y) in POS.items())

def svg(w, h, body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{body}</svg>\n'

TOP = 30
body = frame('decoration', 0, MID, RED, RED, .30) + frame('decoration-inactive', 120, STEEL, GREY, '#000', .35)
for i, (n, c) in enumerate((('decoration-maximized', MID), ('decoration-maximized-inactive', STEEL))):
    body += f'<g id="{n}-center" transform="translate(120,{i*40})">{rect(0,0,30,TOP,BG)}{rect(0,TOP-1,30,1,c)}</g>'
(out / 'decoration.svg').write_text(svg(240, 240, body + '<rect id="hint-stretch-borders" x="200" y="200" width="5" height="5" fill="none"/>'))

# ---- botones: trazo suelto en reposo, placa cortada con dibujo negro al pasar el ratón ----
W, H = 28, 22
GLYPHS = {  # solo rellenos, centrados en 14,11
    'close': 'M9 7.4L10.4 6L14 9.6L17.6 6L19 7.4L15.4 11L19 14.6L17.6 16L14 12.4L10.4 16L9 14.6L12.6 11Z',
    'minimize': 'M9 13H19V15H9Z',
    'maximize': 'M12 6H19V13L16 16H9V9ZM12.8 8L11 9.8V14H15.2L17 12.2V8Z',
    'restore': 'M12 5H20V13H18V7H12ZM8 9H16V17H8ZM10 11V15H14V11Z',
    'keepabove': 'M14 5L19 10H9ZM13 11H15V17H13Z',
    'keepbelow': 'M14 17L9 12H19ZM13 5H15V11H13Z',
    'alldesktops': 'M9 6H13V10H9ZM15 6H19V10H15ZM9 12H13V16H9ZM15 12H19V16H15Z',
    'shade': 'M9 6H19V8H9ZM14 10L19 15H9Z',
    'help': 'M10 6H18V12H15V13.5H13V10H16V8H10ZM13 15H15V17H13Z',
    'appmenu': 'M9 6H19V8H9ZM9 10H19V12H9ZM9 14H15V16H9Z',
}
PLATE = f'M6 1H{W-1}V{H-6}L{W-6} {H-1}H1V6Z'
for name, g in GLYPHS.items():
    glyph = lambda c: f'<path d="{g}" fill="{c}" fill-rule="evenodd"/>'
    states = {'active': glyph('#ff1111'), 'inactive': glyph(GREY),
              'hover': path(PLATE, '#ff1111') + glyph('#000'),
              'pressed': path(PLATE, '#ffffff') + glyph('#000'),
              'deactivated': glyph(STEEL)}
    (out / f'{name}.svg').write_text(svg(W * len(states), H, ''.join(
        f'<g id="{s}-center" transform="translate({i*W},0)">{rect(0,0,W,H,"#000",0)}{b}</g>'
        for i, (s, b) in enumerate(states.items()))))

(out / 'Opticarc').write_text(f'''[General]
ActiveTextColor=255,80,80,255
InactiveTextColor=125,144,149,255
UseTextShadow=false
TitleAlignment=Left
TitleVerticalAlignment=Center
Animation=90

[Layout]
BorderLeft={SIDE}
BorderRight={SIDE}
BorderBottom={BOTTOM}
TitleEdgeTop=4
TitleEdgeBottom=4
TitleEdgeLeft=16
TitleEdgeRight=6
TitleEdgeTopMaximized=4
TitleEdgeBottomMaximized=4
TitleEdgeLeftMaximized=8
TitleEdgeRightMaximized=4
TitleBorderLeft=8
TitleBorderRight=8
TitleHeight={H}
ButtonWidth={W}
ButtonWidthMenu=22
ButtonHeight={H}
ButtonSpacing=2
ButtonMarginTop=0
ExplicitButtonSpacer=8
PaddingLeft={P}
PaddingRight={P}
PaddingTop={P}
PaddingBottom={P}
''')
(out / 'metadata.desktop').write_text('''[Desktop Entry]
Name=Optica
Comment=Marco de esquina cortada y botones de placa
Type=Service
X-KDE-PluginInfo-Author=Fredo
X-KDE-PluginInfo-Name=Optica
X-KDE-PluginInfo-Version=1.0
X-KDE-PluginInfo-License=GPL-3.0
''')
print('decoración generada en', out)
