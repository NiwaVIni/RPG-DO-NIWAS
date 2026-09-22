# -*- coding: utf-8 -*-
"""Os heróis do MAPA-MÚNDI: a versão chibi (cabeça grande, corpo curto) de cada um.

Pedido do cliente (22/09/2026): "sprites dos heróis para quando eles forem andar
no mapa mundi". É a convenção do gênero — no mapa o personagem é um bonequinho
de cabeça grande, e é a cabeça (cabelo, chapéu, óculos) que diz quem é quem a
distância; o corpo inteiro na proporção do combate some na pintura.

O boneco NÃO é desenhado de novo: sai dos quadros de caminhada HD que cada herói
já tem (`art/importado/<arq>_200..215`). A cabeça fica do tamanho dela e o corpo
encolhe para `CORPO` da altura, com o pescoço como pivô. Assim o chibi usa a
roupa, as cores e o passo que o cliente já aprovou, e o Niwa do mapa é o mesmo
Niwa da batalha. Os mesmos quatro quadros por direção dão a caminhada, com o
quadro de pernas juntas da passada lateral de 18/09.

Saída: `art/mundo_herois/<arq>_<n>.png`, célula 192×160 com o pé na linha 152 e
alfa binário (a altura da régua 1x do projeto), e

    0..3   frente   (contato A, passagem, contato B, passagem)
    4..7   perfil, olhando para a DIREITA (o jogo espelha para a esquerda)
    8..11  costas

O quadro 1 de cada direção (passagem) serve de parado, como nos heróis HD.

    python tools/chibi_mundo.py              # todos + folha de contato
    python tools/chibi_mundo.py --so niwa_final
"""

import argparse
import os
import sys

import numpy as np
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "art", "importado")
PASTA = os.path.join(RAIZ, "art", "mundo_herois")
CAPTURAS = os.path.join(RAIZ, "capturas", "mundo_herois")

HEROIS = [
    ("Niwa", "niwa_final"), ("Kobbin", "kobbin_final"), ("Bill", "bill_final"),
    ("Lucca", "lucca_invocador_v2"), ("Ronin", "ronin_hd_v2"),
    ("Bradesko", "bradesko_final"), ("Reger", "reger_final"), ("MV", "mv_final"),
    ("Juka", "juka_final"), ("Léo", "leo_final"), ("Lu", "lu_final"),
    ("Gabideus", "gabideus_final"), ("Alan", "alan_final"),
    ("Thauan", "thauan_final"), ("Tico", "tico_final"), ("Mirim", "mirim_alquimista"),
]

## Célula de origem → célula do mapa.
VISTAS = [(0, 200), (4, 208), (8, 212)]
## O Mirim não está na caminhada dos quinze: a folha dele é a completa, com a
## caminhada nas células 100..115 (`ArteImportada.celula_completa`, folha 0).
VISTAS_DE = {"mirim_alquimista": [(0, 100), (4, 108), (8, 112)]}


def _vistas(arq):
    return VISTAS_DE.get(arq, VISTAS)


def _parado(arq):
    """A célula de origem do parado de frente (a passagem, coluna 1)."""
    return _vistas(arq)[0][1] + 1

## Quanto do corpo sobra. 0,58 põe a cabeça em cerca de 40% da figura, que é a
## faixa do chibi de mapa (entre 1/3 e 1/2). Com menos o boneco vira uma cabeça
## com pés; com mais ele volta a ser o herói do combate em miniatura.
CORPO = 0.58

## Largura mínima (px HD) de uma linha para ela contar como cabeça, e não como
## ponta de lança ou de cajado.
LARG_CABECA = 22

## A cabeça ocupa esta fração da figura chibi. O corpo de cada herói encolhe o
## quanto for preciso para chegar nela: com um fator de corpo só para todos, o
## MV e a Lu, que têm a cabeça menor no desenho original, saíam com cara de
## herói em miniatura ao lado do Niwa com cara de chibi.
CABECA_ALVO = 0.42

## A régua 1x do projeto é 128×160 com o pé na linha 152 — mas 128 de largura
## cortava a espada do Léo e do MV e o escudo do Gabideus no perfil (o mesmo
## defeito dos bichos em 18/09). A célula tem 192: quem mostra o boneco tira a
## escala da ALTURA, então a largura a mais não muda o tamanho de ninguém.
LARG, ALT, CHAO = 192, 160, 152
## Altura da figura mais alta na célula. A escala é UMA só para os dezesseis, para o
## Tico continuar menor que o Gabideus no mapa como é na batalha.
TETO = 140


