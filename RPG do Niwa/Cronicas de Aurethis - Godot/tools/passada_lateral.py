# -*- coding: utf-8 -*-
"""Refaz a caminhada LATERAL de um herói com um quadro de passagem de verdade.

Queixa do cliente (18/09/2026): de lado, os personagens "ainda estão se
movendo pulando sem mexer de fato os pés". Medido no Niwa: os quatro quadros de
perfil da folha (`niwa-andar-v1.png`, linha da direita) são quatro passadas
ABERTAS — a distância entre a ponta de um pé e o calcanhar do outro vai de 125
a 134 px nos quatro. Não existe o quadro em que as pernas se cruzam. Com as
pernas paradas abertas, o que se vê andando é o corpo subindo e descendo no
arco do passo: um boneco pulando de casa em casa.

O conserto monta o ciclo que a caminhada precisa, na ordem que o jogo toca
(`ArteImportada.COLUNA_DA_CAMINHADA`):

    coluna 0  contato A   — a passada mais aberta da folha
    coluna 1  passagem    — pernas cruzando embaixo do quadril
    coluna 2  contato B   — a outra passada aberta
    coluna 3  passagem    — de novo cruzando

A passagem é feita a partir do contato: da linha do quadril para baixo, a
perna de trás anda para a frente e a da frente anda para trás, cada linha tanto
mais quanto mais perto do chão. É a mesma conta de `ArteImportada._passada`,
só que no sentido de FECHAR a passada em vez de abrir, e feita uma vez aqui em
vez de a cada quadro no jogo. O tronco não é tocado.

    python tools/passada_lateral.py niwa_final            # prévia, não grava
    python tools/passada_lateral.py niwa_final --gravar   # grava 208..211 (com cópia)
"""

import argparse
import os
import shutil
import sys

import numpy as np
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "art", "importado")
CAPTURAS = os.path.join(RAIZ, "capturas", "passada_lateral")
PERFIL = [208, 209, 210, 211]          # 200 + linha 2 * 4 + coluna

## Onde a passagem começa a mexer, em fração da altura do herói a partir do pé.
##
## NÃO é o comprimento da perna. A primeira versão usava 0,38 (o quadril) e a
## ampliação mostrou o defeito: no Niwa o haori desce até perto do joelho, e
## deslocar linha a linha a parte de baixo do haori rasgava a barra laranja em
## degraus. O que pode se mover é o que está ABAIXO da barra da roupa — no Niwa,
## calça e pé, os últimos 41 px (0,19 da altura). Herói de roupa curta pode
## subir este número por `--perna`.
PERNA = 0.19
## Com `PERNA_AUTO` a linha sai do desenho (`onde_a_perna_comeca`) e `PERNA` só
## vale quando a medida falha.
PERNA_AUTO = True

## Quem tem arma descendo até o chão NA FRENTE do corpo: a lança do Ronin cruza
## a faixa dos pés, e deslocar a metade da frente entortava a ponta dela. Nele a
## metade da frente fica parada e SÓ a perna de trás anda — o que também é uma
## passagem: a perna de lá passa por trás da de apoio.
SO_TRAS = {"ronin_hd_v2"}

## Quem este método NÃO consegue consertar, e fica com a folha como está.
##
## O MV tem capa e saiote de placas até o joelho, e a espada descendo na frente.
## Foram três tentativas (faixa da coxa, só a bota com a capa protegida, bota
## deslizando inteira) e as três estragaram o desenho: a placa borrava, a bota
## esticava como borracha ou sobrava um pedaço solto no ar. Precisa de quadro
## de passagem DESENHADO — pedido ao Codex em `CODEX_PEDIDO_PASSAGEM_LATERAL_MV.md`.
FICA_COMO_ESTA = {"mv_final"}
ARQUETIPO = ""
## Quanto da abertura a passagem fecha. Em 1.0 os dois pés ficariam no mesmo
## lugar — o que não acontece: na passagem o pé que vai à frente já passou um
## pouco do outro. 0.80 deixa o pé da frente meio pé adiante.
FECHA = 0.80


def _abrir(caminho):
    return np.array(Image.open(caminho).convert("RGBA"))


def _corridas(linha, minimo=3):
    """Quantos trechos opacos (de pelo menos `minimo` px) há nesta linha."""
    n, corre = 0, 0
    for v in linha:
        if v:
            corre += 1
        else:
            if corre >= minimo:
                n += 1
            corre = 0
    return n + (1 if corre >= minimo else 0)


