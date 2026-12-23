#!/usr/bin/env python3
"""Genera optica-whatsapp.css para Whatsie (Ajustes > Apariencia > Custom CSS).

WhatsApp Web define sus colores en variables --WDS-*. Se cambian esas, y no las clases,
porque las clases son automáticas y cambian con cada versión."""
import base64, pathlib
D = pathlib.Path(__file__).resolve().parent

VOID, PANEL, RAISED, LIFT = '#060404', '#0d0809', '#16090b', '#241012'
RED, HOT, MID, DARK = '#e40314', '#ff3b46', '#96030d', '#5f0308'
STEEL, MIST, TEXT = '#38474a', '#9fb0b5', '#ece6e6'

COLORS = {
    # fondos
    'background-wash-plain': VOID, 'background-wash-inset': VOID,
    'background-elevated-wash-plain': PANEL, 'background-elevated-wash-inset': PANEL,
    'surface-default': VOID, 'surface-emphasized': RAISED, 'surface-inverse': LIFT,
    'surface-elevated-default': RAISED, 'surface-elevated-emphasized': LIFT,
    'components-surface-nav-bar': PANEL,
    'systems-chat-background-wallpaper': VOID, 'systems-chat-foreground-wallpaper': '#140a0b',
    'systems-chat-surface-composer': RAISED, 'systems-chat-surface-tray': VOID,
    # acentos
    'accent': RED, 'accent-deemphasized': '#3a0508',
    'accent-emphasized': '#ffb3b8',   # es texto sobre accent-deemphasized: tiene que ser claro
    'persistent-always-branded': RED, 'persistent-activity-indicator': HOT,
    'secondary-positive': HOT, 'secondary-positive-deemphasized': '#3a0508',
    'components-filter-surface-selected': DARK,
    # texto
    'content-default': TEXT, 'content-deemphasized': MIST, 'content-disabled': '#5f6f73',
    'content-action-default': TEXT, 'content-action-emphasized': HOT,
    'content-external-link': '#ff7a82', 'content-on-accent': '#ffffff', 'content-inverse': VOID,
    'content-read': HOT,
    # burbujas: enviados en rojo oscuro, recibidos en gris acero
    'systems-bubble-surface-outgoing': '#4a070c', 'systems-bubble-surface-incoming': '#1b2224',
    'systems-bubble-surface-system': RAISED, 'systems-bubble-surface-e2e': RAISED,
    'systems-bubble-surface-business': RAISED, 'systems-bubble-content-e2e': MIST,
    'systems-bubble-content-business': MIST,
    # líneas
    'lines-outline-default': MID, 'systems-status-seen': STEEL,
}
ALPHA = {   # nombre: (color, opacidad)
    'surface-highlight': (RED, .14), 'surface-pressed': (RED, .24), 'components-active-list-row': (RED, .18),
    'lines-divider': (RED, .22), 'lines-outline-deemphasized': (RED, .3),
    'systems-bubble-content-deemphasized': ('#ffffff', .68),
    'components-message-bubble-state-layer-incoming': (RED, .12),
    'components-message-bubble-state-layer-outgoing': (RED, .2),
}
rgb = lambda h: ', '.join(str(int(h[i:i+2], 16)) for i in (1, 3, 5))
lines = []
for k, v in COLORS.items():
    lines += [f'--WDS-{k}: {v} !important;', f'--WDS-{k}-RGB: {rgb(v)} !important;']
for k, (v, a) in ALPHA.items():
    lines += [f'--WDS-{k}: rgba({rgb(v)}, {a}) !important;', f'--WDS-{k}-RGB: {rgb(v)} !important;']
lines += [f'--search-input-background: {RAISED} !important;', f'--panel-background: {PANEL} !important;',
          f'--panel-background-rgb: {rgb(PANEL)} !important;']
eye = base64.b64encode((D.parent / 'fredo-optica.svg').read_bytes()).decode()

(D / 'optica-whatsapp.css').write_text('''/* Óptica para WhatsApp Web. Generado por build.py: no editar a mano. */

/* Solo con la sesión abierta (#side es la lista de chats): la página del QR es siempre
   clara y se queda como está. WhatsApp repite sus variables en elementos interiores,
   de ahí el asterisco. */
:root:has(#side), :root:has(#side) * {
  ''' + '\n  '.join(lines) + f'''
  scrollbar-color: {MID} transparent;
}}

::selection {{ background: {MID}; color: #fff; }}
::-webkit-scrollbar-thumb {{ background: {MID} !important; border-radius: 0 !important; }}
::-webkit-scrollbar-thumb:hover {{ background: {RED} !important; }}

/* borde carmesí entre la lista y el chat, y bajo la cabecera */
#side {{ border-right: 1px solid {DARK} !important; }}
#main > header {{ border-bottom: 1px solid {MID} !important; }}

/* el ojo, muy tenue sobre el chat; no recibe clics */
#main::after {{
  content: ""; position: absolute; inset: 0; z-index: 1; pointer-events: none; opacity: .07;
  background: url("data:image/svg+xml;base64,{eye}") center / min(46%, 340px) no-repeat;
}}

/* burbujas sin pico */
[data-icon="tail-in"], [data-icon="tail-out"], [data-testid="tail-in"], [data-testid="tail-out"] {{ display: none !important; }}
''')
print('generado', D / 'optica-whatsapp.css', (D / 'optica-whatsapp.css').stat().st_size, 'bytes')
