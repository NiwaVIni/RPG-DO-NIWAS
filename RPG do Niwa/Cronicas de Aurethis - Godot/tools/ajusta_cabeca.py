"""Aumenta a CABECA de um heroi sem mexer no corpo.

POR QUE ISTO EXISTE
-------------------
O Juka veio de outra leva de arte (`testes_juka_v5_militar`) e saiu com
proporcao de soldado adulto: a cabeca dele era a menor do elenco, enquanto o
padrao do projeto e SD/chibi, de 2 a 2,5 cabecas. Ao lado do Alan e do Niwa
ele lia como outro jogo. O cliente escolheu, entre quatro previas (menor,
maior, cabeca maior, os dois juntos), a cabeca 15% maior com a altura mantida.

COMO
----
A caixa da cabeca de cada pose foi marcada A OLHO, numa folha ampliada com
grade — detectar cabeca por largura de silhueta erra nas poses em que o fuzil
cruza o rosto (mira e disparo). A caixa cresce ancorada no MEIO DE BAIXO, que
e o pescoco: a cabeca sobe e alarga, o queixo continua onde estava.

A queda (7) fica de fora: o corpo esta deitado e a cabeca quase nao aparece.

Le sempre do BACKUP, e nao da celula em jogo, para rodar de novo nao
multiplicar o aumento.

USO
---
    python tools/ajusta_cabeca.py juka_final
"""
import os
import sys

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEST = os.path.join(RAIZ, "art", "importado")
ORIGEM = os.path.join(RAIZ, "art", "importado_backup_bill_mv_juka_antes_recorte_20260912")

FATOR = 1.15

## Caixa da cabeca por pose, em pixels da celula 128x160: (x0, y0, x1, y1),
## com x1/y1 exclusivos. y1 e o pescoco.
CABECAS = {
    "juka_final": {
        0: (40, 40, 67, 70),
        1: (49, 41, 72, 68),
        2: (41, 42, 67, 70),
        3: (48, 45, 79, 74),
        4: (30, 46, 63, 72),
        5: (20, 55, 57, 77),
        6: (27, 46, 63, 78),
        8: (32, 49, 67, 80),
    },
}


def ajustar(prefixo):
    for indice, (x0, y0, x1, y1) in sorted(CABECAS[prefixo].items()):
        nome = "%s_%d.png" % (prefixo, indice)
        im = Image.open(os.path.join(ORIGEM, nome)).convert("RGBA")
        cabeca = im.crop((x0, y0, x1, y1))
        nl = round(cabeca.width * FATOR)
        na = round(cabeca.height * FATOR)
        cabeca = cabeca.resize((nl, na), Image.LANCZOS)
        cx = (x0 + x1) / 2.0
        ox = round(cx - nl / 2.0)
        oy = y1 - na
        saida = im.copy()
        ImageDraw.Draw(saida).rectangle((x0, y0, x1 - 1, y1 - 1), fill=(0, 0, 0, 0))
        saida.alpha_composite(cabeca, (max(0, ox), max(0, oy)),
                              (max(0, -ox), max(0, -oy)))
        saida.save(os.path.join(DEST, nome))
        print("  %s  cabeca %dx%d -> %dx%d, topo %d -> %d" % (
            nome, x1 - x0, y1 - y0, nl, na, y0, oy))


def main():
    for prefixo in sys.argv[1:] or list(CABECAS):
        print(prefixo)
        ajustar(prefixo)


if __name__ == "__main__":
    main()
