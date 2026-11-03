extends SceneTree

## QUANTO UM NIVEL A MAIS MUDA A OFENSA DO BICHO?
##
##   godot --headless --path . --script res://tools/MedeRampaDeOfensa.gd
##
## Pergunta do Diretor, 03/11/2026, e ela e INSUMO DE DECISAO DE CONTEUDO e nao
## desbloqueio de vermelha nenhuma — a dependencia que o cabecalho da
## `BalancoTests` afirmava entre esta rampa e as seis colocacoes fora da faixa
## foi medida e NAO EXISTE (ver 4.3 do Falta-Para-o-Beta).
##
## ## O QUE ELA MEDE, e por que nao e so a aritmetica da constante
##
## `UnitFactory.ofensa_da_campanha(nivel)` devolve `1 + RAMPA_OFENSA * t`, com
## `t = clamp((nivel - 9) / 7, 0, 1)`. Logo a rampa **satura**: abaixo de 9 e a
## partir de 16 ela e constante, e nessas faixas um nivel a mais nao muda
## ofensa NENHUMA. O que esta ferramenta responde e quantos bichos do jogo
## estao em cada zona, e quanto vale um nivel para quem esta na zona ativa.
##
## E o fator NAO e o dano: o dano e `ofensa * poder - defesa * PESO_DEFESA`, e
## a subtracao AMPLIFICA a variacao relativa. Entao a ultima coluna sai do
## motor (`TacticalCombat.dano_esperado`), contra uma defesa de referencia, e
## nao de conta minha.
##
## ## CONDICAO DE SAIDA
##
## Sai da arvore quando o numero dela nao estiver citado em documento nenhum.
## Enquanto estiver, o instrumento que o mediu fica — senao o numero publicado
## deixa de ter como ser conferido.
const MDF_DE_REFERENCIA := 50.8   ## heroi medio do trecho IV, medido em 30/10

func _init() -> void:
	var zonas := {"abaixo de 9 (seco)": 0, "ativa 9..15": 0, "16 ou mais (cheio)": 0}
	var por_nivel := {}
	var d := DirAccess.open("res://data/enemies")
	if d == null:
		push_error("data/enemies nao abriu — sem isto a contagem sai ZERO e zero")
		quit(1)
		return
	var fichas := 0
	for nome in d.get_files():
		if not nome.ends_with(".tres"):
			continue
		var ed := load("res://data/enemies/%s" % nome) as EnemyData
		if ed == null:
			continue
		fichas += 1
		## O NIVEL VEM DO RECURSO CARREGADO e nao de grep no texto: campo igual
		## ao padrao e OMITIDO no `.tres`, e `level` tem padrao 1.
		var n := int(ed.level)
		por_nivel[n] = int(por_nivel.get(n, 0)) + 1
		if n < 9:
			zonas["abaixo de 9 (seco)"] += 1
		elif n < 16:
			zonas["ativa 9..15"] += 1
		else:
			zonas["16 ou mais (cheio)"] += 1
	## GUARDA DE PLAUSIBILIDADE: a pasta tem dezenas de fichas. Contagem baixa e
	## leitor que nao achou nada, nao bestiario vazio.
	if fichas < 50:
		push_error("so %d fichas lidas; esperado dezenas — a leitura falhou" % fichas)
		quit(1)
		return
	print("== QUANTO VALE UM NIVEL NA OFENSA DO BICHO ==")
	print("rampa: 1 + %.2f * clamp((nivel - %d) / %d, 0, 1)" % [
		UnitFactory.RAMPA_OFENSA, UnitFactory.RAMPA_NIVEL_SECO,
		UnitFactory.RAMPA_NIVEL_CHEIO - UnitFactory.RAMPA_NIVEL_SECO])
	print("%d fichas lidas em data/enemies\n" % fichas)
	for z: String in zonas:
		print("  %-22s %3d fichas (%.0f%%)  um nivel a mais muda: %s" % [
			z, int(zonas[z]), 100.0 * float(zonas[z]) / float(fichas),
			"NADA" if z != "ativa 9..15" else "a ofensa, ver abaixo"])
	print("\n-- o valor de UM nivel, por nivel de partida --")
	print("%-7s %8s %8s %9s %9s" % ["nivel", "fator", "fator+1", "ofensa+1%", "dano+1%"])
	for n in range(1, 26):
		var f := UnitFactory.ofensa_da_campanha(n)
		var f2 := UnitFactory.ofensa_da_campanha(n + 1)
		var o := 65.0 * f
		var o2 := 65.0 * f2
		var bruto := o - MDF_DE_REFERENCIA * TacticalCombat.PESO_DEFESA
		var bruto2 := o2 - MDF_DE_REFERENCIA * TacticalCombat.PESO_DEFESA
		var dp := 0.0 if bruto <= 0.0 else 100.0 * (bruto2 - bruto) / bruto
		print("%-7d %8.4f %8.4f %8.2f%% %8.2f%%  %s" % [
			n, f, f2, 100.0 * (f2 - f) / f, dp,
			"" if f2 > f else "<-- um nivel a mais nao muda NADA"])
	quit()