def onde_a_perna_comeca(a):
    """A linha acima da qual NADA pode ser mexido, achada no desenho.

    Subindo do pé, as duas pernas aparecem como dois trechos separados; onde
    elas viram um só é a virilha (calça) ou a barra da roupa (quimono, túnica,
    capa). Mexer acima disso rasga a roupa — foi o defeito da primeira prévia do
    Niwa, com a barra laranja do haori em degraus. Um número fixo não serve para
    os dezesseis: o haori do Niwa desce até perto do joelho, a calça do Léo não.
    """
    op = a[..., 3] > 127
    linhas = np.where(op.any(1))[0]
    topo, pe = int(linhas.min()), int(linhas.max())
    altura = pe - topo + 1
    xs = np.where(op[pe - 11:pe + 1].any(0))[0]
    x0, x1 = int(xs.min()), int(xs.max()) + 1       # só a faixa dos pés: a bainha e a capa ficam fora
    juntas = 0
    y = pe - int(0.06 * altura)                       # acima do pé, onde as duas pernas já se separam
    separou = False
    while y > pe - 0.45 * altura:
        n = _corridas(op[y, x0:x1])
        if n >= 2:
            separou, juntas = True, 0
        elif separou:
            juntas += 1
            if juntas >= 3:
                return y + 3
        y -= 1
    return int(round(pe - PERNA * altura))


def _medidas(a):
    """Topo, pé, quadril e o eixo do quadril desta célula."""
    op = a[..., 3] > 127
    linhas = np.where(op.any(1))[0]
    topo, pe = int(linhas.min()), int(linhas.max())
    if PERNA_AUTO:
        quadril = onde_a_perna_comeca(a)
    else:
        quadril = int(round(pe - PERNA * (pe - topo + 1)))
    ## O eixo é o meio das pernas na altura do joelho, e não o meio do corpo:
    ## a bainha da espada sai para trás e puxaria o meio do corpo para ela.
    joelho = int(round((quadril + pe) / 2))
    xs = np.where(op[joelho - 3:joelho + 4].any(0))[0]
    eixo = (xs.min() + xs.max()) / 2.0
    return topo, pe, quadril, eixo


def abertura(a):
    """Distância entre a ponta de um pé e o calcanhar do outro, nas 12 linhas de baixo."""
    op = a[..., 3] > 127
    pe = int(np.where(op.any(1))[0].max())
    xs = np.where(op[pe - 11:pe + 1].any(0))[0]
    return int(xs.max() - xs.min() + 1) if len(xs) else 0


def passagem(a, fecha=FECHA):
    """O quadro de passagem feito a partir de um contato."""
    topo, pe, quadril, eixo = _medidas(a)
    op = a[..., 3] > 127
    xs = np.where(op[pe - 11:pe + 1].any(0))[0]
    tras, frente = xs.min(), xs.max()          # de perfil o herói olha para a DIREITA
    pe_larg = 0.30 * (frente - tras)            # quanto de chão um pé ocupa, de calcanhar à ponta
    ## Quanto cada perna anda na linha do chão para as duas se cruzarem.
    anda_tras = max(0.0, (eixo - tras) - pe_larg * 0.5) * fecha
    anda_frente = max(0.0, (frente - eixo) - pe_larg * 0.5) * fecha
    if ARQUETIPO in SO_TRAS:
        anda_tras, anda_frente = (anda_tras + anda_frente) * 0.75, 0.0
    saida = a.copy()
    saida[quadril:] = 0
    for y in range(quadril, a.shape[0]):
        if y > pe:
            break
        t = (y - quadril) / float(max(1, pe - quadril))
        linha = a[y]
        corte = int(round(eixo))
        tras_l = linha.copy()
        tras_l[corte:] = 0
        frente_l = linha.copy()
        frente_l[:corte] = 0
        ## A de trás primeiro e a da frente por cima: é a perna de cá que cobre
        ## a de lá quando as duas se cruzam.
        for parte, dx in ((tras_l, int(round(anda_tras * t))),
                          (frente_l, -int(round(anda_frente * t)))):
            opaca = parte[:, 3] > 127
            idx = np.where(opaca)[0]
            if not len(idx):
                continue
            dest = idx + dx
            ok = (dest >= 0) & (dest < a.shape[1])
            saida[y, dest[ok]] = parte[idx[ok]]
    return saida


