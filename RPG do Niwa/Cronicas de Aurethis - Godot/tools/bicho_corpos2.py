# -*- coding: utf-8 -*-
"""Os planos corporais que NÃO são gente: quadrúpede, alado, serpente, amorfo,
fungo, peixe, larva e colosso.

Ficam num arquivo à parte do bípede porque são oito corpos com regras próprias
e o bípede já é o mais longo dos nove — juntos passariam de mil linhas e a
primeira coisa que se perde num arquivo desse tamanho é saber onde uma pose
acaba e a outra começa.

Todos recebem o mesmo dicionário de espécie e devolvem uma `Cena`, então quem
gera a folha não precisa saber com qual plano está falando.
"""

import math

from bicho_pincel import Cena, PASSADA_PADRAO
from bicho_corpos import (FRENTE, COSTAS, PERFIL, _gira, _seno, _cos, _sobe, _amp)


# --- QUADRÚPEDE ------------------------------------------------------------------
#
# Lobo, fera da maré, filhote, lambedor. O corpo é uma linha de lombo com quatro
# pernas e um pescoço que sai à frente; a leitura vem do LOMBO, e é por isso que
# ele nunca é reto: cai na garupa e sobe na cernelha.

def quadrupede(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "pelo")
    ## Comprimento medido no lobo da folha desenhada (`mons_lobo`): o lombo vale
    ## uns dois terços da altura do bicho. Na primeira versão ele valia quase
    ## uma altura inteira e o lobo saiu bassê — o defeito aparece na hora na
    ## folha de contato e some completamente se só se olha a pose parada.
    comp = esp.get("comprimento", 0.60)      # do peito à garupa, em alturas
    alto_lombo = esp.get("lombo", 0.55)
    largura = esp.get("largura", 1.0)
    agacha, incl, avanca, cai = 0.0, 0.0, 0.0, 0.0
    boca = esp.get("boca_fechada", 0.0)
    alto = 0.0
    if pose == "andar":
        alto = _sobe(fase, 0.012)
        incl = -0.02 * _cos(fase)
        ## Correndo, o corpo inteiro muda de atitude, e não só de amplitude: com
        ## a amplitude sozinha há fases (as de cruzamento) em que correr sai
        ## IDÊNTICO a andar — a conferência pegou três espécies assim. O que
        ## separa os dois em TODO quadro é esta atitude constante.
        if esp.get("correr"):
            incl -= 0.07
            agacha += 0.018
    elif pose == "guarda":
        agacha, incl = 0.075, 0.05
    elif pose == "golpe":
        agacha, incl, avanca, boca = 0.03, -0.12, 0.05, 1.0
        alto = 0.045
    elif pose == "dano":
        agacha, incl, avanca = 0.055, 0.10, -0.045
    elif pose == "magia":
        agacha, incl, boca = -0.02, -0.22, 1.0
    elif pose == "derrota":
        return _quadrupede_caido(esp, vista)

    frente = 1 if vista != COSTAS else -1
    ## De frente e de costas o bicho vem na direção da câmera: o lombo encurta
    ## quase todo e o que se vê é peito, cabeça e as quatro patas em duas
    ## alturas. Sem esse encurtamento o lobo anda de lado no jogo inteiro.
    curto = 0.22 if vista != PERFIL else 1.0
    cena = Cena(esp["altura"], semente=esp.get("semente", 0),
                centro=avanca * (1 if vista == PERFIL else 0.3),
                alto=None)
    y = alto_lombo - agacha
    garupa = (-comp * 0.5 * curto * frente, y - 0.015 + incl * 0.5)
    cernelha = (comp * 0.42 * curto * frente, y + 0.02 - incl * 0.5)
    peito = (comp * 0.55 * curto * frente, y + 0.005 - incl * 0.5)

    # --- patas: a diagonal se move junta (trote), que é o andar de bicho de
    # quatro; mover as duas da frente juntas dá coelho.
    def pata(base, ang, coxa, canela, lado, z, cor_p, dobra=0.0):
        joelho = _proj(vista, base, ang, coxa, lado)
        pe = _proj(vista, joelho, ang - 0.55 * _sinal(ang) - dobra, canela, lado)
        pe = (pe[0], max(0.0, pe[1]))
        cena.capsula(base, joelho, 0.076 * largura, 0.058 * largura, mat, cor_p, z=z)
        cena.capsula(joelho, pe, 0.056 * largura, 0.040 * largura, mat, cor_p, z=z + 0.05)
        cena.capsula(pe, (pe[0] + 0.044 * frente * (vista == PERFIL), max(0.010, pe[1])),
                     0.034, 0.036, mat, cor.get("pata", cor_p), z=z + 0.1)
        return pe

    abre = esp.get("passada", PASSADA_PADRAO["quadrupede"]) * _amp(esp)
    ## O JARRETE dobra na perna que vem vindo — e é ele que faz os oito quadros
    ## serem oito. Só com o cosseno da passada, a fase f e a fase 1-f davam a
    ## mesma abertura com as pernas trocadas, e em quatro patas isso sai como o
    ## MESMO desenho: o teste mediu seis imagens distintas em vez de oito no
    ## alfa de névoa e na fera do mar. O seno distingue ir de voltar.
    dobra_1 = max(0.0, -_seno(fase)) * 0.55 if pose == "andar" else 0.0
    dobra_2 = max(0.0, _seno(fase)) * 0.55 if pose == "andar" else 0.0
    if pose == "andar":
        a1, a2 = _cos(fase) * abre, -_cos(fase) * abre
    elif pose == "golpe":
        a1, a2 = 0.55, -0.35
    elif pose == "dano":
        a1, a2 = -0.35, 0.30
    else:
        a1, a2 = 0.12, -0.12
    corpo_c = cor["corpo"]
    ventre = cor.get("ventre", corpo_c)
    # de trás (z negativo) e da frente (z positivo)
    for lado, z0, ang_d, ang_t, dob in ((-1, -1.2, a2, a1, dobra_2),
                                        (1, 1.2, a1, a2, dobra_1)):
        bx = lado * 0.055 * largura if vista != PERFIL else lado * 0.012
        pata((cernelha[0] + bx, cernelha[1] - 0.03), ang_d * frente,
             0.24 * esp.get("perna", 1.0), 0.23 * esp.get("perna", 1.0), lado,
             z0 + 0.3, corpo_c, dob * frente)
        pata((garupa[0] + bx, garupa[1] - 0.03), -ang_d * frente * 0.9,
             0.26 * esp.get("perna", 1.0), 0.25 * esp.get("perna", 1.0), lado,
             z0, corpo_c, -dob * frente * 0.8)

    # --- tronco
    ## Anca e paleta: dois volumes onde a perna nasce. Sem eles a perna sai do
    ## tronco como um graveto espetado e o bicho lê como brinquedo de montar.
    cena.elipse((garupa[0], garupa[1] - 0.015), 0.115 * largura, 0.105 * largura,
                mat, cor.get("anca", corpo_c), z=-0.05)
    cena.elipse((cernelha[0], cernelha[1] - 0.020), 0.105 * largura, 0.098 * largura,
                mat, cor.get("anca", corpo_c), z=-0.05)
    cena.capsula(garupa, cernelha, 0.135 * largura, 0.125 * largura, mat, corpo_c, z=0.0)
    cena.capsula(cernelha, peito, 0.125 * largura, 0.108 * largura, mat, corpo_c, z=0.1)
    cena.capsula((garupa[0], garupa[1] - 0.050), (cernelha[0], cernelha[1] - 0.055),
                 0.090 * largura, 0.082 * largura, mat, ventre, z=0.15)
    if esp.get("crista"):
        for i in range(5):
            t = i / 4.0
            x = garupa[0] + (cernelha[0] - garupa[0]) * t
            yy = garupa[1] + (cernelha[1] - garupa[1]) * t + 0.10
            cena.capsula((x, yy), (x - 0.02 * frente, yy + 0.055 + 0.02 * math.sin(t * 3)),
                         0.022, 0.004, esp.get("mat_crista", "osso"),
                         cor.get("crista", "#cdbfa4"), z=-0.2)

    # --- cauda
    if esp.get("cauda", 1.0):
        cl = esp.get("cauda", 1.0)
        balanco = _seno(fase, 0.25) * 0.10 if pose == "andar" else 0.0
        t1 = (garupa[0] - 0.16 * cl * frente * curto, garupa[1] + 0.07 + balanco)
        t2 = (garupa[0] - 0.30 * cl * frente * curto, garupa[1] + 0.12 + balanco * 2)
        cena.capsula(garupa, t1, 0.040, 0.030, mat, cor.get("cauda", corpo_c), z=-0.6)
        cena.capsula(t1, t2, 0.030, 0.014, mat, cor.get("cauda", corpo_c), z=-0.6)

    # --- pescoço e cabeça
    pesc = (peito[0] + 0.085 * frente * curto, peito[1] + 0.115)
    cab = (pesc[0] + 0.090 * frente * curto, pesc[1] + 0.060 + incl * 0.2)
    cena.capsula(peito, pesc, 0.092 * largura, 0.078 * largura, mat,
                 cor.get("pescoco", corpo_c), z=0.3)
    _cabeca_bicho(cena, esp, cab, vista, frente, curto, boca, z=1.0)
    return cena


