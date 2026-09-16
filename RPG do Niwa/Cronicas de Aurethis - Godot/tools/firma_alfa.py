"""Endurece o alfa de uma folha recortada com borda esfumada.

POR QUE ISTO EXISTE
-------------------
O sprite de campo desenha com `ALPHA_CUT_DISCARD` (ver `UnitSprite3D`), e sob
recorte nao existe meio-termo: o motor compara o alfa com 0,5 e o pixel fica
inteiro ou some. Isso e de proposito — transparencia de verdade obrigaria a
ordenar por profundidade, coisa que o visual de 32 bits nao fazia.

Quinze das dezesseis folhas do elenco sao recortadas com alfa duro: so a orla
anti-serrilhada fica no meio do caminho, e ela e fina. A folha do Bill veio
esfumada de ponta a ponta — **40% dos pixels desenhados dele estavam abaixo do
corte**, contra 22% do segundo pior e ~12% do elenco tipico. O efeito em jogo
nao foi "o Bill esta meio transparente": foi o Bill SUMIR. Perdia o contorno,
perdia a sombra de contato, e o que sobrava era roupa branca esburacada em
cima de um piso claro.

Medido, celula 0: 4798 pixels parcialmente opacos contra 1544 opacos — razao
3,11. No Ronin a mesma razao e 0,01.

O QUE ELE FAZ
-------------
Binariza: alfa >= PISO vira opaco, abaixo vira vazio. Binarizar nao perde
informacao nenhuma no caminho do jogo, porque o recorte ja binarizava — so
binarizava no lugar errado, comendo quase metade do desenho. O que muda e a
folha de contato 2D, que compunha o esfumado e por isso mostrava um Bill
inteiro enquanto o jogo mostrava um fantasma. Era a folha que mentia.

PISO em 30 (de 255) foi escolhido olhando: de 15 a 100 o resultado e o mesmo
corpo solido, e 30 e baixo o bastante para nao comer a orla das laminas de
cristal, que sao finas.

USO
---
    python tools/firma_alfa.py bill_final
"""
import sys
import os
from PIL import Image

PASTA = os.path.join(os.path.dirname(__file__), "..", "art", "importado")
PISO = 30


def firmar(prefixo):
    tocadas = 0
    for i in range(16):
        p = os.path.join(PASTA, "%s_%d.png" % (prefixo, i))
        if not os.path.exists(p):
            continue
        im = Image.open(p).convert("RGBA")
        a = im.getchannel("A")
        antes = sum(1 for v in a.tobytes() if 2 < v < 128)
        dura = a.point(lambda v: 255 if v >= PISO else 0)
        if list(dura.tobytes()) == list(a.tobytes()):
            print("  %s_%d  ja era duro" % (prefixo, i))
            continue
        im.putalpha(dura)
        im.save(p)
        depois = sum(1 for v in dura.tobytes() if 2 < v < 128)
        print("  %s_%d  frouxos %d -> %d" % (prefixo, i, antes, depois))
        tocadas += 1
    print("%s: %d celulas regravadas" % (prefixo, tocadas))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__)
        raise SystemExit(2)
    for pre in sys.argv[1:]:
        firmar(pre)
