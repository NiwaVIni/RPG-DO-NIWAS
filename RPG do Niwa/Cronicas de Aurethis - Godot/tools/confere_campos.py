# -*- coding: utf-8 -*-
"""Confere um campo de batalha ANTES de ele virar GDScript.

Nao substitui `tests/CenariosTests.gd` — espelha as regras dele para dar um
laco de conserto rapido enquanto os campos estao sendo desenhados. Rodar o
Godot a cada tentativa custa uns quarenta segundos; isto custa um piscar, e um
campo de vinte linhas erra cinco vezes antes de fechar.

A regra continua sendo a suite: um campo so entra no jogo depois de passar LA.
Este arquivo existe para o campo chegar la ja quase certo.

  python tools/confere_campos.py

As regras espelhadas, todas de `CenariosTests`:
  - retangular, e todo caractere e simbolo conhecido
  - pelo menos 40 casas pisaveis
  - CONEXO: da para andar de qualquer pisavel a qualquer outra, subindo no
    maximo um degrau por passo (`BattleGrid.DEGRAU_MAXIMO`)
  - 9 pontos por lado, em pelo menos 2 fileiras e 5 colunas
  - nenhum ponto em obstaculo, fora do mapa, ou sobreposto
  - 8 casas livres de reserva num raio de 2 do bloco de partida
  - os dois lados a pelo menos 4 casas
  - custo do caminho ate o contato entre 1 e MOBILIDADE * RODADAS (4 * 3 = 12)
  - segredos em casa pisavel
"""
import heapq
from collections import deque

# Espelha `BattleGrid.SIMBOLOS` e `TERRENOS`.
BLOQUEADO = 9999
SIMBOLOS = {
    ".": ("laje", 0), ",": ("musgo", 0), "x": ("escombro", 0), "~": ("agua", 0),
    "1": ("laje", 1), "2": ("laje", 2), "3": ("laje", 3), "m": ("musgo", 1),
    "#": ("coluna", 1), "H": ("coluna", 2), " ": ("abismo", 0),
}
CUSTO = {"laje": 1, "musgo": 1, "escombro": 2, "agua": 3,
         "coluna": BLOQUEADO, "abismo": BLOQUEADO}
DEGRAU_MAXIMO = 1
MOBILIDADE, RODADAS = 4, 3
PONTOS_POR_LADO = 9
RESERVA_MINIMA, RAIO_DA_RESERVA = 8, 2


class Campo:
    def __init__(self, linhas):
        self.linhas = linhas
        self.h = len(linhas)
        self.w = max(len(l) for l in linhas) if linhas else 0

    def simbolo(self, x, y):
        if 0 <= y < self.h and 0 <= x < len(self.linhas[y]):
            return self.linhas[y][x]
        return " "

    def terreno(self, x, y):
        return SIMBOLOS.get(self.simbolo(x, y), ("abismo", 0))[0]

    def altura(self, x, y):
        return SIMBOLOS.get(self.simbolo(x, y), ("abismo", 0))[1]

    def pisavel(self, x, y):
        return CUSTO[self.terreno(x, y)] < BLOQUEADO

    def pisaveis(self):
        return [(x, y) for y in range(self.h) for x in range(self.w)
                if self.pisavel(x, y)]

    def vizinhos(self, c):
        """Vizinhos ortogonais pisaveis com degrau <= 1 — a regra do jogo."""
        x, y = c
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if not self.pisavel(*n):
                continue
            if abs(self.altura(*n) - self.altura(x, y)) > DEGRAU_MAXIMO:
                continue
            yield n

    def inundar(self, origem):
        vis = {origem}
        fila = deque([origem])
        while fila:
            for n in self.vizinhos(fila.popleft()):
                if n not in vis:
                    vis.add(n); fila.append(n)
        return vis

    def custo_ate(self, origem, destino):
        """Dijkstra pelo custo do terreno de DESTINO, como o pathfinder faz."""
        dist = {origem: 0}
        fila = [(0, origem)]
        while fila:
            d, c = heapq.heappop(fila)
            if c == destino:
                return d
            if d > dist.get(c, 1 << 30):
                continue
            for n in self.vizinhos(c):
                nd = d + CUSTO[self.terreno(*n)]
                if nd < dist.get(n, 1 << 30):
                    dist[n] = nd
                    heapq.heappush(fila, (nd, n))
        return -1


