extends SceneTree

## A MONTANHA PINTADA PELO CLIENTE, VIRANDO CLASSE DA CAMADA.
##
##   godot --headless --path . --script res://tools/ImportaMontanhaPintada.gd
##        [-- --bioma <id>] [--gravar 1] [--conferir 1]
##
## ## Por que o rabisco e dele e nao nosso
##
## Medido em 26/10/2026 (`tools/MedeClassesNovas.gd`): brilho, falta de cor e
## textura TODOS se sobrepoem entre os quatro biomas, e nenhum limiar separa
## montanha de duna, de mata ou de basalto. A montanha NAO deriva destas
## pinturas. Entao ela nao e escolhida por nos: ele rabisca grosso, de qualquer
## cor, sobre uma copia da arte, e aqui se binariza. Montanha escolhida por nos
## seria o mundo dele inventado por nos.
##
## ## Como o rabisco e achado: por DIFERENCA contra a arte, nao por cor
##
## Ele pode rabiscar de qualquer cor, e e isso que torna "detectar a cor do
## rabisco" impossivel de declarar. O que se detecta e a DIFERENCA entre a copia
## rabiscada e a arte original. Qualquer cor que ele use difere do que estava
## embaixo; a arte original difere de si mesma em zero. O limiar e por canal e
## esta declarado em `DIFERENCA_DE_RABISCO`, e a ferramenta imprime a
## distribuicao da diferenca para que o numero seja conferivel e nao confiado.
##
## ## A VERIFICACAO E EM DUAS FASES, e isto e constatacao e nao preguica
##
## A recusa (a) pede reler o arquivo gravado PELO CAMINHO DO JOGO. So que
## `MascaraDoMundo._ler_camada` abre por `load()`, isto e, pelo CACHE DE
## IMPORTACAO do Godot — e o cache nao ve bytes novos no mesmo processo. Logo:
##
##   fase 1  `--gravar 1`   deriva, roda as recusas, grava o PNG e grava ao lado
##                          um manifesto com a conta esperada de cada classe;
##   fase 2  `--conferir 1` depois de `godot --headless --import`, le pelo
##                          caminho do jogo e compara com o manifesto.
##
## Duas fases cobrem MAIS do que uma leitura direta do disco cobriria, porque o
## caminho de importacao — justamente o meio onde tom escorrega — entra na
## conferencia em vez de ser pulado.

const SUFIXO_DO_RABISCO := "_montanha.png"
## A TRAVESSIA tem rabisco proprio: ponte e montanha sao coisas opostas e
## marca-las no mesmo arquivo obrigaria a inventar uma segunda cor, que e
## justamente o que o metodo da DIFERENCA evita (qualquer cor serve).
const SUFIXO_DA_TRAVESSIA := "_travessia.png"
const SUFIXO_DO_MANIFESTO := "_caminho.classes.json"
## Diferenca por canal, em 0..255, para uma celula contar como rabiscada.
## Rabisco grosso de qualquer cor passa de longe; compressao e reducao nao.
const DIFERENCA_DE_RABISCO := 60
## O piso de andavel da recusa (b).
const ANDAVEL_MINIMO := 0.40

