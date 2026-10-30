extends SceneTree

## O MINI-CHEFE DOMINA A REGIÃO EM QUE ESTÁ, OU SÓ O RÓTULO ESTÁ ERRADO?
##
##   godot --headless --path . --script res://tools/MedeDominioDoMiniChefe.gd
##
## Pergunta do Diretor, 27/10/2026, e ela decide o que fazer com seis colocações
## abaixo do piso da faixa. O caminho fácil — subir o `level` até caber — está
## RECUSADO e o motivo está medido: a ficha do inimigo sai INTEIRA e absoluta do
## `.tres` (`UnitFactory:564-589`), e o `level` entra em duas coisas só, o rótulo
## e `ofensa_da_campanha(u.level)`, que multiplica atk e mat. Subir o nível
## trocaria o rótulo, apagaria a vermelha e levantaria a ofensa — deixando vida,
## def, mdf, agi e sorte onde estão. Seria o nome da regra deixando de ser a
## regra.
##
## Então a pergunta certa é sobre a FICHA, e não sobre o número do rótulo.
##
## ## O CRITÉRIO, ESCRITO ANTES DE QUALQUER FICHA SER OLHADA
##
##   (1) vida >= `VEZES_A_VIDA` x a MEDIANA da vida dos bichos comuns colocados
##       naquela região; E
##   (2) >= a mediana dos comuns em pelo menos DOIS de três: atk, def, mdf.
##
## A vida tem barra própria porque é ela que faz a luta durar: teto de trecho
## que morre no mesmo número de turnos que um bicho comum não é teto. 1,5x é
## modesto de propósito — não se exige 3x de chefe, exige-se "claramente acima
## da multidão", porque a conta é para MEDIR e não para redesenhar o mundo do
## cliente.
##
## Dois de três, e não três de quatro como eu havia escrito primeiro: a (1) já
## garante vida acima da mediana, então incluir vida na segunda lista fazia o
## comentário dizer quatro enquanto o código decidia sobre três. Dois de três
## deixa passar o desenho legítimo de lento-e-duro ou frágil-e-rápido, e não
## deixa passar vidraça que morre no primeiro golpe.
##
## A mediana é sobre a MULTIDÃO QUE O JOGADOR ENCONTRA ALI — os ids que
## `Escalonamento.lista_de_combate` devolve nos encontros daquela região, sem
## chefe e sem mini-chefe —, e não sobre o bestiário inteiro.
##
## Colocado em mais de uma região: exige-se domínio em TODAS, e a mais fraca
## decide. "Domina numa e é lixo na outra" é o mesmo defeito de outro ângulo.
##
## ## OS DOIS CONTROLES, e eles são o que dá sentido ao resultado
##
## O falsificador que eu havia escrito — "se os sete caírem do mesmo lado, o
## critério não separou nada" — está ERRADO e o Diretor o recusou: os sete
## Ancestrais são uma família, desenhada junta, e resultado uniforme numa
## população homogênea é o esperado. Jogar fora o resultado por ele ser uniforme
## seria jogar fora a notícia.
##
## O que mede os dentes de um critério é ele dar respostas DIFERENTES para casos
## obviamente diferentes. Então o mesmo critério, sem um número mudado, roda em:
##
##   CONTROLE A — os bichos `comum` da própria região. Espera-se que NENHUM
##     passe: a mediana não domina a si mesma. Se algum passar, a régua está
##     solta e o resultado dos sete não vale nada;
##   CONTROLE B — as quatro colocações isentas que estão ACIMA da faixa, que é
##     o direito declarado do papel. Espera-se que as quatro PASSEM.
##
## As duas expectativas estão escritas aqui antes da corrida. Qualquer coisa
## diferente delas é notícia sobre a RÉGUA antes de ser notícia sobre o conteúdo.

const PASTA := "res://data/enemies/%s.tres"
const VEZES_A_VIDA := 1.5
const DE_TRES := 2


