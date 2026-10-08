# -*- coding: utf-8 -*-
"""Os corpos: esqueleto, pose e carne de cada PLANO CORPORAL do bestiário.

Um plano é um jeito de montar bicho — bípede, quadrúpede, alado, serpente,
amorfo, fungo, peixe, larva, colosso. A espécie escolhe o plano e só ajusta
números (estatura, largura, cor, material, adereço); quem sabe onde fica o
joelho no terceiro quadro da caminhada de costas é o plano.

A régua é a PROPORÇÃO DOS HERÓIS, que o cliente pediu: o bípede tem pouco mais
de quatro cabeças, ombro em 0,775 e joelho em 0,27 da própria altura — foi daí
que saíram os marcos abaixo, medidos nas células HD do Ronin, do MV e da Lu.
Bicho que é MONSTRO cresce pela estatura da espécie (`altura`), não mudando a
proporção: um colosso de 1,4 é o mesmo corpo visto de baixo, e é assim que ele
lê como grande ao lado do herói em vez de ler como um boneco diferente.

Coordenadas: x=0 é o eixo do corpo, y=0 é o chão, y=1 é o alto da cabeça.
Ângulo 0 aponta para BAIXO e cresce para a FRENTE (+x), que é a convenção de
membro pendurado: `_gira(quadril, 0, coxa)` devolve o joelho de quem está de pé.
"""

import math

from bicho_pincel import Cena, PASSADA_PADRAO

## As três vistas que a folha tem (`ArteImportada.LINHA_DA_VISTA`).
FRENTE, COSTAS, PERFIL = "frente", "costas", "perfil"

## As sete poses que uma espécie precisa saber fazer. As nove células da folha
## saem daqui: 0/1/2 são `parado` nas três vistas, 3 é o perfil na outra
## passada, e 4 a 8 são `guarda`, `golpe`, `dano`, `derrota` e `magia`.
POSES = ["parado", "andar", "guarda", "golpe", "dano", "derrota", "magia"]


def _gira(p, ang, comp):
    """Ponto a `comp` de distância de `p`, no ângulo `ang` (0 = para baixo)."""
    return (p[0] + math.sin(ang) * comp, p[1] - math.cos(ang) * comp)


def _mistura(a, b, t):
    return a + (b - a) * t


def _seno(fase, desloca=0.0):
    return math.sin((fase + desloca) * math.tau)


def _cos(fase, desloca=0.0):
    return math.cos((fase + desloca) * math.tau)


# --- o balanço da caminhada ------------------------------------------------------
#
# Uma passada por CASA (ver `UnitSprite3D`): quadro 0 é o contato de um pé,
# 1 é a passagem (as pernas se cruzam e o corpo sobe), 2 é o contato do outro
# pé e 3 é a passagem de volta. A fase 0..1 percorre os quatro.

def _amp(esp):
    """Quanto a corrida amplia o gesto da caminhada (22/09/2026).

    A corrida NÃO é a caminhada acelerada: o motor troca de folha e roda a da
    corrida, que sai daqui com passada mais longa, tronco mais inclinado e
    braço dobrado. O que é voo (os dois pés fora do chão) fica com o motor,
    porque a placa do jogo reassenta o pé na última linha de cada célula.
    """
    return 1.4 if esp.get("correr") else 1.0


def _passada(fase, abertura=0.62, joelho=0.85, recuo=0.30):
    """Ângulos de coxa e joelho das duas pernas nesta fase.

    COSSENO, e não seno: a fase 0 tem de ser o CONTATO (passada aberta) e a
    0,25 a PASSAGEM (pernas juntas), porque é assim que o jogo numera as
    colunas e porque o parado usa a coluna 1. Com seno a abertura máxima caía
    em 0,25 e o bicho ficava PARADO no meio de uma passada — e o teste dos
    quatro quadros pegou contato A e contato B saindo idênticos.
    """
    coxa_a = _cos(fase) * abertura
    coxa_b = -_cos(fase) * abertura
    ## O joelho dobra na perna que está VINDO para a frente, e dobra no meio da
    ## vinda (a passagem). Dobrar as duas o tempo todo dá o andar agachado que a
    ## primeira versão da caminhada dos heróis tinha.
    dobra_a = max(0.0, -_seno(fase)) * joelho
    dobra_b = max(0.0, _seno(fase)) * joelho
    ## RECUO (22/09/2026, ciclo de oito quadros): logo depois do contato o
    ## joelho da perna de APOIO cede e o corpo desce; na elevação ela estica e o
    ## corpo sobe. A perna de apoio é a A na primeira metade do ciclo e a B na
    ## segunda. Com o pé sempre assentado na linha 304, é esta dobra que faz o
    ## corpo subir e descer dentro do quadro — deslocar o quadril sozinho não
    ## faria nada, o assentamento desfaria.
    cede = max(0.0, math.sin(fase * 2.0 * math.tau)) * recuo
    if (fase % 1.0) < 0.5:
        dobra_a += cede
    else:
        dobra_b += cede
    return coxa_a, dobra_a, coxa_b, dobra_b


