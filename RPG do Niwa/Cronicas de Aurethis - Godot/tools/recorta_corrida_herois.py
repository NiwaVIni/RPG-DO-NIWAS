"""Recorta as folhas de CORRIDA dos 16 (Codex, 23/09/2026).

    python tools/recorta_corrida_herois.py            # confere e grava
    python tools/recorta_corrida_herois.py --so niwa  # um herói
    python tools/recorta_corrida_herois.py --seco     # só mede, não grava

A entrega vem em `art/herois_movimento_aprovacao/09-22/<heroi>-correr-8q.png`:
atlas 2048x1280, oito colunas por quatro linhas (frente, perfil esquerdo,
perfil direito, costas), célula de 256x320, oito fases de corrida própria.

O que a folha entregue NÃO traz, e é o que esta ferramenta resolve — os três
foram MEDIDOS antes de mexer em qualquer coisa:

  estatura   o boneco da corrida vem ~40% maior que o da caminhada aprovada.
             Ligado assim, o herói CRESCE ao começar a correr. Aqui a folha
             inteira é reduzida por um fator só, de modo que o quadro mais alto
             da corrida iguale a estatura mediana da caminhada do próprio
             herói. Um fator só, e não um por quadro: a corrida se inclina, e
             igualar quadro a quadro tiraria justamente a inclinação.
  pé         vem na linha 319, a borda de baixo da célula, e variando de 265 a
             319 entre quadros. O jogo assenta o pé na linha 304.
  alfa       vem com mais de um milhão de pixels semitransparentes. A placa do
             campo usa recorte por alfa (`ALPHA_CUT_DISCARD`), onde meio-termo
             não existe: o alfa vira binário em 128, como no resto da arte.

A linha de perfil ESQUERDO não é gravada: o jogo espelha o perfil direito
(`ArteImportada.VISTA_DO_FACING`), e uma folha a mais só cria duas verdades
para a mesma pose.

Saída: `art/importado/<arquetipo>_<340 + linha*8 + n>.png`, a numeração de
`ArteImportada.celula_do_ciclo(true, vista, n)`.
"""
import argparse
import json
import os

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "art", "herois_movimento_aprovacao", "09-22")
DEST = os.path.join(RAIZ, "art", "importado")

## arquétipo do jogo -> nome do arquivo entregue.
HEROIS = {
    "bill_final": "bill", "bradesko_final": "bradesko",
    "gabideus_final": "gabideus", "juka_final": "juka",
    "kobbin_final": "kobbin", "leo_final": "leo",
    "lu_final": "lu", "lucca_invocador_v2": "lucca",
    "mv_final": "mv", "niwa_final": "niwa",
    "reger_final": "reger", "ronin_lancer_hd": "ronin", "ronin_hd_v2": "ronin",
    "thauan_final": "thauan", "tico_final": "tico",
    "alan_final": "alan", "mirim_alquimista": "mirim",
}

## Herói cuja folha de corrida NÃO é a mesma pessoa da caminhada (conferido a
## olho na folha `capturas/corrida/os_16_andar_vs_correr.png`, 23/09/2026, e o
## cliente decidiu não ligar assim). Até o Codex devolver a correção
## (`CODEX_PEDIDO_CORRIDA_V2.md`) eles correm com a folha de andar em cadência
## de corrida, que é o que o motor faz sozinho quando não existe folha própria.
##
##   niwa_final          rabo de cavalo virou cabelo solto; óculos redondos
##                       viraram óculos escuros
##   lucca_invocador_v2  perde o chapéu; o manto vermelho e dourado vira verde
##   leo_final           perde o escudo branco
##   ronin_hd_v2         ganha uma armadura prateada que ele não usa
##   mv_final            a capa azul vira cinza
PENDENTES = {"niwa_final", "lucca_invocador_v2", "leo_final",
             "ronin_hd_v2", "ronin_lancer_hd", "mv_final"}

