# -*- coding: utf-8 -*-
"""Desenha a PLANTA numerada de uma cena, para servir de base a uma pintura.

    python tools/planta_de_cena.py capturas/_piloto.json capturas/piloto

O que sai: um PNG por cena, visto de cima, com cada elemento numerado, e um
`.txt` com a lista dos numeros. O numero e o contrato entre a planta e a ficha
de pintura: quem pinta recebe "o 4 e o quarteirao oeste, de dois pavimentos",
e nao uma descricao em prosa que pode ser lida de dois jeitos.

## Por que a planta e de CIMA e nao em perspectiva

A pintura final e em perspectiva, mas a planta nao pode ser: em perspectiva uma
casa esconde a de tras, e o que esta escondido nao pode ser numerado. A planta
diz ONDE estao as coisas e a ficha diz COMO elas se parecem. Misturar as duas
coisas num desenho so foi a primeira tentativa, e ela nao servia nem para uma
coisa nem para a outra.

## O que o quadriculado significa

A grade e a grade do JOGO: cada quadrado e uma celula de um metro e meio, e a
pessoa tem pouco menos que um quadrado de altura. Quem pinta precisa dela por
baixo para a porta cair na celula da porta — e precisa que ela DESAPARECA na
pintura, porque grade visivel no chao e o defeito que o cliente apontou.
"""
import json, io, os, sys, math
from PIL import Image, ImageDraw, ImageFont

LADO = 54
MARGEM = 28
LEGENDA = 430

# A cor diz o PAPEL da celula, e nao a cor final dela: a planta e um mapa, nao
# uma amostra de paleta. A paleta esta em 02-Conhecimento/Guia-de-Estilo-Cenarios.md.
CORES = {
    ".": (176, 170, 157),   # chao de passeio / largo
    ",": (110, 104, 92),    # rua, calcamento
    "x": (150, 142, 126),   # escombro, pisavel
    "~": (74, 96, 104),     # agua
    "=": (54, 72, 80),      # mar
    "#": (92, 80, 66),      # construcao / arvore, um degrau
    "H": (66, 56, 46),      # construcao alta, dois degraus
    "o": (120, 96, 70),     # coisa POSTA na rua, altura zero
    "m": (118, 128, 86),    # musgo alto, um degrau
    "n": (98, 108, 70),     # musgo mais alto
    "1": (158, 152, 140),   # laje elevada
    "2": (140, 134, 122),
    "3": (122, 116, 106),
    " ": (28, 28, 30),      # abismo
}
BLOQUEIA = set("#Ho")
ALTO = {"#": 1, "H": 2, "o": 0, "m": 1, "n": 2, "1": 1, "2": 2, "3": 3}


def fonte(tam):
    for nome in ("arialbd.ttf", "arial.ttf", "segoeui.ttf"):
        try:
            return ImageFont.truetype(nome, tam)
        except OSError:
            continue
    return ImageFont.load_default()


def componentes(mapa, simbolos):
    """Agrupa celulas vizinhas do mesmo tipo num elemento so."""
    h, w = len(mapa), len(mapa[0])
    visto = [[False] * w for _ in range(h)]
    grupos = []
    for y in range(h):
        for x in range(w):
            if visto[y][x] or mapa[y][x] not in simbolos:
                continue
            fila, grupo = [(x, y)], []
            visto[y][x] = True
            while fila:
                cx, cy = fila.pop()
                grupo.append((cx, cy))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = cx + dx, cy + dy
                    if 0 <= nx < w and 0 <= ny < h and not visto[ny][nx] \
                            and mapa[ny][nx] in simbolos:
                        visto[ny][nx] = True
                        fila.append((nx, ny))
            grupos.append(sorted(grupo))
    return grupos


def onde(grupo, w, h):
    """Nome da posicao de um grupo, em palavras: 'nordeste', 'meio'..."""
    mx = sum(c[0] for c in grupo) / float(len(grupo))
    my = sum(c[1] for c in grupo) / float(len(grupo))
    ns = "norte" if my < h / 3.0 else ("sul" if my > 2 * h / 3.0 else "")
    lo = "oeste" if mx < w / 3.0 else ("leste" if mx > 2 * w / 3.0 else "")
    return (ns + ("-" if ns and lo else "") + lo) or "meio"


