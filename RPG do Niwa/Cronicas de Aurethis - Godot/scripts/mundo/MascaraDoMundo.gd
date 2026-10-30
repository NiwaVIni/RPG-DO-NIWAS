class_name MascaraDoMundo
extends RefCounted

## Onde o grupo pode ANDAR em cada pintura do mapa-mundi, tirado da propria
## pintura.
##
## ## O defeito
##
## O cliente jogou em 30/09/2026 e o boneco atravessava mar, montanha e mata a
## vontade. Houve um conserto naquele dia, e ele foi no lugar errado: a regra de
## caminhavel foi escrita em `scripts/mundo/MapaMundo.gd`, que so a demo
## `--demo-tela ilha` abre. O mapa que o jogador anda e `scripts/ui/MundoScreen.gd`,
## que desenha as quatro PINTURAS do Codex e nao tinha regra de terreno nenhuma.
##
## ## De onde sai a mascara
##
## Pintura nao tem mapa de colisao. O que ela tem e cor, entao a mascara sai da
## cor: a imagem e encolhida para uma grade de 181 por 135 (celulas de 8 pixels) e
## cada celula e lida como AGUA quando o azul domina e o pixel e escuro.
##
## A derivacao e feita NA HORA DE CARREGAR, e nao gravada num arquivo ao lado da
## arte. Mascara gravada nao e redesenhada quando a pintura e: ela fica certa no
## disco e errada na tela, e ninguem percebe porque a tela continua abrindo. Esta
## sai da imagem que o jogo acabou de carregar, entao arte nova da mascara nova.
##
## **Mas ela continua sendo um PALPITE sobre cor, e isto e o que pode mentir
## calado:** se um dia a pintura for refeita com um mar mais claro, ou com o
## cinza do ceu refletido na agua, a derivacao vai abrir o oceano inteiro e o
## jogo vai continuar abrindo igual. Quem pega isso nao e o olho — e a cobranca
## de conectividade em `tests/CenariosTests.gd`, que exige que as regioes da
## pintura caiam em celula aberta e se alcancem entre si. Pintura trocada sem
## rodar essa cobranca e pintura sem regra.
##
## ## Por que SO Valeclaro tem regra
##
## A derivacao foi medida nas quatro pinturas em 09/10/2026 e so uma passou:
##
## - **Valeclaro** (01): mar, rio e lago saem limpos. 15% das celulas fecham,
##   as 7 regioes caem em celula aberta e se alcancam. Conferida por captura.
## - **Fiordes** (03): FALHA. **Nao e a neve** — isso era hipotese, e a captura
##   de 10/10/2026 (`capturas/mascara_do_mundo/fiordes_derivado.png`) mostra a
##   neve limpa. O que fecha e a **conifera escura**: azul dominante E escuro e
##   a definicao de mar, e pinheiro na sombra responde sim as duas. O magenta
##   encosta na estrada do lado direito e cobre chao de vila. Derivado, o bioma
##   fecha 23% — mar de verdade a esquerda, floresta andavel no resto. Nao e
##   questao de afinar o limiar.
## - **Ambar** (02): NAO HA O QUE DERIVAR, e e pior que pouco: na mesma captura
##   o rio turquesa do canyon e o poco do oasis **nao sao marcados de forma
##   nenhuma**, com a agua pintada de azul na cara. O unico amarelo (duvidoso)
##   cai na sombra do paredao. O que barra ali e o paredao, que tem a cor da
##   estrada: estrada rgb(181,129,79), duna rgb(198,149,99), fundo do abismo
##   rgb(119,83,58).
## - **Veu Rubro** (04): zero fechado e zero duvidoso na captura, com um lago
##   turquesa no meio da pintura e rios de lava por toda parte. A lava sai
##   limpa com outra regra, mas lava nao e a barreira principal — os fossos de
##   basalto sao, e sao do mesmo preto do chao que se anda.
##
## Bioma sem derivacao conferida nao ganha mascara MENTIROSA: ganha mascara
## nenhuma, e continua como hoje. Meia regra errada e pior que regra nenhuma,
## porque regra nenhuma todo mundo sabe que falta.
##
## ## ESTA MASCARA FECHA O MAR. SO O MAR.
##
## Mata, encosta, rocha, pasto e **o rio inteiro** continuam andaveis em
## Valeclaro. Nao e lapso: cor acha AGUA, e o pedido do cliente de 30/09 tem
## duas metades — *"nao posso andar no meio do mar"* e *"nao posso atravessar
## os caminhos fora a estrada"*. Esta aqui entrega a primeira. A segunda
## pergunta onde e ESTRADA, e nenhuma cor responde isso em pintura nenhuma,
## inclusive nesta que passou.
##
## O numero diz isso de cara quando se vira a conta: a mascara fecha 13,3%,
## logo deixa **86,7% andavel**. A regra da ilha 3D em
## `scripts/mundo/MapaMundo.gd` — a que foi escrita para atender o mesmo pedido,
## no lugar errado — deixa **12,2%** (105 celulas de trilha em 864). Sao
## respostas opostas a mesma pergunta, e e facil ler 13,3% como se fosse a
## resposta restritiva quando ela e o complemento dela.
##
## O conserto dos quatro mapas e uma CAMADA DE CAMINHADA junto da pintura: um
## segundo arquivo onde o andavel e cor chapada. Com ela, esta derivacao por
## cor some, que e melhor do que ela ficar. Pendente com o cliente.
##
## ## O CONTRATO DA CAMADA, combinado com o Diretor em 10/10/2026
##
## Escrito AQUI, e nao so no recado que o combinou: regra que mora em conversa
## se perde na rodada seguinte. Nada disto esta implementado — espera o
## cliente. Quando entrar, entra assim:
##
## 1. ARQUIVO: um PNG por bioma ao lado da pintura, `<arte>_caminho.png`, um
##    canal lido com corte em 128 — escuro fecha, claro anda. O tamanho certo
##    e `LARGURA x ALTURA`, a propria grade; a arte e 8x isso exatos, entao da
##    para pintar por cima e exportar em 1/8 sem resto. Tamanho diferente NAO
##    e recusado, e sim reduzido com AVISO: o pintor erra o tamanho uma vez, e
##    reducao calada e mudanca de regra que ninguem ve.
## 2. ENTRADA: `mascara()` tenta o arquivo ANTES de `derivar()`; existindo
##    arquivo, a derivacao nao roda. E a faxina (`_apagar_manchas`,
##    `_apagar_pocas_de_dentro`) NAO roda em camada pintada: numa mascara
##    feita a mao a intencao de quem pintou e a verdade, e apagar uma mancha
##    de onze celulas seria consertar o desenho de outro.
## 3. SEM O ARQUIVO: cai no comportamento declarado de hoje, e nao num palpite
##    — bioma em `DERIVADOS` deriva por cor, bioma fora nao tem regra nenhuma
##    e anda livre. Com duas condicoes: um teste cobra essa queda, para a
##    ausencia aparecer em vez de passar calada, e a regua imprime quem esta
##    sem camada.
## 4. O TETO da fracao fechada em `CenariosTests` e guarda da DERIVACAO, e nao
##    da mascara: camada pintada nao se mede por ele. Arquipelago fechado em
##    45% esta certo se foi pintado assim.

