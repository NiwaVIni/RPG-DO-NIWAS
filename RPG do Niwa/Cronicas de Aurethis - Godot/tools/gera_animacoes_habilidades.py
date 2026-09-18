"""Desenha as animacoes de habilidade dos herois, por codigo, quadro a quadro.

DE ONDE VEM O PEDIDO
--------------------
`CLAUDE_ANIMACOES_HABILIDADES.md` (13/09/2026): 16 herois, 109 habilidades, com
id, familia, alvo, area e alcance. A lista e LIDA DAQUELE ARQUIVO, e nao copiada
aqui: se a sessao das classes renomear ou reclassificar, basta rodar de novo.

O cliente escolheu efeito DESENHADO POR CODIGO (pixel art autoral), e nao gerador
de imagem. O que isso significa e esta dito: cada FAMILIA tem um desenho proprio
(escudo, cura, bencao, foco, frasco, limpeza+escudo, golpes); dentro dela a
variacao vem da cor, do tamanho e da marca da arma do dono, que entra como
SILHUETA simples — a arma de verdade e a pose do heroi na placa.

REGRAS DE LEITURA (decisoes fechadas do pedido)
-----------------------------------------------
- CURA SOBE: coluna de luz e cruzes subindo. So as 4 do Reger.
- ESCUDO FECHA E PARA: anel e placas vem de fora para dentro, travam no corpo e
  ficam paradas ate apagar. Nada sobe.
- BENCAO ABRE: anel e faiscas saem do corpo para fora, na horizontal.
- FOCO ORBITA: losangos girando em volta do corpo, fechando devagar.
- FRASCO CAI E ESPIRRA: o frasco chega em arco, quebra e espalha para baixo e
  para os lados. Nao tem coluna nem cruz — nao pode ter cara de cura.

FORMATO
-------
- Quadro final 192x192, desenhado numa grade de 96x96 e ampliado 2x por vizinho
  mais proximo: blocos de 2 px, a mesma leitura de pixel dos herois no campo.
- Alfa BINARIO: nada e desenhado com alfa parcial. Transparencia aparente e
  pontilhado (Bayer 4x4), como no PS1.
- Ancora: o CHAO DO ALVO fica em x=96, y=168 do quadro (o anel do chao precisa
  de espaco abaixo do pe). Esta no manifesto.
- Folha horizontal, `<id>.png`, em `art/animacoes_habilidades_generated/<heroi>/`,
  com `manifesto.json` e `LEIA-ME.md`.

USO
---
    python tools/gera_animacoes_habilidades.py --prova DIR   # uma folha por familia + previas em DIR
    python tools/gera_animacoes_habilidades.py --ids a,b,c   # so esses ids
"""
import json
import math
import os
import re
import sys

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PEDIDO = os.path.join(RAIZ, "CLAUDE_ANIMACOES_HABILIDADES.md")
KIT = os.path.join(RAIZ, "tools", "kit_das_habilidades.json")
ARQUIVO = os.path.join(RAIZ, "art", "animacoes_habilidades_arquivo_20260917")
DEST = os.path.join(RAIZ, "art", "animacoes_habilidades_generated")
IMPORTADO = os.path.join(RAIZ, "art", "importado")

G = 96          # grade logica
ESCALA = 2      # 96 -> 192
CHAO = (48, 84)  # chao do alvo na grade logica -> (96, 168) no quadro

BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

## (escuro/contorno, medio, claro, branco)
PALETAS = {
    "ouro": [(92, 58, 12), (214, 158, 40), (255, 224, 112), (255, 250, 222)],
    "lua": [(28, 46, 92), (104, 146, 214), (188, 220, 255), (246, 250, 255)],
    "cura": [(18, 78, 48), (78, 198, 118), (168, 250, 190), (240, 255, 242)],
    "graca": [(88, 70, 18), (150, 220, 120), (250, 240, 170), (255, 255, 240)],
    "bencao": [(112, 30, 10), (232, 92, 30), (255, 182, 62), (255, 246, 204)],
    "foco": [(40, 20, 92), (122, 82, 222), (192, 162, 255), (242, 232, 255)],
    "antidoto": [(20, 70, 22), (72, 172, 62), (162, 232, 122), (236, 255, 222)],
    "eter": [(16, 40, 96), (52, 120, 222), (132, 196, 255), (228, 244, 255)],
    "eter_forte": [(10, 22, 70), (40, 80, 200), (100, 160, 255), (220, 236, 255)],
    "remedio": [(70, 58, 14), (150, 150, 50), (212, 212, 110), (248, 248, 212)],
    "agua_benta": [(30, 72, 90), (110, 196, 214), (196, 240, 246), (255, 255, 255)],
    "quinta": [(96, 40, 90), (230, 150, 60), (255, 222, 120), (255, 255, 236)],
    "mal": [(24, 10, 32), (82, 36, 104), (140, 80, 160), (210, 170, 220)],
    "couro": [(62, 30, 18), (150, 84, 48), (214, 150, 96), (250, 222, 186)],
    "terra": [(56, 40, 22), (140, 104, 60), (200, 170, 112), (244, 230, 196)],
    "musica": [(84, 52, 20), (206, 146, 64), (250, 208, 128), (255, 244, 214)],
    ## Bestiario: a barreira de nevoa e a costura do inimigo.
    "bruma": [(40, 52, 66), (120, 140, 160), (190, 206, 220), (238, 244, 250)],
    "sutura": [(30, 48, 24), (96, 128, 60), (160, 186, 104), (220, 232, 190)],
}

## Tinta do escudo por dono: a mesma forma, a cor da escola de quem protege.
ESCUDO_POR_HEROI = {"Bestiário": "bruma", "Bill": "lua", "Léo": "ouro", "MV": "ouro", "Gabideus": "couro",
                    "Juka": "terra", "Lucca": "terra", "Niwa": "lua", "Tico": "terra",
                    "Thauan": "musica"}
FRASCO_POR_ID = {"antidoto": "antidoto", "mirim_eter": "eter", "mirim_remedio": "remedio",
                 "mirim_agua_benta": "agua_benta", "mirim_eter_concentrado": "eter_forte",
                 "mirim_elixir": "quinta"}


# --- O kit de verdade ------------------------------------------------------------

## Ate 17/09/2026 o desenho saia da lista escrita a mao em
## `CLAUDE_ANIMACOES_HABILIDADES.md`. Quando a sessao das classes refez os kits
## pela fonte do Final Fantasy, vinte e uma folhas passaram a contar outra
## historia -- nome trocado, alvo trocado, alcance trocado -- e nenhum teste
## reclamou, porque o teste comparava a folha com a MESMA lista velha.
##
## Agora a fonte e a engine: `tools/kit_das_habilidades.json`, despejado por
## `godot --headless --path . res://tools/DespejaKit.tscn`. A lista escrita
## continua valendo para a PROSA (o que cada golpe conta), e nao para os dados.
## Uma habilidade que sai do jogo some daqui sozinha, sem lista de excecao.

def ler_kit():
    if not os.path.exists(KIT):
        raise SystemExit(
            "falta %s. Rode antes: "
            "godot --headless --path . res://tools/DespejaKit.tscn" % KIT)
    with open(KIT, encoding="utf-8") as f:
        kit = json.load(f)
    herois = []
    for nome, d in kit.items():
        herois.append({"nome": nome, "classe": d["classe"], "arma": d["arma"],
                       "habilidades": d["habilidades"]})
    return herois


def familia(h):
    ## Quem decide e `AnimacoesHabilidade.familia_de_desenho`, no jogo: a mesma
    ## regra que a suite usa para cobrar a folha. Aqui so se le a resposta.
    return h["familia"]


def pasta_do_heroi(nome):
    tira = {"á": "a", "à": "a", "ã": "a", "â": "a", "é": "e", "ê": "e", "í": "i",
            "ó": "o", "ô": "o", "õ": "o", "ú": "u", "ç": "c"}
    return "".join(tira.get(c, c) for c in nome.lower())


