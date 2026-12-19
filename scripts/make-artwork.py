#!/usr/bin/env python3
"""Génère l'habillage graphique original de MCIE 7D2D Manager.
Illustration vectorielle originale (ville en ruine sous une lune de sang) — aucune image du jeu n'est utilisée.
Dépendance : pip install cairocffi
"""
import math
import random
import sys
from pathlib import Path

import cairocffi as cairo

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "artwork")
OUT.mkdir(parents=True, exist_ok=True)


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def skyline(ctx, W, H, base, hmin, hmax, seed, ruined=0.4, windows=None):
    rnd = random.Random(seed)
    x = -10
    rects = []
    while x < W + 10:
        w = rnd.uniform(0.025, 0.07) * W
        h = rnd.uniform(hmin, hmax) * H
        top = base - h
        ctx.move_to(x, base)
        ctx.line_to(x, top)
        if rnd.random() < ruined:      # bâtiment effondré : sommet déchiqueté
            steps = rnd.randint(3, 6)
            for i in range(1, steps + 1):
                ctx.line_to(x + w * i / steps, top + rnd.uniform(0, h * 0.35))
        else:
            if rnd.random() < 0.3:      # antenne
                ctx.line_to(x + w * 0.45, top); ctx.line_to(x + w * 0.47, top - h * 0.15)
                ctx.line_to(x + w * 0.49, top)
            ctx.line_to(x + w, top)
        ctx.line_to(x + w, base)
        ctx.close_path()
        rects.append((x, top, w, h))
        x += w + rnd.uniform(0, 0.012) * W
    ctx.fill()
    if windows:
        for (bx, by, bw, bh) in rects:
            for wy in range(int(by + bh * 0.1), int(base - 6), max(6, int(H * 0.018))):
                for wx in range(int(bx + bw * 0.12), int(bx + bw * 0.88), max(5, int(W * 0.008))):
                    if rnd.random() < 0.035:
                        ctx.set_source_rgba(*windows, rnd.uniform(0.35, 0.8))
                        ctx.rectangle(wx, wy, W * 0.003, H * 0.006); ctx.fill()


def dead_tree(ctx, x, y, h, rnd, depth=0, angle=-math.pi / 2, width=None):
    width = width or h * 0.06
    ex, ey = x + math.cos(angle) * h, y + math.sin(angle) * h
    ctx.set_line_width(max(1, width)); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.move_to(x, y); ctx.line_to(ex, ey); ctx.stroke()
    if depth < 5:
        for _ in range(rnd.randint(2, 3)):
            dead_tree(ctx, ex, ey, h * rnd.uniform(0.55, 0.75), rnd, depth + 1,
                      angle + rnd.uniform(-0.75, 0.75), width * 0.62)


def zombie(ctx, x, y, s, flip=1, arms=0.0, lean=0.15):
    """Silhouette de mort-vivant voûté, bras tendus."""
    def P(px, py):
        return x + (px + lean * (-py)) * s * flip, y + py * s
    # jambes
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_width(s * 0.16)
    ctx.move_to(*P(-0.05, -1.0)); ctx.line_to(*P(-0.18, -0.5)); ctx.line_to(*P(-0.12, 0)); ctx.stroke()
    ctx.move_to(*P(0.05, -1.0)); ctx.line_to(*P(0.2, -0.55)); ctx.line_to(*P(0.32, -0.05)); ctx.stroke()
    # torse
    ctx.set_line_width(s * 0.3)
    ctx.move_to(*P(0, -1.0)); ctx.line_to(*P(0.12, -1.65)); ctx.stroke()
    # tête penchée
    hx, hy = P(0.26, -1.86)
    ctx.arc(hx, hy, s * 0.15, 0, 6.283); ctx.fill()
    # bras tendus
    ctx.set_line_width(s * 0.1)
    for dy in (0.0, 0.07):
        ctx.move_to(*P(0.14, -1.55 + dy)); ctx.line_to(*P(0.55, -1.45 + dy + arms)); ctx.line_to(*P(0.85, -1.42 + dy + arms * 1.5)); ctx.stroke()


