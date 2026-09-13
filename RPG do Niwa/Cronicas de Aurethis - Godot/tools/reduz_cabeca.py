"""Diminui a CABECA de um heroi e devolve a altura dele ao padrao do elenco.

POR QUE ISTO EXISTE
-------------------
O Niwa veio com a cabeca desproporcional: 47 px de cabeca para 65 de corpo,
contra uns 32 para 80 no Alan e no Kobbin. Ao lado deles ele lia como outro
jogo. O cliente escolheu, entre tres previas (A: cabeca -20% e ele fica mais
baixo; B: cabeca -20% e a figura inteira volta a altura do elenco; C: -30% com
a mesma volta), a **B**.

E o inverso de `ajusta_cabeca.py` (Juka, cabeca MAIOR), e por isso nao cabe
la: aumentar cobre a caixa apagada com a cabeca nova, e diminuir DESCOBRE o
que estava em volta. Com caixa retangular, o ombro e a gola que caiam dentro
dela sumiam. Aqui a cabeca e um POLIGONO que contorna o ombro, marcado a olho
em folha ampliada com grade.

COMO
----
1. Recorta o poligono da cabeca, sem os pixels de efeito (chama azul da magia).
2. Encolhe por FATOR, ancorado no PESCOCO: o queixo continua onde estava.
3. Apaga ilhas de ate MAX_ILHA px que a reducao criou (pontas de cabelo que
   ficaram fora do poligono e perderam a ligacao com a cabeca).
4. Amplia a celula inteira pela MESMA escala, ancorada nos pes (x 64, y 152),
   ate o topo da frente voltar a y 40 — o corpo de 112 do elenco. Escala unica,
   senao o passo incha (o defeito do Ronin).

A queda (7) nao passa pelo passo 1: com o corpo deitado o poligono corta o
rosto do casaco e deixa emenda. Ela so e ampliada junto com as outras.

Le sempre do BACKUP, para rodar de novo nao encolher duas vezes.

USO
---
    python tools/reduz_cabeca.py niwa_final
"""
import os
import sys
from collections import deque

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEST = os.path.join(RAIZ, "art", "importado")

CHAO = 152
TOPO_DO_ELENCO = 40
PISO_ALFA = 80
MAX_ILHA = 15

## Poligono da cabeca e ponto do pescoco por pose, em pixels da celula 128x160.
HEROIS = {
    "niwa_final": {
        "origem": os.path.join(RAIZ, "art", "importado_backup_niwa_antes_cabeca_20260913"),
        "fator": 0.80,
        "cabecas": {
            0: ([(37, 39), (93, 39), (93, 90), (78, 90), (74, 86), (37, 86)], (60, 86)),
            1: ([(38, 41), (87, 41), (87, 86), (38, 86)], (61, 86)),
            2: ([(35, 40), (99, 40), (99, 92), (78, 92), (76, 86), (35, 86)], (58, 86)),
            3: ([(34, 44), (97, 44), (97, 86), (84, 88), (64, 88), (56, 90), (46, 93),
                 (34, 93)], (72, 88)),
            4: ([(20, 45), (75, 45), (75, 84), (66, 86), (64, 91), (50, 91), (48, 84),
                 (34, 82), (20, 82)], (57, 90)),
            5: ([(32, 45), (96, 45), (96, 82), (88, 92), (70, 92), (62, 84), (55, 80),
                 (32, 80)], (72, 90)),
            6: ([(44, 54), (82, 54), (87, 80), (78, 92), (62, 96), (48, 92), (44, 101),
                 (29, 101), (29, 60), (44, 60)], (62, 95)),
            8: ([(45, 50), (92, 50), (92, 90), (45, 90)], (63, 90)),
        },
    },
}


## Efeito azul (chama da magia) e fumaca roxa nao sao cabeca: ficam onde estao.
def efeito(c):
    return c[3] and ((c[2] > 150 and c[2] > c[0] + 50) or (c[2] > 170 and c[2] > c[1] + 30))