def planta(ident, d, pasta):
    mapa = [list(r) for r in d["mapa"]]
    h, w = len(mapa), len(mapa[0])
    larg = w * LADO + MARGEM * 2 + LEGENDA
    alt = max(h * LADO + MARGEM * 2 + 70, 520)
    im = Image.new("RGB", (larg, alt), (24, 24, 26))
    dr = ImageDraw.Draw(im)
    f_num = fonte(19)
    f_leg = fonte(16)
    f_tit = fonte(23)

    for y in range(h):
        for x in range(w):
            ch = mapa[y][x]
            x0, y0 = MARGEM + x * LADO, MARGEM + 46 + y * LADO
            dr.rectangle([x0, y0, x0 + LADO - 1, y0 + LADO - 1],
                         fill=CORES.get(ch, (90, 90, 90)), outline=(40, 40, 42))
            if ALTO.get(ch, 0) >= 2:
                for k in range(0, LADO, 9):
                    dr.line([x0 + k, y0, x0, y0 + k], fill=(30, 26, 22))

    itens = []

    def marca(cx, cy, texto, cor=(236, 214, 120)):
        itens.append(texto)
        n = len(itens)
        px = MARGEM + int(cx * LADO) + LADO // 2
        py = MARGEM + 46 + int(cy * LADO) + LADO // 2
        r = 15
        dr.ellipse([px - r, py - r, px + r, py + r], fill=cor, outline=(20, 20, 20))
        cx2 = dr.textlength(str(n), font=f_num)
        dr.text((px - cx2 / 2, py - 11), str(n), fill=(20, 20, 20), font=f_num)

    # 1) os pisos, um numero por tipo presente
    for ch, nome in ((",", "rua / calcamento"), (".", "passeio / largo"),
                     ("x", "escombro pisavel"), ("~", "agua"), ("=", "mar")):
        cels = [(x, y) for y in range(h) for x in range(w) if mapa[y][x] == ch]
        if not cels:
            continue
        mx = sum(c[0] for c in cels) / float(len(cels))
        my = sum(c[1] for c in cels) / float(len(cels))
        # A bolinha vai para uma celula DAQUELE piso, e nao para o centro de
        # massa: o centro de massa de um "L" cai fora do "L", e o numero do
        # calcamento acabava pousado em cima de uma casa.
        perto = min(cels, key=lambda c: (c[0] - mx) ** 2 + (c[1] - my) ** 2)
        marca(perto[0], perto[1], "%s — %d celulas" % (nome, len(cels)),
              (196, 196, 196))

    # 2) cada bloco de construcao (ou de arvore), agrupado
    for g in componentes(mapa, set("#H")):
        altos = sum(1 for c in g if mapa[c[1]][c[0]] == "H")
        mx = sum(c[0] for c in g) / float(len(g))
        my = sum(c[1] for c in g) / float(len(g))
        marca(mx, my, "bloco %s — %d celulas%s" % (
            onde(g, w, h), len(g),
            ", %d de dois pavimentos" % altos if altos else ""))

    # 3) o relevo de musgo alto, que e o que uma pintura plana perderia
    for g in componentes(mapa, set("mn")):
        mx = sum(c[0] for c in g) / float(len(g))
        my = sum(c[1] for c in g) / float(len(g))
        marca(mx, my, "ELEVACAO de %d degrau(s) — %d celulas" % (
            ALTO.get(mapa[g[0][1]][g[0][0]], 1), len(g)), (150, 200, 140))

    # 4) o que o lugar DIZ que tem: porta, morador, objeto, entrada
    for p in d.get("portas", []):
        marca(p["c"][0], p["c"][1], "PORTA para %s" % p.get("nome", "?"),
              (236, 150, 110))
    for n in d.get("npcs", []):
        marca(n["c"][0], n["c"][1], "morador: %s%s" % (
            n.get("nome", "?"), " (LOJA)" if n.get("loja") else ""), (150, 190, 236))
    for chave, tipo in sorted(d.get("objetos", {}).items()):
        x, y = (int(t) for t in chave.split(","))
        marca(x, y, "objeto de rua: %s" % tipo, (200, 170, 120))
    if "entrada" in d:
        marca(d["entrada"][0], d["entrada"][1], "ENTRADA do grupo", (120, 220, 170))
    if d.get("aliados"):
        a = d["aliados"]
        mx = sum(c[0] for c in a) / float(len(a))
        my = sum(c[1] for c in a) / float(len(a))
        marca(mx, my, "saida dos ALIADOS — %d casas" % len(a), (120, 220, 170))
    if d.get("inimigos"):
        a = d["inimigos"]
        mx = sum(c[0] for c in a) / float(len(a))
        my = sum(c[1] for c in a) / float(len(a))
        marca(mx, my, "saida dos INIMIGOS — %d casas" % len(a), (236, 130, 130))

    # Titulo, bussola da luz e de onde a lente olha.
    dr.text((MARGEM, 14), "%s — %s  (%d x %d celulas)" % (
        ident, d.get("nome") or "", w, h), fill=(232, 228, 218), font=f_tit)
    bx = MARGEM + w * LADO + 24
    dr.text((bx, 50), "LUZ: de cima, da frente e da ESQUERDA",
            fill=(236, 214, 120), font=f_leg)
    dr.line([bx + 8, 78, bx + 54, 104], fill=(236, 214, 120), width=3)
    dr.polygon([(bx + 54, 104), (bx + 42, 100), (bx + 48, 90)], fill=(236, 214, 120))
    dr.text((bx + 64, 82), "sol", fill=(236, 214, 120), font=f_leg)
    dr.text((bx, 116), "LENTE: do sul, olhando para o norte",
            fill=(150, 190, 236), font=f_leg)

    y = 150
    for i, t in enumerate(itens, 1):
        dr.text((bx, y), "%2d. %s" % (i, t), fill=(214, 212, 204), font=f_leg)
        y += 23
    if y + 30 > alt:
        im = im.crop((0, 0, larg, y + 30))

    os.makedirs(pasta, exist_ok=True)
    png = os.path.join(pasta, "planta_%s.png" % ident)
    im.save(png)
    txt = os.path.join(pasta, "planta_%s.txt" % ident)
    with io.open(txt, "w", encoding="utf-8") as f:
        f.write("%s — %dx%d\n\n" % (ident, w, h))
        for i, t in enumerate(itens, 1):
            f.write("%2d. %s\n" % (i, t))
    print(png, im.size, "| %d itens" % len(itens))