## QUEM GANHA ONDE O RABISCO CRUZA A ESTRADA — e e DECISAO, nao consequencia.
##
## Medido em 26/10/2026 com uma serra fabricada de ponta a ponta no Valeclaro:
## com a ESTRADA ganhando, 82 celulas de fita atravessam a serra, a barreira
## fica FURADA e a recusa (f) NAO morde — ou seja, serra rabiscada nunca corta o
## mapa, porque a estrada e sempre o passo. Com a MONTANHA ganhando, a serra
## corta de verdade e a (f) tem do que reprovar.
##
## As duas leituras sao defensaveis e nenhuma e minha para escolher:
##   · estrada ganha  -> estrada e PASSO de montanha, o que casa com "os
##     caminhos corretos" dele e com a estrada ser coisa que ele desenhou;
##   · montanha ganha -> serra e serra, e se ela cobre a rota a rota morre ali.
##
## O padrao e a estrada ganhar, porque e o unico que nao pode partir o mundo por
## acidente, e porque ele casa com a frase do cliente: *"fora dos caminhos
## corretos"* — estrada atravessando serra E um passo de montanha, e passo e
## caminho correto.
##
## `--montanha-ganha 1` INVERTE, E ELA EXISTE PARA PROVAR A RECUSA (f).
##
## Nao e opcao de conveniencia e nao se apaga por "nao estar sendo usada": com
## a estrada ganhando, a recusa (f) NAO TEM COMO REPROVAR — a fita sempre fura
## a serra —, e guarda que nao pode reprovar e guarda nascida com zero casos.
## A corrida que prova que a (f) morde e esta:
##
##   godot --headless --path . --script res://tools/ImportaMontanhaPintada.gd \n##     -- --bioma valeclaro --rabisco <serra.png> --montanha-ganha 1
##
## e a saida dela nomeia quem ficou fora: "saindo de porto_das_velas nao se
## chega a estas cidades: campina_do_sol, aguas_claras, vigilia_verde...".
## Apagar a inversao e apagar a unica prova de que a guarda tem dentes.
var _montanha_ganha := false
## Houve rabisco de montanha neste bioma? A recusa (e) depende disto.
var _tem_rabisco_de_montanha := false


func _initialize() -> void:
	var so := Snapshot.arg("--bioma", "")
	var gravar := Snapshot.arg("--gravar", "") != ""
	_montanha_ganha = Snapshot.arg("--montanha-ganha", "") != ""
	var conferir := Snapshot.arg("--conferir", "") != ""
	print("== MONTANHA PINTADA -> CLASSE DA CAMADA ==")
	if conferir:
		_conferir(so)
		quit(0)
		return
	print("modo: %s\n" % ("GRAVAR" if gravar else "so medir (nada e escrito)"))
	var houve := false
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		if so != "" and bioma != so:
			continue
		houve = true
		_um_bioma(bioma, String(macro.get("arte", "")), gravar,
			Snapshot.arg("--rabisco", ""))
	if not houve:
		push_error("nenhum bioma casou com --bioma %s" % so)
	quit(0)


## `de_fora` existe para o rabisco poder ser CONFERIDO sem entrar na arvore: a
## armadilha montada para provar que a recusa (f) morde nao tem por que morar na
## pasta de arte do cliente. Serve tambem se ele mandar o arquivo por outro
## caminho que nao o do lado da pintura.
func _um_bioma(bioma: String, arte: String, gravar: bool, de_fora := "") -> void:
	print("--- %s ---" % bioma)
	if arte == "":
		print("  sem arte declarada")
		return
	## OS DOIS RABISCOS SAO OPCIONAIS, E INDEPENDENTES.
	##
	## Ate 29/10/2026 a ausencia do rabisco de MONTANHA encerrava o bioma — e
	## isso escondia a travessia: o Ambar nao tem montanha pintada (o canion e
	## o relevo do mapa) e tem DUAS pontes sobre fechado. Exigir um para ver o
	## outro era fazer uma classe depender de outra sem motivo.
	var caminho_montanha := de_fora if de_fora != "" \
			else arte.get_basename() + SUFIXO_DO_RABISCO
	var caminho_travessia := arte.get_basename() + SUFIXO_DA_TRAVESSIA

	var tex_arte := load(arte) as Texture2D
	if tex_arte == null:
		push_error("  %s: a arte nao abriu" % bioma)
		return
	var img_arte := MascaraDoMundo.reduzir(tex_arte.get_image())

	## O RABISCO E LIDO DIRETO DO DISCO, e nao por `load()`: ele e arquivo que
	## o cliente acabou de largar na pasta, e por `load()` o Godot so o veria
	## depois de um `--import`. `load_from_file` tambem aceita caminho de fora
	## do projeto, que e o que permite conferir as recusas com armadilha
	## montada FORA da arvore.
	var rabisco := _ler_rabisco(caminho_montanha, img_arte)
	var travessia := _ler_rabisco(caminho_travessia, img_arte)
	if rabisco.is_empty() and travessia.is_empty():
		print("  SEM RABISCO: nem %s nem %s"
			% [caminho_montanha.get_file(), caminho_travessia.get_file()])
		print("  (o cliente pinta sobre uma copia da arte e salva com esses nomes)")
		return
	var n_mont := 0
	for i_m in rabisco.size():
		if rabisco[i_m] == 1:
			n_mont += 1
	var n_trav := 0
	for i_t in travessia.size():
		if travessia[i_t] == 1:
			n_trav += 1
	_tem_rabisco_de_montanha = n_mont > 0
	print("  rabiscado: montanha %d celulas, travessia %d celulas" % [n_mont, n_trav])

	var classes := _montar(bioma, rabisco, travessia)
	if classes.is_empty():
		return
	var conta := _contar(classes)
	print("  classes: %s" % _em_texto(conta))

	var recusas := _recusar(bioma, classes, conta)
	if not recusas.is_empty():
		print("  RECUSADO, e nada foi escrito:")
		for r: String in recusas:
			print("    - %s" % r)
		return
	print("  passou nas recusas")
	if gravar:
		_gravar(bioma, arte, classes, conta)