def _sobe(fase, arco=0.018):
    """Quanto o corpo sobe: alto na passagem, baixo no contato."""
    return abs(math.sin(fase * math.tau)) * arco


# --- BÍPEDE ----------------------------------------------------------------------
#
# Serve afogado, salteador, trapaceiro, ossada, estrige e o que mais andar em
# duas pernas. É o corpo que segue a proporção dos heróis de perto.

## Medido nas células HD dos heróis: a perna vale pouco menos de 40% da altura
## (e não metade), o ombro fica a três quartos e a cabeça é um quarto do boneco.
## A primeira versão destes números dava perna de manequim e cabeça de ovo — a
## proporção curta é o que faz o desenho ler como o elenco e não como outro jogo.
MARCOS = {
    "cabeca_r": 0.107,      # raio da cabeça
    "cabeca_y": 0.878,
    "pescoco_y": 0.780,
    "ombro_y": 0.755,
    "ombro_x": 0.138,
    "peito_y": 0.675,
    "cinta_y": 0.555,
    "quadril_y": 0.470,
    "quadril_x": 0.076,
    "coxa": 0.200,
    "canela": 0.212,
    "braco": 0.160,
    "antebraco": 0.150,
}


def _pose_bipede(pose, fase, vista, esp):
    """Os ângulos desta pose. Um dicionário só, para o desenho não decidir nada."""
    p = {"inclina": 0.06, "agacha": 0.0, "alto": 0.0, "desloca": 0.0,
         "coxa_e": 0.10, "joelho_e": 0.05, "coxa_d": -0.10, "joelho_d": 0.05,
         "ombro_e": 0.18, "cotov_e": 0.30, "ombro_d": -0.16, "cotov_d": 0.26,
         "cabeca": 0.0, "deitado": False, "tombo": 0.0}
    garra = esp.get("bracos", "normal")
    if pose == "parado":
        p["ombro_e"], p["ombro_d"] = 0.22, -0.14
        if garra == "erguidos":
            p["ombro_e"], p["cotov_e"] = -0.55, 0.95
            p["ombro_d"], p["cotov_d"] = 0.50, 0.95
    elif pose == "andar":
        amp = _amp(esp)
        ## Joelho de 0,70 na caminhada: com 0,85 o pé de trás subia até a altura
        ## da outra canela no recuo e a passada lia como chute. A corrida dobra
        ## mais (0,98), que é o calcanhar subindo de quem corre.
        ca, ja, cb, jb = _passada(fase, esp.get("passada", PASSADA_PADRAO["bipede"]) * amp,
                                  0.70 * amp, 0.38)
        p["coxa_e"], p["joelho_e"] = ca, ja
        p["coxa_d"], p["joelho_d"] = cb, jb
        ## Braço contrário à perna: é o que faz a caminhada parecer andar e
        ## não patinar. Metade do ângulo da perna, que é a proporção humana.
        p["ombro_e"] = -cb * 0.55
        p["ombro_d"] = -ca * 0.55
        p["cotov_e"] = 0.22 + max(0.0, -cb) * 0.5
        p["cotov_d"] = 0.22 + max(0.0, -ca) * 0.5
        p["alto"] = _sobe(fase)
        p["inclina"] = 0.10
        if esp.get("correr"):
            ## Correndo: tronco para a frente e braço dobrado em ângulo, que
            ## balança curto e rápido — braço esticado balançando é caminhada.
            p["inclina"] = 0.26
            p["ombro_e"] = -cb * 0.75
            p["ombro_d"] = -ca * 0.75
            p["cotov_e"] = 1.25
            p["cotov_d"] = 1.25
        if garra == "erguidos":
            p["ombro_e"], p["cotov_e"] = -0.45 + ca * 0.2, 0.85
            p["ombro_d"], p["cotov_d"] = 0.42 - ca * 0.2, 0.85
    elif pose == "guarda":
        p.update({"inclina": 0.16, "agacha": 0.045, "coxa_e": 0.34, "joelho_e": 0.30,
                  "coxa_d": -0.30, "joelho_d": 0.40, "ombro_e": -0.75, "cotov_e": 1.15,
                  "ombro_d": -0.45, "cotov_d": 1.30, "cabeca": -0.06})
    elif pose == "golpe":
        p.update({"inclina": 0.30, "agacha": 0.055, "desloca": 0.045,
                  "coxa_e": 0.62, "joelho_e": 0.34, "coxa_d": -0.48, "joelho_d": 0.22,
                  "ombro_e": 1.35, "cotov_e": 0.12, "ombro_d": -0.85, "cotov_d": 0.75,
                  "cabeca": 0.05})
    elif pose == "dano":
        p.update({"inclina": -0.34, "agacha": 0.035, "desloca": -0.040,
                  "coxa_e": -0.30, "joelho_e": 0.55, "coxa_d": 0.36, "joelho_d": 0.20,
                  "ombro_e": -0.95, "cotov_e": 0.55, "ombro_d": -1.15, "cotov_d": 0.40,
                  "cabeca": -0.30})
    elif pose == "derrota":
        p.update({"deitado": True, "tombo": 1.0})
    elif pose == "magia":
        p.update({"inclina": -0.10, "agacha": 0.02, "coxa_e": 0.22, "joelho_e": 0.12,
                  "coxa_d": -0.22, "joelho_d": 0.12, "ombro_e": -1.55, "cotov_e": 0.35,
                  "ombro_d": -1.35, "cotov_d": 0.50, "cabeca": -0.12})
    return p


