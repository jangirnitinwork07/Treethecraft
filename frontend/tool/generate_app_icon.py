"""Generate the TreeTheCraft app icon (Option 1 — Minimalist Brushstroke Tree).

Run from frontend/:
    python3 tool/generate_app_icon.py

Writes:
    assets/icon/app_icon.png             1024x1024, full-bleed cream, no alpha (iOS/web/legacy Android)
    assets/icon/app_icon_foreground.png  1024x1024, transparent, art inside the adaptive-icon safe zone
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

CREAM = (250, 248, 245)
CHARCOAL = (30, 30, 30)
TERRACOTTA = (200, 109, 81)
SAGE = (95, 122, 97)
SAGE_LIGHT = (128, 154, 126)

SIZE = 1024
SS = 4  # supersampling factor for smooth edges
OUT = Path(__file__).resolve().parent.parent / "assets" / "icon"


def bezier(p0, p1, p2, p3, n=400):
    pts = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        x = u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0]
        y = u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1]
        pts.append((x, y))
    return pts


def brush(draw, pts, w_start, w_end, color, rng):
    """A tapered stroke: overlapping discs whose radius eases from w_start to w_end,
    with a little jitter so the edge reads as a loaded brush rather than a vector line."""
    n = len(pts) - 1
    for i, (x, y) in enumerate(pts):
        t = i / n
        r = (w_start + (w_end - w_start) * (t ** 0.85)) / 2
        r *= 1 + rng.uniform(-0.035, 0.035)
        draw.ellipse((x - r, y - r, x + r, y + r), fill=color)


def blob(draw, cx, cy, rx, ry, color, rng, rot=0.0):
    """An organic foliage dab: an ellipse with a softly wobbling outline."""
    pts = []
    k1, k2 = rng.uniform(0, math.tau), rng.uniform(0, math.tau)
    for i in range(180):
        a = math.tau * i / 180
        wob = 1 + 0.06 * math.sin(3 * a + k1) + 0.035 * math.sin(5 * a + k2)
        x, y = rx * wob * math.cos(a), ry * wob * math.sin(a)
        xr = x * math.cos(rot) - y * math.sin(rot)
        yr = x * math.sin(rot) + y * math.cos(rot)
        pts.append((cx + xr, cy + yr))
    draw.polygon(pts, fill=color)


def draw_tree(canvas_px, scale, offset):
    """Draw the motif on a transparent RGBA layer. Coordinates are designed on a
    1024 grid, then scaled by `scale` and shifted by `offset` (both in 1024 units)."""
    S = canvas_px / SIZE
    layer = Image.new("RGBA", (canvas_px, canvas_px), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    rng = random.Random(7)

    def P(x, y):
        return ((512 + (x - 512) * scale + offset[0]) * S, (512 + (y - 512) * scale + offset[1]) * S)

    def W(w):
        return w * scale * S

    # Terracotta sun behind the canopy, upper right.
    sx, sy = P(700, 268)
    sr = W(86)
    d.ellipse((sx - sr, sy - sr, sx + sr, sy + sr), fill=TERRACOTTA)

    # Foliage: a few sage dabs, darker at the back, lighter in front.
    for (x, y, rx, ry, rot, col) in [
        (430, 360, 150, 118, -0.35, SAGE),
        (560, 300, 135, 112, 0.25, SAGE),
        (610, 430, 128, 100, 0.10, SAGE),
        (395, 470, 118, 92, -0.10, SAGE_LIGHT),
        (512, 410, 120, 96, 0.0, SAGE_LIGHT),
    ]:
        cx, cy = P(x, y)
        blob(d, cx, cy, W(rx), W(ry), col, rng, rot)

    # Trunk and branches in charcoal brushstrokes.
    brush(d, bezier(P(500, 812), P(520, 700), P(478, 600), P(512, 470)), W(54), W(18), CHARCOAL, rng)
    brush(d, bezier(P(505, 610), P(560, 575), P(600, 530), P(628, 462)), W(26), W(7), CHARCOAL, rng)
    brush(d, bezier(P(500, 560), P(455, 530), P(420, 500), P(400, 440)), W(22), W(6), CHARCOAL, rng)
    brush(d, bezier(P(512, 500), P(530, 450), P(540, 400), P(548, 340)), W(16), W(5), CHARCOAL, rng)

    # Ground: one confident horizontal sweep.
    brush(d, bezier(P(318, 826), P(430, 812), P(600, 818), P(712, 830)), W(20), W(6), CHARCOAL, rng)
    return layer


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    big = SIZE * SS

    # Full icon: cream background edge-to-edge (iOS and Android apply their own masks).
    full = Image.new("RGBA", (big, big), CREAM + (255,))
    full.alpha_composite(draw_tree(big, scale=1.0, offset=(0, 18)))
    full = full.resize((SIZE, SIZE), Image.LANCZOS).convert("RGB")
    full = full.filter(ImageFilter.UnsharpMask(radius=1, percent=40, threshold=2))
    full.save(OUT / "app_icon.png", optimize=True)

    # Adaptive foreground: transparent, motif shrunk into the central 66% safe zone.
    fg = draw_tree(big, scale=0.72, offset=(0, 14))
    fg = fg.resize((SIZE, SIZE), Image.LANCZOS)
    fg.save(OUT / "app_icon_foreground.png", optimize=True)

    print("Wrote", OUT / "app_icon.png")
    print("Wrote", OUT / "app_icon_foreground.png")


if __name__ == "__main__":
    main()