## A grade da mascara. 8 pixels de pintura por celula (1448x1086 -> 181x135): a
## passada do boneco e ~0,006 da largura, entao a celula e da ordem do passo.
const LARGURA := 181
const ALTURA := 135

## AGUA e "azul domina E e escuro".
##
## `azul` e `b - max(r, g)`: dominancia, e nao o canal azul cru. O canal cru poe
## a neve e o telhado do castelo dentro da agua.
##
## O brilho entra porque dominancia sozinha nao basta nem em Valeclaro: a
## espuma da arrebentacao e a queda-d'agua sao BRANCAS, e branco nao tem cor
## dominante. Elas ficam de fora da mascara — a beirada da costa e um fio
## andavel, e as corredeiras do rio tambem.
##
## **RESSALVA DECLARADA, e nao esquecimento: o rio de Valeclaro e vadeavel.**
## Tentei puxar o limiar de brilho para pegar a agua clara e desisti com numero
## na mao: "azul domina e e claro" acrescenta de 0,3% a 2,4% das celulas
## conforme o corte, e nao ha como confirmar que elas sao rio e nao rocha pálida
## sem escolher coordenada a dedo na pintura — o que errou duas vezes num dia
## so. Molhar o pe numa corredeira e defeito pequeno e coerente; parede
## invisivel na rocha clara seria o defeito grande, e e o que essa regra
## arriscava. Decidido com o Diretor em 09/10/2026.
##
## COBRADA desde 10/10/2026, e nao mais so escrita: `CenariosTests` exige que a
## terra aberta seja um pedaco so (99,4% hoje). Com o corte puxado para 170,
## 190 ou 210 o rio fecha, o canto sudoeste se solta e a conta cai para ~94,5%
## — ou seja, puxar o limiar nao molha o pe de ninguem: ILHA um pedaco do mapa.
## As 118 celulas que sobram soltas hoje sao a espuma e o raso desta ressalva.
const AZUL_MINIMO := 8
const BRILHO_MAXIMO := 150