func _initialize() -> void:
	print("== O MINI-CHEFE DOMINA? ==")
	print("criterio: vida >= %.1fx a mediana dos comuns, E >= mediana em %d de 3"
		% [VEZES_A_VIDA, DE_TRES])
	print("(atk, def, mdf). Escrito antes de olhar ficha nenhuma.\n")

	## AS DUAS POPULACOES, POR EXTENSO E NA SAIDA (Diretor, 27/10/2026).
	##
	## Duas populacoes com o mesmo nome foi como o erro do controle nasceu —
	## eu chamei de "comuns" um grupo que tinha tanque dentro. A defesa nao e
	## comentario, e imprimir as duas listas no mesmo lugar em que o numero sai,
	## para quem le a tabela poder conferir de que ela e feita.
	##
	##   MEDIANA  = a MULTIDAO inteira que o jogador encontra ali: comum,
	##              magico, tanque e rapido, sem chefe e sem mini-chefe. O
	##              tanque faz parte do que o jogador enfrenta.
	##   CONTROLE = `papel == "comum"` ESTRITO, que e um subconjunto dela.
	var medianas := {}
	for regiao: String in MundoMapa.REGIOES:
		var m := _mediana_dos_comuns(regiao)
		if not m.is_empty():
			medianas[regiao] = m
	print("--- AS DUAS POPULACOES, por regiao ---")
	for regiao2: String in medianas:
		print("  %s" % regiao2)
		print("    MULTIDAO (base da mediana, %d): %s"
			% [(medianas[regiao2]["quem"] as Array).size(), medianas[regiao2]["quem"]])
		print("    CONTROLE (papel comum, %d)    : %s"
			% [(medianas[regiao2]["comuns"] as Array).size(), medianas[regiao2]["comuns"]])
		print("    mediana: vida %.0f atk %.0f def %.0f mdf %.0f" % [
			medianas[regiao2]["mhp"], medianas[regiao2]["atk"],
			medianas[regiao2]["def"], medianas[regiao2]["mdf"]])
	print("")

	print("--- OS SETE ANCESTRAIS, por colocacao ---")
	print("%-28s %-18s %7s %7s %7s %7s  %s" % [
		"bicho", "regiao", "vida", "atk", "def", "mdf", "veredito"])
	var ancestrais := {}
	for regiao: String in medianas:
		for id: String in _colocados(regiao):
			var ed := load(PASTA % id) as EnemyData
			if ed == null or not ed.enemy_name.contains("Ancestral"):
				continue
			var r := _julgar(ed, medianas[regiao])
			_imprimir(ed, regiao, medianas[regiao], r)
			if not ancestrais.has(id):
				ancestrais[id] = true
			if not bool(r["domina"]):
				ancestrais[id] = false

	var dominam := 0
	for id: String in ancestrais:
		if bool(ancestrais[id]):
			dominam += 1
	print("\nANCESTRAIS QUE DOMINAM EM TODAS AS COLOCACOES: %d de %d"
		% [dominam, (ancestrais as Dictionary).size()])

	## CONTROLE A — A MULTIDAO INTEIRA, COM O RESULTADO SEPARADO POR PAPEL.
	##
	## A primeira versao julgava "tudo que nao e chefe" e chamava de comuns: o
	## `Dorso_de_Gesso` passou e era TANQUE, vida alta por desenho. A segunda
	## restringiu a `papel == "comum"` estrito e ficou com CINCO membros no
	## mundo todo — e ZERO no observatorio, que e controle que nao cobre o lugar
	## onde mais se precisa dele.
	##
	## Esta julga TODOS e separa por papel. "Nenhum comum passa" continua
	## conferivel, "tanque passa" vira numero esperado em vez de surpresa, e a
	## regiao sem comum deixa de ser ponto cego. As tres barras nao se tocam.
	print("")
	print("--- CONTROLE A: a multidao inteira, por papel ---")
	print("%-10s %8s %8s   %s" % ["papel", "julgados", "passaram", "quem passou"])
	var por_papel := {}
	for regiao9: String in medianas:
		for id9: String in _colocados(regiao9):
			var ed9 := load(PASTA % id9) as EnemyData
			if ed9 == null:
				continue
			var papel := Bestiario.papel_de(ed9)
			if papel in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
				continue
			if not por_papel.has(papel):
				por_papel[papel] = {"n": 0, "passou": 0, "quem": []}
			por_papel[papel]["n"] = int(por_papel[papel]["n"]) + 1
			if bool(_julgar(ed9, medianas[regiao9])["domina"]):
				por_papel[papel]["passou"] = int(por_papel[papel]["passou"]) + 1
				(por_papel[papel]["quem"] as Array).append("%s/%s" % [regiao9, id9])
	var comuns_que_passam: Array = []
	for papel2: String in por_papel:
		print("%-10s %8d %8d   %s" % [papel2, int(por_papel[papel2]["n"]),
			int(por_papel[papel2]["passou"]), por_papel[papel2]["quem"]])
		if papel2 == "comum":
			comuns_que_passam = por_papel[papel2]["quem"]
	print("esperado: NENHUM comum passa. %s" % ("CONFERE" if comuns_que_passam.is_empty()
		else "A REGUA ESTA SOLTA — o resultado dos seis nao vale"))
	print("tanque passando e ESPERADO: vida alta e o desenho do papel. Por isso o")
	print("criterio nao separa mini-chefe de TANQUE — limite do instrumento, dito.")

	print("\n--- CONTROLE B: as isentas ACIMA da faixa (espera-se que PASSEM) ---")
	print("%-28s %-18s %7s %7s %7s %7s  %s" % [
		"bicho", "regiao", "vida", "atk", "def", "mdf", "veredito"])
	var acima_passaram := 0
	var acima_total := 0
	for regiao3: String in medianas:
		var faixa := Escalonamento.faixa_dos_bichos(regiao3)
		if faixa.size() < 2:
			continue
		for id3: String in _colocados(regiao3):
			var ed3 := load(PASTA % id3) as EnemyData
			if ed3 == null or ed3.enemy_name.contains("Ancestral"):
				continue
			if not (Bestiario.papel_de(ed3) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]):
				continue
			if ed3.level <= int(faixa[1]):
				continue
			acima_total += 1
			var r3 := _julgar(ed3, medianas[regiao3])
			_imprimir(ed3, regiao3, medianas[regiao3], r3)
			if bool(r3["domina"]):
				acima_passaram += 1
	print("acima da faixa: %d; que PASSARAM: %d" % [acima_total, acima_passaram])
	print("esperado: todas. %s" % ("CONFERE" if acima_passaram == acima_total
		else "NAO CONFERE — notícia sobre a regua antes do conteudo"))

	## ## PARA QUAL TRECHO CADA UM FOI FICHADO? (Diretor, 27/10/2026)
	##
	## "Domina onde esta" responde se ha defeito; nao responde QUAL. Rodando o
	## mesmo criterio, sem um numero mudado, contra as medianas das OUTRAS
	## regioes, "o Geleiforme falha na vida" vira "o Geleiforme passa ate o
	## trecho tal" — e ai o conserto deixa de ser planilha e vira desenho.
	print("
--- EM QUE TRECHO CADA UM AINDA DOMINARIA ---")
	print("%-28s %-18s %s" % ["bicho", "colocado em", "domina ate o trecho"])
	for id: String in ancestrais:
		var ed := load(PASTA % id) as EnemyData
		if ed == null:
			continue
		var onde: Array[String] = []
		var melhor := -1
		var melhor_regiao := ""
		for regiao: String in medianas:
			if _colocados(regiao).has(id):
				onde.append(regiao)
			if not bool(_julgar(ed, medianas[regiao])["domina"]):
				continue
			var t := int((Escalonamento.POR_REGIAO.get(regiao, {}) as Dictionary).get("trecho", 0))
			if t > melhor:
				melhor = t
				melhor_regiao = regiao
		print("%-28s %-18s %s" % [ed.enemy_name, ", ".join(onde),
			"NENHUM" if melhor < 0 else "%d (%s)" % [melhor, melhor_regiao]])

	## ## A FICHA ORFA: ela aparece em ALGUM lugar?
	##
	## "Fora da medida" e "fora do jogo" sao coisas diferentes, e so a varredura
	## separa. Procura em TODO lugar de `Vilas`, e nao so nas regioes com faixa.
	print("
--- A FERA DA MARE ANCESTRAL APARECE EM ALGUM LUGAR? ---")
	var orfas: Array[String] = []
	for nome in DirAccess.open("res://data/enemies").get_files():
		if not nome.ends_with(".tres"):
			continue
		var alvo := nome.get_basename()
		var achou: Array[String] = []
		for lugar: String in Vilas.VILAS:
			for b: Variant in Vilas.bichos(lugar):
				var d := b as Dictionary
				if alvo in Escalonamento.lista_de_combate(d) \
						or String(d.get("bicho", "")) == alvo:
					if not achou.has(lugar):
						achou.append(lugar)
		if achou.is_empty():
			orfas.append(alvo)
		elif alvo.contains("Fera_da_Mare"):
			print("  %-28s aparece em: %s" % [alvo, achou])
	print("  FICHAS QUE NAO APARECEM EM LUGAR NENHUM: %d" % orfas.size())
	for o: String in orfas:
		print("    %s" % o)
	quit(0)


## O veredito e as contas, para a tabela poder mostrar o porque.
func _julgar(ed: EnemyData, med: Dictionary) -> Dictionary:
	var vida_ok := ed.mhp >= VEZES_A_VIDA * float(med["mhp"])
	var quantos := 0
	if ed.atk >= float(med["atk"]):
		quantos += 1
	if ed.def >= float(med["def"]):
		quantos += 1
	if ed.mdf >= float(med["mdf"]):
		quantos += 1
	return {"domina": vida_ok and quantos >= DE_TRES,
		"vida_ok": vida_ok, "quantos": quantos}


func _imprimir(ed: EnemyData, regiao: String, med: Dictionary, r: Dictionary) -> void:
	print("%-28s %-18s %7s %7s %7s %7s  %s" % [
		ed.enemy_name, regiao,
		"%.0f/%.0f" % [ed.mhp, float(med["mhp"])],
		"%.0f/%.0f" % [ed.atk, float(med["atk"])],
		"%.0f/%.0f" % [ed.def, float(med["def"])],
		"%.0f/%.0f" % [ed.mdf, float(med["mdf"])],
		"DOMINA" if bool(r["domina"]) else "nao (%s, %d de 3)" % [
			"vida ok" if bool(r["vida_ok"]) else "VIDA", int(r["quantos"])]])


## Os ids que aparecem em combate nesta regiao, sem repetir.
func _colocados(regiao: String) -> Array[String]:
	var saida: Array[String] = []
	for b: Variant in Vilas.bichos(regiao):
		for id: String in Escalonamento.lista_de_combate(b as Dictionary):
			if not saida.has(id):
				saida.append(id)
	return saida


## A mediana de vida, atk, def e mdf dos COMUNS colocados nesta regiao.
func _mediana_dos_comuns(regiao: String) -> Dictionary:
	var vidas: Array[float] = []
	var atks: Array[float] = []
	var defs: Array[float] = []
	var mdfs: Array[float] = []
	var quem: Array[String] = []
	var comuns: Array[String] = []
	for id: String in _colocados(regiao):
		var ed := load(PASTA % id) as EnemyData
		if ed == null:
			continue
		if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
			continue
		quem.append("%s(%s)" % [id, Bestiario.papel_de(ed)])
		if Bestiario.papel_de(ed) == "comum":
			comuns.append(id)
		vidas.append(ed.mhp)
		atks.append(ed.atk)
		defs.append(ed.def)
		mdfs.append(ed.mdf)
	if vidas.is_empty():
		return {}
	vidas.sort()
	atks.sort()
	defs.sort()
	mdfs.sort()
	return {"mhp": vidas[vidas.size() / 2], "atk": atks[atks.size() / 2],
		"def": defs[defs.size() / 2], "mdf": mdfs[mdfs.size() / 2],
		"quantos": vidas.size(), "quem": quem, "comuns": comuns}
