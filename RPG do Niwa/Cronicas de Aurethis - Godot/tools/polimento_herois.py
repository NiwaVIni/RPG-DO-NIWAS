"""Polimento das celulas dos herois SEM arte nova: so escala e alfa.

POR QUE ISTO EXISTE
-------------------
Pedido do cliente (13/09/2026, repassado pela direcao): melhorar a qualidade
dos sprites dos herois em batalha. A regra da casa e POLIR, nao refazer — o
cliente desenha a arte. Cada item aqui conserta um defeito MEDIDO numa celula
que ja existe, e grava backup antes de sobrescrever.

ITENS
-----
ronin   `ronin_lancer_hd_3` (passo de perfil) estava 13% maior que a celula 2:
        altura cabeca-pe sem a lanca 128 contra 113. O boneco inchava a cada
        passada de lado. Reescala por essa razao, ancorada nos pes.
juka    `juka_final_*` vieram com alfa ESFUMADO da origem: 13% dos pixels entre
        30 e 128, que o `ALPHA_CUT_DISCARD 0.5` do campo apaga — o peito e a
        calca apareciam furados. Binariza em LIMIAR_JUKA, escolhido na folha
        ampliada (30 fecha os furos sem halo; 64 e 80 ainda deixam furos).
        So o alfa muda; a cor fica.
lucca   `lucca_invocador_v2_*` vieram em 192x160 (o elenco e 128x160), com o
        corpo acima dos 112 e a base em 153-154. Escala UNICA pela celula de
        frente ate 112 (cabeca-pe, sem o cajado), base em 152, centro pelos pes,
        largura 128 onde o desenho couber — senao a menor largura par que caiba,
        ate LARG_MAX_LUCCA (o circulo da celula 5 passa de 160).

A ALTURA CABECA-PE ignora a lanca e as pontas: conta so linha com um trecho
opaco de pelo menos LARGURA_DE_CORPO px. Lanca e fita soltas sao mais finas.

USO
---
    python tools/polimento_herois.py ronin
    python tools/polimento_herois.py juka
"""
import os
import shutil
import sys

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEST = os.path.join(RAIZ, "art", "importado")
BACKUP = os.path.join(RAIZ, "art", "importado_backup_polimento_herois_20260913")

LARGURA_DE_CORPO = 14
PISO_ALFA = 80
LIMIAR_JUKA = 30


def fazer_backup(nomes):
    os.makedirs(BACKUP, exist_ok=True)
    marca = os.path.join(BACKUP, ".gdignore")
    if not os.path.exists(marca):
        open(marca, "w").close()
    for nome in nomes:
        destino = os.path.join(BACKUP, nome)
        ## Nunca sobrescreve o backup: rodar de novo nao pode apagar o original.
        if not os.path.exists(destino):
            shutil.copy2(os.path.join(DEST, nome), destino)


def origem(nome):
    """Le sempre do backup, para rodar de novo nao aplicar duas vezes."""
    b = os.path.join(BACKUP, nome)
    return Image.open(b if os.path.exists(b) else os.path.join(DEST, nome)).convert("RGBA")


def cabeca_pe(im):
    a = im.getchannel("A").load()
    w, h = im.size
    topo = base = None
    for y in range(h):
        trecho = melhor = 0
        for x in range(w):
            if a[x, y] >= 128:
                trecho += 1
                melhor = max(melhor, trecho)
            else:
                trecho = 0
        if melhor >= LARGURA_DE_CORPO:
            if topo is None:
                topo = y
            base = y
    return topo, base


