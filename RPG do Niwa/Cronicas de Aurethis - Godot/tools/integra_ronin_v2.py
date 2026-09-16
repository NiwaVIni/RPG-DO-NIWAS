"""Põe no jogo o Ronin novo do Codex (`art/importado/ronin_hd_v2/`, 15/09/2026).

O Codex entregou nove quadros de 512x640 (`CLAUDE_RONIN_HD_TESTE.md`) e pediu
que o importador só aponte para eles depois da conferência. A entrega é uma
ampliação 4x EXATA — cada bloco de 4x4 tem uma cor só —, então voltar para
128x160 com vizinho mais próximo não perde nem inventa pixel.

O que esta ferramenta faz, na ordem:

1. reduz 4x cada quadro para a célula do jogo (128x160) e deixa o ALFA BINÁRIO,
   como o resto do elenco: a folha do Codex traz franja de alfa fraco, e o jogo
   conta qualquer alfa — com ela, o pé do parado lia 154 e o de costas 160,
   mesmo com a bota na linha certa;
2. tira a SOMBRA PINTADA, que esta folha também traz (cliente, 15/09/2026:
   quem desenha a sombra é o jogo) — reaproveita `assenta_pes.sem_sombra`;
3. assenta o pé na linha 152 nas poses de chão e NÃO mexe na altura das que
   estão no ar (dano e magia), como no Ronin anterior;
4. copia a caminhada desenhada (células 200 a 215) do `ronin_lancer_hd`, que já
   é a armadura prateada com echarpe verde desta mesma folha.

Nada é apagado: `ronin_lancer_hd_*` continua onde está, e a entrega do Codex
também.

USO: python tools/integra_ronin_v2.py [--previa DIR]
"""
import os
import shutil
import sys

from PIL import Image

from assenta_pes import CHAO, base, deslocar, sem_sombra

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMPORTADO = os.path.join(RAIZ, "art", "importado")
ENTREGA = os.path.join(IMPORTADO, "ronin_hd_v2")
ARQUETIPO = "ronin_hd_v2"
CAMINHADA_DE = "ronin_lancer_hd"
CELULA = (128, 160)
NO_AR = [6, 8]
CAMINHADA = range(200, 216)


def main():
    previa = None
    if "--previa" in sys.argv:
        previa = sys.argv[sys.argv.index("--previa") + 1]
        os.makedirs(previa, exist_ok=True)
    destino = previa or IMPORTADO
    for c in range(9):
        grande = Image.open(os.path.join(ENTREGA, "%s_%d.png" % (ARQUETIPO, c))).convert("RGBA")
        pequena = grande.resize(CELULA, Image.NEAREST)
        ## Alfa BINÁRIO, como a folha antiga do Ronin (165 pixels parciais contra
        ## 1306 desta). Não é capricho: o `respiro` mistura o tronco um pixel
        ## abaixo pelo alfa, e com borda suave a mistura derruba pixel de borda
        ## abaixo do limiar — o teste do respiro cobra no máximo 3% de perda e a
        ## folha crua perdia 3,6%. O motor desenha com corte por alfa de todo
        ## jeito (`ALPHA_CUT_DISCARD`).
        pequena.putalpha(pequena.getchannel("A").point(lambda v: 255 if v >= 128 else 0))
        img = sem_sombra(pequena)
        dy = 0 if c in NO_AR else CHAO - base(img)
        img = deslocar(img, dy)
        img.save(os.path.join(destino, "%s_%d.png" % (ARQUETIPO, c)))
        print("%s_%d: %dx%d -> célula, pé %d (desloca %+d)" % (
            ARQUETIPO, c, grande.width, grande.height, base(img), dy))
    for n in CAMINHADA:
        origem = os.path.join(IMPORTADO, "%s_%d.png" % (CAMINHADA_DE, n))
        if os.path.exists(origem):
            shutil.copyfile(origem, os.path.join(destino, "%s_%d.png" % (ARQUETIPO, n)))
    print("caminhada %d..%d copiada de %s" % (CAMINHADA[0], CAMINHADA[-1], CAMINHADA_DE))


if __name__ == "__main__":
    main()