## Le um rabisco e devolve 1 onde ele DIFERE da arte. Vazio quando nao ha
## arquivo — ausencia de rabisco nao e erro, e a maioria dos biomas nao tem.
func _ler_rabisco(caminho: String, img_arte: Image) -> PackedByteArray:
	if not FileAccess.file_exists(caminho) \
			and not FileAccess.file_exists(ProjectSettings.globalize_path(caminho)):
		return PackedByteArray()
	var bruta := Image.load_from_file(ProjectSettings.globalize_path(caminho))
	if bruta == null:
		push_error("  rabisco nao abriu: %s" % caminho)
		return PackedByteArray()
	var reduzida := MascaraDoMundo.reduzir(bruta)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var saida := PackedByteArray()
	saida.resize(L * A)
	for y in A:
		for x in L:
			var a := img_arte.get_pixel(x, y)
			var b := reduzida.get_pixel(x, y)
			var d := 255.0 * maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)),
				absf(a.b - b.b))
			if d >= float(DIFERENCA_DE_RABISCO):
				saida[y * L + x] = 1
	return saida


## A camada nova: o que ja existe mais a montanha rabiscada.
##
## PRIORIDADES, declaradas porque elas sao decisao e nao consequencia:
##   · ESTRADA ganha de MONTANHA. As duas sao dele, e a estrada e a coisa que
##     ele desenhou explicitamente como passavel; montanha pintada em cima de
##     estrada e contradicao, e o choque e CONTADO e impresso em vez de
##     resolvido em silencio.
##   · O que ja fechava continua fechando, agora separado em MAR (encosta na
##     borda) e RIO (agua de dentro). Isto muda o ROTULO e nao o mundo: as duas
##     classes fecham igual, e esta medido que a agua de dentro ja fechava.
func _montar(bioma: String, rabisco: PackedByteArray,
		travessia := PackedByteArray()) -> PackedByteArray:
	var m := MascaraDoMundo.mascara(bioma)
	if m.is_empty():
		push_error("  %s: sem camada de base para combinar" % bioma)
		return PackedByteArray()
	var fita := MascaraDoMundo.estrada(bioma)
	var borda := _toca_a_borda(m)
	var L := MascaraDoMundo.LARGURA
	var classes := PackedByteArray()
	classes.resize(m.size())
	var choque := 0
	## AS CLASSES QUE JA ESTAO GRAVADAS, para nao se perderem ao regravar.
	##
	## Defeito achado em 29/10/2026 ao marcar a travessia do Ambar: rodar a
	## ferramenta uma SEGUNDA vez apagava a montanha. `_montar` re-derivava
	## tudo da mascara BINARIA, onde montanha e so "fechado" — e fechado volta
	## como mar ou rio, conforme encoste na borda. A montanha do Veu Rubro
	## tinha sumido para `mar 3204 / rio 2853` e a recusa (e) reprovou dizendo
	## "montanha ficou VAZIA", o que era verdade pelo motivo errado.
	##
	## E o gerador lendo o proprio produto outra vez, agora PERDENDO
	## informacao em vez de propaga-la: a mascara binaria nao sabe distinguir
	## serra de mar, e so as CLASSES sabem. Entao o que ja esta gravado como
	## montanha ou travessia e preservado, e o rabisco so ACRESCENTA.
	var antigas := MascaraDoMundo.classes(bioma)
	for i in m.size():
		if m[i] == 0:
			## O QUE JA ESTA GRAVADO COMO MONTANHA OU TRAVESSIA SE PRESERVA.
			## A mascara binaria nao distingue serra de mar; so as CLASSES
			## distinguem. Sem isto, regravar apagava a montanha do Veu Rubro.
			var era_montanha: bool = not antigas.is_empty() \
				and antigas[i] == MascaraDoMundo.CLASSE_MONTANHA
			var era_travessia: bool = not antigas.is_empty() \
				and antigas[i] == MascaraDoMundo.CLASSE_TRAVESSIA
			if era_montanha:
				classes[i] = MascaraDoMundo.CLASSE_MONTANHA
				continue
			## TRAVESSIA GANHA DO FECHADO, e so dela: ela existe exatamente para
			## abrir o que a pintura ja mostra aberto. Sobre terreno ela nao faz
			## nada, e por isso nao e aplicada la — rotulo sem efeito.
			var marcada: bool = not travessia.is_empty() and travessia[i] == 1
			if marcada or era_travessia:
				classes[i] = MascaraDoMundo.CLASSE_TRAVESSIA
				continue
			classes[i] = MascaraDoMundo.CLASSE_MAR if borda[i] == 1 \
				else MascaraDoMundo.CLASSE_RIO
			continue
			classes[i] = MascaraDoMundo.CLASSE_MAR if borda[i] == 1 \
				else MascaraDoMundo.CLASSE_RIO
			continue
		if not fita.is_empty() and fita[i] == 1:
			if not rabisco.is_empty() and rabisco[i] == 1:
				choque += 1
				if _montanha_ganha:
					classes[i] = MascaraDoMundo.CLASSE_MONTANHA
					continue
			classes[i] = MascaraDoMundo.CLASSE_ESTRADA
			continue
		var e_montanha: bool = (not rabisco.is_empty() and rabisco[i] == 1) \
				or (not antigas.is_empty()
					and antigas[i] == MascaraDoMundo.CLASSE_MONTANHA)
		classes[i] = MascaraDoMundo.CLASSE_MONTANHA if e_montanha \
				else MascaraDoMundo.CLASSE_TERRENO
	var trav_no_fechado := 0
	var trav_no_aberto := 0
	for i2 in m.size():
		if travessia.is_empty() or travessia[i2] != 1:
			continue
		if m[i2] == 0:
			trav_no_fechado += 1
		else:
			trav_no_aberto += 1
	if trav_no_fechado + trav_no_aberto > 0:
		print("  travessia rabiscada: %d sobre FECHADO (vira travessia), %d sobre aberto (ignorada)"
			% [trav_no_fechado, trav_no_aberto])
	if choque > 0:
		print("  CHOQUE: %d celulas de estrada tambem rabiscadas de montanha;" % choque)
		print("    ganhou a %s. Se for muito, o rabisco cobriu a rota." % [
			"MONTANHA (--montanha-ganha)" if _montanha_ganha else "estrada"])
	return classes


