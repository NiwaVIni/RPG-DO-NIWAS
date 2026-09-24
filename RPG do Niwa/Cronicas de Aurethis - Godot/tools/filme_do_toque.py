"""GIF e tira do caminho do JOGADOR, a partir da TELA do jogo (23/09/2026).

    godot --path . res://tools/FilmeDoToque.tscn
    python tools/filme_do_toque.py

Recorta cada quadro em volta do heroi (a posicao dele na janela vem gravada em
quadros.json) e monta:

    capturas/toque/toque.gif    o filme, na velocidade do jogo
    capturas/toque/toque.png    uma tira com um quadro a cada tres

A tira existe porque GIF mente: num GIF de 60 quadros por segundo o olho nao
separa "a perna trocou" de "a perna ficou". Lado a lado, conta-se.
"""
import json
import os

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "capturas", "toque")
LARGURA, ALTURA = 300, 360
PASSO_DA_TIRA = 3


def main():
    dados = json.load(open(os.path.join(PASTA, "quadros.json"), encoding="utf-8"))
    quadros = dados["quadros"]
    recortes = []
    for q in quadros:
        caminho = os.path.join(PASTA, "%04d.png" % q["n"])
        if not os.path.exists(caminho):
            continue
        img = Image.open(caminho).convert("RGB")
        x, y = int(q["x"]), int(q["y"])
        esq = max(0, min(img.width - LARGURA, x - LARGURA // 2))
        topo = max(0, min(img.height - ALTURA, y - ALTURA // 2))
        recortes.append(img.crop((esq, topo, esq + LARGURA, topo + ALTURA)))
    if not recortes:
        raise SystemExit("nenhum quadro em %s" % PASTA)

    gif = os.path.join(PASTA, "toque.gif")
    recortes[0].save(gif, save_all=True, append_images=recortes[1:],
                     duration=int(1000 / 60), loop=0, optimize=True)

    # A tira so mostra o que importa: os quadros em que o corpo ANDA. As pausas
    # entre um toque e o outro sao metade do filme e nao dizem nada sobre a
    # perna. E sem reducao: uma tira encolhida perde exatamente o detalhe que
    # ela existe para mostrar.
    andando = [r for r, q in zip(recortes, quadros) if q["andando"]]
    da_tira = andando[::PASSO_DA_TIRA][:14]
    tira = Image.new("RGB", (LARGURA * len(da_tira), ALTURA), (18, 18, 22))
    for i, r in enumerate(da_tira):
        tira.paste(r, (i * LARGURA, 0))
    tira.save(os.path.join(PASTA, "toque.png"))
    print("%s: %d quadros" % (dados["heroi"], len(recortes)))
    print(gif)
    print(os.path.join(PASTA, "toque.png"))
    ordem = []
    for q in quadros:
        if not ordem or ordem[-1][0] != q["pose"]:
            ordem.append([q["pose"], 0])
        ordem[-1][1] += 1
    print("desenhos na tela: " + " · ".join("%s×%d" % (p, n) for p, n in ordem))


if __name__ == "__main__":
    main()
