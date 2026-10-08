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

import numpy as np
from PIL import Image

import bicho_corpos as b1
import bicho_corpos2 as b2
from bicho_especies import ESPECIES, INIMIGOS
from bicho_pincel import (ALT, ALTURA_MAXIMA, CHAO, ESTATURA_HEROI, LARG,
                          PASSADA_PADRAO)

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

## Os planos que ANDAM com perna, e por isso leem `esp["passada"]`.
##
## Os outros cinco — alado, serpente, amorfo, peixe e larva — não têm coxa nem
## joelho na montagem, e um valor de passada numa ficha dessas seria enfeite
## que ninguém lê.
##
## O FUNGO ESTÁ AQUI, e quase não esteve: eu agrupei ele com os sem-perna
## porque medi "lê a chave?" e a resposta era não. A pergunta que decidia era
## "DEVERIA ler?", que é anatomia e não código — e o plano tem `# perninhas`
## escrito nele, com a perna balançando por cosseno. Medir a pergunta errada
## responde certo e decide errado.
## Quantas espécies o gerador deve ter.
## **50 originais + 10 do Lote A + 10 do Lote B + 3 fungicas = 73.**
##
## O número sobe pela CONTAGEM DO LOTE, lida da especificação, e nunca para
## apagar vermelho. A diferença entre as duas coisas é toda: subir porque o
## lote tem dez é conferência; subir porque a cobrança reclamou é consertar o
## teste para o lado errado, e de fora as duas se parecem.
##
## E a cobrança é IGUALDADE, não "maior ou igual": igualdade pega espécie que
## sumiu E espécie que entrou sem ninguém pedir; `>=` só pegaria a primeira.
ESPERADAS = 73

ANDAM = ("bipede", "quadrupede", "colosso", "fungo")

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


## O ciclo de OITO quadros (22/09/2026), na numeração de
## `ArteImportada.celula_do_ciclo`: 300 + linha*8 + n para andar, 340 + linha*8
## + n para correr, e 380 + linha para o freio. A ordem é a do pedido:
## contato → recuo → passagem → elevação, uma perna e depois a outra — com a
## fase em cosseno, n/8 cai exatamente nessas quatro poses duas vezes.
## Os quatro quadros antigos (200..215) continuam: são os pares deste ciclo, e
## quem ainda lê a numeração velha não perde nada.
QUADROS_8 = [n / 8.0 for n in range(8)]
BASE_ANDAR_8, BASE_CORRER_8, BASE_FREIO = 300, 340, 380
## O freio é o pé de trás CHEGANDO: entre o recuo e a passagem, com a passada
## pela metade — o corpo já parou de ir, a perna ainda não.
FASE_DO_FREIO = 0.20


def celula_do_ciclo(base, vista, n):
    return base + LINHA_DA_VISTA[vista] * 8 + n


def _pedidos_do_ciclo(esp):
    """(célula, espécie, pose, vista, fase) de andar, correr e frear."""
    correndo = dict(esp, correr=True)
    ## O freio e meia passada — metade da passada DO PLANO, e nao metade de um
    ## 0,6 que valia para todos. Enquanto o colosso ignorava a chave isso nao
    ## aparecia; no dia em que ele passou a ler, o freio dele saiu de 0,38
    ## para 0,30 e tres celulas de cada colosso mudaram sem ninguem pedir.
    padrao = PASSADA_PADRAO.get(esp["plano"], 0.6)
    freando = dict(esp, passada=esp.get("passada", padrao) * 0.5)
    saida = []
    for vista in LINHA_DA_VISTA:
        for n, fase in enumerate(QUADROS_8):
            saida.append((celula_do_ciclo(BASE_ANDAR_8, vista, n), esp, "andar", vista, fase))
            saida.append((celula_do_ciclo(BASE_CORRER_8, vista, n), correndo, "andar", vista, fase))
        saida.append((BASE_FREIO + LINHA_DA_VISTA[vista], freando, "andar", vista, FASE_DO_FREIO))
    return saida