# --- Pincel ---------------------------------------------------------------------

def camada():
    return Image.new("RGBA", (G, G), (0, 0, 0, 0))


def ralear(img, densidade):
    """Transparencia por pontilhado: fica o pixel cuja casa Bayer esta abaixo da
    densidade. 1 = tudo, 0 = nada."""
    if densidade >= 1.0:
        return img
    corte = densidade * 16.0
    px = img.load()
    for y in range(G):
        for x in range(G):
            if px[x, y][3] and BAYER[y % 4][x % 4] >= corte:
                px[x, y] = (0, 0, 0, 0)
    return img


def contornar(img, cor):
    px = img.load()
    borda = []
    for y in range(G):
        for x in range(G):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < G and 0 <= ny < G and px[nx, ny][3]:
                    borda.append((x, y))
                    break
    for x, y in borda:
        px[x, y] = cor + (255,)
    return img


def empilhar(*camadas):
    base = camada()
    for c in camadas:
        base.alpha_composite(c)
    return base


def lerp(a, b, t):
    return a + (b - a) * t


def suave(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def anel_chao(d, raio, cor, largura=1, cy=None):
    cy = CHAO[1] if cy is None else cy
    ry = raio * 0.42
    d.ellipse([CHAO[0] - raio, cy - ry, CHAO[0] + raio, cy + ry], outline=cor, width=largura)


def losango(d, cx, cy, rx, ry, cor, borda=None):
    pts = [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]
    d.polygon(pts, fill=cor, outline=borda)


def cruz(d, cx, cy, r, cor):
    d.rectangle([cx - r, cy - 1, cx + r, cy], fill=cor)
    d.rectangle([cx - 1 + 1, cy - r, cx, cy + r], fill=cor)


# --- Marca da arma (silhueta) ---------------------------------------------------

def marca_da_arma(arma, cx, cy, p, tam=1.0):
    """Silhueta da arma do dono, na tinta do efeito. E o 'sai da arma' do pedido."""
    c = camada()
    d = ImageDraw.Draw(c)
    claro, medio = p[2], p[1]
    s = tam
    if arma == "espada_curva":
        d.ellipse([cx - 9 * s, cy - 9 * s, cx + 9 * s, cy + 9 * s], fill=claro)
        d.ellipse([cx - 5 * s, cy - 11 * s, cx + 11 * s, cy + 7 * s], fill=(0, 0, 0, 0))
    elif arma == "cajado_luz":
        d.rectangle([cx, cy - 6 * s, cx + 1, cy + 12 * s], fill=medio)
        losango(d, cx + 0.5, cy - 9 * s, 3 * s, 5 * s, claro)
    elif arma == "megafone":
        d.polygon([(cx - 8 * s, cy - 2 * s), (cx + 5 * s, cy - 7 * s), (cx + 5 * s, cy + 7 * s),
                   (cx - 8 * s, cy + 2 * s)], fill=claro)
        d.rectangle([cx - 11 * s, cy - 2 * s, cx - 8 * s, cy + 2 * s], fill=medio)
    elif arma == "frascos":
        d.ellipse([cx - 5 * s, cy - 2 * s, cx + 5 * s, cy + 8 * s], fill=claro)
        d.rectangle([cx - 2 * s, cy - 7 * s, cx + 2 * s, cy], fill=claro)
        d.rectangle([cx - 2 * s, cy - 9 * s, cx + 2 * s, cy - 7 * s], fill=medio)
    elif arma == "violao":
        d.ellipse([cx - 6 * s, cy, cx + 6 * s, cy + 10 * s], fill=claro)
        d.ellipse([cx - 4 * s, cy - 6 * s, cx + 4 * s, cy + 2 * s], fill=claro)
        d.rectangle([cx - 1, cy - 16 * s, cx + 1, cy - 4 * s], fill=medio)
    elif arma in ("espada_longa", "espada_ferro", "florete", "katana"):
        fina = arma in ("florete", "katana")
        d.polygon([(cx, cy - 14 * s), (cx + (1 if fina else 2) * s, cy + 6 * s),
                   (cx - (1 if fina else 2) * s, cy + 6 * s)], fill=claro)
        d.rectangle([cx - 5 * s, cy + 6 * s, cx + 5 * s, cy + 7 * s], fill=medio)
        d.rectangle([cx - 1, cy + 8 * s, cx + 1, cy + 11 * s], fill=medio)
    elif arma == "lanca":
        d.rectangle([cx, cy - 8 * s, cx + 1, cy + 14 * s], fill=medio)
        losango(d, cx + 0.5, cy - 12 * s, 2 * s, 5 * s, claro)
    elif arma == "livro":
        d.rectangle([cx - 8 * s, cy - 5 * s, cx - 1, cy + 5 * s], fill=claro)
        d.rectangle([cx + 1, cy - 5 * s, cx + 8 * s, cy + 5 * s], fill=claro)
        d.line([(cx, cy - 5 * s), (cx, cy + 5 * s)], fill=medio)
    elif arma == "punhos":
        d.rectangle([cx - 6 * s, cy - 5 * s, cx + 6 * s, cy + 5 * s], fill=claro)
        for k in range(3):
            d.line([(cx - 6 * s + 4 * k * s, cy - 5 * s), (cx - 6 * s + 4 * k * s, cy - 1)], fill=medio)
    elif arma in ("pistola", "rifle"):
        comp = 16 if arma == "rifle" else 9
        d.rectangle([cx - comp * s / 2, cy - 2 * s, cx + comp * s / 2, cy], fill=claro)
        d.rectangle([cx - comp * s / 2, cy, cx - comp * s / 2 + 3 * s, cy + 5 * s], fill=medio)
    elif arma == "chicote":
        pts = [(cx - 10 * s + k * 2 * s, cy + math.sin(k * 0.9) * 4 * s) for k in range(11)]
        d.line(pts, fill=claro, width=2)
    ## --- Corpo de bicho (18/09/2026): o golpe de chefe sai do corpo, nao da arma.
    elif arma == "boca":
        d.polygon([(cx - 10 * s, cy - 2 * s), (cx + 10 * s, cy - 2 * s), (cx, cy - 10 * s)], fill=claro)
        d.polygon([(cx - 10 * s, cy + 2 * s), (cx + 10 * s, cy + 2 * s), (cx, cy + 9 * s)], fill=claro)
        for k in range(4):
            x = cx - 7 * s + k * 5 * s
            d.polygon([(x, cy - 2 * s), (x + 2 * s, cy - 2 * s), (x + 1 * s, cy + 1)], fill=medio)
    elif arma == "punho_pedra":
        d.rectangle([cx - 8 * s, cy - 7 * s, cx + 8 * s, cy + 7 * s], fill=claro)
        d.line([(cx - 3 * s, cy - 7 * s), (cx - 1 * s, cy), (cx - 4 * s, cy + 7 * s)], fill=medio)
        d.line([(cx + 4 * s, cy - 7 * s), (cx + 2 * s, cy + 3 * s)], fill=medio)
    elif arma == "tremor":
        d.rectangle([cx - 12 * s, cy + 1, cx + 12 * s, cy + 5 * s], fill=claro)
        d.line([(cx - 6 * s, cy + 1), (cx - 2 * s, cy + 4 * s), (cx + 3 * s, cy + 1), (cx + 7 * s, cy + 4 * s)], fill=medio)
    elif arma == "gancho":
        d.rectangle([cx - 1, cy - 12 * s, cx + 1, cy + 4 * s], fill=medio)
        d.arc([cx - 8 * s, cy, cx + 2 * s, cy + 10 * s], 0, 200, fill=claro, width=2)
    elif arma == "ferrao":
        d.polygon([(cx - 3 * s, cy - 6 * s), (cx + 3 * s, cy - 6 * s), (cx, cy + 10 * s)], fill=claro)
        d.ellipse([cx - 4 * s, cy - 10 * s, cx + 4 * s, cy - 4 * s], fill=medio)
    else:
        losango(d, cx, cy, 4 * s, 6 * s, claro)
    return contornar(c, p[0])


# --- Familias -------------------------------------------------------------------

def quadros_escudo(p, arma, n=8, impacto=4, marca=True):
    quadros = []
    for f in range(n):
        fundo, placas, barreira, topo = camada(), camada(), camada(), camada()
        dc, dp, db = ImageDraw.Draw(fundo), ImageDraw.Draw(placas), ImageDraw.Draw(barreira)
        if f < impacto:
            t = suave(f / float(impacto))
            anel_chao(dc, int(lerp(42, 16, t)), p[2], 2)
            anel_chao(dc, int(lerp(46, 20, t)), p[1], 1)
            raio = lerp(40, 15, t)
            for k in range(6):
                a = math.radians(k * 60 + 15)
                px_ = CHAO[0] + math.cos(a) * raio
                py_ = 58 + math.sin(a) * raio * 0.34
                losango(dp, px_, py_, 3, 6, p[1], p[2])
            contornar(placas, p[0])
            contornar(fundo, p[0])
        else:
            ## Travou: a barreira e as placas ficam PARADAS e so apagam.
            resto = 1.0 - (f - impacto) / float(n - impacto)
            anel_chao(dc, 16, p[3] if f == impacto else p[2], 2)
            db.ellipse([CHAO[0] - 19, 22, CHAO[0] + 19, CHAO[1] + 2], outline=p[3] if f == impacto else p[2], width=1)
            grade = camada()
            dg = ImageDraw.Draw(grade)
            for y in range(24, CHAO[1], 7):
                dg.line([(CHAO[0] - 18, y), (CHAO[0] + 18, y)], fill=p[1])
            for x in range(-18, 19, 6):
                dg.line([(CHAO[0] + x, 24), (CHAO[0] + x, CHAO[1])], fill=p[1])
            mascara = camada()
            ImageDraw.Draw(mascara).ellipse([CHAO[0] - 18, 23, CHAO[0] + 18, CHAO[1] + 1], fill=(255, 255, 255, 255))
            grade = Image.composite(grade, camada(), mascara.getchannel("A"))
            ralear(grade, 0.55 * resto + 0.1)
            if f > impacto:
                ralear(barreira, 0.45 + 0.55 * resto)
                ralear(fundo, 0.3 + 0.7 * resto)
            if f < n - 1:
                for k in range(6):
                    a = math.radians(k * 60 + 15)
                    losango(dp, CHAO[0] + math.cos(a) * 15, 58 + math.sin(a) * 5, 3, 6, p[2] if f == impacto else p[1], p[3] if f == impacto else p[2])
                contornar(placas, p[0])
                if f > impacto + 1:
                    ralear(placas, resto + 0.2)
            barreira.alpha_composite(grade, (0, 0))
        if marca and f < 3:
            m = marca_da_arma(arma, CHAO[0], 12, p, 1.0)
            ralear(m, [1.0, 0.6, 0.25][f])
            topo.alpha_composite(m)
        quadros.append(empilhar(fundo, barreira, placas, topo))
    return quadros


def quadros_cura(p, arma, n=8, impacto=3, forca=1.0):
    quadros = []
    cruzes = [(40, 0), (57, 2), (47, 4), (35, 5), (60, 6)][:3 + int(forca > 1.0) * 2]
    for f in range(n):
        chao, coluna, topo = camada(), camada(), camada()
        dc, dl, dt = ImageDraw.Draw(chao), ImageDraw.Draw(coluna), ImageDraw.Draw(topo)
        anel_chao(dc, int(lerp(10, 24, suave(f / 3.0)) * forca), p[2], 2)
        if f >= 1:
            anel_chao(dc, int(lerp(6, 16, suave((f - 1) / 3.0)) * forca), p[3], 1)
        contornar(chao, p[0])
        if f > 4:
            ralear(chao, 1.0 - (f - 4) / float(n - 4))
        ## A coluna SOBE: nasce no chao e cresce ate passar da cabeca.
        alto = [18, 40, 62, 78, 78, 78, 78, 78, 78, 78][f] * min(1.0, forca)
        larg = int(8 * forca)
        if alto > 0 and f < n - 1:
            topo_y = CHAO[1] - alto
            dl.rectangle([CHAO[0] - larg, topo_y, CHAO[0] + larg, CHAO[1]], fill=p[1])
            dl.rectangle([CHAO[0] - 2, topo_y - 3, CHAO[0] + 1, CHAO[1]], fill=p[3])
            ralear(coluna, [0.35, 0.45, 0.55, 0.7, 0.45, 0.32, 0.2, 0.1, 0.06, 0.03][f])
        for (cx, atraso) in cruzes:
            idade = f - atraso * 0.5
            if idade < 0 or idade > 6:
                continue
            cy = CHAO[1] - 8 - idade * 11
            cruz(dt, cx, int(cy), 3 if f != impacto else 4, p[3] if f == impacto else p[2])
        for k in range(6):
            fase = (f * 9 + k * 13) % 60
            if f >= 1:
                dt.rectangle([CHAO[0] - 20 + k * 8, CHAO[1] - fase, CHAO[0] - 19 + k * 8, CHAO[1] - fase + 1], fill=p[3])
        if f < 2:
            m = marca_da_arma(arma, CHAO[0] - 22, 22, p, 0.8)
            ralear(m, [1.0, 0.45][f])
            topo.alpha_composite(m)
        contornar(topo, p[0])
        quadros.append(empilhar(chao, coluna, topo))
    return quadros


def quadros_bencao(p, arma, n=8, impacto=3):
    quadros = []
    for f in range(n):
        chao, raios, topo = camada(), camada(), camada()
        dc, dr, dt = ImageDraw.Draw(chao), ImageDraw.Draw(raios), ImageDraw.Draw(topo)
        ## ABRE: o anel sai do corpo para fora.
        r = int(lerp(8, 46, suave(f / float(n - 2))))
        anel_chao(dc, r, p[2], 2)
        anel_chao(dc, max(4, r - 7), p[1], 1)
        contornar(chao, p[0])
        if f > impacto:
            ralear(chao, 1.0 - (f - impacto) / float(n - impacto))
        if impacto - 1 <= f <= impacto + 2:
            dist = lerp(8, 34, (f - impacto + 1) / 3.0)
            for k in range(8):
                a = math.radians(k * 45 + 22)
                x0, y0 = CHAO[0] + math.cos(a) * dist, 52 + math.sin(a) * dist * 0.5
                x1, y1 = CHAO[0] + math.cos(a) * (dist + 8), 52 + math.sin(a) * (dist + 8) * 0.5
                dr.line([(x0, y0), (x1, y1)], fill=p[2], width=2)
            contornar(raios, p[0])
        if f == impacto:
            losango(dt, CHAO[0], 50, 8, 11, p[3], p[2])
            losango(dt, CHAO[0], 50, 3, 4, p[2])
        for k in range(10):
            idade = f - 1 - (k % 3) * 0.5
            if idade < 0:
                continue
            a = math.radians(k * 36 + 10)
            dist = 6 + idade * 7
            x, y = CHAO[0] + math.cos(a) * dist, 54 + math.sin(a) * dist * 0.45 - idade * 1.5
            if 0 < x < G - 2 and 0 < y < G - 2 and idade < 6:
                dt.rectangle([x, y, x + 1, y + 1], fill=p[3] if k % 2 else p[2])
        if f < 3:
            m = marca_da_arma(arma, CHAO[0] + 20, 36, p, 0.9)
            ralear(m, [1.0, 0.7, 0.3][f])
            if arma == "megafone":
                dm = ImageDraw.Draw(m)
                for k in range(f + 1):
                    dm.arc([CHAO[0] + 24 + k * 4 - 6, 36 - 8 - k * 2, CHAO[0] + 24 + k * 4 + 6, 36 + 8 + k * 2], -60, 60, fill=p[3])
            topo.alpha_composite(m)
        quadros.append(empilhar(chao, raios, topo))
    return quadros


def quadros_foco(p, arma, n=8, impacto=3):
    quadros = []
    for f in range(n):
        chao, atras, frente = camada(), camada(), camada()
        dc = ImageDraw.Draw(chao)
        r = int(lerp(10, 36, suave(f / float(n - 2))))
        anel_chao(dc, r, p[2], 1)
        if f >= impacto:
            anel_chao(dc, 22, p[1], 1)
            anel_chao(dc, 17, p[2], 1)
            for k in range(8):
                a = math.radians(k * 45)
                x, y = CHAO[0] + math.cos(a) * 20, CHAO[1] + math.sin(a) * 20 * 0.42
                dc.rectangle([x, y, x + 1, y], fill=p[3])
        contornar(chao, p[0])
        if f > impacto:
            ralear(chao, 1.0 - (f - impacto) / float(n - impacto) * 0.9)
        ## ORBITA: quatro losangos girando e fechando devagar.
        raio = lerp(26, 12, f / float(n - 1))
        for k in range(4):
            a = math.radians(f * 38 + k * 90)
            x = CHAO[0] + math.cos(a) * raio
            y = 50 + math.sin(a) * raio * 0.32 - f * 0.6
            alvo = frente if math.sin(a) > 0 else atras
            dd = ImageDraw.Draw(alvo)
            grande = f == impacto
            losango(dd, x, y, 3 if grande else 2, 6 if grande else 4, p[3] if grande else p[2], p[1])
        contornar(frente, p[0])
        contornar(atras, p[0])
        if f > impacto + 1:
            ralear(frente, 1.0 - (f - impacto - 1) / float(n - impacto))
            ralear(atras, 1.0 - (f - impacto - 1) / float(n - impacto))
        if f < 3:
            m = marca_da_arma(arma, CHAO[0] - 22, 34, p, 0.9)
            ralear(m, [1.0, 0.6, 0.25][f])
            frente.alpha_composite(m)
        quadros.append(empilhar(chao, atras, frente))
    return quadros


def quadros_frasco(p, arma, n=8, impacto=3):
    quadros = []
    voo = [(18, 6), (30, 22), (42, 46)]
    for f in range(n):
        chao, meio, topo = camada(), camada(), camada()
        dc, dm, dt = ImageDraw.Draw(chao), ImageDraw.Draw(meio), ImageDraw.Draw(topo)
        if f < impacto:
            x, y = voo[f]
            topo.alpha_composite(marca_da_arma("frascos", x, y, p, 1.0))
        else:
            idade = f - impacto
            ## Poca que ESPALHA no chao — nada sobe.
            r = int(lerp(10, 32, suave(idade / 4.0)))
            dc.ellipse([CHAO[0] - r, CHAO[1] - r * 0.4, CHAO[0] + r, CHAO[1] + r * 0.4], fill=p[1])
            dc.ellipse([CHAO[0] - r + 4, CHAO[1] - r * 0.4 + 2, CHAO[0] + r - 4, CHAO[1] + r * 0.4 - 2], fill=p[2])
            contornar(chao, p[0])
            ralear(chao, max(0.0, 0.85 - idade * 0.17))
            if idade == 0:
                losango(dt, CHAO[0], 70, 10, 8, p[3], p[2])
            for k in range(8):
                a = math.radians(k * 45 + 20)
                dist = 6 + idade * 7
                x = CHAO[0] + math.cos(a) * dist
                y = 70 + abs(math.sin(a)) * 3 + idade * idade * 1.6 - (4 if idade < 2 else 0)
                if y < CHAO[1] + 6:
                    if idade < 2:
                        dm.polygon([(x, y - 2), (x + 2, y + 1), (x - 1, y + 1)], fill=p[3])
                    else:
                        dm.rectangle([x, y, x + 1, y + 1], fill=p[2])
            for k in range(3):
                cx = CHAO[0] - 16 + k * 16 + (idade * (k - 1) * 2)
                rr = 4 + idade
                dm.ellipse([cx - rr, CHAO[1] - 12 - rr * 0.6, cx + rr, CHAO[1] - 12 + rr * 0.6], fill=p[1])
            contornar(meio, p[0])
            ralear(meio, max(0.0, 1.0 - idade * 0.2))
            contornar(topo, p[0])
        quadros.append(empilhar(chao, meio, topo))
    return quadros


def quadros_limpeza_escudo(p, arma, n=10, impacto=6):
    mal = PALETAS["mal"]
    quadros = []
    for f in range(4):
        c = camada()
        d = ImageDraw.Draw(c)
        for k in range(9):
            a = math.radians(k * 40 + f * 25)
            dist = 6 + f * 9
            x = CHAO[0] + math.cos(a) * dist
            y = 58 + math.sin(a) * dist * 0.5 - f * 2
            if f < 3:
                d.rectangle([x - 1, y - 1, x + 1, y + 1], fill=mal[1])
            else:
                d.rectangle([x, y, x + 1, y + 1], fill=mal[3])
        contornar(c, mal[0])
        m = marca_da_arma(arma, CHAO[0] + 22, 30, p, 0.8)
        ralear(m, [1.0, 0.7, 0.4, 0.15][f])
        for k in range(2):
            dn = ImageDraw.Draw(m)
            x, y = CHAO[0] + 30 + k * 6, 20 - f * 3 + k * 4
            dn.rectangle([x, y, x + 2, y + 2], fill=p[3])
            dn.line([(x + 2, y + 2), (x + 2, y - 6)], fill=p[3])
        c.alpha_composite(m)
        quadros.append(c)
    esc = quadros_escudo(p, arma, n=8, impacto=4, marca=False)
    quadros.extend([esc[k] for k in (1, 3, 4, 5, 6, 7)])
    return quadros[:n]


# --- Golpes ---------------------------------------------------------------------

PALETAS.update({
    "aco": [(60, 52, 40), (200, 190, 160), (250, 240, 200), (255, 255, 255)],
    "fogo": [(110, 24, 8), (230, 90, 20), (255, 190, 60), (255, 250, 210)],
    "fogo_rubro": [(90, 10, 10), (210, 40, 30), (255, 120, 60), (255, 230, 200)],
    "gelo": [(20, 50, 100), (90, 170, 230), (190, 236, 255), (255, 255, 255)],
    "raio": [(90, 70, 10), (240, 200, 40), (255, 245, 140), (255, 255, 255)],
    "vento": [(20, 80, 60), (90, 200, 150), (190, 250, 210), (250, 255, 250)],
    "veneno": [(40, 20, 50), (120, 60, 150), (150, 210, 80), (230, 255, 200)],
    "agua": [(10, 40, 90), (40, 110, 200), (120, 200, 250), (235, 250, 255)],
    "ceu": [(50, 50, 70), (170, 180, 210), (230, 235, 250), (255, 255, 255)],
    "dragao": [(80, 50, 10), (220, 170, 60), (255, 230, 150), (255, 255, 240)],
    "olho": [(70, 10, 20), (200, 40, 50), (255, 140, 120), (255, 240, 230)],
    "tempo": [(40, 20, 80), (130, 90, 210), (210, 180, 255), (250, 245, 255)],
    "arcano": [(50, 20, 70), (160, 70, 200), (230, 150, 255), (255, 235, 255)],
    "numero": [(10, 50, 70), (40, 170, 200), (160, 240, 250), (240, 255, 255)],
    "luz": [(90, 80, 30), (230, 210, 120), (255, 245, 200), (255, 255, 255)],
    "sombra": [(20, 20, 30), (80, 80, 110), (160, 160, 200), (230, 230, 250)],
})

LAMINAS = ("espada_curva", "espada_longa", "espada_ferro", "florete", "katana", "rapieira")
PALETA_DA_CONDICAO = {"veneno": "veneno", "queimadura": "fogo", "lentidao": "gelo",
                      "pes_de_gelo": "gelo", "fragilidade": "olho", "cegueira": "sombra",
                      "silencio": "sombra", "provoca": "fogo_rubro"}
## Tema das magias: (forma, paleta). O que nao esta aqui cai no clarao arcano.
MAGIA = {
    "pagina_errada": ("explosao", "arcano"), "lucca_chamado_shiva": ("gelo", "gelo"),
    "lucca_chamado_perun": ("raio", "raio"), "lucca_pagina_marcada": ("explosao", "fogo"),
    "lucca_nota_de_rodape": ("vento", "vento"), "lucca_chamado_titan": ("terra", "terra"),
    "lucca_chamado_lich": ("veneno", "veneno"), "lucca_chamado_salamandra": ("explosao", "fogo_rubro"),
    "lucca_chamado_leviata": ("onda", "agua"), "lucca_chamado_odin": ("corte", "ceu"),
    "lucca_chamado_bahamut": ("feixe", "dragao"), "lucca_chamado_ciclope": ("feixe", "olho"),
    "lucca_indice_remissivo": ("tempo", "tempo"),
    "reger_passo_de_sombra": ("raio", "luz"), "reger_gume_duplo": ("explosao", "luz"),
}
## Bestiario (18/09/2026): as magias dos chefes e as de papel.
MAGIA.update({
    "mare_de_coroa": ("onda", "agua"), "manto_de_esporos": ("veneno", "veneno"),
    "cantico_fundo": ("som", "sombra"), "sopro_do_inverno": ("vento", "gelo"),
    "estouro_arcano": ("explosao", "arcano"),
})
## O golpe FISICO de bicho: (motivo do corpo, paleta). Por id, e nao por familia,
## porque dois chefes dividem a familia "Chefes" e batem de jeitos diferentes.
MOTIVO_DO_GOLPE = {
    "tragar": ("boca", "agua"), "terremoto": ("tremor", "terra"),
    "punho_de_pedra": ("punho_pedra", "terra"), "gancho_duplo": ("gancho", "aco"),
    "enxame_real": ("ferrao", "ouro"),
}
MAGIA_DO_HEROI = {"Bradesko": ("numeros", "numero"), "Kobbin": ("som", "arcano"),
                  "Thauan": ("notas", "musica")}
ALVO = (48, 56)


def condicao_de(h):
    ## Da ficha, e nao de um texto solto: a condicao e um campo do kit.
    if h.get("condicao") in PALETA_DA_CONDICAO:
        return h["condicao"]
    ## A provocacao nao e uma condicao no alvo, e uma marca em quem usa -- mas
    ## desenha igual, e e o que a Lamina Arremessada do Leo tem de mais seu.
    if h.get("provoca"):
        return "provoca"
    if h.get("rouba"):
        return "rouba"
    return ""


def estrela(d, cx, cy, raio, p, pontas=8):
    pts = []
    for k in range(pontas * 2):
        a = math.radians(k * 180.0 / pontas - 90)
        r = raio if k % 2 == 0 else raio * 0.38
        pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    d.polygon(pts, fill=p[3], outline=p[2])


def marcas_da_condicao(c, cond, idade, p):
    """O resto da condicao depois do impacto: poucas marcas, no alvo."""
    d = ImageDraw.Draw(c)
    if cond == "veneno":
        for k in range(4):
            x, y = 38 + k * 7, 60 + ((idade * 3 + k * 5) % 14)
            d.ellipse([x, y, x + 3, y + 3], fill=PALETAS["veneno"][2], outline=PALETAS["veneno"][0])
    elif cond == "queimadura":
        for k in range(4):
            x = 36 + k * 8
            h = 5 + (idade + k) % 3 * 2
            d.polygon([(x, CHAO[1]), (x + 3, CHAO[1] - h), (x + 6, CHAO[1])], fill=PALETAS["fogo"][2], outline=PALETAS["fogo"][0])
    elif cond in ("lentidao", "pes_de_gelo"):
        for k in range(5):
            losango(d, 36 + k * 6, CHAO[1] - 2, 2, 4, PALETAS["gelo"][3], PALETAS["gelo"][1])
    elif cond == "fragilidade":
        d.line([(42, 40), (47, 48), (44, 54), (50, 62), (47, 70)], fill=PALETAS["olho"][2], width=2)
    elif cond in ("cegueira", "silencio"):
        for k in range(3):
            a = math.radians(idade * 50 + k * 120)
            x, y = 48 + math.cos(a) * 12, 30 + math.sin(a) * 4
            if cond == "cegueira":
                d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=PALETAS["sombra"][1])
            else:
                d.line([(x - 2, y - 2), (x + 2, y + 2)], fill=PALETAS["sombra"][3], width=1)
                d.line([(x - 2, y + 2), (x + 2, y - 2)], fill=PALETAS["sombra"][3], width=1)
    elif cond == "provoca":
        d.rectangle([47, 14, 49, 22], fill=PALETAS["fogo_rubro"][2])
        d.rectangle([47, 25, 49, 27], fill=PALETAS["fogo_rubro"][2])
    elif cond == "rouba":
        y = 50 - idade * 5
        d.ellipse([56, y, 62, y + 6], fill=PALETAS["ouro"][2], outline=PALETAS["ouro"][0])
    contornar(c, (20, 20, 20))


