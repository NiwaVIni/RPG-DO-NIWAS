extends SceneTree

## AS DUAS LUTAS DA DEMO: a primeira do jogo e a que fecha o Capitulo I.
##
##   godot --headless --path . --script res://tools/MedeAberturaDoCapitulo.gd
##   godot --headless --path . --script res://tools/MedeAberturaDoCapitulo.gd -- --n 50
##
## Pedido do Diretor em 23/12/2026. A demo vai do inicio ate o fim do Capitulo I,
## e nenhuma das duas lutas foi medida com o grupo que o jogador REALMENTE tem.
##
## ## O caminho e o de verdade, e isso e o ponto
##
## O grupo sai de `PartyLoadout.sugestao()` e cada heroi de `l.unidade(nome)`,
## que e o mesmo caminho da cena: rede de progressao, arma, vestes e desgaste
## guardado. **Nao se poe `hp` a mao em lugar nenhum** — a bancada que fazia
## isso media o proprio chute, e esta casa ja pagou por isso.
##
## O piso e NIVEL 8 porque o jogador pode chegar a placa sem ter lutado nenhuma
## vez. O nivel 9 vai junto para dizer quanto UMA leva de experiencia muda.
##
## ## O que estes numeros NAO sao
##
## A IA joga os dois lados. Ela gasta MP pior que gente e nao recua. Entao a
## taxa de vitoria daqui e **piso para o jogador humano**, nao previsao: serve
## para comparar candidatos entre si e para dizer "isto e passavel", nunca para
## dizer "o jogador vai ganhar 87% das vezes".
##
## E a margem vai impressa ao lado de cada taxa. Taxa sem n e sem margem nao
## distingue 80% de 92%, que e exatamente a decisao que este despacho pede.

const ORDEM := ["Lucca", "Lu", "Thauan", "Alan", "Gabideus"]
const CAMPO := "passo"
const NIVEIS := [8, 9]

## Os candidatos, com os ids das fichas que JA EXISTEM. Nenhuma ficha nova,
## nenhum atributo de bicho tocado — foi o limite do despacho.
const CANDIDATOS := [
	{"rotulo": "A  primeira do jogo", "alvo": ">= 98%", "bichos": ["Eco_Comum", "Eco_Comum", "Eco_Comum"]},
	{"rotulo": "B1 Colosso sozinho", "alvo": "80-92%", "bichos": ["Colosso_Elite"]},
	{"rotulo": "B2 Colosso + 2 Ecos", "alvo": "80-92%", "bichos": ["Colosso_Elite", "Eco_Comum", "Eco_Comum"]},
	{"rotulo": "B3 Guardiao + 3 Ecos", "alvo": "80-92%", "bichos": ["Guardiao_de_Pedra_Comum", "Eco_Comum", "Eco_Comum", "Eco_Comum"]},
	## OS TRES DO DESPACHO VENCERAM 100% com n=200. A escolta deles e de NIVEL 5
	## (`Eco_Comum`, 110 de vida) contra um grupo de nivel 8: morre antes de
	## agir e so alonga a luta. Estes quatro trocam a escolta por fichas de
	## NIVEL 12 que ja existem — nenhuma ficha nova, nenhum atributo tocado.
	{"rotulo": "C1 Colosso + 2 EcoElite", "alvo": "80-92%", "bichos": ["Colosso_Elite", "Eco_Elite", "Eco_Elite"]},
	{"rotulo": "C2 Colosso + Fera + Eco", "alvo": "80-92%", "bichos": ["Colosso_Elite", "Fera_da_Mare_Elite", "Eco_Elite"]},
	{"rotulo": "C3 Colosso + Guard + Eco", "alvo": "80-92%", "bichos": ["Colosso_Elite", "Guardiao_de_Pedra_Elite", "Eco_Elite"]},
	{"rotulo": "C4 Colosso + 2 Feras", "alvo": "80-92%", "bichos": ["Colosso_Elite", "Fera_da_Mare_Elite", "Fera_da_Mare_Elite"]},
]

const LIMITE_DE_TURNOS := 400


func _init() -> void:
	var n := int(Snapshot.arg("--n", "30"))
	print("")
	print("=== AS DUAS LUTAS DA DEMO — campo '%s', grupo real, %d sorteios por celula ===" % [CAMPO, n])

	## GUARDA DE CENARIO: `TerrainMaps.obter` devolve um mapa padrao para id que
	## nao existe, **sem reclamar**. Medir no campo errado foi um erro caro aqui.
	var m: Dictionary = TerrainMaps.obter(CAMPO)
	if String(m.get("id", "")) != CAMPO:
		push_error("O campo '%s' nao resolveu — veio '%s'. NAO MEDI." % [CAMPO, m.get("id", "")])
		quit(1)
		return
	print("campo conferido: %s (%s)" % [m.get("id"), m.get("nome")])

	## GUARDA DE FICHA: id errado devolve null e o bicho sai da luta calado,
	## o que daria vitoria facil por ausencia de inimigo.
	for c: Dictionary in CANDIDATOS:
		for id: String in c["bichos"]:
			if load("res://data/enemies/%s.tres" % id) == null:
				push_error("Ficha '%s' nao carrega. NAO MEDI." % id)
				quit(1)
				return
	print("as %d fichas dos candidatos carregam" % _fichas_distintas())
	print("")

	for nivel: int in NIVEIS:
		print("--- NIVEL %d ---" % nivel)
		print("%-22s %8s %9s %7s %7s %7s %8s %6s" % [
			"candidato", "vitoria", "IC95%", "rod.med", "rod.p90", "quedas", "vida%", "seg"])
		for c: Dictionary in CANDIDATOS:
			_medir(c, nivel, n)
		print("")
	quit(0)


