"""Conserta as poses de combate que a verificação de 16/09/2026 reprovou.

- gabideus_final_6 (dano): pedaço do rastro VERMELHO do golpe, cortado na borda
  esquerda da célula, solto do corpo.
- niwa_final_6 (dano): pedaço do rastro AMARELO do golpe, cortado na borda esquerda.
- leo_final_4 (guarda): um fiapo solto na linha 151, trinta pixels abaixo do corpo.
  O jogo assenta a célula pela última linha com desenho (`escala_da_placa`), então
  o fiapo fazia o Léo FLUTUAR na guarda. Sai o fiapo e o corpo desce até o 152.
- ronin_hd_v2_5 (golpe): o quadro de estocada do Codex veio desenhado menor que os
  outros — a cabeça ~25% menor que na guarda, e o Ronin encolhia ao atacar. É
  reduzido de novo da fonte 512x640 com escala 1,3, em volta do ponto do pé, para o
  tronco não pular de lugar. A sombra pintada sai na escala 1x (onde a limpeza não
  confunde o cabo da lança, que a 1,3 tem 1 px, com risco de sombra) e a máscara
  dela é aplicada na fonte antes de reduzir.

Efeitos soltos DE PROPÓSITO (faísca, gota de sangue, clarão de tiro, linha de
impacto) ficam.

Os originais vão para `art/importado_backup_combate_20260916/`, e tudo é refeito
a partir deles — rodar duas vezes dá o mesmo resultado.

ORDEM: rode ANTES de `tools/tira_sombra_pintada.py`. Esta ferramenta refaz a partir
do próprio backup, que ainda tem a sombra pintada do Léo (4) e do Gabideus (6);
rodada sozinha depois da limpeza de sombra, devolve a sombra dessas duas células.

USO: python tools/limpa_poses_combate.py
"""
import os
import shutil
from collections import deque

from PIL import Image, ImageChops

from assenta_pes import sem_sombra

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMPORTADO = os.path.join(RAIZ, "art", "importado")
BACKUP = os.path.join(RAIZ, "art", "importado_backup_combate_20260916")
CHAO = 152
ESCALA_GOLPE_RONIN = 1.3
## Kobbin e Tico: as nove células 1x trazem uma franja de alfa FRACO (invisível,
## abaixo do corte 0,5) até a linha 152, com o pé visível em 149. A placa assenta
## pela última linha com QUALQUER alfa, então nas poses de combate os dois
## flutuavam 3 px. Sai a franja e o pé visível desce ao 152.
FRANJA = ["%s_%d" % (a, c) for a in ("kobbin_final", "tico_final") for c in range(9)]


def componentes(img):
    a = img.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    w, h = img.size
    px = a.load()
    visto, out = set(), []
    for y in range(h):
        for x in range(w):
            if px[x, y] and (x, y) not in visto:
                q, pts = deque([(x, y)]), []
                visto.add((x, y))
                while q:
                    cx, cy = q.popleft()
                    pts.append((cx, cy))
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            n = (cx + dx, cy + dy)
                            if 0 <= n[0] < w and 0 <= n[1] < h and px[n] and n not in visto:
                                visto.add(n)
                                q.append(n)
                out.append(pts)
    return sorted(out, key=len, reverse=True)


def apagar(img, fica_se):
    """Apaga os componentes (fora o corpo) para os quais `fica_se` devolve False."""
    img = img.copy()
    px = img.load()
    cs = componentes(img)
    for pts in cs[1:]:
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        if not fica_se(min(xs), max(xs), min(ys), max(ys), len(pts)):
            for p in pts:
                px[p] = (0, 0, 0, 0)
    return img


def assentar(img):
    b = img.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    nova = Image.new("RGBA", img.size, (0, 0, 0, 0))
    nova.paste(img, (0, CHAO - b[3]), img)
    return nova


def golpe_do_ronin():
    src = Image.open(os.path.join(IMPORTADO, "ronin_hd_v2", "ronin_hd_v2_5.png")).convert("RGBA")
    um = src.resize((128, 160), Image.NEAREST)
    um.putalpha(um.getchannel("A").point(lambda v: 255 if v >= 128 else 0))
    tirado = ImageChops.subtract(um.getchannel("A"), sem_sombra(um).getchannel("A"))
    alfa = src.getchannel("A")
    alfa.paste(0, mask=tirado.resize(src.size, Image.NEAREST))
    src.putalpha(alfa)
    r = ESCALA_GOLPE_RONIN
    red = src.convert("RGBa").resize((round(512 * r / 4), round(640 * r / 4)), Image.LANCZOS).convert("RGBA")
    red.putalpha(red.getchannel("A").point(lambda v: 255 if v >= 128 else 0))
    b = red.getchannel("A").getbbox()
    cx = 256 * r / 4
    larg = min(192, max(128, int(2 * max(cx - b[0], b[2] - cx)) + 6))
    larg += larg % 2
    cel = Image.new("RGBA", (larg, 160), (0, 0, 0, 0))
    cel.paste(red, (round(larg / 2 - cx), CHAO - b[3]), red)
    return cel


def main():
    os.makedirs(BACKUP, exist_ok=True)
    open(os.path.join(BACKUP, ".gdignore"), "a").close()
    for nome in ["gabideus_final_6", "niwa_final_6", "leo_final_4", "ronin_hd_v2_5"] + FRANJA:
        guardado = os.path.join(BACKUP, nome + ".png")
        if not os.path.exists(guardado):
            shutil.copyfile(os.path.join(IMPORTADO, nome + ".png"), guardado)

    def original(nome):
        return Image.open(os.path.join(BACKUP, nome + ".png")).convert("RGBA")

    ## Tudo que está solto INTEIRO à esquerda do corpo (x < 37) é resto do rastro;
    ## com `x1 > 14` sobravam pontinhos mais para dentro.
    gab = apagar(original("gabideus_final_6"), lambda x0, x1, y0, y1, n: x1 >= 37)
    niwa = apagar(original("niwa_final_6"), lambda x0, x1, y0, y1, n: not (x1 <= 18 and n >= 100))
    leo = assentar(apagar(original("leo_final_4"), lambda x0, x1, y0, y1, n: y0 < 135))
    ronin = golpe_do_ronin()
    saidas = [("gabideus_final_6", gab), ("niwa_final_6", niwa), ("leo_final_4", leo), ("ronin_hd_v2_5", ronin)]
    for nome in FRANJA:
        img = original(nome)
        img.putalpha(img.getchannel("A").point(lambda v: v if v >= 128 else 0))
        saidas.append((nome, assentar(img)))
    for nome, img in saidas:
        ## Alfa abaixo do corte do motor (0,5) sai: não aparece em jogo, mas conta
        ## na caixa do desenho e deixava rastro fantasma do golpe no Gabideus.
        img.putalpha(img.getchannel("A").point(lambda v: v if v >= 128 else 0))
        img.save(os.path.join(IMPORTADO, nome + ".png"))
        print("%-18s %s  corpo %s" % (nome, img.size, img.getchannel("A").getbbox()))


if __name__ == "__main__":
    main()
