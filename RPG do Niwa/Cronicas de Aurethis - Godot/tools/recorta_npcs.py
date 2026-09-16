"""Recorta as folhas de caminhada dos 20 moradores desenhados.

POR QUE ISTO EXISTE
-------------------
As folhas chegaram em `art/npcs_generated/npc-XX-<nome>-caminhada.png`, com a
arte boa e inteira. As 240 celulas que vieram junto (`npc_XX_YY.png`) nao
serviam: a grade de recorte escorregava 8 px por fileira (pes em 151, 143,
135, 127), o Mercador e o Ferreiro saiam com a cabeca da fileira de baixo
dentro da celula, todas tinham borda magenta de 1 px e a escala nao seguia o
elenco (adultos maiores que os herois, criancas do tamanho de um heroi).

O cliente decidiu, em 13/09/2026, que heroi e morador so aparecem com arte
desenhada, e que os 20 desenhos substituem a lista antiga de `Moradores`.

A FOLHA
-------
971x1619, fundo magenta chapado, 3 colunas x 4 fileiras:
    fileira 0 frente . 1 esquerda . 2 direita . 3 costas
    coluna  0 contato . 1 passagem . 2 contato

COMO
----
- Fundo: todo pixel perto do magenta, e nao so o ligado a borda — os vaos entre
  braco e corpo sao magenta fechado. Depois, duas passadas tiram a FRANJA: o
  pixel de contorno que ainda puxa para magenta (vermelho e azul altos, verde
  baixo) e que encosta no fundo.
- Cada pedaco desenhado vai para a casa da grade onde cai o CENTRO dele. Grade
  por centro, e nao por corte, e o que impede a cabeca da fileira de baixo de
  entrar na celula de cima: ela e parte do corpo de baixo.
- ESCALA UNICA por morador, tirada da passagem de frente (sem escala por
  celula, senao o passo incha). Adulto com a altura do elenco (112); crianca
  com 90.
- Pes em CHAO (152 de 160), centro pelos pes. Largura 128; cresce simetrica
  so se nao couber.
- Reducao em RGBa pre-multiplicado, para a cor do fundo nao vazar para a
  borda, e alfa binarizado (o campo usa ALPHA_CUT_DISCARD).

CELULAS GRAVADAS (`art/importado/npc_<nome>_<i>.png`)
----------------------------------------------------
Os indices seguem os de `ArteImportada` onde a pose existe, e os quadros de
passo que a folha dos herois nao tem ganham indices proprios:
    0 frente (passagem)   1 costas (passagem)   2 perfil (passagem, direita)
    3 perfil contato A    9 perfil contato B
    10 frente contato A   11 frente contato B
    12 costas contato A   13 costas contato B
A fileira da ESQUERDA nao e gravada: o campo espelha o perfil da direita,
como faz com os dezesseis herois (`UnitSprite3D.VISTA_DO_FACING`).

USO
---
    python tools/recorta_npcs.py [--contato saida.png]
"""
import glob
import json
import os
import sys
from collections import deque

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLHAS = os.path.join(RAIZ, "art", "npcs_generated")
DEST = os.path.join(RAIZ, "art", "importado")

## ESCALA_HD=2 recorta em HD: celula 256x320, chao na linha 304 (cliente,
## 16/09/2026). O motor divide o `pixel_size` pela altura da textura, entao o
## boneco tem o mesmo tamanho na tela e o dobro de detalhe. Sem a variavel, 1x.
E = int(os.environ.get("ESCALA_HD", "1"))
LARG, ALT, CHAO = 128 * E, 160 * E, 152 * E
LARG_MAX = 160 * E
ALVO_ADULTO = 112 * E
ALVO_CRIANCA = 90 * E
PISO_ALFA = 80
MIN_CACO = 20
FAIXA_PES = 0.10
## Distancia maxima (por canal) ao magenta para ser fundo.
TOL_FUNDO = 90