def ciclo(arq, fonte=PASTA):
    """Os quatro quadros novos: contato A, passagem, contato B, passagem."""
    quadros = {c: _abrir(os.path.join(fonte, "%s_%d.png" % (arq, c))) for c in PERFIL}
    ## Os dois contatos são as duas passadas MAIS abertas da folha, na ordem
    ## em que aparecem nela, para o contato A e o B continuarem sendo pernas
    ## trocadas (a folha alterna o pé da frente de um quadro para o outro).
    por_abertura = sorted(PERFIL, key=lambda c: -abertura(quadros[c]))
    a, b = sorted(por_abertura[:2])
    return [quadros[a], passagem(quadros[a]), quadros[b], passagem(quadros[b])], (a, b)


def previa(arq, novos, antigos, destino):
    """Folha lado a lado (antes em cima, depois embaixo) e o GIF do ciclo novo."""
    os.makedirs(destino, exist_ok=True)
    folha = Image.new("RGBA", (256 * 4, 320 * 2), (247, 247, 250, 255))
    for i, q in enumerate(antigos):
        folha.alpha_composite(Image.fromarray(q), (256 * i, 0))
    for i, q in enumerate(novos):
        folha.alpha_composite(Image.fromarray(q), (256 * i, 320))
    folha.convert("RGB").save(os.path.join(destino, "%s_antes_depois.png" % arq))
    for nome, qs in (("depois", novos), ("antes", antigos)):
        imgs = []
        for q in qs:
            fundo = Image.new("RGB", (256, 320), (247, 247, 250))
            im = Image.fromarray(q)
            fundo.paste(im, (0, 0), im)
            imgs.append(fundo.crop((24, 60, 232, 312)))
        imgs[0].save(os.path.join(destino, "%s_%s.gif" % (arq, nome)), save_all=True,
                     append_images=imgs[1:], duration=130, loop=0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("arquetipo")
    ap.add_argument("--gravar", action="store_true")
    ap.add_argument("--perna", type=float, default=None,
                    help="fração fixa da altura (desliga a medida automática)")
    args = ap.parse_args()
    if args.perna is not None:
        globals()["PERNA"] = args.perna
        globals()["PERNA_AUTO"] = False
    arq = args.arquetipo
    globals()["ARQUETIPO"] = arq
    if arq in FICA_COMO_ESTA:
        print("%s fica com a folha como está (ver FICA_COMO_ESTA)" % arq)
        return 0
    ## Sempre a partir da folha ORIGINAL: se já existe cópia de segurança, é ela
    ## a fonte. Refazer por cima do quadro já refeito fecharia a passada duas
    ## vezes e juntaria os pés que o contato precisa manter abertos.
    copia = os.path.join(RAIZ, "art", "importado_backup_passada_lateral_20260918")
    fonte = copia if os.path.exists(os.path.join(copia, "%s_208.png" % arq)) else PASTA
    antigos = [_abrir(os.path.join(fonte, "%s_%d.png" % (arq, c))) for c in PERFIL]
    novos, (a, b) = ciclo(arq, fonte)
    print("contatos: %d e %d" % (a, b))
    q = _abrir(os.path.join(fonte, "%s_%d.png" % (arq, a)))
    op = q[..., 3] > 127
    ys = np.where(op.any(1))[0]
    print("mexe da linha %d para baixo (%.2f da altura)" % (
        _medidas(q)[2], (ys.max() - _medidas(q)[2]) / float(ys.max() - ys.min() + 1)))
    print("abertura antes:  " + "  ".join("%d" % abertura(q) for q in antigos))
    print("abertura depois: " + "  ".join("%d" % abertura(q) for q in novos))
    previa(arq, novos, antigos, CAPTURAS)
    if args.gravar:
        os.makedirs(copia, exist_ok=True)
        for c in PERFIL:
            origem = os.path.join(PASTA, "%s_%d.png" % (arq, c))
            if not os.path.exists(os.path.join(copia, os.path.basename(origem))):
                shutil.copy2(origem, copia)
        for c, q in zip(PERFIL, novos):
            Image.fromarray(q).save(os.path.join(PASTA, "%s_%d.png" % (arq, c)))
        print("gravado; cópia em", copia)
    return 0


if __name__ == "__main__":
    sys.exit(main())