## As seis recusas. Devolve a lista do que reprovou; vazia quer dizer passou.
##
## A (d) que eu mesmo declarei — "bioma com rio e zero travessia recusa" — SAIU,
## e o motivo esta escrito para nao voltar por engano: hoje os quatro biomas tem
## agua de dentro e ZERO travessia, e os quatro estao conectados, porque esses
## rios nao cortam nada. A regra como escrita reprovaria os quatro no primeiro
## dia — guarda que nasce recusando tudo e tao inutil quanto a que nasce
## recusando nada. Quem responde pela pergunta certa ("este rio parte o mundo?")
## e a (f), que mede o alcance em vez de supor pela ausencia de ponte.
func _recusar(bioma: String, classes: PackedByteArray, conta: Array[int]) -> Array[String]:
	var saida: Array[String] = []
	var n := float(classes.size())

	## (b) andavel abaixo do piso.
	var andavel := 0
	for c in range(conta.size()):
		if not MascaraDoMundo.FECHA_A_CLASSE[c]:
			andavel += conta[c]
	if float(andavel) / n < ANDAVEL_MINIMO:
		saida.append("(b) andavel em %.1f%% do mapa, o piso e %.0f%%"
			% [100.0 * andavel / n, 100.0 * ANDAVEL_MINIMO])

	## (e) classe pedida que saiu vazia. Aqui a pedida e a montanha, e ela so
	## pode sair vazia se o rabisco nao achou nada — o que e defeito de regua.
	## (e) SO VALE QUANDO HA RABISCO DE MONTANHA. Sem rabisco, montanha zero e
	## o estado declarado de tres dos quatro mapas — MOTIVO e nao defeito —, e
	## a recusa reprovava o Ambar por nao ter o que ele nao devia ter.
	if _tem_rabisco_de_montanha and conta[MascaraDoMundo.CLASSE_MONTANHA] == 0:
		saida.append("(e) montanha ficou VAZIA: o rabisco existe e nada casou")

	## (c) casa de regiao em celula fechada, com NOME.
	var fechadas: Array[String] = []
	for regiao: String in MundoMapa.regioes_do_bioma(bioma):
		if MascaraDoMundo.FECHA_A_CLASSE[classes[_celula_de(regiao)]]:
			fechadas.append(regiao)
	if not fechadas.is_empty():
		saida.append("(c) a casa destas regioes ficou FECHADA: %s" % [fechadas])

	## (f) conectividade, e a recusa NOMEIA quem ficou fora.
	var fora := _nao_alcancadas(bioma, classes)
	if not fora.is_empty():
		saida.append("(f) saindo de %s nao se chega a estas cidades: %s"
			% [MundoMapa.regioes_do_bioma(bioma)[0], fora])
	return saida


