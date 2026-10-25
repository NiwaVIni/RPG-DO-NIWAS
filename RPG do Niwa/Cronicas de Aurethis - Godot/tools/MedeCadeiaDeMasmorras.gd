extends SceneTree

## QUANDO O GRUPO SUPERA UMA MASMORRA E VAI PARA A SEGUINTE, ELA RECUPERA A
## DIFICULDADE — OU ELE CHEGA POR CIMA?
##
##   godot --headless --path . --script res://tools/MedeCadeiaDeMasmorras.gd
##
## Seis descidas na mesma masmorra não são a campanha: são moer um lugar só.
## `santuario_raizes` declara grupo [13, 16] e o bando começa em 13, então ela
## ficar fácil na quarta volta pode ser **o projeto funcionando** — a faixa diz
## para ir embora. A curva da bolsa aceita essa leitura e a leitura oposta ("a
## economia virou enfeite"), e só a cadeia separa as duas.
##
## Aqui o grupo desce A até **vencer 6 de 6** — critério escolhido ANTES de
## olhar, e o menos ambíguo que existe: nenhuma derrota —, troca para B **no
## nível a que chegou**, e leva bolsa, desgaste e nível junto.
##
## ## O número que decide se a comparação vale: o NÍVEL DA TRANSIÇÃO
##
## A comparação é "vitórias na primeira descida de B contra as da primeira de
## A". Isso só é maçã com maçã se ele entrar em B no **pé** da faixa de B, como
## entrou no pé da de A. A é [13, 16] e B é [16, 19]: entrando em 16, pé contra
## pé. Entrando em 17 ou 18, ele está no meio da faixa nova, e B parecer fácil
## não quer dizer nada — quer dizer que a medida moeu A além do necessário,
## porque o jogador de verdade teria ido embora antes.

const DESCIDA := preload("res://tools/MedeDescidaReal.gd")

const MASMORRA_A := "santuario_raizes"
const MASMORRA_B := "necropole_areias"
const SEMENTES := [11, 23, 37]
## Teto de voltas em A, para a corrida não ficar presa se o 6 de 6 nunca vier.
const VOLTAS_MAXIMAS := 8
const DESCIDAS_EM_B := 3


func _init() -> void:
	var grupo: Array = DESCIDA.COM_REGER
	print("== CADEIA DE DUAS MASMORRAS ==")
	print("A = %s (grupo %s) -> B = %s (grupo %s)" % [
		MASMORRA_A, Escalonamento.faixa_do_grupo(MASMORRA_A),
		MASMORRA_B, Escalonamento.faixa_do_grupo(MASMORRA_B)])
	print("criterio de 'superou': 6 vitorias de 6, escolhido antes de olhar")
	print("grupo %s, nivel inicial %d, %d sementes\n" % [
		grupo, DESCIDA.NIVEL, SEMENTES.size()])

	var niveis: Array[int] = []
	var voltas: Array[int] = []
	var bolsas: Array[int] = []
	var primeira_de_a: Array[int] = []
	var primeira_de_b: Array[int] = []
	var curva_b: Array = []
	for i in DESCIDAS_EM_B:
		curva_b.append({"vit": 0, "entrou": 0, "noite": 0})

	for semente: int in SEMENTES:
		var l := PartyLoadout.sugestao()
		l.nivel = DESCIDA.NIVEL
		l.ordem.assign(grupo)
		l.mundo.descansar()

		## --- A, até superar ---
		var grupos_a := _grupos(MASMORRA_A)
		var volta := 0
		while volta < VOLTAS_MAXIMAS:
			var r := _uma_descida(l, grupo, grupos_a, semente + volta * 101)
			if volta == 0:
				primeira_de_a.append(int(r["vit"]))
			volta += 1
			if int(r["vit"]) >= DESCIDA.LUTAS:
				break
		niveis.append(l.nivel)
		voltas.append(volta)
		bolsas.append(l.mundo.moedas)
		print("  semente %d: superou A na volta %d, nivel %d, bolsa %d" % [
			semente, volta, l.nivel, l.mundo.moedas])

		## --- B, três descidas, com tudo atravessando ---
		var grupos_b := _grupos(MASMORRA_B)
		for d in DESCIDAS_EM_B:
			var r2 := _uma_descida(l, grupo, grupos_b, semente + 7000 + d * 101)
			if d == 0:
				primeira_de_b.append(int(r2["vit"]))
			var acc: Dictionary = curva_b[d]
			acc["vit"] = int(acc["vit"]) + int(r2["vit"])
			acc["entrou"] = int(acc["entrou"]) + int(r2["entrou"])
			acc["noite"] = int(acc["noite"]) + int(r2["noite"])

	var n := float(SEMENTES.size())
	print("\nTRANSICAO: nivel %s, na volta %s, com bolsa %s" % [niveis, voltas, bolsas])
	print("  faixa de B e %s — pe da faixa seria %d" % [
		Escalonamento.faixa_do_grupo(MASMORRA_B),
		int(Escalonamento.faixa_do_grupo(MASMORRA_B)[0])])
	print("\n%-10s %7s %7s %7s %7s" % ["em B", "vit", "entrou", "noite", "sobrou"])
	for d in DESCIDAS_EM_B:
		var acc: Dictionary = curva_b[d]
		print("descida %-2d %7.1f %7d %7d %7d" % [
			d + 1, float(acc["vit"]) / n, int(roundf(float(acc["entrou"]) / n)),
			int(roundf(float(acc["noite"]) / n)),
			int(roundf((float(acc["entrou"]) - float(acc["noite"])) / n))])
	print("\nprimeira descida: A deu %s vitorias, B deu %s" % [primeira_de_a, primeira_de_b])
	quit(0)


## Uma descida de seis lutas; devolve vitórias, o que entrou e o que a noite
## custou. Tudo atravessa no `l`: bolsa, desgaste e nível.
func _uma_descida(l: PartyLoadout, grupo: Array, grupos: Array, semente: int) -> Dictionary:
	var antes := l.mundo.moedas
	var vitorias := 0
	for luta in range(DESCIDA.LUTAS):
		var b := TacticsBattle.new(semente + luta * 7)
		var aliados: Array[TacticalUnit] = []
		for quem: String in grupo:
			aliados.append(l.unidade(quem))
		var inimigos: Array[TacticalUnit] = []
		var deste: Array = grupos[luta % grupos.size()] if not grupos.is_empty() else []
		for id: String in deste:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed != null:
				inimigos.append(UnitFactory.do_inimigo(ed))
		b.iniciar("vaelthar", aliados, inimigos)
		_rodar_batalha(b)
		if b.vivos(b.inimigos).is_empty():
			vitorias += 1
			l.receber_espolio(b.espolio_da_vitoria(), grupo)
		l.mundo.guardar_desgaste(b.aliados)
	var entrou := l.mundo.moedas - antes
	var noite := Descanso.descansar(l.mundo)
	return {"vit": vitorias, "entrou": entrou, "noite": noite}


func _grupos(masmorra: String) -> Array:
	var fora: Array = []
	for b: Variant in Vilas.bichos(masmorra):
		var d := b as Dictionary
		var g: Array = d.get("grupo", [d.get("bicho", "")])
		if not g.is_empty():
			fora.append(g)
	return fora


func _rodar_batalha(b: TacticsBattle) -> void:
	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			continue
		var plano := TacticsAI.decidir(b, u)
		if plano != null:
			if plano.destino != u.cell:
				b.mover_para(plano.destino)
			if plano.acao == "habilidade" and plano.habilidade != null:
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				b.atacar(plano.alvo)
		b.avancar_turno()
