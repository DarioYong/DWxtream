#!/usr/bin/env python3
"""Generate Kodi Estuary-inspired artwork, icons, splash screens, and placeholders for DWxtream Roku app."""

import math
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "src", "images")
os.makedirs(OUT_DIR, exist_ok=True)

# Kodi Estuary Color Palette
BG_DARK = (9, 19, 28)        # #09131C
BG_MID = (16, 39, 58)        # #10273A
BG_DEEP = (6, 12, 18)        # #060C12
CYAN = (18, 160, 231)        # #12A0E7 (Kodi Cyan)
CYAN_LIGHT = (79, 209, 255)  # #4FD1FF
CYAN_DARK = (11, 102, 153)   # #0B6699
WHITE = (242, 247, 252)
MUTED = (145, 168, 188)
CARD_BG = (20, 34, 48)
CARD_BORDER = (34, 62, 86)


def load_font(size, bold=True):
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        "/usr/share/fonts/truetype/ubuntu/Ubuntu-B.ttf" if bold else "/usr/share/fonts/truetype/ubuntu/Ubuntu-R.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def make_estuary_background(width, height):
    """Create a deep Kodi Estuary-style radial gradient background with subtle geometric glow."""
    # Render at 1/4 resolution for smooth fast radial gradient, then upscale smoothly
    sw, sh = max(width // 4, 64), max(height // 4, 36)
    small = Image.new("RGB", (sw, sh), BG_DARK)
    px = small.load()
    cx1, cy1 = sw * 0.28, sh * 0.22
    cx2, cy2 = sw * 0.85, sh * 0.85
    max_d1 = math.hypot(sw * 0.75, sh * 0.75)
    max_d2 = math.hypot(sw * 0.65, sh * 0.65)

    for y in range(sh):
        for x in range(sw):
            d1 = min(1.0, math.hypot(x - cx1, y - cy1) / max_d1)
            d2 = min(1.0, math.hypot(x - cx2, y - cy2) / max_d2)
            glow1 = (1.0 - d1) ** 2.2
            glow2 = (1.0 - d2) ** 2.6
            r = int(BG_DEEP[0] + (BG_MID[0] - BG_DEEP[0]) * glow1 + 6 * glow2)
            g = int(BG_DEEP[1] + (BG_MID[1] - BG_DEEP[1]) * glow1 + 26 * glow2)
            b = int(BG_DEEP[2] + (BG_MID[2] - BG_DEEP[2]) * glow1 + 44 * glow2)
            px[x, y] = (min(255, r), min(255, g), min(255, b))

    img = small.resize((width, height), Image.Resampling.BICUBIC)
    overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    # Subtle Kodi-like translucent diagonal ribbons
    draw.polygon(
        [(int(width * 0.58), 0), (int(width * 0.78), 0), (int(width * 0.42), height), (int(width * 0.22), height)],
        fill=(18, 160, 231, 12),
    )
    draw.polygon(
        [(int(width * 0.78), 0), (width, 0), (int(width * 0.64), height), (int(width * 0.42), height)],
        fill=(79, 209, 255, 8),
    )
    img = Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")
    return img


def draw_kodi_diamond(draw, cx, cy, radius, fill=CYAN, accent=CYAN_LIGHT, outline=None):
    """Draw a sleek Kodi-inspired diamond emblem with an inner play triangle."""
    pts = [
        (cx, cy - radius),
        (cx + radius, cy),
        (cx, cy + radius),
        (cx - radius, cy),
    ]
    # Outer diamond
    draw.polygon(pts, fill=fill)
    # Upper-left highlight facet
    draw.polygon(
        [(cx, cy - radius), (cx + radius * 0.15, cy - radius * 0.15), (cx - radius, cy)],
        fill=accent,
    )
    # Lower-right shadow facet
    draw.polygon(
        [(cx + radius, cy), (cx, cy + radius), (cx - radius * 0.1, cy + radius * 0.1)],
        fill=CYAN_DARK,
    )
    if outline:
        draw.line(pts + [pts[0]], fill=outline, width=max(2, int(radius * 0.06)))

    # Crisp white play triangle inside diamond
    pr = radius * 0.44
    tri = [
        (cx - pr * 0.48, cy - pr * 0.72),
        (cx + pr * 0.78, cy),
        (cx - pr * 0.48, cy + pr * 0.72),
    ]
    draw.polygon(tri, fill=WHITE)


def make_splash(width, height, filename):
    img = make_estuary_background(width, height).convert("RGBA")
    draw = ImageDraw.Draw(img)

    # Glow behind logo
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    r = int(height * 0.22)
    cx, cy = width // 2, int(height * 0.44)
    gdraw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(18, 160, 231, 65))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=int(height * 0.06)))
    img = Image.alpha_composite(img, glow)
    draw = ImageDraw.Draw(img)

    # Diamond emblem
    emblem_r = int(height * 0.115)
    draw_kodi_diamond(draw, cx, cy - int(height * 0.03), emblem_r)

    # Title "DWxtream"
    title_font = load_font(int(height * 0.088), bold=True)
    sub_font = load_font(int(height * 0.028), bold=False)

    dw_text = "DW"
    xt_text = "xtream"
    dw_w = draw.textbbox((0, 0), dw_text, font=title_font)[2]
    xt_w = draw.textbbox((0, 0), xt_text, font=title_font)[2]
    total_w = dw_w + xt_w
    tx = cx - total_w // 2
    ty = cy + int(height * 0.12)
    draw.text((tx, ty), dw_text, font=title_font, fill=CYAN_LIGHT)
    draw.text((tx + dw_w, ty), xt_text, font=title_font, fill=WHITE)

    sub = "XTREAM CODES IPTV  •  KODI ESTUARY EDITION"
    sw = draw.textbbox((0, 0), sub, font=sub_font)[2]
    draw.text((cx - sw // 2, ty + int(height * 0.115)), sub, font=sub_font, fill=MUTED)

    # Bottom cyan progress bar accent
    bar_w = int(width * 0.26)
    bar_h = max(4, int(height * 0.005))
    bx = cx - bar_w // 2
    by = int(height * 0.82)
    draw.rounded_rectangle((bx, by, bx + bar_w, by + bar_h), radius=bar_h // 2, fill=(30, 56, 78, 200))
    draw.rounded_rectangle((bx, by, bx + int(bar_w * 0.45), by + bar_h), radius=bar_h // 2, fill=CYAN_LIGHT)

    img.convert("RGB").save(os.path.join(OUT_DIR, filename), "PNG", optimize=True)


def make_channel_icon(width, height, filename, compact=False):
    img = make_estuary_background(width, height).convert("RGBA")
    draw = ImageDraw.Draw(img)

    cx, cy = width // 2, height // 2
    if compact:
        # Side icon (108x69)
        draw_kodi_diamond(draw, cx, cy, int(height * 0.36))
    else:
        # Main channel tile icon (540x405 or 290x218)
        emblem_r = int(height * 0.22)
        draw_kodi_diamond(draw, cx, int(height * 0.37), emblem_r)

        title_font = load_font(int(height * 0.165), bold=True)
        sub_font = load_font(int(height * 0.055), bold=False)
        dw_w = draw.textbbox((0, 0), "DW", font=title_font)[2]
        xt_w = draw.textbbox((0, 0), "xtream", font=title_font)[2]
        tx = cx - (dw_w + xt_w) // 2
        ty = int(height * 0.62)
        draw.text((tx, ty), "DW", font=title_font, fill=CYAN_LIGHT)
        draw.text((tx + dw_w, ty), "xtream", font=title_font, fill=WHITE)

        sub = "IPTV PLAYER"
        sw = draw.textbbox((0, 0), sub, font=sub_font)[2]
        draw.text((cx - sw // 2, int(height * 0.84)), sub, font=sub_font, fill=MUTED)

        # Subtle top cyan bar
        draw.rectangle((0, 0, width, max(4, height // 60)), fill=CYAN)

    img.convert("RGB").save(os.path.join(OUT_DIR, filename), "PNG", optimize=True)


def make_logo():
    """Header logo (280x64) rendered at 2x for sharp edges."""
    w, h = 560, 128
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_kodi_diamond(draw, 54, 64, 42)
    font = load_font(62, bold=True)
    dw_w = draw.textbbox((0, 0), "DW", font=font)[2]
    draw.text((114, 28), "DW", font=font, fill=CYAN_LIGHT)
    draw.text((114 + dw_w, 28), "xtream", font=font, fill=WHITE)
    img = img.resize((280, 64), Image.Resampling.LANCZOS)
    img.save(os.path.join(OUT_DIR, "logo_dwxtream.png"), "PNG", optimize=True)


def make_icon(name, draw_fn, size=48):
    """Draw a crisp 2x supersampled white vector-like icon."""
    s = size * 2
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_fn(draw, s)
    img = img.resize((size, size), Image.Resampling.LANCZOS)
    img.save(os.path.join(OUT_DIR, f"{name}.png"), "PNG", optimize=True)


def icon_home(d, s):
    # House roof + body
    d.polygon([(s*0.5, s*0.14), (s*0.88, s*0.48), (s*0.76, s*0.48), (s*0.76, s*0.84),
               (s*0.58, s*0.84), (s*0.58, s*0.60), (s*0.42, s*0.60), (s*0.42, s*0.84),
               (s*0.24, s*0.84), (s*0.24, s*0.48), (s*0.12, s*0.48)], fill=WHITE)


def icon_live(d, s):
    # TV monitor + stand + signal wave
    d.rounded_rectangle((s*0.12, s*0.22, s*0.88, s*0.72), radius=10, outline=WHITE, width=7)
    d.line((s*0.36, s*0.84, s*0.64, s*0.84), fill=WHITE, width=7)
    d.line((s*0.50, s*0.72, s*0.50, s*0.84), fill=WHITE, width=7)
    d.polygon([(s*0.42, s*0.36), (s*0.64, s*0.47), (s*0.42, s*0.58)], fill=WHITE)


def icon_movies(d, s):
    # Clapperboard / film strip
    d.rounded_rectangle((s*0.14, s*0.20, s*0.86, s*0.80), radius=10, outline=WHITE, width=7)
    d.line((s*0.14, s*0.38, s*0.86, s*0.38), fill=WHITE, width=6)
    for x in (0.30, 0.50, 0.70):
        d.line((s*x, s*0.20, s*(x-0.08), s*0.38), fill=WHITE, width=6)
    d.polygon([(s*0.43, s*0.48), (s*0.63, s*0.59), (s*0.43, s*0.70)], fill=WHITE)


def icon_series(d, s):
    # Stacked screens / episodes
    d.rounded_rectangle((s*0.12, s*0.30, s*0.78, s*0.82), radius=8, outline=WHITE, width=7)
    d.line((s*0.24, s*0.18, s*0.88, s*0.18), fill=WHITE, width=6)
    d.line((s*0.88, s*0.18, s*0.88, s*0.70), fill=WHITE, width=6)
    d.polygon([(s*0.38, s*0.44), (s*0.58, s*0.56), (s*0.38, s*0.68)], fill=WHITE)


def icon_star(d, s, filled=True, color=WHITE):
    cx, cy = s / 2, s / 2
    r_out = s * 0.40
    r_in = s * 0.17
    pts = []
    for i in range(10):
        ang = math.radians(i * 36 - 90)
        r = r_out if i % 2 == 0 else r_in
        pts.append((cx + r * math.cos(ang), cy + r * math.sin(ang)))
    if filled:
        d.polygon(pts, fill=color)
    else:
        d.polygon(pts, outline=color, width=6)


def icon_search(d, s):
    d.ellipse((s*0.16, s*0.16, s*0.68, s*0.68), outline=WHITE, width=8)
    d.line((s*0.60, s*0.60, s*0.84, s*0.84), fill=WHITE, width=9)


def icon_settings(d, s):
    cx, cy = s / 2, s / 2
    r_outer = s * 0.38
    r_inner = s * 0.28
    # Gear teeth
    for i in range(8):
        ang = math.radians(i * 45)
        x1 = cx + r_inner * 0.7 * math.cos(ang)
        y1 = cy + r_inner * 0.7 * math.sin(ang)
        x2 = cx + r_outer * math.cos(ang)
        y2 = cy + r_outer * math.sin(ang)
        d.line((x1, y1, x2, y2), fill=WHITE, width=12)
    d.ellipse((cx - r_inner, cy - r_inner, cx + r_inner, cy + r_inner), fill=WHITE)
    r_hole = s * 0.13
    d.ellipse((cx - r_hole, cy - r_hole, cx + r_hole, cy + r_hole), fill=(0, 0, 0, 0))


def icon_play(d, s):
    d.polygon([(s*0.26, s*0.16), (s*0.82, s*0.50), (s*0.26, s*0.84)], fill=WHITE)


def make_placeholder(width, height, filename, label):
    img = Image.new("RGB", (width, height), CARD_BG)
    draw = ImageDraw.Draw(img)
    draw.rectangle((0, 0, width - 1, height - 1), outline=CARD_BORDER, width=3)
    cx, cy = width // 2, int(height * 0.44)
    draw_kodi_diamond(draw, cx, cy, min(width, height) // 5)
    font = load_font(max(16, min(width, height) // 11), bold=True)
    tw = draw.textbbox((0, 0), label, font=font)[2]
    draw.text((cx - tw // 2, int(height * 0.72)), label, font=font, fill=MUTED)
    img.save(os.path.join(OUT_DIR, filename), "PNG", optimize=True)


def main():
    print("Generating DWxtream Kodi Estuary artwork...")
    # Background
    make_estuary_background(1920, 1080).save(os.path.join(OUT_DIR, "bg_estuary.png"), "PNG", optimize=True)
    # Splash screens
    make_splash(1920, 1080, "splash_screen_fhd.png")
    make_splash(1280, 720, "splash_screen_hd.png")
    # Roku channel icons
    make_channel_icon(540, 405, "mm_icon_focus_fhd.png")
    make_channel_icon(290, 218, "mm_icon_focus_hd.png")
    make_channel_icon(108, 69, "mm_icon_side_fhd.png", compact=True)
    make_channel_icon(108, 69, "mm_icon_side_hd.png", compact=True)
    # Header logo
    make_logo()
    # Sidebar & UI icons
    make_icon("icon_home", icon_home)
    make_icon("icon_live", icon_live)
    make_icon("icon_movies", icon_movies)
    make_icon("icon_series", icon_series)
    make_icon("icon_favorites", lambda d, s: icon_star(d, s, filled=True, color=WHITE))
    make_icon("icon_star_filled", lambda d, s: icon_star(d, s, filled=True, color=(255, 198, 41)))
    make_icon("icon_star_empty", lambda d, s: icon_star(d, s, filled=False, color=MUTED))
    make_icon("icon_search", icon_search)
    make_icon("icon_settings", icon_settings)
    make_icon("icon_play", icon_play)
    # Placeholders
    make_placeholder(320, 180, "placeholder_channel.png", "LIVE TV")
    make_placeholder(240, 360, "placeholder_poster.png", "DWXTREAM")
    print(f"Done! Generated {len(os.listdir(OUT_DIR))} assets in {OUT_DIR}")


if __name__ == "__main__":
    main()
