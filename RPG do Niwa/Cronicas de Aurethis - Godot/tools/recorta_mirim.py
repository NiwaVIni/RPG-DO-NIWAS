"""Recorta as seis folhas do Mirim (Alquimista) para `art/importado/mirim_alquimista_*`.

DE ONDE VEM
-----------
`art/herois_movimento_aprovacao/02-mirim/0N-mirim-*.png`, entregues pelo Codex em
13/09/2026. Seis folhas 1254x1254, 4 linhas x 4 colunas, linhas FRENTE, ESQUERDA,
DIREITA e COSTAS. Sao RGB: o quadriculado do fundo e PINTADO, nao ha alfa.

COMO O FUNDO SAI
----------------
O xadrez e cinza neutro claro (254 e ~222, casas de 10 px). Candidato a fundo e
o pixel neutro (max-min <= 14) e claro (>= 196). O fundo e o candidato LIGADO A
BORDA, por inundacao — limiar global comeria os brilhos dos frascos. As ilhas de
xadrez FECHADAS pelo corpo (entre as pernas, entre braco e tronco) nao tocam a
borda; saem as de 80 px ou mais, que e menos de uma casa de xadrez inteira.
Depois disso a franja anti-serrilhada do xadrez (cinza neutro >= 150 encostado no
fundo) e comida por duas passadas.

COMO A CELULA E MONTADA
-----------------------
- Cada figura e o componente grande (>= 2000 px) na sua casa da grade 4x4; os
  pedacos soltos (o frasco em voo, os tracos de movimento) vao para a figura mais
  proxima NA MESMA LINHA. Nao se divide a folha por quatro: 1254 nao e divisivel
  e a folha de queda tem espacamento proprio (aviso do Codex).
- ESCALA POR LINHA DA FOLHA, e nao por celula: a costas vem desenhada ~6% maior
  que a frente, e sem igualar o boneco cresceria ao virar de costas. A linha e
  medida nas poses EM PE (`REFERENCIA`); corrida e queda, que nao tem pose em pe,
  herdam a escala da mesma linha da caminhada e da guarda.
- Corpo em pe com ALVO px, pes na linha 152 de 160, centro pelos PES (media da
  faixa de baixo do corpo), largura 128 que so cresce, simetrica, ate 192.
- Reducao PRE-MULTIPLICADA e alfa binario em 128: o campo desenha com
  ALPHA_CUT_DISCARD 0,5 e alfa esfumado fura o corpo.

O PERFIL
--------
A convencao da casa e o perfil desenhado olhando para a DIREITA; o campo espelha
para a esquerda. A linha 3 da folha (DIREITA) e a que entra como perfil. A linha
ESQUERDA tambem e recortada, para a folha de conferencia, mas nao e usada.

SAIDA
-----
`mirim_alquimista_<n>.png`, n = 100 + folha*16 + linha*4 + coluna (folha 0..5,
linha 0 frente, 1 esquerda, 2 direita, 3 costas). As nove celulas canonicas
(0 frente ... 8 magia) sao copias das escolhidas em `CANONICAS`, porque retrato,
contagem de celulas e o teste de perfil leem por esses indices.

USO
---
    python tools/recorta_mirim.py            # recorta e grava
    python tools/recorta_mirim.py --folha X  # grava tambem a folha de conferencia em X
"""
import json
import os
import shutil
import sys
from collections import deque

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "art", "herois_movimento_aprovacao", "02-mirim")
DEST = os.path.join(RAIZ, "art", "importado")
PREFIXO = "mirim_alquimista"

FOLHAS = ["01-mirim-andar", "02-mirim-correr", "03-mirim-guarda-dano-esquiva",
          "04-mirim-itens", "05-mirim-pistola", "06-mirim-queda-vitoria"]
LINHAS = ["frente", "esquerda", "direita", "costas"]

