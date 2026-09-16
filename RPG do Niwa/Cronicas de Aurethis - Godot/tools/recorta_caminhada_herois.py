"""Recorta as caminhadas dos catorze herois para `art/importado/<arquetipo>_2NN.png`.

DE ONDE VEM
-----------
`art/herois_movimento_aprovacao/03-16/<nome>-andar-v1.png`, entregues pelo Codex
em 13/09/2026. Uma folha por heroi, 4 linhas x 4 colunas: linhas FRENTE,
ESQUERDA, DIREITA e COSTAS; colunas contato A, passagem, contato B, passagem.
Diferente das folhas do Mirim, estas tem ALFA DE VERDADE (RGBA) — nao ha xadrez
para tirar. O alfa e sujo nas duas pontas: o fundo tem ruido de 1 a 29 e o
corpo vem em 225-254 em vez de 255. O piso de 128 separa os dois.

POR QUE NAO CORTAR NA HORA EM 64x80
-----------------------------------
Era o que `ArteMovimento.gd` fazia. Reduzir a 64x80 joga fora metade da
resolucao que as outras celulas do heroi tem (128x160), a figura trocava de
tamanho entre parado e andando, e o passo das costas do Lucca e do MV sumia
no tornozelo (1 px de abertura).

COMO A CELULA E MONTADA
-----------------------
- Figura = componente grande na sua casa da grade 4x4; os pedacos soltos
  (cristais do Bill, runas do Lucca, aparelhos do Bradesko) vao para a figura
  mais proxima NA MESMA LINHA. Dois componentes grandes na mesma casa (escudo
  solto do corpo) viram uma figura so.
- ESTATURA DO HEROI: a altura cabeca-pe da celula de frente que ja esta no
  jogo (`<arquetipo>_0.png`), medida sem arma: da primeira linha com trecho
  opaco >= 14 px ate o pe. A caminhada sai do mesmo tamanho do parado.
- ESCALA POR LINHA DA FOLHA (o gerador desenha as linhas em tamanhos um pouco
  diferentes), medida pela mediana das quatro colunas da linha.
- PE: a folha alinha os pes por linha. O chao de cada celula e a ultima linha
  com tinta PERTO DO TRONCO (a ponta da espada do MV e o cabo da lanca do Ronin
  descem ao lado do corpo e nao contam); a linha inteira usa a mediana.
- CENTRO pelo TRONCO (faixa de 30% a 55% da altura), e nao pelos pes: andando,
  os pes vao e voltam e o tronco fica.
- Largura 128 que so cresce, simetrica, ate 192. Reducao PRE-MULTIPLICADA e
  alfa binario em 128 (o campo usa ALPHA_CUT_DISCARD 0,5).

O PERFIL
--------
A convencao da casa e o perfil olhando para a DIREITA; o campo espelha para a
esquerda. Entra a linha 2 (DIREITA), conferida a olho nas catorze folhas. O
registro guarda tambem uma nota de silhueta contra o perfil parado do jogo, so
como informacao: ela errou cinco herois e nao decide nada.

SAIDA
-----
`<arquetipo>_<n>.png`, n = 200 + linha*4 + coluna (linha 0 frente, 2 perfil,
3 costas). A linha 1 nao e gravada. Nada abaixo de 200 e tocado: 0-9 sao as
celulas de sempre, 100-195 sao do Mirim.

USO
---
    python tools/recorta_caminhada_herois.py --medir DIR   # so mede e grava a conferencia em DIR
    python tools/recorta_caminhada_herois.py [--folha DIR] # recorta e grava em art/importado
"""
import json
import os
import sys
from collections import deque

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "art", "herois_movimento_aprovacao", "03-16")
DEST = os.path.join(RAIZ, "art", "importado")

