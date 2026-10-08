# -*- coding: utf-8 -*-
"""Pincel dos bichos: o motor que pinta uma criatura numa célula HD.

Por que um MOTOR e não cinquenta desenhos à mão: são 50 espécies × 21 células
(nove poses de combate e doze quadros de caminhada) = 1050 imagens. Desenhar
pixel a pixel é o que o cliente encomendou ao Codex para os HERÓIS, onde o
desenho É o personagem; no bestiário o que precisa ler à distância é a
SILHUETA e a paleta, e essas duas coisas um motor paramétrico entrega iguais em
todas as poses — que é justamente o que falha quando se desenha pose por pose.

O caminho de uma célula:

1. as peças (cápsulas, elipses, polígonos) são rasterizadas cada uma com a sua
   PRÓPRIA normal. Normal por peça, e não gradiente do relevo inteiro, porque
   o gradiente atravessa a fronteira entre duas peças e inventa um bisel
   luminoso onde deveria haver um vinco escuro;
2. composição por profundidade (pintor), guardando id, normal, relevo, cor e
   material de quem ficou por cima;
3. luz numa direção só (alto-esquerda-frente, a mesma do `SpriteFactory`),
   quantizada em cinco tons — a rampa de cinco tons é o que dá ao desenho
   gerado acabamento de arte pintada em vez de mancha chapada;
4. vinco escuro nas fronteiras internas e contorno escuro na silhueta;
5. detalhes por cima (olho, dente, brilho), que não participam da luz;
6. redução para 256×320 com alfa BINÁRIO e o pé assentado na linha 304.

O alfa binário e o pé na linha não são capricho: `UnitSprite3D.escala_da_placa`
ancora o boneco pela última linha com QUALQUER alfa, então meia dúzia de pixels
de franja invisível faz a criatura flutuar em campo. Já aconteceu com o Ronin,
com o Kobbin e com o Tico.
"""

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

## A PASSADA PADRAO DE CADA PLANO, num lugar so (06/10/2026).
##
## Antes havia QUATRO numeros para a mesma ideia, em quatro lugares: 0,62 no
## bipede, 0,55 no quadrupede, 0,38 no colosso e 0,6 no quadro de freio de
## `gera_bichos`. O freio injetava o dele em TODO plano, e no dia em que o
## colosso passou a ler a chave o freio dele mudou sozinho — tres celulas de
## cada colosso trocaram sem ninguem pedir.
##
## Quem precisa do padrao LE DAQUI. Um plano com padrao proprio no `get`
## seria uma segunda fonte dizendo a mesma coisa, e no dia em que uma mudasse
## a outra mentiria calada.
##
## So os planos que tem perna estao aqui. Os outros cinco — alado, amorfo,
## larva, peixe e serpente — nao tem coxa nem joelho na montagem, e um valor
## de passada neles seria enfeite que ninguem le.
PASSADA_PADRAO = {
    "bipede": 0.62,
    "quadrupede": 0.55,
    "colosso": 0.38,
    "fungo": 0.5,
}

## A célula HD dos heróis, para o bicho entrar na mesma régua: 256×320 com o
## pé na linha 304 (ver `ArteImportada` e `tools/recorta_caminhada_herois.py`).
LARG, ALT, CHAO = 256, 320, 304

## Supersample. Tudo é rasterizado no dobro e reduzido no fim: curva de perna,
## asa e chifre em diagonal ficam serrilhadas quando desenhadas direto na grade
## final.
SS = 2

## A estatura de referência, em pixels da célula HD: é a altura que os heróis
## desenhados ocupam (medido: Ronin 218, MV 227, Lu 215). Toda espécie declara
## o tamanho dela como MÚLTIPLO disto, então "1.0" é um bicho do tamanho de
## gente e "1.35" é um monstro que olha o herói de cima.
ESTATURA_HEROI = 218.0