def _sinal(v):
    return 1.0 if v >= 0 else -1.0


def _proj(vista, base, ang, comp, lado, achata=0.30):
    if vista == PERFIL:
        return _gira(base, ang, comp)
    dy = math.cos(ang * 0.62) * comp
    ## A pata que ficou para trás sobe o calcanhar — ver `bicho_corpos._membro`.
    if ang < 0:
        dy *= 1.0 - 0.16 * math.sin(-ang)
    return (base[0] + lado * math.sin(abs(ang)) * comp * achata, base[1] - dy)


def _cabeca_bicho(cena, esp, c, vista, frente, curto, boca, z=1.0):
    """Cabeça de bicho: crânio, focinho, mandíbula que abre, orelha e chifre."""
    cor = esp["cores"]
    mat = esp.get("material", "pelo")
    r = esp.get("cranio", 0.085)
    cena.elipse(c, r * (1.0 if vista == PERFIL else 0.95), r * 0.92, mat,
                cor.get("cabeca", cor["corpo"]), z=z)
    foc = esp.get("focinho", 0.9)
    if foc:
        ponta = (c[0] + frente * r * (1.05 + foc) * curto, c[1] - r * 0.30)
        cena.capsula(c, ponta, r * 0.72, r * 0.42, mat,
                     cor.get("focinho", cor.get("cabeca", cor["corpo"])), z=z + 0.1)
        if boca:
            ## A mandíbula desce: o golpe de bicho é a boca aberta, e sem ela o
            ## quadro de ataque vira o quadro parado empurrado para frente.
            qx = (c[0] + frente * r * 0.55 * curto, c[1] - r * 0.45)
            qp = (ponta[0] - frente * r * 0.20 * curto, ponta[1] - r * (0.30 + 0.55 * boca))
            cena.capsula(qx, qp, r * 0.38, r * 0.26, mat,
                         cor.get("focinho", cor["corpo"]), z=z + 0.15)
            cena.mancha(((qx[0] + qp[0]) * 0.5, (qx[1] + qp[1]) * 0.5 + r * 0.22),
                        r * 0.42, r * 0.30, cor.get("goela", "#3b0f14"))
        if esp.get("presas", True):
            for i in (0, 1):
                bx = ponta[0] - frente * r * (0.15 + i * 0.30) * curto
                by = ponta[1] - r * 0.28
                cena.marca([(bx, by), (bx + frente * r * 0.06, by - r * 0.30),
                            (bx + frente * r * 0.16, by)], cor.get("presa", "#f0ead9"),
                           fechado=True)
    if esp.get("orelha", True):
        for lado in ((-1, 1) if vista != PERFIL else (1,)):
            base = (c[0] + lado * r * (0.55 if vista != PERFIL else -0.25), c[1] + r * 0.55)
            cena.capsula(base, (base[0] + lado * r * 0.35, base[1] + r * 1.05),
                         r * 0.30, r * 0.06, mat, cor.get("orelha", cor["corpo"]),
                         z=z - 0.2)
    if esp.get("antena"):
        for lado in ((-1, 1) if vista != PERFIL else (1, -1)):
            base = (c[0] + lado * r * 0.30, c[1] + r * 0.70)
            meio = (base[0] + lado * r * 0.35 + frente * r * 0.45, base[1] + r * 0.85)
            cena.capsula(base, meio, r * 0.10, r * 0.06, "quitina",
                         cor.get("antena", cor.get("cabeca", cor["corpo"])), z=z - 0.1)
            cena.elipse((meio[0] + frente * r * 0.16, meio[1] + r * 0.10), r * 0.10,
                        r * 0.08, "quitina",
                        cor.get("antena", cor.get("cabeca", cor["corpo"])), z=z - 0.1)
    if esp.get("chifre_bicho"):
        for lado in ((-1, 1) if vista != PERFIL else (1, -1)):
            base = (c[0] + lado * r * 0.45, c[1] + r * 0.62)
            cena.capsula(base, (base[0] + lado * r * 0.55 - frente * r * 0.3,
                                base[1] + r * 1.25), r * 0.26, r * 0.05, "osso",
                         cor.get("chifre", "#ded2b6"), z=z + 0.2)
    if vista == COSTAS:
        return
    olho = cor.get("olho", "#ffd166")
    if vista == PERFIL:
        cena.olho((c[0] + frente * r * 0.42, c[1] + r * 0.22), r * 0.20, olho,
                  cor.get("pupila", "#1a1410"))
    else:
        for lado in (-1, 1):
            cena.olho((c[0] + lado * r * 0.40, c[1] + r * 0.20), r * 0.19, olho,
                      cor.get("pupila", "#1a1410"))


def _quadrupede_caido(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "pelo")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    y = 0.085
    garupa, cernelha = (-0.30, y), (0.16, y + 0.01)
    cena.capsula(garupa, cernelha, 0.105, 0.098, mat, cor["corpo"], z=0.0)
    cena.capsula(garupa, (-0.52, y + 0.06), 0.040, 0.016, mat,
                 cor.get("cauda", cor["corpo"]), z=-0.3)
    for base, ang in ((garupa, 0.9), (garupa, 1.4), (cernelha, -0.9), (cernelha, -1.5)):
        joelho = _gira(base, ang + math.pi / 2, 0.16)
        cena.capsula(base, joelho, 0.046, 0.034, mat, cor["corpo"], z=0.4)
        cena.capsula(joelho, _gira(joelho, ang + 1.9, 0.14), 0.032, 0.024, mat,
                     cor["corpo"], z=0.45)
    cab = (0.36, y + 0.015)
    cena.capsula(cernelha, cab, 0.072, 0.062, mat, cor.get("pescoco", cor["corpo"]), z=0.2)
    r = esp.get("cranio", 0.085)
    cena.elipse(cab, r * 1.05, r * 0.85, mat, cor.get("cabeca", cor["corpo"]), z=0.6)
    cena.capsula(cab, (cab[0] + r * 1.5, cab[1] - r * 0.15), r * 0.65, r * 0.38, mat,
                 cor.get("focinho", cor["corpo"]), z=0.65)
    cena.marca([(cab[0] + r * 0.25, cab[1] + r * 0.18), (cab[0] + r * 0.70, cab[1] + r * 0.18)],
               cor.get("pupila", "#1a1410"), 0.012)
    return cena