TILE = 1.0
DEGRAU = 0.26
ALTURA_BONECO = 1.31


def _camera(centro, pitch_graus, dist, alto):
    # `abs`: a lente fica ACIMA da cena, e o sinal do pitch e so a convencao do
    # Godot (negativo = olhando para baixo). Sem o abs a camera ia parar debaixo
    # do chao, e a primeira base saiu com o norte embaixo e as casas de cabeca
    # para baixo — o desenho parecia certo ate alguem procurar a porta.
    p = math.radians(abs(pitch_graus))
    olho = (centro[0], centro[1] + alto + dist * math.sin(p),
            centro[2] + dist * math.cos(p))
    mira = (centro[0], centro[1] + alto, centro[2])
    f = [mira[i] - olho[i] for i in range(3)]
    n = math.sqrt(sum(c * c for c in f))
    f = [c / n for c in f]
    d = [-c for c in f]                       # eixo Z da camera, para tras
    r = [d[2] * 0.0 - d[1] * 0.0, 0.0, 0.0]   # cima x d, com cima = (0,1,0)
    r = [1.0 * d[2] - 0.0 * d[1], 0.0 * d[0] - 0.0 * d[2], 0.0 * d[1] - 1.0 * d[0]]
    n = math.sqrt(sum(c * c for c in r))
    r = [c / n for c in r]
    u = [d[1] * r[2] - d[2] * r[1], d[2] * r[0] - d[0] * r[2],
         d[0] * r[1] - d[1] * r[0]]
    return olho, r, u, d


def _projeta(P, olho, r, u, d, foco, meio):
    v = [P[i] - olho[i] for i in range(3)]
    vx = sum(v[i] * r[i] for i in range(3))
    vy = sum(v[i] * u[i] for i in range(3))
    vz = sum(v[i] * d[i] for i in range(3))
    if vz >= -0.01:
        return None
    return (meio[0] + vx / -vz * foco, meio[1] - vy / -vz * foco)


