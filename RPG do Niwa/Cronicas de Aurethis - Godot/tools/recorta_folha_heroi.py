"""Recorta de novo as celulas de um heroi a partir da FOLHA ORIGINAL, com fundo.

POR QUE ISTO EXISTE
-------------------
As celulas do Bill e do MV entraram no jogo cheias de buracos: a roupa branca
dos dois tinha sido apagada junto com o fundo. O defeito nao estava no desenho
e nem no nosso recorte — ja vinha nos PNGs intermediarios
(`personagens_proporcao_juka120_arc_lad3_v3_consistente`, e antes deles
`testes_bill_v3_sage_ref/*_idle_front.png`), onde alguem tirou um fundo CLARO
por limiar e levou junto tudo que era claro. `firma_alfa.py` endureceu o alfa
do Bill depois disso, e isso escondeu o esfumado, mas nao devolveu o que ja
tinha sido apagado.

As folhas originais (`*_sheet_original.png`) tem fundo ESCURO chapado e a
roupa inteira. Recortar dali resolve na origem.

COMO O FUNDO SAI
----------------
Inundacao a partir das bordas, com tolerancia pequena (TOL) em volta da cor da
moldura. Inundacao, e nao limiar global, pelo mesmo motivo de `tira_fundo.py`:
as calcas e as luvas pretas do Bill ficam a 11 niveis do fundo, e um limiar
que as poupasse deixaria o fundo; o que separa uma coisa da outra e estar
ligado a borda. Medido nas duas folhas: TOL de 6 a 12 sai com 0 a 2% de vao
(os vaos do proprio desenho); com 16 as calcas do Bill somem.

A sombra pintada fica 14 niveis ABAIXO do fundo e portanto sobra — de
proposito: a maioria do elenco (Alan, Juka, Ronin, Lucca...) tem sombra
pintada, e o Bill e o MV eram os dois sem ela.

COMO A CELULA E MONTADA
-----------------------
- Cada componente desenhado vai para a pose cujo corpo esta mais perto na
  mesma linha da folha. Grade pura nao serve: um cristal da pose de frente
  cruza a divisa da coluna, e o raio do Bill tambem.
- ESCALA UNICA por heroi, tirada da altura do CORPO de frente (sem os cristais
  soltos). Escala por celula faria o passo inchar, que e o defeito do Ronin.
- Pes em CHAO (152 de 160), como o resto do elenco, e centro pelos PES — nao
  pela caixa, que no golpe poe o meio no rastro da lamina (ver
  `corta_folhas.py`).
- Largura padrao 128; so cresce, simetrica, quando o efeito nao cabe (cupula,
  raio), e nunca passa de LARG_MAX.
- Alfa binarizado em PISO_ALFA: o campo desenha com ALPHA_CUT_DISCARD.

USO
---
    python tools/recorta_folha_heroi.py bill_final mv_final
"""
import json
import os
import sys
from collections import Counter, deque

from PIL import Image, ImageFilter

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEST = os.path.join(RAIZ, "art", "importado")
SAIDAS = r"C:/Users/Jennifer/Documents/Codex/2026-08-22/https-www-youtube-com-watch-v/outputs"

LARG, ALT, CHAO = 128, 160, 152
LARG_MAX = 192
TOL = 9
PISO_ALFA = 80
## Componente menor que isto, na folha, e ruido do fundo e nao faisca.
MIN_CACO = 12
## Faixa de baixo do corpo usada para achar o centro pelos pes.
FAIXA_PES = 0.12

## Linha e coluna de cada pose na folha 5x2 -> indice canonico da celula
## (0 frente . 1 costas . 2 perfil . 3 passo . 4 guarda . 5 golpe . 6 dano
##  . 7 derrota . 8 magia). A vitoria (1,4) nao tem celula no jogo.
MAPA_5X2 = {0: (0, 0), 1: (0, 1), 2: (0, 2), 3: (0, 3), 4: (0, 4),
            5: (1, 0), 6: (1, 1), 7: (1, 3), 8: (1, 2)}

