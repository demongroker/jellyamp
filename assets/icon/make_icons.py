#!/usr/bin/env python3
"""Draw the JellyAmp launcher art (j-wave: white J + sky-blue audio wave on near-black)."""
from PIL import Image, ImageDraw

BLACK = (0x0A, 0x0A, 0x0A)
WHITE = (255, 255, 255)
WAVE = (0x7D, 0xD3, 0xFC)


def draw_mark(size, bg=None, ss=4, scale=1.0, j_color=WHITE, wave_color=WAVE):
    """J stem+hook with a horizontal wave across it. Coordinates are in a 108 box."""
    S = int(size * ss)
    k = S / 108.0 * scale
    im = Image.new("RGBA", (S, S), (bg + (255,)) if bg else (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    sw = max(1, round(11 * k))
    cx = (S / 2) - 5 * k  # centre the 20..82 span

    def X(v):
        return cx + (v - 51) * k

    def Y(v):
        return S / 2 + (v - 53) * k

    # J: stem down, 180 deg hook to the left
    d.line([(X(56), Y(24)), (X(56), Y(62))], fill=j_color + (255,), width=sw)
    r = 15 * k
    d.arc([X(41) - r, Y(62) - r, X(41) + r, Y(62) + r], start=0, end=180, fill=j_color + (255,), width=sw)
    # round caps
    for px, py in ((X(56), Y(24)), (X(56), Y(62)), (X(41), Y(77)), (X(26), Y(62))):
        rr = sw / 2
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=j_color + (255,))
    # wave across the stem (drawn last, above the J)
    d.line([(X(26), Y(54)), (X(82), Y(54))], fill=wave_color + (255,), width=sw)
    for px in (X(26), X(82)):
        rr = sw / 2
        d.ellipse([px - rr, Y(54) - rr, px + rr, Y(54) + rr], fill=wave_color + (255,))
    return im.resize((size, size), Image.LANCZOS)


def flat_square(size):
    return draw_mark(size, bg=BLACK, scale=1.35)


if __name__ == "__main__":
    base = "/home/adnan/finamp"
    res = f"{base}/android/app/src/main/res"
    icon_dir = f"{base}/assets/icon"

    flat_square(1024).save(f"{icon_dir}/icon_combined.png")
    flat_square(1024).save(f"{icon_dir}/icon_combined_macos.png")
    Image.new("RGB", (1024, 1024), BLACK).save(f"{icon_dir}/icon_background.png")
    draw_mark(1024).save(f"{icon_dir}/icon_foreground.png")
    draw_mark(1024, j_color=WHITE, wave_color=WHITE).save(f"{icon_dir}/icon_monochrome.png")
    flat_square(1024).save(f"{icon_dir}/icon_square_bg-black.png")
    flat_square(1024).save(f"{icon_dir}/icon_square_bg-white.png")
    draw_mark(1024, bg=WHITE, scale=1.35).save(f"{icon_dir}/icon_square_visually-centered_bg-white.png")
    flat_square(1024).save(f"{icon_dir}/icon_square_visually-centered_bg-black.png")
    draw_mark(1024, j_color=WHITE, wave_color=WHITE).save(f"{icon_dir}/icon_white_noborder.png")

    dens = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for d, k in dens.items():
        flat_square(int(48 * k)).save(f"{res}/mipmap-{d}/ic_launcher.png")
        fg_px = int(108 * k)
        draw_mark(fg_px).save(f"{res}/drawable-{d}/ic_launcher_foreground.png")
        draw_mark(fg_px, j_color=WHITE, wave_color=WHITE).save(f"{res}/drawable-{d}/ic_launcher_monochrome.png")
        Image.new("RGB", (fg_px, fg_px), BLACK).save(f"{res}/drawable-{d}/ic_launcher_background.png")
        splash_px = {1: 192, 1.5: 288, 2: 384, 3: 576, 4: 768}[k]
        for name in ("splash", "android12splash"):
            im = Image.new("RGBA", (splash_px, splash_px), (0, 0, 0, 0))
            disc = Image.new("RGBA", (splash_px, splash_px), (0, 0, 0, 0))
            dd = ImageDraw.Draw(disc)
            pad = int(splash_px * 0.08)
            dd.ellipse([pad, pad, splash_px - pad, splash_px - pad], fill=(0x13, 0x13, 0x16, 255))
            im.alpha_composite(disc)
            im.alpha_composite(draw_mark(splash_px, scale=0.92))
            im.save(f"{res}/drawable-{d}/{name}.png")

    print("icons written")
