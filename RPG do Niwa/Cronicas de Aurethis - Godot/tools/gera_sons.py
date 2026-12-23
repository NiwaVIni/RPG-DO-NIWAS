"""Gera os efeitos sonoros do jogo em art/sons/*.wav, so com a stdlib.

Autorais por construcao: cada som e uma conta de onda escrita aqui. Rodar da
raiz do projeto Godot:  python tools/gera_sons.py
22050 Hz, 16 bits, mono, com degrau de 8 bits na forma de onda: e o que da a
cara de console de 32 bits sem precisar de amostra nenhuma.
"""
import math, os, random, struct, wave

SR = 22050
random.seed(1999)  # o mesmo arquivo a cada corrida


def nota(freq, dur, forma="quad", vol=0.5, ataque=0.004, queda=None, desliza=0.0, vib=0.0):
    n = int(SR * dur)
    queda = dur if queda is None else queda
    fase, saida, ruido = 0.0, [], 0.0
    for i in range(n):
        t = i / SR
        f = freq * (2 ** (desliza * t / dur)) * (1 + vib * math.sin(2 * math.pi * 6 * t))
        antes = fase
        fase += f / SR
        p = fase % 1.0
        if forma == "quad":
            v = 1.0 if p < 0.5 else -1.0
        elif forma == "pulso":
            v = 1.0 if p < 0.25 else -1.0
        elif forma == "tri":
            v = 4 * abs(p - 0.5) - 1
        elif forma == "sino":
            v = (math.sin(2 * math.pi * fase) + 0.5 * math.sin(2 * math.pi * fase * 2.76)
                 + 0.25 * math.sin(2 * math.pi * fase * 5.4)) / 1.75
        elif forma == "ruido":
            if int(fase) != int(antes) or i == 0:
                ruido = random.uniform(-1, 1)
            v = ruido
        else:
            v = math.sin(2 * math.pi * fase)
        env = min(1.0, t / ataque) * math.exp(-4.0 * t / queda) * min(1.0, (dur - t) / 0.006)
        saida.append(v * env * vol)
    return saida


def soma(*pistas):
    """cada pista e (inicio_em_segundos, amostras)"""
    n = max(int(SR * a) + len(b) for a, b in pistas)
    s = [0.0] * n
    for a, b in pistas:
        k = int(SR * a)
        for i, v in enumerate(b):
            s[k + i] += v
    return s


def eco(s, atraso=0.09, ganho=0.35, vezes=3):
    return soma(*[(atraso * k, [v * ganho ** k for v in s]) for k in range(vezes + 1)])


def grava(nome, s, pico=0.6):
    m = max(1e-6, max(abs(v) for v in s))
    s = [round(v / m * 127) / 127 * pico for v in s]
    os.makedirs("art/sons", exist_ok=True)
    with wave.open(f"art/sons/{nome}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in s))
    print(f"{nome:10s} {len(s) / SR:5.2f}s")


def melodia(notas, passo, forma="pulso", vol=0.4, dur=1.6):
    return [(i * passo, nota(f, passo * dur, forma, vol)) for i, f in enumerate(notas) if f]


DO, RE, MI, FA, SOL, LA, SI = 523.25, 587.33, 659.25, 698.46, 783.99, 880.0, 987.77

grava("cursor", nota(1180, 0.05, "quad", queda=0.05), 0.30)
grava("confirma", soma((0, nota(880, 0.07, "pulso")), (0.055, nota(1318, 0.14, "pulso"))), 0.40)
grava("cancela", soma((0, nota(620, 0.07, "pulso")), (0.055, nota(415, 0.13, "pulso"))), 0.38)
grava("fala", nota(520, 0.028, "tri", queda=0.05), 0.26)
grava("rumo", eco(soma((0, nota(LA, 0.22, "sino")), (0.11, nota(MI * 2, 0.4, "sino")))), 0.42)
grava("passo", nota(900, 0.05, "ruido", queda=0.04, desliza=-1.5), 0.30)
grava("porta", soma((0, nota(1500, 0.10, "ruido", queda=0.08)), (0.09, nota(95, 0.16, "tri"))), 0.45)
grava("golpe", soma((0, nota(5200, 0.16, "ruido", queda=0.13, desliza=-2.5)),
                    (0, nota(190, 0.15, "tri", 0.8, desliza=-1.6))), 0.62)
grava("critico", eco(soma((0, nota(7000, 0.26, "ruido", queda=0.2, desliza=-3)),
                          (0, nota(260, 0.26, "quad", 0.6, desliza=-2.2)),
                          (0.03, nota(1760, 0.2, "sino", 0.4)))), 0.72)
grava("errou", nota(2600, 0.16, "ruido", 0.4, ataque=0.05, queda=0.2, desliza=1.6), 0.32)
grava("magia", eco(soma(*melodia([DO, MI, SOL, SI, DO * 2, MI * 2], 0.05, "tri", 0.4, 3.0),
                        (0, nota(300, 0.5, "seno", 0.4, 0.05, 0.6, 1.5, 0.02)))), 0.50)
grava("cura", eco(soma(*melodia([SOL, SI, RE * 2, SOL * 2], 0.08, "sino", 0.5, 4.0))), 0.48)
grava("apoio", eco(soma(*melodia([RE, LA, RE * 2], 0.07, "tri", 0.5, 3.0))), 0.45)
grava("queda", soma((0, nota(420, 0.55, "pulso", 0.5, queda=0.7, desliza=-2.4)),
                    (0.05, nota(1400, 0.4, "ruido", 0.35, desliza=-2.0))), 0.52)
grava("nivel", eco(soma(*melodia([DO, MI, SOL, DO * 2, SOL, DO * 2], 0.075, "pulso", 0.4, 2.2))), 0.50)
grava("moeda", soma((0, nota(SI * 2, 0.06, "quad")), (0.05, nota(MI * 4, 0.26, "quad"))), 0.32)
grava("bau", eco(soma(*melodia([SOL, LA, SI, RE * 2], 0.09, "pulso", 0.4, 2.0))), 0.45)
grava("encontro", soma((0, nota(220, 0.5, "pulso", 0.5, desliza=1.2, vib=0.03)),
                       (0.02, nota(2400, 0.45, "ruido", 0.35, 0.1, 0.6, 1.0))), 0.55)
grava("vitoria", eco(soma(
    *[(t, nota(f, d, "pulso", 0.38, queda=d * 1.6)) for t, f, d in
      [(0, SOL, .14), (.14, SOL, .14), (.28, SOL, .14), (.42, DO * 2, .34), (.76, LA, .26),
       (1.02, SI, .22), (1.24, DO * 2, .9)]],
    *[(t, nota(f, d, "tri", 0.45, queda=d * 1.6)) for t, f, d in
      [(0, DO / 2, .42), (.42, MI / 2, .34), (.76, FA / 2, .26), (1.02, SOL / 2, .22), (1.24, DO / 2, .9)]]),
    0.11, 0.25, 2), 0.55)
grava("derrota", eco(soma(*[(i * 0.24, nota(f, 0.5, "tri", 0.5, queda=0.7)) for i, f in
                            enumerate([LA / 2, SOL / 2, FA / 2, MI / 2])])), 0.50)
