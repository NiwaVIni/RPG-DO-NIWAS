extends SceneTree

## O COLOSSO QUE DOMINA: qual ficha o criterio de dominio pede, e em que ordem.
##
##   godot --headless --path . --script res://tools/PropoeColossoQueDomina.gd
##
## Decisao da cliente em 03/11/2026: ela recusou a "parede que nao bate" e
## escolheu DOMINAR, pelo criterio da `MedeDominioDoMiniChefe` — vida >= 1,5x a
## mediana da multidao E >= mediana em 2 de 3 entre atk, def e mdf.
##
## ## A ORDEM IMPORTA E NAO E A OBVIA
##
## 1. atk/def/mdf primeiro, porque `passa` usa def e mdf;
## 2. mhp depois, porque ela sai de `12 x passa`;
## 3. exp POR ULTIMO, porque `exp_de` chama `esforco` (que usa mhp) e `ameaca`
##    (que usa `max(atk, mat)`). Calcular a exp antes do ataque da o numero de
##    outra ficha.
##
## ## E QUAL SEGUNDO EIXO, medido em vez de escolhido por gosto
##
## O criterio pede 2 de 3. O atk e obrigatorio: foi a reclamacao da cliente. O
## segundo eixo e `def` ou `mdf`, e os dois NAO sao equivalentes:
##
##   `passa` = max(atk_ref - def*0,6 , mat_ref - mdf*0,6)
##
## Ela pega o MAIOR dos dois caminhos, porque o grupo escolhe com o que bater.
## Entao subir a guarda que JA era a mais forte nao muda nada no quanto passa —
## so subir a guarda do caminho que esta sendo usado tem efeito. A ferramenta
## mede os dois e diz qual.
const ID := "Colosso_Comum"
const NIVEL := 22
const GOLPES_DO_PAPEL := 12
const MEDIANA := {"vida": 270.0, "atk": 86.0, "def": 38.0, "mdf": 34.0}


func _init() -> void:
	var ed := load("res://data/enemies/%s.tres" % ID) as EnemyData
	if ed == null:
		push_error("ficha nao abriu")
		quit(1)
		return
	print("== %s, nivel %d ==" % [ed.enemy_name, NIVEL])
	print("mediana da multidao de cidadela_cinza: vida %.0f atk %.0f def %.0f mdf %.0f" % [
		MEDIANA["vida"], MEDIANA["atk"], MEDIANA["def"], MEDIANA["mdf"]])
	print("curvas no nivel %d: atk_ref %.1f | mat_ref %.1f | def_ref %.1f\n" % [
		NIVEL, Bestiario.atk_ref(NIVEL), Bestiario.mat_ref(NIVEL),
		Bestiario.def_ref(NIVEL)])

	## QUAL SEGUNDO EIXO TEM EFEITO: mede os dois antes de escolher.
	print("-- o segundo eixo, medido --")
	for eixo: String in ["def", "mdf"]:
		var t := ed.duplicate() as EnemyData
		t.level = NIVEL
		t.set(eixo, MEDIANA[eixo])
		print("  subindo %s de %.0f para %.0f: passa %.1f -> %.1f (%s)" % [
			eixo, ed.get(eixo), MEDIANA[eixo], Bestiario.passa(_so_nivel(ed)),
			Bestiario.passa(t),
			"MUDA o quanto passa" if abs(Bestiario.passa(t)
				- Bestiario.passa(_so_nivel(ed))) > 0.05 else "NAO muda nada"])

	## A FICHA FINAL, na ordem declarada.
	var p := ed.duplicate() as EnemyData
	p.level = NIVEL
	p.atk = MEDIANA["atk"]
	p.mdf = MEDIANA["mdf"]
	var passa := Bestiario.passa(p)
	p.mhp = ceil(float(GOLPES_DO_PAPEL) * passa)
	p.exp_reward = Bestiario.exp_de(p)

	print("\n-- a ficha proposta --")
	print("  atk %.0f -> %.0f  (mediana da multidao, exatamente)" % [ed.atk, p.atk])
	print("  mdf %.0f -> %.0f  (mediana, e e o eixo que muda o `passa`)" % [ed.mdf, p.mdf])
	print("  mhp %.0f -> %.0f  (%d golpes x passa %.1f)" % [
		ed.mhp, p.mhp, GOLPES_DO_PAPEL, passa])
	print("  exp %d -> %d  (`exp_de` da ficha final, POR ULTIMO)" % [
		ed.exp_reward, p.exp_reward])
	print("  nao mexo: def %.0f, mat %.0f, agi %.0f" % [p.def, p.mat, p.agi])

	print("\n-- o veredito do criterio --")
	var passou := 0
	for campo: String in ["atk", "def", "mdf"]:
		var v: float = p.get(campo)
		var r: float = MEDIANA[campo]
		if v >= r:
			passou += 1
		print("  %-4s %6.1f / %6.1f  %s%s" % [campo, v, r,
			"ok" if v >= r else "abaixo",
			"  <-- NA FRONTEIRA, igual a mediana" if is_equal_approx(v, r) else ""])
	var razao: float = p.mhp / MEDIANA["vida"]
	print("  vida %.0f / %.0f = x%.2f %s" % [p.mhp, MEDIANA["vida"], razao,
		"ok (pede 1,5x)" if razao >= 1.5 else "ABAIXO de 1,5x"])
	print("  -> %d de 3 em atk/def/mdf | VEREDITO: %s" % [passou,
		"DOMINA" if (razao >= 1.5 and passou >= 2) else "NAO DOMINA"])
	print("  golpes para cair: %d (faixa de mini_chefe: 12..30)" % [
		Bestiario.golpes_para_cair(p)])
	print("  moedas: %d -> %d" % [Economia.moedas_de(ed), Economia.moedas_de(p)])
	quit()


func _so_nivel(ed: EnemyData) -> EnemyData:
	var t := ed.duplicate() as EnemyData
	t.level = NIVEL
	return t
