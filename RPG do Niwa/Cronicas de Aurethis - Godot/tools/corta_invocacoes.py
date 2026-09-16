# -*- coding: utf-8 -*-
# Recorta as 16 folhas de invocacao do Lucca em tres poses cada.
#
#   python tools/corta_invocacoes.py        (rodar da raiz do projeto Godot)
#
# Entrada: art/invocacoes_generated/manifesto.json e originais/*.png
# Saida:   art/invocacoes/<criatura>_<pose>.png   (0 manifestacao, 1 poder, 2 recuperacao)
#          scripts/tactics3d/InvocacoesMedidas.gd  (gerado: tamanho e linha do chao)
#          capturas/_invocacoes_recortes.png       (prancha de conferencia)
#
# O que o LEIA-ME avisou, e como cada ponto foi tratado:
# - "nao presumir tres celulas iguais": as poses saem pelas COLUNAS COM TINTA, e
#   nao por divisao da largura. Onde duas poses encostam (a Shiva abre os bracos
#   ate a vizinha) o bloco mais largo e partido na coluna de MENOS tinta; onde
#   sobra pedaco solto (fumaca, faisca), ele e fundido ao bloco mais proximo.
# - "variacoes entre poses": a pose 1 e a 2 sao ALINHADAS a pose 0 por
#   sobreposicao de silhueta, e na altura pela linha do pe. Sem isso a criatura
#   pula de lugar a cada troca de pose, porque o gerador nao centraliza igual.
# - "escala": UMA escala por criatura, tirada da pose 0. Escala por pose faria a
#   criatura crescer quando abre os bracos.
# - franjas: o redimensionamento e feito com alfa PRE-MULTIPLICADO (sem isso o
#   fundo transparente, que tem cor, vaza como contorno escuro) e o alfa final e
#   BINARIZADO, porque a placa do Godot recorta por alfa e some com borda esfumada.
import io
import json
import os

import numpy as np
from PIL import Image, ImageDraw

TAB = chr(9)
ORIGEM = "art/invocacoes_generated"
SAIDA = "art/invocacoes"
MEDIDAS_GD = "scripts/tactics3d/InvocacoesMedidas.gd"
PRANCHA = "capturas/_invocacoes_recortes.png"

LIMIAR = 30
POSES = 3

# Medida alvo em pixels de textura, na MESMA densidade dos herois (corpo de 112
# numa celula de 160). A medida e max(altura, 0,7 x largura) da pose 0: pela
# altura so, um bicho de quatro patas comprido sairia do tamanho de uma casa.
MEDIDA_ALVO = {"pequeno": 124, "medio": 176, "colosso": 236}
PORTE = {
    "duende": "pequeno", "sylph": "pequeno", "carbunculo": "pequeno", "fada": "pequeno",
    "shiva": "medio", "perun": "medio", "ifrit": "medio", "lich": "medio",
    "salamandra": "medio", "odin": "medio", "aion": "medio",
    "titan": "colosso", "golem": "colosso", "leviata": "colosso",
    "bahamut": "colosso", "ciclope": "colosso",
}
MARGEM = 16  # em pixels da folha original, antes de reduzir
FUNDE_VAO = 12


def blocos_de_poses(m):
    tinta = m.sum(axis=0)
    total = float(tinta.sum())
    corridas = []
    ini = None
    for x, t in enumerate(list(tinta) + [0]):
        if t > 0 and ini is None:
            ini = x
        if t == 0 and ini is not None:
            corridas.append([ini, x - 1])
            ini = None
    fundidas = []
    for c in corridas:
        if fundidas and c[0] - fundidas[-1][1] < FUNDE_VAO:
            fundidas[-1][1] = c[1]
        else:
            fundidas.append(c)

    def peso(c):
        return float(tinta[c[0]:c[1] + 1].sum())

    # caco se reconhece pela TINTA, nao pela largura
    grandes = [c for c in fundidas if peso(c) >= total / 40.0]
    miudos = [c for c in fundidas if peso(c) < total / 40.0]
    for c in miudos:
        meio = (c[0] + c[1]) / 2.0
        alvo = min(grandes, key=lambda g: abs((g[0] + g[1]) / 2.0 - meio))
        alvo[0] = min(alvo[0], c[0])
        alvo[1] = max(alvo[1], c[1])
    grandes.sort()

    while len(grandes) < POSES:
        k = max(range(len(grandes)), key=lambda i: grandes[i][1] - grandes[i][0])
        a, b = grandes[k]
        l0 = a + int((b - a) * 0.35)
        l1 = a + int((b - a) * 0.65)
        corte = l0 + int(np.argmin(tinta[l0:l1 + 1]))
        grandes[k:k + 1] = [[a, corte], [corte + 1, b]]
    while len(grandes) > POSES:
        k = min(range(len(grandes)), key=lambda i: peso(grandes[i]))
        viz = k - 1 if k > 0 else k + 1
        if 0 < k < len(grandes) - 1:
            esq = grandes[k][0] - grandes[k - 1][1]
            dir_ = grandes[k + 1][0] - grandes[k][1]
            viz = k - 1 if esq <= dir_ else k + 1
        a = min(grandes[k][0], grandes[viz][0])
        b = max(grandes[k][1], grandes[viz][1])
        for i in sorted([k, viz], reverse=True):
            grandes.pop(i)
        grandes.append([a, b])
        grandes.sort()
    return grandes


