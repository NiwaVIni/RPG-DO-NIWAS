"""Assenta na linha 152 as células com o pé fora do chão (DIRETOR, 15/09/2026).

O teste do Porto achou quadros soltos da folha de caminhada com o pé 2 a 4 px
fora do 152 — na batalha o boneco subia e afundava a cada passo — e o parado do
Ronin com uma sombra pintada embaixo dos pés, que nenhum outro herói tem (o jogo
desenha a sombra dele):

    reger_final_212 (costas, contato A)   pé em 150
    reger_final_214 (costas, contato B)   pé em 156
    leo_final_214   (costas, contato B)   pé em 148
    thauan_final_209 (perfil, passagem)   pé em 154
    lucca_invocador_v2_208 (perfil, contato A)  pé em 155
    ronin_lancer_hd_0/1/2 (parado)        sombra pintada até 150

Nas quatro primeiras o desenho mais baixo já é o pé: a célula só desce ou sobe
inteira. No Ronin a sombra sai primeiro — pixel com a cor da sombra dentro da
elipse dela, nas linhas de baixo — e depois o pé assenta.

Deslocar não reamostra: o pixel e o alfa continuam os mesmos.

Os originais vão para `art/importado_backup_pes_152_20260915/` (com `.gdignore`).

USO: python tools/assenta_pes.py [--previa DIR]
"""
import colorsys
import os
import shutil
import sys

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMPORTADO = os.path.join(RAIZ, "art", "importado")
BACKUP = os.path.join(RAIZ, "art", "importado_backup_pes_152_20260915")
CHAO = 152

SO_DESLOCAR = ["reger_final_212", "reger_final_214", "leo_final_214", "thauan_final_209",
               "lucca_invocador_v2_208"]
COM_SOMBRA = ["ronin_lancer_hd_0", "ronin_lancer_hd_1", "ronin_lancer_hd_2",
              ## Cliente, 15/09/2026: a sombra sai das poses 3 a 8 também.
              "ronin_lancer_hd_3", "ronin_lancer_hd_4", "ronin_lancer_hd_5", "ronin_lancer_hd_7",
              "ronin_lancer_hd_6", "ronin_lancer_hd_8"]
## Dano (6) e magia (8) estão NO AR: a sombra sai e o corpo fica na altura em que
## foi desenhado — assentar no 152 bateria o salto no chão.
NO_AR = ["ronin_lancer_hd_6", "ronin_lancer_hd_8"]

## Cores da sombra pintada do Ronin, medidas na célula 0: o miolo cinza-esverdeado,
## a borda de cima e a borda clara de baixo.
SOMBRA = [((74, 81, 79), 14), ((113, 120, 120), 12), ((99, 111, 126), 10), ((92, 104, 119), 8),
          ((133, 148, 173), 16)]
LINHA_DA_SOMBRA = 136
LINHA_DO_RISCO = 124


def base(img):
    return img.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()[3]


def deslocar(img, dy):
    nova = Image.new("RGBA", img.size, (0, 0, 0, 0))
    nova.paste(img, (0, dy), img)
    return nova


def candidata(r, g, b):
    """Cor que pode ser da sombra: cinza (miolo e borda de cima) ou azulado claro (borda de baixo).

    Só a tabela `SOMBRA` deixava pontos e a linha de baixo: a sombra tem mais tons
    do que ela cobre.
    """
    h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
    return (s < 0.2 and 0.18 < v < 0.8) or (b > r and s < 0.35 and v > 0.55) or eh_sombra((r, g, b))


def eh_sombra(cor):
    return any(all(abs(cor[k] - alvo[k]) <= tol for k in range(3)) for alvo, tol in SOMBRA)


