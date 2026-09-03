# -*- coding: utf-8 -*-
"""Recorta AS QUATRO folhas — a 2x da resolucao antiga.

Substitui `corta_herois.py`, que so cuidava das duas folhas dos dezesseis e
gravava celulas de 64x80. Duas coisas mudam aqui, e a segunda so existe por
causa da primeira.

## 1. A resolucao era jogada fora no recorte, e nao na folha

As folhas de origem tem de 130 a 200 pixels de altura POR POSE. O recortador
antigo reduzia todas para um corpo de 56 pixels dentro de uma celula de 64x80 —
uma reducao de quase tres para um em area. O borrao que se via em jogo nunca foi
limite da arte: era limite do recorte.

`ESCALA = 2` grava celulas de 128x160 com corpo de 112. Para a parte 1 dos
herois isso e praticamente o tamanho NATIVO do desenho (o bloco tem uns 120
pixels de corpo); para a parte 2 e para os personagens ainda e uma reducao. Ou
seja: nada aqui e inventado por interpolacao. E detalhe que ja estava na folha e
estava sendo descartado.

Passar de 2 nao adianta e vale dizer por que, para ninguem tentar: acima disso o
LANCZOS comeca a AUMENTAR o desenho, e aumentar so multiplica pixel — troca um
sprite honesto por um sprite embacado maior.

## 2. O tamanho relativo de cada arquetipo e PRESERVADO, nao recalculado

O corpo alvo nao e o mesmo para todo mundo, e a diferenca e proposital: os bichos
comuns saiam com 50 pixels de corpo contra os 56 do elenco, e o monolito — o
chefe — com 62. Essa relacao foi ajustada a mao e nao esta escrita em lugar
nenhum a nao ser nas proprias celulas.

Entao ela nao e re-derivada: `ALVO` abaixo foi MEDIDO das celulas de 64x80 que
estavam no disco e so multiplicado por `ESCALA`. Quem mexer nisso muda o
tamanho dos bichos em campo, nao a nitidez deles.

## O que NAO mudou

O metodo de corte e o mesmo do `corta_herois.py`, linha por linha, porque ele
esta certo e foi caro de acertar: contagem forcada de poses, colagem de cacos
por TINTA e nao por largura, enquadre pelos PES. O que veio de novo aqui e o
casamento entre linha da folha e arquetipo nas folhas de bicho e de pessoa —
ver `casar_por_correlacao`.


QUANDO O MEDIDOR E O LIMPADOR DISCORDAM, DESCONFIE DA DEFINICAO
---------------------------------------------------------------

A limpeza da franja de compressao custou quatro tentativas, e as tres primeiras
falharam pela MESMA razao com roupas diferentes. Esta escrito aqui, e nao no
commit, porque e aqui que a proxima passada vai olhar.

1. LIMPEI ANTES DE REAMOSTRAR. Rodei o corte inteiro e a medicao voltou
   identica ao pixel. `encaixar` reescala, e reamostrar INVENTA meio alfa em
   volta da silhueta — e o que interpolacao faz. Eu limpava o que ia ser jogado
   fora. A ultima palavra sobre a borda tem de vir DEPOIS da ultima
   reamostragem.

   Corolario: numero identico depois de uma mudanca nao e "a mudanca nao
   importa"; e "a mudanca nao esta no caminho".

2. LIMIAR DIFERENTE DOS DOIS LADOS. Este arquivo chamava corpo de alfa >= 200;
   a folha de conferencia chamava de alfa >= 0.9. O disco dizia zero fantasma e
   a folha dizia cinquenta, e os dois estavam certos sobre coisas diferentes.

3. VIZINHANCA DIFERENTE DOS DOIS LADOS, DUAS VEZES. Aqui a inundacao liga
   diagonais; la ligava so os quatro lados. Um par de pixels preso ao corpo
   pela quina era corpo para quem limpa e caco solto para quem mede.

Nas tres eu suspeitei do importador do Godot antes de desconfiar de mim.

A REGRA: quando dois instrumentos meus discordam, o primeiro suspeito e a
DEFINICAO, e nao o mundo. Limiar, vizinhanca e ordem das operacoes sao a
definicao; se elas nao forem as mesmas nos dois lados, os dois lados nao estao
medindo a mesma coisa e a diferenca entre eles nao e informacao nenhuma.
"""
from PIL import Image
import colorsys
import numpy as np
from collections import deque
import glob, os

FONTE = r"C:/Users/Jennifer/Pictures/rpg"
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEST = os.path.join(RAIZ, "art", "importado")
# O GABARITO: as celulas de 64x80 de antes, guardadas para conferir que a linha
# `i` da folha e mesmo o arquetipo `i` (ver `conferir_ordem`).
#
# So sobraram OITO arquivos aqui, e de proposito: `mons_*_0.png`, um por familia
# do bestiario. Sao os unicos que alguma coisa le.
#
# O resto — as celulas 1x dos dezesseis herois e as da folha de personagens
# aposentada — foi apagado. Elas nao serviam a nada: os herois nao passam pela
# conferencia de ordem (as folhas deles vem em blocos de dois por linha, com a
# posicao fixa no codigo) e os `ALVO` desta ferramenta ja estao MEDIDOS e
# escritos como constantes la em cima. Guardar 174 imagens para nao ler nenhuma
# e o tipo de pasta que vira "nao mexe que eu nao sei se precisa".
#
# Se algum dia forem necessarias de novo, estao no commit `cd1e78ea`.
GABARITO = os.path.join(RAIZ, "art", "importado_1x")

ESCALA = 2
L, A, CHAO, CX = 64 * ESCALA, 80 * ESCALA, 76 * ESCALA, 32 * ESCALA

# Altura do CORPO, em pixels da celula nova. Medida das celulas antigas e
# multiplicada por ESCALA — ver o cabecalho.
ALVO_HEROI = 56 * ESCALA
ALVO_PERS = 56 * ESCALA
ALVO_MONS = 50 * ESCALA
ALVO_MONS_ESPECIAL = {"mons_monolito": 62 * ESCALA}

FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, DANO, DERROTA, MAGIA = range(9)