## ESCALA_HD=2 recorta em HD: celula 256x320, chao na linha 304 (cliente,
## 16/09/2026). O motor divide o `pixel_size` pela altura da textura, entao o
## boneco tem o mesmo tamanho na tela e o dobro de detalhe. Sem a variavel, 1x.
E = int(os.environ.get("ESCALA_HD", "1"))
LARG, ALT, CHAO = 128 * E, 160 * E, 152 * E
LARG_MAX = 192 * E
## Altura do corpo em pe. O Alan mede 112 COM a sombra pintada; o Mirim nao tem
## sombra pintada (a do campo e desenhada pelo jogo), entao o corpo sozinho fica
## em 110 para os dois terem a mesma estatura.
ALVO = 110 * E
PISO_ALFA = 128
ILHA_MIN = 80
FIGURA_MIN = 2000
CACO_MIN = 30
FAIXA_PES = 0.12

## Colunas em pe usadas para medir a escala de cada linha, por folha. `None` =
## herda da folha indicada.
REFERENCIA = {
    0: [0, 1, 2, 3],
    1: ("herda", 0),
    2: [0, 1],
    3: [0, 1, 2, 3],
    4: [0, 1, 2, 3],
    5: ("herda", 2),
}

## Indice canonico -> (folha, linha, coluna).
CANONICAS = {
    0: (2, 0, 0),  # frente: prontidao
    1: (2, 3, 0),  # costas: prontidao
    2: (2, 2, 0),  # perfil: prontidao olhando a direita
    3: (0, 2, 0),  # perfil alternado: contato da caminhada
    4: (2, 2, 1),  # guarda: defesa
    5: (3, 2, 2),  # golpe: frasco lancado
    6: (2, 2, 2),  # dano
    7: (5, 2, 1),  # derrota: caido
    8: (3, 2, 1),  # magia: preparar arremesso
}


def indice(folha, linha, coluna):
    return 100 + folha * 16 + linha * 4 + coluna


def candidato(p):
    return max(p) - min(p) <= 14 and min(p) >= 196


def vizinhos(i, w, h):
    x, y = i % w, i // w
    if x + 1 < w:
        yield i + 1
    if x > 0:
        yield i - 1
    if y + 1 < h:
        yield i + w
    if y > 0:
        yield i - w


def figura_da_folha(im):
    w, h = im.size
    dados = list(im.getdata())
    cand = bytearray(1 if candidato(p) else 0 for p in dados)
    fundo = bytearray(w * h)
    q = deque()
    for x in range(w):
        for i in (x, (h - 1) * w + x):
            if cand[i] and not fundo[i]:
                fundo[i] = 1
                q.append(i)
    for y in range(h):
        for i in (y * w, y * w + w - 1):
            if cand[i] and not fundo[i]:
                fundo[i] = 1
                q.append(i)
    while q:
        i = q.popleft()
        for k in vizinhos(i, w, h):
            if cand[k] and not fundo[k]:
                fundo[k] = 1
                q.append(k)
    ## Ilhas fechadas de xadrez.
    visto = bytearray(w * h)
    for i in range(w * h):
        if cand[i] and not fundo[i] and not visto[i]:
            comp = [i]
            visto[i] = 1
            q = deque([i])
            while q:
                j = q.popleft()
                for k in vizinhos(j, w, h):
                    if cand[k] and not fundo[k] and not visto[k]:
                        visto[k] = 1
                        comp.append(k)
                        q.append(k)
            if len(comp) >= ILHA_MIN:
                for j in comp:
                    fundo[j] = 1
    ## Franja: cinza neutro medio encostado no fundo.
    for _ in range(2):
        comer = []
        for i in range(w * h):
            if fundo[i]:
                continue
            p = dados[i]
            if max(p) - min(p) <= 24 and min(p) >= 150:
                if any(fundo[k] for k in vizinhos(i, w, h)):
                    comer.append(i)
        for i in comer:
            fundo[i] = 1
    return dados, fundo


def componentes(fundo, w, h):
    rotulo = [0] * (w * h)
    comps = {}
    prox = 1
    for i in range(w * h):
        if fundo[i] or rotulo[i]:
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
            x0, x1, y0, y1 = min(x0, jx), max(x1, jx), min(y0, jy), max(y1, jy)
            for k in vizinhos(j, w, h):
                if not fundo[k] and not rotulo[k]:
                    rotulo[k] = prox
                    q.append(k)
        comps[prox] = {"n": n, "caixa": (x0, y0, x1, y1)}
        prox += 1
    return rotulo, comps


