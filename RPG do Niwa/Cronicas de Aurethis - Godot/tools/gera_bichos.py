# -*- coding: utf-8 -*-
"""Gera as folhas dos 50 inimigos comuns: 21 células HD por espécie.

    python tools/gera_bichos.py                 # todas as espécies
    python tools/gera_bichos.py --so bicho_lobo_nevoa
    python tools/gera_bichos.py --folha         # só a folha de contato
    python tools/gera_bichos.py --gif bicho_lobo_nevoa

As células saem em `art/bichos/<especie>_<n>.png`, no mesmo formato da arte
desenhada dos heróis (256×320, pé na linha 304, alfa binário), e nos mesmos
índices que `ArteImportada` espera:

    0 frente · 1 costas · 2 perfil · 3 perfil alternado
    4 guarda · 5 golpe · 6 dano · 7 derrota · 8 magia
    200..203 caminhada de frente · 208..211 de perfil · 212..215 de costas

Por que a pasta é `art/bichos/` e não `art/importado/`: `importado` é o recorte
das folhas que o CLIENTE e o Codex desenharam, e mil e cinquenta arquivos
gerados dentro dela apagariam essa distinção — no dia de refazer um recorte,
ninguém mais saberia o que veio de desenho e o que veio de código.
"""

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from PIL import Image

import bicho_corpos as b1
import bicho_corpos2 as b2
from bicho_especies import ESPECIES, INIMIGOS
from bicho_pincel import ALTURA_MAXIMA, CHAO, ESTATURA_HEROI

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "art", "bichos")
CAPTURAS = os.path.join(RAIZ, "capturas", "bichos")

PLANOS = {
    "bipede": b1.bipede,
    "quadrupede": b2.quadrupede,
    "alado": b2.alado,
    "serpente": b2.serpente,
    "amorfo": b2.amorfo,
    "fungo": b2.fungo,
    "peixe": b2.peixe,
    "larva": b2.larva,
    "colosso": b2.colosso,
}

## As nove células de pose. A vista de cada uma é a que o jogo pede: as cinco
## de combate (4 a 8) valem para as três direções, então são desenhadas de
## PERFIL, que é onde um golpe se lê — é a mesma escolha das folhas dos heróis.
CELULAS_POSE = [
    (0, "parado", "frente", 0.0),
    (1, "parado", "costas", 0.0),
    (2, "parado", "perfil", 0.0),
    (3, "andar", "perfil", 0.5),
    (4, "guarda", "perfil", 0.0),
    (5, "golpe", "perfil", 0.0),
    (6, "dano", "perfil", 0.0),
    (7, "derrota", "perfil", 0.0),
    (8, "magia", "perfil", 0.0),
]

## A caminhada: quatro quadros por direção, na numeração de
## `ArteImportada.celula_da_caminhada` (200 + linha*4 + coluna).
LINHA_DA_VISTA = {"frente": 0, "perfil": 2, "costas": 3}
QUADROS = [0.0, 0.25, 0.5, 0.75]


def celula_da_caminhada(vista, coluna):
    return 200 + LINHA_DA_VISTA[vista] * 4 + coluna


def desenhar(nome, esp, indice, pose, vista, fase):
    plano = PLANOS[esp["plano"]]
    return plano(esp, pose, vista, fase).desenhar(esp.get("contorno"))


def celulas_de(nome, esp):
    """Todas as células desta espécie: {indice: imagem}."""
    saida = {}
    for indice, pose, vista, fase in CELULAS_POSE:
        saida[indice] = desenhar(nome, esp, indice, pose, vista, fase)
    for vista in LINHA_DA_VISTA:
        for coluna, fase in enumerate(QUADROS):
            saida[celula_da_caminhada(vista, coluna)] = desenhar(
                nome, esp, 0, "andar", vista, fase)
    return saida


def medir(img):
    """Altura desenhada e linha do pé, para conferir estatura e ancoragem."""
    caixa = img.getbbox()
    if caixa is None:
        return 0, 0
    return caixa[3] - caixa[1], caixa[3]


def gravar(nome, esp, relatorio):
    os.makedirs(PASTA, exist_ok=True)
    celulas = celulas_de(nome, esp)
    for indice, img in celulas.items():
        img.save(os.path.join(PASTA, "%s_%d.png" % (nome, indice)))
    alt, pe = medir(celulas[2])
    relatorio.append((nome, esp["plano"], alt, alt / ESTATURA_HEROI, pe,
                      len(celulas)))
    return celulas