## A celula da casa de uma regiao.
func _celula_de(regiao: String) -> int:
	var p: Vector2 = MundoMapa.REGIOES[regiao]["pos"]
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	return clampi(int(p.y * A), 0, A - 1) * L + clampi(int(p.x * L), 0, L - 1)


## As regioes que NAO se alcançam da primeira, alagando o andavel por QUATRO
## vizinhos. Quatro e nao oito: diagonal passa por fresta de uma celula, e
## fresta de uma celula nao e caminho para quem tem largura.
func _nao_alcancadas(bioma: String, classes: PackedByteArray) -> Array[String]:
	var ids := MundoMapa.regioes_do_bioma(bioma)
	if ids.size() <= 1:
		return []
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var inicio := _celula_de(ids[0])
	if MascaraDoMundo.FECHA_A_CLASSE[classes[inicio]]:
		## A primeira fechada e problema da (c); aqui diria "ninguem alcanca
		## ninguem" e esconderia a causa.
		return []
	var visto := PackedByteArray()
	visto.resize(classes.size())
	visto[inicio] = 1
	var fila: Array[int] = [inicio]
	while not fila.is_empty():
		var c: int = fila.pop_back()
		var cx := c % L
		var cy := c / L
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := cx + d.x
			var ny := cy + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var i := ny * L + nx
			if visto[i] == 1 or MascaraDoMundo.FECHA_A_CLASSE[classes[i]]:
				continue
			visto[i] = 1
			fila.append(i)
	var fora: Array[String] = []
	for k in range(1, ids.size()):
		if visto[_celula_de(ids[k])] == 0:
			fora.append(ids[k])
	return fora


