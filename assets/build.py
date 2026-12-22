#!/usr/bin/env python3
"""Genera assets/banner.svg (animado) a partir de las capas del ojo."""
import pathlib, re
A = pathlib.Path(__file__).parent
IMG = A.parent / 'sddm/fredo-optica/images'
def body(n): return re.search(r'<svg[^>]*>(.*)</svg>', (IMG / n).read_text(), re.S)[1]

def typed(y, text, delay):
    return (f'<g class="type" style="animation-delay:{delay}s"><text x="640" y="{y}" class="mono" font-size="17" fill="#7D9095">{text}</text></g>')

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="400" viewBox="0 0 1280 400">
<style>
.mono{{font-family:'JetBrains Mono','DejaVu Sans Mono',Menlo,Consolas,monospace}}
.spin{{transform-origin:400px 300px;animation:s 9s linear infinite}}
.rev{{transform-origin:400px 300px;animation:s 6s linear infinite reverse}}
.lid{{transform-origin:400px 300px;animation:o 8s ease-out infinite}}
.cur{{animation:b 1s steps(1) infinite}}
.g1{{animation:g 3.7s steps(1) infinite}}
.g2{{animation:g 3.7s steps(1) infinite reverse}}
.type{{opacity:0;animation:t .1s forwards}}
@keyframes s{{to{{transform:rotate(360deg)}}}}
@keyframes o{{0%{{transform:scaleY(.04)}}4%{{transform:scaleY(.4)}}6%{{transform:scaleY(.08)}}13%,100%{{transform:scaleY(1)}}}}
@keyframes b{{50%{{opacity:.15}}}}
@keyframes g{{0%,100%{{transform:translate(0,0)}}41%{{transform:translate(-9px,0)}}43%{{transform:translate(7px,0)}}45%{{transform:translate(0,0)}}78%{{transform:translate(5px,0)}}80%{{transform:translate(0,0)}}}}
@keyframes t{{to{{opacity:1}}}}
</style>
<rect width="1280" height="400" fill="#060404"/>
<g transform="translate(40,-4) scale(.69)">
 {body('hud.svg')}
 <clipPath id="c"><rect x="0" y="165" width="800" height="270"/></clipPath>
 <g class="lid"><g clip-path="url(#c)">{body('iris_base.svg')}<g class="spin">{body('ring_out.svg')}</g><g class="rev">{body('ring_in.svg')}</g>{body('core.svg')}
  <rect class="cur" x="390" y="275" width="20" height="50" fill="#E40314"/></g></g>
 <g class="lid">{body('lid_top.svg')}{body('lid_bot.svg')}</g>
</g>
<g class="mono" font-weight="bold" font-size="118" letter-spacing="10">
 <text class="g1" x="636" y="182" fill="#38474A">ÓPTICA</text>
 <text class="g2" x="644" y="178" fill="#5F0308">ÓPTICA</text>
 <text x="640" y="180" fill="#E40314">ÓPTICA</text>
</g>
{typed(228, "&gt; tema para KDE Plasma 6", 1.0)}
{typed(258, "&gt; rojo sobre negro // cero concesiones", 1.6)}
{typed(288, "&gt; el ojo te está mirando_", 2.2)}
<path d="M620 320H1220L1240 300" fill="none" stroke="#96030D" stroke-width="2"/>
<path d="M14 40V14H40M1240 14H1266V40M14 360V386H40M1240 386H1266V360" fill="none" stroke="#E40314" stroke-width="3"/>
</svg>
'''
(A / 'banner.svg').write_text(svg)