## Numero da folha -> (id do arquetipo, crianca?)
NPCS = {
    1: ("npc_mercador", False), 2: ("npc_ferreiro", False),
    3: ("npc_moradora", False), 4: ("npc_menina_aldeia", True),
    5: ("npc_herborista", False), 6: ("npc_menino_aldeia", True),
    7: ("npc_guarda", False), 8: ("npc_padeiro", False),
    9: ("npc_ancia", False), 10: ("npc_pescador", False),
    11: ("npc_menina_viajante", True), 12: ("npc_estalajadeira", False),
    13: ("npc_agricultor", False), 14: ("npc_arquivista", False),
    15: ("npc_menino_mensageiro", True), 16: ("npc_anciao", False),
    17: ("npc_costureira", False), 18: ("npc_mineiro", False),
    19: ("npc_oleira", False), 20: ("npc_carpinteiro", False),
}

## (fileira, coluna) da folha -> indice da celula gravada.
CELULAS = {
    (0, 1): 0, (3, 1): 1, (2, 1): 2,
    (2, 0): 3, (2, 2): 9,
    (0, 0): 10, (0, 2): 11,
    (3, 0): 12, (3, 2): 13,
}
FRENTE_PASSAGEM = (0, 1)


def e_fundo(c):
    return abs(c[0] - 255) <= TOL_FUNDO and c[1] <= TOL_FUNDO and abs(c[2] - 255) <= TOL_FUNDO


def e_franja(c):
    return c[0] > 140 and c[2] > 140 and c[1] < min(c[0], c[2]) - 60


def mascara(px, w, h):
    fundo = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            if e_fundo(px[x, y]):
                fundo[y * w + x] = 1
    for _ in range(2):
        tirar = []
        for y in range(h):
            for x in range(w):
                k = y * w + x
                if fundo[k] or not e_franja(px[x, y]):
                    continue
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and fundo[ny * w + nx]:
                        tirar.append(k)
                        break
        for k in tirar:
            fundo[k] = 1
    return fundo


def componentes(fundo, w, h):
    rotulo = [0] * (w * h)
    comps = {}
    prox = 1
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if fundo[i] or rotulo[i]:
                continue
            q = deque([i])
            rotulo[i] = prox
            n = sx = sy = 0
            x0 = x1 = x
            y0 = y1 = y
            while q:
                j = q.popleft()
                jx, jy = j % w, j // w
                n += 1
                sx += jx
                sy += jy
                x0, x1, y0, y1 = min(x0, jx), max(x1, jx), min(y0, jy), max(y1, jy)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = jx + dx, jy + dy
                        if 0 <= nx < w and 0 <= ny < h:
                            k = ny * w + nx
                            if not fundo[k] and not rotulo[k]:
                                rotulo[k] = prox
                                q.append(k)
            comps[prox] = {"n": n, "caixa": (x0, y0, x1, y1), "centro": (sx / n, sy / n)}
            prox += 1
    return rotulo, comps