def _membro(vista, base, ang, comp, lado, achata_frente=0.30):
    """Extremidade de um membro, projetada na vista.

    De perfil o balanço é para a FRENTE e aparece inteiro. De frente e de
    costas ele é para dentro da tela: o que se vê é o membro ENCURTANDO e
    abrindo pouco para o lado. Foi assim que a caminhada de frente dos heróis
    ficou legível, e é a razão de a projeção estar num lugar só.
    """
    if vista == PERFIL:
        return _gira(base, ang, comp)
    dx = lado * math.sin(abs(ang)) * comp * achata_frente
    dy = math.cos(ang * 0.62) * comp
    ## A perna que ficou para TRÁS sobe o calcanhar. Sem isto a projeção era
    ## simétrica no sinal do ângulo, e de frente a perna esquerda adiantada
    ## saía igual à direita adiantada: contato A e contato B idênticos, o bicho
    ## andando de frente sem trocar de pé.
    if ang < 0:
        dy *= 1.0 - 0.16 * math.sin(-ang)
    return (base[0] + dx, base[1] - dy)


def bipede(esp, pose, vista, fase=0.0):
    """Monta a cena de um bípede. Devolve a `Cena` pronta para desenhar."""
    m = dict(MARCOS)
    m["ombro_x"] *= esp.get("largura", 1.0)
    m["quadril_x"] *= esp.get("largura", 1.0)
    m["cabeca_r"] *= esp.get("cabeca", 1.0)
    cor = esp["cores"]
    mat = esp.get("material", "pele")
    grosso = esp.get("grossura", 1.0)
    p = _pose_bipede(pose, fase, vista, esp)
    frente = 1 if vista != COSTAS else -1     # para onde o bicho encara
    alt_px = esp["altura"]
    cena = Cena(alt_px, semente=esp.get("semente", 0),
                centro=p["desloca"] * (1 if vista == PERFIL else 0.4),
                alto=None)

    if p["deitado"]:
        _bipede_caido(cena, esp, m, vista)
        return cena

    sobe = p["alto"] - p["agacha"]
    quadril = (0.0, m["quadril_y"] + sobe)
    incl = p["inclina"] * frente
    ## BALANÇO de quadril e ombro, de frente e de costas: o peso vai para cima
    ## da perna de apoio (a "e" na primeira metade do ciclo) e o ombro compensa
    ## para o lado contrário. De perfil o balanço é para dentro da tela e não
    ## aparece, então não entra.
    if pose == "andar" and vista != PERFIL:
        peso = math.sin(fase * math.tau)
        quadril = (quadril[0] - peso * 0.016, quadril[1])
        incl = peso * 0.035
    peito = _gira(quadril, math.pi + incl, m["peito_y"] - m["quadril_y"])
    ombro = _gira(quadril, math.pi + incl, m["ombro_y"] - m["quadril_y"])
    pescoco = _gira(quadril, math.pi + incl, m["pescoco_y"] - m["quadril_y"])
    cabeca = _gira(pescoco, math.pi + incl + p["cabeca"] * frente,
                   m["cabeca_y"] - m["pescoco_y"])

    lados = [("e", -1, 0.0), ("d", 1, 2.0)] if vista != PERFIL else \
            [("d", 1, -2.0), ("e", -1, 2.0)]   # de perfil o lado de trás vai atrás
    # --- pernas
    for nome, lado, z in lados:
        ang = p["coxa_%s" % nome] * frente
        base = (quadril[0] + (lado * m["quadril_x"] if vista != PERFIL else lado * 0.012),
                quadril[1])
        joelho = _membro(vista, base, ang, m["coxa"] * grosso, lado)
        ang_j = ang - p["joelho_%s" % nome] * frente
        pe = _membro(vista, joelho, ang_j, m["canela"] * grosso, lado)
        pe = (pe[0], max(0.0, pe[1]))
        cena.capsula(base, joelho, 0.068 * grosso, 0.050 * grosso,
                     mat, cor.get("perna", cor["corpo"]), z=z - 0.4)
        cena.capsula(joelho, pe, 0.052 * grosso, 0.038 * grosso,
                     mat, cor.get("perna", cor["corpo"]), z=z - 0.3)
        if esp.get("bota"):
            ## O cano da bota corta a perna na metade da canela: a perna de um
            ## tom só do quadril ao chão sai como tubo, e é o que mais denuncia
            ## boneco gerado.
            meio = ((joelho[0] + pe[0]) * 0.5, (joelho[1] + pe[1]) * 0.5)
            cena.capsula(meio, pe, 0.050 * grosso, 0.040 * grosso, "couro",
                         cor.get("bota", cor.get("couro", "#4a3426")), z=z - 0.25)
        # pé
        frente_pe = 0.056 * (frente if vista == PERFIL else 0.0)
        cena.capsula(pe, (pe[0] + frente_pe, max(0.008, pe[1] - 0.004)),
                     0.034, 0.038, esp.get("mat_pe", "couro"),
                     cor.get("pe", cor.get("couro", cor["corpo"])), z=z - 0.2)

    # --- tronco
    larg = esp.get("largura", 1.0)
    ## De perfil o tronco é mais ESTREITO que de frente — um tronco que não
    ## afina ao virar transforma o bicho num tonel e mata a leitura da direção.
    fino = 0.82 if vista == PERFIL else 1.0
    cena.capsula(quadril, peito, 0.102 * larg * fino, 0.120 * larg * fino,
                 mat, cor["corpo"], z=0.0)
    cena.capsula(peito, ombro, 0.120 * larg * fino, 0.106 * larg * fino,
                 mat, cor["corpo"], z=0.05)
    if esp.get("roupa"):
        cena.capsula((quadril[0], quadril[1] + 0.012), peito,
                     0.108 * larg * fino, 0.124 * larg * fino,
                     esp.get("mat_roupa", "pano"), cor.get("roupa", cor["corpo"]), z=0.35)
        ## Cinto: uma linha escura na cintura. Numa silhueta deste tamanho é o
        ## que separa tronco de perna sem custar um pixel de contorno.
        cinta = _gira(quadril, math.pi + incl, m["cinta_y"] - m["quadril_y"])
        cena.capsula((cinta[0] - 0.10 * larg * fino, cinta[1]),
                     (cinta[0] + 0.10 * larg * fino, cinta[1]),
                     0.022, 0.022, "couro", cor.get("cinto", "#3a2b1f"), z=0.45,
                     achata=0.55)
    cena.capsula(pescoco, (pescoco[0], pescoco[1] + 0.014), 0.048, 0.046,
                 mat, cor["corpo"], z=0.1)
    ## O deltoide: um volume em cada ombro, na cor do corpo. Sem ele o braço
    ## sai do tronco como um cano e o bicho lê como manequim de vitrine — foi o
    ## que a comparação lado a lado com o herói mostrou.
    for lado_o in ((-1, 1) if vista != PERFIL else (1,)):
        cena.elipse((ombro[0] + lado_o * m["ombro_x"] * 0.86, ombro[1] + 0.004),
                    0.062 * grosso, 0.054 * grosso, mat,
                    cor.get("braco", cor["corpo"]), z=0.6)

    # --- braços
    for nome, lado, z in lados:
        ang = p["ombro_%s" % nome] * frente
        base = (ombro[0] + (lado * m["ombro_x"] if vista != PERFIL else lado * 0.020),
                ombro[1])
        cotovelo = _membro(vista, base, ang, m["braco"] * grosso, lado, 0.55)
        mao = _membro(vista, cotovelo, ang + p["cotov_%s" % nome] * frente,
                      m["antebraco"] * grosso, lado, 0.55)
        z_braco = z + 1.6
        if esp.get("ombreira"):
            cena.elipse((base[0], base[1] + 0.010), 0.052 * grosso, 0.044 * grosso,
                        esp.get("mat_ombreira", "couro"),
                        cor.get("ombreira", cor.get("couro", "#4a3426")), z=z_braco + 0.4)
        cena.capsula(base, cotovelo, 0.054 * grosso, 0.042 * grosso, mat,
                     cor.get("braco", cor["corpo"]), z=z_braco)
        cena.capsula(cotovelo, mao, 0.044 * grosso, 0.034 * grosso, mat,
                     cor.get("braco", cor["corpo"]), z=z_braco + 0.1)
        cena.elipse(mao, 0.036, 0.036, mat, cor.get("mao", cor["corpo"]), z=z_braco + 0.2)
        if esp.get("arma") and nome == ("d" if vista != COSTAS else "e"):
            _arma(cena, esp, mao, ang + p["cotov_%s" % nome] * frente, vista,
                  frente, z_braco + 0.3, pose)

    # --- cabeça
    _cabeca_bipede(cena, esp, m, cabeca, vista, frente, incl, pose)
    return cena


