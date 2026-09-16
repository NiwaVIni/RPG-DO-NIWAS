"""Junta os quadros de `capturas/porto/<cenario>/q*.png` em `capturas/porto/<cenario>.gif`.

Os quadros vêm de `tools/FotoPorto.tscn`; `fps.txt` em cada pasta diz a cadência.
Paleta por quadro, sem pontilhado, para o pixel dos bonecos não chuviscar.

USO: python tools/porto_gif.py [cenario ...]
"""
import glob
import os
import sys

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.path.join(RAIZ, "capturas", "porto")
LARGURA = 480


def main():
    pedidos = set(sys.argv[1:])
    for pasta in sorted(glob.glob(os.path.join(BASE, "*"))):
        nome = os.path.basename(pasta)
        if not os.path.isdir(pasta) or (pedidos and nome not in pedidos):
            continue
        quadros = sorted(glob.glob(os.path.join(pasta, "q*.png")))
        if not quadros:
            continue
        fps = 15
        caminho_fps = os.path.join(pasta, "fps.txt")
        if os.path.exists(caminho_fps):
            fps = max(1, int(float(open(caminho_fps).read().strip() or 15)))
        ## 480 de largura: a 640 o cenário dos dezesseis heróis passava de 40 MB.
        imgs = []
        for q in quadros:
            im = Image.open(q).convert("RGB")
            im = im.resize((LARGURA, round(im.height * LARGURA / im.width)), Image.BILINEAR)
            imgs.append(im.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
        saida = os.path.join(BASE, nome + ".gif")
        imgs[0].save(saida, save_all=True, append_images=imgs[1:], duration=int(1000 / fps), loop=0)
        print("%s: %d quadros a %d fps, %.1f MB" % (saida, len(imgs), fps, os.path.getsize(saida) / 1e6))


if __name__ == "__main__":
    main()