func _fichas_distintas() -> int:
	var vistos := {}
	for c: Dictionary in CANDIDATOS:
		for id: String in c["bichos"]:
			vistos[id] = true
	return vistos.size()


func _medir(c: Dictionary, nivel: int, n: int) -> void:
	var t0 := Time.get_ticks_msec()
	var vitorias := 0
	var rodadas: Array[float] = []
	var quedas := 0
	var vida_fim := 0.0
	var inconclusas := 0

	for i in range(n):
		## Semente propria por sorteio E por candidato: duas celulas com a
		## mesma semente dariam sorteios correlacionados e margem mentirosa.
		var semente := 1000 + i * 17 + int(c["rotulo"].length()) * 31 + nivel * 7
		var l := PartyLoadout.sugestao()
		l.nivel = nivel
		l.ordem.assign(ORDEM)
		## Zero desgaste: quem chega a placa pode ter descansado na vila.
		l.mundo.descansar()

		var aliados: Array[TacticalUnit] = []
		for quem: String in ORDEM:
			aliados.append(l.unidade(quem))
		var inimigos: Array[TacticalUnit] = []
		for id: String in c["bichos"]:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			inimigos.append(UnitFactory.do_inimigo(ed))

		var b := TacticsBattle.new(semente)
		b.iniciar(CAMPO, aliados, inimigos)
		var acabou := _rodar(b)
		if not acabou:
			inconclusas += 1
			continue

		rodadas.append(float(b.rodada))
		if b.vivos(b.inimigos).is_empty():
			vitorias += 1
		var pote := 0.0
		var resta := 0.0
		for u: TacticalUnit in b.aliados:
			pote += u.max_hp
			resta += u.hp
			if not u.is_alive():
				quedas += 1
		vida_fim += resta / maxf(1.0, pote)

	var validas := rodadas.size()
	if validas == 0:
		print("%-22s   TODAS INCONCLUSAS (%d) — nenhum numero" % [c["rotulo"], inconclusas])
		return
	var taxa := float(vitorias) / float(validas)
	## INTERVALO DE WILSON, e nao "taxa mais ou menos raiz de p(1-p)/n".
	##
	## A formula simples DA ZERO quando a taxa e 0% ou 100% — e foi exatamente
	## o que o piloto desta bancada imprimiu: "100% +- 0,9%" com n=5, quando o
	## intervalo de verdade de 5 em 5 comeca perto de 48%. Margem que encolhe
	## justo onde a incerteza e maior e pior que margem nenhuma: ela convida a
	## decidir. Wilson nao colapsa na ponta e e assimetrico, que e o certo aqui.
	var z := 1.96
	var nn := float(validas)
	var centro := (taxa + z * z / (2.0 * nn)) / (1.0 + z * z / nn)
	var meio := (z / (1.0 + z * z / nn)) * sqrt(taxa * (1.0 - taxa) / nn + z * z / (4.0 * nn * nn))
	var lo := maxf(0.0, centro - meio) * 100.0
	var hi := minf(1.0, centro + meio) * 100.0
	rodadas.sort()
	var med := rodadas[int(validas / 2)]
	var p90 := rodadas[mini(validas - 1, int(ceil(validas * 0.9)) - 1)]
	print("%-22s %7.0f%% %8s %7.1f %7.1f %7.2f %7.0f%% %6.1f%s" % [
		c["rotulo"], taxa * 100.0, "%.0f-%.0f" % [lo, hi], med, p90,
		float(quedas) / float(validas), vida_fim / float(validas) * 100.0,
		float(Time.get_ticks_msec() - t0) / 1000.0,
		"" if inconclusas == 0 else "  (%d inconclusas)" % inconclusas])


## Devolve FALSO se a luta nao terminou dentro do limite: luta que nao fecha
## nao entra na conta. Contar `rodada` de uma luta truncada enfiaria o limite
## na mediana e faria uma luta travada parecer uma luta longa.
func _rodar(b: TacticsBattle) -> bool:
	var limite := LIMITE_DE_TURNOS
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
	return b.fase == TacticsBattle.Fase.FIM