HEROIS = {
    "bill_final": "bill", "bradesko_final": "bradesko",
    "gabideus_final": "gabideus", "juka_final": "juka",
    "kobbin_final": "kobbin", "leo_final": "leo",
    "lu_final": "lu", "lucca_invocador_v2": "lucca",
    "mv_final": "mv", "niwa_final": "niwa",
    "reger_final": "reger", "ronin_lancer_hd": "ronin",
    ## Folha nova do Ronin (Codex, 15/09/2026): mesma folha de caminhada, mas a
    ## estatura sai do parado NOVO, que é a do elenco (112 px). O parado azul
    ## antigo tinha 135 px, e a caminhada cortada por ele fazia o Ronin crescer
    ## um quinto ao dar o primeiro passo.
    "ronin_hd_v2": "ronin",
    "thauan_final": "thauan", "tico_final": "tico",
    "alan_final": "alan",
}
## Folhas fora de `03-16/`. A do Alan foi a primeira aprovada (13/09/2026) e veio
## com o XADREZ PINTADO, sem alfa: o fundo sai pela inundacao de
## `tools/recorta_mirim.py`, a mesma das folhas do Mirim.
ARQUIVO_ESPECIAL = {
    "alan": os.path.join(RAIZ, "art", "herois_movimento_aprovacao", "01-alan", "alan-movimento-v1.png"),
}
## Colunas de perfil PARADO que ja olham para a esquerda no arquivo (espelho
## de `ArteImportada.PERFIL_INVERTIDO`, so a coluna 2).
PARADO_OLHA_ESQUERDA = {"reger_final", "kobbin_final", "niwa_final"}
## Folhas em que a linha que olha para a DIREITA nao e a 2 (conferido a olho).
PERFIL_NA_LINHA = {"gabideus_final": 1}
LINHAS = ["frente", "esquerda", "direita", "costas"]
BASE = 200

## ESCALA_HD=2 recorta em HD: celula 256x320, chao na linha 304 (cliente,
## 16/09/2026). O motor divide o `pixel_size` pela altura da textura, entao o
## boneco tem o mesmo tamanho na tela e o dobro de detalhe. Sem a variavel, 1x.
E = int(os.environ.get("ESCALA_HD", "1"))
LARG, ALT, CHAO = 128 * E, 160 * E, 152 * E
LARG_MAX = 192 * E
PISO_ALFA = 128
FIGURA_MIN = 3000
CACO_MIN = 20
TRECHO_CORPO = 14 * E
TINTA_PE = 8 * E


def indice(linha, coluna):
    return BASE + linha * 4 + coluna


def vizinhos(i, w, h):
    x = i % w
    if x + 1 < w:
        yield i + 1
    if x > 0:
        yield i - 1
    if i + w < w * h:
        yield i + w
    if i - w >= 0:
        yield i - w


def componentes(cheio, w, h):
    rotulo = [0] * (w * h)
    comps = {}
    prox = 1
    for i in range(w * h):
        if not cheio[i] or rotulo[i]:
            continue
        rotulo[i] = prox
        q = deque([i])
        n = 0
        x0 = x1 = i % w
        y0 = y1 = i // w
        while q:
            j = q.popleft()
            jx, jy = j % w, j // w
            n += 1
            if jx < x0: x0 = jx
            if jx > x1: x1 = jx
            if jy < y0: y0 = jy
            if jy > y1: y1 = jy
            for k in vizinhos(j, w, h):
                if cheio[k] and not rotulo[k]:
                    rotulo[k] = prox
                    q.append(k)
        comps[prox] = {"n": n, "caixa": (x0, y0, x1, y1)}
        prox += 1
    return rotulo, comps


def maior_trecho(linha):
    melhor = atual = 0
    for v in linha:
        atual = atual + 1 if v else 0
        melhor = max(melhor, atual)
    return melhor


