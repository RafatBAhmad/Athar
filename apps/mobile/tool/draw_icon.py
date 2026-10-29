"""Draws the Athar app icon and splash mark.

Run from apps/mobile:  python3 tool/draw_icon.py
Outputs to assets/branding/. Drawn at 4x and downsampled for smooth edges.
"""
from PIL import Image, ImageDraw, ImageFilter

S = 4096
NIGHT_TOP, NIGHT_BOTTOM = (22, 30, 66), (11, 15, 30)
DAWN, GLOW, LINE = (244, 184, 96), (255, 217, 138), (52, 62, 110)


def sky(size):
    img = Image.new("RGB", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / size
        c = tuple(int(NIGHT_TOP[i] + (NIGHT_BOTTOM[i] - NIGHT_TOP[i]) * t) for i in range(3))
        d.line([(0, y), (size, y)], fill=c)
    return img.convert("RGBA")


def mark(size, scale=1.0):
    """The dawn mark on a transparent layer: arc, rising sun, horizon, stars."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size / 2, size * 0.60
    u = size * scale
    # Warm glow behind the sun.
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    r = u * 0.24
    gd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=DAWN + (120,))
    glow = glow.filter(ImageFilter.GaussianBlur(u * 0.07))
    layer.alpha_composite(glow)
    d = ImageDraw.Draw(layer)
    # Dawn arc over the horizon.
    ar = u * 0.33
    d.arc([cx - ar, cy - ar * 0.86, cx + ar, cy + ar * 0.86], start=200, end=340, fill=DAWN, width=int(u * 0.035))
    # Rising sun: a disc cut by the horizon.
    sr = u * 0.105
    sun = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(sun).ellipse([cx - sr, cy - sr, cx + sr, cy + sr], fill=GLOW)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rectangle([0, 0, size, cy], fill=255)
    layer.paste(sun, (0, 0), Image.composite(sun, Image.new("RGBA", (size, size)), mask).getchannel("A"))
    # Horizon.
    hw = u * 0.36
    d.rounded_rectangle([cx - hw, cy - u * 0.008, cx + hw, cy + u * 0.008], radius=u * 0.008, fill=GLOW)
    d.rounded_rectangle([cx - hw * 0.7, cy + u * 0.06, cx + hw * 0.7, cy + u * 0.072], radius=u * 0.006, fill=LINE)
    # Stars.
    for sx, sy, rr in [(-0.25, -0.33, 0.012), (0.2, -0.38, 0.009), (0.3, -0.24, 0.011)]:
        x, y, rad = cx + sx * u, cy + sy * u, rr * u
        d.ellipse([x - rad, y - rad, x + rad, y + rad], fill=(236, 234, 244))
    return layer


def save(img, path, size):
    img.resize((size, size), Image.LANCZOS).save(path)


icon = sky(S)
icon.alpha_composite(mark(S))
save(icon.convert("RGB"), "assets/branding/icon.png", 1024)

# Android adaptive icon: flutter_launcher_icons insets the foreground by 16%
# and the system crops to a circle or squircle; at 1.15 the mark still stays inside
# the central safe zone.
save(mark(S, scale=1.15), "assets/branding/icon_foreground.png", 1024)
save(sky(S).convert("RGB"), "assets/branding/icon_background.png", 1024)

# Splash mark: transparent, centred, shown on the night colour.
save(mark(S, scale=0.8), "assets/branding/splash.png", 768)
print("ok")