def _abrir(caminho):
    return np.array(Image.open(caminho).convert("RGBA"))


def _maior_trecho(linha):
    """Largura do maior trecho opaco da linha e o centro dele."""
    melhor, ini, corre, centro = 0, 0, 0, 0.0
    for x, v in enumerate(linha):
        if v:
            if corre == 0:
                ini = x
            corre += 1
            if corre > melhor:
                melhor, centro = corre, ini + corre / 2.0
        else:
            corre = 0
    return melhor, centro


def pescoco(a):
    """A linha do pescoço e o centro dele.

    Primeiro a linha MAIS LARGA da cabeça (no alto da figura); o pescoço é a
    mais estreita logo abaixo dela, antes do ombro. Procurar só "a mais estreita
    numa faixa fixa" errava em quem tem cabelo ou chapéu que afina no topo: o MV,
    a Lu e o Ronin saíam cortados no meio da cabeça e ficavam com cabeça pequena.

    Mede o MAIOR trecho da linha, e não a silhueta inteira, para a lança e o
    cajado que sobem ao lado da cabeça não contarem como largura dela.
    """
    op = a[..., 3] > 127
    ys = np.where(op.any(1))[0]
    pe = int(ys.max())
    ## O topo é o da CABEÇA, e não o do desenho: no Ronin o desenho começa na
    ## ponta da lança, e a busca do pescoço caía no peito. A primeira linha com
    ## um trecho de pelo menos `LARG_CABECA` px é cabelo, chapéu ou crânio — a
    ## haste e a ponta da arma são mais finas que isso.
    topo = next(y for y in ys if _maior_trecho(op[y])[0] >= LARG_CABECA)
    h = pe - topo + 1
    larg = {y: _maior_trecho(op[y]) for y in range(topo, topo + int(0.45 * h))}
    y_cab = max(range(topo + int(0.06 * h), topo + int(0.26 * h)), key=lambda y: larg[y][0])
    candidatos = range(y_cab + 3, topo + int(0.42 * h))
    y_pes = min(candidatos, key=lambda y: (larg[y][0] if larg[y][0] > 0 else 10 ** 9))
    return y_pes, larg[y_pes][1], topo, pe


def cabeca_mascara(a, y_pes, cx, limite=None):
    """Os pixels da CABEÇA: o pedaço acima do pescoço ligado ao próprio pescoço.

    Corte reto na linha do pescoço partia ao meio o que sobe AO LADO da cabeça
    — a lança do Ronin, o cajado do Reger, os cristais do Bill, as cartas do
    Bradesko —, com a metade de cima grande e a de baixo encolhida. Aqui só fica
    grande o que está grudado no pescoço; o resto encolhe junto com o corpo.
    """
    from collections import deque
    op = a[..., 3] > 127
    h, w = op.shape
    limite = y_pes if limite is None else limite
    m = np.zeros((h, w), bool)
    semente = None
    for dx in range(0, w):
        for x in (int(cx) + dx, int(cx) - dx):
            if 0 <= x < w and op[y_pes - 1, x]:
                semente = (y_pes - 1, x)
                break
        if semente:
            break
    if semente is None:
        m[:y_pes] = op[:y_pes]
        return m
    fila = deque([semente])
    m[semente] = True
    while fila:
        y, x = fila.popleft()
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < limite and 0 <= nx < w and op[ny, nx] and not m[ny, nx]:
                m[ny, nx] = True
                fila.append((ny, nx))
    return m


def _reduzir(img, fator):
    """Redução com alfa pré-multiplicado (sem halo escuro na borda)."""
    a = np.asarray(img).astype(np.float32) / 255.0
    a[..., :3] *= a[..., 3:4]
    w = max(1, int(round(img.width * fator)))
    h = max(1, int(round(img.height * fator)))
    r = np.asarray(Image.fromarray((a * 255).astype(np.uint8), "RGBA").resize(
        (w, h), Image.LANCZOS)).astype(np.float32) / 255.0
    al = r[..., 3:4]
    r[..., :3] = np.where(al > 0.004, r[..., :3] / np.maximum(al, 1e-3), 0)
    return Image.fromarray((np.clip(r, 0, 1) * 255).astype(np.uint8), "RGBA")