## A celula fecha quando a MEDIA dela e agua. Encolher primeiro e classificar
## depois (e nao o contrario) porque o `resize` faz a media no C++ do motor;
## classificar 1,5 milhao de pixels em GDScript levaria segundos a cada
## abertura de mapa.
##
## LANCZOS, e nao BILINEAR: encolhendo oito vezes, bilinear AMOSTRA em vez de
## fazer media — ja devolveu texto serrilhado na arte do titulo (ver
## `tools/ImportaArteDoTitulo.gd`), e aqui devolveria uma costa roida, com
## celulas de mar nascendo dentro da terra. O motor nao tem `INTERPOLATE_AREA`.
const ENCOLHE := Image.INTERPOLATE_LANCZOS

## Mancha de agua menor que isto e SOMBRA, e nao agua.
##
## A primeira captura mostrou o telhado azul do castelo e dezenas de manchinhas
## de sombra no meio da roca pintadas de mar. Em campo isso vira o pior tipo de
## parede: invisivel, no meio do pasto, e o jogador nao tem nem o que culpar.
##
## Contadas as manchas em Valeclaro: 168 no total, e a distribuicao de tamanhos
## nao tem buraco nenhum (...22, 19, 14, 12, 11, 10, 9, 9, 8...). **Nao existe
## limiar natural aqui; este foi ESCOLHIDO.** Cortando abaixo de 12 celulas
## somem 149 das 168 manchas e apenas 1,5% do mapa: o mar, o rio e o lago sao
## corpos de centenas de celulas e nao se mexem.
##
## Uma mancha de 11 celulas equivale a ~700 pixels da pintura. Se um dia uma
## pintura trouxer um poco de verdade desse tamanho, ele vai abrir calado — e
## quem pega isso e a captura de `tools/MedeMascaraDoMundo.gd`, nao a suite.
const MANCHA_MINIMA := 12

## Corpo de agua que NAO encosta na borda da pintura e menor que isto e sombra.
##
## `MANCHA_MINIMA` corta cocegas de poucas celulas. Sobrou o caso do meio: sete
## manchas de 12 a 42 celulas no meio do pasto de Valeclaro — sombra debaixo de
## arvore, sombra na rocha ao lado da cachoeira, e os telhados azuis do castelo.
## Em campo isso e PAREDE INVISIVEL EM CAMPO ABERTO, que e pior que andar na
## agua: andar na agua e funcionalidade faltando, parede do nada e o jogo
## quebrado, e o jogador nao tem nem o que culpar.
##
## Os oito corpos de dentro de Valeclaro, conferidos um a um na captura:
## **490, 42, 31, 28, 22, 14, 12, 12**. O de 490 e o lago do nordeste, agua de
## verdade. Os outros sete sao sombra — vistos, nao deduzidos. O buraco entre 42
## e 490 e de quase doze vezes, e e o unico buraco real desta distribuicao.
##
## 120 fica DENTRO do buraco com folga dos dois lados (tres vezes a maior sombra,
## quatro vezes menos que o lago), para que um tremor na derivacao nao vire a
## decisao. **Nao vale para o mar:** corpo que encosta na borda fica, seja do
## tamanho que for, porque o oceano e justamente o que sai pela beirada.
##
## O preco esta declarado: um lago de verdade com menos de 120 celulas (~0,5% da
## pintura) abriria calado. Quem pega isso e a captura, nao a suite.
const POCA_DE_DENTRO_MINIMA := 120

## Os biomas cuja derivacao foi CONFERIDA — por captura e pela conectividade.
## Os outros tres estao de fora de proposito; o porque esta no cabecalho.
const DERIVADOS := ["valeclaro"]