def vulture(ctx, x, y, s):
    ctx.move_to(x - s, y - s * 0.2)
    ctx.curve_to(x - s * 0.6, y - s * 0.45, x - s * 0.25, y - s * 0.1, x, y)
    ctx.curve_to(x + s * 0.25, y - s * 0.1, x + s * 0.6, y - s * 0.45, x + s, y - s * 0.2)
    ctx.curve_to(x + s * 0.5, y - s * 0.12, x + s * 0.2, y + s * 0.08, x, y + s * 0.1)
    ctx.curve_to(x - s * 0.2, y + s * 0.08, x - s * 0.5, y - s * 0.12, x - s, y - s * 0.2)
    ctx.fill()


def scene(W, H, title=None, darken=0.0, horizon=0.72, seed=9):
    surf = cairo.ImageSurface(cairo.FORMAT_RGB24, W, H)
    ctx = cairo.Context(surf)
    rnd = random.Random(seed)
    hy = H * horizon

    sky = cairo.LinearGradient(0, 0, 0, hy)
    for t, c in ((0, "#07040a"), (0.35, "#1d0709"), (0.7, "#4a0d0c"), (1, "#8a2414")):
        sky.add_color_stop_rgb(t, *hexrgb(c))
    ctx.set_source(sky); ctx.paint()
    for _ in range(int(W * H / 12000)):
        sx, sy = rnd.uniform(0, W), rnd.uniform(0, hy * 0.5)
        ctx.set_source_rgba(1, 0.85, 0.8, rnd.uniform(0.1, 0.5) * (1 - sy / (hy * 0.5)))
        ctx.arc(sx, sy, rnd.uniform(0.4, 1.1) * W / 1920, 0, 6.283); ctx.fill()

    # lune de sang
    mx, my, mr = W * 0.74, H * 0.43, H * 0.15
    halo = cairo.RadialGradient(mx, my, mr * 0.8, mx, my, mr * 4.2)
    halo.add_color_stop_rgba(0, 0.95, 0.18, 0.1, 0.45); halo.add_color_stop_rgba(1, 0.6, 0.05, 0.05, 0)
    ctx.set_source(halo); ctx.paint()
    moon = cairo.RadialGradient(mx - mr * 0.3, my - mr * 0.3, mr * 0.1, mx, my, mr)
    moon.add_color_stop_rgb(0, 1, 0.55, 0.38); moon.add_color_stop_rgb(0.6, 0.86, 0.2, 0.12); moon.add_color_stop_rgb(1, 0.55, 0.07, 0.05)
    ctx.set_source(moon); ctx.arc(mx, my, mr, 0, 6.283); ctx.fill()
    ctx.save(); ctx.arc(mx, my, mr, 0, 6.283); ctx.clip()
    for _ in range(14):
        cx, cy, cr = mx + rnd.uniform(-mr, mr) * 0.8, my + rnd.uniform(-mr, mr) * 0.8, rnd.uniform(0.04, 0.16) * mr
        ctx.set_source_rgba(0.35, 0.03, 0.03, 0.28); ctx.arc(cx, cy, cr, 0, 6.283); ctx.fill()
    ctx.restore()

    # voiles de nuages (ellipses floues) devant la lune
    for i in range(4):
        cy = my + rnd.uniform(-mr * 0.6, mr * 0.9); cw = mr * rnd.uniform(2.2, 3.5); ch = H * 0.03
        ctx.save(); ctx.translate(mx + rnd.uniform(-mr, mr) * 0.6, cy); ctx.scale(cw, ch)
        g = cairo.RadialGradient(0, 0, 0, 0, 0, 1)
        g.add_color_stop_rgba(0, 0.12, 0.02, 0.03, 0.45); g.add_color_stop_rgba(1, 0.12, 0.02, 0.03, 0)
        ctx.set_source(g); ctx.arc(0, 0, 1, 0, 6.283); ctx.fill(); ctx.restore()

    # villes en ruine (3 plans)
    ctx.set_source_rgb(*hexrgb("#3a0d10")); skyline(ctx, W, H, hy, 0.08, 0.2, 3, ruined=0.5)
    ctx.set_source_rgb(*hexrgb("#250709")); skyline(ctx, W, H, hy + H * 0.03, 0.06, 0.24, 5, ruined=0.55, windows=(1, 0.6, 0.25))
    # brume
    fog = cairo.LinearGradient(0, hy - H * 0.06, 0, hy + H * 0.08)
    fog.add_color_stop_rgba(0, 0.5, 0.1, 0.08, 0); fog.add_color_stop_rgba(0.6, 0.5, 0.12, 0.08, 0.35); fog.add_color_stop_rgba(1, 0.2, 0.04, 0.04, 0)
    ctx.set_source(fog); ctx.rectangle(0, hy - H * 0.06, W, H * 0.14); ctx.fill()

    # sol et route
    gnd = cairo.LinearGradient(0, hy + H * 0.03, 0, H)
    gnd.add_color_stop_rgb(0, *hexrgb("#1a0507")); gnd.add_color_stop_rgb(1, *hexrgb("#060203"))
    ctx.set_source(gnd); ctx.rectangle(0, hy + H * 0.03, W, H); ctx.fill()
    ctx.set_source_rgba(0.3, 0.08, 0.06, 0.35)
    ctx.move_to(W * 0.47, hy + H * 0.03); ctx.line_to(W * 0.53, hy + H * 0.03); ctx.line_to(W * 0.75, H); ctx.line_to(W * 0.25, H); ctx.close_path(); ctx.fill()

    # poteaux électriques
    ctx.set_source_rgb(*hexrgb("#0d0304"))
    poles = [(0.08, 0.3), (0.3, 0.2), (0.9, 0.33)]
    for px, ph in poles:
        x0, y0 = W * px, H * 0.96
        ctx.set_line_width(H * 0.008); ctx.move_to(x0, y0); ctx.line_to(x0 + W * 0.004, y0 - H * ph); ctx.stroke()
        ctx.set_line_width(H * 0.005); ctx.move_to(x0 - H * 0.04, y0 - H * ph * 0.93); ctx.line_to(x0 + H * 0.045, y0 - H * ph * 0.95); ctx.stroke()
    ctx.set_line_width(max(1, H * 0.0015))
    for k in (-0.035, 0.035):
        ctx.move_to(W * 0.08 + H * k, H * 0.96 - H * 0.3 * 0.93)
        ctx.curve_to(W * 0.18, H * 0.78, W * 0.24, H * 0.8, W * 0.3 + H * k, H * 0.96 - H * 0.2 * 0.94)
        ctx.stroke()

    # arbres morts
    ctx.set_source_rgb(*hexrgb("#0a0203"))
    for tx, th in ((0.16, 0.14), (0.95, 0.12), (0.6, 0.07)):
        dead_tree(ctx, W * tx, H * 0.95, H * th, random.Random(int(tx * 100)))

    # horde
    for i in range(14):
        zx = W * rnd.uniform(0.36, 0.66); zy = hy + H * rnd.uniform(0.06, 0.13)
        sc = H * 0.035 * (zy - hy) / (H * 0.1)
        ctx.set_source_rgba(0.05, 0.01, 0.02, 0.9)
        zombie(ctx, zx, zy, sc, flip=rnd.choice((-1, 1)), arms=rnd.uniform(-0.1, 0.1))

    # barricade au premier plan
    ctx.set_source_rgb(*hexrgb("#2a0a0b"))
    ctx.rectangle(0, H * 0.93, W, H * 0.07); ctx.fill()
    for i in range(0, 26):
        bx = W * (i / 25)
        if 0.3 < i / 25 < 0.7:
            continue
        hgt = H * rnd.uniform(0.08, 0.16)
        ctx.move_to(bx - W * 0.008, H * 0.95); ctx.line_to(bx + rnd.uniform(-0.01, 0.01) * W, H * 0.95 - hgt)
        ctx.line_to(bx + W * 0.008, H * 0.95); ctx.close_path(); ctx.fill()
    ctx.set_line_width(H * 0.012)
    for (a, b) in ((0.0, 0.3), (0.7, 1.0)):
        ctx.move_to(W * a, H * 0.9); ctx.line_to(W * b, H * 0.925); ctx.stroke()
    # gros plan sur deux silhouettes
    ctx.set_source_rgb(*hexrgb("#050102"))
    zombie(ctx, W * 0.22, H * 0.985, H * 0.07, flip=1, arms=0.05)
    zombie(ctx, W * 0.8, H * 0.99, H * 0.08, flip=-1, arms=-0.05, lean=0.25)

    for (vx, vy, vs) in ((0.36, 0.22, 0.02), (0.41, 0.18, 0.014), (0.55, 0.12, 0.012)):
        ctx.set_source_rgba(0.04, 0.01, 0.02, 0.9); vulture(ctx, W * vx, H * vy, H * vs)

    if darken:
        ctx.set_source_rgba(0, 0, 0, darken); ctx.paint()
    vg = cairo.RadialGradient(W / 2, H / 2, min(W, H) * 0.35, W / 2, H / 2, max(W, H) * 0.75)
    vg.add_color_stop_rgba(0, 0, 0, 0, 0); vg.add_color_stop_rgba(1, 0, 0, 0, 0.6)
    ctx.set_source(vg); ctx.paint()
    if title:
        draw_title(ctx, W, H, title)
    return surf