## O teto: com o pé em 304 numa célula de 320, nada pode passar de ~300 px de
## altura — a placa do jogo tira a escala da ALTURA DA CÉLULA, então desenhar
## maior que a célula não aumenta o bicho, só corta a cabeça dele.
ALTURA_MAXIMA = 300.0

## A luz. Vem de cima, da esquerda e da frente. Uma direção só no bestiário
## inteiro: quando cada bicho tem a sua, o grupo em campo parece colado de
## fontes diferentes, que é exatamente o defeito que a arte importada evita.
LUZ = np.array([-0.42, -0.80, 0.43])
LUZ = LUZ / np.linalg.norm(LUZ)


def _cor(h):
    """"#rrggbb" -> (r, g, b) em 0..1."""
    if not isinstance(h, str):
        return np.asarray(h, np.float32)
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)


def hexa(cor, escala=1.0, alfa=None):
    """Cor de trabalho -> tupla do PIL, para a camada de detalhe."""
    c = np.clip(_cor(cor) * escala, 0, 1)
    t = tuple(int(v * 255) for v in c)
    return t if alfa is None else t + (int(alfa * 255),)


## Materiais. Cada um diz COMO a superfície responde à luz e que textura ela
## carrega; a COR vem da espécie, porque duas criaturas de pelo não podem sair
## da mesma tinta só por serem as duas de pelo.
##
##   contraste — quanto a rampa abre (pedra abre, gosma fecha)
##   brilho    — tamanho do realce especular (quitina e gosma brilham)
##   textura   — o ruído que o material carrega
MATERIAIS = {
    "pelo":      {"contraste": 1.00, "brilho": 0.00, "textura": "risco"},
    "pele":      {"contraste": 0.95, "brilho": 0.06, "textura": "liso"},
    "carne":     {"contraste": 0.90, "brilho": 0.10, "textura": "liso"},
    "escama":    {"contraste": 1.05, "brilho": 0.18, "textura": "escama"},
    "quitina":   {"contraste": 1.15, "brilho": 0.30, "textura": "faixa"},
    "osso":      {"contraste": 1.10, "brilho": 0.08, "textura": "sulco"},
    "pedra":     {"contraste": 1.20, "brilho": 0.02, "textura": "mancha"},
    "metal":     {"contraste": 1.30, "brilho": 0.45, "textura": "liso"},
    "pano":      {"contraste": 0.95, "brilho": 0.00, "textura": "dobra"},
    "couro":     {"contraste": 1.00, "brilho": 0.12, "textura": "liso"},
    "gosma":     {"contraste": 0.70, "brilho": 0.40, "textura": "liso"},
    "fungo":     {"contraste": 0.95, "brilho": 0.05, "textura": "mancha"},
    "espirito":  {"contraste": 0.65, "brilho": 0.20, "textura": "veu"},
    "planta":    {"contraste": 1.00, "brilho": 0.06, "textura": "risco"},
    "agua":      {"contraste": 0.80, "brilho": 0.35, "textura": "liso"},
    "madeira":   {"contraste": 1.05, "brilho": 0.05, "textura": "risco"},
}
_NOMES_MAT = list(MATERIAIS.keys())

## A rampa de cinco tons, em fatores de valor e em desvio de temperatura.
## Sombra fria e luz quente: é a regra de pintura que faz a rampa parecer tinta
## em vez de multiplicação por um número.
_FATOR = np.array([0.46, 0.66, 0.87, 1.06, 1.22], np.float32)
_FRIO = np.array([1.12, 1.05, 1.00, 0.99, 0.97], np.float32)
_QUENTE = np.array([0.92, 0.97, 1.00, 1.03, 1.07], np.float32)


