#!/usr/bin/env python3
# Generates the bundled monochrome glyphs (24px grid) as ui/theme/glyphs.js.
# Icons.qml turns each one into an inline SVG data URL with the color filled in,
# drawn by controls/Glyph.qml (a plain Image). Not loaded through Kirigami.Icon on
# purpose: that path searches every icon theme directory for the file's base name
# before reading it, which made the first popup open visibly slow.
#   python3 scripts/gen-glyphs.py            # rewrites package/contents/ui/theme/glyphs.js
#   python3 scripts/gen-glyphs.py --svg DIR  # also writes plain .svg files (preview)
import os, sys
JS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'package', 'contents', 'ui', 'theme', 'glyphs.js')
S = 'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"'
F = 'fill="currentColor"'
FR = 'fill="currentColor" stroke="currentColor" stroke-width="2" stroke-linejoin="round"'
DIM = 'opacity="0.3"'
def Sw(w): return S.replace('stroke-width="2"', f'stroke-width="{w}"')
def FRw(w): return FR.replace('stroke-width="2"', f'stroke-width="{w}"')

def wifi(level):
    arcs = [(4.5, 1), (9, 2), (13.5, 3)]
    out = [f'<circle cx="12" cy="19" r="2" {F}/>']
    for r, n in arcs:
        d = r * 0.7071
        o = '' if n <= level else DIM
        out.append(f'<path {S} {o} d="M{12-d:.2f} {19-d:.2f}A{r} {r} 0 0 1 {12+d:.2f} {19-d:.2f}"/>')
    return ''.join(out)

SPK = f'<path {FRw(1.5)} d="M3.5 9.25h3L11 5.5v13l-4.5-3.75h-3z"/>'
def speaker(waves):
    out = [SPK]
    for i, r in enumerate([3.5, 6.5, 9.5]):
        d = r * 0.7071
        o = '' if i < waves else DIM
        out.append(f'<path {S} {o} d="M{11+d:.2f} {12-d:.2f}A{r} {r} 0 0 1 {11+d:.2f} {12+d:.2f}"/>')
    return ''.join(out)

def rays(cx, cy, r1, r2, angles):
    import math
    p = ''
    for a in angles:
        t = math.radians(a)
        p += f'M{cx+r1*math.cos(t):.2f} {cy+r1*math.sin(t):.2f}L{cx+r2*math.cos(t):.2f} {cy+r2*math.sin(t):.2f}'
    return f'<path {S} d="{p}"/>'

