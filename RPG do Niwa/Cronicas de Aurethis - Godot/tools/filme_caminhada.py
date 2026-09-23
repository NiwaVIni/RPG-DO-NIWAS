"""Filme da caminhada a partir do que o MOTOR gravou (22/09/2026).

    godot --headless --path . --fixed-fps 60 res://tools/ConfereCaminhada.tscn \
        -- --filme capturas/caminhada/filme.json
    python tools/filme_caminhada.py [nome ...]

Cada quadro de tela vira um quadro do GIF: a célula que estava na placa, na
posição que o corpo tinha, sobre uma régua de casas. É a conferência visual do
pé preso ao chão — se a passada não casa com a velocidade, o pé de apoio anda
sobre a régua em vez de ficar parado nela.

Sai em capturas/caminhada/<nome>_andar.gif, <nome>_correr.gif e uma tira
<nome>_tira.png com os quadros do trecho do meio lado a lado.
"""
import json
import os
import sys

from PIL import Image, ImageDraw

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "capturas", "caminhada")
LINHA_PERFIL = 2
COLUNA_DA_FOLHA_DE_QUATRO = {"andar_a": 0, "salto": 1, "andar_a2": 1, "andar_b": 2,
                             "salto2": 3, "andar_b2": 3, "correr_a": 0,
                             "correr_ar": 1, "correr_b": 2}
PX_POR_CASA = 110  # célula de 320 linhas: 55 px por casa na de 160
CHAO = 304


def pasta_da_arte(arq):
    if arq.startswith("bicho_"):
        return os.path.join(RAIZ, "art", "bichos")
    return os.path.join(RAIZ, "art", "importado")


def celula(pose):
    if pose == "freio":
        return 380 + LINHA_PERFIL
    if pose.startswith("passo_"):
        return 300 + LINHA_PERFIL * 8 + int(pose[6:])
    if pose.startswith("corre_"):
        return 340 + LINHA_PERFIL * 8 + int(pose[6:])
    if pose.startswith("parado"):
        return 200 + LINHA_PERFIL * 4 + 1
    return 200 + LINHA_PERFIL * 4 + COLUNA_DA_FOLHA_DE_QUATRO.get(pose, 1)


_cache = {}


def imagem(arq, pose):
    chave = (arq, pose)
    if chave not in _cache:
        caminho = os.path.join(pasta_da_arte(arq), "%s_%d.png" % (arq, celula(pose)))
        img = Image.open(caminho).convert("RGBA")
        if img.height != 320:
            img = img.resize((img.width * 320 // img.height, 320), Image.NEAREST)
        _cache[chave] = img
    return _cache[chave]


def filme(nome, dados, modo):
    arq = dados["arquetipo"]
    quadros = dados[modo]
    total = max(q[3] for q in quadros)
    largura = int(total * PX_POR_CASA) + 360
    saida = []
    for i, q in enumerate(quadros):
        if i % 2:
            continue  # 60 quadros de tela -> GIF a 30
        pose, _n, _corre, x, y = q[0], q[1], q[2], q[3], q[4]
        tela = Image.new("RGB", (largura, 340), (244, 244, 247))
        d = ImageDraw.Draw(tela)
        for c in range(int(total) + 1):
            cx = 180 + c * PX_POR_CASA
            d.line([(cx, CHAO), (cx, CHAO + 18)], fill=(150, 150, 160), width=2)
        d.line([(0, CHAO), (largura, CHAO)], fill=(120, 120, 130), width=2)
        img = imagem(arq, pose)
        px = 180 + int(round(x * PX_POR_CASA)) - img.width // 2
        py = -int(round(y * PX_POR_CASA))
        tela.paste(img, (px, py), img)
        d.text((8, 8), "%s  %s  %s" % (nome, modo, pose), fill=(40, 40, 50))
        saida.append(tela)
    destino = os.path.join(PASTA, "%s_%s.gif" % (nome, modo))
    saida[0].save(destino, save_all=True, append_images=saida[1:], duration=33, loop=0)
    return destino


def tira(nome, dados):
    """Os desenhos do trecho do meio da caminhada, um por troca, lado a lado."""
    arq = dados["arquetipo"]
    vistos, ultima = [], None
    for q in dados["andar"]:
        if q[0] != ultima:
            vistos.append(q[0])
            ultima = q[0]
    vistos = vistos[:16]
    w = 200
    out = Image.new("RGB", (w * len(vistos), 330), (244, 244, 247))
    d = ImageDraw.Draw(out)
    for k, pose in enumerate(vistos):
        img = imagem(arq, pose)
        x0 = (img.width - 256) // 2
        recorte = img.crop((x0 + 28, 0, x0 + 228, 320))
        out.paste(recorte, (k * w, 0), recorte)
        d.text((k * w + 6, 312), pose, fill=(40, 40, 50))
    destino = os.path.join(PASTA, "%s_tira.png" % nome)
    out.save(destino)
    return destino


def main():
    with open(os.path.join(PASTA, "filme.json"), encoding="utf-8") as f:
        todos = json.load(f)
    nomes = sys.argv[1:] or list(todos)
    for nome in nomes:
        dados = todos[nome]
        seguro = nome.replace(" ", "_")
        print(filme(seguro, dados, "andar"))
        print(filme(seguro, dados, "correr"))
        print(tira(seguro, dados))


if __name__ == "__main__":
    main()
