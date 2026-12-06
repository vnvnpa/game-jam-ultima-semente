"""Vinhas do Jardineiro/Brotos e buraco da Minhoca Kaizen em pixel art (mesmo kit e paleta do jogo).

Gera em assets/art/fx/:
  vine_trap.png  128x128  aviso no chão da armadilha (raio útil 62 px, como o slam.png)
  vine_burst.png 512x128  4 quadros das vinhas brotando do chão
  vine_bind.png  192x48   4 quadros das vinhas enroladas no Kael (centro = posição dele)
  mound.png      200x40   5 estágios do buraco/montinho antes da Minhoca sair (centro = (20, 24))
"""
import os, math, random
from pix import C, hx, BAYER4, sheet, contact
from ui_pal import L, R, edge_color

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "assets", "art", "fx")
DIRT = [hx(s) for s in ["#140b06", "#2a190c", "#4a2f17", "#76502a", "#a47a45", "#cfa468", "#ecd09a"]]
WHITE = hx("#ffffff")


def outline(c):
    c.sel_outline(edge_color)
    return c


# ------------------------------------------------------------------ tendril
def tendril(c, x0, y0, ang, length, curl, w0, f=0.0, thorns=True, leaf=True, steps=None):
    """Vinha que sobe de (x0,y0) na direção `ang` (rad), curvando `curl` rad no total e afinando até a ponta."""
    steps = steps or max(6, int(length))
    pts = []
    x, y, a = float(x0), float(y0), ang
    for i in range(steps):
        t = i / max(1, steps - 1)
        a = ang + curl * t * t + math.sin(t * 5.0 + f) * 0.12
        x += math.cos(a) * length / steps
        y += math.sin(a) * length / steps
        pts.append((x, y, t, a))
    # corpo: sombra, base, brilho (3 passadas deslocadas, afinando com t)
    for (x, y, t, a) in pts:
        w = max(0.6, w0 * (1.0 - t * 0.85))
        c.disc(x + 0.6, y + 0.8, w, L[1])
    for (x, y, t, a) in pts:
        w = max(0.6, w0 * (1.0 - t * 0.85))
        c.disc(x, y, w, L[2] if t < 0.6 else L[3])
    for (x, y, t, a) in pts:
        w = max(0.5, w0 * (1.0 - t * 0.85))
        if w > 1.2:
            c.disc(x - w * 0.35, y - w * 0.35, w * 0.55, L[3])
            c.px(x - w * 0.45, y - w * 0.5, L[5])
    # espinhos nas pontas laterais
    if thorns:
        for i in range(3, len(pts) - 2, 4):
            x, y, t, a = pts[i]
            s = 1 if (i // 4) % 2 == 0 else -1
            nx, ny = -math.sin(a) * s, math.cos(a) * s
            w = max(0.6, w0 * (1.0 - t * 0.85))
            c.px(x + nx * (w + 1), y + ny * (w + 1), L[4])
            c.px(x + nx * (w + 2), y + ny * (w + 2), L[5])
    # folha na ponta
    if leaf and len(pts) > 2:
        x, y, t, a = pts[-1]
        for k, sgn in enumerate((-1, 1)):
            la = a + sgn * 0.9
            lx, ly = x + math.cos(la) * 3.0, y + math.sin(la) * 3.0
            c.poly([(x, y), (x + math.cos(la - 0.5) * 2.5, y + math.sin(la - 0.5) * 2.5),
                    (lx + math.cos(la) * 2.0, ly + math.sin(la) * 2.0),
                    (x + math.cos(la + 0.5) * 2.5, y + math.sin(la + 0.5) * 2.5)], L[4])
            c.px(lx, ly, L[6])
    return pts


def soil_crack(c, x, y, r, rnd):
    """Terra remexida e rachadura na base de uma vinha."""
    c.ellipse(x, y + 1, r + 2, r * 0.45 + 1, DIRT[1])
    c.ellipse(x, y, r, r * 0.4, DIRT[0])
    for _ in range(4):
        px_, py_ = x + rnd.uniform(-r - 3, r + 3), y + rnd.uniform(-2, 3)
        c.px(px_, py_, DIRT[4 if rnd.random() < 0.5 else 3])


# ------------------------------------------------------------------ armadilha: aviso no chão
def vine_trap():
    c = C(128, 128)
    cx = cy = 63.5
    for y in range(128):
        for x in range(128):
            d = math.hypot(x - cx, y - cy) / 62.0
            if d <= 1.0:
                t = 0.06 + d ** 3 * 0.24
                if t > BAYER4[y % 4, x % 4]:
                    c.px(x, y, L[3])
    for a10 in range(0, 3600, 3):
        a = math.radians(a10 / 10)
        dash = (a10 // 60) % 2 == 0
        for (rr, col) in ((62, L[5] if dash else L[4]), (61, L[4] if dash else L[3]), (60, L[3] if dash else L[2])):
            c.px(round(cx + rr * math.cos(a)), round(cy + rr * math.sin(a)), col)
    rnd = random.Random(5)
    # brotos de vinha apontando para dentro: já mostram o que vai brotar
    for k in range(10):
        a = math.radians(k * 36 + 11)
        bx, by = cx + math.cos(a) * 56, cy + math.sin(a) * 56
        inward = a + math.pi
        for s in range(11):
            t = s / 10.0
            aa = inward + math.sin(t * 3.4 + k) * 0.5
            x = bx + math.cos(inward) * s * 1.7 + math.cos(aa + 1.57) * math.sin(t * 5 + k) * 1.2
            y = by + math.sin(inward) * s * 1.7 + math.sin(aa + 1.57) * math.sin(t * 5 + k) * 1.2
            w = 2 if s < 6 else 1
            c.disc(x, y, w * 0.8, L[4] if s % 3 else L[5])
        c.px(bx + math.cos(inward) * 20, by + math.sin(inward) * 20, L[6])
    # tufos de folhas soltos no miolo e marcas de terra
    for _ in range(14):
        a, rr = rnd.uniform(0, 6.28), rnd.uniform(8, 44)
        x, y = cx + math.cos(a) * rr, cy + math.sin(a) * rr
        c.px(x, y, L[4]); c.px(x + 1, y, L[3]); c.px(x, y - 1, L[5])
    return c


# ------------------------------------------------------------------ vinhas brotando
def vine_burst():
    frames = []
    rnd = random.Random(21)
    bases = []
    for k in range(10):   # círculo externo
        a = math.radians(k * 36 + 11)
        bases.append((63.5 + math.cos(a) * 44, 82 + math.sin(a) * 36, rnd.uniform(0.8, 1.2), rnd.uniform(-0.7, 0.7)))
    for k in range(4):    # miolo
        a = math.radians(k * 90 + 40)
        bases.append((63.5 + math.cos(a) * 16, 84 + math.sin(a) * 12, rnd.uniform(0.9, 1.3), rnd.uniform(-0.5, 0.5)))
    bases.sort(key=lambda b: b[1])   # de trás para a frente
    grow = [0.30, 0.62, 1.0, 0.82]
    for f in range(4):
        c = C(128, 128)
        for (bx, by, sc, lean) in bases:
            soil_crack(c, bx, by, 5, random.Random(int(bx * 10 + by)))
        for (bx, by, sc, lean) in bases:
            L_ = 44 * grow[f] * sc
            w0 = 3.4 if f > 0 else 2.6
            tendril(c, bx, by, -math.pi / 2 + lean * 0.5, L_, lean * 1.1 * (1 if f > 1 else 0.6), w0, f=f * 1.3, leaf=(f >= 2))
        # terra voando ao brotar
        for _ in range(10 if f < 3 else 4):
            a = rnd.uniform(0, 6.28)
            rr = rnd.uniform(20, 56)
            x, y = 63.5 + math.cos(a) * rr, 84 + math.sin(a) * rr * 0.8 - (3 + f * 4) * rnd.uniform(0.3, 1)
            c.px(x, y, DIRT[4]); c.px(x + 1, y, DIRT[3])
        outline(c)
        frames.append(c)
    return sheet(frames, 4)


# ------------------------------------------------------------------ vinhas no Kael
def vine_bind():
    frames = []
    for f in range(4):
        c = C(48, 48)
        sway = math.sin(f * math.pi / 2) * 1.2
        # brotos no chão, junto dos pés
        for (x0, a, cv) in ((12, -1.9, -0.5), (18, -1.65, 0.4), (30, -1.5, -0.4), (36, -1.25, 0.5)):
            soil_crack(c, x0, 40, 2.5, random.Random(x0))
            tendril(c, x0, 40, a, 10 + (f % 2) * 1.5, cv + sway * 0.1, 1.9, f=f * 1.1, leaf=True, thorns=False)
        # bandas enroladas: só a metade da frente aparece (o Kael continua visível por dentro)
        for (by, rx, ph) in ((14, 8.0, 0.0), (23, 9.0, 2.2), (32, 8.0, 4.0)):
            for i in range(0, 360, 3):
                a = math.radians(i) + ph + f * 0.35
                if math.sin(a) <= 0.05:
                    continue
                x = 24 + math.cos(a) * rx
                y = by + math.sin(a) * 3.0 + math.cos(ph) * math.cos(a) * 1.5
                c.px(x, y, L[2]); c.px(x, y + 1, L[1]); c.px(x, y - 1, L[3] if math.cos(a) < 0.3 else L[4])
            for k in range(3):
                a = math.radians(k * 120 + 40) + ph + f * 0.35
                if math.sin(a) > 0.3:
                    x, y = 24 + math.cos(a) * (rx + 1.5), by + math.sin(a) * 3.0
                    c.px(x, y, L[4]); c.px(x + math.cos(a), y + 1, L[5])
        outline(c)
        frames.append(c)
    return sheet(frames, 4)


# ------------------------------------------------------------------ buraco da Minhoca
def dome(c, cx, cy, rx, ry, ramp, lift=0.9):
    """Montinho de terra sombreado (luz vinda do alto à esquerda), com dither entre tons."""
    n = len(ramp)
    for y in range(int(cy - ry - 2), int(cy + ry + 3)):
        for x in range(int(cx - rx - 2), int(cx + rx + 3)):
            dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            d2 = dx * dx + dy * dy
            if d2 > 1.0:
                continue
            dz = math.sqrt(1.0 - d2) * lift
            lam = max(0.0, (-dx * 0.55 - dy * 0.65 + dz * 0.5))
            t = min(1.0, lam) * (n - 1) * 0.85 + 0.6
            lo = int(t)
            idx = lo + (1 if (t - lo) > BAYER4[y % 4, x % 4] else 0)
            c.px(x, y, ramp[max(0, min(n - 1, idx))])


def mound_stage(s):
    c = C(40, 40)
    cx, cy = 20, 24
    rnd = random.Random(3 + s)
    rx = [8, 10, 12.5, 14, 15][s]
    ry = [3.6, 5, 6.5, 7.2, 7.6][s]
    # sombra no chão
    c.ellipse(cx + 1, cy + ry * 0.55, rx + 2, ry * 0.7, DIRT[0])
    dome(c, cx, cy, rx, ry, DIRT, lift=[0.5, 0.8, 1.0, 1.1, 1.2][s])
    # buraco escuro no topo (cresce)
    hr_x, hr_y = [2.5, 3.5, 5, 6, 6.5][s], [1.2, 1.8, 2.6, 3.1, 3.3][s]
    c.ellipse(cx, cy - 1, hr_x + 1, hr_y + 1, DIRT[3])
    c.ellipse(cx, cy - 0.5, hr_x, hr_y, DIRT[0])
    c.ellipse(cx, cy, hr_x - 1, max(0.6, hr_y - 1), hex_dark())
    if s >= 4:   # vai brotar: brilho avermelhado no fundo do buraco
        c.ellipse(cx, cy, hr_x - 1.5, max(0.6, hr_y - 1.2), R[2])
        c.px(cx - 1, cy, R[4]); c.px(cx, cy, R[3]); c.px(cx + 1, cy, R[4])
    # raízes/pontas de vinha escapando do buraco
    for k in range(s):
        a = -math.pi / 2 + (k - (s - 1) / 2) * 0.7
        x0, y0 = cx + math.cos(a) * hr_x * 0.6, cy - 1 + math.sin(a) * hr_y * 0.5
        for j in range(3 + s):
            x = x0 + math.cos(a) * j * 1.2 + math.sin(j * 1.3 + k) * 0.6
            y = y0 + math.sin(a) * j * 1.2 - j * 0.3
            c.px(x, y, DIRT[2] if j < 2 else L[2]); c.px(x, y - 1, L[4] if j >= 2 else DIRT[3])
    # pedras e torrões
    for _ in range(3 + s):
        a = rnd.uniform(math.pi * 0.1, math.pi * 0.9) + math.pi
        rr = rnd.uniform(0.55, 1.1)
        x, y = cx + math.cos(a) * rx * rr, cy + math.sin(a) * ry * rr + 1
        c.px(x, y, DIRT[5]); c.px(x + 1, y, DIRT[4]); c.px(x, y + 1, DIRT[2])
    # torrões no ar nos estágios finais
    for _ in range([0, 0, 1, 3, 6][s]):
        x, y = cx + rnd.uniform(-rx, rx), cy - ry - rnd.uniform(1, 4 + s)
        c.px(x, y, DIRT[4]); c.px(x + 1, y, DIRT[3])
    return outline(c)


def hex_dark():
    return hx("#05030a")


def mound():
    return sheet([mound_stage(s) for s in range(5)], 5)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    items = {"vine_trap.png": vine_trap(), "vine_burst.png": vine_burst(), "vine_bind.png": vine_bind(), "mound.png": mound()}
    for n, im in items.items():
        im.save(os.path.join(OUT, n))
    contact([items["vine_trap.png"].img(), items["vine_burst.png"].img(), items["vine_bind.png"].img(), items["mound.png"].img()],
            3, 1, "/tmp/vines_preview.png", bg=(24, 40, 42, 255))
    print("ok")