def linha_do_pe(m):
    # ultima linha com tinta de CORPO: faisca e caco no chao nao contam
    linhas = m.sum(axis=1)
    minimo = linhas.max() * 0.08
    ys = np.nonzero(linhas >= minimo)[0]
    return int(ys[-1])


def caixa(m):
    ys = np.nonzero(m.any(axis=1))[0]
    xs = np.nonzero(m.any(axis=0))[0]
    return int(xs[0]), int(ys[0]), int(xs[-1]), int(ys[-1])


def melhor_dx(ref, outro, dy):
    # sobreposicao de silhueta em 1/4 da resolucao; so o deslocamento horizontal
    # e procurado, o vertical ja veio da linha do pe
    d = 4
    A = ref[::d, ::d].astype(np.int32)
    B = outro[::d, ::d].astype(np.int32)
    dyr = int(round(dy / float(d)))
    if dyr > 0:
        B = np.vstack([B[dyr:], np.zeros((dyr, B.shape[1]), np.int32)])
    elif dyr < 0:
        B = np.vstack([np.zeros((-dyr, B.shape[1]), np.int32), B[:dyr]])
    h = min(A.shape[0], B.shape[0])
    A = A[:h]
    B = B[:h]
    wa, wb = A.shape[1], B.shape[1]
    melhor = (-1, 0)
    for dx in range(-wb + 1, wa):
        a0 = max(0, dx)
        a1 = min(wa, dx + wb)
        if a1 <= a0:
            continue
        s = int((A[:, a0:a1] & B[:, a0 - dx:a1 - dx]).sum())
        if s > melhor[0]:
            melhor = (s, dx)
    return melhor[1] * d


def reduzir(canvas, w, h):
    arr = canvas.astype(np.float32)
    a = arr[:, :, 3] / 255.0
    canais = []
    for c in range(3):
        pm = Image.fromarray(arr[:, :, c] * a, "F").resize((w, h), Image.LANCZOS)
        canais.append(np.asarray(pm))
    al = np.asarray(Image.fromarray(arr[:, :, 3], "F").resize((w, h), Image.LANCZOS))
    al = np.clip(al, 0.0, 255.0)
    fr = np.maximum(al / 255.0, 1e-4)
    out = np.zeros((h, w, 4), np.uint8)
    for c in range(3):
        out[:, :, c] = np.clip(canais[c] / fr, 0, 255).astype(np.uint8)
    cheio = al >= LIMIAR
    out[:, :, 3] = np.where(cheio, 255, 0).astype(np.uint8)
    out[~cheio, :3] = 0
    return out


