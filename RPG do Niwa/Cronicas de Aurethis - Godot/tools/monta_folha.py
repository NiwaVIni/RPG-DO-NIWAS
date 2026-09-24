# -*- coding: utf-8 -*-
"""A folha de contato das cidades: as dezesseis em quatro por quatro.

    python tools/monta_folha.py capturas/cidades_do_mundo

Roda DEPOIS de tools/FotoCidades.gd. Cada quadro leva o id escrito no canto,
para o cliente saber de quem e a cidade sem abrir o arquivo. Pede Pillow.
"""
import glob
import os
import sys

from PIL import Image, ImageDraw

pasta = sys.argv[1] if len(sys.argv) > 1 else "capturas/cidades_do_mundo"
LADO = 4
TH = 270

arquivos = sorted(f for f in glob.glob(os.path.join(pasta, "*.png"))
                  if os.path.basename(f) != "TODAS.png")
if not arquivos:
    sys.exit("nenhuma foto em %s" % pasta)

folha = Image.new("RGB", (LADO * TH, LADO * TH), (24, 22, 20))
tinta = ImageDraw.Draw(folha)
for i, caminho in enumerate(arquivos):
    x, y = (i % LADO) * TH, (i // LADO) * TH
    folha.paste(Image.open(caminho).convert("RGB").resize((TH, TH)), (x, y))
    tinta.rectangle([x, y, x + TH - 1, y + TH - 1], outline=(90, 86, 80))
    tinta.text((x + 6, y + 6), os.path.splitext(os.path.basename(caminho))[0],
               fill=(255, 240, 200))
folha.save(os.path.join(pasta, "TODAS.png"))
print("TODAS.png: %d cidades" % len(arquivos))