def folha_de_contato(destino, nomes=None, colunas=10):
    """Todas as espécies paradas de perfil, uma ao lado da outra.

    É a folha que pega o defeito que a pose isolada esconde — foi assim que
    apareceram o lobo-bassê e o colosso com um prato branco no peito.
    """
    nomes = nomes or sorted(ESPECIES)
    linhas = (len(nomes) + colunas - 1) // colunas
    ## A célula inteira reduzida, e não recortada: recortar escondia justamente
    ## quem passa do quadro (os colossos saíam sem cabeça na folha e inteiros no
    ## jogo, que é a folha de contato mentindo).
    larg, alt = 160, 200
    folha = Image.new("RGBA", (larg * colunas, alt * linhas), (247, 247, 250, 255))
    for i, nome in enumerate(nomes):
        esp = ESPECIES[nome]
        img = PLANOS[esp["plano"]](esp, "parado", "perfil", 0.0).desenhar(
            esp.get("contorno")).resize((larg, alt), Image.LANCZOS)
        folha.alpha_composite(img, (larg * (i % colunas), alt * (i // colunas)))
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    folha.convert("RGB").save(destino)
    return destino


def gif(nome, destino, vista="perfil"):
    """O ciclo de caminhada da espécie, para conferir a passada."""
    esp = ESPECIES[nome]
    quadros = [PLANOS[esp["plano"]](esp, "andar", vista, f).desenhar(
        esp.get("contorno")).crop((40, 30, 216, 312)) for f in
        [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875]]
    fundo = [Image.new("RGB", q.size, (247, 247, 250)) for q in quadros]
    for f, q in zip(fundo, quadros):
        f.paste(q, (0, 0), q)
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    fundo[0].save(destino, save_all=True, append_images=fundo[1:],
                  duration=110, loop=0)
    return destino


def conferir():
    """As regras que o pedido do cliente impõe, cobradas aqui e no teste.

    Duas contas e uma comparação: cinquenta espécies, cinquenta e dois inimigos
    comuns, e no máximo DOIS inimigos por espécie — com exatamente duas espécies
    no limite, que foi o que o cliente autorizou repetir.
    """
    erros = []
    if len(ESPECIES) != 50:
        erros.append("espécies: %d (o pedido é 50)" % len(ESPECIES))
    usos = {}
    for inimigo, arq in INIMIGOS.items():
        if arq not in ESPECIES:
            erros.append("%s aponta para espécie inexistente %s" % (inimigo, arq))
        usos.setdefault(arq, []).append(inimigo)
    repetidas = {a: v for a, v in usos.items() if len(v) > 1}
    for arq, quem in repetidas.items():
        if len(quem) > 2:
            erros.append("%s serve %d inimigos (o teto é 2)" % (arq, len(quem)))
    if len(repetidas) > 2:
        erros.append("%d espécies repetidas (o cliente autorizou 2)" % len(repetidas))
    sobrando = sorted(set(ESPECIES) - set(usos))
    if sobrando:
        erros.append("espécies sem inimigo: %s" % ", ".join(sobrando))
    for nome, esp in ESPECIES.items():
        if esp["plano"] not in PLANOS:
            erros.append("%s usa plano desconhecido %s" % (nome, esp["plano"]))
        if esp["altura"] > ALTURA_MAXIMA:
            erros.append("%s tem estatura %.0f px (o teto da célula é %.0f)"
                         % (nome, esp["altura"], ALTURA_MAXIMA))
    return erros, usos, repetidas


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so", default="", help="gera uma espécie só")
    ap.add_argument("--folha", action="store_true", help="só a folha de contato")
    ap.add_argument("--gif", default="", help="gif da caminhada de uma espécie")
    ap.add_argument("--conferir", action="store_true", help="só as contas")
    args = ap.parse_args()

    erros, usos, repetidas = conferir()
    for e in erros:
        print("ERRO:", e)
    print("espécies: %d · inimigos comuns atendidos: %d · repetidas: %s"
          % (len(ESPECIES), len(INIMIGOS),
             ", ".join(sorted(repetidas)) or "nenhuma"))
    if args.conferir:
        return 1 if erros else 0
    if erros:
        return 1

    if args.gif:
        print(gif(args.gif, os.path.join(CAPTURAS, "%s.gif" % args.gif)))
        return 0
    if args.folha:
        print(folha_de_contato(os.path.join(CAPTURAS, "bestiario.png")))
        return 0

    nomes = [args.so] if args.so else sorted(ESPECIES)
    relatorio = []
    for i, nome in enumerate(nomes, 1):
        gravar(nome, ESPECIES[nome], relatorio)
        print("  [%2d/%2d] %s" % (i, len(nomes), nome))
    print()
    print("%-30s %-11s %6s %6s %5s %s" % ("espécie", "plano", "altura",
                                          "×herói", "pé", "células"))
    for nome, plano, alt, mult, pe, n in relatorio:
        aviso = "" if pe == CHAO else "  <-- pé fora da linha %d" % CHAO
        print("%-30s %-11s %6d %6.2f %5d %7d%s" % (nome, plano, alt, mult, pe, n, aviso))
    if not args.so:
        print()
        print(folha_de_contato(os.path.join(CAPTURAS, "bestiario.png")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
