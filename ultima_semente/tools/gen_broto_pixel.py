"""Sprite do Broto Voraz (24x24): bulbo verde com folhinhas, boca cheia de dentes.
Rode:  cd tools && python3 gen_broto_pixel.py   (depois: python3 build_spriteframes.py)
Precisa da entrada "enemies/broto.png" em assets/art/manifest.json."""
import math, os
from gen_enemies_pixel import assemble, counts, S, OUT
from pix import C
from ui_pal import L, G, R, W, O
from creat import ell, tline, finish, squash, hurt_frames, death_frames


def broto(ph, mode="idle"):
    c = C(24, 24)
    walk = mode == "walk"
    latch = mode == "latch"
    bob = S(ph, 2) * (1.6 if walk else 0.6)
    cx, cy = 12.0, 14.0 - (abs(S(ph, 1)) * 1.8 if walk else 0.0) + bob * 0.3
    # raízes-perninhas
    for dx, k in ((-3.0, 0.0), (3.0, 0.5)):
        lift = max(0.0, S(ph + k, 1)) * 2.0 if walk else 0.0
        tline(c, cx + dx, cy + 4, cx + dx * 1.5, 21.5 - lift, 1.3, G[2])
        c.px(int(cx + dx * 1.5), int(22 - lift), G[3])
    # bulbo
    ell(c, cx, cy, 7.0, 6.4, L[1:7])
    # folhinhas oscilando
    sway = S(ph, 1) * 1.6
    tline(c, cx - 1, cy - 5.5, cx - 4.5 + sway, cy - 9.5, 1.6, L[4])
    tline(c, cx + 1, cy - 5.5, cx + 4.5 + sway, cy - 8.5, 1.6, L[5])
    c.px(int(cx - 4.5 + sway), int(cy - 10), L[6])
    # boca: fechada com dentes (idle/walk) ou escancarada (latch)
    open_h = 3.6 + S(ph, 2) * 0.8 if latch else (1.6 if not walk else 2.2 + S(ph, 2) * 0.6)
    c.ellipse(cx + 0.5, cy + 2.2, 4.6, open_h, R[1])
    for i in range(-3, 4):
        c.px(int(cx + 0.5 + i * 1.2), int(cy + 2.2 - open_h + 1), W[6])
        if latch or walk:
            c.px(int(cx + 0.5 + i * 1.2), int(cy + 2.2 + open_h - 1), W[5])
    # olhos
    c.rect(int(cx - 4), int(cy - 3), 2, 2, G[5]); c.px(int(cx - 4), int(cy - 3), W[6])
    c.rect(int(cx + 1), int(cy - 3), 2, 2, G[5]); c.px(int(cx + 1), int(cy - 3), W[6])
    return finish(squash(c, 1.0, 1.0))


def make_broto():
    n = counts("broto")
    idle = [broto(i / n["idle"]) for i in range(n["idle"])]
    walk = [broto(i / n["walk"], "walk") for i in range(n["walk"])]
    latch = [broto(i / n["latch"], "latch") for i in range(n["latch"])]
    return {"idle": idle, "walk": walk, "latch": latch,
            "hurt": hurt_frames(idle[0], n["hurt"]),
            "death": death_frames(idle[0], n["death"], [L[4], L[5], G[5], O[4]], 5)}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    im = assemble("broto", make_broto())
    from PIL import Image
    src = im.img()
    big = src.resize((src.width * 4, src.height * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (30, 40, 42, 255)); bg.alpha_composite(big)
    bg.save("/tmp/broto_preview.png")
    print("ok", src.size)