## Por que `DERIVADOS` esta vazio, quando esta.
##
## Vazio e sem texto significa "alguem esqueceu". Vazio COM texto significa
## "decidido, e por este motivo". A cobranca em `tests/CenariosTests.gd` aceita
## a lista vazia so com este campo preenchido: desligar continua sendo uma
## linha, desligar CALADO nao e.
##
## Esteve preenchido em 09/10/2026, entre Valeclaro passar nas tres reguas e o
## Diretor conferir a captura com os olhos — porque o numero ja tinha aprovado
## os Fiordes com 26% da neve pintada de mar. Para desligar de novo, esvazie a
## lista acima e escreva aqui o motivo.
const DESLIGADA_PORQUE := ""

static var _cache := {}

## Quantos corpos de agua de dentro cada pintura teve APAGADOS por
## `_apagar_pocas_de_dentro`. Ver `sombras_apagadas`.
static var _sombras := {}

## As celulas de estrada de cada bioma, preenchidas ao ler a camada.
static var _estradas := {}
## AS CLASSES CRUAS da camada, por bioma: uma classe por celula. Guardadas
## porque o gravador precisa CONFERIR classe por classe o que o jogo leu do
## disco, e `mascara()` ja perdeu essa informacao — ela so diz anda ou nao.
static var _classes := {}


## O sufixo do arquivo da CAMADA DE CAMINHADA, ao lado da pintura. Ver o
## contrato no cabecalho.
const SUFIXO_DA_CAMADA := "_caminho.png"
## AS SEIS CLASSES DA CAMADA, por TOM DECLARADO (cliente, 26/10/2026).
##
## Historia curta, porque ela e o motivo da forma: em 25/10 a camada tinha tres
## tons lidos por CORTE (`v < 128` fecha, `v >= 192` e estrada). O tom do
## terreno saiu gravado em 127 — um abaixo do corte — e o terreno inteiro dos
## quatro mapas voltou FECHADO, com a suite verde. Corte contra tom tem
## tolerancia de UM BYTE.
##
## Agora o tom nao e comparado com corte nenhum: ele e levado a BANDA MAIS
## PROXIMA desta tabela. A tolerancia passa a ser metade da distancia entre
## centros vizinhos — no pior caso +-22 —, e um byte de erro nao muda de classe.
##
## OS NOMES `mar` E `rio` SAO HERANCA DO PRIMEIRO MAPA, e mentem hoje.
##
##   `mar` quer dizer FECHADO QUE ENCOSTA NA BORDA do mapa;
##   `rio` quer dizer FECHADO QUE NAO ENCOSTA na borda.
##
## A regra que separa os dois e "encosta na borda", e ela foi escrita quando o
## unico mapa era de agua. Hoje ela rotula LAVA no Veu Rubro e CANION DE ROCHA
## no Ambar. O comportamento esta certo — os dois fecham — e a CONTABILIDADE e
## que esta errada.
##
## Os identificadores NAO foram trocados de proposito: isso mexeria em save e
## em camada ja gravada. Esta nota existe porque, sem ela, alguem que pedir
## "atravessar lava de barco" vai ler `mar` e implementar a coisa errada pela
## razao certa.
##
##   tom    classe       anda?   o que e
##   ----   ----------   -----   ------------------------------------------
##     0    MAR          nao     mar, canion, lava — o que sempre fechou
##    50    MONTANHA     nao     serra: pedido do cliente em 26/10
##   100    RIO          nao     rio fora de travessia, idem
##   160    TERRENO      SIM     aberto e fora da estrada
##   210    TRAVESSIA    SIM     ponte e vau: os "caminhos corretos" dele
##   255    ESTRADA      SIM     a rota pintada
##
## E TABELA, NAO RAMPA, e a nao-monotonia e deliberada: 160 esta entre RIO e
## TRAVESSIA na reta dos tons, mas e TERRENO na tabela. O motivo e que 160 e
## exatamente o tom que o gravador de 25/10 escreveu para o terreno — escolhendo
## este centro, todo arquivo de tres tons ja gravado continua significando o
## mesmo ao ser relido, sem repintura e sem migracao.
##
## COMPATIBILIDADE DE DOIS TONS, que vem de antes e continua: arquivo com so
## preto e branco le como MAR e ESTRADA, nao tem TERRENO, e e assim que camada
## velha anda igual ao que andava.
const CLASSE_MAR := 0
const CLASSE_MONTANHA := 1
const CLASSE_RIO := 2
const CLASSE_TERRENO := 3
const CLASSE_TRAVESSIA := 4
const CLASSE_ESTRADA := 5