def medidas_da_mascara(m, largura, altura, escala):
    """Topo do corpo (trecho >= 14 px na escala final), chao perto do tronco e
    centro do tronco, tudo em coordenadas da mascara."""
    trecho = max(2, int(round(TRECHO_CORPO / escala)))
    linhas = [m[y * largura:(y + 1) * largura] for y in range(altura)]
    com_tinta = [y for y in range(altura) if any(linhas[y])]
    if not com_tinta:
        return None
    topo_bruto, pe_bruto = com_tinta[0], com_tinta[-1]
    topo = next((y for y in range(altura) if maior_trecho(linhas[y]) >= trecho), topo_bruto)
    ## Tronco: faixa de 30% a 55% entre topo e pe bruto.
    alto = pe_bruto - topo
    xs = []
    for y in range(topo + int(alto * 0.30), topo + int(alto * 0.55) + 1):
        xs.extend(x for x in range(largura) if linhas[y][x])
    centro = sum(xs) / len(xs) if xs else largura / 2.0
    esq = min(xs) if xs else 0
    dir_ = max(xs) if xs else largura - 1
    meia = max(4.0, (dir_ - esq) / 2.0) * 0.8
    tinta = max(1, int(round(TINTA_PE / escala)))
    pe = pe_bruto
    for y in range(altura - 1, topo, -1):
        n = sum(1 for x in range(max(0, int(centro - meia)), min(largura, int(centro + meia) + 1))
                if linhas[y][x])
        if n >= tinta:
            pe = y
            break
    return {"topo": topo, "pe": pe, "centro": centro, "altura": pe - topo + 1}


def recortar_folha(arquivo):
    nome = arquivo.split("-")[0]
    bruta = Image.open(ARQUIVO_ESPECIAL.get(nome, os.path.join(ORIGEM, arquivo)))
    if bruta.mode != "RGBA":
        ## Xadrez pintado: o fundo e o cinza claro ligado a borda.
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        import recorta_mirim
        _dados, fundo = recorta_mirim.figura_da_folha(bruta.convert("RGB"))
        im = bruta.convert("RGBA")
        im.putalpha(Image.frombytes("L", im.size, bytes(0 if f else 255 for f in fundo)))
    else:
        im = bruta
    w, h = im.size
    alfa = im.getchannel("A").tobytes()
    cheio = bytearray(1 if a >= PISO_ALFA else 0 for a in alfa)
    rotulo, comps = componentes(cheio, w, h)

    grandes = {}
    for k, c in comps.items():
        if c["n"] < FIGURA_MIN:
            continue
        x0, y0, x1, y1 = c["caixa"]
        casa = (min(3, int((y0 + y1) / 2.0 * 4 / h)), min(3, int((x0 + x1) / 2.0 * 4 / w)))
        grandes.setdefault(casa, []).append(k)
    if len(grandes) != 16:
        raise SystemExit("%s: %d casas com figura, esperava 16" % (arquivo, len(grandes)))
    principal = {casa: max(ks, key=lambda k: comps[k]["n"]) for casa, ks in grandes.items()}
    donos = {casa: list(ks) for casa, ks in grandes.items()}
    for k, c in comps.items():
        if c["n"] >= FIGURA_MIN or c["n"] < CACO_MIN:
            continue
        x0, y0, x1, y1 = c["caixa"]
        linha = min(3, int((y0 + y1) / 2.0 * 4 / h))
        cx = (x0 + x1) / 2.0

        def dist(casa):
            b = comps[principal[casa]]["caixa"]
            return 0 if b[0] <= cx <= b[2] else min(abs(cx - b[0]), abs(cx - b[2]))
        donos[min((casa for casa in principal if casa[0] == linha), key=dist)].append(k)

    px = im.load()
    figuras = {}
    for casa, ks in donos.items():
        x0 = min(comps[k]["caixa"][0] for k in ks)
        y0 = min(comps[k]["caixa"][1] for k in ks)
        x1 = max(comps[k]["caixa"][2] for k in ks)
        y1 = max(comps[k]["caixa"][3] for k in ks)
        rl, ra = x1 - x0 + 1, y1 - y0 + 1
        rec = Image.new("RGBA", (rl, ra), (0, 0, 0, 0))
        rp = rec.load()
        conj = set(ks)
        corpo = bytearray(rl * ra)
        dono = principal[casa]
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                r = rotulo[y * w + x]
                if r in conj:
                    p = px[x, y]
                    rp[x - x0, y - y0] = (p[0], p[1], p[2], 255)
                    if r == dono:
                        corpo[(y - y0) * rl + (x - x0)] = 1
        figuras[casa] = {"img": rec, "corpo": corpo, "caixa": (x0, y0, x1, y1),
                         "pedacos": len(ks), "altura_bruta": ra}
    return figuras