def conferir(nome, linhas, aliados, inimigos, segredos=()):
    """Devolve a lista de problemas. Vazia = o campo passa."""
    p = []
    c = Campo(linhas)

    if len({len(l) for l in linhas}) != 1:
        p.append("linhas de larguras diferentes: %s"
                 % sorted({len(l) for l in linhas}))
    desconhecidos = {ch for l in linhas for ch in l} - set(SIMBOLOS)
    if desconhecidos:
        p.append("simbolos desconhecidos: %s" % sorted(desconhecidos))

    pis = c.pisaveis()
    if len(pis) < 40:
        p.append("so %d casas pisaveis (minimo 40)" % len(pis))
    if pis:
        alc = c.inundar(pis[0])
        if len(alc) != len(pis):
            ilhas = sorted(set(pis) - alc)
            p.append("mapa NAO conexo: %d casas ilhadas, ex. %s"
                     % (len(ilhas), ilhas[:6]))
    else:
        alc = set()

    for pontos, quem in ((aliados, "grupo"), (inimigos, "inimigo")):
        if len(pontos) < PONTOS_POR_LADO:
            p.append("%s tem %d pontos (minimo %d)"
                     % (quem, len(pontos), PONTOS_POR_LADO))
        if len({y for _, y in pontos}) < 2 or len({x for x, _ in pontos}) < 5:
            p.append("%s: pontos em %d fileiras e %d colunas (minimo 2 e 5)"
                     % (quem, len({y for _, y in pontos}),
                        len({x for x, _ in pontos})))
        # Reserva: casas livres perto do bloco, para a substituicao em campo.
        perto = set()
        for (px, py) in pontos:
            for dy in range(-RAIO_DA_RESERVA, RAIO_DA_RESERVA + 1):
                for dx in range(-RAIO_DA_RESERVA, RAIO_DA_RESERVA + 1):
                    n = (px + dx, py + dy)
                    if c.pisavel(*n) and n not in pontos:
                        perto.add(n)
        if len(perto) < RESERVA_MINIMA:
            p.append("%s: so %d casas de reserva perto do bloco (minimo %d)"
                     % (quem, len(perto), RESERVA_MINIMA))

    vistos = {}
    for lado, quem in ((aliados, "grupo"), (inimigos, "inimigo")):
        for pt in lado:
            if not c.pisavel(*pt):
                p.append("%s nasce em obstaculo/fora: %s (%r)"
                         % (quem, pt, c.simbolo(*pt)))
            elif pt not in alc:
                p.append("%s nasce ilhado do mapa principal: %s" % (quem, pt))
            if pt in vistos:
                p.append("ponto repetido: %s" % (pt,))
            vistos[pt] = quem

    if aliados and inimigos:
        mais_perto = min(abs(a[0] - i[0]) + abs(a[1] - i[1])
                         for a in aliados for i in inimigos)
        if mais_perto < 4:
            p.append("os lados comecam a %d casas (minimo 4)" % mais_perto)
        custos = [c.custo_ate(a, i) for a in aliados for i in inimigos]
        validos = [v for v in custos if v > 0]
        menor = min(validos) if validos else -1
        teto = MOBILIDADE * RODADAS
        if menor <= 0:
            p.append("nenhum caminho do grupo ate o inimigo")
        elif menor > teto:
            p.append("contato custa %d (teto %d) — campo grande demais"
                     % (menor, teto))

    for s in segredos:
        if not c.pisavel(*s):
            p.append("segredo em casa nao pisavel: %s" % (s,))

    return p


def perfil(linhas):
    """Assinatura de terreno, para checar que dois campos nao sao iguais."""
    from collections import Counter
    n = Counter()
    for l in linhas:
        for ch in l:
            n[SIMBOLOS.get(ch, ("abismo", 0))[0]] += 1
    total = sum(n.values()) or 1
    return tuple(round(n[k] / total, 2) for k in
                 ("laje", "musgo", "escombro", "agua", "coluna", "abismo"))