def recortar(numero, caminho):
    arquetipo, crianca = NPCS[numero]
    im = Image.open(caminho).convert("RGB")
    w, h = im.size
    px = im.load()
    fundo = mascara(px, w, h)
    rotulo, comps = componentes(fundo, w, h)

    casas = {}
    for k, c in comps.items():
        if c["n"] < MIN_CACO:
            continue
        cx, cy = c["centro"]
        casa = (min(3, int(cy / (h / 4.0))), min(2, int(cx / (w / 3.0))))
        casas.setdefault(casa, []).append(k)

    def caixa(ks):
        return (min(comps[k]["caixa"][0] for k in ks), min(comps[k]["caixa"][1] for k in ks),
                max(comps[k]["caixa"][2] for k in ks), max(comps[k]["caixa"][3] for k in ks))

    frente = caixa(casas[FRENTE_PASSAGEM])
    alvo = ALVO_CRIANCA if crianca else ALVO_ADULTO
    escala = alvo / float(frente[3] - frente[1] + 1)

    registro = {"folha": os.path.relpath(caminho, RAIZ), "escala": escala, "alvo": alvo,
                "celulas": {}}
    saidas = {}
    for casa, indice in sorted(CELULAS.items(), key=lambda kv: kv[1]):
        ks = set(casas.get(casa, []))
        if not ks:
            print("  %s: casa %s vazia" % (arquetipo, casa))
            continue
        x0, y0, x1, y1 = caixa(ks)
        rec = Image.new("RGBA", (x1 - x0 + 1, y1 - y0 + 1), (0, 0, 0, 0))
        rp = rec.load()
        soma = cont = 0
        faixa = y1 - int((y1 - y0) * FAIXA_PES)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if rotulo[y * w + x] in ks:
                    rp[x - x0, y - y0] = px[x, y] + (255,)
                    if y >= faixa:
                        soma += x
                        cont += 1
        pes_x = soma / cont if cont else (x0 + x1) / 2.0

        nl = max(1, round(rec.width * escala))
        na = max(1, round(rec.height * escala))
        rec = rec.convert("RGBa").resize((nl, na), Image.LANCZOS).convert("RGBA")
        rec.putalpha(rec.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))

        pes_rel = (pes_x - x0) * escala
        meia = max(pes_rel, nl - pes_rel)
        largura = min(LARG_MAX, max(LARG, int(2 * meia + 0.999) + 4))
        largura += largura % 2
        cel = Image.new("RGBA", (largura, ALT), (0, 0, 0, 0))
        ox = round(largura / 2.0 - pes_rel)
        oy = CHAO - na
        cel.paste(rec, (ox, oy), rec)
        cel.save(os.path.join(DEST, "%s_%d.png" % (arquetipo, indice)))
        saidas[indice] = cel

        bb = cel.getchannel("A").getbbox()
        magenta = sum(1 for c in cel.getdata() if c[3] and e_franja(c))
        registro["celulas"][str(indice)] = {"casa": casa, "caixa_folha": (x0, y0, x1, y1),
                                            "colado": (ox, oy), "largura": largura,
                                            "corpo": (bb[3] - bb[1]) if bb else 0,
                                            "magenta": magenta}
    corpos = [c["corpo"] for c in registro["celulas"].values()]
    print("  %-24s escala %.3f  corpo %d-%d  magenta %d" % (
        arquetipo, escala, min(corpos), max(corpos),
        sum(c["magenta"] for c in registro["celulas"].values())))
    return arquetipo, registro, saidas


def contato(todas, destino):
    ordem = [10, 0, 11, 3, 2, 9, 12, 1, 13]
    esc = 1
    linhas = []
    for arquetipo, saidas in todas:
        faixa = Image.new("RGBA", (LARG * len(ordem), ALT + 12), (60, 70, 60, 255))
        d = ImageDraw.Draw(faixa)
        d.text((2, 0), arquetipo, fill=(255, 255, 0, 255))
        for j, i in enumerate(ordem):
            if i not in saidas:
                continue
            cel = saidas[i]
            fundo = Image.new("RGBA", cel.size, (120, 140, 120, 255))
            fundo.alpha_composite(cel)
            faixa.paste(fundo.crop(((cel.width - LARG) // 2, 0, (cel.width + LARG) // 2, ALT)),
                        (j * LARG, 12))
        d.line([(0, 12 + CHAO), (faixa.width, 12 + CHAO)], fill=(255, 0, 0, 255))
        d.line([(0, 12 + CHAO - ALVO_ADULTO), (faixa.width, 12 + CHAO - ALVO_ADULTO)],
               fill=(255, 0, 0, 120))
        linhas.append(faixa)
    metade = (len(linhas) + 1) // 2
    out = Image.new("RGBA", (LARG * len(ordem) * 2, (ALT + 12) * metade), (0, 0, 0, 255))
    for i, l in enumerate(linhas):
        out.paste(l, ((i % 2) * l.width if False else (0 if i < metade else l.width),
                      (i if i < metade else i - metade) * (ALT + 12)))
    out.save(destino)


def main():
    destino_contato = None
    if "--contato" in sys.argv:
        destino_contato = sys.argv[sys.argv.index("--contato") + 1]
    registro = {}
    todas = []
    for caminho in sorted(glob.glob(os.path.join(FOLHAS, "npc-*-caminhada.png"))):
        numero = int(os.path.basename(caminho).split("-")[1])
        arquetipo, reg, saidas = recortar(numero, caminho)
        registro[arquetipo] = reg
        todas.append((arquetipo, saidas))
    with open(os.path.join(DEST, "recorte_npcs_20260913.json"), "w", encoding="utf-8") as f:
        json.dump(registro, f, indent=2, ensure_ascii=False)
    if destino_contato:
        contato(todas, destino_contato)


if __name__ == "__main__":
    main()