def recortar_folha(fi):
    caminho = os.path.join(ORIGEM, FOLHAS[fi] + ".png")
    im = Image.open(caminho).convert("RGB")
    w, h = im.size
    dados, fundo = figura_da_folha(im)
    rotulo, comps = componentes(fundo, w, h)

    casas = {}
    for k, c in comps.items():
        if c["n"] < FIGURA_MIN:
            continue
        x0, y0, x1, y1 = c["caixa"]
        casa = (min(3, int((y0 + y1) / 2.0 * 4 / h)), min(3, int((x0 + x1) / 2.0 * 4 / w)))
        if casa in casas:
            raise SystemExit("%s: duas figuras na casa %s" % (FOLHAS[fi], casa))
        casas[casa] = k
    if len(casas) != 16:
        raise SystemExit("%s: %d figuras, esperava 16" % (FOLHAS[fi], len(casas)))
    donos = {casa: [k] for casa, k in casas.items()}
    for k, c in comps.items():
        if c["n"] >= FIGURA_MIN or c["n"] < CACO_MIN:
            continue
        x0, y0, x1, y1 = c["caixa"]
        linha = min(3, int((y0 + y1) / 2.0 * 4 / h))
        cx = (x0 + x1) / 2.0

        def dist(casa):
            b = comps[casas[casa]]["caixa"]
            return 0 if b[0] <= cx <= b[2] else min(abs(cx - b[0]), abs(cx - b[2]))
        melhor = min((casa for casa in casas if casa[0] == linha), key=dist)
        donos[melhor].append(k)

    figuras = {}
    for casa, ks in donos.items():
        corpo = comps[casas[casa]]["caixa"]
        caixa = (min(comps[k]["caixa"][0] for k in ks), min(comps[k]["caixa"][1] for k in ks),
                 max(comps[k]["caixa"][2] for k in ks), max(comps[k]["caixa"][3] for k in ks))
        x0, y0, x1, y1 = caixa
        rec = Image.new("RGBA", (x1 - x0 + 1, y1 - y0 + 1), (0, 0, 0, 0))
        rp = rec.load()
        conj = set(ks)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if rotulo[y * w + x] in conj:
                    rp[x - x0, y - y0] = dados[y * w + x] + (255,)
        faixa = corpo[3] - int((corpo[3] - corpo[1]) * FAIXA_PES)
        soma = cont = 0
        principal = casas[casa]
        for y in range(faixa, corpo[3] + 1):
            for x in range(corpo[0], corpo[2] + 1):
                if rotulo[y * w + x] == principal:
                    soma += x
                    cont += 1
        figuras[casa] = {"img": rec, "caixa": caixa, "corpo": corpo,
                         "pes_x": soma / cont if cont else (corpo[0] + corpo[2]) / 2.0,
                         "altura": corpo[3] - corpo[1] + 1, "pedacos": len(ks)}
    return figuras


