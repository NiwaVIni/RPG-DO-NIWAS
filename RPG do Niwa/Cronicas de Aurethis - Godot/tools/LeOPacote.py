"""O QUE O PACOTE EXPORTADO LEVA DE VERDADE — lendo o `.pck` direto.

    python tools/LeOPacote.py <caminho.pck> [trecho ...]

    python tools/LeOPacote.py "../Builds/beta-verificacao/Cronicas de Aurethis.pck" \
        addons/psx_style LICENSE

Existe porque **lista de arquivo em disco nao e lista de pacote**. O `.pck` nao
leva o `.png`, leva a textura importada; nao leva o `.gd`, leva o `.gdc`; e o
`exclude_filter` decide o resto. Perguntar ao disco responde outra pergunta.

A alternativa seria montar o pacote dentro de um Godot rodando
(`ProjectSettings.load_resource_pack`) e varrer com `DirAccess`. Funciona e
exige o motor. Isto nao exige nada.

================================================================================
AVISO A QUEM USAR ESTE INSTRUMENTO — LEIA ANTES DE ACREDITAR NO NUMERO
================================================================================

**A GUARDA DE ANCORA E A UNICA COISA ENTRE ESTE LEITOR E UM ZERO FALSO.**

Se o Godot mudar o layout do `.pck`, este script quebra CALADO: ele devolve zero
arquivos. E zero e a resposta que mais parece SUCESSO quando a pergunta e "o
addon saiu do pacote?". Instrumento quebrado e instrumento correto dao a MESMA
resposta quando o resultado esperado e uma ausencia, e nao ha como distinguir
pelo numero.

Por isso o leitor EXIGE encontrar as `ANCORAS` abaixo — caminhos que todo pacote
deste projeto tem — e ABORTA se nao as achar. Nao remova essa guarda por
parecer paranoia: ela existe porque o caso ja aconteceu, logo abaixo.

**NAO APAGUE AS ANCORAS. NAO IGNORE O ERRO DELAS.** Um `ERRO` daqui quer dizer
"a lista nao vale", e nao "o pacote esta vazio".

--------------------------------------------------------------------------------
O QUE A PRIMEIRA VERSAO DESTE SCRIPT FEZ, 31/10/2026
--------------------------------------------------------------------------------

Ela supos o layout documentado da versao 2 do formato e rodou contra um pacote
versao 4. Devolveu **ZERO ARQUIVOS DE TUDO**.

A pergunta daquele dia era se o addon `ps1_shader_mixer` havia saido do pacote,
e o resultado esperado era zero arquivos dele. Filtrando so por aquele nome, a
saida teria sido "0 arquivos de ps1_shader_mixer no pacote" — e isso teria sido
publicado como PROVA DA REMOCAO. Era o leitor nao achando nada de nada.

O que impediu foi a guarda de ancora, escrita antes de a leitura rodar: ela
gritou "leitura errada" em vez de imprimir uma lista vazia e convincente.

--------------------------------------------------------------------------------
PROCEDIMENTO OBRIGATORIO: VALIDE O LEITOR ANTES DE USAR
--------------------------------------------------------------------------------

Instrumento novo se confere contra artefato cuja resposta SE CONHECE, nunca
contra o caso em estudo. Antes de tirar conclusao de um pacote novo, rode:

    python tools/LeOPacote.py \
        "../Builds/alpha-0.1/Cronicas de Aurethis/Cronicas de Aurethis.pck" \
        addons/ps1_shader_mixer addons/psx_style

Aquele pacote e de 18/09/2026, PRECEDE qualquer exclusao, e a resposta conhecida
e: 4.985 arquivos, 10 de `ps1_shader_mixer` (inclusive `plugin.gdc`) e 14 de
`psx_style`. Se nao der isso, o leitor esta errado e nenhuma leitura dele vale.

================================================================================
O LAYOUT, MEDIDO E NAO SUPOSTO — pacote versao 4 (Godot 4.7.2)
================================================================================

Nao achei este layout em documentacao. Ele saiu de um despejo do cabecalho
DEPOIS de a suposicao falhar. Em little-endian:

    byte  0   "GDPC"
    byte  4   versao do formato do pacote .............. 4 aqui
    byte  8   major, minor, patch do Godot (3x u32)
    byte 20   flags do pacote (u32) .................... 2 = base relativa
    byte 24   base dos dados (u64) ..................... 112
    byte 32   DESLOCAMENTO DO INDICE (u64) ............. o indice fica no FIM
    byte 40   zeros ate o byte 112

E no indice, naquele deslocamento:

    u32       quantidade de arquivos
    por arquivo:
        u32   tamanho do caminho
        bytes o caminho CRU
        u64   offset dos dados
        u64   tamanho
        16    md5
        u32   flags do arquivo

**OS CAMINHOS NAO LEVAM O PREFIXO `res://`.** O primeiro do pacote da alpha e
`.godot/global_script_class_cache.cfg`. Foi por isso que a ancora `res://...` da
primeira versao nao casou nada — e e por isso que as ancoras aqui sao escritas
sem prefixo.

**SO A VERSAO 4 E LIDA.** Qualquer outra faz o script RECUSAR, nunca adivinhar:
supor um layout e exatamente o erro que produziu o zero falso. Se um pacote de
outra versao aparecer, o layout dele se MEDE do mesmo jeito (despejo de
cabecalho) e se escreve aqui com a versao ao lado.
"""