ORDEM_P1 = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, DANO, MAGIA]
ORDEM_P2_7 = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, MAGIA]
ORDEM_P2_6 = [FRENTE, COSTAS, PERFIL, PERFIL_B, GOLPE, MAGIA]
ORDEM_P2 = {8: ORDEM_P2_7, 9: ORDEM_P2_7, 10: ORDEM_P2_7, 11: ORDEM_P2_6,
            12: ORDEM_P2_7, 13: ORDEM_P2_6, 14: ORDEM_P2_7, 15: ORDEM_P2_6}
# Bicho e pessoa vem em linha unica e em ordem canonica: a coluna E o indice.
ORDEM_MONS = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, DANO, DERROTA]
ORDEM_PERS = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, DANO]
# A VESPA tem NOVE poses, e nao oito.
#
# Entre o golpe e o dano ela traz um quadro a mais: o corpo arroxeado, asas
# erguidas, envolvido pela propria aura — a celula de MAGIA. Nenhuma outra linha
# da folha de bichos tem esse quadro.
#
# O recortador antigo forcava oito em todas as linhas, e por isso a conta dela
# fechava ERRADA: sobrando uma pose, os dois primeiros quadros (frente e costas)
# saiam colados numa celula so, porque as asas deles se tocam e ali nao ha
# coluna vazia para o corte se apoiar. A vespa entrava no jogo com uma celula de
# frente que tinha duas vespas e sem celula de magia nenhuma.
#
# Foi assim que o defeito se denunciou: a silhueta da linha 1 nao correlacionava
# com NADA do gabarito — nem com a propria vespa. Duas vespas lado a lado nao
# tem a forma de uma.
ORDEM_VESPA = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, MAGIA, DANO,
               DERROTA]

# ------------------------------------------------------------- folhas HD
#
# Cinco dos dezesseis passaram a vestir os corpos das folhas
# `art/codex_hd_sprites`, que o cliente gerou depois e que nunca tinham sido
# cortadas. O motivo foi pedido: quatro precisavam parecer homens e um precisava
# de outro visual, e cirurgia de pixel na arte antiga nao chega la — ela e
# anti-serrilhada, sem contorno separado do preenchimento, entao todo corte de
# cabelo deixa franja cinza ou come braco (sete tentativas, nenhuma aproveitavel).
#
# Elas entram AQUI, e nao como um script a parte, por um motivo pratico: `main`
# apaga `art/importado/*.png` antes de cortar. Arte nova gravada por fora
# sobreviveria exatamente ate a proxima rodada deste arquivo.
FONTE_HD = os.path.join(RAIZ, "art", "codex_hd_sprites")

# As folhas HD trazem 13 quadros por linha, e tres deles o jogo nunca teve
# desenhados: DANO, DERROTA e uma vitoria que ainda nao tem coluna. Ate aqui a
# `ArteImportada.SOCORRO` inventava o dano deformando o quadro parado, e derrota
# nao existia para ninguem. Estes cinco sao os primeiros com as duas de verdade.
ORDEM_HD = [FRENTE, COSTAS, PERFIL, PERFIL_B, GUARDA, GOLPE, DANO, DERROTA, MAGIA]

# Qual PEDACO da linha vai para cada coluna de ORDEM_HD.
#
# Escrito a mao, linha por linha, e nao deduzido de um indice fixo — porque o
# RASTRO DO GOLPE se solta como pedaco proprio e nao cai sempre no mesmo lugar:
# na HD 5 a peca solta e a 7, na HD 15 e a 6. Indice fixo entregaria ao jogo um
# rastro sem corpo como quadro de ataque, e isso so apareceria batendo.
#
# Conferido na tira ampliada (ver `capturas/_elenco/`), do mesmo jeito que a
# ordem da vespa foi conferida.
HD_ESCOLHIDOS = [
    ("herois_01_04_animacoes_expandidas.png", 2, "heroi_hd_03",
     [0, 2, 3, 4, 6, 7, 10, 11, 9], {}),
    ## Lu: a linha nao tem quadro de aura. MAGIA e a peca 9 (pose neutra) com a
    ## peca 8 (o rastro dourado orfao) devolvida por cima. Ver `compor`.
    ("herois_01_04_animacoes_expandidas.png", 3, "heroi_hd_04",
     [0, 2, 3, 4, 6, 7, 10, 11, 9], {MAGIA: 8}),
    ("herois_05_08_animacoes_expandidas.png", 0, "heroi_hd_05",
     [0, 2, 3, 4, 6, 8, 10, 11, 9], {}),
    ("herois_05_08_animacoes_expandidas.png", 2, "heroi_hd_07",
     [0, 2, 3, 4, 6, 7, 10, 11, 9], {}),
    ## Juka trocou MAGIA e GUARDA de peca depois que o cliente reclamou: a 9 e
    ## uma pose parada, sem efeito nenhum, e a 8 e o escudo com o rastro azul —
    ## a unica da linha que tem magia de verdade.
    ("herois_13_16_animacoes_expandidas.png", 2, "heroi_hd_15",
     [0, 2, 3, 4, 9, 7, 10, 11, 8], {}),
    ## --- segunda leva: sete que ja tinham corpo, e ganharam DANO e DERROTA ---
    ##
    ## Estes nao trocam de personagem: cada um foi pareado com a SUA propria
    ## linha HD, olhando as duas lado a lado (ver `capturas/_elenco/`). O ganho
    ## nao e visual, e de quadro: ate aqui onze dos dezesseis nao tinham dano
    ## desenhado e NENHUM tinha derrota, e a `ArteImportada.SOCORRO` inventava
    ## as duas deformando o quadro parado.
    ##
    ## Quatro ficaram de fora — Bill, Gabideus, Lucca e Ronin — porque as linhas
    ## deles foram para os cinco da primeira leva, e as tres linhas que sobram
    ## sao femininas. Nao ha corpo masculino livre para eles, e vestir um corpo
    ## de outro personagem para ganhar um quadro seria trocar um defeito por um
    ## pior.
    ## heroi_hd_01 (Kobbin) saiu daqui. A linha dele nao tem quadro de MAGIA:
    ## sao idle, idle2, costas, tres perfis, preparo, impacto, rastro solto,
    ## POSE PARADA, dano, derrota e vitoria. Escolhida a pose parada para magia,
    ## o Kobbin conjurava de bracos cruzados. A arte antiga dele tem um clarao
    ## dourado, e vale mais que a queda que o corpo HD trazia.
    ("herois_05_08_animacoes_expandidas.png", 1, "heroi_hd_06",
     [0, 2, 3, 4, 6, 8, 10, 11, 9], {}),
    ## Bradesco: mesmo caso da Lu; aqui o rastro orfao e a peca 7, azul.
    ("herois_05_08_animacoes_expandidas.png", 3, "heroi_hd_08",
     [0, 2, 3, 4, 6, 8, 10, 11, 9], {MAGIA: 7}),
    ("herois_09_12_animacoes_expandidas.png", 0, "heroi_hd_09",
     [0, 2, 3, 4, 6, 7, 10, 11, 9], {}),
    ## O MV foge do padrao: a linha dele nao tem segundo quadro parado, e as
    ## costas caem na peca 1 em vez da 2. Conferido na tira, nao deduzido.
    ("herois_09_12_animacoes_expandidas.png", 3, "heroi_hd_12",
     [0, 1, 2, 3, 6, 7, 10, 11, 9], {}),
    ## Niwa: a peca 7 e ele CONJURANDO, com o orbe azul na mao; a 6 e a estocada
    ## e a 9 e so a mao erguida. Estava com a 9 na magia e a 7 fora, entao ele
    ## lancava feitico parado e atacava conjurando.
    ("herois_13_16_animacoes_expandidas.png", 1, "heroi_hd_14",
     [0, 2, 3, 4, 9, 6, 10, 11, 7], {}),
    ("herois_13_16_animacoes_expandidas.png", 3, "heroi_hd_16",
     [0, 2, 3, 4, 6, 7, 10, 11, 9], {}),
]
HD_POR_LINHA = 13