def sem_sombra(img):
    img = img.copy()
    px = img.load()
    L, A = img.size
    original = img.copy().load()
    tirados = set()
    for y in range(LINHA_DA_SOMBRA, A):
        for x in range(L):
            r, g, b, a = px[x, y]
            if a >= 128 and candidata(r, g, b):
                px[x, y] = (0, 0, 0, 0)
                tirados.add((x, y))
    ## Devolve o cinza que é da BOTA: pixel tirado cercado de desenho que ficou.
    for _passe in range(3):
        volta = []
        for x, y in tirados:
            vizinhos = sum(1 for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                           if (dx or dy) and 0 <= x + dx < L and 0 <= y + dy < A and px[x + dx, y + dy][3] >= 128)
            if vizinhos >= 5:
                volta.append((x, y))
        for x, y in volta:
            px[x, y] = original[x, y]
            tirados.discard((x, y))
        if not volta:
            break
    ## Fragmento de sombra que sobrou solto embaixo: componente pequeno abaixo da
    ## linha da sombra, sem ligação com o corpo.
    visto = set()
    for y0 in range(LINHA_DA_SOMBRA, A):
        for x0 in range(L):
            if px[x0, y0][3] < 128 or (x0, y0) in visto:
                continue
            pilha, comp, toca_cima = [(x0, y0)], [], False
            visto.add((x0, y0))
            while pilha:
                x, y = pilha.pop()
                comp.append((x, y))
                if y < LINHA_DA_SOMBRA:
                    toca_cima = True
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        q = (x + dx, y + dy)
                        if 0 <= q[0] < L and 0 <= q[1] < A and q not in visto and px[q][3] >= 128:
                            visto.add(q)
                            pilha.append(q)
            ## 60 e não 12: a borda de baixo da sombra sobrava como um risco de
            ## 10 a 20 px, e era por ele que a célula assentava — a bota ficava
            ## até 6 px acima do chão. Corpo e lança ligam por cima e ficam.
            if not toca_cima and len(comp) < 60:
                for q in comp:
                    px[q] = (0, 0, 0, 0)
    ## Risco fino: a borda de cima da sombra, azulada o bastante para não ser
    ## "candidata", sobrava como uma linha de 1 px presa aos pés (pose 3 do Ronin).
    ## Corrida horizontal de 12+ px com vazio em cima e embaixo não é desenho.
    ## Começa mais alto que a sombra: na pose 3 a borda de cima fica na linha 135.
    for y in range(LINHA_DO_RISCO, A - 1):
        x = 0
        while x < L:
            fino = lambda xx: px[xx, y][3] >= 128 and px[xx, y - 1][3] < 128 and px[xx, y + 1][3] < 128
            if not fino(x):
                x += 1
                continue
            fim = x
            while fim < L and fino(fim):
                fim += 1
            if fim - x >= 12:
                for xx in range(x, fim):
                    px[xx, y] = (0, 0, 0, 0)
            x = fim
    return img


def main():
    previa = None
    if "--previa" in sys.argv:
        previa = sys.argv[sys.argv.index("--previa") + 1]
        os.makedirs(previa, exist_ok=True)
    else:
        os.makedirs(BACKUP, exist_ok=True)
        open(os.path.join(BACKUP, ".gdignore"), "a").close()
    for nome in SO_DESLOCAR + COM_SOMBRA:
        caminho = os.path.join(IMPORTADO, nome + ".png")
        guardado = os.path.join(BACKUP, nome + ".png")
        ## Sempre parte do original: rodar duas vezes não desloca duas vezes.
        origem = guardado if os.path.exists(guardado) else caminho
        img = Image.open(origem).convert("RGBA")
        antes = base(img)
        if nome in COM_SOMBRA:
            img = sem_sombra(img)
        dy = 0 if nome in NO_AR else CHAO - base(img)
        img = deslocar(img, dy)
        destino = os.path.join(previa, nome + ".png") if previa else caminho
        if not previa and not os.path.exists(guardado):
            shutil.copyfile(caminho, guardado)
        img.save(destino)
        print("%-26s pé %d -> %d (desloca %+d)" % (nome, antes, base(img), dy))


if __name__ == "__main__":
    main()