const TOM_DA_CLASSE: Array[int] = [0, 50, 100, 160, 210, 255]
const NOME_DA_CLASSE: Array[String] = [
	"mar", "montanha", "rio", "terreno", "travessia", "estrada"]
## Quais FECHAM. Mexer aqui muda o mundo; e por isso que esta linha existe em
## vez de a pergunta ser feita por `classe <= 2` em cinco lugares.
const FECHA_A_CLASSE: Array[bool] = [true, true, true, false, false, false]


## O caminho da camada deste bioma, exista ela ou nao.
static func caminho_da_camada(bioma: String) -> String:
	var arte := String(MundoMapa.macrobioma(bioma).get("arte", ""))
	return "" if arte == "" else arte.get_basename() + SUFIXO_DA_CAMADA


## Este bioma tem camada PINTADA ao lado da arte?
static func tem_camada(bioma: String) -> bool:
	var c := caminho_da_camada(bioma)
	return c != "" and ResourceLoader.exists(c)


## A pintura deste bioma tem regra de caminhada?
##
## Duas portas: camada pintada ao lado da arte, ou derivacao conferida. A
## camada manda — ver `mascara`.
static func tem_regra(bioma: String) -> bool:
	return tem_camada(bioma) or DERIVADOS.has(bioma)


## A mascara do bioma: `LARGURA * ALTURA` bytes, 1 anda e 0 barra. Vazia quando
## o bioma nao tem regra conferida.
##
## A CAMADA PINTADA VEM PRIMEIRO, e quando ela existe a derivacao nao roda.
## Tambem nao roda a faxina (`_apagar_manchas`, `_apagar_pocas_de_dentro`):
## numa mascara feita a mao a intencao de quem pintou e a verdade, e apagar uma
## mancha de onze celulas seria consertar o desenho de outro.
static func mascara(bioma: String) -> PackedByteArray:
	if _cache.has(bioma):
		return _cache[bioma]
	var da_camada := _ler_camada(bioma)
	if not da_camada.is_empty():
		_cache[bioma] = da_camada
		return da_camada
	if not DERIVADOS.has(bioma):
		return PackedByteArray()
	var macro := MundoMapa.macrobioma(bioma)
	var tex := load(String(macro.get("arte", ""))) as Texture2D
	if tex == null:
		push_error("MascaraDoMundo: nao carreguei a pintura de " + bioma)
		return PackedByteArray()
	_cache[bioma] = derivar(tex.get_image(), bioma)
	return _cache[bioma]


## Le a camada pintada. Vazia quando nao ha arquivo.
##
## TAMANHO DIFERENTE NAO E RECUSA, e sim reducao COM AVISO: o pintor erra o
## tamanho uma vez, e a mensagem resolve. Recusar calado deixaria o bioma sem
## regra sem ninguem saber, que e o pior dos dois.
static func _ler_camada(bioma: String) -> PackedByteArray:
	if not tem_camada(bioma):
		return PackedByteArray()
	var tex := load(caminho_da_camada(bioma)) as Texture2D
	if tex == null:
		push_error("MascaraDoMundo: a camada de %s nao abriu" % bioma)
		return PackedByteArray()
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	if img.get_width() != LARGURA or img.get_height() != ALTURA:
		push_warning("MascaraDoMundo: a camada de %s veio %dx%d e o certo e %dx%d; reduzindo."
			% [bioma, img.get_width(), img.get_height(), LARGURA, ALTURA])
		img.resize(LARGURA, ALTURA, ENCOLHE)
	var m := PackedByteArray()
	m.resize(LARGURA * ALTURA)
	var trilha := PackedByteArray()
	trilha.resize(LARGURA * ALTURA)
	var classe := PackedByteArray()
	classe.resize(LARGURA * ALTURA)
	for y in ALTURA:
		for x in LARGURA:
			## Um canal so, e BANDA e nao corte: o tom vai para o centro
			## mais proximo da tabela de classes. Ver o cabecalho das classes.
			##
			## `roundi`, e nao `int`: o byte volta do PNG como fracao, e
			## 128/255 x 255 da 127,99999..., que `int` TRUNCA para 127 — um
			## abaixo do corte. Com o cinza gravado em 128 isso fechava o
			## terreno inteiro dos quatro mapas (fechado + estrada = 100,0%),
			## e nenhuma cobranca via: a regra da estrada barra o cinza de
			## qualquer jeito, entao andar nao mudava. Quem pegou foi a
			## captura. Por isso o tom gravado tambem saiu da fronteira.
			var v := roundi(img.get_pixel(x, y).r * 255.0)
			var i := y * LARGURA + x
			var c := classe_do_tom(v)
			classe[i] = c
			m[i] = 0 if FECHA_A_CLASSE[c] else 1
			trilha[i] = 1 if c == CLASSE_ESTRADA else 0
	_estradas[bioma] = trilha
	_classes[bioma] = classe
	return m


