#!/usr/bin/env python3
"""Gera os papéis de parede originais do Gustamac (SVG 4K). Sem dependências."""
import math, os, random
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "wallpapers")
W, H = 3840, 2160

def wave(y0, amp, freq, phase, close_bottom=True):
    pts = []
    for i in range(0, 41):
        x = W * i / 40
        y = y0 + amp * math.sin(freq * x / W * 2 * math.pi + phase) + amp * 0.35 * math.sin(2.7 * freq * x / W * 2 * math.pi + phase * 1.7)
        pts.append((x, y))
    d = f"M{-50},{H+50} L{-50},{pts[0][1]:.1f} " if close_bottom else ""
    d += " ".join(f"L{x:.1f},{y:.1f}" for x, y in pts)
    d += f" L{W+50},{H+50} Z"
    return d

def make(name, bg, blobs, waves, seed):
    random.seed(seed)
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
         '<defs>',
         f'<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{bg[0]}"/><stop offset="0.55" stop-color="{bg[1]}"/><stop offset="1" stop-color="{bg[2]}"/></linearGradient>',
         '<filter id="b1" x="-150%" y="-150%" width="400%" height="400%"><feGaussianBlur stdDeviation="160"/></filter>',
         '<filter id="b2" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="18"/></filter>',
         '<linearGradient id="glass" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="0.45"/><stop offset="0.12" stop-color="#fff" stop-opacity="0.10"/><stop offset="1" stop-color="#fff" stop-opacity="0.02"/></linearGradient>',
         '</defs>',
         '<rect width="100%" height="100%" fill="url(#bg)"/>']
    for (cx, cy, r, col, op) in blobs:
        s.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{col}" opacity="{op}" filter="url(#b1)"/>')
    for i, (y0, amp, freq, ph, col, op) in enumerate(waves):
        d = wave(y0, amp, freq, ph)
        s.append(f'<path d="{d}" fill="{col}" opacity="{op}"/>')
        s.append(f'<path d="{d}" fill="url(#glass)"/>')
        s.append(f'<path d="{d}" fill="none" stroke="#fff" stroke-opacity="0.35" stroke-width="3" filter="url(#b2)"/>')
        s.append(f'<path d="{d}" fill="none" stroke="#fff" stroke-opacity="0.5" stroke-width="1.5"/>')
    s.append('</svg>')
    with open(os.path.join(OUT, name + ".svg"), "w") as f:
        f.write("\n".join(s))

os.makedirs(OUT, exist_ok=True)
make("aurora-dia", ("#BFE9FF", "#C9C2FF", "#FFD0E6"),
     [(700, 500, 900, "#5AC8FA", 0.55), (3100, 600, 1000, "#A78BFA", 0.5), (2000, 1900, 1100, "#FF8FC8", 0.45)],
     [(1250, 160, 1.1, 0.4, "#7AA8FF", 0.35), (1500, 190, 0.9, 2.1, "#9C7BFF", 0.35), (1800, 150, 1.3, 4.0, "#FF7DB8", 0.30)], 1)
make("aurora-noite", ("#070B24", "#1A1250", "#3A0F3F"),
     [(800, 600, 900, "#1E6BFF", 0.55), (3000, 500, 1000, "#7C3AED", 0.55), (2100, 2000, 1100, "#DB2777", 0.45)],
     [(1250, 160, 1.1, 0.4, "#2B5BFF", 0.40), (1500, 190, 0.9, 2.1, "#6D28D9", 0.40), (1800, 150, 1.3, 4.0, "#BE185D", 0.35)], 2)
make("lagoa", ("#A7F3D0", "#67E8F9", "#818CF8"),
     [(600, 1600, 900, "#34D399", 0.5), (3200, 400, 1000, "#22D3EE", 0.5), (2000, 900, 800, "#ffffff", 0.25)],
     [(1350, 140, 0.8, 1.0, "#14B8A6", 0.30), (1650, 170, 1.2, 3.0, "#6366F1", 0.30)], 3)
print("ok")