## `alvo` e a altura do corpo de frente, com a sombra. O resto do elenco sai com
## 112; os dois ganham 2 a mais porque a tabela de proporcao do cliente ja os
## punha um pouco acima do Alan (94 contra 92: "mais largo mas nao gigante",
## "nobre").
HEROIS = {
    "bill_final": {"folha": "testes_bill_v3_sage_ref/bill_v3_sage_ref_sheet_original.png",
                   "alvo": 114},
    "mv_final": {"folha": "testes_mv_v2_holy_knight_tactics/mv_v2_holy_knight_tactics_sheet_original.png",
                 "alvo": 114},
}


def fundo_por_inundacao(px, w, h, bg):
    def perto(c):
        return max(abs(c[0] - bg[0]), abs(c[1] - bg[1]), abs(c[2] - bg[2])) <= TOL
    fundo = bytearray(w * h)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if not fundo[y * w + x] and perto(px[x, y]):
                fundo[y * w + x] = 1
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not fundo[y * w + x] and perto(px[x, y]):
                fundo[y * w + x] = 1
                q.append((x, y))
    while q:
        x, y = q.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h:
                k = ny * w + nx
                if not fundo[k] and perto(px[nx, ny]):
                    fundo[k] = 1
                    q.append((nx, ny))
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
            n = 0
            x0 = x1 = x
            y0 = y1 = y
            while q:
                j = q.popleft()
                jx, jy = j % w, j // w
                n += 1
                x0, x1, y0, y1 = min(x0, jx), max(x1, jx), min(y0, jy), max(y1, jy)
                for nx, ny in ((jx + 1, jy), (jx - 1, jy), (jx, jy + 1), (jx, jy - 1)):
                    if 0 <= nx < w and 0 <= ny < h:
                        k = ny * w + nx
                        if not fundo[k] and not rotulo[k]:
                            rotulo[k] = prox
                            q.append(k)
            comps[prox] = {"n": n, "caixa": (x0, y0, x1, y1)}
            prox += 1
    return rotulo, comps


def centro_x(c):
    return (c["caixa"][0] + c["caixa"][2]) / 2.0


def une(caixas):
    return (min(c[0] for c in caixas), min(c[1] for c in caixas),
            max(c[2] for c in caixas), max(c[3] for c in caixas))


