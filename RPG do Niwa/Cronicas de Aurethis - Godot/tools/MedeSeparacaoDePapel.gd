extends SceneTree

## O QUE AS GUARDAS INDIRETAS DE PAPEL SEPARAM, E O QUE ELAS NAO SEPARAM.
##
##   godot --headless --path . --script res://tools/MedeSeparacaoDePapel.gd
##
## Em 30/10/2026 um plantio do Diretor (`papel = "bobagem"` no Afogado de Coral)
## reprovou DUAS cobrancas da BalancoTests — 180/1 na arvore limpa, 178/3 com o
## defeito. Eu havia predito suite verde, e errei.
##
## O motivo de eu ter errado importa mais que o erro: eu varri onde o papel e
## LIDO (dez pontos, todos por `Bestiario.papel_de`, que engole papel torto em
## "comum") e conclui que nada podia cair. Mas as duas que cairam nao leem o
## papel — elas usam o papel como GABARITO DE OUTRA GRANDEZA:
##
##   BalancoTests:309  o papel diz qual MP a ficha devia ter; compara com `mmp`
##   BalancoTests:348  o papel diz qual faixa de golpes vale; compara com a ficha
##
## Lido como comum, o bicho continua com os NUMEROS do papel verdadeiro, e sao
## os numeros que nao batem. **Censo de leitura nao acha cobranca que cai por
## consequencia.**
##
## ## O que esta ferramenta responde
##
## Essas duas guardas sao INDIRETAS: elas pegam o papel errado so quando os dois
## papeis pedem numeros diferentes NAQUELA ficha. Onde os numeros coincidem, elas
## sao cegas. Esta ferramenta mede o tamanho dessa cegueira, ficha por ficha e
## papel por papel, em duas perguntas que nao se misturam:
##
##   (1) TORTO: papel escrito com valor que nao existe. `papel_de` devolve
##       "comum", entao a ficha e lida como comum. Quantas das fichas com papel
##       escrito escapam das duas guardas nesse caso? Essa conta e o tamanho
##       EXATO do que a cobranca nova acrescenta.
##   (2) TROCA VALIDA: papel escrito como OUTRO papel que existe ("rapido" no
##       lugar de "raro", "chefe" no lugar de "mini_chefe"). A cobranca nova e
##       CEGA para isto por construcao — a chave esta em PAPEIS. Aqui so as
##       guardas indiretas trabalham, e este numero e o que continua descoberto
##       depois de a cobranca nova existir.
##
## ## Como se mede, sem reproduzir a conta de ninguem
##
## Nao ha formula copiada aqui. Para perguntar "e se este bicho fosse lido como
## tanque?", a ferramenta DUPLICA a ficha em memoria, escreve o papel na copia e
## chama o `Bestiario.mp_de` de verdade. Reproduzir a conta do lado de ca seria
## testar a minha opiniao sobre ela.
##
## A faixa de golpes e LIDA DO ARQUIVO da BalancoTests em tempo de execucao, e
## nao copiada para ca: copia envelhece calada no dia em que o GIRD mexer na
## tabela dele, e medida que envelhece calada e pior que medida nenhuma.

const PASTA := "res://data/enemies"
const FONTE_DAS_FAIXAS := "res://tests/BalancoTests.gd"


func _initialize() -> void:
	var faixas := _faixas_lidas_do_arquivo()
	if faixas.is_empty():
		push_error("nao consegui ler FAIXAS de %s: medida ABORTADA" % FONTE_DAS_FAIXAS)
		quit(1)
		return
	var fichas := _fichas()
	if fichas.is_empty():
		push_error("nenhuma ficha carregada: medida ABORTADA")
		quit(1)
		return
	print("== O QUE AS GUARDAS INDIRETAS DE PAPEL SEPARAM ==\n")
	print("%d fichas, %d papeis, %d faixas lidas de %s\n"
		% [fichas.size(), Bestiario.PAPEIS.size(), faixas.size(),
			FONTE_DAS_FAIXAS.get_file()])

	## CONTROLE POSITIVO DA PROPRIA REGUA: na arvore limpa, toda ficha tem de
	## bater com o mp_de dela. Se alguma nao bater, a regua esta medindo
	## diferenca que JA EXISTE, e nao diferenca causada pelo papel trocado.
	var ja_tortas: Array[String] = []
	for ed: EnemyData in fichas:
		if absf(Bestiario.mp_de(ed) - ed.mmp) > 0.01:
			ja_tortas.append(ed.enemy_name)
	if ja_tortas.is_empty():
		print("regua conferida: as %d fichas batem com mp_de na arvore limpa,"
			% fichas.size())
		print("entao toda diferenca medida abaixo foi causada pelo papel trocado.\n")
	else:
		print("ATENCAO: %d fichas JA nao batem com mp_de na arvore limpa:"
			% ja_tortas.size())
		print(", ".join(ja_tortas))
		print("A coluna de MP abaixo mede diferenca que nao e do papel. NAO USE.\n")

	_pergunta_1(fichas, faixas)
	_pergunta_2(fichas, faixas)
	quit(0)