# A ordem das LINHAS em cada folha. Conferida quadro a quadro na propria folha
# (ver `tools/` e as tiras em `capturas/`), e nao deduzida do nome: nenhuma das
# duas esta em ordem alfabetica.
LINHAS_MONS = ["mons_pedregulho", "mons_vespa", "mons_lobo", "mons_morcego",
               "mons_encapuzado", "mons_golem", "mons_assassino",
               "mons_monolito"]
LINHAS_PERS = ["pers_espadachim", "pers_bruto", "pers_besteiro", "pers_monge",
               "pers_cleriga", "pers_mago"]
# Quem foge da contagem padrao da folha.
POSES_MONS = {"mons_vespa": ORDEM_VESPA}

# As folhas que vem em LINHA UNICA por arquetipo (bicho e pessoa). As duas de
# heroi tem tratamento proprio, porque elas vem em blocos de dois por linha.
#
# A folha de PERSONAGENS saiu daqui, e vale dizer por que em vez de so apagar a
# linha. Ela e a folha ANTIGA — besteiro, cleriga, mago, bruto, espadachim,
# monge —, e o cliente ja a tinha aposentado quando mandou os dezesseis usarem
# a folha nova (ver `ArteImportada.ARQUETIPO_DE_HEROI`). Desde entao NENHUMA
# linha de codigo do jogo le uma celula `pers_*`: elas eram geradas, importadas
# pelo Godot e nunca pedidas.
#
# As celulas e o gabarito delas foram apagados pelo DONO do projeto, de
# proposito. Como nada as usa, o corte deixou de produzi-las em vez de as
# ressuscitar so para o `conferir_entradas` ficar feliz — codigo morto que o
# validador obriga a manter vivo e a pior das duas coisas.
#
# Se um dia a folha antiga voltar a ser necessaria, o caminho e restaurar o
# gabarito (`art/importado_1x/pers_*`) do commit `cd1e78ea` e devolver a linha
# abaixo.
FOLHAS_EM_LINHA = [
    ("sprite-sheet-monstros-rpg-tatico.png",
     LINHAS_MONS, ORDEM_MONS, POSES_MONS, ALVO_MONS),
]


# --------------------------------------------------------------- separacao
def fundo_claro(a, limiar):
    """Fundo = quase-branco CONECTADO a borda.

    Inundar da borda protege o branco de DENTRO do desenho, que esta sempre
    cercado de contorno escuro. Limiar frouxo (200) porque nessas folhas a
    sombra do personagem e uma elipse cinza-clara PINTADA; com 228 ela sobrevive
    e cada boneco entra no jogo em cima de uma plataforma branca.
    """
    h, w, _ = a.shape
    claro = (a[:, :, :3].min(axis=2) > limiar) & (
        (a[:, :, :3].max(axis=2).astype(int) - a[:, :, :3].min(axis=2)) < 22)
    vis = np.zeros((h, w), bool)
    fila = deque()
    for x in range(w):
        for y in (0, h - 1):
            if claro[y, x] and not vis[y, x]:
                vis[y, x] = True; fila.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if claro[y, x] and not vis[y, x]:
                vis[y, x] = True; fila.append((y, x))
    while fila:
        y, x = fila.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and claro[ny, nx] and not vis[ny, nx]:
                vis[ny, nx] = True; fila.append((ny, nx))
    return ~vis


def faixas(v, lim, minimo):
    out = []; ini = None
    for i, x in enumerate(v):
        if x > lim and ini is None: ini = i
        elif x <= lim and ini is not None: out.append((ini, i - 1)); ini = None
    if ini is not None: out.append((ini, len(v) - 1))
    return [t for t in out if t[1] - t[0] + 1 >= minimo]


def _colar_vizinho(pedacos, i):
    """Funde o pedaco i no vizinho de quem esta mais perto."""
    if len(pedacos) == 1:
        return pedacos
    antes = pedacos[i - 1][1] if i > 0 else -10 ** 6
    depois = pedacos[i + 1][0] if i < len(pedacos) - 1 else 10 ** 6
    if pedacos[i][0] - antes <= depois - pedacos[i][1]:
        pedacos[i - 1] = (pedacos[i - 1][0], pedacos[i][1])
    else:
        pedacos[i + 1] = (pedacos[i][0], pedacos[i + 1][1])
    return pedacos[:i] + pedacos[i + 1:]