def fator_de_corpo(arq):
    """Quanto o corpo deste herói encolhe para a cabeça chegar em `CABECA_ALVO`.

    Medido UMA vez, no quadro parado de frente, e usado nos doze quadros: um
    fator por quadro faria o boneco mudar de altura a cada passo.
    """
    a = _abrir(os.path.join(ORIGEM, "%s_%d.png" % (arq, _parado(arq))))
    y_pes, _, topo, pe = pescoco(a)
    cabeca, corpo = y_pes - topo, pe - y_pes + 1
    f = cabeca * (1.0 - CABECA_ALVO) / (CABECA_ALVO * corpo)
    return max(0.42, min(0.72, f))


## Faixa de transição (px HD) em volta do pescoço, onde a escala passa de 1 (a
## cabeça) para o fator do corpo. Com corte seco, cabelo, barba e turbante que
## descem abaixo do pescoço ficavam com uma linha reta atravessada — a Lu, o
## Juka, o Gabideus e o Reger saíram assim. Na faixa a escala muda aos poucos e
## não há emenda.
TRANSICAO = (8, 14)


def chibi(a, fator=CORPO):
    """Um quadro HD → o mesmo quadro com cabeça grande e corpo curto (em HD).

    Duas camadas. A PRINCIPAL (cabeça, corpo e o que está grudado neles) passa
    por uma deformação contínua: escala 1 acima do pescoço, `fator` abaixo, e
    uma rampa entre as duas. A SOLTA (o que sobe ao lado da cabeça sem tocar
    nela: lança, cajado, cristais, cartas) encolhe inteira pelo `fator`, porque
    na deformação ela sairia com a metade de cima grande e a de baixo pequena.
    """
    y_pes, cx, topo, pe = pescoco(a)
    op = a[..., 3] > 127
    h, w = op.shape
    y0, y1 = y_pes - TRANSICAO[0], y_pes + TRANSICAO[1]
    ## A camada principal, acima do fim da rampa, é só o que está GRUDADO no
    ## pescoço. O que atravessa a rampa sem tocar na cabeça — as cartas do
    ## Bradesko, os cristais do Bill — saía cisalhado em asas finas, porque ali
    ## a escala muda de linha em linha; esses pedaços vão inteiros para a solta.
    cab = cabeca_mascara(a, y_pes, cx, limite=y1)
    solta = op.copy()
    solta[y1:] = False
    solta &= ~cab
    principal = a.copy()
    principal[solta] = 0
    linhas = np.arange(h + 1, dtype=np.float64)
    esc = np.where(linhas <= y0, 1.0, np.where(
        linhas >= y1, fator, 1.0 + (fator - 1.0) * (linhas - y0) / float(y1 - y0)))
    ## Y(ys): onde a linha de origem ys cai na saída (a integral da escala).
    Y = np.concatenate([[0.0], np.cumsum(esc[:-1])])
    alto = int(np.ceil(Y[pe + 1])) + 2
    yo = np.arange(alto, dtype=np.float64) + 0.5
    ys = np.interp(yo, Y, linhas)
    s_lin = np.interp(ys, linhas, esc)
    xo = np.arange(w, dtype=np.float64) + 0.5
    xs = cx + (xo[None, :] - cx) / s_lin[:, None]
    yi = np.clip(ys.astype(int), 0, h - 1)[:, None].repeat(w, 1)
    xi = np.clip(np.floor(xs).astype(int), 0, w - 1)
    fora = (xs < 0) | (xs >= w)
    saida = principal[yi, xi]
    saida[fora] = 0
    img = Image.fromarray(saida.astype(np.uint8), "RGBA")
    if solta.any():
        so = a.copy()
        so[~solta] = 0
        pequena = _reduzir(Image.fromarray(so), fator)
        ## Alinhada com a parte de baixo da deformação (onde a escala já é o
        ## fator), para a mão que segura a lança continuar na lança.
        oy = int(round(Y[y1] - y1 * fator))
        ox = int(round(cx - cx * fator))
        base = Image.new("RGBA", img.size, (0, 0, 0, 0))
        base.alpha_composite(pequena, (ox, oy)) if oy >= 0 else base.alpha_composite(
            pequena.crop((0, -oy, pequena.width, pequena.height)), (ox, 0))
        base.alpha_composite(img)
        img = base
    caixa = img.getbbox()
    return img.crop((0, caixa[1], img.width, caixa[3]))