class Cena:
    """Uma célula em construção.

    As coordenadas de quem desenha são em ALTURAS: x=0 é o eixo do corpo, y=0
    é o chão e y=1 é o alto da cabeça. Assim o mesmo esqueleto serve um lobo de
    0,7 e um colosso de 1,4 sem nenhuma conta na mão de quem escreve a espécie
    — quem multiplica é aqui.
    """

    def __init__(self, altura, semente=0, centro=0.0, alto=None):
        self.k = float(altura) * SS            # pixels de trabalho por altura
        ## A tela de trabalho tem o DOBRO da largura da célula. Na largura exata
        ## o que passava da moldura era cortado calado — asa da vespa-rainha,
        ## ponta da wyrm, chifre da fera (achado pelo DIRETOR em 18/09/2026 na
        ## folha de contato). Com folga, `_fechar` MEDE quanto o desenho ocupa
        ## e `gera_bichos` reduz a espécie inteira até caber.
        self.w, self.h = LARG * SS * 2, ALT * SS
        self.chao = CHAO * SS
        self.cx = LARG * SS + centro * self.k
        ## Meia largura ocupada, em pixels da célula final, a partir do eixo.
        self.meia_largura = 0.0
        self.rng = np.random.default_rng(semente)
        self.partes = []
        self.detalhes = []
        ## `alto` foi a tentativa de deixar o que voa PAIRANDO na célula, e ela
        ## não funciona: `UnitSprite3D.escala_da_placa` ancora o boneco pela
        ## última linha com QUALQUER alfa, então o vão embaixo é descartado e a
        ## criatura desce para o chão do mesmo jeito — só que menor, porque o
        ## desenho ficou espremido no alto do quadro.
        ##
        ## Então todo bicho é ASSENTADO na linha 304, como as folhas dos heróis
        ## (ver `tools/recorta_caminhada_herois.py`, que assenta quadro a
        ## quadro). Quem voa mostra isso pela asa e pela perna pendurada, e o
        ## sobe-e-desce do passo quem faz é o jogo, no `ARCO_PASSO`.
        ##
        ## O campo continua aqui para o caso raro de uma pose precisar sair do
        ## chão de propósito (a derrota de quem cai de costas, por exemplo).
        self.alto = alto

    # --- conversão ------------------------------------------------------------
    def px(self, p):
        """Ponto em alturas -> pixel de trabalho."""
        x, y = p
        return (self.cx + x * self.k, self.chao - y * self.k)

    def r(self, v):
        return max(0.6, v * self.k)

    # --- peças ----------------------------------------------------------------
    def capsula(self, p0, p1, r0, r1=None, mat="pelo", cor=None, z=0.0, achata=1.0):
        """Segmento com raio (o osso com carne em volta). O corpo inteiro é
        feito disto: tronco, coxa, braço, dedo, chifre, cauda."""
        self.partes.append({"tipo": "capsula", "p0": self.px(p0), "p1": self.px(p1),
                            "r0": self.r(r0), "r1": self.r(r1 if r1 is not None else r0),
                            "mat": mat, "cor": cor, "z": z, "achata": achata})

    def elipse(self, c, rx, ry, mat="pele", cor=None, z=0.0, rot=0.0):
        self.partes.append({"tipo": "elipse", "c": self.px(c), "rx": self.r(rx),
                            "ry": self.r(ry), "mat": mat, "cor": cor, "z": z,
                            "rot": rot})

    def poligono(self, pts, mat="pano", cor=None, z=0.0, esp=0.35, raio=0.012):
        """Chapa fina: asa, barbatana, capa, lâmina. O `esp` é o quanto ela
        abaula — asa de morcego é quase plana, capa de pano abaula mais."""
        self.partes.append({"tipo": "poligono", "pts": [self.px(p) for p in pts],
                            "mat": mat, "cor": cor, "z": z, "esp": esp,
                            "raio": self.r(raio)})

    # --- detalhes (por cima da luz) -------------------------------------------
    def olho(self, c, raio, cor, pupila=None, brilho=True):
        self.detalhes.append({"tipo": "olho", "c": self.px(c), "r": self.r(raio),
                              "cor": cor, "pupila": pupila, "brilho": brilho})

    def marca(self, pts, cor, larg=0.012, fechado=False):
        self.detalhes.append({"tipo": "marca", "pts": [self.px(p) for p in pts],
                              "cor": cor, "larg": self.r(larg), "fechado": fechado})

    def mancha(self, c, rx, ry, cor, alfa=1.0, rot=0.0):
        self.detalhes.append({"tipo": "mancha", "c": self.px(c), "rx": self.r(rx),
                              "ry": self.r(ry), "cor": cor, "alfa": alfa, "rot": rot})

    # --- rasterização ---------------------------------------------------------
    def _campo(self, parte):
        """Cobertura, relevo e normal de UMA peça, só na caixa dela."""
        w, h = self.w, self.h
        if parte["tipo"] == "capsula":
            x0, y0 = parte["p0"]
            x1, y1 = parte["p1"]
            rmax = max(parte["r0"], parte["r1"]) / min(1.0, max(0.15, parte["achata"]))
            cx0 = int(max(0, min(x0, x1) - rmax - 2)); cx1 = int(min(w, max(x0, x1) + rmax + 3))
            cy0 = int(max(0, min(y0, y1) - rmax - 2)); cy1 = int(min(h, max(y0, y1) + rmax + 3))
            if cx1 <= cx0 or cy1 <= cy0:
                return None
            yy, xx = np.mgrid[cy0:cy1, cx0:cx1].astype(np.float32)
            dx, dy = x1 - x0, y1 - y0
            comp = dx * dx + dy * dy
            t = (((xx - x0) * dx + (yy - y0) * dy) / comp) if comp > 0 else np.zeros_like(xx)
            t = np.clip(t, 0.0, 1.0)
            ex = xx - (x0 + t * dx)
            ey = (yy - (y0 + t * dy)) / max(0.15, parte["achata"])
            dist = np.sqrt(ex * ex + ey * ey)
            raio = parte["r0"] + t * (parte["r1"] - parte["r0"])
            dentro = raio - dist
            alt = np.sqrt(np.clip(raio * raio - dist * dist, 0, None))
            nx = ex / np.maximum(raio, 1e-3)
            ny = ey / np.maximum(raio, 1e-3)
        elif parte["tipo"] == "elipse":
            x0, y0 = parte["c"]
            rx, ry = parte["rx"], parte["ry"]
            rmax = max(rx, ry) + 2
            cx0 = int(max(0, x0 - rmax)); cx1 = int(min(w, x0 + rmax + 1))
            cy0 = int(max(0, y0 - rmax)); cy1 = int(min(h, y0 + rmax + 1))
            if cx1 <= cx0 or cy1 <= cy0:
                return None
            yy, xx = np.mgrid[cy0:cy1, cx0:cx1].astype(np.float32)
            ca, sa = np.cos(parte["rot"]), np.sin(parte["rot"])
            ux = (xx - x0) * ca + (yy - y0) * sa
            uy = -(xx - x0) * sa + (yy - y0) * ca
            ex, ey = ux / rx, uy / ry
            q = np.sqrt(ex * ex + ey * ey)
            escala = min(rx, ry)
            dentro = (1.0 - q) * escala
            alt = np.sqrt(np.clip(1.0 - q * q, 0, None)) * escala
            nx = ex * ca - ey * sa
            ny = ex * sa + ey * ca
        else:  # polígono
            pts = parte["pts"]
            xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
            m = parte["raio"] + 4
            cx0 = int(max(0, min(xs) - m)); cx1 = int(min(w, max(xs) + m + 1))
            cy0 = int(max(0, min(ys) - m)); cy1 = int(min(h, max(ys) + m + 1))
            if cx1 <= cx0 or cy1 <= cy0:
                return None
            mol = Image.new("L", (cx1 - cx0, cy1 - cy0), 0)
            ImageDraw.Draw(mol).polygon([(p[0] - cx0, p[1] - cy0) for p in pts], fill=255)
            cheio = np.asarray(mol).astype(np.float32) / 255.0
            ## Distância ao contorno por erosões sucessivas seria cara: uso um
            ## borrão como aproximação. Serve — a chapa é fina e o que interessa
            ## é o abaulamento suave do meio para a borda.
            suave = np.asarray(mol.filter(ImageFilter.GaussianBlur(
                max(1.5, parte["raio"] * 1.6)))).astype(np.float32) / 255.0
            dentro = (cheio - 0.5) * 6.0
            alt = suave * max(2.0, parte["raio"]) * parte["esp"] * 2.2
            gy, gx = np.gradient(suave)
            nx = -gx * 22.0 * parte["esp"]
            ny = -gy * 22.0 * parte["esp"]
        cob = np.clip(dentro * (1.0 / SS) + 0.5, 0.0, 1.0)
        return ((cx0, cy0, cx1, cy1), cob.astype(np.float32), alt.astype(np.float32),
                nx.astype(np.float32), ny.astype(np.float32))

    def _compor(self):
        w, h = self.w, self.h
        ident = np.full((h, w), -1, np.int32)
        prof = np.full((h, w), -1e9, np.float32)
        alfa = np.zeros((h, w), np.float32)
        relevo = np.zeros((h, w), np.float32)
        nx = np.zeros((h, w), np.float32)
        ny = np.zeros((h, w), np.float32)
        mat = np.zeros((h, w), np.int32)
        cor = np.zeros((h, w, 3), np.float32)
        for i, parte in enumerate(sorted(self.partes, key=lambda p: p["z"])):
            campo = self._campo(parte)
            if campo is None:
                continue
            (x0, y0, x1, y1), cob, alt, pnx, pny = campo
            fatia = (slice(y0, y1), slice(x0, x1))
            sobre = (cob > 0.5) & (parte["z"] >= prof[fatia])
            ident[fatia] = np.where(sobre, i, ident[fatia])
            prof[fatia] = np.where(sobre, parte["z"], prof[fatia])
            relevo[fatia] = np.where(sobre, alt, relevo[fatia])
            nx[fatia] = np.where(sobre, pnx, nx[fatia])
            ny[fatia] = np.where(sobre, pny, ny[fatia])
            mat[fatia] = np.where(sobre, _NOMES_MAT.index(parte["mat"]), mat[fatia])
            c = _cor(parte["cor"] if parte["cor"] is not None else "#9a9a9a")
            for canal in range(3):
                cor[fatia + (canal,)] = np.where(sobre, c[canal], cor[fatia + (canal,)])
            alfa[fatia] = np.maximum(alfa[fatia], cob)
        return ident, alfa, relevo, nx, ny, mat, cor

    def _textura(self, tipo, forma):
        """Ruído do material, em passos de TOM (não de cor): o desenho ganha
        variação sem sair da rampa, que é o que mantém a leitura à distância."""
        h, w = forma
        if tipo == "liso":
            return np.zeros(forma, np.float32)
        r = self.rng
        if tipo == "risco":                      # pelo, capim, madeira
            base = r.normal(0, 1, forma).astype(np.float32)
            base = (base + np.roll(base, 1, 0) + np.roll(base, 2, 0)) / 3.0
            return base * 0.45
        if tipo == "faixa":                      # quitina: anéis
            yy = np.mgrid[0:h, 0:w][0].astype(np.float32)
            return np.sin(yy / (5.0 * SS)) * 0.38
        if tipo == "escama":
            yy, xx = np.mgrid[0:h, 0:w]
            return (np.sin(yy / (4.0 * SS)) * np.sin(xx / (4.0 * SS))).astype(np.float32) * 0.34
        if tipo in ("mancha", "veu"):             # pedra, fungo, espírito
            lado = 3 * SS if tipo == "mancha" else 2 * SS
            g = r.normal(0, 1, (h // lado + 2, w // lado + 2)).astype(np.float32)
            g = np.asarray(Image.fromarray(((g * 40) + 128).clip(0, 255).astype(np.uint8))
                           .resize((w, h), Image.BICUBIC), np.float32)
            return (g - 128.0) / 40.0 * (0.50 if tipo == "mancha" else 0.30)
        if tipo == "sulco":                      # osso
            yy = np.mgrid[0:h, 0:w][0].astype(np.float32)
            return np.sin(yy / (2.6 * SS)) * 0.22
        if tipo == "dobra":                      # pano
            xx = np.mgrid[0:h, 0:w][1].astype(np.float32)
            return np.sin(xx / (3.4 * SS) + np.sin(xx / (11.0 * SS))) * 0.40
        return np.zeros(forma, np.float32)

    def desenhar(self, contorno=None):
        """Pinta e devolve a célula final 256×320, alfa binário, pé na linha."""
        ident, alfa, relevo, nx, ny, mat, cor = self._compor()
        forma = alfa.shape
        corpo = alfa > 0.35
        if not corpo.any():
            return Image.new("RGBA", (LARG, ALT), (0, 0, 0, 0))

        nz = np.full(forma, 0.80, np.float32)
        norma = np.sqrt(nx * nx + ny * ny + nz * nz)
        lam = (nx * LUZ[0] + ny * LUZ[1] + nz * LUZ[2]) / np.maximum(norma, 1e-4)

        saida = np.zeros(forma + (3,), np.float32)
        teto = max(1e-3, float(relevo[corpo].max()))
        cava = np.clip(1.0 - relevo / teto, 0, 1) ** 3 * 0.10
        for idx, nome in enumerate(_NOMES_MAT):
            m = (mat == idx) & corpo
            if not m.any():
                continue
            prop = MATERIAIS[nome]
            t = np.clip(lam * 0.62 + 0.46, 0.0, 1.0)
            t = t + self._textura(prop["textura"], forma) * 0.11 - cava
            passo = np.clip((t * 5.0).astype(np.int32), 0, 4)
            for p in range(5):
                sel = m & (passo == p)
                if not sel.any():
                    continue
                cs = cor[sel]
                f = _FATOR[p] ** prop["contraste"]
                saida[sel] = np.stack([
                    np.clip(cs[:, 0] * f * _QUENTE[p], 0, 1),
                    np.clip(cs[:, 1] * f, 0, 1),
                    np.clip(cs[:, 2] * f * _FRIO[p], 0, 1)], 1)
            if prop["brilho"] > 0:
                bri = np.clip((lam - 0.84) / 0.16, 0, 1) * prop["brilho"]
                sel = m & (bri > 0.01)
                if sel.any():
                    saida[sel] = np.clip(saida[sel] + bri[sel][:, None], 0, 1)

        ## Vinco interno: onde a peça de cima encosta na de baixo. É ele que
        ## separa braço de tronco sem precisar de contorno preto em tudo.
        borda = np.zeros(forma, bool)
        for eixo, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
            borda |= (np.roll(ident, d, eixo) != ident) & corpo & np.roll(corpo, d, eixo)
        saida[borda] *= 0.76

        img = np.zeros(forma + (4,), np.float32)
        img[..., :3] = saida
        img[..., 3] = np.where(corpo, 1.0, 0.0)

        ## Contorno por fora, na cor média do bicho escurecida: preto puro
        ## endurece o desenho e destoa das folhas desenhadas dos heróis.
        fora = np.zeros(forma, bool)
        for eixo, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
            fora |= np.roll(corpo, d, eixo)
        anel = fora & ~corpo
        media = cor[corpo].mean(0)
        linha = _cor(contorno) if contorno else np.clip(media * 0.28, 0.02, 0.5)
        img[anel, :3] = linha
        img[anel, 3] = 1.0

        pil = Image.fromarray((img * 255).astype(np.uint8), "RGBA")
        d = ImageDraw.Draw(pil, "RGBA")
        for det in self.detalhes:
            self._detalhe(d, det)
        return self._fechar(pil)

    def _detalhe(self, d, det):
        if det["tipo"] == "olho":
            x, y = det["c"]; r = det["r"]
            d.ellipse([x - r, y - r, x + r, y + r], fill=hexa(det["cor"]))
            if det["pupila"]:
                rp = max(1.0, r * 0.42)
                d.ellipse([x - rp, y - rp, x + rp, y + rp], fill=hexa(det["pupila"]))
            if det["brilho"]:
                rb = max(1.0, r * 0.30)
                bx, by = x - r * 0.33, y - r * 0.33
                d.ellipse([bx - rb, by - rb, bx + rb, by + rb], fill=(255, 255, 255, 215))
        elif det["tipo"] == "marca":
            pts = det["pts"]
            if det["fechado"]:
                d.polygon(pts, fill=hexa(det["cor"]))
            elif len(pts) > 1:
                d.line(pts, fill=hexa(det["cor"]), width=int(max(1, det["larg"])),
                       joint="curve")
        elif det["tipo"] == "mancha":
            x, y = det["c"]
            d.ellipse([x - det["rx"], y - det["ry"], x + det["rx"], y + det["ry"]],
                      fill=hexa(det["cor"], alfa=det["alfa"]))

    def _fechar(self, pil):
        """Reduz, binariza o alfa e assenta o pé na linha 304."""
        ## Reduzir com alfa direto cria halo escuro na borda: multiplico a cor
        ## pelo alfa antes e desfaço depois.
        a = np.asarray(pil).astype(np.float32) / 255.0
        a[..., :3] *= a[..., 3:4]
        red = Image.fromarray((a * 255).astype(np.uint8), "RGBA").resize(
            (LARG * 2, ALT), Image.LANCZOS)
        b = np.asarray(red).astype(np.float32) / 255.0
        af = b[..., 3]
        rgb = np.where(af[..., None] > 0.004, b[..., :3] / np.maximum(af[..., None], 1e-3), 0)
        duro = af >= 0.5
        fim = np.zeros((ALT, LARG * 2, 4), np.uint8)
        fim[..., :3] = np.clip(rgb * 255, 0, 255).astype(np.uint8)
        fim[..., 3] = np.where(duro, 255, 0)
        fim[~duro] = 0
        larga = Image.fromarray(fim, "RGBA")
        caixa = larga.getbbox()
        if caixa is None:
            self.larga = larga
            return larga.crop((LARG // 2, 0, LARG // 2 + LARG, ALT))
        self.meia_largura = float(max(LARG - caixa[0], caixa[2] - LARG))
        alvo = CHAO if self.alto is None else CHAO - int(round(self.alto * self.k / SS))
        dy = int(alvo - caixa[3])
        if dy:
            dy = max(-caixa[1], min(dy, ALT - caixa[3]))
            novo = Image.new("RGBA", larga.size, (0, 0, 0, 0))
            novo.alpha_composite(larga, (0, dy))
            larga = novo
        ## A imagem larga fica guardada: é dela que `gera_bichos` recorta a
        ## célula na largura que a espécie precisa. O jogo tira a escala da placa
        ## da ALTURA da célula, então uma célula mais larga não muda o tamanho do
        ## bicho — só deixa de cortar a asa e a cauda.
        self.larga = larga
        return larga.crop((LARG // 2, 0, LARG // 2 + LARG, ALT))
        alvo = CHAO if self.alto is None else CHAO - int(round(self.alto * self.k / SS))
        dy = int(alvo - caixa[3])
        if dy:
            dy = max(-caixa[1], min(dy, ALT - caixa[3]))
            novo = Image.new("RGBA", (LARG, ALT), (0, 0, 0, 0))
            novo.alpha_composite(img, (0, dy))
            img = novo
        return img