## (1) O papel escrito vira lixo: a ficha passa a ser lida como "comum".
func _pergunta_1(fichas: Array[EnemyData], faixas: Dictionary) -> void:
	print("--- (1) TORTO: papel escrito com valor inexistente, lido como comum ---\n")
	print("%-13s %7s %5s %7s  %s" % [
		"papel escrito", "fichas", "MP", "faixa", "ESCAPAM das duas"])
	var total_escapam := 0
	var total_escritas := 0
	for papel: String in Bestiario.PAPEIS:
		if papel == Bestiario.COMUM:
			continue
		var minhas := _do_papel(fichas, papel)
		if minhas.is_empty():
			continue
		var pega_mp := 0
		var pega_faixa := 0
		var escapam: Array[String] = []
		for ed: EnemyData in minhas:
			var por_mp := _mp_separa(ed, Bestiario.COMUM)
			var por_faixa := _faixa_separa(ed, Bestiario.COMUM, faixas)
			if por_mp:
				pega_mp += 1
			if por_faixa:
				pega_faixa += 1
			if not por_mp and not por_faixa:
				escapam.append(ed.enemy_name)
		total_escapam += escapam.size()
		total_escritas += minhas.size()
		print("%-13s %7d %5d %7d  %s" % [papel, minhas.size(), pega_mp, pega_faixa,
			"nenhuma" if escapam.is_empty()
			else str(escapam.size()) + ": " + ", ".join(escapam)])
	print("\nDE %d FICHAS COM PAPEL ESCRITO, %d ESCAPAM das duas guardas." % [
		total_escritas, total_escapam])
	print("Esse e o tamanho exato do que a cobranca nova acrescenta: nessas, hoje,")
	print("escrever o papel torto nao reprova NADA.")

	## As fichas que OMITEM a chave entram aqui com consequencia zero, e isto
	## tem de ficar dito: elas JA sao lidas como comum, entao escrever lixo nelas
	## nao muda numero nenhum. A cobranca nova as pega, e o que ela pega e a
	## MENTIRA NO ARQUIVO, nao um efeito em jogo.
	var omitem := fichas.size() - total_escritas
	print("\nOutras %d fichas OMITEM a chave (papel = o padrao \"comum\"): nelas um"
		% omitem)
	print("valor torto nao muda numero nenhum, e o que a cobranca nova pega e a")
	print("mentira escrita, sem efeito em jogo. Dito para ninguem contar as %d"
		% omitem)
	print("como defeito evitado.")


## (2) O papel escrito vira OUTRO papel que existe. A cobranca nova nao ve.
func _pergunta_2(fichas: Array[EnemyData], faixas: Dictionary) -> void:
	print("\n--- (2) TROCA VALIDA: papel trocado por outro que EXISTE ---\n")
	print("A cobranca nova e CEGA aqui: a chave esta em PAPEIS. So as indiretas pegam.\n")
	print("%-13s %-13s %s" % ["escrito", "lido como", "fichas que passam CALADAS"])
	var pares_cegos := 0
	var pares_totais := 0
	var calados_totais := 0
	for de: String in Bestiario.PAPEIS:
		var minhas := _do_papel(fichas, de)
		if minhas.is_empty():
			continue
		for para: String in Bestiario.PAPEIS:
			if para == de:
				continue
			pares_totais += 1
			var calados: Array[String] = []
			for ed: EnemyData in minhas:
				if not _mp_separa(ed, para) and not _faixa_separa(ed, para, faixas):
					calados.append(ed.enemy_name)
			if calados.is_empty():
				continue
			pares_cegos += 1
			calados_totais += calados.size()
			var nomes := ", ".join(calados) if calados.size() <= 4 \
				else ", ".join(calados.slice(0, 4)) + ", ..."
			print("%-13s %-13s %d de %d: %s" % [
				de, para, calados.size(), minhas.size(), nomes])
	print("\nPARES DE PAPEL EM QUE ALGUMA FICHA PASSA CALADA: %d de %d." % [
		pares_cegos, pares_totais])
	print("Colocacoes caladas no total: %d." % calados_totais)
	print("Isto NAO e consertado pela cobranca nova, e fica declarado descoberto.")