# --- ALADO ------------------------------------------------------------------------
#
# Morcego, vespa, estrige. Fica no AR: a placa do jogo ancora pelo pé, então o
# alto (`Cena.alto`) é o que segura a criatura acima da linha do chão sem ela
# escorregar para cima da grade.

def alado(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "pelo")
    cena_alto = esp.get("voo", 0.30)
    bate = _seno(fase, 0.0)
    if pose == "andar":
        bate = _cos(fase)
        cena_alto += 0.03 * _cos(fase)
        ## Correndo, o corpo inteiro muda de atitude, e não só de amplitude: com
        ## a amplitude sozinha há fases (as de cruzamento) em que correr sai
        ## IDÊNTICO a andar — a conferência pegou três espécies assim. O que
        ## separa os dois em TODO quadro é esta atitude constante.
        if esp.get("correr"):
            ## A ALTURA nao serve para separar corrida de caminhada em quem
            ## voa: a placa reassenta o pe na ultima linha da celula, e o bicho
            ## volta para o chao. O que sobra no desenho e o ANGULO da asa, que
            ## aqui sai do curso inteiro — bate mais fundo e mais a frente.
            cena_alto -= 0.035
            bate = _cos(fase) * 1.25 - 0.22
    elif pose == "golpe":
        bate, cena_alto = -0.9, cena_alto - 0.06
    elif pose == "guarda":
        bate, cena_alto = 0.85, cena_alto + 0.02
    elif pose == "dano":
        bate, cena_alto = 0.30, cena_alto - 0.02
    elif pose == "magia":
        bate, cena_alto = -0.55, cena_alto + 0.07
    elif pose == "derrota":
        return _alado_caido(esp, vista)

    frente = 1 if vista != COSTAS else -1
    curto = 0.30 if vista != PERFIL else 1.0
    ## Deriva para o lado entre as batidas: as duas passagens (0,25 e 0,75)
    ## têm a asa no meio do curso e saíam iguais — assentado no chão, o bicho
    ## que voa não tem o sobe-e-desce para diferenciá-las.
    deriva = _seno(fase) * 0.03 * _amp(esp) if pose == "andar" else 0.0
    cena = Cena(esp["altura"], semente=esp.get("semente", 0), centro=deriva)
    ## O corpo do que voa é DEITADO, não em pé: peito à frente, traseira atrás.
    ## A primeira versão punha o tronco na vertical e a vespa saiu como um
    ## charuto amarelo de pé — de perfil ela precisa apontar para onde voa.
    corpo_y = 0.52
    largura = esp.get("largura", 1.0)
    tras = (-0.17 * frente * curto, corpo_y - 0.02)
    tronco_a = (-0.06 * frente * curto, corpo_y)
    tronco_b = (0.09 * frente * curto, corpo_y + 0.035)
    cena.capsula(tronco_a, tronco_b, 0.098 * largura, 0.088 * largura, mat,
                 cor["corpo"], z=0.0)
    if esp.get("segmentos"):
        ## Corpo de inseto: dois bolos e uma cintura. É o que separa vespa de
        ## morcego na silhueta, que é o que o jogador vê a três casas.
        cena.elipse(tras, 0.130 * largura * (1.0 if vista == PERFIL else 0.55),
                    0.092 * largura, "quitina", cor.get("abdomen", cor["corpo"]),
                    z=-0.1, rot=0.22 * frente)
        cena.capsula(tras, tronco_a, 0.040, 0.052, "quitina",
                     cor.get("cintura", cor["corpo"]), z=0.05)
        if esp.get("ferrao"):
            base = (tras[0] - 0.11 * frente * curto, tras[1] - 0.035)
            cena.capsula(base, (base[0] - 0.09 * frente * curto, base[1] - 0.075),
                         0.020, 0.003, "quitina", cor.get("ferrao", "#2b2118"), z=-0.2)
    else:
        cena.capsula(tras, tronco_a, 0.070 * largura, 0.092 * largura, mat,
                     cor.get("ventre", cor["corpo"]), z=-0.05)

    # asas
    env = esp.get("envergadura", 0.45)
    for lado, z in ((-1, -0.5), (1, 1.2)):
        _asa(cena, esp, tronco_b, lado, bate, vista, env, z, frente, curto)
    # pernas curtas penduradas
    for lado, z in ((-1, -0.3), (1, 0.8)):
        base = (tronco_a[0] + lado * 0.040 * (1 if vista != PERFIL else 0.4),
                tronco_a[1] - 0.06)
        joelho = (base[0] + lado * 0.03 - 0.02 * frente, base[1] - 0.095)
        cena.capsula(base, joelho, 0.026, 0.020, mat, cor.get("perna", cor["corpo"]), z=z)
        cena.capsula(joelho, (joelho[0] + lado * 0.02 + 0.03 * frente, joelho[1] - 0.075),
                     0.020, 0.012, mat, cor.get("garra", "#d8cdb4"), z=z)
    _cabeca_bicho(cena, esp, (tronco_b[0] + 0.085 * frente * curto, tronco_b[1] + 0.045),
                  vista, frente, curto, 1.0 if pose in ("golpe", "magia") else 0.0, z=1.6)
    return cena


def _asa(cena, esp, ombro, lado, bate, vista, env, z, frente, curto):
    cor = esp["cores"]
    tipo = esp.get("asa", "membrana")
    base = (ombro[0] + lado * 0.03, ombro[1] + 0.01)
    subida = bate * 0.16
    ## De frente a asa abre para os LADOS; de perfil ela some quase toda e o
    ## que aparece é o vulto dela atrás do corpo.
    ## De perfil a asa não some: ela encurta. Com 0,35 a vespa ficava sem asa
    ## nenhuma de lado — e a vista de perfil é a que mais aparece em campo.
    abre = env * (1.0 if vista != PERFIL else 0.62)
    meio = (base[0] + lado * abre * 0.55, base[1] + 0.06 + subida)
    ponta = (base[0] + lado * abre, base[1] + 0.02 + subida * 1.6)
    baixo = (base[0] + lado * abre * 0.72, base[1] - 0.12 + subida * 0.8)
    if tipo == "membrana":
        cena.poligono([base, meio, ponta, baixo, (base[0] + lado * 0.05, base[1] - 0.05)],
                      "couro", cor.get("asa", "#4a3a44"), z=z, esp=0.22)
        cena.capsula(base, ponta, 0.020, 0.008, "couro", cor.get("osso_asa", "#6b5a58"),
                     z=z + 0.05)
        cena.capsula(base, baixo, 0.016, 0.006, "couro", cor.get("osso_asa", "#6b5a58"),
                     z=z + 0.05)
    elif tipo == "pena":
        for i in range(4):
            t = i / 3.0
            p = (base[0] + lado * abre * (0.45 + 0.55 * t),
                 base[1] + 0.09 - 0.14 * t + subida * (0.6 + t))
            cena.capsula(base, p, 0.030, 0.012, "pelo", cor.get("asa", "#6b5f52"),
                         z=z + t * 0.02)
    else:  # asa de inseto: chapa fina, com nervura
        ponta_alta = (base[0] + lado * abre * 0.95, base[1] + 0.12 + subida * 1.4)
        cena.poligono([base, (base[0] + lado * abre * 0.45, base[1] + 0.13 + subida),
                       ponta_alta, (base[0] + lado * abre * 0.55, base[1] + 0.01)],
                      "agua", cor.get("asa", "#cfe6f2"), z=z, esp=0.14)
        cena.marca([base, ponta_alta], cor.get("nervura", "#7d9aa8"), 0.008)