LARG, ALT, CHAO = 256, 320, 304
PISO_ALFA = 128
BASE_CORRIDA = 340
QUADROS = 8
## linha na folha entregue -> linha da numeração do jogo. A 1 (perfil
## esquerdo) fica de fora de propósito.
LINHAS = {0: 0, 2: 2, 3: 3}
## Células da caminhada de onde sai a estatura já aprovada (perfil e frente).
CELULAS_DA_CAMINHADA = [200, 201, 202, 203, 208, 209, 210, 211]
## O Mirim tem folha completa: a caminhada dele são as células 100..103 e 108..111.
CELULAS_DO_MIRIM = [100, 101, 102, 103, 108, 109, 110, 111]


def caixa(img):
    """Caixa da figura com alfa já em binário."""
    return img.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0).getbbox()


def altura_da_caminhada(arq):
    """Mediana da altura desenhada nas células de caminhada deste herói."""
    celulas = CELULAS_DO_MIRIM if arq == "mirim_alquimista" else CELULAS_DA_CAMINHADA
    alturas = []
    for c in celulas:
        caminho = os.path.join(DEST, "%s_%d.png" % (arq, c))
        if not os.path.exists(caminho):
            continue
        b = caixa(Image.open(caminho).convert("RGBA"))
        if b:
            alturas.append(b[3] - b[1])
    if not alturas:
        return 0
    alturas.sort()
    return alturas[len(alturas) // 2]


def celulas_da_folha(folha):
    """{(linha, coluna): imagem} da folha entregue."""
    im = Image.open(folha).convert("RGBA")
    if im.size != (LARG * QUADROS, ALT * 4):
        raise SystemExit("%s: esperava %dx%d, veio %dx%d"
                         % (folha, LARG * QUADROS, ALT * 4, im.width, im.height))
    saida = {}
    for lin in LINHAS:
        for col in range(QUADROS):
            saida[(lin, col)] = im.crop((col * LARG, lin * ALT,
                                         (col + 1) * LARG, (lin + 1) * ALT))
    return saida


## Um caco menor que esta fração do corpo é resto da célula vizinha do atlas.
## Medido no Niwa: corpo de 17.800 px e cacos de 1 a 61 px, todos encostados na
## borda direita. Adereço de verdade (as cartas do Bradesko, os cristais do
## Bill) é uma ordem de grandeza maior — por isso a conta é relativa ao corpo,
## e não um número fixo, e o total limpo sai no relatório.
FRACAO_DO_CACO = 0.005


def sem_cacos(cel):
    """Tira os pedaços soltos pequenos. Devolve (célula, pixels limpos)."""
    import numpy as np

    a = np.array(cel)
    m = a[..., 3] >= PISO_ALFA
    if not m.any():
        return cel, 0
    ## Rotulagem por varredura: duas passadas com união de rótulos. Sem scipy
    ## no projeto, e uma busca em largura em Python custaria minutos por herói.
    rot = np.zeros(m.shape, np.int32)
    pai = [0]

    def raiz(x):
        while pai[x] != x:
            pai[x] = pai[pai[x]]
            x = pai[x]
        return x

    for y in range(m.shape[0]):
        for x in range(m.shape[1]):
            if not m[y, x]:
                continue
            cima = rot[y - 1, x] if y else 0
            esq = rot[y, x - 1] if x else 0
            if cima and esq:
                rot[y, x] = min(cima, esq)
                ra, rb = raiz(cima), raiz(esq)
                if ra != rb:
                    pai[max(ra, rb)] = min(ra, rb)
            elif cima or esq:
                rot[y, x] = cima or esq
            else:
                pai.append(len(pai))
                rot[y, x] = len(pai) - 1
    for i in range(len(pai)):
        pai[i] = raiz(i)
    plano = np.array(pai, np.int32)[rot]
    contagem = np.bincount(plano.ravel())
    contagem[0] = 0
    if contagem.size < 2:
        return cel, 0
    corpo = contagem.max()
    pequenos = np.isin(plano, np.nonzero(contagem < corpo * FRACAO_DO_CACO)[0])
    pequenos &= m
    limpos = int(pequenos.sum())
    if limpos:
        a[..., 3][pequenos] = 0
        return Image.fromarray(a), limpos
    return cel, 0


def assentar(cel, fator, dx):
    """Reduz, binariza o alfa, centra pelo eixo do ciclo e põe o pé em 304."""
    ## Binariza ANTES de reduzir, e de novo depois. A folha entregue tem um halo
    ## quase transparente em volta da figura; reduzindo primeiro, o halo cruza o
    ## limiar e vira pixel NOVO longe do corpo — o Léo saía 270 px de altura com
    ## alvo de 227, e apareciam cacos onde não havia desenho.
    limpa = cel.copy()
    limpa.putalpha(limpa.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    fig = limpa.resize((max(1, round(LARG * fator)), max(1, round(ALT * fator))),
                       Image.LANCZOS)
    fig.putalpha(fig.getchannel("A").point(lambda v: 255 if v >= PISO_ALFA else 0))
    b = fig.getbbox()
    if b is None:
        return Image.new("RGBA", (LARG, ALT), (0, 0, 0, 0))
    corte = fig.crop(b)
    fora = Image.new("RGBA", (LARG, ALT), (0, 0, 0, 0))
    ## dx é o MESMO em todos os quadros do herói: centrar quadro a quadro pela
    ## própria caixa apagaria o vaivém do corpo dentro do ciclo.
    x = round(b[0] * 1.0 + dx)
    fora.paste(corte, (x, CHAO - corte.height), corte)
    return fora


def processar(arq, nome, gravar, incluir_pendentes=False):
    folha = os.path.join(ORIGEM, "%s-correr-8q.png" % nome)
    if not os.path.exists(folha):
        return {"arquetipo": arq, "erro": "sem folha"}
    if arq in PENDENTES and not incluir_pendentes:
        return {"arquetipo": arq, "erro": "folha não é o mesmo personagem — ver PENDENTES"}
    celulas = celulas_da_folha(folha)
    limpos = 0
    for k in list(celulas):
        celulas[k], n = sem_cacos(celulas[k])
        limpos += n
    alvo = altura_da_caminhada(arq)
    if alvo <= 0:
        return {"arquetipo": arq, "erro": "sem caminhada para medir a estatura"}

    caixas = {k: caixa(v) for k, v in celulas.items()}
    alto = max(b[3] - b[1] for b in caixas.values() if b)
    fator = alvo / float(alto)
    ## O eixo do ciclo: média dos centros, para o grupo ficar no meio da célula
    ## sem perder a diferença de um quadro para o outro.
    centros = [((b[0] + b[2]) * 0.5) * fator for b in caixas.values() if b]
    dx = LARG * 0.5 - sum(centros) / len(centros)

    alturas, gravadas = [], 0
    for (lin, col), cel in sorted(celulas.items()):
        pronta = assentar(cel, fator, dx)
        b = pronta.getbbox()
        if b:
            alturas.append(b[3] - b[1])
        if gravar:
            indice = BASE_CORRIDA + LINHAS[lin] * QUADROS + col
            pronta.save(os.path.join(DEST, "%s_%d.png" % (arq, indice)))
            gravadas += 1
    return {"arquetipo": arq, "alvo": alvo, "antes": alto,
            "fator": round(fator, 3), "depois": (min(alturas), max(alturas)),
            "gravadas": gravadas, "cacos": limpos}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so", default="")
    ap.add_argument("--seco", action="store_true", help="mede sem gravar")
    ap.add_argument("--com-pendentes", action="store_true",
                    help="grava também os que trocam de roupa (ver PENDENTES)")
    args = ap.parse_args()

    registro = []
    for arq, nome in sorted(HEROIS.items()):
        if args.so and args.so not in (arq, nome):
            continue
        r = processar(arq, nome, not args.seco, args.com_pendentes)
        registro.append(r)
        if "erro" in r:
            print("%-22s ERRO: %s" % (arq, r["erro"]))
        else:
            print("%-22s estatura %3d · vinha %3d · fator %.3f · agora %d-%d "
                  "· %d células · %d px de caco"
                  % (arq, r["alvo"], r["antes"], r["fator"],
                     r["depois"][0], r["depois"][1], r["gravadas"], r["cacos"]))
    if not args.seco:
        with open(os.path.join(ORIGEM, "recorte-corrida.json"), "w", encoding="utf-8") as f:
            json.dump(registro, f, ensure_ascii=False, indent=2)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
