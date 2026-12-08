#!/usr/bin/env python3
"""Draw the JellyAmp launcher art (teal->green gradient, four white bars)."""
import math
from PIL import Image, ImageDraw

TEAL = (0x0F, 0x76, 0x6E)
GREEN = (0x22, 0xC5, 0x5E)
DARK = (0x0B, 0x0F, 0x14)


def gradient(w, h):
    im = Image.new("RGB", (w, h))
    px = im.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        # ease so the teal holds a bit longer at the top
        tt = t ** 0.85
        c = tuple(round(TEAL[i] + (GREEN[i] - TEAL[i]) * tt) for i in range(3))
        for x in range(w):
            px[x, y] = c
    return im


def bars_mask(size, box_w_frac=0.60, box_h_frac=0.60, ss=4):
    """White rounded bars on transparent, bottom aligned, centred in size x size."""
    S = size * ss
    m = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(m)
    box_w = S * box_w_frac
    box_h = S * box_h_frac
    gap_frac = 0.22          # gap as a fraction of bar width
    n = 4
    bar_w = box_w / (n + (n - 1) * gap_frac)
    gap = bar_w * gap_frac
    heights = [0.46, 0.72, 1.0, 0.62]
    left = (S - box_w) / 2
    bottom = (S + box_h) / 2
    for i, hf in enumerate(heights):
        x0 = left + i * (bar_w + gap)
        top = bottom - box_h * hf
        d.rounded_rectangle([x0, top, x0 + bar_w, bottom], radius=bar_w / 2, fill=255)
    return m.resize((size, size), Image.LANCZOS)


def mark(size, bg="gradient", pad_frac=0.0, circle=True, ss=4):
    """Circle mark: gradient disc + white bars (transparent outside)."""
    S = size * ss
    disc = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(disc)
    inset = S * pad_frac
    r = (S - 2 * inset) / 2
    c = S / 2
    if circle:
        g = gradient(int(2 * r), int(2 * r)).convert("RGBA")
        gm = Image.new("L", g.size, 0)
        ImageDraw.Draw(gm).ellipse([0, 0, g.size[0] - 1, g.size[1] - 1], fill=255)
        disc.paste(g, (int(c - r), int(c - r)), gm)
    else:
        disc.paste(gradient(S, S).convert("RGBA"), (0, 0))
    inner = Image.new("L", (S, S), 0)
    inner.paste(bars_mask(S, 0.44, 0.44, ss=1), (0, 0))
    disc.paste(Image.new("RGBA", (S, S), (255, 255, 255, 255)), (0, 0), inner)
    return disc.resize((size, size), Image.LANCZOS)


def flat_square(size, ss=4):
    """Legacy/iOS icon: full-bleed gradient + white bars."""
    S = size * ss
    im = gradient(S, S).convert("RGBA")
    im.paste(Image.new("RGBA", (S, S), (255, 255, 255, 255)), (0, 0),
             bars_mask(S, 0.56, 0.56, ss=1))
    return im.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    import os
    base = "/home/adnan/finamp"
    res = f"{base}/android/app/src/main/res"
    icon_dir = f"{base}/assets/icon"

    # source art (for flutter_launcher_icons and future runs)
    flat_square(1024).save(f"{icon_dir}/icon_combined.png")
    flat_square(1024).save(f"{icon_dir}/icon_combined_macos.png")
    gradient(1024, 1024).save(f"{icon_dir}/icon_background.png")
    # foreground: bars inside the 66/108 safe zone -> 0.61 of canvas
    fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    fg.paste(Image.new("RGBA", (1024, 1024), (255, 255, 255, 255)), (0, 0),
             bars_mask(1024, 0.34, 0.34, ss=1))
    fg.save(f"{icon_dir}/icon_foreground.png")
    Image.new("RGBA", (1024, 1024), (0, 0, 0, 0)).save(f"{icon_dir}/icon_monochrome.png")
    Image.new("RGBA", (1024, 1024), (255, 255, 255, 255)).save(f"{icon_dir}/_white.png")
    # monochrome layer: bars only, white
    mono = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    mono.paste(Image.new("RGBA", (1024, 1024), (255, 255, 255, 255)), (0, 0),
               bars_mask(1024, 0.34, 0.34, ss=1))
    mono.save(f"{icon_dir}/icon_monochrome.png")
    os.remove(f"{icon_dir}/_white.png")

    dens = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

    for d, k in dens.items():
        legacy = int(48 * k)
        flat_square(legacy).save(f"{res}/mipmap-{d}/ic_launcher.png")
        fg_px = int(108 * k)
        Image.new("RGBA", (fg_px, fg_px), (0, 0, 0, 0)).save(
            f"{res}/drawable-{d}/ic_launcher_foreground.png")
        bars = Image.new("RGBA", (fg_px, fg_px), (0, 0, 0, 0))
        bars.paste(Image.new("RGBA", (fg_px, fg_px), (255, 255, 255, 255)), (0, 0),
                   bars_mask(fg_px, 0.31, 0.31, ss=4))
        bars.save(f"{res}/drawable-{d}/ic_launcher_foreground.png")
        bars.save(f"{res}/drawable-{d}/ic_launcher_monochrome.png")
        gradient(int(108 * k), int(108 * k)).save(f"{res}/drawable-{d}/ic_launcher_background.png")
        # splash: the circular mark centred on the dark launch background
        splash_px = {1: 192, 1.5: 288, 2: 384, 3: 576, 4: 768}[k]
        mark(splash_px, pad_frac=0.10).save(f"{res}/drawable-{d}/splash.png")
        mark(splash_px, pad_frac=0.10).save(f"{res}/drawable-{d}/android12splash.png")

    print("icons written")