import os
import struct
import sys

VERSAO_LIDA = 4

## Caminhos que todo pacote deste projeto tem. Sao a guarda contra o zero falso.
ANCORAS = [".godot/global_script_class_cache.cfg", "project.binary"]


def ler(caminho):
    ## CAMINHO ERRADO DIZ O QUE ESTA ERRADO, e nao devolve pilha de chamadas.
    ## Sem esta linha, `os.path.getsize` levanta `FileNotFoundError` com
    ## traceback, e quem digitou o caminho errado tem de ler Python para
    ## descobrir que digitou o caminho errado. Mesma regra do travessao em
    ## cp1252: mensagem de instrumento tem de ser legivel ONDE ela aparece.
    if not os.path.isfile(caminho):
        raise SystemExit(
            "ERRO: arquivo nao existe: %s\n"
            "Confira o caminho. O `.pck` solto fica ao lado do `.exe`, na pasta\n"
            "exportada, e um caminho com espacos precisa de aspas." % caminho)
    tam_arquivo = os.path.getsize(caminho)
    with open(caminho, "rb") as f:
        cabeca = f.read(112)
        if cabeca[:4] != b"GDPC":
            raise SystemExit(
                "ERRO: %s nao comeca com GDPC. Um `.exe` com o pacote embutido nao\n"
                "serve aqui: aponte para o `.pck` solto." % caminho)
        versao, maj, menor, patch = struct.unpack_from("<IIII", cabeca, 4)
        if versao != VERSAO_LIDA:
            raise SystemExit(
                ## Mensagem de erro em ASCII puro de proposito: o console do
                ## Windows e cp1252 e o travessao que estava aqui saia como `?`.
                ## Mensagem de instrumento tem de ser legivel onde ela aparece.
                "ERRO: pacote versao %d e este leitor so sabe a versao %d.\n"
                "RECUSANDO em vez de adivinhar: supor layout foi o que produziu o\n"
                "zero falso de 31/10/2026 (ver o cabecalho). Meca o layout novo por\n"
                "despejo do cabecalho e escreva-o aqui." % (versao, VERSAO_LIDA))
        (indice,) = struct.unpack_from("<Q", cabeca, 32)
        if not (0 < indice < tam_arquivo):
            raise SystemExit(
                "ERRO: deslocamento do indice fora do arquivo (%d de %d bytes)."
                % (indice, tam_arquivo))
        f.seek(indice)
        bruto = f.read(tam_arquivo - indice)

    (quantos,) = struct.unpack_from("<I", bruto, 0)
    print("  pacote versao %d, Godot %d.%d.%d | indice no byte %d | %d arquivos"
          % (versao, maj, menor, patch, indice, quantos))
    if not (0 < quantos <= 5_000_000):
        raise SystemExit("ERRO: quantidade implausivel (%d). A lista NAO vale." % quantos)

    p = 4
    caminhos = []
    for i in range(quantos):
        (n,) = struct.unpack_from("<I", bruto, p)
        p += 4
        if not (0 < n <= 4096):
            raise SystemExit(
                "ERRO: tamanho de caminho implausivel (%d) no item %d. A leitura\n"
                "saiu de sincronia; a lista NAO vale." % (n, i))
        caminhos.append(bruto[p:p + n].rstrip(b"\x00").decode("utf-8", "replace"))
        p += n + 8 + 8 + 16 + 4
    return caminhos


def main():
    if len(sys.argv) < 2:
        raise SystemExit(__doc__.strip().splitlines()[2].strip())

    caminhos = ler(sys.argv[1])

    ## A GUARDA. Ver o aviso no cabecalho antes de mexer nesta parte.
    faltam = [a for a in ANCORAS if a not in caminhos]
    if faltam:
        raise SystemExit(
            "ERRO: a leitura NAO achou as ancoras %s.\n"
            "Isto quer dizer QUE A LEITURA ESTA ERRADA, e nao que o pacote esta\n"
            "vazio. NAO use nenhum numero desta corrida, e sobretudo nao use um\n"
            "zero como prova de que algo saiu do pacote." % faltam)
    print("  ancoras conferidas (%s): o indice foi alcancado de verdade"
          % ", ".join(ANCORAS))

    if len(sys.argv) == 2:
        print("  nenhum trecho pedido; passe trechos de caminho para filtrar")
        return
    for trecho in sys.argv[2:]:
        casam = sorted(c for c in caminhos if trecho in c)
        print("\n  == %-34s %d arquivo(s) NO PACOTE" % (trecho, len(casam)))
        for c in casam[:30]:
            print("       %s" % c)
        if len(casam) > 30:
            print("       ... e mais %d" % (len(casam) - 30))


if __name__ == "__main__":
    main()