def _alado_caido(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "pelo")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    y = 0.070
    a, b = (-0.16, y), (0.10, y + 0.01)
    cena.capsula(a, b, 0.082, 0.072, mat, cor["corpo"], z=0.0)
    for lado, z in ((-1, -0.4), (1, 0.6)):
        cena.poligono([b, (b[0] + 0.10, y + 0.02 + lado * 0.03),
                       (b[0] + 0.30, y - 0.005 + lado * 0.06),
                       (b[0] + 0.12, y - 0.02)], "couro",
                      cor.get("asa", "#4a3a44"), z=z, esp=0.16)
    cab = (0.24, y + 0.03)
    r = esp.get("cranio", 0.075)
    cena.elipse(cab, r * 1.05, r * 0.88, mat, cor.get("cabeca", cor["corpo"]), z=1.0)
    cena.marca([(cab[0] + r * 0.2, cab[1] + r * 0.15), (cab[0] + r * 0.7, cab[1] + r * 0.15)],
               cor.get("pupila", "#1a1410"), 0.012)
    return cena


# --- SERPENTE ---------------------------------------------------------------------
#
# Wyrm. Um cordão de raio decrescente que ondula; a cabeça é a ponta grossa e o
# corpo some no chão atrás — o que se vê é a ONDA, não o bicho inteiro.

def serpente(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "escama")
    ergue = esp.get("ergue", 0.62)
    onda = esp.get("onda", 0.055) * _amp(esp)
    avanca = 0.0
    ## Correndo, a serpente BAIXA o tronco e avanca (ver a nota do quadrupede).
    if esp.get("correr"):
        ergue *= 0.88
        avanca = 0.05
    boca = 0.0
    if pose == "andar":
        pass
    elif pose == "golpe":
        ergue, avanca, boca = ergue * 0.82, 0.10, 1.0
    elif pose == "guarda":
        ergue, onda = ergue * 0.88, onda * 0.6
    elif pose == "dano":
        ergue, avanca = ergue * 0.72, -0.07
    elif pose == "magia":
        ## Teto: o wyrm ancestral erguido 8% passava da célula (308 px).
        ergue, boca = min(ergue * 1.08, 0.72), 1.0
    elif pose == "derrota":
        return _serpente_caida(esp, vista)

    frente = 1 if vista != COSTAS else -1
    curto = 0.30 if vista != PERFIL else 1.0
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    n = 9
    pts = []
    for i in range(n):
        t = i / (n - 1.0)
        ## A curva: a cauda arrasta atrás e o corpo sobe até o peito. O seno da
        ## fase caminha pela curva — é a onda passando pelo corpo, e é isso que
        ## faz a serpente "andar" sem ter perna.
        x = (-0.38 + 0.62 * t) * frente * curto + avanca * t
        y = 0.055 + ergue * (t ** 1.55)
        x += math.sin((t * 2.4 - fase * math.tau)) * onda * (1.0 - t * 0.5) * \
            (1.0 if vista == PERFIL else 0.45)
        y += math.cos((t * 2.4 - fase * math.tau)) * onda * 0.35 * t
        pts.append((x, y))
    raio = esp.get("grossura", 1.0)
    for i in range(n - 1):
        t = i / (n - 2.0)
        r0 = (0.034 + 0.090 * math.sin(min(1.0, t + 0.15) * math.pi * 0.85)) * raio
        r1 = (0.034 + 0.090 * math.sin(min(1.0, (t + 0.15) + 0.12) * math.pi * 0.85)) * raio
        cena.capsula(pts[i], pts[i + 1], r0, r1, mat, cor["corpo"], z=i * 0.1)
        if esp.get("barbatana") and 1 <= i <= n - 3:
            p = pts[i]
            cena.capsula(p, (p[0] - 0.04 * frente * curto, p[1] + 0.075), 0.020, 0.004,
                         "osso", cor.get("barbatana", "#cfe0e6"), z=i * 0.1 - 0.05)
    if esp.get("asa_wyrm"):
        meio = pts[int(n * 0.62)]
        for lado, z in ((-1, -0.6), (1, 1.4)):
            _asa(cena, esp, meio, lado, 0.4, vista, esp.get("envergadura", 0.40), z,
                 frente, curto)
    cab = pts[-1]
    ang = math.atan2(cab[1] - pts[-2][1], cab[0] - pts[-2][0])
    cabeca = (cab[0] + math.cos(ang) * 0.05 * curto, cab[1] + math.sin(ang) * 0.05)
    _cabeca_bicho(cena, esp, cabeca, vista, frente, curto, boca, z=2.0)
    return cena


def _serpente_caida(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "escama")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    pts = [(-0.40, 0.045), (-0.20, 0.075), (0.04, 0.050), (0.24, 0.080), (0.42, 0.055)]
    raio = esp.get("grossura", 1.0)
    for i in range(len(pts) - 1):
        cena.capsula(pts[i], pts[i + 1], 0.060 * raio, 0.055 * raio, mat,
                     cor["corpo"], z=i * 0.1)
    r = esp.get("cranio", 0.080)
    cena.elipse((0.50, 0.050), r * 1.05, r * 0.80, mat,
                cor.get("cabeca", cor["corpo"]), z=1.0)
    cena.marca([(0.50, 0.062), (0.54, 0.062)], cor.get("pupila", "#1a1410"), 0.012)
    return cena


# --- AMORFO -----------------------------------------------------------------------
#
# Geleiforme, eco, espírito, sopro. Não tem osso: tem VOLUME que espreme e
# estica. O ciclo de caminhada é o pulo curto de gelatina, e o "braço" é um
# pseudópode que só existe no golpe.