def binariza(im):
    im.putalpha(im.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    return im


def ilhas(im):
    a = im.getchannel("A").load()
    w, h = im.size
    vis = bytearray(w * h)
    out = []
    for y in range(h):
        for x in range(w):
            if a[x, y] and not vis[y * w + x]:
                q = deque([(x, y)])
                vis[y * w + x] = 1
                pts = []
                while q:
                    p = q.popleft()
                    pts.append(p)
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            nx, ny = p[0] + dx, p[1] + dy
                            if 0 <= nx < w and 0 <= ny < h and a[nx, ny] and not vis[ny * w + nx]:
                                vis[ny * w + nx] = 1
                                q.append((nx, ny))
                out.append(pts)
    return out


def limpa_ilhas(novo, original):
    antes = {frozenset(p) for p in ilhas(original) if len(p) <= MAX_ILHA}
    px = novo.load()
    apagados = 0
    for pts in ilhas(novo):
        if len(pts) <= MAX_ILHA and frozenset(pts) not in antes:
            for p in pts:
                px[p] = (0, 0, 0, 0)
            apagados += len(pts)
    return apagados


def encolhe(im, poli, pescoco, fator):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).polygon(poli, fill=255)
    mp, ip = mask.load(), im.load()
    for y in range(im.height):
        for x in range(im.width):
            if mp[x, y] and efeito(ip[x, y]):
                mp[x, y] = 0
    cabeca = Image.new("RGBA", im.size, (0, 0, 0, 0))
    cabeca.paste(im, (0, 0), mask)
    corpo = im.copy()
    corpo.paste((0, 0, 0, 0), (0, 0, im.width, im.height), mask)
    bb = cabeca.getbbox()
    rec = cabeca.crop(bb)
    rec = binariza(rec.resize((max(1, round(rec.width * fator)),
                               max(1, round(rec.height * fator))), Image.LANCZOS))
    ox = round(pescoco[0] - (pescoco[0] - bb[0]) * fator)
    oy = round(pescoco[1] - (pescoco[1] - bb[1]) * fator)
    corpo.alpha_composite(rec, (ox, oy))
    return corpo, limpa_ilhas(corpo, im)


def amplia(im, escala):
    r = binariza(im.resize((round(im.width * escala), round(im.height * escala)), Image.LANCZOS))
    cx = im.width / 2.0
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(r, (round(cx - cx * escala), round(CHAO - CHAO * escala)), r)
    return out


def reduzir(prefixo):
    cfg = HEROIS[prefixo]
    celulas = {}
    for i in range(9):
        nome = "%s_%d.png" % (prefixo, i)
        caminho = os.path.join(cfg["origem"], nome)
        if not os.path.exists(caminho):
            continue
        im = Image.open(caminho).convert("RGBA")
        if i in cfg["cabecas"]:
            poli, pescoco = cfg["cabecas"][i]
            im, apagados = encolhe(im, poli, pescoco, cfg["fator"])
            print("  %s  cabeca x%.2f, %d px soltos apagados" % (nome, cfg["fator"], apagados))
        celulas[i] = im
    topo = celulas[0].getchannel("A").getbbox()[1]
    escala = (CHAO - TOPO_DO_ELENCO) / float(CHAO - topo)
    print("  topo da frente %d -> %d (figura x%.3f)" % (topo, TOPO_DO_ELENCO, escala))
    for i, im in celulas.items():
        final = amplia(im, escala)
        bb = final.getchannel("A").getbbox()
        if bb and (bb[0] == 0 or bb[2] == final.width or bb[1] == 0):
            print("  AVISO %s_%d encosta na borda: %s" % (prefixo, i, bb))
        final.save(os.path.join(DEST, "%s_%d.png" % (prefixo, i)))


def main():
    for prefixo in sys.argv[1:] or list(HEROIS):
        print(prefixo)
        reduzir(prefixo)


if __name__ == "__main__":
    main()