def medir(fig, escala):
    rl, ra = fig["img"].size
    return medidas_da_mascara(fig["corpo"], rl, ra, escala)


def celula(fig, med, escala, chao_rel_src):
    rec = fig["img"]
    nl = max(1, round(rec.width * escala))
    na = max(1, round(rec.height * escala))
    red = rec.convert("RGBa").resize((nl, na), Image.LANCZOS).convert("RGBA")
    red.putalpha(red.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    centro = med["centro"] * escala
    meia = max(centro, nl - centro)
    largura = min(LARG_MAX, max(LARG, int(2 * meia + 0.999) + 4))
    largura += largura % 2
    cel = Image.new("RGBA", (largura, ALT), (0, 0, 0, 0))
    ox = round(largura / 2.0 - centro)
    oy = round(CHAO - (chao_rel_src + 1) * escala)
    cel.paste(red, (ox, oy), red)
    aparado = ox < 0 or oy < 0 or ox + nl > largura or oy + na > ALT
    return cel, aparado


def mascara(img):
    return img.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0)


def estatura_no_jogo(arq):
    im = Image.open(os.path.join(DEST, "%s_0.png" % arq)).convert("RGBA")
    m = bytearray(1 if a >= PISO_ALFA else 0 for a in im.getchannel("A").tobytes())
    ## A celula do jogo e 1x: a escala e E para o trecho minimo (14 px) e a
    ## tinta do pe (8 px) valerem em pixel dela, e nao em pixel HD. Com 1.0 o
    ## trecho virava 28 px, o topo descia ate o ombro e a caminhada HD saia
    ## menor que o parado (o Ronin mediu 134 em vez de 178).
    med = medidas_da_mascara(m, im.width, im.height, float(E))
    return med["altura"]