## As celulas de ESTRADA deste bioma, 1 onde ha estrada. Vazia quando o bioma
## nao tem camada.
static func estrada(bioma: String) -> PackedByteArray:
	mascara(bioma)
	return _estradas.get(bioma, PackedByteArray())


## ESQUECE o que foi lido, para o bioma ou para todos.
##
## Existe por um perigo medido em 25/10/2026: o gerador de camada LE a camada
## que ele mesmo grava, e `_cache`/`_estradas`/`_classes` sao para a vida do
## processo. Sem esta funcao, gravar e reler no mesmo processo devolve o
## conteudo VELHO — e foi assim que uma camada estragada virou entrada da
## rodada seguinte e se propagou para os quatro mapas.
##
## AVISO QUE ELA NAO RESOLVE, e esta escrito aqui para ninguem confiar demais:
## `_ler_camada` abre por `load()`, ou seja pelo CACHE DE IMPORTACAO do Godot.
## Esquecer o cache daqui nao faz o `load()` ver bytes novos no mesmo processo —
## para isso e preciso `godot --headless --import` e OUTRA corrida. Quem quiser
## conferir o que o jogo le de um PNG recem-gravado tem de fazer em duas fases.
static func esquecer(bioma := "") -> void:
	if bioma == "":
		_cache.clear()
		_sombras.clear()
		_estradas.clear()
		_classes.clear()
		return
	_cache.erase(bioma)
	_sombras.erase(bioma)
	_estradas.erase(bioma)
	_classes.erase(bioma)


## A CLASSE de um tom: a banda mais proxima, e nao um corte.
##
## Empate e impossivel com a tabela de hoje (as distancias entre centros sao
## pares diferentes), mas se um dia houver, ganha a classe de indice menor — e
## isto esta escrito para que a resposta nunca dependa da ordem do laco.
static func classe_do_tom(v: int) -> int:
	var melhor := 0
	var perto := absi(v - TOM_DA_CLASSE[0])
	for c in range(1, TOM_DA_CLASSE.size()):
		var d := absi(v - TOM_DA_CLASSE[c])
		if d < perto:
			perto = d
			melhor = c
	return melhor


## As classes desta camada, uma por celula. Vazia quando o bioma nao tem camada.
static func classes(bioma: String) -> PackedByteArray:
	mascara(bioma)
	return _classes.get(bioma, PackedByteArray())


## Quantas celulas de cada classe. Para o gravador conferir e para a captura
## dizer o que desenhou.
static func conta_das_classes(bioma: String) -> Array[int]:
	var saida: Array[int] = []
	saida.resize(TOM_DA_CLASSE.size())
	saida.fill(0)
	var c := classes(bioma)
	for i in c.size():
		saida[c[i]] += 1
	return saida


## A camada deste bioma distingue estrada de terreno?
##
## Camada de DOIS tons nao distingue — tudo que nao fecha e claro, logo tudo e
## estrada —, e e assim que o arquivo velho continua valendo sem mudar o jogo.
static func tem_estrada(bioma: String) -> bool:
	var t := estrada(bioma)
	if t.is_empty():
		return false
	var m := mascara(bioma)
	for i in t.size():
		if m[i] == 1 and t[i] == 0:
			return true
	return false


