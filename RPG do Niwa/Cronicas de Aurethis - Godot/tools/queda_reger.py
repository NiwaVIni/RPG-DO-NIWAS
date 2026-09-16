"""Constroi a QUEDA do Reger (`art/importado/reger_final_7.png`).

A celula 7 que veio na folha e uma figura EM PE com dois bonecos verdes: lida
como derrota, o Reger morria de pe (cliente, 14/09/2026).

A primeira troca (perfil girado 90 graus) foi reprovada pelo cliente: "Postura
nao sai de rotacao" — a mesma licao do `Pedido-de-Arte.md`, item 4. Corpo
ereto girado continua ereto, com os pes para cima e o cajado atravessando o
chao.

Agora e QUEDA EMPRESTADA, escolha do cliente enquanto nao chega uma desenhada:
- o corpo caido DESENHADO do Lucca (`lucca_invocador_v2_7`), sem a cabeca e
  sem o livro; o cajado dourado fica, o do Reger tambem e dourado com folhas;
- lenco vermelho e detalhes verdes retintados para o azul do proprio Reger
  (mediana dos azuis do corpo dele na vista de frente);
- a cabeca de FRENTE do Reger, de olhos fechados, girada com o topo para a
  direita — cabeca girada le bem, e so o corpo que nao pode sair de rotacao.

Custo conhecido: Reger e Lucca caem na mesma pose. Trocar quando o Codex
entregar a queda propria.

O original vai para `art/importado_backup_reger_queda_20260914/` (com
`.gdignore`), para nada do cliente se perder.

USO: python tools/queda_reger.py
"""
import colorsys
import os
import shutil

import numpy as np
from PIL import Image

from corta_folhas import _mascara_matiz, _retintar

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMPORTADO = os.path.join(RAIZ, "art", "importado")
BACKUP = os.path.join(RAIZ, "art", "importado_backup_reger_queda_20260914")
LARG, ALT = 128, 160
OLHOS = ((56, 63), (66, 72))      # colunas dos dois olhos na vista de frente
LINHAS_OLHO, PALPEBRA = (65, 66, 67), 67
PESCOCO = 82                      # acima disto, na vista de frente, e cabeca
CAJADO_X = 51                     # a esquerda disto, acima do pescoco, e cajado
LIVRO = (64, 132)                 # x >=, y >= : o livro do Lucca
CABECA_LUCCA = (70, 131)          # x >=, y <  : a cabeca do Lucca
ENCAIXE = (66, 131)               # queixo do Reger encosta aqui


def cabeca_do_reger():
    fr = Image.open(os.path.join(IMPORTADO, "reger_final_0.png")).convert("RGBA")
    px = fr.load()
    pele, risca = px[61, 69], px[64, 64]
    for x0, x1 in OLHOS:
        for y in LINHAS_OLHO:
            for x in range(x0, x1 + 1):
                px[x, y] = pele
        for x in range(x0 + 1, x1):
            px[x, PALPEBRA] = risca
    cab = Image.new("RGBA", fr.size, (0, 0, 0, 0))
    pc = cab.load()
    azuis = []
    for y in range(ALT):
        for x in range(LARG):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if y >= PESCOCO + 2 and 200 <= h * 360 <= 235 and s > .4 and .25 < v < .7:
                azuis.append((r, g, b))
            if y < PESCOCO and x >= CAJADO_X:
                pc[x, y] = (r, g, b, 255)
    azul = tuple(int(c) for c in np.median(np.array(azuis), axis=0))
    cab = cab.crop(cab.getchannel("A").getbbox()).transpose(Image.ROTATE_270)
    return cab, azul


def main():
    alvo = os.path.join(IMPORTADO, "reger_final_7.png")
    os.makedirs(BACKUP, exist_ok=True)
    open(os.path.join(BACKUP, ".gdignore"), "a").close()
    guardado = os.path.join(BACKUP, "reger_final_7.png")
    if not os.path.exists(guardado):
        shutil.copyfile(alvo, guardado)

    cab, azul = cabeca_do_reger()
    a = np.array(Image.open(os.path.join(IMPORTADO, "lucca_invocador_v2_7.png")).convert("RGBA"))
    yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    a[((xx >= LIVRO[0]) & (yy >= LIVRO[1])) | ((xx >= CABECA_LUCCA[0]) & (yy < CABECA_LUCCA[1])), 3] = 0
    for h0, h1 in ((330, 25), (95, 190)):   # lenco vermelho e verdes da roupa
        a = _retintar(a, _mascara_matiz(a, h0, h1) & (yy < LIVRO[1]), azul, ganho=1.0)
    corpo = Image.fromarray(a)

    cel = Image.new("RGBA", (corpo.width, ALT), (0, 0, 0, 0))
    cel.paste(corpo, (0, 0), corpo)
    cel.paste(cab, (ENCAIXE[0], ENCAIXE[1] - cab.height), cab)
    cel = cel.crop((0, 0, max(LARG, cel.getchannel("A").getbbox()[2] + 2), ALT))
    arr = np.array(cel)
    arr[..., 3] = np.where(arr[..., 3] >= 128, 255, 0)
    cel = Image.fromarray(arr)
    cel.save(alvo)
    print("reger_final_7: %dx%d, corpo %s, azul %s (original em %s)" % (
        cel.width, cel.height, cel.getchannel("A").getbbox(), azul, guardado))


if __name__ == "__main__":
    main()
