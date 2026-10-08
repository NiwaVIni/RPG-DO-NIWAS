# -*- coding: utf-8 -*-
"""As 50 espécies do bestiário e a qual inimigo cada uma pertence.

Pedido do cliente (17/09/2026): animações para os inimigos COMUNS, cinquenta ao
todo, variados, "pode repetir apenas duas espécies", com o corpo na proporção
dos heróis e alguns maiores por serem monstros.

Como isso foi resolvido, com os números na mesa:

* o bestiário tem 60 fichas, das quais OITO são nomeadas (Grahl, Kaelor, Vhorn,
  Ysbra, o Cantor de Pedra, a Boca da Enseada, a Coroa Afogada e a Mãe-Esporo
  Antiga). Elas são chefe, não inimigo comum, e continuam com as folhas
  desenhadas que já tinham;
* sobram 52 inimigos comuns. Cinquenta folhas cobrem os 52 porque EXATAMENTE
  DUAS espécies servem dois inimigos cada: o Eco (Comum e Elite) e o Trapaceiro
  (Comum e Elite) — nesses dois pares o que separa os postos já é o nível, que
  o jogo pinta por cima (`ArteImportada.tinta_de`). Todo o resto tem desenho
  próprio, inclusive os Ancestrais, que antes eram o mesmo boneco em outra cor.

A ESTATURA é múltiplo da do herói (218 px na célula HD). Gente-morta e
salteador ficam perto de 1,0; bicho pequeno cai para 0,5; monstro sobe até
1,35, que é o teto real da célula — acima disso o desenho não cresce, só perde
a cabeça no corte (ver `bicho_pincel.ALTURA_MAXIMA`).
"""

from bicho_pincel import ESTATURA_HEROI as H


def _e(plano, altura, **kw):
    d = {"plano": plano, "altura": H * altura}
    d.update(kw)
    return d


