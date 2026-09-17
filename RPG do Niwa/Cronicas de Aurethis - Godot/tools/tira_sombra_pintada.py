"""Tira a SOMBRA PINTADA das células 1x de um herói (cliente, 16/09/2026).

O jogo desenha a sombra do boneco. Algumas folhas antigas trazem uma elipse
cinza chapada embaixo dos pés, e com ela o herói fica com duas sombras e o pé
fica acima do chão.

Como a sombra é achada, sem confundir com armadura prateada:
- só na FAIXA de baixo (as 14 linhas acima do pé);
- pixel NEUTRO (saturação < 0,10) e não escuro (valor > 0,33): o cinza chapado,
  a borda clara e o trecho branco entre os pés;
- conectado em 4 vizinhos: a bota fica separada da elipse pelo CONTORNO ESCURO
  do desenho, então só a elipse forma uma mancha grande;
- a mancha tem de ser LARGA (>= 40 px) e grande (>= 150 px).
Depois saem os fiapos soltos que sobram da borda da elipse (pedaço < 60 px, sem
ligação com o corpo e inteiro na faixa), e o pé visível desce até o 152.

Só nas células pedidas: efeito de magia tem anel claro e neutro que pareceria
sombra (a magia do Léo).

Os originais vão para `art/importado_backup_sombra_20260916/`, e tudo é refeito a
partir deles.

USO: python tools/tira_sombra_pintada.py [--previa DIR]
"""
import colorsys
import os
import shutil
import sys
from collections import deque

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMPORTADO = os.path.join(RAIZ, "art", "importado")
BACKUP = os.path.join(RAIZ, "art", "importado_backup_sombra_20260916")
## Os sete da segunda rodada guardam o original numa pasta à parte (DIRETOR).
BACKUP_2 = os.path.join(RAIZ, "art", "importado_backup_sombra2_20260916")
PRIMEIRA_RODADA = {"leo_final", "gabideus_final"}
CHAO = 152
FAIXA = 14
CELULAS = {
    "leo_final": range(7), "gabideus_final": range(7),
    ## Cliente, 16/09/2026: "pode atualizar sem esperar o Codex".
    "lu_final": range(8), "kobbin_final": range(8), "reger_final": range(9),
    "tico_final": range(9), "bradesko_final": range(9),
    "thauan_final": range(9), "niwa_final": range(8),
}
## Sombra ESCURA (cinza 48-64): o piso de valor desce. A roupa escura deles tem
## tinta (saturação), e a bota fica separada pelo contorno.
VALOR_MINIMO = {"thauan_final": 0.15, "niwa_final": 0.15}
## Gabideus: a sombra dele vem com um BRILHO BRANCO entre as pernas, acima da
## faixa. A armadura dele é escura, então mancha quase branca grande na metade de
## baixo do corpo só pode ser isso. No Léo não se aplica: armadura prateada.
BRILHO_ENTRE_AS_PERNAS = {"gabideus_final", "lu_final"}


def binaria(img):
    return img.getchannel("A").point(lambda v: 255 if v >= 128 else 0)


def mancha_de_sombra(img, valor_minimo=0.33):
    px = img.load()
    w, _ = img.size
    fundo = binaria(img).getbbox()[3]
    cand = set()
    for y in range(max(0, fundo - FAIXA), fundo):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            _h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
            if s < 0.10 and v > valor_minimo:
                cand.add((x, y))
    visto, sombra = set(), set()
    for p in cand:
        if p in visto:
            continue
        fila, comp = deque([p]), []
        visto.add(p)
        while fila:
            cx, cy = fila.popleft()
            comp.append((cx, cy))
            for n in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if n in cand and n not in visto:
                    visto.add(n)
                    fila.append(n)
        xs = [c[0] for c in comp]
        if max(xs) - min(xs) >= 40 and len(comp) >= 150:
            sombra.update(comp)
    return sombra, fundo - FAIXA


def sem_fiapos(img, y_faixa):
    px = img.load()
    w, h = img.size
    a = binaria(img).load()
    visto, comps = set(), []
    for y in range(h):
        for x in range(w):
            if a[x, y] and (x, y) not in visto:
                fila, comp = deque([(x, y)]), []
                visto.add((x, y))
                while fila:
                    cx, cy = fila.popleft()
                    comp.append((cx, cy))
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            n = (cx + dx, cy + dy)
                            if 0 <= n[0] < w and 0 <= n[1] < h and a[n] and n not in visto:
                                visto.add(n)
                                fila.append(n)
                comps.append(comp)
    comps.sort(key=len, reverse=True)
    for comp in comps[1:]:
        if len(comp) < 60 and min(c[1] for c in comp) >= y_faixa:
            for c in comp:
                px[c] = (0, 0, 0, 0)


def brilho_entre_as_pernas(img):
    px = img.load()
    w, _ = img.size
    b = binaria(img).getbbox()
    meio = b[1] + (b[3] - b[1]) // 2
    cand = set()
    for y in range(meio, b[3]):
        for x in range(w):
            r, g, bl, a = px[x, y]
            if a < 128:
                continue
            _h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, bl / 255.0)
            if s < 0.08 and v > 0.88:
                cand.add((x, y))
    visto, brilho = set(), set()
    for p in cand:
        if p in visto:
            continue
        fila, comp = deque([p]), []
        visto.add(p)
        while fila:
            cx, cy = fila.popleft()
            comp.append((cx, cy))
            for n in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if n in cand and n not in visto:
                    visto.add(n)
                    fila.append(n)
        if len(comp) >= 60:
            brilho.update(comp)
    return brilho


def limpar(img, com_brilho=False, valor_minimo=0.33):
    img = img.copy()
    sombra, y_faixa = mancha_de_sombra(img, valor_minimo)
    if com_brilho:
        sombra |= brilho_entre_as_pernas(img)
    px = img.load()
    for p in sombra:
        px[p] = (0, 0, 0, 0)
    sem_fiapos(img, y_faixa)
    img.putalpha(img.getchannel("A").point(lambda v: v if v >= 128 else 0))
    fundo = binaria(img).getbbox()[3]
    nova = Image.new("RGBA", img.size, (0, 0, 0, 0))
    nova.paste(img, (0, CHAO - fundo), img)
    return nova, len(sombra)


def main():
    previa = sys.argv[sys.argv.index("--previa") + 1] if "--previa" in sys.argv else None
    if previa:
        os.makedirs(previa, exist_ok=True)
    else:
        for pasta in (BACKUP, BACKUP_2):
            os.makedirs(pasta, exist_ok=True)
            open(os.path.join(pasta, ".gdignore"), "a").close()
    for arq, cels in CELULAS.items():
        for c in cels:
            nome = "%s_%d.png" % (arq, c)
            guardado = os.path.join(BACKUP if arq in PRIMEIRA_RODADA else BACKUP_2, nome)
            if not previa and not os.path.exists(guardado):
                shutil.copyfile(os.path.join(IMPORTADO, nome), guardado)
            origem = guardado if os.path.exists(guardado) else os.path.join(IMPORTADO, nome)
            nova, n = limpar(Image.open(origem).convert("RGBA"), arq in BRILHO_ENTRE_AS_PERNAS,
                           VALOR_MINIMO.get(arq, 0.33))
            nova.save(os.path.join(previa or IMPORTADO, nome))
            print("%-20s sombra %4d px  corpo %s" % (nome, n, binaria(nova).getbbox()))


if __name__ == "__main__":
    main()