## O mp_de muda se a ficha for lida com outro papel? Medido CHAMANDO o Bestiario.
func _mp_separa(ed: EnemyData, como: String) -> bool:
	var copia := ed.duplicate() as EnemyData
	if copia == null:
		return false
	copia.papel = como
	return absf(Bestiario.mp_de(copia) - ed.mmp) > 0.01


## Os golpes da ficha caem FORA da faixa do papel lido?
##
## `golpes_para_cair` nao depende do papel (Bestiario.gd:377-378 — mhp sobre o
## que passa), entao aqui o que muda e so a faixa com que se compara.
func _faixa_separa(ed: EnemyData, como: String, faixas: Dictionary) -> bool:
	var faixa: Array = faixas.get(como, [])
	if faixa.is_empty():
		return false
	var golpes := Bestiario.golpes_para_cair(ed)
	return golpes < int(faixa[0]) or golpes > int(faixa[1])


## As fichas de um papel, contando SO as que escrevem a chave.
func _do_papel(fichas: Array[EnemyData], papel: String) -> Array[EnemyData]:
	var saida: Array[EnemyData] = []
	for ed: EnemyData in fichas:
		if Bestiario.papel_de(ed) == papel and _papel_escrito(ed) != "":
			saida.append(ed)
	return saida


## O papel ESCRITO no .tres, lido do texto — distinto do papel resolvido.
##
## Esta e a mesma distincao que me fez errar hoje: chave ausente em `.tres` quer
## dizer VALOR PADRAO, e nao valor faltando (EnemyData.gd:46 declara "comum"), e
## o Godot omite do arquivo tudo que e igual ao padrao.
func _papel_escrito(ed: EnemyData) -> String:
	var caminho := ed.resource_path
	if caminho == "":
		return ""
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null:
		return ""
	var aspas := char(34)
	while not f.eof_reached():
		var linha := f.get_line().strip_edges()
		if not linha.begins_with("papel"):
			continue
		var partes := linha.split("=", true, 1)
		if partes.size() == 2:
			return partes[1].strip_edges().trim_prefix(aspas).trim_suffix(aspas)
	return ""


func _fichas() -> Array[EnemyData]:
	var saida: Array[EnemyData] = []
	for arquivo: String in DirAccess.get_files_at(PASTA):
		if not arquivo.ends_with(".tres"):
			continue
		var ed := load(PASTA + "/" + arquivo) as EnemyData
		if ed != null:
			saida.append(ed)
	return saida


## A TABELA DE FAIXAS SAI DO ARQUIVO DO GIRD, em tempo de execucao.
func _faixas_lidas_do_arquivo() -> Dictionary:
	var f := FileAccess.open(FONTE_DAS_FAIXAS, FileAccess.READ)
	if f == null:
		return {}
	var aspas := char(34)
	var dentro := false
	var saida := {}
	while not f.eof_reached():
		var linha := f.get_line().strip_edges()
		if linha.begins_with("const FAIXAS"):
			dentro = true
			continue
		if not dentro:
			continue
		if linha.begins_with("}"):
			break
		var partes := linha.split(":", true, 1)
		if partes.size() != 2:
			continue
		var chave := partes[0].strip_edges().trim_prefix(aspas).trim_suffix(aspas)
		var corpo := partes[1].strip_edges().trim_prefix("[")
		var valores := corpo.split("]")[0].split(",")
		if valores.size() != 2:
			continue
		saida[chave] = [int(valores[0]), int(valores[1])]
	return saida