def partir_em(perfil, k):
    """Divide um bloco em exatamente k poses.

    O corte comeca pelos vazios de VERDADE — onde ha coluna sem tinta e ali que
    o autor separou as poses, e nenhum palpite ganha disso. Sobra o que os
    vazios nao resolvem, e sao dois casos opostos:

    - **Pedacos de menos.** Duas poses ENCOSTAM: os dois perfis da parte 1
      formam um "H", e o rastro de uma lamina entra na pose seguinte. O pedaco
      encostado e, por construcao, o mais LARGO, e se parte pelo vale do meio.
    - **Pedacos de mais.** Um efeito se solta do corpo. Esse caco volta para o
      vizinho de quem esta mais perto — que e sempre o dono.

    O caco se reconhece pela TINTA, nao pela largura: a ponta de um cachecol
    solta no ar e larga como um corpo e tem um decimo da tinta dele.
    """
    pedacos = faixas(perfil, 0, 4)

    while len(pedacos) > 1:
        tintas = sorted(int(perfil[c0:c1 + 1].sum()) for c0, c1 in pedacos)
        mediana = tintas[len(tintas) // 2]
        caco = next((i for i, (c0, c1) in enumerate(pedacos)
                     if int(perfil[c0:c1 + 1].sum()) < mediana * 0.35), -1)
        if caco < 0:
            break
        pedacos = _colar_vizinho(pedacos, caco)

    while len(pedacos) < k:
        maior = max(range(len(pedacos)), key=lambda i: pedacos[i][1] - pedacos[i][0])
        c0, c1 = pedacos[maior]
        largura = c1 - c0 + 1
        if largura < 24:
            break
        ini, fim = c0 + int(largura * 0.30), c0 + int(largura * 0.70)
        corte = ini + int(np.argmin(perfil[ini:fim]))
        pedacos[maior:maior + 1] = [(c0, corte - 1), (corte, c1)]

    while len(pedacos) > k:
        menor = min(range(len(pedacos)), key=lambda i: pedacos[i][1] - pedacos[i][0])
        pedacos = _colar_vizinho(pedacos, menor)

    return pedacos


# ------------------------------------------------------------------ enquadre
def pes(img):
    """Onde o corpo TOCA o chao: (x do centro dos pes, y da linha do chao).

    Centrar pela caixa inteira era o defeito: nas poses de golpe o rastro da
    lamina e mais largo que o personagem, entao o meio da caixa fica no meio do
    RASTRO e o corpo sai empurrado. Em jogo isso vira um salto lateral no quadro
    do impacto. Os pes resolvem porque sao a unica parte que nao se mexe.
    """
    a = np.array(img)[:, :, 3] > 8
    ys, xs = np.where(a)
    chao = int(ys.max())
    faixa = max(1, int((chao - ys.min() + 1) * 0.12))
    linhas = a[chao - faixa + 1:chao + 1, :]
    cols = np.where(linhas.any(axis=0))[0]
    return float(cols.mean()), chao


ALFA_FANTASMA = 40


def limpar_franja(img):
    """Apaga o halo de meio alfa que a compressao JPEG deixa em volta do corpo.

    A folha do cliente veio comprimida, e compressao com perda nao respeita a
    borda: ela espalha uma auréola de tinta fraca por fora da silhueta. No
    tamanho de jogo ninguem ve. Ampliado quatro vezes na folha de conferencia,
    vira sujeira em volta de todo mundo — medi e estava nos DEZESSEIS, de 52 a
    103 pixels cada.

    A regra e a vizinhanca, e nao o alfa sozinho. Meio alfa COLADO num pixel
    opaco e antisserrilhado, que e desejado e nao se toca. Meio alfa que nao
    encosta em nada solido e fantasma. Foi essa distincao que permitiu limpar
    sem comer a borda do desenho.
    """
    a = np.array(img)
    alfa = a[:, :, 3]
    solido = alfa >= 200
    # Vizinhanca 8: dilata o solido um pixel e pergunta quem sobrou de fora.
    perto = np.zeros_like(solido)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            perto |= np.roll(np.roll(solido, dy, 0), dx, 1)
    fantasma = (alfa > 0) & (alfa < 200) & (~perto)
    a[fantasma, 3] = 0
    return Image.fromarray(a)


def limpar_cacos(img):
    """Apaga os pedacos SOLTOS dentro de uma celula ja recortada.

    Mesmo com o corte certo sobra sujeira: a ponta de uma lanca que o vizinho
    estendeu para ca, um risco de aura. Em jogo isso vira lixo flutuando, e como
    o enquadre e pelos pes, um caco baixo ainda desloca o corpo.

    O corpo e sempre a MAIOR ilha de tinta. Tudo abaixo de um doze avos dela
    some. A conta e generosa de proposito: uma capa esvoacante que se separou do
    corpo por uma coluna de ar tem bem mais que isso e fica.

    **Nao tente separar caco de arma por ALTURA.** Foi tentado: a regra era
    "ilha pequena que nao desce ate os 40% de baixo do corpo e caco", pensada
    para tirar um estilhaco de lamina que sobrou no quadro de DANO do
    `heroi_hd_08` com 9,7% do corpo — pouco para o olho, muito para o piso de um
    doze avos. Funcionou nele e arrancou A ESPADA ERGUIDA do `heroi_14`, que
    tambem flutua alto e tambem e pequena. Espada levantada e caco de lamina tem
    a mesma assinatura geometrica; o que os separa e o que a peca significa, e
    isso a geometria nao ve.

    O estilhaco do `heroi_hd_08` fica, entao, de proposito: e azul como a lamina
    dele e le como arma arrancada no golpe. Um pixel de sujeira custa menos que
    um heroi desarmado.
    """
    a = np.array(img)
    # O mesmo piso de `limpar_franja`: abaixo disto e fantasma de
    # compressao, e contar fantasma como ilha fazia o corpo parecer ter
    # vizinhos que nao existem.
    op = a[:, :, 3] >= ALFA_FANTASMA
    h, w = op.shape
    rotulo = np.zeros((h, w), np.int32)
    areas = [0]
    atual = 0
    for y0 in range(h):
        for x0 in range(w):
            if not op[y0, x0] or rotulo[y0, x0]:
                continue
            atual += 1
            n = 0
            fila = deque([(y0, x0)])
            rotulo[y0, x0] = atual
            while fila:
                y, x = fila.popleft()
                n += 1
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = y + dy, x + dx
                        if 0 <= ny < h and 0 <= nx < w and op[ny, nx] \
                                and not rotulo[ny, nx]:
                            rotulo[ny, nx] = atual
                            fila.append((ny, nx))
            areas.append(n)
    if len(areas) <= 2:
        return img
    corpo = int(np.argmax(areas))
    limite = areas[corpo] / 12.0
    for i in range(1, len(areas)):
        if i != corpo and areas[i] < limite:
            a[rotulo == i, 3] = 0
    return Image.fromarray(a)


def redimensionar(rec, novo):
    """Reamostra preservando aresta dura quando o destino e MAIOR que a origem.

    Reduzir com LANCZOS e o certo e nao ha discussao: a media ponderada e
    exatamente o que preserva detalhe ao encolher.

    AUMENTAR com LANCZOS e outra conversa, e uma linha desta folha precisa —
    o pedregulho vem pequeno e sai a 1,56x. LANCZOS interpola, e interpolar
    desenho de pixel produz um halo cinza em volta de cada aresta: de longe le
    como borrao e some no rebaixamento do SubViewport, que e o oposto do que
    este arquivo inteiro esta tentando fazer.

    O caminho conhecido e em dois tempos: NEAREST ate o proximo multiplo
    INTEIRO, que duplica pixel sem inventar cor nenhuma, e so entao LANCZOS
    para baixo ate o tamanho pedido. A aresta chega dura no destino.

    Nada disso cria detalhe que a folha nao tem — nao existe jeito de criar. O
    que muda e se o pixel que ja existe chega nitido ou lavado.
    """
    if novo[0] <= rec.size[0] and novo[1] <= rec.size[1]:
        return rec.resize(novo, Image.LANCZOS)
    passo = max(2, -(-novo[1] // rec.size[1]))
    duro = rec.resize((rec.size[0] * passo, rec.size[1] * passo), Image.NEAREST)
    return duro.resize(novo, Image.LANCZOS)


def encaixar(rec, k):
    """Reescala por k e assenta os PES na linha do chao da celula."""
    cx, chao = pes(rec)
    novo = (max(1, int(round(rec.size[0] * k))), max(1, int(round(rec.size[1] * k))))
    peq = redimensionar(rec, novo)
    cel = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    cel.alpha_composite(peq, (int(round(CX - cx * k)), int(round(CHAO - (chao + 1) * k))))
    return cel


def recorta(rgba, m, y0, y1, x0, x1):
    rec = rgba[y0:y1 + 1, x0:x1 + 1].copy()
    mm = m[y0:y1 + 1, x0:x1 + 1]
    rec[:, :, 3] = np.where(mm, 255, 0)
    ys, xs = np.where(rec[:, :, 3] > 0)
    if len(ys) == 0:
        return None
    return Image.fromarray(rec[ys.min():ys.max() + 1, xs.min():xs.max() + 1])


def poses_do_bloco(rgba, m, y0, y1, x0, x1, sublinhas, por_linha):
    sub = m[y0:y1 + 1, x0:x1 + 1]
    if sublinhas == 2:
        perfil = sub.sum(axis=1).astype(int)
        H = len(perfil)
        ini, fim = int(H * 0.35), int(H * 0.65)
        corte = ini + int(np.argmin(perfil[ini:fim]))
        linhas = [(0, corte - 1), (corte, H - 1)]
    else:
        linhas = [(0, sub.shape[0] - 1)]

    saida = []
    for (sy0, sy1) in linhas:
        faixa = sub[sy0:sy1 + 1, :]
        cheios = faixas(faixa.sum(axis=0), 0, 8)
        if not cheios:
            continue
        # Apara a moldura vazia antes de dividir, senao o ar das pontas entra na
        # conta e empurra os cortes para dentro dos corpos.
        e0, e1 = cheios[0][0], cheios[-1][1]
        perfil = faixa.sum(axis=0)[e0:e1 + 1].astype(int)
        for (cx0, cx1) in partir_em(perfil, por_linha):
            img = recorta(rgba, m, y0 + sy0, y0 + sy1, x0 + e0 + cx0, x0 + e0 + cx1)
            if img is not None:
                img = limpar_franja(img)
                img = limpar_cacos(img)
                b = img.getbbox()
                saida.append(img.crop(b) if b else img)
    return saida


# --------------------------------------------------------------- casamento
def _assinatura(img, n=24):
    """Silhueta normalizada n x n, em [0,1]. So a FORMA, sem cor.

    Cor nao serve para casar linha com arquetipo: as celulas antigas passaram
    por reducao, contorno e realce, e a paleta delas ja nao e a da folha. A
    silhueta sobrevive a tudo isso.
    """
    a = np.array(img.convert("RGBA"))[:, :, 3] > 8
    ys, xs = np.where(a)
    if len(ys) == 0:
        return np.zeros((n, n))
    rec = Image.fromarray((a[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255)
                          .astype(np.uint8))
    return np.asarray(rec.resize((n, n), Image.BILINEAR), dtype=float) / 255.0


def conferir_ordem(novas, nomes):
    """Confere que a linha `i` da folha e mesmo o arquetipo `nomes[i]`.

    A ordem das linhas esta escrita a mao em `LINHAS_MONS` e `LINHAS_PERS`,
    porque foi conferida quadro a quadro na folha. O risco de deixar assim e
    conhecido: no dia em que alguem regravar a folha com as linhas em outra
    ordem, o recorte continua rodando e grava o lobo com o nome do golem —
    calado. E o pior tipo de defeito, porque o jogo nao quebra, so mente.

    Entao a lista nao anda sozinha. Cada celula de FRENTE recem-cortada e
    comparada por SILHUETA com a que ja esta no disco, e a diagonal tem de ser a
    mais forte da linha. Cor nao serve para isso — as celulas antigas passaram
    por reducao e realce e a paleta delas ja nao e a da folha —, mas a silhueta
    sobrevive a tudo isso.

    Devolve a lista de semelhancas, uma por linha, para o resumo.
    """
    alvos = []
    for nome in nomes:
        g = os.path.join(GABARITO, "%s_0.png" % nome)
        if not os.path.exists(g):
            raise SystemExit("gabarito ausente: %s" % g)
        alvos.append(_assinatura(Image.open(g)))
    fontes = [_assinatura(im) for im in novas]

    def sem(f, t):
        # Correlacao de Pearson entre as duas silhuetas achatadas.
        a, b = f.ravel() - f.mean(), t.ravel() - t.mean()
        d = np.linalg.norm(a) * np.linalg.norm(b)
        return float(a.dot(b) / d) if d > 1e-9 else 0.0

    forcas = []
    for i, f in enumerate(fontes):
        linha = [sem(f, t) for t in alvos]
        melhor = int(np.argmax(linha))
        if melhor != i or linha[i] < 0.45:
            raise SystemExit(
                "linha %d parece %s (%.2f), nao %s (%.2f) — a folha mudou de "
                "ordem?" % (i, nomes[melhor], linha[melhor], nomes[i], linha[i]))
        forcas.append(linha[i])
    return forcas


# ------------------------------------------------------------------ escrita
def gravar(recs, ordem, prefixo, alvo, resumo, nota=""):
    k = alvo / float(recs[0].size[1])
    for i, r in enumerate(recs):
        # A franja e limpa DEPOIS de `encaixar`, e nao so antes de cortar.
        #
        # Custou uma iteracao e vale escrito: eu limpei no recorte, rodei o corte
        # inteiro de novo, e a medicao voltou identica ao pixel. Numero identico
        # depois de uma mudanca e sinal de que a mudanca nao esta no caminho.
        #
        # O motivo e `redimensionar`: reamostrar INVENTA meio alfa em volta da
        # silhueta: e o que interpolacao faz. Limpar antes e limpar o que vai ser
        # jogado fora. A ultima palavra sobre a borda tem de ser depois da ultima
        # reamostragem.
        # E os cacos junto, pela mesma razao: reamostrar pode DESLIGAR do corpo
        # um pixel de quina que antes encostava. Sobraram um e dois pixels em
        # dois herois quando so a franja era limpa aqui.
        limpar_cacos(limpar_franja(encaixar(r, k))).save(
            "%s/%s_%d.png" % (DEST, prefixo, ordem[i]))
    resumo.append("  %-18s %d poses  x%.2f %s" % (prefixo, len(recs), k, nota))


def conferir_entradas(folhas):
    """Confere que TUDO que o corte precisa existe, antes de apagar nada.

    Isto nao e zelo: e o conserto de uma mina que este arquivo tinha armado.
    `main` comecava apagando `art/importado/*.png` e so depois ia ler folha e
    gabarito. No dia em que um dos dois faltou — e faltou —, o cortador apagou a
    arte inteira do jogo e MORREU em seguida, deixando o projeto sem nenhum
    sprite desenhado e sem nada para regerar.

    Destruir antes de validar e sempre errado, e aqui era gratuito: as duas
    checagens custam microssegundos e nenhuma delas depende do apagamento.
    """
    faltando = []
    for arquivo, _linha, _prefixo, _pecas, _juntar in HD_ESCOLHIDOS:
        caminho = os.path.join(FONTE_HD, arquivo)
        if not os.path.exists(caminho):
            faltando.append("folha HD ausente: %s" % caminho)
    for arquivo, nomes, _ordem, _exc, _alvo in folhas:
        caminho = os.path.join(FONTE, arquivo)
        if not os.path.exists(caminho):
            faltando.append("folha ausente: %s" % caminho)
        for nome in nomes:
            g = os.path.join(GABARITO, "%s_0.png" % nome)
            if not os.path.exists(g):
                faltando.append("gabarito ausente: %s" % g)
    if faltando:
        raise SystemExit(
            "corte ABORTADO, nada foi apagado:\n  " + "\n  ".join(faltando))



# --------------------------------------------------- queda emprestada
#
# Cinco herois nao tem queda desenhada: Kobbin, Ronin, Bill, Gabideus e Lucca.
#
# QUATRO TENTATIVAS DE CONSTRUIR UMA foram reprovadas pelo cliente, e ficam
# escritas porque nenhuma delas era distinguivel por NUMERO:
#
#   1. girar o quadro de DANO. Agachamento girado vira um bolo.
#   2. ACHATAR o de costas. Razao largura/altura 1,8, dentro da faixa das onze
#      desenhadas; pes no chao; e ainda assim um boneco espremido de pe, com o
#      cabelo em cima e as botas embaixo.
#   3. GIRAR o de costas. Composicao certa (corpo horizontal) e proporcao igual
#      a das desenhadas — e mesmo assim "nao parece derrotado por nada": corpo
#      ereto girado continua ereto, ombros alinhados e capa lisa.
#   4. montar em tres faixas com angulos proprios. Faixa horizontal de um boneco
#      de pe nao da membro, da lasca.
#
# O que resolve nao e transformacao: e PEGAR UM CORPO CAIDO DESENHADO de uma
# linha HD que ninguem usa e trocar a cor. Num corpo caido o que se le e massa
# de cor — cabelo e roupa —, nao rosto nem postura. E retintar, ao contrario de
# recortar, nao mexe em um pixel de silhueta.
FOLHA_A = "herois_01_04_animacoes_expandidas.png"
FOLHA_C = "herois_09_12_animacoes_expandidas.png"
FOLHA_D = "herois_13_16_animacoes_expandidas.png"

## arquetipo -> (folha, linha, peca da queda, [retintas])
##
## Retinta por JANELA DE MATIZ e nao por indice de regiao: indice muda se a
## segmentacao mudar, matiz nao. ("claro", ...) pega cabelo branco, que nao tem
## matiz para janela nenhuma.
QUEDA_EMPRESTADA = {
    ## Kobbin: e ELE MESMO — a linha HD 1 e a dele, e ficou livre quando ele
    ## voltou para a arte antiga por causa da magia. So a capa muda, que la e
    ## verde e na arte antiga e vermelha.
    "heroi_00": (FOLHA_A, 0, 11, [("matiz", 70, 175, (170, 22, 14), 1.05)]),
    ## Bill: corpo da HD 2. A juba e branca, e retintar branco preservando o
    ## brilho devolve lavanda pastel — por isso o ganho cai para 0,52.
    "heroi_01": (FOLHA_A, 1, 11, [("claro", (96, 44, 120), 0.52)]),
    ## Gabideus: corpo da HD 10, que ja tem cabelo castanho. Azul -> agua do
    ## lenco dele.
    "heroi_02": (FOLHA_C, 1, 11, [("matiz", 175, 260, (46, 150, 152), 1.0)]),
    ## Lucca: MESMO corpo do Gabideus, azul -> verde da capa. Ele estava na
    ## HD 11 e saiu de la porque aquela linha traz um adorno de PENAS que ele
    ## nao usa, e as penas se sobrepoem ao corpo: apagar abre buraco, cortar
    ## reto nao alcanca e transplantar cabelo nao integra. Trocar de corpo
    ## custou menos que remendar. Os dois dividem a POSE e diferem na cor.
    "heroi_04": (FOLHA_C, 1, 11, [("matiz", 175, 260, (74, 108, 56), 0.95)]),
    ## Ronin: corpo da HD 13. Juba rosa -> laranja dele, roxo -> aco escuro.
    "heroi_06": (FOLHA_D, 0, 11, [("matiz", 320, 360, (214, 132, 40), 1.0),
                                  ("matiz", 260, 320, (90, 92, 96), 0.9)]),
}


def _mascara_matiz(a, h0, h1, s_min=0.20, v_min=0.10):
    m = a[..., 3] > 40
    out = np.zeros(m.shape, bool)
    for y, x in zip(*np.where(m)):
        h, s, v = colorsys.rgb_to_hsv(*[c / 255.0 for c in a[y, x, :3]])
        if s < s_min or v < v_min:
            continue
        g = h * 360.0
        if ((h0 <= g <= h1) if h0 <= h1 else (g >= h0 or g <= h1)):
            out[y, x] = True
    return out


def _mascara_clara(a, v_min=0.62, s_max=0.22):
    m = a[..., 3] > 40
    out = np.zeros(m.shape, bool)
    for y, x in zip(*np.where(m)):
        _h, s, v = colorsys.rgb_to_hsv(*[c / 255.0 for c in a[y, x, :3]])
        if v >= v_min and s <= s_max:
            out[y, x] = True
    return out


def _sem_cacos_mask(mask, minimo=4):
    """Ilha de um ou dois pixels e sujeira de anti-serrilhado, nao e roupa."""
    h, w = mask.shape
    visto = np.zeros_like(mask); out = np.zeros_like(mask)
    for y0 in range(h):
        for x0 in range(w):
            if not mask[y0, x0] or visto[y0, x0]:
                continue
            fila = deque([(y0, x0)]); visto[y0, x0] = True; comp = []
            while fila:
                y, x = fila.popleft(); comp.append((y, x))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = y + dy, x + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not visto[ny, nx]:
                            visto[ny, nx] = True; fila.append((ny, nx))
            if len(comp) >= minimo:
                for y, x in comp:
                    out[y, x] = True
    return out


def _retintar(a, mask, alvo, ganho=1.0, sat_min=0.45):
    """Troca matiz e saturacao e PRESERVA o brilho — nele esta o sombreado."""
    out = a.astype(float).copy()
    ah, as_, _ = colorsys.rgb_to_hsv(*[c / 255.0 for c in alvo])
    for y, x in zip(*np.where(mask)):
        _h, s, v = colorsys.rgb_to_hsv(*[c / 255.0 for c in a[y, x, :3]])
        ns = min(1.0, as_ * (sat_min + (1 - sat_min) * min(1.0, s / 0.5)))
        nr, ng, nb = colorsys.hsv_to_rgb(ah, max(ns, as_ * sat_min), min(1.0, v * ganho))
        out[y, x, :3] = [nr * 255, ng * 255, nb * 255]
    return out.astype(np.uint8)



# ------------------------------------------------- magia com efeito devolvido
#
# Duas linhas HD nao trazem quadro de aura: a da Lu e a do Bradesco, e a magia
# delas saia sendo uma pose parada.
#
# O conserto usa uma sobra do proprio corte: o rastro do golpe se SOLTA do corpo
# nessas folhas e vira uma peca sozinha — foi o que obrigou a escrever o mapa de
# cada linha a mao. Essa peca e um efeito orfao, do mesmo personagem, com a
# mesma luz e a mesma paleta. Devolvida por cima da pose neutra, vira o quadro
# de conjuracao que a linha nao tinha.
def compor(base, efeito):
    """Poe o efeito centrado no corpo da pose."""
    fora = base.copy()
    bb, be = base.getbbox(), efeito.getbbox()
    if not bb or not be:
        return fora
    ef = efeito.crop(be)
    cx = (bb[0] + bb[2]) // 2 - ef.width // 2
    cy = (bb[1] + bb[3]) // 2 - ef.height // 2
    fora.alpha_composite(ef, (max(0, min(L - ef.width, cx)),
                              max(0, min(A - ef.height, cy))))
    return fora


def main():
    ## Confere TUDO antes de apagar QUALQUER coisa. Ver `conferir_entradas`.
    conferir_entradas(FOLHAS_EM_LINHA + [
        (a, [], None, None, None) for a in
        ["sprite-sheet-16-herois-parte-1.png", "sprite-sheet-16-herois-parte-2.png"]
    ])
    for p in glob.glob(DEST + "/*.png") + glob.glob(DEST + "/*.png.import"):
        os.remove(p)
    resumo = []

    # ------------------------------------------------------- herois, parte 1
    # Fundo ja transparente nesta folha: a mascara sai direto do alfa.
    im = Image.open(FONTE + "/sprite-sheet-16-herois-parte-1.png").convert("RGBA")
    a = np.array(im); m = a[:, :, 3] > 16
    resumo.append("folha 16 herois — parte 1 %s" % (im.size,))
    for bi, (y0, y1) in enumerate(faixas(m.sum(axis=1), 3, 40)):
        for lado, (x0, x1) in enumerate([(0, 611), (612, 1223)]):
            heroi = bi * 2 + lado
            recs = poses_do_bloco(a, m, y0, y1, x0, x1, 2, 4)
            assert len(recs) == len(ORDEM_P1), \
                "p1 heroi %d saiu com %d" % (heroi, len(recs))
            gravar(recs, ORDEM_P1, "heroi_%02d" % heroi, ALVO_HEROI, resumo)

    # ------------------------------------------------------- herois, parte 2
    im = Image.open(FONTE + "/sprite-sheet-16-herois-parte-2.png").convert("RGBA")
    a = np.array(im); m = fundo_claro(a, 200)
    resumo.append("folha 16 herois — parte 2 %s" % (im.size,))
    for bi, (y0, y1) in enumerate(faixas(m.sum(axis=1), 3, 40)):
        for lado, (x0, x1) in enumerate([(0, 767), (768, 1535)]):
            heroi = 8 + bi * 2 + lado
            ordem = ORDEM_P2[heroi]
            recs = poses_do_bloco(a, m, y0, y1, x0, x1, 1, len(ordem))
            assert len(recs) == len(ordem), \
                "p2 heroi %d saiu com %d" % (heroi, len(recs))
            gravar(recs, ordem, "heroi_%02d" % heroi, ALVO_HEROI, resumo)

    # ------------------------------------------------------------ folhas HD
    # Fundo branco OPACO nestas: a mascara sai do mesmo `fundo_claro` da parte 2.
    for arquivo, linha, prefixo, pecas, juntar in HD_ESCOLHIDOS:
        im = Image.open(os.path.join(FONTE_HD, arquivo)).convert("RGBA")
        a = np.array(im); m = fundo_claro(a, 200)
        linhas = faixas(m.sum(axis=1), 3, 40)
        assert linha < len(linhas),             "%s: pedi a linha %d e a folha tem %d" % (arquivo, linha, len(linhas))
        y0, y1 = linhas[linha]
        recs = poses_do_bloco(a, m, y0, y1, 0, im.size[0] - 1, 1, HD_POR_LINHA)
        assert len(recs) == HD_POR_LINHA,             "%s linha %d saiu com %d pedacos" % (arquivo, linha, len(recs))
        escolhidas = [recs[i] for i in pecas]
        gravar(escolhidas, ORDEM_HD, prefixo, ALVO_HEROI, resumo,
               "(HD, linha %d)" % linha)
        ## Efeito orfao devolvido por cima, DEPOIS de gravar: as duas pecas
        ## precisam passar pelo mesmo enquadre para se encontrarem no lugar.
        for coluna, i_fx in juntar.items():
            alvo = "%s/%s_%d.png" % (DEST, prefixo, coluna)
            k = ALVO_HEROI / float(recs[pecas[0]].size[1])
            fx = redimensionar(recs[i_fx], (
                max(1, int(round(recs[i_fx].size[0] * k))),
                max(1, int(round(recs[i_fx].size[1] * k)))))
            cel_fx = Image.new("RGBA", (L, A), (0, 0, 0, 0))
            cel_fx.alpha_composite(fx, ((L - fx.size[0]) // 2, A // 3))
            compor(Image.open(alvo).convert("RGBA"), cel_fx).save(alvo)
            resumo.append("  %-18s magia composta com a peça %d" % (prefixo, i_fx))

    # --------------------------------------------------- bichos e personagens
    for arquivo, nomes, ordem_padrao, excecoes, alvo_padrao in FOLHAS_EM_LINHA:
        im = Image.open(FONTE + "/" + arquivo).convert("RGBA")
        a = np.array(im); m = fundo_claro(a, 200)
        resumo.append("%s %s" % (arquivo, im.size))
        linhas = faixas(m.sum(axis=1), 3, 40)
        assert len(linhas) == len(nomes), \
            "%s: %d linhas para %d nomes" % (arquivo, len(linhas), len(nomes))

        blocos = []
        for nome, (y0, y1) in zip(nomes, linhas):
            ordem = excecoes.get(nome, ordem_padrao)
            recs = poses_do_bloco(a, m, y0, y1, 0, im.size[0] - 1, 1, len(ordem))
            assert len(recs) == len(ordem), \
                "%s: %s saiu com %d poses, esperava %d" \
                % (arquivo, nome, len(recs), len(ordem))
            blocos.append((nome, ordem, recs))

        forcas = conferir_ordem([b[2][0] for b in blocos], nomes)
        for (nome, ordem, recs), forca in zip(blocos, forcas):
            gravar(recs, ordem, nome,
                   ALVO_MONS_ESPECIAL.get(nome, alvo_padrao), resumo,
                   "confere %.2f" % forca)

    # ---------------------------------------------------- quedas emprestadas
    for prefixo, (folha, linha, peca, retintas) in QUEDA_EMPRESTADA.items():
        im = Image.open(os.path.join(FONTE_HD, folha)).convert("RGBA")
        a = np.array(im); m = fundo_claro(a, 200)
        y0, y1 = faixas(m.sum(axis=1), 3, 40)[linha]
        recs = poses_do_bloco(a, m, y0, y1, 0, im.size[0] - 1, 1, HD_POR_LINHA)
        assert len(recs) == HD_POR_LINHA,             "%s linha %d saiu com %d pecas" % (folha, linha, len(recs))
        k = ALVO_HEROI / float(recs[0].size[1])
        cel = limpar_cacos(limpar_franja(encaixar(recs[peca], k)))
        arr = np.array(cel)
        tocados = 0
        for reg in retintas:
            if reg[0] == "claro":
                mk = _mascara_clara(arr); alvo, ganho = reg[1], reg[2]
            else:
                mk = _mascara_matiz(arr, reg[1], reg[2]); alvo, ganho = reg[3], reg[4]
            mk = _sem_cacos_mask(mk)
            tocados += int(mk.sum())
            arr = _retintar(arr, mk, alvo, ganho=ganho)
        Image.fromarray(arr).save("%s/%s_%d.png" % (DEST, prefixo, DERROTA))
        resumo.append("  %-18s queda emprestada (linha %d), %d px retintados"
                      % (prefixo, linha, tocados))

    print("\n".join(resumo))
    print("\ncelula %dx%d, chao em y=%d — %d arquivos"
          % (L, A, CHAO, len(glob.glob(DEST + "/*.png"))))


if __name__ == "__main__":
    main()