def _cabeca_bipede(cena, esp, m, c, vista, frente, incl, pose):
    cor = esp["cores"]
    r = m["cabeca_r"]
    mat = esp.get("material", "pele")
    tipo = esp.get("rosto", "gente")
    focinho = esp.get("focinho", 0.0)
    cena.elipse(c, r * (0.92 if vista == PERFIL else 1.0), r * 1.06,
                mat, cor.get("cabeca", cor["corpo"]), z=3.0, rot=-incl * 0.6)
    if focinho:
        ponta = (c[0] + frente * r * (0.75 + focinho) * (1.0 if vista == PERFIL else 0.15),
                 c[1] - r * 0.18)
        cena.capsula(c, ponta, r * 0.62, r * 0.36, mat,
                     cor.get("focinho", cor.get("cabeca", cor["corpo"])), z=3.1)
    if esp.get("capuz"):
        ## O capuz cresceu demais na primeira versão (1,24 de raio mais um manto
        ## atrás) e a cabeça virou uma bola maior que o tronco. Aqui ele sobra
        ## pouco da cabeça, e quem dá o volume de trás é o manto, mais estreito.
        cena.elipse((c[0] - frente * r * 0.08, c[1] + r * 0.10), r * 1.10, r * 1.12,
                    "pano", cor.get("capuz", cor.get("roupa", "#3a3a44")), z=3.4)
        cena.capsula((c[0] - frente * r * 0.30, c[1] - r * 0.30),
                     (c[0] - frente * r * 0.55, c[1] - r * 1.45), r * 0.72, r * 0.95,
                     "pano", cor.get("capuz", cor.get("roupa", "#3a3a44")), z=2.0)
        ## O vão escuro do capuz: é ele que faz o rosto sumir e o olho brilhar.
        if vista != COSTAS:
            cena.mancha((c[0] + frente * r * 0.26, c[1] - r * 0.04), r * 0.52, r * 0.62,
                        cor.get("vao", "#0d1016"))
    elif esp.get("cabelo"):
        ## O cabelo em DUAS peças: a massa de trás, atrás da cabeça, e a touca
        ## em cima. Numa peça só ele engolia o rosto inteiro e o bicho virava um
        ## ovo escuro com dois olhos — foi o primeiro defeito da folha de teste.
        cabelo = cor.get("cabelo", "#2b2118")
        cena.capsula((c[0] - frente * r * 0.20, c[1] + r * 0.50),
                     (c[0] - frente * r * 0.55, c[1] - r * (0.55 + esp.get("juba", 0.0))),
                     r * 0.80, r * 0.58, "pelo", cabelo, z=2.8)
        cena.elipse((c[0] - frente * r * 0.10, c[1] + r * 0.58),
                    r * 1.00, r * 0.46, "pelo", cabelo, z=3.2)
    if esp.get("chifre"):
        n = esp.get("chifres", 2)
        for i in range(n):
            lado = -1 if i % 2 == 0 else 1
            base = (c[0] + lado * r * (0.55 if vista != PERFIL else 0.15),
                    c[1] + r * 0.62)
            ponta = (base[0] + lado * r * 0.6 + frente * r * 0.25 * (vista == PERFIL),
                     base[1] + r * (0.95 + 0.25 * (i // 2)))
            cena.capsula(base, ponta, r * 0.24, r * 0.05, "osso",
                         cor.get("chifre", "#d8cdb4"), z=3.5)
    # rosto
    if vista == COSTAS:
        return
    olho_c = cor.get("olho", "#f2e3b0")
    pup = cor.get("pupila")
    if vista == PERFIL:
        cena.olho((c[0] + frente * r * 0.44, c[1] + r * 0.10), r * 0.17, olho_c, pup)
    else:
        for lado in (-1, 1):
            cena.olho((c[0] + lado * r * 0.32, c[1] + r * 0.10), r * 0.16, olho_c, pup)
    if tipo == "dentes":
        boca_y = c[1] - r * (0.45 + focinho * 0.6)
        larg = r * (0.5 if vista == PERFIL else 0.62)
        cena.marca([(c[0] - larg * 0.4 + frente * r * focinho * 0.6, boca_y),
                    (c[0] + larg * 0.6 + frente * r * focinho * 0.6, boca_y)],
                   cor.get("boca", "#21161a"), 0.012)
        for i in range(3):
            x = c[0] - larg * 0.25 + i * larg * 0.30 + frente * r * focinho * 0.6
            cena.marca([(x, boca_y), (x + r * 0.08, boca_y - r * 0.16),
                        (x + r * 0.16, boca_y)], "#f2ece0", fechado=True)


def _bipede_caido(cena, esp, m, vista):
    """A derrota: o corpo no chão, de lado, e não o mesmo boneco deitado.

    Vale a mesma regra que o cliente cobrou na queda do Reger: corpo virado,
    perna dobrada e cabeça caída, e não a pose em pé girada 90 graus.
    """
    cor = esp["cores"]
    mat = esp.get("material", "pele")
    y = 0.075 * esp.get("grossura", 1.0)
    quadril = (-0.12, y + 0.02)
    peito = (0.10, y + 0.035)
    cabeca = (0.27, y + 0.055)
    cena.capsula(quadril, peito, 0.090, 0.098, mat, cor["corpo"], z=0.0)
    if esp.get("roupa"):
        cena.capsula(quadril, peito, 0.096, 0.100, esp.get("mat_roupa", "pano"),
                     cor.get("roupa", cor["corpo"]), z=0.3)
    cena.capsula((-0.14, y), (-0.32, y + 0.055), 0.052, 0.040, mat,
                 cor.get("perna", cor["corpo"]), z=-0.2)
    cena.capsula((-0.32, y + 0.055), (-0.42, y - 0.01), 0.042, 0.032, mat,
                 cor.get("perna", cor["corpo"]), z=-0.1)
    cena.capsula((-0.13, y + 0.05), (-0.34, y + 0.005), 0.050, 0.038, mat,
                 cor.get("perna", cor["corpo"]), z=0.5)
    cena.capsula(peito, (0.02, y + 0.115), 0.044, 0.034, mat,
                 cor.get("braco", cor["corpo"]), z=0.6)
    cena.capsula((0.02, y + 0.115), (0.16, y + 0.14), 0.034, 0.028, mat,
                 cor.get("braco", cor["corpo"]), z=0.65)
    cena.elipse(cabeca, m["cabeca_r"] * 1.02, m["cabeca_r"] * 0.92, mat,
                cor.get("cabeca", cor["corpo"]), z=1.0)
    if esp.get("capuz"):
        cena.elipse((cabeca[0] - 0.02, cabeca[1] + 0.012), m["cabeca_r"] * 1.2,
                    m["cabeca_r"] * 1.05, "pano",
                    cor.get("capuz", cor.get("roupa", "#3a3a44")), z=1.2)
    else:
        ## Olho fechado: um risco escuro. É o que diz "caído" sem precisar de
        ## legenda — o olho aberto no chão lê como bicho ainda em pé.
        cena.marca([(cabeca[0] + 0.012, cabeca[1] + 0.012),
                    (cabeca[0] + 0.062, cabeca[1] + 0.012)],
                   cor.get("boca", "#1d1418"), 0.012)


def _arma(cena, esp, mao, ang, vista, frente, z, pose):
    """A arma pintada na mão. Silhueta, que é o que lê a três casas."""
    tipo = esp["arma"]
    cor = esp["cores"]
    c = cor.get("arma", "#b9c2c8")
    cabo = cor.get("cabo", "#4a3426")
    if tipo == "garra":
        for i in (-1, 0, 1):
            ponta = _gira(mao, ang + 0.35 + i * 0.30, 0.085)
            cena.capsula(mao, ponta, 0.020, 0.004, "osso", cor.get("garra", "#e6ddc6"),
                         z=z)
        return
    if tipo == "espada":
        ponta = _gira(mao, ang - 0.10, 0.30)
        guarda_a = _gira(mao, ang + math.pi / 2, 0.045)
        guarda_b = _gira(mao, ang - math.pi / 2, 0.045)
        cena.capsula(_gira(mao, ang + math.pi, 0.03), ponta, 0.024, 0.008, "metal", c, z=z)
        cena.capsula(guarda_a, guarda_b, 0.016, 0.016, "metal", cabo, z=z + 0.1)
        return
    if tipo == "adaga":
        ponta = _gira(mao, ang - 0.05, 0.16)
        cena.capsula(mao, ponta, 0.020, 0.006, "metal", c, z=z)
        return
    if tipo == "lanca":
        a = _gira(mao, ang + math.pi, 0.20)
        b = _gira(mao, ang, 0.34)
        cena.capsula(a, b, 0.016, 0.014, "madeira", cabo, z=z)
        cena.capsula(b, _gira(mao, ang, 0.42), 0.026, 0.004, "metal", c, z=z + 0.1)
        return
    if tipo == "machado":
        b = _gira(mao, ang, 0.24)
        cena.capsula(_gira(mao, ang + math.pi, 0.08), b, 0.018, 0.016, "madeira", cabo, z=z)
        lam = [_gira(b, ang + 1.25, 0.10), _gira(b, ang + 0.35, 0.13),
               _gira(b, ang - 0.35, 0.13), _gira(b, ang - 1.25, 0.10)]
        cena.poligono(lam, "metal", c, z=z + 0.1, esp=0.5)
        return
    if tipo == "besta":
        b = _gira(mao, ang, 0.20)
        cena.capsula(_gira(mao, ang + math.pi, 0.06), b, 0.024, 0.018, "madeira", cabo, z=z)
        arco_a = _gira(b, ang + math.pi / 2, 0.11)
        arco_b = _gira(b, ang - math.pi / 2, 0.11)
        cena.capsula(arco_a, arco_b, 0.014, 0.014, "madeira", c, z=z + 0.1)
        return
    if tipo == "cajado":
        a = _gira(mao, ang + math.pi, 0.22)
        b = _gira(mao, ang, 0.30)
        cena.capsula(a, b, 0.016, 0.013, "madeira", cabo, z=z)
        cena.elipse(b, 0.040, 0.040, "gosma", cor.get("gema", "#8fd7ff"), z=z + 0.1)
        return
    if tipo == "rede":
        b = _gira(mao, ang, 0.16)
        cena.capsula(mao, b, 0.014, 0.012, "madeira", cabo, z=z)
        cena.poligono([b, _gira(b, ang + 0.8, 0.16), _gira(b, ang, 0.24),
                       _gira(b, ang - 0.8, 0.16)], "pano", cor.get("malha", "#8a8f7a"),
                      z=z + 0.05, esp=0.20)