def main():
    manifesto = json.load(io.open(os.path.join(ORIGEM, "manifesto.json"), encoding="utf-8"))
    assert len(manifesto) == 16, len(manifesto)
    os.makedirs(SAIDA, exist_ok=True)
    medidas = {}
    linhas_prancha = []

    for item in manifesto:
        arquivo = os.path.join(ORIGEM, item["file"])
        nome = os.path.basename(item["file"])[3:-4]
        assert nome in PORTE, nome
        im = Image.open(arquivo).convert("RGBA")
        px = np.asarray(im)
        m = px[:, :, 3] >= LIMIAR
        bl = blocos_de_poses(m)
        assert len(bl) == POSES, (nome, bl)

        regioes = []
        for a, b in bl:
            sub = np.zeros_like(m)
            sub[:, a:b + 1] = m[:, a:b + 1]
            regioes.append((a, b, sub))

        a0, b0, m0 = regioes[0]
        pe0 = linha_do_pe(m0)
        x0, y0, x1, y1 = caixa(m0)
        medida = max(y1 - y0 + 1, 0.7 * (x1 - x0 + 1))
        escala = MEDIDA_ALVO[PORTE[nome]] / float(medida)

        # deslocamento de cada pose, em coordenadas da pose 0 (sheet -> referencia)
        desloc = [(0, 0)]
        ref = m0[:, a0:b0 + 1]
        for a, b, sub in regioes[1:]:
            dy = linha_do_pe(sub) - pe0
            dx = melhor_dx(ref, sub[:, a:b + 1], dy)
            # pixel (x, y) da folha vai para (x - a + a0 + dx, y - dy)
            desloc.append((a0 + dx - a, -dy))

        caixas = []
        for (a, b, sub), (ox, oy) in zip(regioes, desloc):
            cx0, cy0, cx1, cy1 = caixa(sub)
            caixas.append((cx0 + ox, cy0 + oy, cx1 + ox, cy1 + oy))
        esq = min(c[0] for c in caixas) - MARGEM
        topo = min(c[1] for c in caixas) - MARGEM
        dir_ = max(c[2] for c in caixas) + MARGEM
        base = max(max(c[3] for c in caixas), pe0) + MARGEM
        W = dir_ - esq + 1
        H = base - topo + 1

        wout = max(8, int(round(W * escala)))
        hout = max(8, int(round(H * escala)))
        chao = int(round((base - pe0) * escala))

        imgs = []
        for (a, b, sub), (ox, oy) in zip(regioes, desloc):
            canvas = np.zeros((H, W, 4), np.uint8)
            ys, xs = np.nonzero(sub)
            dx_ = xs + ox - esq
            dy_ = ys + oy - topo
            ok = (dx_ >= 0) & (dx_ < W) & (dy_ >= 0) & (dy_ < H)
            canvas[dy_[ok], dx_[ok]] = px[ys[ok], xs[ok]]
            out = reduzir(canvas, wout, hout)
            imgs.append(out)

        for i, out in enumerate(imgs):
            Image.fromarray(out, "RGBA").save(os.path.join(SAIDA, "%s_%d.png" % (nome, i)))
        medidas[nome] = {"largura": wout, "altura": hout, "chao": chao, "porte": PORTE[nome],
                         "skill": item["skill"], "nome": item["name"]}
        linhas_prancha.append((nome, imgs, chao))
        print("%-11s blocos %s escala %.3f -> %dx%d chao %d" % (nome, bl, escala, wout, hout, chao))

    # --- medidas geradas para o Godot ---
    L = [
        "## GERADO por tools/corta_invocacoes.py. Nao editar a mao: rode o script de novo.",
        "##",
        "## Tamanho de cada recorte e a linha do CHAO (pixels contados de baixo), que e",
        "## onde o pe da criatura encosta. `InvocacaoCena` usa o chao para a placa",
        "## nascer com o pe no tile, como os herois.",
        "class_name InvocacoesMedidas",
        "extends RefCounted",
        "",
        "const MEDIDAS := {",
    ]
    for item in manifesto:
        nome = os.path.basename(item["file"])[3:-4]
        md = medidas[nome]
        L.append(TAB + '"%s": {"largura": %d, "altura": %d, "chao": %d, "porte": "%s"},' % (
            nome, md["largura"], md["altura"], md["chao"], md["porte"]))
    L.append("}")
    L.append("")
    io.open(MEDIDAS_GD, "w", encoding="utf-8", newline="\n").write("\n".join(L))

    # --- prancha de conferencia: tres poses, linha do chao e a altura de um heroi ---
    larg = max(sum(o.shape[1] for o in imgs) + 40 * 4 for _, imgs, _ in linhas_prancha)
    alt = sum(imgs[0].shape[0] + 30 for _, imgs, _ in linhas_prancha)
    pr = Image.new("RGBA", (larg, alt), (58, 78, 58, 255))
    dr = ImageDraw.Draw(pr)
    y = 0
    for nome, imgs, chao in linhas_prancha:
        h = imgs[0].shape[0]
        dr.text((4, y + 2), nome, fill=(255, 240, 120, 255))
        x = 40
        chao_y = y + 20 + h - chao
        dr.rectangle([8, chao_y - 112, 16, chao_y], fill=(90, 150, 255, 255))
        for o in imgs:
            pr.alpha_composite(Image.fromarray(o, "RGBA"), (x, y + 20))
            x += o.shape[1] + 40
        dr.line([(24, chao_y), (larg - 4, chao_y)], fill=(255, 70, 70, 255))
        y += h + 30
    os.makedirs(os.path.dirname(PRANCHA), exist_ok=True)
    pr.save(PRANCHA)
    print("gravado:", SAIDA, MEDIDAS_GD, PRANCHA)


if __name__ == "__main__":
    main()