G = {
 'wifi': wifi(3), 'wifi-2': wifi(2), 'wifi-1': wifi(1),
 'ethernet': f'<rect {S} x="9" y="3" width="6" height="5" rx="1"/><rect {S} x="3" y="16" width="6" height="5" rx="1"/><rect {S} x="15" y="16" width="6" height="5" rx="1"/><path {S} d="M12 8v4M6 16v-4h12v4"/>',
 'bluetooth': f'<path {S} d="M6.5 7.5l11 9L12 21.5v-19l5.5 5-11 9"/>',
 'airdrop': f'<circle cx="12" cy="12" r="2.25" {F}/><path {S} d="M8.11 15.89A5.5 5.5 0 1 1 15.89 15.89M5.28 18.72A9.5 9.5 0 1 1 18.72 18.72"/>',
 'moon': f'<path {FR} d="M19.5 14.5A8 8 0 1 1 9.5 4.5a6.5 6.5 0 0 0 10 10z"/>',
 'timer': f'<circle {S} cx="12" cy="13.5" r="7.5"/><path {S} d="M12 13.5V9.5M10 2.5h4M12 2.5V6M18.5 6.5l1.25-1.25"/>',
 'calendar': f'<rect {S} x="3.5" y="5" width="17" height="15.5" rx="3"/><path {S} d="M3.5 10h17M8 3v4M16 3v4"/><path {S} d="M8 14h.01M12 14h.01M16 14h.01M8 17h.01M12 17h.01"/>',
 'stage-manager': f'<rect {S} x="9" y="4.5" width="12" height="15" rx="2.5"/><rect {F} x="3" y="5.5" width="3.5" height="3.5" rx="1"/><rect {F} x="3" y="10.25" width="3.5" height="3.5" rx="1"/><rect {F} x="3" y="15" width="3.5" height="3.5" rx="1"/>',
 'screen-mirroring': f'<path {S} d="M7 15H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h11a2 2 0 0 1 2 2v2"/><rect {FR} x="9" y="11" width="12" height="9" rx="2"/>',
 'sun': f'<circle cx="12" cy="12" r="4" {F}/>' + rays(12, 12, 7, 9, range(0, 360, 45)),
 'contrast': f'<circle {S} cx="12" cy="12" r="8.5"/><path {F} d="M12 3.5a8.5 8.5 0 0 1 0 17z"/>',
 'night-shift': f'<path {F} d="M7 16.5a5 5 0 0 1 10 0z"/><path {S} d="M3 16.5h18M7.5 20h9"/>' + rays(12, 16.5, 7, 9, [-180, -135, -90, -45, 0]).replace('M19.00 16.50L21.00 16.50', '').replace('M5.00 16.50L3.00 16.50', ''),
 'speaker-mute': SPK + f'<path {S} d="M15 9.5l5 5M20 9.5l-5 5"/>',
 'speaker-low': speaker(1), 'speaker-medium': speaker(2), 'speaker-high': speaker(3),
 'play': f'<path {FR} d="M7.5 5v14L19 12z"/>',
 'pause': f'<rect {F} x="6" y="4.5" width="4" height="15" rx="1.25"/><rect {F} x="14" y="4.5" width="4" height="15" rx="1.25"/>',
 'backward': f'<path {FRw(1.5)} d="M11.5 6.5v11L3.5 12zM20.5 6.5v11L12.5 12z"/>',
 'forward': f'<path {FRw(1.5)} d="M3.5 6.5v11l8-5.5zM12.5 6.5v11l8-5.5z"/>',
 'music': f'<path {S} d="M9 17.5V5.5L19.5 3.5v12"/><circle cx="6.5" cy="17.5" r="2.75" {F}/><circle cx="17" cy="15.5" r="2.75" {F}/>',
 'chevron-left': f'<path {Sw(2.5)} d="M15 5l-7 7 7 7"/>',
 'chevron-right': f'<path {Sw(2.5)} d="M9 5l7 7-7 7"/>',
 'close': f'<path {Sw(2.25)} d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
 'plus': f'<path {Sw(2.25)} d="M12 5v14M5 12h14"/>',
 'bell': f'<path {FR} d="M6.5 16V11a5.5 5.5 0 0 1 11 0v5l1.5 1.5H5z"/><path {S} d="M10 20.5a2 2 0 0 0 4 0"/>',
 'send': f'<path {S} d="M21 3L10.5 13.5M21 3l-6.5 18-4-7.5L3 9.5z"/>',
 'phone': f'<rect {S} x="6.5" y="2.5" width="11" height="19" rx="2.5"/><path {S} d="M10.5 5.5h3"/>',
 'tablet': f'<rect {S} x="4" y="2.5" width="16" height="19" rx="2.5"/><path {S} d="M10.5 18.5h3"/>',
 'laptop': f'<rect {S} x="4.5" y="4.5" width="15" height="11" rx="1.5"/><path {S} d="M2 19h20"/>',
 'desktop': f'<rect {S} x="2.5" y="3.5" width="19" height="13" rx="2"/><path {S} d="M12 16.5v4M8 20.5h8"/>',
 'tv': f'<rect {S} x="2" y="4" width="20" height="13" rx="2"/><path {S} d="M8 20.5h8"/>',
 'headphones': f'<path {S} d="M4 16v-4a8 8 0 0 1 16 0v4"/><rect {F} x="3" y="13" width="4.5" height="7.5" rx="1.75"/><rect {F} x="16.5" y="13" width="4.5" height="7.5" rx="1.75"/>',
 'speaker': f'<rect {S} x="5.5" y="2.5" width="13" height="19" rx="2.5"/><circle {S} cx="12" cy="14.5" r="3.25"/><circle cx="12" cy="7" r="1.25" {F}/>',
 'mouse': f'<rect {S} x="6.5" y="3" width="11" height="18" rx="5.5"/><path {S} d="M12 6.5V10"/>',
 'keyboard': f'<rect {S} x="2" y="6" width="20" height="12" rx="2"/><path {S} d="M6 10h.01M9.33 10h.01M12.67 10h.01M16 10h.01M18 10h.01M7.5 14.5h9"/>',
 'gamepad': f'<rect {S} x="2" y="7" width="20" height="11" rx="5.5"/><path {S} d="M7.5 10.5v4M5.5 12.5h4"/><circle cx="15.5" cy="11.25" r="1.25" {F}/><circle cx="17.75" cy="13.75" r="1.25" {F}/>',
 'watch': f'<rect {S} x="6.5" y="6" width="11" height="12" rx="3"/><path {S} d="M9 6l.5-3.5h5L15 6M9 18l.5 3.5h5L15 18"/>',
 'device': f'<rect {S} x="4" y="4" width="16" height="16" rx="4"/><circle cx="12" cy="12" r="2.5" {F}/>',
}

import json
with open(JS, 'w') as f:
    f.write('// Generated by scripts/gen-glyphs.py, do not edit by hand.\n'
            '// Bodies of 24x24 SVG glyphs; "currentColor" is replaced by the tint color.\n'
            '.pragma library\n\n'
            'var bodies = {\n')
    f.write(',\n'.join(f'    {json.dumps(n)}: {json.dumps(b)}' for n, b in sorted(G.items())))
    f.write('\n};\n')

if len(sys.argv) > 2 and sys.argv[1] == '--svg':
    os.makedirs(sys.argv[2], exist_ok=True)
    for name, body in G.items():
        with open(os.path.join(sys.argv[2], name + '.svg'), 'w') as f:
            f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">{body}</svg>\n')
print(len(G), 'glyphs')