def quadros_golpe_fisico(p, arma, cond, n=8, impacto=3):
    quadros = []
    for f in range(n):
        rastro, topo = camada(), camada()
        dr, dt = ImageDraw.Draw(rastro), ImageDraw.Draw(topo)
        if f <= impacto:
            t = (f + 1) / float(impacto + 1)
            if arma in LAMINAS:
                ## Arco do corte varrendo o corpo.
                pts = [(ALVO[0] + math.cos(math.radians(a)) * 30, ALVO[1] - 4 + math.sin(math.radians(a)) * 24)
                       for a in range(200, int(200 + 150 * t) + 1, 6)]
                if len(pts) > 1:
                    dr.line(pts, fill=p[2], width=4)
                    dr.line(pts, fill=p[3], width=2)
            elif arma == "lanca":
                x = -10 + t * 50
                dr.polygon([(x - 26, ALVO[1] + 1), (x, ALVO[1] - 2), (x + 8, ALVO[1]), (x, ALVO[1] + 2)], fill=p[3], outline=p[2])
            elif arma in ("pistola", "rifle"):
                x, y = lerp(4, ALVO[0], t), lerp(28, ALVO[1], t)
                dr.line([(x - 10, y - 5), (x, y)], fill=p[2], width=2)
                dr.rectangle([x - 1, y - 1, x + 1, y + 1], fill=p[3])
            elif arma == "chicote":
                pts = [(4 + k * 4.4 * t, ALVO[1] + math.sin(k * 0.8 + f) * (8 - k * 0.7)) for k in range(11)]
                dr.line(pts, fill=p[2], width=2)
            elif arma == "punhos":
                for k in range(6):
                    a = math.radians(k * 60)
                    r0 = lerp(40, 10, t)
                    dr.line([(ALVO[0] + math.cos(a) * r0, ALVO[1] + math.sin(a) * r0 * 0.6),
                             (ALVO[0] + math.cos(a) * (r0 + 8), ALVO[1] + math.sin(a) * (r0 + 8) * 0.6)], fill=p[2], width=2)
            elif arma == "megafone":
                for k in range(3):
                    r = 6 + (f - k) * 10
                    if r > 4:
                        dr.arc([ALVO[0] - 40 + r - 8, ALVO[1] - r, ALVO[0] - 40 + r + 8, ALVO[1] + r], -70, 70, fill=p[2], width=2)
            ## --- Corpo de bicho.
            elif arma == "boca":
                ## Duas mandibulas que FECHAM sobre o alvo: a de cima desce, a
                ## de baixo sobe, e se encontram no impacto.
                abre = lerp(26, 2, t)
                for lado in (-1, 1):
                    y = ALVO[1] + lado * abre
                    dr.polygon([(ALVO[0] - 22, y), (ALVO[0] + 22, y), (ALVO[0], y + lado * 12)], fill=p[1], outline=p[2])
                    for k in range(5):
                        x = ALVO[0] - 18 + k * 9
                        dr.polygon([(x, y), (x + 4, y), (x + 2, y - lado * 5)], fill=p[3])
            elif arma == "punho_pedra":
                x = lerp(-6, ALVO[0] - 10, t)
                dr.rectangle([x - 11, ALVO[1] - 10, x + 11, ALVO[1] + 10], fill=p[1], outline=p[2])
                dr.line([(x - 3, ALVO[1] - 10), (x, ALVO[1]), (x - 4, ALVO[1] + 10)], fill=p[0])
                for k in range(3):
                    dr.line([(x - 14 - k * 6, ALVO[1] - 6 + k * 6), (x - 20 - k * 6, ALVO[1] - 6 + k * 6)], fill=p[2])
            elif arma == "tremor":
                ## A rachadura corre pelo CHAO, de fora para o centro, e levanta
                ## lasca. O tremor e da terra, nao de um braco.
                alcance = lerp(4, 40, t)
                for lado in (-1, 1):
                    pts = [(ALVO[0] + lado * a, CHAO[1] - 2 + (3 if (a // 5) % 2 else -1))
                           for a in range(0, int(alcance) + 1, 5)]
                    if len(pts) > 1:
                        dr.line(pts, fill=p[2], width=2)
                for k in range(4):
                    x = ALVO[0] - 24 + k * 16
                    y = CHAO[1] - 4 - t * 14 - (k % 2) * 5
                    dr.rectangle([x, y, x + 2, y + 2], fill=p[3])
            elif arma == "gancho":
                pts = [(ALVO[0] + math.cos(math.radians(a)) * 30, ALVO[1] - 4 + math.sin(math.radians(a)) * 24)
                       for a in range(200, int(200 + 150 * t) + 1, 6)]
                if len(pts) > 1:
                    dr.line(pts, fill=p[2], width=2)
                    hx, hy = pts[-1]
                    dr.arc([hx - 7, hy - 2, hx + 3, hy + 8], 0, 200, fill=p[3], width=2)
            elif arma == "ferrao":
                ## Varios ferroes chegando de lados diferentes: e um enxame.
                for k in range(4):
                    a = math.radians(200 + k * 35)
                    r = lerp(46, 6, t)
                    x, y = ALVO[0] + math.cos(a) * r, ALVO[1] + math.sin(a) * r * 0.7
                    dx, dy = math.cos(a) * 7, math.sin(a) * 5
                    dr.line([(x, y), (x + dx, y + dy)], fill=p[2], width=2)
                    dr.rectangle([x - 1, y - 1, x + 1, y + 1], fill=p[3])
            else:
                dr.line([(20, 30), (lerp(20, 70, t), lerp(30, 76, t))], fill=p[3], width=3)
            contornar(rastro, p[0])
            if f < 2:
                m = marca_da_arma(arma, 16, 18, p, 0.8)
                ralear(m, [1.0, 0.5][f])
                topo.alpha_composite(m)
        if f == impacto:
            estrela(dt, ALVO[0], ALVO[1], 14, p)
            anel_chao(dt, 14, p[2], 1)
            contornar(topo, p[0])
        elif f > impacto:
            idade = f - impacto
            for k in range(8):
                a = math.radians(k * 45 + 15)
                dist = 6 + idade * 7
                x, y = ALVO[0] + math.cos(a) * dist, ALVO[1] + math.sin(a) * dist * 0.6 + idade * idade * 0.8
                dt.rectangle([x, y, x + 1, y + 1], fill=p[3] if k % 2 else p[2])
            anel_chao(dt, 12 + idade * 6, p[1], 1)
            ralear(topo, max(0.15, 1.0 - idade * 0.2))
            if cond:
                marcas_da_condicao(topo, cond, idade, p)
        quadros.append(empilhar(rastro, topo))
    return quadros


def quadros_golpe_magico(p, arma, forma, cond, n=8, impacto=4):
    quadros = []
    for f in range(n):
        chao, meio, topo = camada(), camada(), camada()
        dc, dm, dt = ImageDraw.Draw(chao), ImageDraw.Draw(meio), ImageDraw.Draw(topo)
        ## Carga: o circulo de runa no chao do alvo gira e fecha.
        if f < impacto:
            r = int(lerp(30, 18, f / float(impacto)))
            anel_chao(dc, r, p[2], 1)
            anel_chao(dc, r - 5, p[1], 1)
            for k in range(6):
                a = math.radians(k * 60 + f * 20)
                dc.rectangle([CHAO[0] + math.cos(a) * r - 1, CHAO[1] + math.sin(a) * r * 0.42 - 1,
                              CHAO[0] + math.cos(a) * r, CHAO[1] + math.sin(a) * r * 0.42], fill=p[3])
            contornar(chao, p[0])
            if f < 2:
                m = marca_da_arma(arma, 18, 20, p, 0.8)
                ralear(m, [1.0, 0.5][f])
                topo.alpha_composite(m)
        idade = f - impacto
        if forma == "raio" and impacto - 1 <= f <= impacto + 1:
            x = ALVO[0]
            pts = [(x + (6 if k % 2 else -6) * (k > 0), k * 10) for k in range(9)]
            dm.line(pts, fill=p[3], width=3 if f == impacto else 1)
        elif forma == "gelo" and f <= impacto:
            for k in range(5):
                y = lerp(-10, CHAO[1] - 10, (f + 1) / float(impacto + 1)) - k * 6
                losango(dm, 30 + k * 9, y, 3, 8, p[3], p[1])
        elif forma == "corte" and impacto - 2 <= f <= impacto:
            fim = lerp(20, CHAO[1], (f - impacto + 3) / 3.0)
            dm.polygon([(ALVO[0] - 3, 0), (ALVO[0] + 3, 0), (ALVO[0] + 1, fim), (ALVO[0] - 1, fim)], fill=p[3], outline=p[2])
        elif forma == "feixe" and impacto - 2 <= f <= impacto:
            y = ALVO[1] - 6
            dm.polygon([(0, y - 6), (ALVO[0], y - 2), (ALVO[0], y + 2), (0, y + 6)], fill=p[2], outline=p[1])
            dm.line([(0, y), (ALVO[0], y)], fill=p[3], width=2)
        elif forma in ("som", "notas", "numeros") and f < impacto:
            for k in range(3):
                x = lerp(4, ALVO[0] - 6, (f + 1) / float(impacto)) - k * 10
                y = ALVO[1] - 10 + k * 7
                if forma == "som":
                    dm.arc([x - 6, y - 8, x + 6, y + 8], -60, 60, fill=p[2], width=2)
                elif forma == "notas":
                    dm.ellipse([x - 3, y, x + 1, y + 3], fill=p[2])
                    dm.line([(x + 1, y + 1), (x + 1, y - 7)], fill=p[3])
                else:
                    dm.rectangle([x - 2, y - 3, x + 2, y + 3], outline=p[2])
                    dm.line([(x, y - 3), (x, y + 3)], fill=p[3])
        if f == impacto:
            if forma == "onda":
                dt.polygon([(4, CHAO[1]), (20, 36), (48, 30), (76, 36), (92, CHAO[1])], fill=p[1], outline=p[2])
                for k in range(5):
                    dt.arc([10 + k * 16, 30, 26 + k * 16, 44], 180, 360, fill=p[3], width=2)
            elif forma == "terra":
                for k in range(5):
                    x = 26 + k * 11
                    h = 18 + (k % 2) * 10
                    dt.polygon([(x - 5, CHAO[1]), (x, CHAO[1] - h), (x + 5, CHAO[1])], fill=p[1], outline=p[2])
            elif forma == "vento":
                for k in range(3):
                    dt.arc([ALVO[0] - 22 + k * 4, ALVO[1] - 26 + k * 6, ALVO[0] + 22 - k * 4, ALVO[1] + 10 - k * 2], 20 + k * 40, 300 + k * 20, fill=p[2 + (k % 2)], width=2)
            elif forma == "veneno":
                for k in range(6):
                    x, y = 30 + k * 7, ALVO[1] - 6 + (k % 3) * 6
                    dt.ellipse([x - 5, y - 5, x + 5, y + 5], fill=p[1], outline=p[2])
            elif forma == "tempo":
                dt.ellipse([ALVO[0] - 20, ALVO[1] - 20, ALVO[0] + 20, ALVO[1] + 20], outline=p[3], width=2)
                dt.line([ALVO, (ALVO[0], ALVO[1] - 14)], fill=p[3], width=2)
                dt.line([ALVO, (ALVO[0] + 9, ALVO[1] + 4)], fill=p[2], width=2)
            else:
                estrela(dt, ALVO[0], ALVO[1], 20, p, 10)
                dt.ellipse([ALVO[0] - 8, ALVO[1] - 8, ALVO[0] + 8, ALVO[1] + 8], fill=p[3])
            anel_chao(dt, 22, p[3], 2)
        elif idade > 0:
            for k in range(10):
                a = math.radians(k * 36 + 10)
                dist = 8 + idade * 8
                x, y = ALVO[0] + math.cos(a) * dist, ALVO[1] + math.sin(a) * dist * 0.55 + idade * 1.5
                dt.rectangle([x, y, x + 1, y + 1], fill=p[3] if k % 2 else p[2])
            anel_chao(dt, 22 + idade * 5, p[2], 1)
            ralear(topo, max(0.12, 1.0 - idade * 0.25))
            if cond:
                marcas_da_condicao(topo, cond, idade, p)
        contornar(meio, p[0])
        if f == impacto:
            contornar(topo, p[0])
        quadros.append(empilhar(chao, meio, topo))
    return quadros


# --- Montagem ---------------------------------------------------------------------

def folha(quadros):
    lado = G * ESCALA
    img = Image.new("RGBA", (lado * len(quadros), lado), (0, 0, 0, 0))
    for i, q in enumerate(quadros):
        a = q.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
        q = q.copy()
        q.putalpha(a)
        img.paste(q.resize((lado, lado), Image.NEAREST), (i * lado, 0))
    return img


def desenhar(heroi, h):
    fam = familia(h)
    arma = heroi["arma"]
    ## Bicho nao tem arma: o golpe sai do CORPO dele (a boca que traga, o punho
    ## de pedra, o ferrao). Sem motivo proprio, cai no rastro generico.
    motivo = MOTIVO_DO_GOLPE.get(h["id"])
    if motivo:
        arma = motivo[0]
    if fam == "escudo":
        p = PALETAS[ESCUDO_POR_HEROI.get(heroi["nome"], "ouro")]
        return fam, quadros_escudo(p, arma), 4
    if fam == "cura":
        forte = h["id"] == "reger_carteada"
        ## A cura do BICHO nao pode ter a cara da do Reger: o jogador tem de ler
        ## de relance que foi o inimigo que fechou a ferida. Mesma forma (sobe),
        ## outra tinta -- verde doente em vez do verde-dourado da graca.
        p = PALETAS["sutura" if heroi["nome"] == "Bestiário" else ("graca" if forte else "cura")]
        n = 10 if forte else 8
        return fam, quadros_cura(p, arma, n=n, forca=1.35 if forte else 1.0), 3
    if fam == "bencao":
        return fam, quadros_bencao(PALETAS["bencao"], arma), 3
    if fam == "foco":
        return fam, quadros_foco(PALETAS["foco"], arma), 3
    if fam == "frasco":
        return fam, quadros_frasco(PALETAS[FRASCO_POR_ID.get(h["id"], "antidoto")], arma), 3
    if fam == "limpeza_escudo":
        return fam, quadros_limpeza_escudo(PALETAS[ESCUDO_POR_HEROI.get(heroi["nome"], "ouro")], arma), 6
    cond = condicao_de(h)
    if fam == "golpe_fisico":
        p = PALETAS[motivo[1] if motivo else PALETA_DA_CONDICAO.get(cond, "aco")]
        ## Golpe repetido toca uma vez por golpe: ciclo curto, para quatro
        ## ferroadas nao arrastarem o turno.
        if h.get("golpes", 1) > 1:
            return fam, quadros_golpe_fisico(p, arma, cond, n=6, impacto=2), 2
        return fam, quadros_golpe_fisico(p, arma, cond), 3
    if fam == "golpe_magico":
        forma, pal = MAGIA.get(h["id"], MAGIA_DO_HEROI.get(heroi["nome"], ("explosao", PALETA_DA_CONDICAO.get(cond, "arcano"))))
        return fam, quadros_golpe_magico(PALETAS[pal], arma, forma, cond), 4
    return fam, None, 0


ARQUETIPO_PREVIA = {"Bill": "bill_final", "Reger": "reger_final", "Kobbin": "kobbin_final",
                    "Mirim": "mirim_alquimista", "Thauan": "thauan_final", "Léo": "leo_final",
                    "MV": "mv_final", "Gabideus": "gabideus_final", "Juka": "juka_final",
                    "Lucca": "lucca_invocador_v2", "Niwa": "niwa_final", "Tico": "tico_final"}


def previa(heroi, quadros, destino_png, destino_gif, rotulo):
    """O efeito por cima do heroi, no chao certo: o pe do heroi (y=152 da celula)
    cai no chao do efeito (y=168 do quadro)."""
    lado = G * ESCALA
    arq = ARQUETIPO_PREVIA.get(heroi["nome"])
    corpo = None
    if arq and os.path.exists(os.path.join(IMPORTADO, "%s_0.png" % arq)):
        corpo = Image.open(os.path.join(IMPORTADO, "%s_0.png" % arq)).convert("RGBA")
    fotos = []
    for q in quadros:
        base = Image.new("RGBA", (lado, lado), (92, 110, 72, 255))
        d = ImageDraw.Draw(base)
        d.ellipse([96 - 56, 168 - 22, 96 + 56, 168 + 22], fill=(78, 94, 60, 255))
        if corpo is not None:
            base.alpha_composite(corpo, (96 - corpo.width // 2, 168 - 152))
        base.alpha_composite(q.resize((lado, lado), Image.NEAREST))
        fotos.append(base)
    tira = Image.new("RGBA", (lado * len(fotos), lado + 14), (40, 40, 46, 255))
    for i, ft in enumerate(fotos):
        tira.paste(ft, (i * lado, 14))
    ImageDraw.Draw(tira).text((4, 1), rotulo, fill=(255, 255, 0, 255))
    tira.save(destino_png)
    fotos[0].convert("RGB").save(destino_gif, save_all=True,
                                 append_images=[ft.convert("RGB") for ft in fotos[1:]],
                                 duration=110, loop=0)


PROVA = ["bill_fio_torto", "reger_punhalada", "kobbin_escudo_de_aurethis",
         "kobbin_broquel_erguido", "antidoto", "thauan_flecha_farpada"]


# --- A lista escrita, refeita pelo kit -------------------------------------------

## `--lista` reescreve a secao "As N habilidades, por heroi" de
## `CLAUDE_ANIMACOES_HABILIDADES.md` a partir do kit. A PROSA de cada habilidade
## (a linha de baixo, escrita a mao) e preservada pelo id; so a linha de dados
## se refaz. Assim a lista deixa de envelhecer calada -- foi ela que, velha,
## fez vinte e uma folhas contarem outra historia.

FAMILIA_ESCRITA = {
    "cura": "CURA", "escudo": "ESCUDO", "limpeza_escudo": "LIMPEZA + ESCUDO",
    "bencao": "APOIO (bênção)", "foco": "APOIO (foco)", "apoio": "APOIO",
    "frasco": "FRASCO de apoio",
    "golpe_fisico": "GOLPE FÍSICO", "golpe_magico": "GOLPE MÁGICO",
}


def refazer_lista(herois):
    with open(PEDIDO, encoding="utf-8") as f:
        linhas = f.read().split("\n")
    corte = next(i for i, l in enumerate(linhas) if l.startswith("## As ") and "habilidades, por her" in l)
    ## A prosa de cada id, para nao se perder no refazimento.
    prosa = {}
    for i, l in enumerate(linhas):
        m = re.match(r"^- \*\*.+?\*\* \(`(\w+)`", l)
        if m and i + 1 < len(linhas) and linhas[i + 1].startswith("  "):
            prosa[m.group(1)] = linhas[i + 1]

    total = sum(len(h["habilidades"]) for h in herois)
    saida = ["## As %d habilidades, por herói" % total, "",
             "Refeita por `tools/gera_animacoes_habilidades.py --lista` a partir de",
             "`tools/kit_das_habilidades.json`, que sai da engine. A linha de dados de cada",
             "habilidade NÃO se escreve à mão: mudou o kit, esta lista muda junto. A linha",
             "de baixo, a prosa, é escrita por gente e fica.", "",
             "Legenda da família: CURA · ESCUDO · LIMPEZA + ESCUDO · APOIO (bênção/foco) ·",
             "FRASCO de apoio · GOLPE FÍSICO · GOLPE MÁGICO.", ""]
    for heroi in sorted(herois, key=lambda h: h["nome"]):
        saida.append("### %s — %s · arma: %s" % (heroi["nome"], heroi["classe"], heroi["arma"]))
        for h in heroi["habilidades"]:
            extra = ""
            if h.get("condicao"):
                extra = " · deixa %s" % h["condicao"]
            elif h.get("limpa"):
                extra = " · limpa o mal"
            if h.get("provoca"):
                extra += " · provoca"
            if h.get("rouba"):
                extra += " · rouba vida"
            saida.append("- **%s** (`%s`, %s) — %s · alvo %s, %s, alcance %d–%d%s  " % (
                h["nome"], h["id"], h["anel"], FAMILIA_ESCRITA.get(h["familia"], h["familia"]),
                h["alvo"], h["area"], h["alcance_min"], h["alcance_max"], extra))
            if h["id"] in prosa:
                saida.append(prosa[h["id"]])
        saida.append("")
    with open(PEDIDO, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(linhas[:corte] + saida).rstrip() + "\n")
    print("lista refeita: %d habilidades em %s" % (total, os.path.basename(PEDIDO)))


def guardar_no_arquivo(heroi, pasta, hid, entrada):
    import shutil
    destino = os.path.join(ARQUIVO, heroi)
    os.makedirs(destino, exist_ok=True)
    png = os.path.join(pasta, entrada.get("arquivo", hid + ".png"))
    if os.path.exists(png):
        shutil.move(png, os.path.join(destino, os.path.basename(png)))
    for extra in (png + ".import",):
        if os.path.exists(extra):
            os.remove(extra)
    antes = os.path.join(destino, "manifesto_antes.json")
    guardado = {}
    if os.path.exists(antes):
        with open(antes, encoding="utf-8") as f:
            guardado = json.load(f)
    guardado[hid] = entrada
    with open(antes, "w", encoding="utf-8") as f:
        json.dump(guardado, f, indent=2, ensure_ascii=False)


def main():
    herois = ler_kit()
    total = sum(len(h["habilidades"]) for h in herois)
    print("kit: %d herois, %d habilidades" % (len(herois), total))
    previas = None
    ids = None
    if "--prova" in sys.argv:
        previas = sys.argv[sys.argv.index("--prova") + 1]
        ids = set(PROVA)
    if "--ids" in sys.argv:
        ids = set(sys.argv[sys.argv.index("--ids") + 1].split(","))
    if "--lista" in sys.argv:
        refazer_lista(herois)
        return
    if previas:
        os.makedirs(previas, exist_ok=True)
    for heroi in herois:
        pasta = os.path.join(DEST, pasta_do_heroi(heroi["nome"]))
        caminho_man = os.path.join(pasta, "manifesto.json")
        manifesto = None
        for h in heroi["habilidades"]:
            if ids is not None and h["id"] not in ids:
                continue
            fam, quadros, impacto = desenhar(heroi, h)
            if quadros is None:
                print("  (sem desenho ainda) %s/%s: %s" % (heroi["nome"], h["id"], fam))
                continue
            os.makedirs(pasta, exist_ok=True)
            if manifesto is None:
                manifesto = {"heroi": heroi["nome"], "arma": heroi["arma"], "habilidades": {}}
                if os.path.exists(caminho_man):
                    with open(caminho_man, encoding="utf-8") as f:
                        manifesto = json.load(f)
            arquivo = h["id"] + ".png"
            folha(quadros).save(os.path.join(pasta, arquivo))
            manifesto["habilidades"][h["id"]] = {
                "id": h["id"], "nome": h["nome"], "arquivo": arquivo, "familia": fam,
                "quadros": len(quadros), "largura": G * ESCALA, "altura": G * ESCALA,
                "quadro_de_impacto": impacto, "ancora": [G * ESCALA // 2, CHAO[1] * ESCALA],
                "alvo": h["alvo"], "area": h["area"], "por_casa": h["area"] != "alvo único",
                "alcance": [h["alcance_min"], h["alcance_max"]],
            }
            print("  %-9s %-28s %-15s %2d quadros, impacto %d" % (heroi["nome"], h["id"], fam, len(quadros), impacto))
            if previas:
                previa(heroi, quadros, os.path.join(previas, "prova_%s.png" % h["id"]),
                       os.path.join(previas, "prova_%s.gif" % h["id"]),
                       "%s - %s (%s) impacto %d" % (heroi["nome"], h["nome"], fam, impacto))
        if manifesto is not None:
            ## Habilidade que saiu do jogo leva a folha junto: o PNG vai para o
            ## arquivo (nunca se apaga arte) e a linha some do manifesto. Sem
            ## isto a folha orfa continuaria tocando por um id que ninguem usa.
            if ids is None:
                vivos = set(x["id"] for x in heroi["habilidades"])
                for hid in [x for x in manifesto["habilidades"] if x not in vivos]:
                    guardar_no_arquivo(pasta_do_heroi(heroi["nome"]), pasta, hid,
                                       manifesto["habilidades"].pop(hid))
                    print("  %-9s %-28s saiu do jogo -> arquivo" % (heroi["nome"], hid))
        if manifesto is not None:
            with open(caminho_man, "w", encoding="utf-8") as f:
                json.dump(manifesto, f, indent=2, ensure_ascii=False)
            with open(os.path.join(pasta, "LEIA-ME.md"), "w", encoding="utf-8") as f:
                f.write("# %s — animacoes de habilidade\n\n" % heroi["nome"])
                f.write("Desenhadas por codigo (`tools/gera_animacoes_habilidades.py`), a partir do kit "
                        "de verdade em `tools/kit_das_habilidades.json`. Folha horizontal, quadros de 192x192, "
                        "alfa binario. Ancora: chao do alvo em (96,168). `por_casa`: tocar a folha "
                        "em cada casa da area.\n\n| id | nome | familia | quadros | impacto |\n|---|---|---|---|---|\n")
                for hid, e in manifesto["habilidades"].items():
                    f.write("| `%s` | %s | %s | %d | %d |\n" % (hid, e["nome"], e["familia"], e["quadros"], e["quadro_de_impacto"]))


if __name__ == "__main__":
    main()