## Este ponto da pintura (0..1) esta na estrada?
##
## Sem camada que distinga, TUDO que se anda e estrada: e o que faz a regra de
## barrar fora dela nao mexer em bioma que ainda nao foi desenhado.
static func na_estrada(bioma: String, p: Vector2) -> bool:
	if not tem_estrada(bioma):
		return true
	var t := estrada(bioma)
	var x := clampi(int(p.x * LARGURA), 0, LARGURA - 1)
	var y := clampi(int(p.y * ALTURA), 0, ALTURA - 1)
	return t[y * LARGURA + x] == 1


## A DERIVACAO, de uma pintura qualquer — e nao so das quatro do jogo.
##
## Esta separada de `mascara()` por um motivo de cobranca, e nao de arrumacao:
## o teto da fracao fechada (ver `tests/CenariosTests.gd`) precisa de uma
## pintura fabricada para reprovar. Enquanto a cobranca dependia de um bioma
## estar errado, ela morria no dia do conserto — teto verde, zero casos.
##
## `de_quem` so serve para guardar a conta de sombras apagadas; vazio nao
## guarda nada, que e o caso da pintura fabricada no teste.
static func derivar(pintura: Image, de_quem := "") -> PackedByteArray:
	## DUPLICADA. `Texture2D.get_image()` devolve a imagem que a textura guarda,
	## e nao uma copia: encolher ela aqui encolhe a pintura para todo mundo que
	## pedir a mesma textura depois. Apareceu rodando `tools/MedeMascaraDoMundo.gd`,
	## que pede a imagem duas vezes e recebeu a segunda ja com 181 de largura.
	var img := reduzir(pintura)
	var m := PackedByteArray()
	m.resize(LARGURA * ALTURA)
	for y in ALTURA:
		for x in LARGURA:
			var c := img.get_pixel(x, y)
			var agua := dominancia_azul(c) >= AZUL_MINIMO and brilho(c) <= BRILHO_MAXIMO
			m[y * LARGURA + x] = 0 if agua else 1
	_apagar_manchas(m)
	var sombras := _apagar_pocas_de_dentro(m)
	if de_quem != "":
		_sombras[de_quem] = sombras
	return m


## A pintura na resolucao da grade. Num lugar so: a regua e o teste reduzem a
## mesma pintura, e dois `resize` escritos a mao e um dia so um deles muda.
##
## DUPLICA antes de mexer, pelo motivo escrito em `derivar`.
static func reduzir(pintura: Image) -> Image:
	var img := pintura.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(LARGURA, ALTURA, ENCOLHE)
	return img


## Quanto o azul DOMINA os outros canais. Ver `AZUL_MINIMO`.
static func dominancia_azul(c: Color) -> int:
	return int(c.b * 255.0) - maxi(int(c.r * 255.0), int(c.g * 255.0))


## O canal mais forte. Ver `BRILHO_MAXIMO`.
static func brilho(c: Color) -> int:
	return maxi(int(c.r * 255.0), maxi(int(c.g * 255.0), int(c.b * 255.0)))


## Devolve a terra as pocas de agua menores que `MANCHA_MINIMA`.
static func _apagar_manchas(m: PackedByteArray) -> void:
	var visto := {}
	for i in m.size():
		if m[i] == 1 or visto.has(i):
			continue
		var corpo: Array[int] = []
		var fila: Array[int] = [i]
		visto[i] = true
		while not fila.is_empty():
			var c: int = fila.pop_back()
			corpo.append(c)
			var cx := c % LARGURA
			var cy := c / LARGURA
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0),
					Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx < 0 or nx >= LARGURA or ny < 0 or ny >= ALTURA:
					continue
				var ni := ny * LARGURA + nx
				if m[ni] == 0 and not visto.has(ni):
					visto[ni] = true
					fila.append(ni)
		if corpo.size() < MANCHA_MINIMA:
			for c: int in corpo:
				m[c] = 1


## Devolve a terra os corpos de agua que nao encostam na borda da pintura e sao
## menores que `POCA_DE_DENTRO_MINIMA`. Devolve QUANTOS apagou, que e o numero
## que diz se a derivacao estava achando agua ou sombra — ver `sombras_apagadas`.
static func _apagar_pocas_de_dentro(m: PackedByteArray) -> int:
	var apagados := 0
	var visto := {}
	for i in m.size():
		if m[i] == 1 or visto.has(i):
			continue
		var corpo: Array[int] = []
		var borda := false
		var fila: Array[int] = [i]
		visto[i] = true
		while not fila.is_empty():
			var c: int = fila.pop_back()
			corpo.append(c)
			var cx := c % LARGURA
			var cy := c / LARGURA
			if cx == 0 or cy == 0 or cx == LARGURA - 1 or cy == ALTURA - 1:
				borda = true
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0),
					Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx < 0 or nx >= LARGURA or ny < 0 or ny >= ALTURA:
					continue
				var ni := ny * LARGURA + nx
				if m[ni] == 0 and not visto.has(ni):
					visto[ni] = true
					fila.append(ni)
		if not borda and corpo.size() < POCA_DE_DENTRO_MINIMA:
			apagados += 1
			for c: int in corpo:
				m[c] = 1
	return apagados


