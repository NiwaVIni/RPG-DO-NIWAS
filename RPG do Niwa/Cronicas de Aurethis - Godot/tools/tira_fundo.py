"""Apaga o FUNDO CHAPADO que sobrou numa celula recortada.

POR QUE ISTO EXISTE
-------------------
A celula de MAGIA do Ronin (`ronin_lancer_hd_8`) veio com um retangulo azul
quase preto por tras dele — a cor #030622 com alfa 230, encostando nas quatro
bordas. E restinho do recorte: a folha de origem tinha fundo, e ali ele nao
saiu. Em jogo isso nao e sutil, porque o sprite e uma placa: sempre que o
Ronin usa a pose de magia, uma caixa escura aparece atras dele no meio do
campo.

Varri as 144 celulas do elenco (dezesseis folhas, nove poses) procurando cor
opaca repetida na moldura de um pixel. So esta apareceu. Nao e um problema de
processo, e uma celula.

O QUE ELE FAZ
-------------
Preenchimento por inundacao a partir das bordas, so em pixel parecido com a
cor de fundo lida na propria moldura. Inundacao e nao "apaga toda cor
parecida" porque a mesma cor pode aparecer DENTRO do desenho — no azul da capa
do Ronin ela aparece — e la ela e desenho, nao fundo. O que define fundo e
estar ligado a borda.

USO
---
    python tools/tira_fundo.py ronin_lancer_hd_8
"""
import sys
import os
from collections import Counter, deque
from PIL import Image

PASTA = os.path.join(os.path.dirname(__file__), "..", "art", "importado")
## Distancia maxima, por canal, para um pixel contar como fundo. A borda do
## retangulo e anti-serrilhada; sem folga sobra uma orla de um pixel.
FOLGA = 26


def cor_de_fundo(px, w, h):
    c = Counter()
    for x in range(w):
        for y in (0, h - 1):
            if px[x, y][3] > 200:
                c[px[x, y]] += 1
    for y in range(h):
        for x in (0, w - 1):
            if px[x, y][3] > 200:
                c[px[x, y]] += 1
    return c.most_common(1)[0][0] if c else None


def tirar(nome):
    p = os.path.join(PASTA, "%s.png" % nome)
    im = Image.open(p).convert("RGBA")
    w, h = im.size
    px = im.load()
    fundo = cor_de_fundo(px, w, h)
    if fundo is None:
        print("%s: nada opaco na moldura, nada a fazer" % nome)
        return

    def parecido(v):
        return (v[3] > 40
                and all(abs(v[i] - fundo[i]) <= FOLGA for i in range(3)))

    visto = [[False] * h for _ in range(w)]
    fila = deque()
    for x in range(w):
        for y in (0, h - 1):
            fila.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            fila.append((x, y))
    n = 0
    while fila:
        x, y = fila.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or visto[x][y]:
            continue
        visto[x][y] = True
        if not parecido(px[x, y]):
            continue
        px[x, y] = (0, 0, 0, 0)
        n += 1
        fila.extend([(x+1, y), (x-1, y), (x, y+1), (x, y-1)])
    im.save(p)
    print("%s: %d pixels de fundo apagados (cor %s)" % (nome, n, fundo))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__)
        raise SystemExit(2)
    for n in sys.argv[1:]:
        tirar(n)