def base_perspectiva(ident, d, pasta, pitch, dist, alto, fov=36.0, margem=90,
                     escala=1.0):
    mapa = [list(r) for r in d["mapa"]]
    h, w = len(mapa), len(mapa[0])
    centro = ((w - 1) * TILE / 2.0, 0.0, (h - 1) * TILE / 2.0)
    LARG, ALT = 1280, 720
    # `escala` so AMPLIA a projecao: a geometria e a mesma, o quadro e que
    # cresce. E assim que se chega ao tamanho em que a pessoa tem a altura da
    # referencia sem mexer na lente — mexer na lente mudaria o enquadramento,
    # e o enquadramento ja esta certo.
    foco = (ALT / 2.0) / math.tan(math.radians(fov) / 2.0) * escala
    margem = margem * escala
    olho, rr, uu, dd = _camera(centro, pitch, dist, alto)

    pts = []
    for y in range(h + 1):
        for x in range(w + 1):
            for alt_m in (0.0, 2 * DEGRAU):
                P = ((x - 0.5) * TILE, alt_m, (y - 0.5) * TILE)
                q = _projeta(P, olho, rr, uu, dd, foco, (LARG / 2.0, ALT / 2.0))
                if q:
                    pts.append(q)
    minx = min(p[0] for p in pts) - margem
    maxx = max(p[0] for p in pts) + margem
    miny = min(p[1] for p in pts) - margem
    maxy = max(p[1] for p in pts) + margem
    W, H = int(maxx - minx), int(maxy - miny)

    im = Image.new("RGB", (W, H), (30, 30, 32))
    dr = ImageDraw.Draw(im)
    f_leg = fonte(17)

    def tela(x, y, alt_m=0.0):
        q = _projeta(((x - 0.5) * TILE, alt_m, (y - 0.5) * TILE),
                     olho, rr, uu, dd, foco, (LARG / 2.0, ALT / 2.0))
        return None if q is None else (q[0] - minx, q[1] - miny)

    # O chao, celula a celula.
    for y in range(h):
        for x in range(w):
            ch = mapa[y][x]
            quina = [tela(x, y), tela(x + 1, y), tela(x + 1, y + 1), tela(x, y + 1)]
            if any(q is None for q in quina):
                continue
            dr.polygon(quina, fill=CORES.get(ch, (90, 90, 90)), outline=(52, 52, 54))

    # O volume do que bloqueia, para a pintura saber a altura de cada coisa.
    ordem = sorted(((x, y) for y in range(h) for x in range(w)
                    if mapa[y][x] in BLOQUEIA), key=lambda c: c[1])
    for x, y in ordem:
        a = ALTO.get(mapa[y][x], 1) * (1.8 if mapa[y][x] in "#H" else 0.45)
        if a <= 0.01:
            a = 0.45
        base = [tela(x, y), tela(x + 1, y), tela(x + 1, y + 1), tela(x, y + 1)]
        topo = [tela(x, y, a), tela(x + 1, y, a), tela(x + 1, y + 1, a),
                tela(x, y + 1, a)]
        if any(q is None for q in base + topo):
            continue
        for i in range(4):
            j = (i + 1) % 4
            dr.polygon([base[i], base[j], topo[j], topo[i]],
                       fill=(72, 62, 52), outline=(44, 38, 32))
        dr.polygon(topo, fill=(104, 92, 78), outline=(44, 38, 32))

    # A pessoa, desenhada na entrada: e a regua de tudo o mais.
    onde_pes = d.get("entrada") or (d.get("aliados") or [[w // 2, h - 1]])[0]
    pe = tela(onde_pes[0] + 0.5, onde_pes[1] + 0.5)
    cab = tela(onde_pes[0] + 0.5, onde_pes[1] + 0.5, ALTURA_BONECO)
    if pe and cab:
        dr.line([pe, cab], fill=(240, 120, 90), width=5)
        dr.ellipse([pe[0] - 16, pe[1] - 7, pe[0] + 16, pe[1] + 7],
                   outline=(240, 120, 90), width=3)
        dr.text((pe[0] + 22, (pe[1] + cab[1]) / 2 - 10),
                "1 pessoa = %d px" % int(abs(pe[1] - cab[1])),
                fill=(240, 120, 90), font=f_leg)

    dr.text((14, 10), "%s — BASE EM PERSPECTIVA  %dx%d px  |  lente %.0f graus, "
            "dist %.1f  |  pinte POR CIMA desta imagem" % (
                ident, W, H, abs(pitch), dist), fill=(232, 228, 218), font=f_leg)
    os.makedirs(pasta, exist_ok=True)
    png = os.path.join(pasta, "base_%s.png" % ident)
    im.save(png)
    print(png, im.size)
    return (W, H)



def ladrilhos(png, pasta, cols, linhas, sangria=0.12):
    """Corta a base em ladrilhos pintaveis, cada um com o contexto do vizinho.

    Uma pintura de quatro mil pixels nao sai de uma ferramenta de imagem numa
    tacada. Cortar e inevitavel; o que nao e inevitavel e a emenda aparecer.

    Por isso cada ladrilho sai com uma SANGRIA — uma faixa do vizinho em volta,
    escurecida e marcada —, e com o retangulo do que de fato lhe cabe desenhado
    por cima. Quem pinta ve o que ha do outro lado da emenda e continua a telha,
    a sombra e a calcada por cima dela; depois eu recorto pelo retangulo e as
    duas metades se encontram.
    """
    im = Image.open(png).convert("RGB")
    W, H = im.size
    lw, lh = W // cols, H // linhas
    sx, sy = int(lw * sangria), int(lh * sangria)
    f = fonte(26)
    saidas = []
    for ly in range(linhas):
        for lx in range(cols):
            x0, y0 = lx * lw, ly * lh
            x1, y1 = (x0 + lw if lx < cols - 1 else W), (y0 + lh if ly < linhas - 1 else H)
            cx0, cy0 = max(0, x0 - sx), max(0, y0 - sy)
            cx1, cy1 = min(W, x1 + sx), min(H, y1 + sy)
            peca = im.crop((cx0, cy0, cx1, cy1)).convert("RGB")
            dr = ImageDraw.Draw(peca, "RGBA")
            dentro = (x0 - cx0, y0 - cy0, x1 - cx0, y1 - cy0)
            # Escurece a sangria: o que esta fora do retangulo e CONTEXTO.
            dr.rectangle([0, 0, peca.width, dentro[1]], fill=(0, 0, 0, 110))
            dr.rectangle([0, dentro[3], peca.width, peca.height], fill=(0, 0, 0, 110))
            dr.rectangle([0, dentro[1], dentro[0], dentro[3]], fill=(0, 0, 0, 110))
            dr.rectangle([dentro[2], dentro[1], peca.width, dentro[3]], fill=(0, 0, 0, 110))
            dr.rectangle(list(dentro), outline=(255, 90, 60), width=4)
            dr.text((dentro[0] + 10, dentro[1] + 8),
                    "ladrilho %d-%d  — pinte DENTRO do retangulo; o resto e contexto"
                    % (ly + 1, lx + 1), fill=(255, 150, 120), font=f)
            nome = os.path.join(pasta, "ladrilho_%d-%d.png" % (ly + 1, lx + 1))
            peca.save(nome)
            saidas.append((nome, peca.size, (x0, y0, x1, y1)))
    print("ladrilhos: %d de ~%dx%d (recorte util %dx%d)" % (
        len(saidas), saidas[0][1][0], saidas[0][1][1], lw, lh))
    for n, tam, cx in saidas:
        print("   %s  %dx%d  recorta em (%d,%d)-(%d,%d) da tela cheia %dx%d"
              % (n, tam[0], tam[1], cx[0], cx[1 - 1 + 1], cx[2], cx[3], W, H))
    return saidas


def main():
    origem = sys.argv[1] if len(sys.argv) > 1 else "capturas/_piloto.json"
    pasta = sys.argv[2] if len(sys.argv) > 2 else "capturas/piloto"
    dados = json.load(io.open(origem, encoding="utf-8"))
    for ident, d in dados.items():
        planta(ident, d, pasta)
        if "portas" in d:
            base_perspectiva(ident, d, pasta, -58.0, 13.0, 0.9)
        else:
            base_perspectiva(ident, d, pasta, -38.0, 11.0, 0.5)


main()


# --------------------------------------------------------------------------
# A BASE EM PERSPECTIVA
#
# A planta diz onde as coisas estao; esta imagem diz onde elas estao NA TELA.
#
# Ela existe por um problema pratico que nao tem outra saida barata: uma pintura
# feita a mao nunca cai em cima de uma grade 3D por acaso. Ou a pintura nasce
# sobre a projecao certa, ou alguem passa horas encaixando as duas depois — e o
# "depois" e onde a porta fica meio metro ao lado do vao.
#
# Entao a conta da camera e feita aqui, com os mesmos numeros do jogo, e o que
# sai e um gabarito: cada celula desenhada no lugar exato em que ela aparece na
# tela, com a altura dos blocos indicada. Quem pinta pinta POR CIMA disso.