def ronin():
    ref, alvo = "ronin_lancer_hd_2.png", "ronin_lancer_hd_3.png"
    fazer_backup([alvo])
    c2, c3 = origem(ref), origem(alvo)
    t2, b2 = cabeca_pe(c2)
    t3, b3 = cabeca_pe(c3)
    escala = (b2 - t2) / float(b3 - t3)
    a = c3.getchannel("A").load()
    xs = [x for y in range(b3 - 12, b3 + 1) for x in range(c3.width) if a[x, y] >= 128]
    pes_x = sum(xs) / len(xs)
    r = c3.convert("RGBa").resize((round(c3.width * escala), round(c3.height * escala)),
                                  Image.LANCZOS).convert("RGBA")
    r.putalpha(r.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    nova = Image.new("RGBA", c3.size, (0, 0, 0, 0))
    nova.paste(r, (round(pes_x - pes_x * escala), round((b3 + 1) - (b3 + 1) * escala)), r)
    nova.save(os.path.join(DEST, alvo))
    print("  %s  corpo %d -> %d (ref %d), escala %.3f, caixa %s" % (
        alvo, b3 - t3, cabeca_pe(nova)[1] - cabeca_pe(nova)[0], b2 - t2, escala,
        nova.getchannel("A").getbbox()))


def juka():
    nomes = sorted(n for n in os.listdir(DEST)
                   if n.startswith("juka_final_") and n.endswith(".png"))
    fazer_backup(nomes)
    for nome in nomes:
        im = origem(nome)
        antes = sum(1 for v in im.getchannel("A").tobytes() if 0 < v < 128)
        im.putalpha(im.getchannel("A").point(lambda v: 255 if v >= LIMIAR_JUKA else 0))
        im.save(os.path.join(DEST, nome))
        print("  %s  %d px esfumados abaixo do corte do campo -> 0" % (nome, antes))


CHAO = 152
ALTURA_DO_ELENCO = 112
LARG_MAX_LUCCA = 192


def lucca():
    nomes = sorted(n for n in os.listdir(DEST)
                   if n.startswith("lucca_invocador_v2_") and n.endswith(".png"))
    fazer_backup(nomes)
    topo, base = cabeca_pe(origem("lucca_invocador_v2_0.png"))
    escala = ALTURA_DO_ELENCO / float(base - topo + 1)
    print("  frente cabeca-pe %d px -> %d, escala %.3f" % (base - topo + 1, ALTURA_DO_ELENCO, escala))
    for nome in nomes:
        im = origem(nome)
        caixa = im.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
        a = im.getchannel("A").load()
        xs = [x for y in range(caixa[3] - 12, caixa[3]) for x in range(im.width) if a[x, y] >= 128]
        pes_x = sum(xs) / len(xs)
        rec = im.crop(caixa)
        r = rec.convert("RGBa").resize((max(1, round(rec.width * escala)),
                                        max(1, round(rec.height * escala))),
                                       Image.LANCZOS).convert("RGBA")
        r.putalpha(r.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
        pes_rel = (pes_x - caixa[0]) * escala
        meia = max(pes_rel, r.width - pes_rel)
        largura = min(LARG_MAX_LUCCA, max(128, int(2 * meia + 0.999) + 4))
        largura += largura % 2
        cel = Image.new("RGBA", (largura, im.height), (0, 0, 0, 0))
        ox, oy = round(largura / 2.0 - pes_rel), CHAO - r.height
        cel.paste(r, (ox, oy), r)
        cel.save(os.path.join(DEST, nome))
        cortado = ox < 0 or oy < 0 or ox + r.width > largura
        nova = cel.getchannel("A").getbbox()
        print("  %s  %dx%d -> %dx%d, corpo %d, base %d%s" % (
            nome, im.width, im.height, largura, im.height, nova[3] - nova[1], nova[3],
            "  (EFEITO APARADO)" if cortado else ""))


ITENS = {"ronin": ronin, "juka": juka, "lucca": lucca}


def main():
    for item in sys.argv[1:]:
        if item not in ITENS:
            print("item desconhecido: %s (ha: %s)" % (item, ", ".join(ITENS)))
            continue
        print(item)
        ITENS[item]()


if __name__ == "__main__":
    main()
