# -*- coding: utf-8 -*-
# Gera a ilha do mapa-mundi, e CONFERE a propria saida antes de escrever.
#
# A conferencia existe porque este gerador ja produziu uma ilha partida: a
# trilha era tracada com arredondamento e dava passos na DIAGONAL, e o jogo so
# anda em quatro direcoes. O desenho parecia ligado a olho e nao era.
import io, math
from collections import Counter, deque

RAIZ = r"C:\Users\Jennifer\Documents\Codex - Project\RPG do Niwa\Cronicas de Aurethis - Godot"
L, A, E = 36, 24, 3
REG = {'selane': (1, 6), 'ravena': (3, 5), 'marcos': (5, 5), 'vaelthar': (4, 3),
       'elden': (7, 6), 'mirelh': (9, 5), 'mareviva': (10, 7), 'ossos': (2, 2),
       'kernvalt': (5, 1), 'corvan': (8, 2), 'aurethis': (7, 0), 'vurn': (10, 1)}
C = {k: (v[0] * E + 1, v[1] * E + 1) for k, v in REG.items()}
ALTO = ['kernvalt', 'aurethis', 'vurn', 'ossos']
ALT = {'=': 0, 'x': 0, '~': 0, 'm': 1, '1': 1, '#': 1, 'n': 2, '2': 2, 'H': 2}
PISA = set('x~m1n2')

g = [['='] * L for _ in range(A)]


def por(x, y, ch):
    if 0 <= x < L and 0 <= y < A:
        g[y][x] = ch


def disco(cx, cy, r, ch):
    for y in range(A):
        for x in range(L):
            if (x - cx) ** 2 + ((y - cy) * 1.15) ** 2 <= r * r:
                g[y][x] = ch


def passos_4(a, b):
    """As celulas de a ate b, SEMPRE vizinhas de lado — nunca na diagonal."""
    x, y = a
    saida = [(x, y)]
    while (x, y) != b:
        if x != b[0]:
            x += 1 if b[0] > x else -1
            saida.append((x, y))
        if (x, y) != b and y != b[1]:
            y += 1 if b[1] > y else -1
            saida.append((x, y))
    return saida


def faixa(a, b, ch, esp=1):
    for x, y in passos_4(a, b):
        for dy in range(-esp, esp + 1):
            for dx in range(-esp, esp + 1):
                por(x + dx, y + dy, ch)


for c in C.values():
    disco(c[0], c[1], 4.4, 'm')

# Onze arestas para doze regioes: o minimo que mantem a ilha inteira. As duas
# que sairam eram atalhos, e atalho vira trilha paralela que engorda o marrom
# sem levar a lugar novo.
LIG = [('selane', 'ravena'), ('ravena', 'marcos'), ('marcos', 'vaelthar'),
       ('vaelthar', 'ossos'), ('ossos', 'kernvalt'), ('kernvalt', 'aurethis'),
       ('aurethis', 'corvan'), ('corvan', 'vurn'), ('marcos', 'elden'),
       ('elden', 'mirelh'), ('mirelh', 'mareviva')]
for a, b in LIG:
    faixa(C[a], C[b], 'm', 2)
for k in ALTO:
    disco(C[k][0], C[k][1], 3.4, 'n')


def viz(x, y, ch):
    for d in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
        nx, ny = x + d[0], y + d[1]
        if not (0 <= nx < L and 0 <= ny < A) or g[ny][nx] == ch:
            return True
    return False


for x, y in [(x, y) for y in range(A) for x in range(L)
             if g[y][x] == 'm' and viz(x, y, '=')]:
    g[y][x] = 'x'


def rio(a, b):
    x0, y0 = a
    x1, y1 = b
    n = max(abs(x1 - x0), abs(y1 - y0)) * 3 + 1
    for i in range(n + 1):
        t = i / n
        x = int(round(x0 + (x1 - x0) * t + 1.6 * math.sin(t * 7.0)))
        y = int(round(y0 + (y1 - y0) * t))
        if 0 <= x < L and 0 <= y < A and g[y][x] in 'mnx':
            g[y][x] = '~'


rio(C['kernvalt'], C['ravena'])
rio(C['vurn'], C['mareviva'])

# A TRILHA, tambem em passos de quatro direcoes.
for a, b in LIG:
    for x, y in passos_4(C[a], C[b]):
        if g[y][x] == 'n':
            g[y][x] = '2'
        elif g[y][x] in 'm~':
            g[y][x] = '1'

for y in range(A):
    for x in range(L):
        if g[y][x] not in 'mn':
            continue
        if abs((x * 73856093) ^ (y * 19349663)) % 100 < 80:
            g[y][x] = '#' if g[y][x] == 'm' else 'H'

for k, c in C.items():
    for d in ((0, 0), (1, 0), (-1, 0)):
        por(c[0] + d[0], c[1] + d[1], '2' if k in ALTO else '1')

linhas = ["".join(r) for r in g]


# --- A CONFERENCIA, com as regras do jogo ---
def alcancaveis(p):
    vis = {p}
    f = deque([p])
    while f:
        x, y = f.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n in vis or not (0 <= n[0] < L and 0 <= n[1] < A):
                continue
            if linhas[n[1]][n[0]] not in PISA:
                continue
            if abs(ALT[linhas[n[1]][n[0]]] - ALT[linhas[y][x]]) > 1:
                continue
            vis.add(n)
            f.append(n)
    return vis


alc = alcancaveis(C['ravena'])
fora = [k for k, v in C.items() if v not in alc]
assert not fora, "ILHA PARTIDA: %s nao se alcancam a pe" % ", ".join(fora)

p = RAIZ + "\\scripts/mundo/MapaMundo.gd"
s = io.open(p, encoding='utf-8').read()
i = s.index('const MAPA := [\n')
j = s.index('\n]', i)
io.open(p, 'w', encoding='utf-8', newline='\n').write(
    s[:i] + 'const MAPA := [\n' + "\n".join('\t\t"%s",' % r for r in linhas) + s[j:])
c = Counter("".join(linhas))
print("ok, ilha inteira | trilha %d  mata %d  praia %d  rio %d" %
      (c['1'] + c['2'], c['#'] + c['H'], c['x'], c['~']))