def desenhar(nome, esp, indice, pose, vista, fase):
    plano = PLANOS[esp["plano"]]
    return plano(esp, pose, vista, fase).desenhar(esp.get("contorno"))


## A meia largura que cabe numa célula de 256: 128 de cada lado do eixo, menos
## dois pixels de respiro para o contorno não encostar na moldura.
MEIA_LARGURA_MAXIMA = 126.0


def largura_da_celula(meia):
    """A célula mais estreita (múltiplo de 32, mínimo 256) onde o bicho cabe.

    Primeiro tentei REDUZIR a espécie até caber em 256, e o pedido do cliente
    foi junto: a wyrm ancestral caiu de 1,34 para 0,95 herói e a estrige para
    0,39 — os monstros que ele queria maiores viraram os menores. A placa do
    jogo tira a escala da ALTURA da célula (`UnitSprite3D.escala_da_placa`), então
    alargar a célula não muda o tamanho do bicho: só para de cortar.
    """
    if meia <= MEIA_LARGURA_MAXIMA:
        return LARG
    return min(2 * LARG, int(-(-(2 * (meia + 2)) // 32)) * 32)


def _todas(esp):
    saida, maior = {}, 0.0
    pedidos = [(i, p, v, f) for i, p, v, f in CELULAS_POSE]
    for vista in LINHA_DA_VISTA:
        for coluna, fase in enumerate(QUADROS):
            pedidos.append((celula_da_caminhada(vista, coluna), "andar", vista, fase))
    pedidos = [(i, esp, p, v, f) for i, p, v, f in pedidos] + _pedidos_do_ciclo(esp)
    for indice, e, pose, vista, fase in pedidos:
        cena = PLANOS[e["plano"]](e, pose, vista, fase)
        cena.desenhar(e.get("contorno"))
        saida[indice] = cena.larga
        maior = max(maior, cena.meia_largura)
    return saida, maior


def celulas_de(nome, esp):
    """Todas as células desta espécie: {indice: imagem}.

    Uma largura só para as 72 células: se cada quadro tivesse a sua, o eixo do
    corpo continuaria no meio, mas a folha deixaria de ser uma folha.
    """
    largas, maior = _todas(esp)
    w = largura_da_celula(maior)
    x0 = (2 * LARG - w) // 2
    return {i: img.crop((x0, 0, x0 + w, ALT)) for i, img in largas.items()}


def medir(img):
    """Altura desenhada, linha do pé e se o desenho encostou no teto."""
    caixa = img.getbbox()
    if caixa is None:
        return 0, 0, False
    return caixa[3] - caixa[1], caixa[3], caixa[1] <= 0


def gravar(nome, esp, relatorio):
    os.makedirs(PASTA, exist_ok=True)
    celulas = celulas_de(nome, esp)
    for indice, img in celulas.items():
        img.save(os.path.join(PASTA, "%s_%d.png" % (nome, indice)))
    alt, pe, cortado = medir(celulas[2])
    relatorio.append((nome, esp["plano"], alt, alt / ESTATURA_HEROI, pe,
                      len(celulas), cortado))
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
    imgs = [_celula_gravada(nome, 2) for nome in nomes]
    ## Uma escala só para todas (a da célula de 256 em 160), e o ladrilho na
    ## largura da célula MAIS larga: bicho de célula larga aparece inteiro e no
    ## mesmo tamanho dos outros, e não espremido para caber.
    k = 160.0 / LARG
    larg = int(max(im.width for im in imgs) * k)
    alt = int(ALT * k)
    folha = Image.new("RGBA", (larg * colunas, alt * linhas), (247, 247, 250, 255))
    for i, img in enumerate(imgs):
        img = img.resize((int(img.width * k), alt), Image.LANCZOS)
        folha.alpha_composite(img, (larg * (i % colunas) + (larg - img.width) // 2,
                                    alt * (i // colunas)))
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    folha.convert("RGB").save(destino)
    return destino


def _celula_gravada(nome, indice):
    """A célula que o JOGO vai ler. A folha de contato e a escala saem do disco,
    e não de um desenho refeito na hora: desenhar de novo pulava o encaixe na
    largura, e a escala de 17/09 mostrava bichos que o jogo já não tinha."""
    caminho = os.path.join(PASTA, "%s_%d.png" % (nome, indice))
    if os.path.exists(caminho):
        return Image.open(caminho).convert("RGBA")
    return celulas_de(nome, ESPECIES[nome])[indice]


## A fila da comparação de tamanho: do menor ao maior, com um herói no meio.
FILA_DA_ESCALA = [
    "bicho_larva_de_casca", "bicho_filhote_faminto", "bicho_vespa_batedora",
    "bicho_lobo_nevoa", "bicho_chapeu_cinzento", "bicho_geleiforme", "HEROI",
    "bicho_afogado_coral", "bicho_ossada_armada", "bicho_rompe_cais",
    "bicho_fera_mare_ancestral", "bicho_colosso_ancestral", "bicho_wyrm_ancestral"]


def escala(destino):
    """Bichos ao lado de um herói, no mesmo chão e na mesma escala do jogo."""
    from PIL import ImageDraw
    larg = 176
    folha = Image.new("RGBA", (larg * len(FILA_DA_ESCALA), 330), (250, 250, 252, 255))
    ImageDraw.Draw(folha).line([(0, CHAO), (folha.width, CHAO)], fill=(210, 214, 222),
                               width=2)
    for i, nome in enumerate(FILA_DA_ESCALA):
        if nome == "HEROI":
            img = Image.open(os.path.join(RAIZ, "art", "importado",
                                          "ronin_hd_v2_202.png")).convert("RGBA")
        else:
            img = _celula_gravada(nome, 2)
        folha.alpha_composite(img, (larg * i - (img.width - larg) // 2, 0))
    folha.convert("RGB").save(destino)
    return destino


def gif(nome, destino, vista="perfil", correr=False):
    """O ciclo gravado da espécie (andar ou correr), para conferir a passada."""
    base = BASE_CORRER_8 if correr else BASE_ANDAR_8
    quadros = []
    for n in range(8):
        img = _celula_gravada(nome, celula_do_ciclo(base, vista, n))
        x0 = (img.width - 256) // 2
        quadros.append(img.crop((x0 + 40, 30, x0 + 216, 312)))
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
    ## O total sobe a cada lote de espécies novas. Ele existe para pegar
    ## espécie que SUMIU — arquivo meio gravado, bloco apagado sem querer —,
    ## e não para proibir espécie nova. 50 era o pedido original; o Lote A
    ## de 06/10/2026 trouxe as dez dos trechos IV e V.
    if len(ESPECIES) != ESPERADAS:
        erros.append("espécies: %d (esperadas %d)" % (len(ESPECIES), ESPERADAS))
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
        ## A estatura da espécie é a UNIDADE do desenho, não a altura dele: o
        ## plano alado usa metade da unidade, o serpente três quartos. Medir a
        ## unidade contra o teto da célula reprovava uma vespa-rainha que cabia
        ## com folga. Quem cobra o teto é o relatório de `main`, que mede o
        ## DESENHO (e é onde o corte apareceria).

    ## OS PLANOS QUE ANDAM TÊM DE LER A PASSADA DA FICHA (06/10/2026).
    ##
    ## O plano `colosso` tinha o ângulo da coxa cravado em 0,38 e nunca
    ## consultava `esp["passada"]`: declarar a passada de um colosso na tabela
    ## não fazia NADA, e o número ficava de enfeite — justamente o que o pedido
    ## de 05/10 evitou ao não declarar para amorfo, serpente e alado. Medido
    ## antes do conserto: injetando 0,28 no Colosso e no Guardião de Pedra, os
    ## oito quadros saíam idênticos, pé por pé.
    ##
    ## A cobrança desenha o MESMO bicho com duas passadas distantes e exige que
    ## o desenho mude. É pixel, e não leitura de código: um plano que lesse a
    ## chave e não a usasse passaria numa busca por texto e reprovaria aqui.
    for plano in ANDAM:
        exemplo = next((n for n, e in ESPECIES.items() if e["plano"] == plano), "")
        if not exemplo:
            erros.append("nenhuma espécie usa o plano %s, e ele anda" % plano)
            continue
        curta = desenhar(exemplo, dict(ESPECIES[exemplo], passada=0.28),
                         0, "andar", "perfil", 0.0)
        longa = desenhar(exemplo, dict(ESPECIES[exemplo], passada=0.80),
                         0, "andar", "perfil", 0.0)
        if curta.tobytes() == longa.tobytes():
            erros.append(
                "o plano %s não lê a passada da ficha: %s sai igual com 0,28 e 0,80"
                % (plano, exemplo))

        ## E O FREIO É METADE DA PASSADA DO PLANO, não metade de um número
        ## estrangeiro. Até 06/10 `_pedidos_do_ciclo` injetava 0,6 em todo
        ## plano: enquanto o colosso e o fungo ignoravam a chave isso não
        ## aparecia, e no dia em que passaram a ler, o freio dos dois saiu
        ## errado de uma vez. A cobrança desenha o quadro de freio da espécie
        ## e exige que ele case com meia passada DO PLANO e não com meia de
        ## 0,6 — em pixel, porque os dois números são próximos e um `==` de
        ## float não diria qual desenho saiu.
        certo = desenhar(exemplo, dict(ESPECIES[exemplo],
                                       passada=PASSADA_PADRAO[plano] * 0.5),
                         0, "andar", "perfil", FASE_DO_FREIO)
        saiu = desenhar(exemplo, _pedidos_do_ciclo(ESPECIES[exemplo])[-1][1],
                        0, "andar", "perfil", FASE_DO_FREIO)
        if certo.tobytes() != saiu.tobytes():
            erros.append(
                "o freio de %s (plano %s) não é meia passada do plano" % (exemplo, plano))
    return erros, usos, repetidas


## --- A LUZ DO BICHO DESENHADO ---------------------------------------------------
##
## Quanta luz o bicho devolve, medida no PNG GERADO e não no hexadecimal da ficha.
##
## Por que isto existe (06/10/2026): quem escolhe cor de espécie vinha medindo a
## distância entre valores de `corpo`. Só que `corpo` NÃO é o bicho. No plano
## bípede há chave separada para `cabeca`, `braco`, `perna`, `mao`, `pe`,
## `ombreira`, `bota` e `cinto`; no colosso idem; no fungo há `chapeu`, `talo`,
## `braco` e `pe`, e o chapéu é a massa que o olho vê. Nesses planos `corpo`
## pinta o tronco e mais nada. Em quadrúpede e serpente ele cobre quase tudo.
##
## Foi medido: oito cores de corpo trocadas de uma vez deslocaram a luz do bicho
## em +18,6, +21,9 e −16,1 nas duas quadrúpedes e na serpente, e em +3,3, −2,2,
## −2,5, +1,6 e **+0,1** nos bípedes e colossos. Os mesmos cinco que não mudaram
## de número são os cinco que continuaram se confundindo na folha em miniatura.
## A tabela de distância de `corpo` mede uma CHAVE; esta mede o BICHO.
##
## O QUE ELA NÃO MEDE, e vale mais que o que ela mede: a luz NÃO prevê se dois
## bichos se confundem. Medido na folha das 23 em 06/10/2026 — o Dorso de Gesso
## (202,6) e a Garganta de Duna (178,8) estão 23,8 apart e são o par que o olho
## NÃO separa; a Garganta (178,8) e o Vidro Chorado (179,2) estão a 0,4 e se
## separam na hora, porque um é um colosso e o outro é uma bolha com bico.
## Confusão é SILHUETA primeiro, cor depois: luz próxima só pesa dentro da
## mesma forma. Comparar a luz entre planos diferentes aponta pares que ninguém
## confunde e cala sobre os que todo mundo confunde. **Use dentro do mesmo
## plano.**
##
## A conta é a luminância de Rec. 709 (0,2126 R + 0,7152 G + 0,0722 B) sobre os
## pixels opacos da célula de parado de frente — o alfa recorta a silhueta, então
## o fundo não entra na média.
def luz_do_bicho(nome, celula=0):
    """(luz média, desvio dentro da silhueta, pixels opacos), ou None."""
    caminho = os.path.join(PASTA, "%s_%d.png" % (nome, celula))
    if not os.path.exists(caminho):
        return None
    img = Image.open(caminho).convert("RGBA")
    a = np.asarray(img, dtype=float)
    opaco = a[..., 3] > 127
    if not opaco.any():
        return None
    v = a[..., :3][opaco]
    luz = 0.2126 * v[:, 0] + 0.7152 * v[:, 1] + 0.0722 * v[:, 2]
    ## O DESVIO vai junto com a média de propósito. Dois bichos de média igual
    ## podem ser um uniforme e um com quebra forte — e foi medido hoje que o que
    ## separa em miniatura é a QUEBRA, não a média: o Lanceiro se separou pelo
    ## peitoral claro e o Fundidor pela cabeça escura, com o corpo igual.
    return luz.mean(), luz.std(), int(opaco.sum())


def relatorio_da_luz(so=""):
    """A luz de cada bicho, do mais escuro ao mais claro, com os vizinhos juntos."""
    linhas = []
    for nome in sorted(ESPECIES):
        if so and nome != so:
            continue
        r = luz_do_bicho(nome)
        if r is None:
            print("  %-26s SEM PNG (gere antes)" % nome)
            continue
        linhas.append((r[0], nome, ESPECIES[nome]["plano"], r[1]))
    linhas.sort()
    print("%-26s %-11s %8s %8s %s"
          % ("espécie", "plano", "luz", "quebra", "para o vizinho"))
    for i, (luz, nome, plano, quebra) in enumerate(linhas):
        perto = ""
        if i:
            d = luz - linhas[i - 1][0]
            perto = "%+5.1f de %s" % (d, linhas[i - 1][1].replace("bicho_", ""))
        print("%-26s %-11s %8.1f %8.1f  %s"
              % (nome.replace("bicho_", ""), plano, luz, quebra, perto))
    return linhas


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so", default="", help="gera uma espécie só")
    ap.add_argument("--folha", action="store_true", help="só a folha de contato")
    ap.add_argument("--gif", default="", help="gif da caminhada de uma espécie")
    ap.add_argument("--conferir", action="store_true", help="só as contas")
    ap.add_argument("--luz", action="store_true",
                    help="a luminância do bicho DESENHADO, do PNG gerado")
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

    if args.luz:
        relatorio_da_luz(args.so)
        return 0
    if args.gif:
        print(gif(args.gif, os.path.join(CAPTURAS, "%s.gif" % args.gif)))
        return 0
    if args.folha:
        print(folha_de_contato(os.path.join(CAPTURAS, "bestiario.png")))
        print(escala(os.path.join(CAPTURAS, "escala.png")))
        return 0

    nomes = [args.so] if args.so else sorted(ESPECIES)
    relatorio = []
    for i, nome in enumerate(nomes, 1):
        gravar(nome, ESPECIES[nome], relatorio)
        print("  [%2d/%2d] %s" % (i, len(nomes), nome))
    print()
    print("%-30s %-11s %6s %6s %5s %s" % ("espécie", "plano", "altura",
                                          "×herói", "pé", "células"))
    for nome, plano, alt, mult, pe, n, cortado in relatorio:
        aviso = ""
        if pe != CHAO:
            aviso += "  <-- pé fora da linha %d" % CHAO
        if cortado or alt > ALTURA_MAXIMA:
            aviso += "  <-- ENCOSTA NO TETO da célula"
        print("%-30s %-11s %6d %6.2f %5d %7d%s" % (nome, plano, alt, mult, pe, n, aviso))
    if not args.so:
        print()
        print(folha_de_contato(os.path.join(CAPTURAS, "bestiario.png")))
        print(escala(os.path.join(CAPTURAS, "escala.png")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
