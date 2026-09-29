"""Folha de contato das dezesseis comemoracoes (24/09/2026).

    godot --path . --fixed-fps 60 res://tools/FolhaComemoracoes.tscn
    python tools/folha_comemoracoes.py

Recorta cada quadro em volta do corpo (a posicao veio gravada em quadros.json)
e monta, por heroi, uma tira com os desenhos que a coreografia mostrou — um por
TROCA de pose, e nao um a cada N quadros: o que interessa na folha e a sequencia
de imagens, e repetir o mesmo desenho seis vezes so gasta papel.

Sai em capturas/comemoracoes/<nome>.png e uma folha unica com as dezesseis em
capturas/comemoracoes/as_16.png.
"""
import json
import os

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "capturas", "comemoracoes")
LARGURA, ALTURA = 230, 290
MAX_POR_TIRA = 8
FAIXA = 26


def tira_de(heroi):
    """Um recorte por troca de pose, na ordem em que apareceram."""
    escolhidos = []
    anterior = None
    for q in heroi["quadros"]:
        if q["pose"] != anterior:
            anterior = q["pose"]
            escolhidos.append(q)
    escolhidos = escolhidos[:MAX_POR_TIRA]

    recortes = []
    for q in escolhidos:
        caminho = os.path.join(PASTA, "%s_%03d.png" % (heroi["arquetipo"], q["n"]))
        if not os.path.exists(caminho):
            continue
        img = Image.open(caminho).convert("RGB")
        x, y = int(q["x"]), int(q["y"])
        esq = max(0, min(img.width - LARGURA, x - LARGURA // 2))
        topo = max(0, min(img.height - ALTURA, y - ALTURA // 2))
        recortes.append(img.crop((esq, topo, esq + LARGURA, topo + ALTURA)))
    if not recortes:
        return None

    tira = Image.new("RGB", (LARGURA * MAX_POR_TIRA, ALTURA + FAIXA), (14, 14, 18))
    for i, r in enumerate(recortes):
        tira.paste(r, (i * LARGURA, FAIXA))
    d = ImageDraw.Draw(tira)
    d.text((6, 7), "%s — %.2f s, %d desenhos" % (
        heroi["nome"], heroi["duracao"], len(recortes)), fill=(235, 230, 215))
    return tira


def main():
    dados = json.load(open(os.path.join(PASTA, "quadros.json"), encoding="utf-8"))
    tiras = []
    for heroi in dados["herois"]:
        t = tira_de(heroi)
        if t is None:
            print("sem quadros: %s" % heroi["nome"])
            continue
        t.save(os.path.join(PASTA, "%s.png" % heroi["arquetipo"]))
        tiras.append(t)
        print("%-10s %d desenhos" % (heroi["nome"], len(heroi["quadros"]) and MAX_POR_TIRA))

    if not tiras:
        raise SystemExit("nenhuma tira")
    folha = Image.new("RGB", (tiras[0].width, sum(t.height for t in tiras)), (14, 14, 18))
    y = 0
    for t in tiras:
        folha.paste(t, (0, y))
        y += t.height
    # A folha inteira passa de dez mil pixels de altura; reduzir e o que a faz
    # abrir. A tira individual, essa fica no tamanho.
    largura = 1500
    folha = folha.resize((largura, int(folha.height * largura / folha.width)), Image.LANCZOS)
    saida = os.path.join(PASTA, "as_16.png")
    folha.save(saida)
    print(saida)


if __name__ == "__main__":
    main()