def parecenca(a, b):
    """IoU das silhuetas, alinhadas pelo centro e pelo chao da celula."""
    l = max(a.width, b.width)
    ma = Image.new("L", (l, ALT), 0)
    mb = Image.new("L", (l, ALT), 0)
    ma.paste(mascara(a), ((l - a.width) // 2, 0))
    mb.paste(mascara(b), ((l - b.width) // 2, 0))
    da, db = ma.tobytes(), mb.tobytes()
    inter = sum(1 for i in range(len(da)) if da[i] and db[i])
    uniao = sum(1 for i in range(len(da)) if da[i] or db[i])
    return inter / uniao if uniao else 0.0


def mediana(v):
    v = sorted(v)
    n = len(v)
    return v[n // 2] if n % 2 else (v[n // 2 - 1] + v[n // 2]) / 2.0


## Cabeca reduzida por heroi, com a figura depois devolvida a estatura do elenco
## (a escala por linha mede a altura DEPOIS da reducao). O Niwa ja tinha pedido do
## cliente para a cabeca -20% nas celulas 0-8 (`tools/reduz_cabeca.py`); a folha
## de caminhada do Codex veio com a cabeca grande de novo, e o cliente reclamou.
CABECA = {"niwa_final": 0.80}


def reduzir_cabeca(fig, fator):
    """Encolhe o que fica acima do PESCOCO, ancorado no centro do pescoco.

    Pescoco = a linha com menos tinta entre 18% e 42% da altura do corpo. Tudo
    abaixo dela fica intacto, entao o pe e a linha do chao nao mudam."""
    rec = fig["img"]
    w, h = rec.size
    a = rec.getchannel("A").tobytes()
    linhas = [sum(1 for x in range(w) if a[y * w + x] >= PISO_ALFA) for y in range(h)]
    com = [y for y in range(h) if linhas[y]]
    topo, pe = com[0], com[-1]
    alto = pe - topo
    faixa = range(topo + int(alto * 0.18), topo + int(alto * 0.42) + 1)
    pescoco = min(faixa, key=lambda y: linhas[y])
    xs = [x for x in range(w) if a[pescoco * w + x] >= PISO_ALFA]
    cx = sum(xs) / len(xs) if xs else w / 2.0
    cabeca = rec.crop((0, 0, w, pescoco + 1))
    nl, na = max(1, round(w * fator)), max(1, round((pescoco + 1) * fator))
    cabeca = cabeca.convert("RGBa").resize((nl, na), Image.LANCZOS).convert("RGBA")
    cabeca.putalpha(cabeca.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    novo = rec.copy()
    novo.paste((0, 0, 0, 0), (0, 0, w, pescoco + 1))
    novo.alpha_composite(cabeca, (round(cx - cx * fator), pescoco + 1 - na))
    fig["img"] = novo
    fig["corpo"] = bytearray(1 if v >= PISO_ALFA else 0 for v in novo.getchannel("A").tobytes())


def processar(arq, nome):
    figuras = recortar_folha(nome + "-andar-v1.png")
    if arq in CABECA:
        for fig in figuras.values():
            reduzir_cabeca(fig, CABECA[arq])
    alvo = estatura_no_jogo(arq) * E
    escalas, chaos, meds = {}, {}, {}
    for li in range(4):
        est = alvo / mediana([figuras[(li, c)]["altura_bruta"] for c in range(4)])
        for _ in range(3):
            ms = [medir(figuras[(li, c)], est) for c in range(4)]
            est = alvo / mediana([m["altura"] for m in ms])
        escalas[li] = est
        meds[li] = ms
        ## Chao da linha em coordenadas da FOLHA, e depois relativo a cada figura.
        chaos[li] = mediana([figuras[(li, c)]["caixa"][1] + ms[c]["pe"] for c in range(4)])
    celulas, info = {}, {}
    for li in range(4):
        for ci in range(4):
            fig = figuras[(li, ci)]
            cel, aparado = celula(fig, meds[li][ci], escalas[li], chaos[li] - fig["caixa"][1])
            ## Pe de CADA quadro na linha do chao. A folha alinha os pes pela
            ## mediana da linha, e quadros soltos ficavam 2 a 4 px (1x) fora:
            ## andando, o boneco subia e afundava. O desenho mais baixo de todo
            ## quadro de caminhada e o pe (conferido nos quinze).
            bb0 = mascara(cel).getbbox()
            if bb0 and bb0[3] != CHAO:
                assentada = Image.new("RGBA", cel.size, (0, 0, 0, 0))
                assentada.paste(cel, (0, CHAO - bb0[3]), cel)
                cel = assentada
            celulas[(li, ci)] = cel
            bb = mascara(cel).getbbox()
            info[indice(li, ci)] = {"linha": LINHAS[li], "coluna": ci,
                                    "escala": round(escalas[li], 4), "pedacos": fig["pedacos"],
                                    "tamanho": list(cel.size), "caixa": list(bb) if bb else None,
                                    "aparado": aparado}
    ## Qual linha de perfil olha para a direita.
    parado = Image.open(os.path.join(DEST, "%s_2.png" % arq)).convert("RGBA")
    if E > 1:
        parado = parado.resize((parado.width * E, parado.height * E), Image.NEAREST)
    if arq in PARADO_OLHA_ESQUERDA:
        parado = parado.transpose(Image.FLIP_LEFT_RIGHT)
    nota = {li: mediana([parecenca(celulas[(li, c)], parado) for c in range(4)]) for li in (1, 2)}
    ## A nota fica no registro, mas NAO decide: conferido a olho nas catorze, a
    ## linha DIREITA olha para a direita em todas, e a silhueta errou cinco
    ## (Bill, Bradesko, Juka, Leo e Tico — capa e escudo pesam mais que o rosto).
    ## Gabideus (16/09/2026): a folha dele tem as linhas ESQUERDA e DIREITA
    ## trocadas. Com a linha 2 ele andava de costas para o passo, e o cliente
    ## viu: 'ficando ao contrario quando anda da esquerda e direita'.
    linha_perfil = PERFIL_NA_LINHA.get(arq, 2)
    return {"celulas": celulas, "info": info, "alvo": alvo, "escalas": escalas,
            "nota_perfil": nota, "linha_perfil": linha_perfil}


def conferencia(arq, r, destino):
    passo_x, passo_y = LARG_MAX + 6, ALT + 6
    folha = Image.new("RGBA", (4 * passo_x + LARG_MAX + 12, 4 * passo_y), (70, 70, 78, 255))
    d = ImageDraw.Draw(folha)
    for li in range(4):
        for ci in range(4):
            cel = r["celulas"][(li, ci)]
            gx = ci * passo_x + (LARG_MAX - cel.width) // 2
            gy = li * passo_y
            d.rectangle([gx, gy, gx + cel.width - 1, gy + ALT - 1], outline=(110, 110, 120, 255))
            folha.alpha_composite(cel, (gx, gy))
            d.line([(ci * passo_x, gy + CHAO), (ci * passo_x + LARG_MAX, gy + CHAO)], fill=(255, 80, 80, 255))
            d.line([(ci * passo_x + LARG_MAX // 2, gy), (ci * passo_x + LARG_MAX // 2, gy + ALT)], fill=(80, 200, 255, 120))
            marca = " <perfil" if li == r["linha_perfil"] else ""
            d.text((ci * passo_x + 2, gy + 2), "%d %s%s" % (indice(li, ci), LINHAS[li], marca), fill=(255, 255, 0, 255))
    ## Referencia: as celulas 0, 2 e 1 que ja estao no jogo, na coluna da direita.
    for k, n in enumerate((0, 2, 1)):
        ref = Image.open(os.path.join(DEST, "%s_%d.png" % (arq, n))).convert("RGBA")
        gx = 4 * passo_x + 6 + (LARG_MAX - ref.width) // 2
        gy = [0, 2, 3][k] * passo_y
        folha.alpha_composite(ref, (gx, gy))
        d.line([(4 * passo_x + 6, gy + CHAO), (4 * passo_x + 6 + LARG_MAX, gy + CHAO)], fill=(255, 80, 80, 255))
        d.text((4 * passo_x + 8, gy + 2), "jogo %d" % n, fill=(0, 255, 255, 255))
    folha.save(os.path.join(destino, "caminhada_%s.png" % arq))


def main():
    medir_so = "--medir" in sys.argv
    saida = None
    if medir_so:
        saida = sys.argv[sys.argv.index("--medir") + 1]
    elif "--folha" in sys.argv:
        saida = sys.argv[sys.argv.index("--folha") + 1]
    so = None
    if "--so" in sys.argv:
        so = sys.argv[sys.argv.index("--so") + 1].split(",")
    if saida:
        os.makedirs(saida, exist_ok=True)
    registro = {"origem": ORIGEM, "chao": CHAO, "base": BASE, "herois": {}}
    for arq, nome in HEROIS.items():
        if so and arq not in so:
            continue
        r = processar(arq, nome)
        print("%-20s estatura %3d  escalas %s  perfil: linha %d (esq %.3f / dir %.3f)%s" % (
            arq, r["alvo"], " ".join("%.3f" % r["escalas"][li] for li in range(4)),
            r["linha_perfil"], r["nota_perfil"][1], r["nota_perfil"][2],
            "  ** LINHA 1 **" if r["linha_perfil"] != 2 else ""))
        aparados = [n for n, i in r["info"].items() if i["aparado"]]
        if aparados:
            print("   APARADO:", aparados)
        if saida:
            conferencia(arq, r, saida)
        registro["herois"][arq] = {"folha": nome + "-andar-v1.png", "estatura": r["alvo"],
                                   "escalas": {LINHAS[li]: round(e, 4) for li, e in r["escalas"].items()},
                                   "nota_perfil": {"esquerda": round(r["nota_perfil"][1], 3),
                                                   "direita": round(r["nota_perfil"][2], 3)},
                                   "linha_perfil": LINHAS[r["linha_perfil"]], "celulas": r["info"]}
        if medir_so:
            continue
        for li, destino_li in ((0, 0), (r["linha_perfil"], 2), (3, 3)):
            for ci in range(4):
                r["celulas"][(li, ci)].save(os.path.join(DEST, "%s_%d.png" % (arq, indice(destino_li, ci))))
    if not medir_so and not so:
        with open(os.path.join(DEST, "recorte_caminhada_herois_20260913.json"), "w", encoding="utf-8") as f:
            json.dump(registro, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    main()