def amorfo(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "gosma")
    largura = esp.get("largura", 1.0)
    espreme, estica, avanca, alto = 0.0, 0.0, 0.0, 0.0
    balanca = 0.0
    braco = 0.0
    if pose == "andar":
        ## Espremer no contato e esticar na passagem: é o mesmo tempo da
        ## caminhada dos bípedes, para o grupo andar junto em campo.
        espreme = max(0.0, _cos(fase)) * 0.16 * _amp(esp)
        ## Correndo, o corpo inteiro muda de atitude, e não só de amplitude: com
        ## a amplitude sozinha há fases (as de cruzamento) em que correr sai
        ## IDÊNTICO a andar — a conferência pegou três espécies assim. O que
        ## separa os dois em TODO quadro é esta atitude constante.
        if esp.get("correr"):
            avanca += 0.05
        ## O balanço para o lado separa as duas passagens (0,25 e 0,75), que
        ## sem ele eram a mesma imagem — o amorfo não tem perna para trocar.
        balanca = _seno(fase) * 0.035
        estica = max(0.0, -_cos(fase)) * 0.16
        alto = _sobe(fase, 0.030)
    elif pose == "guarda":
        espreme = 0.20
    elif pose == "golpe":
        estica, avanca, braco = 0.10, 0.06, 1.0
    elif pose == "dano":
        espreme, avanca = 0.14, -0.06
    elif pose == "magia":
        estica, alto = 0.14, 0.05
        braco = 0.6
    elif pose == "derrota":
        return _amorfo_caido(esp, vista)

    frente = 1 if vista != COSTAS else -1
    cena = Cena(esp["altura"], semente=esp.get("semente", 0),
                centro=avanca * 0.5 + balanca, alto=None)
    h = 1.0 - espreme + estica
    larg = (1.0 + espreme * 1.4 - estica * 0.8) * largura
    if esp.get("manto"):
        _manto(cena, esp, h, larg, vista, frente, fase, pose)
    else:
        corpo = cor["corpo"]
        ## Base ESPALHADA no chão e topo estreito: gelatina pesa. Duas elipses
        ## centradas davam um ovo, e ovo não lê como criatura mole — a silhueta
        ## precisa dizer que ela escorre para os lados onde toca o chão.
        cena.elipse((0.0, h * 0.17), 0.345 * larg, h * 0.20, mat, corpo, z=-0.05)
        cena.elipse((0.0, h * 0.42), 0.295 * larg, h * 0.40, mat, corpo, z=0.0)
        cena.elipse((0.0, h * 0.74), 0.215 * larg, h * 0.26, mat, corpo, z=0.05)
        ## O pingo que escorre de um lado: quebra a simetria, e é o detalhe que
        ## mais faz a coisa parecer viva parada. Fica ATRÁS da massa (z < 0) —
        ## na frente ele lia como um braço, e o geleiforme ganhava membro.
        cena.capsula((0.19 * larg, h * 0.46), (0.25 * larg, h * 0.20),
                     0.050 * larg, 0.032 * larg, mat, corpo, z=-0.08)
        ## O miolo mais claro: gelatina é translúcida, e sem o miolo ela lê como
        ## pedra arredondada.
        if esp.get("miolo", True):
            cena.elipse((-0.03, h * 0.46), 0.17 * larg, h * 0.22, mat,
                        cor.get("miolo", corpo), z=0.2)
        ## As bolhas ficam DENTRO da massa: entraram como peça sólida por cima e
        ## saíram como pérolas coladas na superfície — o corpo virou um ovo de
        ## enfeite. Mancha translúcida é o que lê como bolha suspensa na
        ## gelatina, que é o que elas são.
        for i, (dx, dy, rr) in enumerate(esp.get("bolhas", [])):
            cena.mancha((dx, h * dy), rr * larg * 0.8, rr * 0.8,
                        cor.get("bolha", corpo), alfa=0.26)
    if braco:
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            base = (lado * 0.18 * larg, h * 0.55)
            ponta = (base[0] + lado * 0.20 * braco * (1 if vista != PERFIL else frente),
                     base[1] + 0.05)
            cena.capsula(base, ponta, 0.055, 0.030, mat, cor.get("pseudopode", cor["corpo"]),
                         z=1.0)
    ## Quem tem manto já ganhou os olhos dentro do capuz; pintar os de baixo
    ## de novo dava um eco de TRÊS olhos, e três olhos num manto lê como outro
    ## bicho — apareceu na primeira folha de contato dos nove planos.
    if vista != COSTAS and not esp.get("manto"):
        olho = cor.get("olho", "#ffe9a6")
        r = esp.get("olho_r", 0.055)
        if esp.get("um_olho"):
            cena.olho((0.0, h * 0.62), r, olho, cor.get("pupila", "#1b1a24"))
        else:
            for lado in (-1, 1):
                cena.olho((lado * 0.085 * larg + (0.02 * frente if vista == PERFIL else 0),
                           h * 0.62), r * 0.8, olho, cor.get("pupila", "#1b1a24"))
    return cena


def _manto(cena, esp, h, larg, vista, frente, fase, pose):
    """O eco: um manto com capuz e nada dentro. O corpo é o PANO."""
    cor = esp["cores"]
    pano = cor.get("manto", cor["corpo"])
    ombro = (0.0, h * 0.70)
    barra = h * 0.10
    balanca = _seno(fase, 0.25) * 0.035 if pose in ("andar", "magia") else 0.0
    cena.poligono([(-0.15 * larg, h * 0.74), (0.15 * larg, h * 0.74),
                   (0.26 * larg + balanca, barra), (0.10 * larg, barra - 0.02),
                   (-0.10 * larg, barra - 0.02), (-0.26 * larg + balanca, barra)],
                  "pano", pano, z=0.0, esp=0.55, raio=0.030)
    cena.capsula((0.0, h * 0.30), ombro, 0.16 * larg, 0.17 * larg, "pano", pano, z=0.1)
    capuz = (0.0, h * 0.86)
    cena.elipse(capuz, 0.135 * larg, 0.145, "pano", cor.get("capuz", pano), z=0.4)
    if vista != COSTAS:
        cena.mancha((capuz[0] + 0.02 * frente, capuz[1] - 0.01), 0.085 * larg, 0.095,
                    cor.get("vao", "#0b0d14"))
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            cena.olho((capuz[0] + (0.02 * frente if vista == PERFIL else lado * 0.045),
                       capuz[1] + 0.005), 0.030, cor.get("olho", "#9fe8ff"),
                      brilho=False)
    if esp.get("maos"):
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            m = (lado * 0.20 * larg * (frente if vista == PERFIL else 1), h * 0.48)
            cena.elipse(m, 0.040, 0.040, "osso", cor.get("mao", "#d9d2c0"), z=0.6)


def _amorfo_caido(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "gosma")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    if esp.get("manto"):
        cena.poligono([(-0.34, 0.010), (0.30, 0.020), (0.36, 0.090), (-0.28, 0.075)],
                      "pano", cor.get("manto", cor["corpo"]), z=0.0, esp=0.45, raio=0.03)
        cena.elipse((0.30, 0.070), 0.115, 0.090, "pano",
                    cor.get("capuz", cor["corpo"]), z=0.3)
        return cena
    ## A poça: o volume some e sobra a mancha com duas bolhas. Um amorfo
    ## "deitado" seria o mesmo desenho de pé, e o jogador não veria a derrota.
    cena.elipse((0.0, 0.055), 0.36, 0.055, mat, cor["corpo"], z=0.0)
    cena.elipse((-0.12, 0.070), 0.13, 0.045, mat, cor.get("miolo", cor["corpo"]), z=0.1)
    cena.elipse((0.16, 0.065), 0.09, 0.035, mat, cor.get("miolo", cor["corpo"]), z=0.1)
    return cena


# --- FUNGO ------------------------------------------------------------------------
#
# Chapéu Cinzento, Mãe-Esporo, Sopro de Mofo. Chapéu por cima, pé grosso
# embaixo, duas perninhas e braços de talo. Anda gingando, e é o gingado que o
# separa do amorfo à distância.

