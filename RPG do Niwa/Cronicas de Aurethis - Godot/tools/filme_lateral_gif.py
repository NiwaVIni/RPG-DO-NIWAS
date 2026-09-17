"""Monta GIF lado a lado de filmes de `tools/FilmeLateral.tscn`.

USO: python tools/filme_lateral_gif.py saida.gif rotulo1 rotulo2 [...]
"""
import os
import sys

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.path.join(RAIZ, "capturas", "lateral")


def main():
    saida, rotulos = sys.argv[1], sys.argv[2:]
    x0, y0, x1, y1 = map(int, open(os.path.join(BASE, rotulos[0], "recorte.txt")).read().split())
    n = min(len([f for f in os.listdir(os.path.join(BASE, r)) if f.endswith(".png")]) for r in rotulos)
    w, h = x1 - x0, y1 - y0
    quadros = []
    for k in range(n):
        o = Image.new("RGB", (len(rotulos) * (w + 8), h + 22), (20, 20, 24))
        d = ImageDraw.Draw(o)
        for i, r in enumerate(rotulos):
            f = Image.open(os.path.join(BASE, r, "q%04d.png" % k)).convert("RGB").crop((x0, y0, x1, y1))
            o.paste(f, (i * (w + 8), 22))
            d.text((i * (w + 8) + 6, 5), r.upper(), fill=(255, 230, 120))
        quadros.append(o.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
    quadros[0].save(saida, save_all=True, append_images=quadros[1:], duration=33, loop=0)
    print(saida, n, "quadros", (w, h))


if __name__ == "__main__":
    main()