def draw_title(ctx, W, H, mode):
    big = H * (0.095 if mode == "big" else 0.07)
    y = H * (0.2 if mode == "big" else 0.14)
    ctx.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(big * 0.4)
    t1 = "M C I E"
    e = ctx.text_extents(t1)
    ctx.set_source_rgba(1, 0.55, 0.42, 0.95); ctx.move_to(W / 2 - e[4] / 2, y - big * 0.95); ctx.show_text(t1)
    ctx.set_font_size(big)
    t2 = "7D2D MANAGER"
    e = ctx.text_extents(t2)
    x = W / 2 - e[4] / 2
    ctx.set_source_rgba(0, 0, 0, 0.6); ctx.move_to(x + big * 0.04, y + big * 0.05); ctx.show_text(t2)
    g = cairo.LinearGradient(0, y - big, 0, y)
    g.add_color_stop_rgb(0, 1, 0.9, 0.85); g.add_color_stop_rgb(1, 0.95, 0.32, 0.2)
    ctx.set_source(g); ctx.move_to(x, y); ctx.show_text(t2)
    ctx.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(big * 0.28)
    t3 = "Serveur dédié 7 Days to Die  ·  Debian 13"
    e = ctx.text_extents(t3)
    ctx.set_source_rgba(1, 0.88, 0.85, 0.85); ctx.move_to(W / 2 - e[4] / 2, y + big * 0.6); ctx.show_text(t3)


if __name__ == "__main__":
    scene(1920, 1080, title="big").write_to_png(str(OUT / "wallpaper-1920x1080.png"))
    scene(1920, 1080).write_to_png(str(OUT / "wallpaper-notext-1920x1080.png"))
    scene(640, 480, title="small", darken=0.3).write_to_png(str(OUT / "splash-640x480.png"))
    scene(1024, 768, title="small", darken=0.3).write_to_png(str(OUT / "splash-1024x768.png"))
    scene(1600, 420, horizon=0.78).write_to_png(str(OUT / "banner-1600x420.png"))
    print("Images générées dans", OUT)