## Da para pisar nesta fracao da pintura? Bioma sem regra conferida responde
## SIM para tudo — que e o jogo de hoje, e nao uma regra silenciosa.
static func caminhavel(bioma: String, p: Vector2) -> bool:
	var m := mascara(bioma)
	if m.is_empty():
		return true
	var x := clampi(int(p.x * LARGURA), 0, LARGURA - 1)
	var y := clampi(int(p.y * ALTURA), 0, ALTURA - 1)
	return m[y * LARGURA + x] == 1


## Os corpos de agua que NAO encostam na borda da pintura, como pares
## `[tamanho, primeira celula]`, do maior para o menor.
##
## E a regua que separou Valeclaro dos Fiordes, e ela achou o que a
## conectividade nao viu: 8 corpos contra 33, com a topologia das duas certa. O
## mar encosta na borda e nao conta; o que sobra e lago (um, grande) ou sombra
## (muitos, pequenos), e a contagem distingue os dois casos sem olhar a cor.
##
## Mora aqui e nao na ferramenta de medicao nem na suite, porque as tres
## precisam do mesmo numero — e numero medido em tres lugares e numero que um
## dia discorda de si mesmo.
static func corpos_de_dentro(bioma: String) -> Array:
	var m := mascara(bioma)
	var fora: Array = []
	if m.is_empty():
		return fora
	var visto := {}
	for i in m.size():
		if m[i] == 1 or visto.has(i):
			continue
		var n := 0
		var borda := false
		var fila: Array[int] = [i]
		visto[i] = true
		while not fila.is_empty():
			var c: int = fila.pop_back()
			n += 1
			var cx := c % LARGURA
			var cy := c / LARGURA
			if cx == 0 or cy == 0 or cx == LARGURA - 1 or cy == ALTURA - 1:
				borda = true
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0),
					Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx < 0 or nx >= LARGURA or ny < 0 or ny >= ALTURA:
					continue
				var ni := ny * LARGURA + nx
				if m[ni] == 0 and not visto.has(ni):
					visto[ni] = true
					fila.append(ni)
		if not borda:
			fora.append([n, i])
	fora.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	return fora


## Quantos corpos de agua de dentro foram apagados por serem sombra.
##
## **Esta e a leitura que importa, e nao a contagem do que SOBROU.** Eu escrevi
## a cobranca contando os corpos de dentro da mascara pronta, plantei os Fiordes
## para provar os dentes dela e ela aprovou: o corte de
## `POCA_DE_DENTRO_MINIMA` tinha apagado as 33 manchas dos Fiordes antes de ela
## contar. A cobranca tinha passado a medir a minha propria limpeza, e limpeza
## sempre deixa pouca coisa — e por construcao que ela ficava verde.
##
## O numero cru: Valeclaro apaga 7 e fica com 1 (o lago). Fiordes apagaria ~32.
## Derivacao que precisa apagar dezenas de pocas nao estava achando agua;
## estava achando sombra, e o apagamento so esconde isso.
static func sombras_apagadas(bioma: String) -> int:
	mascara(bioma)
	return int(_sombras.get(bioma, 0))


## Quantas celulas a mascara FECHA, de 0 a 1. E a guarda da cobranca: mascara
## que fecha quase nada passa em qualquer teste de conectividade sem ter medido
## nada — ver o comentario da cobranca.
static func fracao_fechada(bioma: String) -> float:
	return fracao_de(mascara(bioma))


## A mesma conta, de uma mascara qualquer — para a pintura fabricada do teste.
static func fracao_de(m: PackedByteArray) -> float:
	if m.is_empty():
		return 0.0
	var n := 0
	for i in m.size():
		if m[i] == 0:
			n += 1
	return float(n) / float(m.size())