def _assentar(img, escala):
    """Reduz para a régua 1x, binariza o alfa e põe o pé na linha 152."""
    red = _reduzir(img, escala)
    arr = np.array(red)
    duro = arr[..., 3] >= 128
    arr[..., 3] = np.where(duro, 255, 0)
    arr[~duro] = 0
    red = Image.fromarray(arr, "RGBA")
    caixa = red.getbbox()
    cel = Image.new("RGBA", (LARG, ALT), (0, 0, 0, 0))
    if caixa is None:
        return cel
    ## O eixo do corpo (meio da célula de origem, reduzido) vai para o meio
    ## da célula nova: centralizar pela caixa faria o boneco pular de lado a
    ## cada quadro, porque a perna da frente muda a caixa.
    x = int(round(LARG / 2.0 - red.width / 2.0))
    cel.alpha_composite(red, (x, CHAO - caixa[3]))
    return cel


def _altura_na_batalha(arq):
    """Do alto da cabeça ao pé, no quadro parado de frente (px HD). Sem a ponta
    da lança e do cajado, que não são estatura."""
    a = _abrir(os.path.join(ORIGEM, "%s_%d.png" % (arq, _parado(arq))))
    _, _, topo, pe = pescoco(a)
    return pe - topo + 1


def quadros_hd(arq):
    """Os doze quadros chibi em HD, antes da redução: {indice: imagem}."""
    saida = {}
    fator = fator_de_corpo(arq)
    for base, origem in _vistas(arq):
        for c in range(4):
            saida[base + c] = chibi(_abrir(os.path.join(ORIGEM, "%s_%d.png" % (arq, origem + c))),
                                    fator)
    return saida


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so", default="")
    args = ap.parse_args()
    lista = [(n, a) for n, a in HEROIS if not args.so or a == args.so]
    todos = {a: quadros_hd(a) for _, a in HEROIS}
    ## A altura de cada chibi é PROPORCIONAL à altura do herói na batalha: o
    ## mais alto dos quinze fica com `TETO` px e o resto na mesma razão. Uma
    ## escala só para todos (a primeira versão) deixava a altura depender do
    ## tamanho da CABEÇA no desenho original — a Lu, de cabeça pequena, saía com
    ## metade do Kobbin, e na batalha os dois têm quase a mesma estatura.
    batalha = {a: _altura_na_batalha(a) for _, a in HEROIS}
    maior = float(max(batalha.values()))
    os.makedirs(PASTA, exist_ok=True)
    celulas = {}
    for nome, a in lista:
        parado = todos[a][1].height
        escala = TETO * (batalha[a] / maior) / float(parado)
        celulas[a] = {i: _assentar(q, escala) for i, q in todos[a].items()}
        for i, cel in celulas[a].items():
            cel.save(os.path.join(PASTA, "%s_%d.png" % (a, i)))
        print("%-10s %s" % (nome, a))
    if not args.so:
        folha(celulas)
    return 0


def folha(celulas):
    """Folha de contato ampliada 2x e um GIF de todos andando nas três vistas."""
    from PIL import ImageDraw, ImageFont
    try:
        fonte = ImageFont.truetype("arial.ttf", 18)
    except OSError:
        fonte = ImageFont.load_default()
    os.makedirs(CAPTURAS, exist_ok=True)
    k = 2
    nomes = [(n, a) for n, a in HEROIS if a in celulas]
    col = 5
    lin = (len(nomes) + col - 1) // col
    quadros = []
    for t in range(16):
        f = Image.new("RGB", (col * 3 * LARG * k // 2 + 20, lin * (ALT * k // 2 * 1 + 30)),
                      (228, 222, 200))
        d = ImageDraw.Draw(f)
        for i, (nome, a) in enumerate(nomes):
            x0 = (i % col) * 3 * LARG * k // 2 + 10
            y0 = (i // col) * (ALT * k // 2 + 30)
            d.text((x0 + LARG * k * 3 // 4 - len(nome) * 5, y0 + 2), nome, fill=(40, 34, 28),
                   font=fonte)
            for j, base in enumerate((0, 4, 8)):
                cel = celulas[a][base + t % 4].resize((LARG * k // 2, ALT * k // 2), Image.NEAREST)
                f.paste(cel, (x0 + j * LARG * k // 2, y0 + 24), cel)
        quadros.append(f)
    quadros[0].save(os.path.join(CAPTURAS, "herois_mundo.gif"), save_all=True,
                    append_images=quadros[1:], duration=150, loop=0)
    quadros[1].save(os.path.join(CAPTURAS, "herois_mundo.png"))
    print(os.path.join(CAPTURAS, "herois_mundo.gif"))


if __name__ == "__main__":
    sys.exit(main())