## Grava o PNG e, ao lado, o manifesto com a conta esperada de cada classe.
##
## A recusa (a) tem duas metades: aqui se confere que TODO tom escrito e
## exatamente um centro da tabela — por construcao, porque o tom sai de
## `TOM_DA_CLASSE` —, e a outra metade e o `--conferir` depois do `--import`.
func _gravar(bioma: String, arte: String, classes: PackedByteArray,
		conta: Array[int]) -> void:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	for y in A:
		for x in L:
			var c := classes[y * L + x]
			var tom: int = MascaraDoMundo.TOM_DA_CLASSE[c]
			img.set_pixel(x, y, Color8(tom, tom, tom))

	## (a), primeira metade: o tom que FICOU na imagem, relido pixel a pixel.
	## `set_pixel` com `Color8` nao deveria mexer em nada, mas foi exatamente um
	## byte de arredondamento que fechou os quatro mapas em 25/10 — entao se
	## confere em vez de se confiar.
	var errados := 0
	for y2 in A:
		for x2 in L:
			var v := roundi(img.get_pixel(x2, y2).r * 255.0)
			if not (v in MascaraDoMundo.TOM_DA_CLASSE):
				errados += 1
	if errados > 0:
		push_error("  (a) %d pixels com tom que nao e centro da tabela; nada gravado"
			% errados)
		return

	var destino := arte.get_basename() + "_caminho.png"
	img.save_png(ProjectSettings.globalize_path(destino))
	var manifesto := {"bioma": bioma, "conta": conta,
		"tons": MascaraDoMundo.TOM_DA_CLASSE}
	var f := FileAccess.open(arte.get_basename() + SUFIXO_DO_MANIFESTO,
		FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(manifesto, "  "))
		f.close()
	print("  GRAVADO %s" % destino.get_file())
	print("  AGORA: godot --headless --path . --import")
	print("  E DEPOIS: este script com --conferir 1")


## Fase 2: le pelo caminho do jogo e compara com o manifesto.
func _conferir(so: String) -> void:
	print("fase 2: lendo pelo caminho do JOGO e comparando com o manifesto\n")
	MascaraDoMundo.esquecer()
	var houve := false
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		if so != "" and bioma != so:
			continue
		var arte := String(macro.get("arte", ""))
		var caminho := arte.get_basename() + SUFIXO_DO_MANIFESTO
		if not FileAccess.file_exists(caminho):
			continue
		houve = true
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		if not (lido is Dictionary):
			push_error("%s: manifesto ilegivel" % bioma)
			continue
		var esperado: Array = (lido as Dictionary).get("conta", [])
		var agora := MascaraDoMundo.conta_das_classes(bioma)
		var difere: Array[String] = []
		for c in range(agora.size()):
			var e: int = int(esperado[c]) if c < esperado.size() else 0
			if agora[c] != e:
				difere.append("%s: gravei %d, o jogo le %d"
					% [MascaraDoMundo.NOME_DA_CLASSE[c], e, agora[c]])
		if difere.is_empty():
			print("%-11s CONFERE: %s" % [bioma, _em_texto(agora)])
		else:
			push_error("%s: o jogo NAO le o que eu gravei -> %s" % [bioma, difere])
			print("%-11s APAGUE o _caminho.png e regrave; o caminho de importacao mexeu no tom."
				% bioma)
	if not houve:
		print("nenhum manifesto no disco: nada foi gravado ainda.")


func _contar(classes: PackedByteArray) -> Array[int]:
	var saida: Array[int] = []
	saida.resize(MascaraDoMundo.TOM_DA_CLASSE.size())
	saida.fill(0)
	for i in classes.size():
		saida[classes[i]] += 1
	return saida


func _em_texto(conta: Array[int]) -> String:
	var partes: Array[String] = []
	var n := float(MascaraDoMundo.LARGURA * MascaraDoMundo.ALTURA)
	for c in range(conta.size()):
		if conta[c] == 0:
			continue
		partes.append("%s %d (%.1f%%)" % [MascaraDoMundo.NOME_DA_CLASSE[c],
			conta[c], 100.0 * conta[c] / n])
	return ", ".join(partes)


## As celulas fechadas que se ligam a borda do mapa: o mar.
func _toca_a_borda(m: PackedByteArray) -> PackedByteArray:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var toca := PackedByteArray()
	toca.resize(m.size())
	var fila: Array[int] = []
	for x in L:
		for y in [0, A - 1]:
			var i := int(y) * L + x
			if m[i] == 0 and toca[i] == 0:
				toca[i] = 1
				fila.append(i)
	for y in A:
		for x in [0, L - 1]:
			var i := y * L + int(x)
			if m[i] == 0 and toca[i] == 0:
				toca[i] = 1
				fila.append(i)
	while not fila.is_empty():
		var c: int = fila.pop_back()
		var cx := c % L
		var cy := c / L
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := cx + d.x
			var ny := cy + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var i2 := ny * L + nx
			if toca[i2] == 1 or m[i2] != 0:
				continue
			toca[i2] = 1
			fila.append(i2)
	return toca