def recortar(prefixo, cfg):
    caminho = os.path.join(SAIDAS, cfg["folha"])
    im = Image.open(caminho).convert("RGB")
    w, h = im.size
    px = im.load()
    moldura = Counter(px[x, 0] for x in range(w)) + Counter(px[x, h - 1] for x in range(w))
    bg = moldura.most_common(1)[0][0]
    fundo = fundo_por_inundacao(px, w, h, bg)
    rotulo, comps = componentes(fundo, w, h)
    comps = {k: c for k, c in comps.items() if c["n"] >= MIN_CACO}

    ## O corpo de cada casa da grade e o maior componente cujo centro cai nela.
    ancora = {}
    for k, c in comps.items():
        cx = centro_x(c)
        cy = (c["caixa"][1] + c["caixa"][3]) / 2.0
        casa = (1 if cy >= h / 2 else 0, min(4, int(cx / (w / 5.0))))
        if casa not in ancora or c["n"] > comps[ancora[casa]]["n"]:
            ancora[casa] = k
    donos = {casa: [] for casa in ancora}
    for k, c in comps.items():
        cy = (c["caixa"][1] + c["caixa"][3]) / 2.0
        linha = 1 if cy >= h / 2 else 0
        opcoes = [casa for casa in ancora if casa[0] == linha]
        melhor = min(opcoes, key=lambda casa: abs(centro_x(comps[ancora[casa]]) - centro_x(c)))
        donos[melhor].append(k)

    def corpo(casa):
        a = comps[ancora[casa]]["caixa"]
        return [k for k in donos[casa] if a[0] <= centro_x(comps[k]) <= a[2]]

    frente = une([comps[k]["caixa"] for k in corpo((0, 0))])
    escala = cfg["alvo"] / float(frente[3] - frente[1] + 1)

    registro = {"folha": caminho, "fundo": bg, "tol": TOL, "escala": escala, "celulas": {}}
    for indice, casa in sorted(MAPA_5X2.items()):
        if casa not in donos:
            print("  %s_%d: casa %s vazia na folha" % (prefixo, indice, casa))
            continue
        ks = set(donos[casa])
        cx0, cy0, cx1, cy1 = une([comps[k]["caixa"] for k in ks])
        rec = Image.new("RGBA", (cx1 - cx0 + 1, cy1 - cy0 + 1), (0, 0, 0, 0))
        rp = rec.load()
        for y in range(cy0, cy1 + 1):
            for x in range(cx0, cx1 + 1):
                if rotulo[y * w + x] in ks:
                    rp[x - cx0, y - cy0] = px[x, y] + (255,)

        ## Centro pelos pes: media dos pixels desenhados na faixa de baixo do
        ## CORPO (sombra incluida, que fica debaixo dele).
        cb = une([comps[k]["caixa"] for k in corpo(casa)])
        faixa0 = cb[3] - int((cb[3] - cb[1]) * FAIXA_PES)
        soma = cont = 0
        cks = set(corpo(casa))
        for y in range(faixa0, cb[3] + 1):
            for x in range(cb[0], cb[2] + 1):
                if rotulo[y * w + x] in cks:
                    soma += x
                    cont += 1
        pes_x = soma / cont if cont else (cb[0] + cb[2]) / 2.0

        nl = max(1, round(rec.width * escala))
        na = max(1, round(rec.height * escala))
        rec = rec.resize((nl, na), Image.LANCZOS)
        rec.putalpha(rec.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))

        ## Onde os pes e o chao do corpo caem dentro do recorte ja escalado.
        pes_rel = (pes_x - cx0) * escala
        chao_rel = (cb[3] + 1 - cy0) * escala
        meia = max(pes_rel, nl - pes_rel)
        largura = min(LARG_MAX, max(LARG, int(2 * meia + 0.999) + 4))
        largura += largura % 2
        cel = Image.new("RGBA", (largura, ALT), (0, 0, 0, 0))
        ox = round(largura / 2.0 - pes_rel)
        oy = round(CHAO - chao_rel)
        cel.paste(rec, (ox, oy), rec)
        destino = os.path.join(DEST, "%s_%d.png" % (prefixo, indice))
        cel.save(destino)

        m = cel.getchannel("A")
        fe = m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
        a = sum(1 for v in m.tobytes() if v)
        f = sum(1 for v in fe.tobytes() if v)
        bb = m.getbbox()
        cortado = ox < 0 or oy < 0 or ox + nl > largura or oy + na > ALT
        print("  %s_%d  %dx%d  corpo %dpx  vao %d%%%s" % (
            prefixo, indice, largura, ALT, (bb[3] - bb[1]) if bb else 0,
            100 * (f - a) // max(a, 1), "  (efeito aparado na borda)" if cortado else ""))
        registro["celulas"][str(indice)] = {"casa": casa, "caixa_folha": (cx0, cy0, cx1, cy1),
                                            "tamanho": (largura, ALT), "colado": (ox, oy)}
    return registro


def main():
    nomes = sys.argv[1:] or list(HEROIS)
    saida = {}
    for nome in nomes:
        if nome not in HEROIS:
            print("sem folha original registrada para %s" % nome)
            continue
        print(nome)
        saida[nome] = recortar(nome, HEROIS[nome])
    with open(os.path.join(DEST, "recorte_folha_original_20260912.json"), "w", encoding="utf-8") as f:
        json.dump(saida, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    main()