## Paletas de família, herdadas de `SpriteFactory.PALETAS_INIMIGO` para o
## bestiário não trocar de cor ao trocar de desenho: quem reconhecia um Eco pelo
## azul-violeta continua reconhecendo.
ESPECIES = {

    # --- Afogados: marujos que voltaram do fundo. Bípedes, inchados, com alga.
    "bicho_afogado_raso": _e(
        "bipede", 0.94, semente=101, material="carne", roupa=True, cabelo=True,
        bota=True, rosto="dentes", largura=1.02, grossura=1.05, arma=None,
        cores={"corpo": "#4a7370", "cabeca": "#54807a", "braco": "#4a7370",
               "perna": "#33544f", "roupa": "#2f4a4c", "cabelo": "#26463f",
               "pe": "#243b38", "olho": "#dcfff2", "pupila": "#12221f",
               "boca": "#152a26", "cinto": "#24393a", "bota": "#243b38"}),
    "bicho_afogado_coral": _e(
        "bipede", 1.00, semente=102, material="carne", roupa=True, chifre=True,
        chifres=4, bota=True, rosto="dentes", largura=1.05, grossura=1.08,
        cores={"corpo": "#4d7b84", "cabeca": "#588a90", "braco": "#4d7b84",
               "perna": "#33565e", "roupa": "#2b4a54", "chifre": "#e8a89a",
               "pe": "#22343a", "olho": "#ffe9a6", "pupila": "#16262c",
               "boca": "#152329", "cinto": "#22343a", "bota": "#22343a"}),
    "bicho_timoneiro_afogado": _e(
        "bipede", 1.08, semente=103, material="carne", roupa=True, capuz=True,
        ombreira=True, bota=True, arma="lanca", largura=1.06, grossura=1.06,
        cores={"corpo": "#436b70", "cabeca": "#4d7a7c", "braco": "#436b70",
               "perna": "#2b4750", "roupa": "#1f3b46", "capuz": "#24424c",
               "vao": "#0a1418", "olho": "#ffd166", "ombreira": "#5a4632",
               "cinto": "#3a2d22", "bota": "#2a2118", "arma": "#9fb0b8",
               "cabo": "#4a3426", "pe": "#2a2118"}),

    # --- Alcateia da Névoa: lobos cinza-azulados da mata alta.
    "bicho_filhote_faminto": _e(
        "quadrupede", 0.51, semente=111, material="pelo", cranio=0.108,
        lombo=0.56, comprimento=0.54, largura=1.05, orelha=True,
        cores={"corpo": "#6d707a", "ventre": "#565a63", "cabeca": "#73767f",
               "focinho": "#5b5e66", "olho": "#ffd166", "pupila": "#1a1712",
               "cauda": "#5f636c", "pata": "#4a4d55", "presa": "#f3eee2",
               "orelha": "#5f636c"}),
    "bicho_lobo_nevoa": _e(
        "quadrupede", 0.79, semente=112, material="pelo", cranio=0.098,
        crista=True, cores={
            "corpo": "#6b6e78", "ventre": "#4e525a", "cabeca": "#71747e",
            "focinho": "#565961", "olho": "#ffd166", "pupila": "#1a1712",
            "cauda": "#5c606a", "pata": "#43464d", "presa": "#f3eee2",
            "crista": "#8d919b", "orelha": "#5c606a"}),
    "bicho_alfa_nevoa": _e(
        "quadrupede", 1.00, semente=113, material="pelo", cranio=0.104,
        crista=True, chifre_bicho=True, largura=1.12, lombo=0.58,
        cores={"corpo": "#575b66", "ventre": "#3f434b", "cabeca": "#5d6169",
               "focinho": "#484c53", "olho": "#ff9a3c", "pupila": "#160f0a",
               "cauda": "#4c505a", "pata": "#35383e", "presa": "#f6f1e5",
               "crista": "#9aa0ac", "chifre": "#ded2b6", "orelha": "#4c505a"}),

    # --- Asas da Falésia: o que voa no paredão.
    "bicho_morcego_sanguineo": _e(
        "alado", 1.03, semente=121, material="pelo", asa="membrana", voo=0.32,
        cranio=0.082, envergadura=0.46, orelha=True, largura=0.95,
        cores={"corpo": "#5c3f46", "ventre": "#73525a", "cabeca": "#63454c",
               "focinho": "#4e3238", "asa": "#432c33", "osso_asa": "#7a5a60",
               "olho": "#ff7b52", "pupila": "#1a0d0c", "presa": "#f4ece0",
               "orelha": "#4e3238", "perna": "#4e3238"}),
    "bicho_estrige_falesia": _e(
        "alado", 2.00, semente=122, material="pelo", asa="pena", voo=0.26,
        cranio=0.090, envergadura=0.40, orelha=False, focinho=0.55,
        cores={"corpo": "#6b5566", "ventre": "#8a7182", "cabeca": "#735c6e",
               "focinho": "#c8a05c", "asa": "#5a4552", "olho": "#ffce6b",
               "pupila": "#1c1018", "garra": "#d9c39a", "perna": "#5a4552",
               "presa": "#f2e7d6"}),
    "bicho_grito_de_asa": _e(
        "alado", 1.82, semente=123, material="pelo", asa="membrana", voo=0.30,
        cranio=0.098, envergadura=0.44, chifre_bicho=True, largura=1.12,
        cores={"corpo": "#4d3140", "ventre": "#68455a", "cabeca": "#563648",
               "focinho": "#402634", "asa": "#3a2330", "osso_asa": "#73505f",
               "olho": "#ffa14f", "pupila": "#170c0f", "chifre": "#d6c3a6",
               "presa": "#f6efe2", "perna": "#402634", "orelha": "#402634"}),

    # --- Cardume: o que sobe do raso.
    "bicho_lambedor_casco": _e(
        "larva", 1.12, semente=131, material="carne", aneis=7, largura=1.05,
        cores={"corpo": "#5a8290", "anel": "#486b78", "cabeca": "#6b94a1",
               "olho": "#10191c", "presa": "#e8f2f4", "goela": "#5b2430"}),
    "bicho_bote_prateado": _e(
        "peixe", 1.24, semente=132, material="escama", voo=0.20, largura=1.05,
        dentes_peixe=True,
        cores={"corpo": "#7d93a0", "ventre": "#cfdde3", "barbatana": "#9fc3d2",
               "olho": "#f4f7f8", "pupila": "#12181c", "goela": "#5b1f25"}),
    "bicho_peixe_lanterna": _e(
        "peixe", 1.52, semente=133, material="escama", voo=0.22, lanterna=True,
        dentes_peixe=True, largura=1.10,
        cores={"corpo": "#2e5a6b", "ventre": "#8fb6c2", "barbatana": "#79b8cc",
               "olho": "#f4f7f8", "pupila": "#12181c", "luz": "#ffe9a6",
               "haste": "#24414d", "goela": "#4a1620"}),

    # --- Colossos (a família "Chefes" tem três postos COMUNS em campo).
    "bicho_colosso": _e(
        "colosso", 1.28, semente=141, material="pedra", largura=1.26,
        cranio=0.094,
        cores={"corpo": "#75695a", "perna": "#6a5f52", "braco": "#7d7162",
               "cabeca": "#6a5f52", "mao": "#7d7162", "ombreira": "#857967",
               "pe": "#5e544a", "olho": "#ffcf6b", "entulho": "#6f6456"}),
    "bicho_colosso_elite": _e(
        "colosso", 1.32, semente=142, material="pedra", largura=1.30,
        nucleo=True, cranio=0.094,
        cores={"corpo": "#6f6250", "perna": "#645848", "braco": "#786b58",
               "cabeca": "#645848", "mao": "#786b58", "ombreira": "#82755f",
               "pe": "#574d40", "olho": "#ffcf6b", "nucleo": "#c7822f",
               "brilho_nucleo": "#ffe3b0", "entulho": "#6a5e4e"}),
    "bicho_colosso_ancestral": _e(
        "colosso", 1.35, semente=143, material="pedra", largura=1.34,
        nucleo=True, coroa=True, cranio=0.096,
        cores={"corpo": "#6a5a46", "perna": "#5e5040", "braco": "#73634d",
               "cabeca": "#5e5040", "mao": "#73634d", "ombreira": "#7e6d54",
               "pe": "#524739", "olho": "#ffdf8f", "nucleo": "#b65f22",
               "brilho_nucleo": "#ffd9a6", "coroa": "#8a7657", "entulho": "#655742"}),

    # --- Ecos: o manto azul-violeta sem ninguém dentro.
    #     `bicho_eco` é UMA das duas espécies que servem dois inimigos.
    "bicho_eco": _e(
        "amorfo", 1.02, semente=151, material="espirito", manto=True, maos=True,
        cores={"corpo": "#5a5f8f", "manto": "#5a5f8f", "capuz": "#4c5079",
               "vao": "#0d1020", "olho": "#e8ecff", "mao": "#d9d2c0"}),
    "bicho_eco_coral": _e(
        "amorfo", 1.04, semente=152, material="espirito", manto=True, maos=True,
        largura=1.05,
        cores={"corpo": "#4f6d93", "manto": "#4f6d93", "capuz": "#3f5a7c",
               "vao": "#0a1420", "olho": "#ffd9a6", "mao": "#e3cbb4"}),
    "bicho_eco_ancestral": _e(
        "amorfo", 1.18, semente=153, material="espirito", manto=True, maos=True,
        largura=1.10,
        cores={"corpo": "#474a75", "manto": "#474a75", "capuz": "#383a5e",
               "vao": "#080914", "olho": "#b9f0ff", "mao": "#cfc7b2"}),

    # --- Espíritos Elementais: quatro humores do mesmo corpo de névoa.
    "bicho_espirito_igneo": _e(
        "amorfo", 0.96, semente=161, material="espirito", um_olho=True,
        largura=0.96, bolhas=[(-0.12, 0.62, 0.05), (0.14, 0.50, 0.04)],
        cores={"corpo": "#c9622a", "miolo": "#ffb257", "bolha": "#ffd48a",
               "olho": "#fff3d0", "pupila": "#4a1a06",
               "pseudopode": "#e08239"}),
    "bicho_espirito_glacial": _e(
        "amorfo", 0.96, semente=162, material="gosma", um_olho=True,
        largura=0.92, bolhas=[(-0.10, 0.66, 0.05), (0.13, 0.46, 0.05)],
        cores={"corpo": "#6fb6cf", "miolo": "#c6ecf7", "bolha": "#e6f8ff",
               "olho": "#ffffff", "pupila": "#16404f", "pseudopode": "#83c6dc"}),
    "bicho_espirito_eolico": _e(
        "amorfo", 1.00, semente=163, material="espirito", um_olho=True,
        largura=1.06, bolhas=[(-0.16, 0.58, 0.06), (0.16, 0.66, 0.05)],
        cores={"corpo": "#9fb8a8", "miolo": "#dfeee4", "bolha": "#f0f7f2",
               "olho": "#ffffff", "pupila": "#2c4438", "pseudopode": "#b0c7b8"}),
    "bicho_espirito_telurico": _e(
        "amorfo", 1.02, semente=164, material="pedra", um_olho=True,
        largura=1.10, bolhas=[(-0.14, 0.44, 0.07), (0.15, 0.58, 0.06)],
        cores={"corpo": "#8a7350", "miolo": "#b59a68",
               "bolha": "#6f8a4e", "olho": "#ffe9a6", "pupila": "#2a2013",
               "pseudopode": "#7d6746"}),

    # --- Feras da Maré: o que caça na arrebentação.
    "bicho_fera_mare": _e(
        "quadrupede", 0.85, semente=171, material="pele", cranio=0.100,
        barbatana=True, crista=True, largura=1.05,
        cores={"corpo": "#3f7a72", "ventre": "#7fb3a6", "cabeca": "#44847b",
               "focinho": "#356a63", "olho": "#d8ffe8", "pupila": "#0e2320",
               "cauda": "#36685f", "pata": "#2a534c", "presa": "#eef7f2",
               "crista": "#9fd8c6", "orelha": "#36685f"}),
    "bicho_fera_mare_elite": _e(
        "quadrupede", 1.06, semente=172, material="pele", cranio=0.104,
        crista=True, chifre_bicho=True, largura=1.12, lombo=0.58,
        cores={"corpo": "#356c72", "ventre": "#6fa8ae", "cabeca": "#3a757b",
               "focinho": "#2c5c62", "olho": "#c8fff0", "pupila": "#0b1e20",
               "cauda": "#2e5f65", "pata": "#24484d", "presa": "#f2fbf7",
               "crista": "#8fd0d8", "chifre": "#d9e8e2", "orelha": "#2e5f65"}),
    "bicho_fera_mare_ancestral": _e(
        "quadrupede", 1.18, semente=173, material="pele", cranio=0.110,
        crista=True, chifre_bicho=True, largura=1.20, lombo=0.60,
        comprimento=0.66,
        cores={"corpo": "#2b5b64", "ventre": "#5e929b", "cabeca": "#2f636c",
               "focinho": "#244f57", "olho": "#a6ffe4", "pupila": "#08181b",
               "cauda": "#265058", "pata": "#1c3d44", "presa": "#f6fdfa",
               "crista": "#7ec4d0", "chifre": "#cfe4e0", "orelha": "#265058"}),

    # --- Fungos da Mata.
    "bicho_chapeu_cinzento": _e(
        "fungo", 0.80, semente=181, chapeu=0.34, lamela=True,
        pintas=[(-0.30, 0.20, 0.13), (0.28, 0.30, 0.11), (0.02, 0.42, 0.09)],
        cores={"corpo": "#cdbba0", "talo": "#dbcbb0", "chapeu": "#8a8478",
               "pinta": "#efe3cf", "olho": "#2b2118", "lamela": "#c9b79b",
               "braco": "#d3c2a6", "pe": "#b9a88c"}),
    "bicho_mae_esporo": _e(
        "fungo", 1.10, semente=182, chapeu=0.42, chapeu_alto=0.70, lamela=True,
        largura=1.12,
        pintas=[(-0.34, 0.24, 0.15), (0.30, 0.34, 0.12), (0.00, 0.50, 0.11)],
        cores={"corpo": "#c2a98c", "talo": "#d2bd9e", "chapeu": "#7b5f6e",
               "pinta": "#e8d6c6", "olho": "#ffd166", "lamela": "#b9a184",
               "braco": "#c9b393", "pe": "#ac9578"}),
    "bicho_sopro_de_mofo": _e(
        "amorfo", 0.88, semente=183, material="fungo", largura=1.14,
        bolhas=[(-0.18, 0.56, 0.08), (0.17, 0.64, 0.07), (0.04, 0.34, 0.06)],
        cores={"corpo": "#8d9a72", "miolo": "#b9c496", "bolha": "#cdd8ac",
               "olho": "#f4ffd9", "pupila": "#242c18", "pseudopode": "#7e8b66"}),

    # --- Geleiformes.
    "bicho_geleiforme": _e(
        "amorfo", 0.80, semente=191, material="gosma", largura=1.05,
        bolhas=[(-0.10, 0.34, 0.05), (0.12, 0.24, 0.04)],
        cores={"corpo": "#5aa8bd", "miolo": "#a2dcea", "bolha": "#cdeff7",
               "olho": "#ffffff", "pupila": "#123c46", "pseudopode": "#69b4c8"}),
    "bicho_geleiforme_elite": _e(
        "amorfo", 0.96, semente=192, material="gosma", largura=1.10,
        bolhas=[(-0.14, 0.44, 0.06), (0.14, 0.30, 0.05), (0.02, 0.62, 0.04)],
        cores={"corpo": "#4f9fae", "miolo": "#8fd2dd", "bolha": "#bfeaf0",
               "olho": "#ffffff", "pupila": "#0f3941", "pseudopode": "#5cadbb"}),
    "bicho_geleiforme_ancestral": _e(
        "amorfo", 1.16, semente=193, material="gosma", largura=1.18,
        bolhas=[(-0.18, 0.50, 0.07), (0.16, 0.36, 0.06), (0.00, 0.66, 0.05),
                (-0.06, 0.24, 0.04)],
        cores={"corpo": "#3f8fa4", "miolo": "#7ec6d6", "bolha": "#b2e4ee",
               "olho": "#ffffff", "pupila": "#0b2e37", "pseudopode": "#4c9cb0"}),

    # --- Guardiões de Pedra.
    "bicho_guardiao_pedra": _e(
        "colosso", 1.18, semente=201, material="pedra", largura=1.20,
        cranio=0.092,
        cores={"corpo": "#7e7d76", "perna": "#71706a", "braco": "#87867f",
               "cabeca": "#71706a", "mao": "#87867f", "ombreira": "#908f87",
               "pe": "#65645e", "olho": "#9fe8d2", "entulho": "#75746e"}),
    "bicho_guardiao_elite": _e(
        "colosso", 1.26, semente=202, material="pedra", largura=1.26,
        nucleo=True, cranio=0.092,
        cores={"corpo": "#76756f", "perna": "#6a6963", "braco": "#807f78",
               "cabeca": "#6a6963", "mao": "#807f78", "ombreira": "#8a8981",
               "pe": "#5e5d58", "olho": "#9fe8d2", "nucleo": "#2f8fb8",
               "brilho_nucleo": "#cdf3ff", "entulho": "#6e6d67"}),
    "bicho_guardiao_ancestral": _e(
        "colosso", 1.34, semente=203, material="pedra", largura=1.32,
        nucleo=True, coroa=True, cranio=0.094,
        cores={"corpo": "#6e6d69", "perna": "#63625e", "braco": "#787772",
               "cabeca": "#63625e", "mao": "#787772", "ombreira": "#828178",
               "pe": "#575651", "olho": "#b9ffe8", "nucleo": "#2aa08f",
               "brilho_nucleo": "#d6fff4", "coroa": "#8d8c83", "entulho": "#66655f"}),

    # --- Ossada: esqueleto que se levanta com o que achou no fundo.
    "bicho_ossada_rasa": _e(
        "bipede", 0.95, semente=211, material="osso", largura=0.92,
        grossura=0.86, rosto="dentes", arma=None,
        cores={"corpo": "#c9c3b1", "cabeca": "#d3cdbb", "braco": "#c9c3b1",
               "perna": "#bdb7a6", "olho": "#5ce0b0", "pupila": "#0d2a22",
               "boca": "#2a2620", "pe": "#a9a393"}),
    "bicho_ossada_armada": _e(
        "bipede", 1.00, semente=212, material="osso", largura=1.00,
        grossura=0.92, rosto="dentes", arma="espada", ombreira=True,
        mat_ombreira="metal", roupa=True, mat_roupa="metal",
        cores={"corpo": "#c4beac", "cabeca": "#cec8b6", "braco": "#c4beac",
               "perna": "#b7b1a0", "roupa": "#6c7076", "ombreira": "#7d8189",
               "olho": "#5ce0b0", "pupila": "#0d2a22", "boca": "#2a2620",
               "arma": "#b4bcc2", "cabo": "#4a3426", "cinto": "#3a2f24",
               "pe": "#9d9788"}),
    "bicho_ossada_coroada": _e(
        "bipede", 1.08, semente=213, material="osso", largura=0.98,
        grossura=0.90, rosto="dentes", arma="cajado", chifre=True, chifres=2,
        roupa=True, cores={
            "corpo": "#bfb9a7", "cabeca": "#cac4b2", "braco": "#bfb9a7",
            "perna": "#b2ac9c", "roupa": "#4a3f5e", "chifre": "#e0d6b8",
            "olho": "#8ef0c6", "pupila": "#0d2a22", "boca": "#2a2620",
            "arma": "#b4bcc2", "cabo": "#4a3426", "gema": "#8ef0c6",
            "cinto": "#332b3f", "pe": "#98927f"}),

    # --- Salteadores da Enseada: gente viva, e a única que usa arma de gente.
    "bicho_rapina": _e(
        "bipede", 0.97, semente=221, material="pele", roupa=True, capuz=True,
        bota=True, arma="adaga", largura=0.96, grossura=0.94,
        cores={"corpo": "#b08a6a", "cabeca": "#bd9576", "braco": "#b08a6a",
               "perna": "#4a4238", "roupa": "#5c5243", "capuz": "#4e4436",
               "vao": "#171208", "olho": "#ffe9c4", "arma": "#c3cbd0",
               "cabo": "#3a2b1f", "cinto": "#332619", "bota": "#2f2419",
               "pe": "#2f2419"}),
    "bicho_besteiro_enseada": _e(
        "bipede", 0.98, semente=222, material="pele", roupa=True, cabelo=True,
        bota=True, arma="besta", largura=1.00, grossura=0.98,
        cores={"corpo": "#b5906e", "cabeca": "#c2997a", "braco": "#b5906e",
               "perna": "#44423a", "roupa": "#6a5a3e", "cabelo": "#3b2a1c",
               "olho": "#f6efe0", "pupila": "#22190f", "arma": "#8a6a44",
               "cabo": "#3a2b1f", "cinto": "#3a2b1f", "bota": "#33281c",
               "pe": "#33281c"}),
    "bicho_capanga_porao": _e(
        "bipede", 1.06, semente=223, material="pele", roupa=True, cabelo=True,
        bota=True, ombreira=True, arma="machado", largura=1.16, grossura=1.12,
        cores={"corpo": "#a8825f", "cabeca": "#b58c68", "braco": "#a8825f",
               "perna": "#3e3a32", "roupa": "#5a4028", "cabelo": "#2c1e12",
               "ombreira": "#4a3524", "olho": "#f6efe0", "pupila": "#22190f",
               "arma": "#b9c2c8", "cabo": "#4a3426", "cinto": "#3a2b1f",
               "bota": "#2e251a", "pe": "#2e251a"}),
    "bicho_rompe_cais": _e(
        "bipede", 1.18, semente=224, material="pele", roupa=True, capuz=True,
        bota=True, ombreira=True, arma="machado", largura=1.26, grossura=1.22,
        cores={"corpo": "#9c7857", "cabeca": "#a8825f", "braco": "#9c7857",
               "perna": "#3a352d", "roupa": "#4c3722", "capuz": "#42301e",
               "vao": "#140e06", "ombreira": "#5e4229", "olho": "#ffd166",
               "arma": "#aab3ba", "cabo": "#40301f", "cinto": "#332619",
               "bota": "#2a2118", "pe": "#2a2118"}),

    # --- Trapaceiros das Sombras: dourado sobre marrom.
    #     `bicho_trapaceiro` é a SEGUNDA espécie que serve dois inimigos.
    "bicho_trapaceiro": _e(
        "bipede", 0.96, semente=231, material="pele", roupa=True, capuz=True,
        bota=True, arma="adaga", largura=0.98, grossura=0.96,
        cores={"corpo": "#8e6a3e", "cabeca": "#9a7546", "braco": "#8e6a3e",
               "perna": "#3c3228", "roupa": "#5c4526", "capuz": "#4e3a20",
               "vao": "#140e05", "olho": "#fdc247", "arma": "#c3cbd0",
               "cabo": "#3a2b1f", "cinto": "#332619", "bota": "#2c231a",
               "pe": "#2c231a"}),
    "bicho_trapaceiro_dourado": _e(
        "bipede", 1.00, semente=232, material="pele", roupa=True, capuz=True,
        bota=True, ombreira=True, mat_ombreira="metal", arma="adaga",
        largura=1.00, grossura=0.98,
        cores={"corpo": "#96713f", "cabeca": "#a37c48", "braco": "#96713f",
               "perna": "#403425", "roupa": "#6d5120", "capuz": "#5a4318",
               "vao": "#150f04", "ombreira": "#c79a34", "olho": "#ffe08a",
               "arma": "#d9c479", "cabo": "#3a2b1f", "cinto": "#4a3a16",
               "bota": "#2e2416", "pe": "#2e2416"}),
    "bicho_trapaceiro_ancestral": _e(
        "bipede", 1.10, semente=233, material="pele", roupa=True, capuz=True,
        bota=True, ombreira=True, arma="espada", largura=1.06, grossura=1.02,
        cores={"corpo": "#7d5c34", "cabeca": "#8a663b", "braco": "#7d5c34",
               "perna": "#332a20", "roupa": "#46331b", "capuz": "#3a2a15",
               "vao": "#0f0a03", "ombreira": "#8a6a2c", "olho": "#ffb020",
               "arma": "#c9b063", "cabo": "#332619", "cinto": "#2a2013",
               "bota": "#251d12", "pe": "#251d12"}),

    # --- Vespário.
    "bicho_larva_de_casca": _e(
        "larva", 0.98, semente=241, material="carne", aneis=6, largura=1.00,
        cores={"corpo": "#d8c08a", "anel": "#c2a771", "cabeca": "#b89a63",
               "olho": "#1d1a12", "presa": "#f4ecd8", "goela": "#5b2a20"}),
    "bicho_vespa_batedora": _e(
        "alado", 1.08, semente=242, material="quitina", asa="inseto",
        segmentos=True, ferrao=True, antena=True, voo=0.34, cranio=0.074, orelha=False,
        envergadura=0.42, focinho=0.30,
        cores={"corpo": "#d6a12c", "abdomen": "#e0b23c", "cintura": "#3a2c18",
               "cabeca": "#4a3a1c", "focinho": "#3a2c18", "olho": "#2a1f10",
               "asa": "#dbeef7", "ferrao": "#2b2118", "perna": "#3a2c18",
               "garra": "#c9b06a", "presa": "#f2e6c8"}),
    "bicho_vespa_rainha": _e(
        "alado", 1.63, semente=243, material="quitina", asa="inseto",
        segmentos=True, ferrao=True, antena=True, voo=0.30, cranio=0.086, orelha=False,
        envergadura=0.46, largura=1.16, chifre_bicho=True, focinho=0.30,
        cores={"corpo": "#c88c1e", "abdomen": "#e2b02c", "cintura": "#2f2412",
               "cabeca": "#40301a", "focinho": "#2f2412", "olho": "#ff6a3c",
               "asa": "#e2f3fa", "ferrao": "#241c12", "perna": "#2f2412",
               "chifre": "#e8d39a", "garra": "#c9b06a", "presa": "#f6eccf"}),

    # --- Wyrms: o vermelho escuro do fundo das grutas.
    "bicho_wyrm": _e(
        "serpente", 1.08, semente=251, material="escama", ergue=0.62,
        cranio=0.098, orelha=False, barbatana=True, focinho=0.8,
        cores={"corpo": "#8a4038", "cabeca": "#94473c", "focinho": "#7a362f",
               "olho": "#ffd166", "pupila": "#1a0a08", "barbatana": "#d98b5a",
               "presa": "#f6ece0", "goela": "#4a1218"}),
    "bicho_wyrm_elite": _e(
        "serpente", 1.20, semente=252, material="escama", ergue=0.68,
        cranio=0.104, orelha=False, barbatana=True, asa_wyrm=True,
        envergadura=0.42, grossura=1.08, focinho=0.8,
        cores={"corpo": "#7c3730", "cabeca": "#883e34", "focinho": "#6d2f28",
               "olho": "#ffb020", "pupila": "#170807", "barbatana": "#cf7c4a",
               "asa": "#5e2a24", "osso_asa": "#8f5346", "presa": "#f8efe4",
               "goela": "#450f16"}),
    "bicho_wyrm_ancestral": _e(
        "serpente", 1.25, semente=253, material="escama", ergue=0.74,
        cranio=0.112, orelha=False, barbatana=True, asa_wyrm=True,
        envergadura=0.50, grossura=1.16, chifre_bicho=True, focinho=0.8,
        cores={"corpo": "#6e2f2a", "cabeca": "#7a362e", "focinho": "#5f2823",
               "olho": "#ff8a2b", "pupila": "#130605", "barbatana": "#c46b3c",
               "asa": "#52231e", "osso_asa": "#834840", "chifre": "#e0cfae",
               "presa": "#faf2e8", "goela": "#3d0d13"}),

    ## --- LOTE A (06/10/2026): trechos IV e V -----------------------------
    ## Dez espécies especificadas pelo BALANCEAMENTO em `ESPECIES_LOTE_A.md`,
    ## aplicadas como vieram. Sementes 254 a 263. Sete declaram `passada`;
    ## serpente e amorfo não declaram porque não têm perna na montagem.
    "bicho_manto_areia": _e(
    "amorfo", 0.95, semente=254, material="pedra", manto=True, maos=True,
    largura=1.08,
    cores={"corpo": "#ccb885", "manto": "#ccb885", "capuz": "#ad9a68",
           "vao": "#3b3122", "olho": "#f5ebbd", "mao": "#e0d2a4"}),
    "bicho_garganta_duna": _e(
    "colosso", 1.05, semente=255, material="pedra", largura=1.18, passada=0.34,
    cranio=0.145,
    cores={"corpo": "#d4a858", "perna": "#bca975", "braco": "#d3c08d",
           "cabeca": "#b8a469", "mao": "#d3c08d", "ombreira": "#e0cf9c",
           "pe": "#a89155", "olho": "#ffd98a", "entulho": "#8e7a4a"}),
    "bicho_serpe_areia": _e(
    "serpente", 0.70, semente=256, material="escama", ergue=0.42,
    cranio=0.082, orelha=False, barbatana=False, focinho=0.90,
    cores={"corpo": "#c9b47e", "cabeca": "#d3c08d", "focinho": "#b49f66",
           "olho": "#756138", "pupila": "#1e1810", "presa": "#f6f0dc",
           "goela": "#5a3f28"}),
    "bicho_dorso_gesso": _e(
    "colosso", 1.15, semente=257, material="pedra", largura=1.55, passada=0.30,
    cranio=0.062,
    cores={"corpo": "#e6e3d6", "perna": "#c4b791", "braco": "#e2d8b6",
           "cabeca": "#bfb188", "mao": "#e2d8b6", "ombreira": "#f0e8cc",
           "pe": "#b0a176", "olho": "#8a7340", "entulho": "#9c8d64"}),
    "bicho_ossada_lacrada": _e(
    "bipede", 1.0, semente=258, material="osso", largura=0.84, passada=0.58,
    grossura=0.74, rosto="dentes", arma="adaga", ombreira=True,
    mat_ombreira="metal", roupa=True, mat_roupa="pano",
    cores={"corpo": "#b8b29e", "cabeca": "#c2bca8", "braco": "#b8b29e",
           "perna": "#aba590", "roupa": "#8a7c62", "ombreira": "#7d8189",
           "olho": "#66e5b8", "pupila": "#0d2a22", "boca": "#2a2620",
           "arma": "#b4bcc2", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#9d9788"}),
    "bicho_lanceiro_bronze": _e(
    "bipede", 1.18, semente=259, material="metal", largura=0.98, passada=0.68,
    grossura=1.02, arma="lanca", ombreira=True, mat_ombreira="metal",
    ## QUEBRA DE VALOR CLARA (06/10/2026). O Lanceiro e o Fundidor sairam
    ## quase gemeos na tela: mesma paleta, mesma silhueta, e so a arma os
    ## separava. Cada um foi para um lado do eixo de valor — este ganha
    ## peitoral de placa CLARA, o Fundidor ganha avental ESCURO —, e o que
    ## separa os dois passa a ler em miniatura, sem depender da arma.
    roupa=True, mat_roupa="metal",
    cores={"corpo": "#85703d", "cabeca": "#8f7a45", "braco": "#85703d",
           "perna": "#78642f", "roupa": "#e8dcb4", "ombreira": "#dbbd5c",
           "olho": "#faf5c7", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#c9ab54", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#6c5a2a"}),
    "bicho_fundidor_cego": _e(
    "bipede", 1.00, semente=260, material="metal", largura=1.06, passada=0.50,
    grossura=1.04, arma="machado", ombreira=True, mat_ombreira="metal",
    roupa=True, mat_roupa="couro",
    ## O lado ESCURO do eixo: avental de fundicao contra o peitoral claro do
    ## Lanceiro. E a cabeca escurece por outro motivo — o olho cego deles era
    ## olho e pupila da mesma cor, e nesse tamanho isso da dois pixels de
    ## diferenca: palido sobre bronze nao le, palido sobre escuro le.
    cores={"corpo": "#7d6a3a", "cabeca": "#3a2c1e", "braco": "#7d6a3a",
           "perna": "#6e5c2c", "roupa": "#2a2018", "ombreira": "#c4a74e",
           "olho": "#cfc49a", "pupila": "#cfc49a", "boca": "#1e1a0c",
           "arma": "#b9a56a", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#625226"}),
    "bicho_arauto_enxofre": _e(
    "bipede", 1.24, semente=261, material="metal", largura=0.86, passada=0.62,
    grossura=0.78, arma="cajado", ombreira=False, roupa=True, mat_roupa="pano",
    cores={"corpo": "#7d7a38", "cabeca": "#8f7a45", "braco": "#85703d",
           "perna": "#78642f", "roupa": "#9c9a3e", "ombreira": "#dbbd5c",
           "olho": "#e8f08a", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#c9ab54", "cabo": "#5a4a2a", "cinto": "#3a2f24",
           "pe": "#6c5a2a"}),
    "bicho_boticario_enxofre": _e(
    "bipede", 0.86, semente=262, material="metal", largura=1.02, passada=0.54,
    grossura=0.94, arma="adaga", ombreira=False, roupa=True, mat_roupa="pano",
    cores={"corpo": "#c8cc90", "cabeca": "#94804c", "braco": "#8a7544",
           "perna": "#7d6936", "roupa": "#b8b86a", "ombreira": "#dbbd5c",
           "olho": "#f2f6c0", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#a89a74", "cabo": "#4a3426", "cinto": "#5a5230",
           "pe": "#705e2c"}),
    "bicho_wyrm_enxofre": _e(
    "serpente", 0.86, semente=263, material="escama", ergue=0.58,
    cranio=0.094, orelha=False, barbatana=True, focinho=0.85,
    cores={"corpo": "#9a9430", "cabeca": "#94763a", "focinho": "#7a5e28",
           "olho": "#ffdb5c", "pupila": "#1a1408", "barbatana": "#e68047",
           "presa": "#f6ece0", "goela": "#4a2e10"}),


    ## --- LOTE B (06/10/2026): trechos VI e VII ---------------------------
    ## Dez especies de `ESPECIES_LOTE_B.md`, aplicadas como vieram. Cinco
    ## declaram `passada`, e uma delas e a Pustula de Oxido, do plano
    ## `fungo` — que so passou a ler a chave hoje. Com o Lote A, as 23
    ## especies novas estao no gerador.
    "bicho_nodulo_ferrugem": _e(
    "amorfo", 0.80, semente=264, material="gosma", largura=1.12,
    bolhas=[(-0.20, 0.52, 0.09), (0.18, 0.60, 0.07), (0.02, 0.32, 0.06)],
    cores={"corpo": "#754d38", "miolo": "#a9663f", "bolha": "#d18552",
           "olho": "#b8f0db", "pupila": "#1e2a24", "pseudopode": "#63412f"}),
    "bicho_agulha_mina": _e(
    "alado", 0.62, semente=265, material="quitina", asa="membrana", voo=0.44,
    cranio=0.064, envergadura=0.52, orelha=False, largura=0.82,
    cores={"corpo": "#6b4530", "ventre": "#8a5739", "cabeca": "#754d38",
           "focinho": "#5a3927", "asa": "#43291d", "osso_asa": "#d18552",
           "olho": "#b8f0db", "pupila": "#14201a", "presa": "#e8d8c4",
           "orelha": "#5a3927", "perna": "#5a3927"}),
    "bicho_guardiao_veio": _e(
    "colosso", 1.45, semente=266, material="pedra", largura=0.95, passada=0.36,
    cranio=0.078,
    cores={"corpo": "#6a7066", "perna": "#73706a", "braco": "#8c8980",
           "cabeca": "#6e6b64", "mao": "#8c8980", "ombreira": "#b8b3a1",
           "pe": "#63605a", "olho": "#b3f2d9", "entulho": "#d18552"}),
    "bicho_pustula_oxido": _e(
    "fungo", 0.7, semente=267, material="fungo", passada=0.46, chapeu=0.58,
    chapeu_alto=1.05, lamela=False, largura=1.12,
    pintas=[(-0.26, 0.30, 0.16), (0.28, 0.24, 0.13), (0.00, 0.46, 0.11)],
    cores={"corpo": "#8a5739", "talo": "#99643f", "chapeu": "#a9663f",
           "pinta": "#d18552", "olho": "#b8f0db", "lamela": "#7a4e33",
           "braco": "#8a5739", "pe": "#6b4530"}),
    "bicho_bigorna_cega": _e(
    "colosso", 1.35, semente=268, material="pedra", largura=1.38, passada=0.28,
    cranio=0.072,
    cores={"corpo": "#5e4436", "perna": "#523a2d", "braco": "#6b4d3c",
           "cabeca": "#4a3429", "mao": "#6b4d3c", "ombreira": "#d18552",
           "pe": "#423026", "olho": "#8a7a70", "entulho": "#a9663f"}),
    "bicho_borralho_andante": _e(
    "quadrupede", 0.80, semente=269, material="pedra", cranio=0.096,
    lombo=0.58, comprimento=0.56, largura=1.06, orelha=False, passada=0.72,
    cores={"corpo": "#585450", "ventre": "#6b4a3a", "cabeca": "#56403e",
           "focinho": "#3e2e2e", "olho": "#ffdb6b", "pupila": "#1a0f08",
           "cauda": "#ff8f3d", "pata": "#ff8f3d", "presa": "#f0ddc4",
           "orelha": "#3e2e2e"}),
    "bicho_fagulha_tecida": _e(
    "quadrupede", 0.58, semente=270, material="pelo", cranio=0.082,
    lombo=0.48, comprimento=0.62, largura=0.84, orelha=True, passada=0.86,
    cores={"corpo": "#8a3a18", "ventre": "#ff8f3d", "cabeca": "#9c4420",
           "focinho": "#6b2c12", "olho": "#ffdb6b", "pupila": "#1a0f08",
           "cauda": "#ffb45c", "pata": "#ffc878", "presa": "#fff0d4",
           "orelha": "#6b2c12"}),
    "bicho_boca_fornalha": _e(
    "quadrupede", 1.10, semente=271, material="pedra", cranio=0.124,
    lombo=0.66, comprimento=0.50, largura=1.18, orelha=False, passada=0.56,
    cores={"corpo": "#33241e", "ventre": "#ff6b1f", "cabeca": "#3e2e2e",
           "focinho": "#ff8f3d", "olho": "#ffdb6b", "pupila": "#2a1206",
           "cauda": "#5e4442", "pata": "#56403e", "presa": "#ffe8b4",
           "orelha": "#3e2e2e"}),
    "bicho_vidro_chorado": _e(
    "amorfo", 0.52, semente=272, material="gosma", largura=0.78,
    bolhas=[(-0.14, 0.44, 0.07), (0.12, 0.54, 0.06)],
    cores={"corpo": "#b8d4d8", "miolo": "#ff8f3d", "bolha": "#e8f4f6",
           "olho": "#ffdb6b", "pupila": "#2a1206", "pseudopode": "#9cc0c6"}),
    "bicho_geleiforme_nutriz": _e(
    "amorfo", 1.05, semente=273, material="gosma", largura=1.22,
    bolhas=[(-0.22, 0.58, 0.11), (0.20, 0.48, 0.09), (0.00, 0.34, 0.08)],
    cores={"corpo": "#70adc7", "miolo": "#d1f5ff", "bolha": "#a8dcea",
           "olho": "#ffffff", "pupila": "#2a4450", "pseudopode": "#5e94ac"}),


    ## --- FUNGICAS (especificadas antes dos lotes, aplicadas em 06/10/2026) --
    ## Tres do `ESPECIES_FUNGICAS_12_A_15.md`. Ficaram de fora dos Lotes A e
    ## B porque cada lote fechou certo por si — tinham ficha em
    ## `data/enemies/` e zero entrada aqui. Plano `fungo`, que so passou a
    ## ler `passada` hoje. O `corpo` da Trombeta e o da Orelha vieram
    ## corrigidos contra a paleta NOVA, nao contra a do documento.
    "bicho_coifa_parda": _e(
    "fungo", 0.88, largura=0.92, semente=184, passada=0.42, chapeu=0.38, chapeu_alto=0.72,
    lamela=True,
    pintas=[(-0.28, 0.22, 0.12), (0.26, 0.32, 0.10), (0.00, 0.44, 0.08)],
    cores={"corpo": "#a89177", "talo": "#bda78a", "chapeu": "#6e5a44",
           "pinta": "#d8c6ab", "olho": "#3a2c1e", "lamela": "#9c8669",
           "braco": "#b09977", "pe": "#93806a"}),
    "bicho_trombeta_surda": _e(
    "fungo", 1.15, semente=185, passada=0.38, chapeu=0.30, chapeu_alto=0.95,
    lamela=False, largura=0.86,
    pintas=[(-0.16, 0.58, 0.07), (0.14, 0.66, 0.06)],
    cores={"corpo": "#3e3a42", "talo": "#6b6058", "chapeu": "#2e2a28",
           "pinta": "#8a8076", "olho": "#cfe0b8", "lamela": "#4a423c",
           "braco": "#625850", "pe": "#4e4640"}),
    "bicho_orelha_de_pau": _e(
    "fungo", 0.95, semente=186, passada=0.30, chapeu=0.52, chapeu_alto=0.18,
    lamela=True, largura=1.30,
    pintas=[(-0.36, 0.26, 0.14), (0.34, 0.30, 0.12), (0.02, 0.38, 0.10)],
    cores={"corpo": "#6b6154", "talo": "#6a5339", "chapeu": "#4a3a28",
           "pinta": "#c6b094", "olho": "#f0c060", "lamela": "#d9c7a8",
           "braco": "#846a4c", "pe": "#5e4a34"}),

}


## Qual folha cada inimigo COMUM usa. As oito fichas nomeadas não entram: elas
## são chefe e continuam nas folhas desenhadas por família.
INIMIGOS = {
    "Afogado Raso": "bicho_afogado_raso",
    "Afogado de Coral": "bicho_afogado_coral",
    "Timoneiro Afogado": "bicho_timoneiro_afogado",

    "Filhote Faminto": "bicho_filhote_faminto",
    "Lobo da Nevoa": "bicho_lobo_nevoa",
    "Alfa de Nevoa": "bicho_alfa_nevoa",

    "Morcego Sanguineo": "bicho_morcego_sanguineo",
    "Estrige da Falesia": "bicho_estrige_falesia",
    "Grito de Asa": "bicho_grito_de_asa",

    "Lambedor de Casco": "bicho_lambedor_casco",
    "Bote Prateado": "bicho_bote_prateado",
    "Peixe-Lanterna": "bicho_peixe_lanterna",

    "Colosso Comum": "bicho_colosso",
    "Colosso Elite": "bicho_colosso_elite",
    "Colosso Ancestral": "bicho_colosso_ancestral",

    ## O par repetido nº 1: Comum e Elite saem da mesma folha, e o que os separa
    ## em campo é o nível, que o jogo pinta por cima.
    "Eco Comum": "bicho_eco",
    "Eco Elite": "bicho_eco",
    "Eco Coral": "bicho_eco_coral",
    "Eco Ancestral": "bicho_eco_ancestral",

    "Espirito Igneo": "bicho_espirito_igneo",
    "Espirito Glacial": "bicho_espirito_glacial",
    "Espirito Eolico": "bicho_espirito_eolico",
    "Espirito Telurico": "bicho_espirito_telurico",

    "Fera da Mare Comum": "bicho_fera_mare",
    "Fera da Mare Elite": "bicho_fera_mare_elite",
    "Fera da Mare Ancestral": "bicho_fera_mare_ancestral",

    "Chapeu Cinzento": "bicho_chapeu_cinzento",
    "Mae-Esporo": "bicho_mae_esporo",
    "Sopro de Mofo": "bicho_sopro_de_mofo",

    "Geleiforme Comum": "bicho_geleiforme",
    "Geleiforme Elite": "bicho_geleiforme_elite",
    "Geleiforme Ancestral": "bicho_geleiforme_ancestral",

    "Guardiao de Pedra Comum": "bicho_guardiao_pedra",
    "Guardiao de Pedra Elite": "bicho_guardiao_elite",
    "Guardiao de Pedra Ancestral": "bicho_guardiao_ancestral",

    "Ossada Rasa": "bicho_ossada_rasa",
    "Ossada Armada": "bicho_ossada_armada",
    "Ossada Coroada": "bicho_ossada_coroada",

    "Rapina": "bicho_rapina",
    "Besteiro de Enseada": "bicho_besteiro_enseada",
    "Capanga de Porao": "bicho_capanga_porao",
    "Rompe-Cais": "bicho_rompe_cais",

    ## O par repetido nº 2.
    "Trapaceiro Comum": "bicho_trapaceiro",
    "Trapaceiro Elite": "bicho_trapaceiro",
    "Trapaceiro Dourado": "bicho_trapaceiro_dourado",
    "Trapaceiro Ancestral": "bicho_trapaceiro_ancestral",

    "Larva de Casca": "bicho_larva_de_casca",
    "Vespa Batedora": "bicho_vespa_batedora",
    "Vespa Rainha": "bicho_vespa_rainha",

    "Wyrm Comum": "bicho_wyrm",
    "Wyrm Elite": "bicho_wyrm_elite",
    "Wyrm Ancestral": "bicho_wyrm_ancestral",

    ## Lote A, trechos IV e V (06/10/2026).
    ##
    ## As chaves espelham o `enemy_name` da ficha, INCLUSIVE ONDE FALTA ACENTO.
    ## Corrigir o portugues aqui quebra a busca: "Boticario", "Nodulo",
    ## "Pustula" e "Guardiao" foram gravados sem acento nos `.tres`, e a chave
    ## tem de bater com a ficha, nao com o portugues certo. E o tipo de conserto
    ## que parece zelo e quebra calado — o bicho simplesmente deixa de ser
    ## encontrado, sem erro nenhum.
    ##
    ## Os dez pares foram LIDOS dos `.tres` em tempo de execucao, nao digitados,
    ## e conferidos contra a lista que o BALANCEAMENTO montou pelo mesmo
    ## caminho: dez de dez, zero divergencias.
    "Manto de Areia": "bicho_manto_areia",
    "Garganta de Duna": "bicho_garganta_duna",
    "Serpe de Areia": "bicho_serpe_areia",
    "Dorso de Gesso": "bicho_dorso_gesso",
    "Ossada Lacrada": "bicho_ossada_lacrada",
    "Lanceiro de Bronze": "bicho_lanceiro_bronze",
    "Fundidor Cego": "bicho_fundidor_cego",
    "Arauto do Enxofre": "bicho_arauto_enxofre",
    "Boticario de Enxofre": "bicho_boticario_enxofre",
    "Wyrm de Enxofre": "bicho_wyrm_enxofre",

    ## Lote B, trechos VI e VII. Nomes lidos do `enemy_name` do .tres —
    ## "Nodulo", "Pustula" e "Guardiao" vao sem acento porque a ficha e assim.
    "Nodulo de Ferrugem": "bicho_nodulo_ferrugem",
    "Agulha de Mina": "bicho_agulha_mina",
    "Guardiao de Veio": "bicho_guardiao_veio",
    "Pustula de Oxido": "bicho_pustula_oxido",
    "Bigorna Cega": "bicho_bigorna_cega",
    "Borralho Andante": "bicho_borralho_andante",
    "Fagulha Tecida": "bicho_fagulha_tecida",
    "Boca de Fornalha": "bicho_boca_fornalha",
    "Vidro Chorado": "bicho_vidro_chorado",
    "Geleiforme Nutriz": "bicho_geleiforme_nutriz",

    ## As tres fungicas.
    "Coifa Parda": "bicho_coifa_parda",
    "Trombeta Surda": "bicho_trombeta_surda",
    "Orelha de Pau": "bicho_orelha_de_pau",
}
