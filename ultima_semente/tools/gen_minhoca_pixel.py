"""Sprite da Minhoca Kaizen (32x32): verme cego e segmentado, cabeça pálida com boca de dentes.
Rode:  cd tools && python3 gen_minhoca_pixel.py   (depois: python3 build_spriteframes.py)
Precisa da entrada "enemies/minhoca.png" em assets/art/manifest.json."""
import math, os
from gen_enemies_pixel import assemble, counts, S, OUT
from pix import C
from ui_pal import L, G, R, W, O
from creat import ell, tline, finish, squash, hurt_frames, death_frames


def minhoca(ph, mode="idle"):
    c = C(32, 32)
    walk = mode == "walk"
    bite = mode == "latch"
    # corpo segmentado de perfil (cabeça à direita); a onda percorre os segmentos
    segs = [(5.5, 4.2), (10.0, 4.8), (14.8, 5.2), (19.6, 5.4)]
    amp = 1.9 if walk else (0.6 if not bite else 1.1)
    for i, (sx, sr) in enumerate(segs):
        wave = S(ph - i * 0.16) * amp
        cy = 21.0 - sr * 0.45 - wave
        ell(c, sx, cy, sr, sr * 0.92, O[1:6] if i % 2 == 0 else O[0:5])
        c.line(int(sx - sr * 0.5), int(cy - sr * 0.8), int(sx - sr * 0.5), int(cy + sr * 0.6), O[0])
        c.px(int(sx + 1), int(cy + sr * 0.4), R[3])
    hx_ = 25.0
    hy_ = 21.0 - 5.0 * 0.45 - S(ph - 4 * 0.16) * amp
    # cabeça pálida e cega: sem olhos, anel de dentes
    ell(c, hx_, hy_, 5.6, 5.4, W[3:7] if not bite else W[2:6])
    open_r = 3.4 + (S(ph, 2) * 0.9 if bite else 0.0)
    c.ellipse(hx_ + 3.0, hy_ + 0.5, 2.6, open_r if bite else 2.0, R[1])
    for k in range(-2, 3):
        c.px(int(hx_ + 2.2 + abs(k) * 0.4), int(hy_ + 0.5 + k * (open_r * 0.45 if bite else 0.8)), W[6])
    # sulcos sensoriais no lugar dos olhos
    c.line(int(hx_ - 2), int(hy_ - 3), int(hx_ + 1), int(hy_ - 2), O[2])
    c.line(int(hx_ - 2), int(hy_ - 1), int(hx_ + 1), int(hy_), O[2])
    return finish(squash(c, 1.0, 1.0))


def make_minhoca():
    n = counts("minhoca")
    idle = [minhoca(i / n["idle"]) for i in range(n["idle"])]
    walk = [minhoca(i / n["walk"], "walk") for i in range(n["walk"])]
    latch = [minhoca(i / n["latch"], "latch") for i in range(n["latch"])]
    return {"idle": idle, "walk": walk, "latch": latch,
            "hurt": hurt_frames(idle[0], n["hurt"]),
            "death": death_frames(idle[0], n["death"], [O[4], O[5], R[4], W[5]], 7)}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    im = assemble("minhoca", make_minhoca())
    from PIL import Image
    src = im.img()
    big = src.resize((src.width * 4, src.height * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (30, 40, 42, 255)); bg.alpha_composite(big)
    bg.save("/tmp/minhoca_preview.png")
    print("ok", src.size)