def celula(fig, escala):
    rec = fig["img"]
    x0, y0 = fig["caixa"][0], fig["caixa"][1]
    nl = max(1, round(rec.width * escala))
    na = max(1, round(rec.height * escala))
    red = rec.convert("RGBa").resize((nl, na), Image.LANCZOS).convert("RGBA")
    red.putalpha(red.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    pes_rel = (fig["pes_x"] - x0) * escala
    chao_rel = (fig["corpo"][3] + 1 - y0) * escala
    meia = max(pes_rel, nl - pes_rel)
    largura = min(LARG_MAX, max(LARG, int(2 * meia + 0.999) + 4))
    largura += largura % 2
    cel = Image.new("RGBA", (largura, ALT), (0, 0, 0, 0))
    ox = round(largura / 2.0 - pes_rel)
    oy = round(CHAO - chao_rel)
    cel.paste(red, (ox, oy), red)
    aparado = ox < 0 or oy < 0 or ox + nl > largura or oy + na > ALT
    return cel, aparado


def mediana(v):
    v = sorted(v)
    return v[len(v) // 2] if len(v) % 2 else (v[len(v) // 2 - 1] + v[len(v) // 2]) / 2.0


def main():
    folha_saida = None
    if "--folha" in sys.argv:
        folha_saida = sys.argv[sys.argv.index("--folha") + 1]
    todas = {}
    for fi in range(len(FOLHAS)):
        print("lendo", FOLHAS[fi])
        todas[fi] = recortar_folha(fi)

    escalas = {}
    for fi in range(len(FOLHAS)):
        ref = REFERENCIA[fi]
        if isinstance(ref, tuple):
            continue
        for li in range(4):
            escalas[(fi, li)] = ALVO / mediana([todas[fi][(li, c)]["altura"] for c in ref])
    for fi in range(len(FOLHAS)):
        ref = REFERENCIA[fi]
        if isinstance(ref, tuple):
            for li in range(4):
                escalas[(fi, li)] = escalas[(ref[1], li)]

    registro = {"origem": ORIGEM, "alvo": ALVO, "chao": CHAO, "celulas": {}}
    celulas = {}
    for fi in range(len(FOLHAS)):
        for li in range(4):
            for ci in range(4):
                fig = todas[fi][(li, ci)]
                cel, aparado = celula(fig, escalas[(fi, li)])
                n = indice(fi, li, ci)
                celulas[n] = cel
                bb = cel.getchannel("A").getbbox()
                registro["celulas"][str(n)] = {
                    "folha": FOLHAS[fi], "linha": LINHAS[li], "coluna": ci,
                    "escala": round(escalas[(fi, li)], 4), "pedacos": fig["pedacos"],
                    "tamanho": cel.size, "caixa": bb, "aparado": aparado}
                print("  %s_%d  %-9s c%d  %dx%d  corpo %d  pedacos %d%s" % (
                    PREFIXO, n, LINHAS[li], ci, cel.width, cel.height,
                    (bb[3] - bb[1]) if bb else 0, fig["pedacos"],
                    "  APARADO" if aparado else ""))
                if li != 1:
                    cel.save(os.path.join(DEST, "%s_%d.png" % (PREFIXO, n)))
    for canon, (fi, li, ci) in CANONICAS.items():
        shutil.copyfile(os.path.join(DEST, "%s_%d.png" % (PREFIXO, indice(fi, li, ci))),
                        os.path.join(DEST, "%s_%d.png" % (PREFIXO, canon)))
    with open(os.path.join(DEST, "recorte_mirim_20260913.json"), "w", encoding="utf-8") as f:
        json.dump(registro, f, indent=2, ensure_ascii=False)

    if folha_saida:
        ## Folha de conferencia: uma imagem por folha de origem, 4x4 em tamanho
        ## real sobre cinza, com a linha do chao em vermelho e o indice de cada
        ## celula. A linha ESQUERDA entra aqui para conferir as direcoes.
        from PIL import ImageDraw
        os.makedirs(folha_saida, exist_ok=True)
        passo_x, passo_y = LARG_MAX + 6, ALT + 6
        for fi in range(len(FOLHAS)):
            folha = Image.new("RGBA", (4 * passo_x, 4 * passo_y), (70, 70, 78, 255))
            d = ImageDraw.Draw(folha)
            for li in range(4):
                for ci in range(4):
                    cel = celulas[indice(fi, li, ci)]
                    gx = ci * passo_x + (LARG_MAX - cel.width) // 2
                    gy = li * passo_y
                    d.rectangle([gx, gy, gx + cel.width - 1, gy + ALT - 1], outline=(110, 110, 120, 255))
                    folha.alpha_composite(cel, (gx, gy))
                    d.line([(ci * passo_x, gy + CHAO), (ci * passo_x + LARG_MAX, gy + CHAO)],
                           fill=(255, 80, 80, 255))
                    d.text((ci * passo_x + 2, gy + 2), "%d %s" % (indice(fi, li, ci), LINHAS[li]),
                           fill=(255, 255, 0, 255))
            destino = os.path.join(folha_saida, "conferencia_" + FOLHAS[fi] + ".png")
            folha.save(destino)
            print("folha de conferencia:", destino)


if __name__ == "__main__":
    main()