def fungo(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    largura = esp.get("largura", 1.0)
    ging, alto, avanca, agacha, bracos = 0.0, 0.0, 0.0, 0.0, 0.0
    if pose == "andar":
        ging = _seno(fase) * 0.10 * _amp(esp)
        alto = _sobe(fase, 0.016)
        ## Correndo, o corpo inteiro muda de atitude, e não só de amplitude: com
        ## a amplitude sozinha há fases (as de cruzamento) em que correr sai
        ## IDÊNTICO a andar — a conferência pegou três espécies assim. O que
        ## separa os dois em TODO quadro é esta atitude constante.
        if esp.get("correr"):
            avanca += 0.045
            agacha += 0.02
    elif pose == "guarda":
        agacha, bracos = 0.06, 0.8
    elif pose == "golpe":
        avanca, bracos, agacha = 0.05, 1.4, 0.03
    elif pose == "dano":
        avanca, agacha, ging = -0.05, 0.05, -0.12
    elif pose == "magia":
        bracos, alto = 1.1, 0.03
    elif pose == "derrota":
        return _fungo_caido(esp, vista)
    frente = 1 if vista != COSTAS else -1
    cena = Cena(esp["altura"], semente=esp.get("semente", 0), centro=avanca * 0.6,
                alto=None)
    ## Talo curto e grosso, perna à mostra: o primeiro fungo saiu com um talo
    ## comprido e fino e lia como um cogumelo de figura, não como bicho que
    ## anda. O chapéu tem de pesar sobre um corpo baixo.
    talo_y = 0.54 - agacha
    cena.capsula((0.0, 0.15), (ging * 0.5, talo_y), 0.132 * largura, 0.108 * largura,
                 "fungo", cor.get("talo", cor["corpo"]), z=0.0)
    # perninhas
    for lado, z in ((-1, -0.4), (1, 0.6)):
        base = (lado * 0.058 * largura, 0.17)
        ## A perninha do fungo tambem sai da ficha (06/10/2026). O 0,5 era
        ## cravado aqui, como o 0,38 era no colosso: o plano TEM perna — o
        ## comentario acima diz "perna a mostra" — e declarar a passada de um
        ## fungo nao fazia nada.
        ##
        ## SEM `_amp`, E E DELIBERADO: os outros tres planos que andam ampliam
        ## a perna na corrida, e o fungo nunca ampliou. Por `_amp` aqui mudaria
        ## o desenho de corrida das duas especies de fungo que ja existem, e
        ## isso e outra decisao, de outro dia. Nao e esquecimento — quem vier
        ## "consertar" isto esta mudando arte, nao arrumando codigo.
        abre = esp.get("passada", PASSADA_PADRAO["fungo"])
        ang = (_cos(fase) * abre * (-lado)) if pose == "andar" else lado * 0.12
        pe = _proj(vista, base, ang * frente, 0.17, lado)
        pe = (pe[0], max(0.0, pe[1]))
        cena.capsula(base, pe, 0.038, 0.032, "fungo", cor.get("talo", cor["corpo"]), z=z)
        cena.capsula(pe, (pe[0] + 0.036 * frente * (vista == PERFIL), max(0.008, pe[1])),
                     0.030, 0.032, "fungo", cor.get("pe", cor.get("talo", cor["corpo"])),
                     z=z + 0.05)
    # bracinhos de talo
    for lado, z in ((-1, -0.3), (1, 1.2)):
        base = (lado * 0.095 * largura, talo_y - 0.10)
        ponta = (base[0] + lado * 0.10 + bracos * 0.06 * frente,
                 base[1] + bracos * 0.10 - 0.06)
        cena.capsula(base, ponta, 0.028, 0.020, "fungo", cor.get("braco", cor["corpo"]), z=z)
    # chapéu
    ch = (ging, talo_y + 0.07)
    raio = esp.get("chapeu", 0.34) * largura
    cena.elipse(ch, raio, raio * esp.get("chapeu_alto", 0.62), "fungo",
                cor.get("chapeu", cor["corpo"]), z=1.0)
    for i, (dx, dy, rr) in enumerate(esp.get("pintas", [])):
        cena.mancha((ch[0] + dx * raio, ch[1] + dy * raio), rr * raio, rr * raio * 0.8,
                    cor.get("pinta", "#efe3cf"))
    if esp.get("lamela"):
        cena.capsula((ch[0] - raio * 0.75, ch[1] - raio * 0.30),
                     (ch[0] + raio * 0.75, ch[1] - raio * 0.30), 0.028, 0.028,
                     "fungo", cor.get("lamela", "#c9b79b"), z=0.9, achata=0.35)
    if vista != COSTAS:
        r = esp.get("olho_r", 0.038)
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            cena.olho((ging * 0.5 + (0.03 * frente if vista == PERFIL else lado * 0.055),
                       talo_y - 0.10), r, cor.get("olho", "#2b2118"),
                      cor.get("pupila"), brilho=False)
    return cena


def _fungo_caido(esp, vista):
    cor = esp["cores"]
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    raio = esp.get("chapeu", 0.30)
    cena.capsula((-0.26, 0.070), (0.10, 0.060), 0.085, 0.075, "fungo",
                 cor.get("talo", cor["corpo"]), z=0.0)
    cena.elipse((0.26, 0.075), raio * 0.75, raio * 0.52, "fungo",
                cor.get("chapeu", cor["corpo"]), z=0.5, rot=1.2)
    cena.marca([(-0.02, 0.085), (0.04, 0.085)], cor.get("pupila", "#2b2118"), 0.012)
    return cena


# --- PEIXE ------------------------------------------------------------------------
#
# Cardume: bote prateado, peixe-lanterna, lambedor. Flutua e balança a cauda.

def peixe(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "escama")
    alto = esp.get("voo", 0.18)
    rabo = _cos(fase) * 0.35 * _amp(esp)
    incl, avanca, boca = 0.0, 0.0, 0.0
    if pose == "andar":
        alto += 0.02 * _cos(fase)
        ## Correndo, o corpo inteiro muda de atitude, e não só de amplitude: com
        ## a amplitude sozinha há fases (as de cruzamento) em que correr sai
        ## IDÊNTICO a andar — a conferência pegou três espécies assim. O que
        ## separa os dois em TODO quadro é esta atitude constante.
        if esp.get("correr"):
            incl -= 0.10
            avanca += 0.04
    elif pose == "golpe":
        incl, avanca, boca = -0.18, 0.07, 1.0
    elif pose == "guarda":
        incl, alto = 0.15, alto - 0.03
    elif pose == "dano":
        incl, avanca = 0.28, -0.06
    elif pose == "magia":
        incl, boca, alto = -0.25, 1.0, alto + 0.05
    elif pose == "derrota":
        return _peixe_caido(esp, vista)
    frente = 1 if vista != COSTAS else -1
    curto = 0.32 if vista != PERFIL else 1.0
    if pose == "andar":
        ## O corpo embica para cima e para baixo com a cauda: sem isto as duas
        ## passagens da cauda (no meio do curso) eram a mesma imagem.
        incl += _seno(fase) * 0.10
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    largura = esp.get("largura", 1.0)
    corpo_y = 0.42
    cauda = (-0.30 * frente * curto, corpo_y + rabo * 0.10 + incl * 0.2)
    meio = (-0.02 * frente * curto, corpo_y)
    focinho = (0.26 * frente * curto, corpo_y - incl * 0.25)
    cena.capsula(cauda, meio, 0.055 * largura, 0.125 * largura, mat, cor["corpo"], z=0.0)
    cena.capsula(meio, focinho, 0.125 * largura, 0.070 * largura, mat, cor["corpo"], z=0.05)
    cena.capsula((meio[0], meio[1] - 0.04), (focinho[0] - 0.05 * frente * curto,
                                             focinho[1] - 0.035),
                 0.075 * largura, 0.050 * largura, mat, cor.get("ventre", cor["corpo"]),
                 z=0.1)
    # cauda em leque
    ponta = (cauda[0] - 0.13 * frente * curto, cauda[1] + rabo * 0.06)
    cena.poligono([cauda, (ponta[0], ponta[1] + 0.13), (ponta[0] - 0.03 * frente, ponta[1]),
                   (ponta[0], ponta[1] - 0.12)], "escama", cor.get("barbatana", "#9fd6e6"),
                  z=-0.2, esp=0.18)
    # dorsal e peitorais
    cena.poligono([(meio[0] + 0.06 * frente * curto, meio[1] + 0.11),
                   (meio[0] - 0.02 * frente * curto, meio[1] + 0.20),
                   (meio[0] - 0.12 * frente * curto, meio[1] + 0.10)],
                  "escama", cor.get("barbatana", "#9fd6e6"), z=0.2, esp=0.16)
    for lado, z in ((-1, -0.3), (1, 0.6)):
        b = (meio[0] + 0.04 * frente * curto, meio[1] - 0.02)
        cena.poligono([b, (b[0] - 0.07 * frente * curto + lado * 0.05, b[1] - 0.09),
                       (b[0] - 0.11 * frente * curto + lado * 0.02, b[1] + 0.01)],
                      "escama", cor.get("barbatana", "#9fd6e6"), z=z, esp=0.14)
    if boca:
        cena.capsula(focinho, (focinho[0] + 0.05 * frente * curto, focinho[1] - 0.05),
                     0.048, 0.030, mat, cor.get("goela", "#5b1f25"), z=0.15)
    if esp.get("lanterna"):
        haste = (focinho[0] - 0.02 * frente * curto, focinho[1] + 0.16)
        cena.capsula((meio[0] + 0.06 * frente * curto, meio[1] + 0.09), haste,
                     0.016, 0.010, mat, cor.get("haste", "#3a4a52"), z=0.3)
        cena.elipse(haste, 0.045, 0.045, "gosma", cor.get("luz", "#ffe9a6"), z=0.4)
        cena.mancha(haste, 0.070, 0.070, cor.get("luz", "#ffe9a6"), alfa=0.30)
    if vista != COSTAS:
        cena.olho((focinho[0] - 0.06 * frente * curto, focinho[1] + 0.035), 0.030,
                  cor.get("olho", "#f4f7f8"), cor.get("pupila", "#141a1e"))
    if esp.get("dentes_peixe"):
        for i in range(3):
            x = focinho[0] - i * 0.035 * frente * curto
            cena.marca([(x, focinho[1] - 0.035), (x + 0.012 * frente, focinho[1] - 0.065),
                        (x + 0.026 * frente, focinho[1] - 0.035)], "#f2ece0", fechado=True)
    return cena


def _peixe_caido(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "escama")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    ## De barriga para cima: o desenho universal de peixe morto.
    cena.capsula((-0.26, 0.055), (0.22, 0.050), 0.055, 0.095, mat, cor["corpo"], z=0.0)
    cena.capsula((-0.20, 0.075), (0.18, 0.072), 0.045, 0.070, mat,
                 cor.get("ventre", cor["corpo"]), z=0.1)
    cena.poligono([(-0.26, 0.050), (-0.40, 0.100), (-0.37, 0.045), (-0.40, 0.010)],
                  "escama", cor.get("barbatana", "#9fd6e6"), z=-0.1, esp=0.16)
    cena.olho((0.16, 0.070), 0.026, "#e8eef0", "#141a1e", brilho=False)
    return cena


# --- LARVA ------------------------------------------------------------------------
#
# Larva de Casca, lambedor de casco. Segmentos que se comprimem da frente para
# trás — a onda de peristalse é a caminhada.

def larva(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "carne")
    ergue, avanca, boca = 0.0, 0.0, 0.0
    if esp.get("correr"):
        ergue, avanca = 0.05, 0.04
    if pose == "golpe":
        ergue, avanca, boca = 0.16, 0.06, 1.0
    elif pose == "guarda":
        ergue = -0.03
    elif pose == "dano":
        ergue, avanca = 0.05, -0.06
    elif pose == "magia":
        ergue, boca = 0.20, 1.0
    elif pose == "derrota":
        return _larva_caida(esp, vista)
    frente = 1 if vista != COSTAS else -1
    curto = 0.34 if vista != PERFIL else 1.0
    cena = Cena(esp["altura"], semente=esp.get("semente", 0), centro=avanca * 0.5)
    n = esp.get("aneis", 6)
    largura = esp.get("largura", 1.0)
    for i in range(n):
        t = i / (n - 1.0)
        onda = math.sin(t * 3.4 - fase * math.tau) * 0.035 * _amp(esp)
        x = (-0.34 + 0.64 * t) * frente * curto
        y = 0.115 + onda * 0.5 + ergue * (t ** 2)
        r = (0.115 + 0.040 * math.sin(t * math.pi)) * largura * (1.0 - 0.22 * t)
        cena.elipse((x, y), r * 1.02, r, mat,
                    cor["corpo"] if i % 2 == 0 else cor.get("anel", cor["corpo"]),
                    z=i * 0.1)
    cab = ((-0.34 + 0.64) * frente * curto + 0.07 * frente * curto,
           0.115 + ergue + 0.02)
    cena.elipse(cab, 0.115 * largura, 0.105 * largura, mat,
                cor.get("cabeca", cor["corpo"]), z=n * 0.1)
    if boca:
        cena.mancha((cab[0] + 0.045 * frente * curto, cab[1] - 0.015), 0.050, 0.045,
                    cor.get("goela", "#4a1220"))
        for lado in (-1, 1):
            cena.marca([(cab[0] + 0.02 * frente, cab[1] + lado * 0.035),
                        (cab[0] + 0.095 * frente, cab[1] + lado * 0.070)],
                       cor.get("presa", "#efe6d2"), 0.014)
    if vista != COSTAS:
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            cena.olho((cab[0] + (0.035 * frente if vista == PERFIL else lado * 0.040),
                       cab[1] + 0.030), 0.024, cor.get("olho", "#1d1a16"), brilho=False)
    return cena


def _larva_caida(esp, vista):
    cor = esp["cores"]
    mat = esp.get("material", "carne")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    ## Enrolada: larva morta encolhe. Um cordão reto no chão lê como cordão.
    for i in range(6):
        a = math.pi * (0.15 + i * 0.17)
        x = math.cos(a) * 0.20
        y = 0.075 + math.sin(a) * 0.045
        cena.elipse((x, y), 0.072 - i * 0.004, 0.066 - i * 0.004, mat,
                    cor["corpo"] if i % 2 == 0 else cor.get("anel", cor["corpo"]), z=i * 0.1)
    return cena


# --- COLOSSO ----------------------------------------------------------------------
#
# Guardião de pedra, colosso, monolito, cantor. Bípede de PEDRA: ombro enorme,
# cabeça pequena, mão maior que a cabeça. A proporção curta é o que diz "pesado"
# — um colosso com proporção de gente só parece gente grande.

def colosso(esp, pose, vista, fase=0.0):
    cor = esp["cores"]
    mat = esp.get("material", "pedra")
    largura = esp.get("largura", 1.25)
    if pose == "derrota":
        return _colosso_caido(esp, vista)
    frente = 1 if vista != COSTAS else -1
    ## CURVADO, e não ereto. Um colosso em pé com proporção de gente é só uma
    ## pessoa grande; o que diz "pedra que anda" é o tronco caído para a frente,
    ## o ombro acima da cabeça e o braço comprido de nó dos dedos na altura do
    ## joelho. É a mesma silhueta da folha desenhada `mons_golem`.
    agacha, incl, avanca, alto = 0.0, 0.26, 0.0, 0.0
    b_e, b_d, c_e, c_d = 0.30, -0.18, 0.22, 0.20
    coxa_e, coxa_d = 0.12, -0.12
    if pose == "andar":
        if esp.get("correr"):
            incl += 0.08
            avanca += 0.05
        ## A passada do colosso sai da FICHA, como a do bípede e a do
        ## quadrúpede (06/10/2026).
        ##
        ## Até aqui o ângulo era 0,38 cravado, e `esp["passada"]` não era
        ## consultada neste plano: declarar a passada de um colosso na tabela
        ## não fazia nada, e o número ficava de enfeite. Medido antes de mexer —
        ## injetando `passada=0.28` no Colosso e no Guardião de Pedra, os oito
        ## quadros saíam IDÊNTICOS, pé por pé.
        ##
        ## O padrão continua 0,38 para que as seis espécies de colosso que já
        ## existem não mudem um pixel: quem não declara anda como sempre andou.
        ## E a escala é a mesma das outras — colosso pisa curto (0,28 a 0,36) e
        ## bípede pisa longo (0,50 a 0,68), que é o corpo contando a ficha.
        abre = esp.get("passada", PASSADA_PADRAO["colosso"]) * _amp(esp)
        coxa_e = _cos(fase) * abre
        coxa_d = -_cos(fase) * abre
        b_e, b_d = -coxa_d * 0.35, -coxa_e * 0.35
        alto = _sobe(fase, 0.012)
    elif pose == "guarda":
        agacha, b_e, c_e, b_d, c_d = 0.05, -0.85, 1.25, -0.60, 1.35
    elif pose == "golpe":
        agacha, incl, avanca = 0.04, 0.22, 0.05
        b_e, c_e, b_d, c_d = 1.55, 0.15, -0.70, 0.60
        coxa_e, coxa_d = 0.45, -0.35
    elif pose == "dano":
        agacha, incl, avanca = 0.03, -0.25, -0.04
        b_e, c_e, b_d, c_d = -0.80, 0.45, -1.00, 0.35
    elif pose == "magia":
        incl, b_e, c_e, b_d, c_d = -0.08, -1.45, 0.30, -1.25, 0.45
    ## O colosso GINGA de um pé para o outro: peso demais para passar a perna
    ## reta. É também o que separa as duas passagens, que de outro modo tinham
    ## as duas pernas no meio e saíam iguais.
    ginga = _seno(fase) * 0.025 if pose == "andar" else 0.0
    cena = Cena(esp["altura"], semente=esp.get("semente", 0),
                centro=avanca * (1 if vista == PERFIL else 0.3) + ginga,
                alto=None)
    fino = 0.86 if vista == PERFIL else 1.0
    quadril = (0.0, 0.420 - agacha + alto)
    peito = _gira(quadril, math.pi + incl * frente, 0.200)
    ombro = _gira(quadril, math.pi + incl * frente, 0.300)
    lados = [("e", -1, 0.0), ("d", 1, 2.0)] if vista != PERFIL else \
            [("d", 1, -2.0), ("e", -1, 2.0)]
    for nome, lado, z in lados:
        ang = (coxa_e if nome == "e" else coxa_d) * frente
        base = (quadril[0] + (lado * 0.095 * largura if vista != PERFIL else lado * 0.012),
                quadril[1])
        joelho = _proj(vista, base, ang, 0.180, lado)
        pe = _proj(vista, joelho, ang * 0.4, 0.195, lado)
        pe = (pe[0], max(0.0, pe[1]))
        ## Cápsula, e não bloco. O bloco foi tentado e reprovado na folha de
        ## contato: quatro pontos com relevo próprio não ENCOSTAM um no outro, e
        ## o colosso saiu como um monte de lajes soltas. A pedra volta pela
        ## textura e pelas lascas do ombro, não pela quina de cada peça.
        cena.capsula(base, joelho, 0.092 * largura, 0.080 * largura, mat,
                     cor.get("perna", cor["corpo"]), z=z - 0.4)
        cena.capsula(joelho, pe, 0.082 * largura, 0.074 * largura, mat,
                     cor.get("perna", cor["corpo"]), z=z - 0.3)
        cena.capsula(pe, (pe[0] + 0.080 * frente * (vista == PERFIL), max(0.014, pe[1])),
                     0.062, 0.058, mat, cor.get("pe", cor["corpo"]), z=z - 0.2)
    ## Tronco em UMA peça do quadril ao ombro: em duas, a emenda aparecia como
    ## uma linha no meio do peito.
    cena.capsula(quadril, ombro, 0.122 * largura * fino, 0.158 * largura * fino, mat,
                 cor["corpo"], z=0.0)
    if esp.get("nucleo"):
        ## O núcleo é uma JOIA no peito, não um buraco. Na primeira versão ele
        ## tinha o dobro deste raio e um halo forte por cima, e o colosso saía
        ## com um prato branco no lugar do tronco.
        nx = 0.02 * frente if vista == PERFIL else 0.0
        cena.elipse((nx, peito[1] + 0.02), 0.038, 0.038, "agua",
                    cor.get("nucleo", "#2f8fb8"), z=4.0)
        cena.mancha((nx, peito[1] + 0.028), 0.016, 0.016,
                    cor.get("brilho_nucleo", "#cdf3ff"), alfa=0.85)
    for nome, lado, z in lados:
        ang = (b_e if nome == "e" else b_d) * frente
        cot = (c_e if nome == "e" else c_d) * frente
        base = (ombro[0] + (lado * 0.155 * largura if vista != PERFIL else lado * 0.020),
                ombro[1] - 0.010)
        cotovelo = _proj(vista, base, ang, 0.225, lado, 0.55)
        mao = _proj(vista, cotovelo, ang + cot, 0.205, lado, 0.55)
        cena.elipse((base[0], base[1] + 0.022), 0.112 * largura, 0.092 * largura,
                    mat, cor.get("ombreira", cor["corpo"]), z=z + 1.7)
        ## As lascas do ombro: três chapas angulares. São ELAS que dizem pedra
        ## — o corpo pode ser redondo, desde que a quina exista em algum lugar.
        for i in (-1, 0, 1):
            a = (base[0] + i * 0.048 * largura, base[1] + 0.062)
            cena.poligono([a, (a[0] + 0.042 * largura, a[1] - 0.026),
                           (a[0] - 0.026 * largura, a[1] - 0.038)], mat,
                          cor.get("lasca", cor.get("ombreira", cor["corpo"])),
                          z=z + 1.75, esp=0.55, raio=0.018)
        cena.capsula(base, cotovelo, 0.084 * largura, 0.074 * largura, mat,
                     cor.get("braco", cor["corpo"]), z=z + 1.6)
        cena.capsula(cotovelo, mao, 0.076 * largura, 0.068 * largura, mat,
                     cor.get("braco", cor["corpo"]), z=z + 1.65)
        cena.elipse(mao, 0.086 * largura, 0.080 * largura, mat,
                    cor.get("mao", cor["corpo"]), z=z + 1.8)
    cab = (ombro[0] + 0.02 * frente * (vista == PERFIL), ombro[1] + 0.088)
    r = esp.get("cranio", 0.094)
    ## A cabeça vem DEPOIS do ombro na profundidade (5.0): com 3.0 ela sumia
    ## atrás da ombreira do lado de cá no perfil, e o colosso ficava sem cabeça
    ## justamente na vista que mais aparece em campo.
    cena.elipse(cab, r * (0.90 if vista == PERFIL else 1.0), r * 0.94, mat,
                cor.get("cabeca", cor["corpo"]), z=5.0)
    if esp.get("coroa"):
        for i in range(3):
            x = cab[0] + (i - 1) * r * 0.62
            cena.capsula((x, cab[1] + r * 0.55), (x, cab[1] + r * (1.15 + 0.2 * (i == 1))),
                         r * 0.22, r * 0.10, mat, cor.get("coroa", cor["corpo"]), z=5.2)
    if vista != COSTAS:
        for lado in ((1,) if vista == PERFIL else (-1, 1)):
            cena.olho((cab[0] + (r * 0.35 * frente if vista == PERFIL else lado * r * 0.40),
                       cab[1] + r * 0.10), r * 0.22, cor.get("olho", "#ffcf6b"),
                      brilho=False)
    return cena


def _colosso_caido(esp, vista):
    """Desmorona: o colosso não tomba inteiro, ele vira entulho com um braço
    ainda reconhecível. É o que separa a derrota dele da de um bípede."""
    cor = esp["cores"]
    mat = esp.get("material", "pedra")
    cena = Cena(esp["altura"], semente=esp.get("semente", 0))
    largura = esp.get("largura", 1.25)
    cena.capsula((-0.26, 0.085), (0.18, 0.075), 0.135 * largura, 0.115 * largura, mat,
                 cor["corpo"], z=0.0)
    cena.elipse((0.34, 0.075), 0.082, 0.078, mat, cor.get("cabeca", cor["corpo"]), z=0.5)
    cena.capsula((0.10, 0.100), (-0.06, 0.170), 0.070, 0.062, mat,
                 cor.get("braco", cor["corpo"]), z=0.6)
    cena.elipse((-0.10, 0.195), 0.072, 0.070, mat, cor.get("mao", cor["corpo"]), z=0.65)
    for dx, dy, r in ((-0.42, 0.045, 0.055), (-0.34, 0.100, 0.038), (0.46, 0.040, 0.045),
                      (0.05, 0.030, 0.034)):
        cena.elipse((dx, dy), r, r * 0.85, mat, cor.get("entulho", cor["corpo"]), z=-0.2)
    if esp.get("nucleo"):
        cena.elipse((0.0, 0.110), 0.048, 0.048, "gosma", cor.get("nucleo", "#8fd7ff"), z=0.8)
    return cena
