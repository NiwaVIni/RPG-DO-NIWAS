extends SceneTree

## PROPOSTA DE FICHA PARA UM NIVEL NOVO — calcula e NAO grava.
##
##   godot --headless --path . --script res://tools/PropoeFichaDoNivel.gd
##
## Pedido do Diretor em 03/11/2026, com uma promessa dele a cliente no meio: os
## numeros se mostram ANTES de gravar. Esta ferramenta nao escreve `.tres`
## nenhum; ela monta a ficha proposta numa COPIA EM MEMORIA e pergunta as
## proprias funcoes do `Bestiario` o que elas dizem dela.
##
## ## POR QUE CADA VALOR SAI DE UMA CURVA E NAO DE UM ALVO
##
## O jeito errado de fechar uma vermelha e escolher o numero que a faz calar —
## a ficha escrevendo o proprio gabarito. Entao aqui cada proposta sai da curva
## que a cobranca JA usa:
##
##   exp      <- `Bestiario.exp_de(ficha)`, que a cobranca compara ao `.tres`
##   agi      <- `Bestiario.agi_ref(nivel) * 0.9`, o piso que a cobranca do
##               chefe exige (`BalancoTests:1582`)
##   mhp      <- `golpes * Bestiario.passa(ficha)`, invertendo
##               `golpes_para_cair` para o piso que o papel pede
##
## Se depois dos valores que a curva pede alguma cobranca continuar vermelha,
## ela CONTINUA vermelha e sai declarada. Ninguem pediu silencio.
##
## ## CONDICAO DE SAIDA
##
## Sai da arvore quando a decisao sobre estas duas fichas estiver tomada e os
## numeros dela nao estiverem mais citados em documento nenhum.

## Faixas de golpes por papel, LIDAS da suite em vez de copiadas — copia
## envelhece sozinha e um dia concorda consigo mesma discordando da regra.
const FAIXA_MINI_CHEFE := [12, 30]
const FAIXA_CHEFE := [25, 60]


var propostas := {}

func _init() -> void:
	_ficha("Colosso_Comum", 22, Bestiario.MINI_CHEFE, FAIXA_MINI_CHEFE, false)
	_ficha("Grahl_o_Alfa_de_Nevoa", 12, Bestiario.CHEFE, FAIXA_CHEFE, true)
	_ordem_de_preco()
	_contra_a_multidao()
	quit()


## A QUINTA VERMELHA: o chefe mais barato tem de pagar mais que o comum mais
## caro (`BalancoTests:618-623`). Ela nao se resolve por ficha — depende do
## bestiario INTEIRO —, e por isso se varre tudo com as propostas no lugar.
func _ordem_de_preco() -> void:
	print("
================ A ORDEM DE PRECO, varrida no bestiario ================")
	var d := DirAccess.open("res://data/enemies")
	if d == null:
		push_error("data/enemies nao abriu")
		return
	var antes := {"chefe": 99999, "comum": 0, "quem_chefe": "", "quem_comum": ""}
	var depois := antes.duplicate()
	var n := 0
	for nome in d.get_files():
		if not nome.ends_with(".tres"):
			continue
		var ed := load("res://data/enemies/%s" % nome) as EnemyData
		if ed == null:
			continue
		n += 1
		var id := nome.get_basename()
		var usar: EnemyData = propostas.get(id, ed)
		for caso in [["antes", ed, antes], ["depois", usar, depois]]:
			var f: EnemyData = caso[1]
			var acc: Dictionary = caso[2]
			var papel := Bestiario.papel_de(f)
			var m := Economia.moedas_de(f)
			if papel == Bestiario.CHEFE:
				if m < int(acc["chefe"]):
					acc["chefe"] = m
					acc["quem_chefe"] = f.enemy_name
			elif papel != Bestiario.MINI_CHEFE:
				if m > int(acc["comum"]):
					acc["comum"] = m
					acc["quem_comum"] = f.enemy_name
	if n < 50:
		push_error("so %d fichas; a varredura falhou" % n)
		return
	print("%d fichas varridas | EXP_POR_MOEDA = %.1f" % [n, Economia.EXP_POR_MOEDA])
	for caso in [["ARVORE DE HOJE", antes], ["COM AS PROPOSTAS", depois]]:
		var acc: Dictionary = caso[1]
		var ok: bool = int(acc["chefe"]) > int(acc["comum"])
		print("  %-18s chefe mais barato %3d (%s) | comum mais caro %3d (%s) -> %s" % [
			caso[0], int(acc["chefe"]), acc["quem_chefe"],
			int(acc["comum"]), acc["quem_comum"],
			"PASSA" if ok else "REPROVA"])


## ITEM 3 DO PEDIDO: o que o jogador SENTE. Criterio e medianas sao os da
## `MedeDominioDoMiniChefe` — ela nao julga estas duas fichas (a lista dela e
## dos Ancestrais), entao o criterio dela e aplicado a mao, e isso vai dito.
const MEDIANAS := {
	"Colosso_Comum": {"regiao": "cidadela_cinza", "vida": 270.0, "atk": 86.0,
		"def": 38.0, "mdf": 34.0},
	"Grahl_o_Alfa_de_Nevoa": {"regiao": "santuario_raizes", "vida": 330.0,
		"atk": 48.0, "def": 34.0, "mdf": 40.0},
}

func _contra_a_multidao() -> void:
	print("
================ CONTRA A MULTIDAO DA REGIAO ================")
	print("criterio da MedeDominioDoMiniChefe: vida >= 1,5x a mediana E >= mediana")
	print("em 2 de 3 (atk, def, mdf). Medianas medidas por ela em 03/11.
")
	for id: String in propostas:
		var f: EnemyData = propostas[id]
		var m: Dictionary = MEDIANAS[id]
		var passou := 0
		var detalhe: Array[String] = []
		for campo: String in ["atk", "def", "mdf"]:
			var v: float = f.get(campo)
			var ref: float = m[campo]
			if v >= ref:
				passou += 1
			detalhe.append("%s %.0f/%.0f %s" % [campo, v, ref,
				"ok" if v >= ref else "ABAIXO"])
		var razao_vida: float = f.mhp / float(m["vida"])
		var vida_ok := razao_vida >= 1.5
		print("  %s em %s" % [f.enemy_name, m["regiao"]])
		print("    vida %.0f / %.0f = x%.2f %s" % [
			f.mhp, m["vida"], razao_vida, "ok" if vida_ok else "ABAIXO de 1,5x"])
		print("    %s  ->  %d de 3" % [" | ".join(detalhe), passou])
		print("    VEREDITO: %s" % [
			"DOMINA" if (vida_ok and passou >= 2) else "NAO DOMINA"])


func _ficha(id: String, nivel: int, papel: String, faixa: Array,
		cobra_agi: bool) -> void:
	var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
	if ed == null:
		push_error("ficha %s nao abriu" % id)
		quit(1)
		return
	print("\n================ %s ================" % ed.enemy_name)
	print("papel %s | nivel no .tres HOJE: %d" % [Bestiario.papel_de(ed), ed.level])
	if Bestiario.papel_de(ed) != papel:
		push_error("papel inesperado; a proposta assume %s" % papel)
		quit(1)
		return

	print("\n-- as curvas de referencia NO NIVEL %d --" % nivel)
	print("  atk_ref %6.1f | mat_ref %6.1f | def_ref %6.1f | agi_ref %6.1f" % [
		Bestiario.atk_ref(nivel), Bestiario.mat_ref(nivel),
		Bestiario.def_ref(nivel), Bestiario.agi_ref(nivel)])

	## A COPIA EM MEMORIA: `duplicate()` para nao tocar o recurso carregado.
	var prop := ed.duplicate() as EnemyData
	prop.level = nivel

	print("\n-- o que a ficha ATUAL vira, so com o nivel mudado --")
	_estado(prop, faixa)

	## 1) AGILIDADE, se o papel a cobra.
	var agi_pedida := Bestiario.agi_ref(nivel) * 0.9
	if cobra_agi and prop.agi < agi_pedida:
		print("\n  AGI: %.0f -> %.0f  (piso da cobranca: agi_ref(%d) x 0,9 = %.1f)" % [
			prop.agi, ceil(agi_pedida), nivel, agi_pedida])
		prop.agi = ceil(agi_pedida)
	elif cobra_agi:
		print("\n  AGI: fica em %.0f (ja passa o piso de %.1f)" % [prop.agi, agi_pedida])
	else:
		print("\n  AGI: nao mexo — a cobranca de ritmo e so do papel `chefe`.")

	## 2) VIDA, pelo piso de golpes do papel. `passa` nao depende de mhp, entao
	##    inverter `golpes_para_cair` da o mhp exato do piso.
	var passa := Bestiario.passa(prop)
	var golpes := Bestiario.golpes_para_cair(prop)
	if golpes < int(faixa[0]):
		var mhp_pedida: float = float(faixa[0]) * passa
		print("  MHP: %.0f -> %.0f  (passa %.1f por golpe; %d golpes x %.1f)" % [
			prop.mhp, ceil(mhp_pedida), passa, int(faixa[0]), passa])
		print("       e isso e x%.2f da vida atual" % (ceil(mhp_pedida) / prop.mhp))
		prop.mhp = ceil(mhp_pedida)
	else:
		print("  MHP: fica em %.0f (%d golpes, dentro de %d..%d)" % [
			prop.mhp, golpes, int(faixa[0]), int(faixa[1])])

	## 3) EXP por ULTIMO, porque ela sai da ficha inteira.
	var exp_nova := Bestiario.exp_de(prop)
	print("  EXP: %d -> %d  (`Bestiario.exp_de` da ficha proposta)" % [
		ed.exp_reward, exp_nova])
	prop.exp_reward = exp_nova

	print("\n-- a ficha PROPOSTA, conferida pelas mesmas funcoes --")
	_estado(prop, faixa)
	print("  campos que NAO mudam: atk %.0f, def %.0f, mat %.0f, mdf %.0f" % [
		prop.atk, prop.def, prop.mat, prop.mdf])
	propostas[id] = prop


func _estado(ed: EnemyData, faixa: Array) -> void:
	var golpes := Bestiario.golpes_para_cair(ed)
	var dentro := golpes >= int(faixa[0]) and golpes <= int(faixa[1])
	print("  mhp %7.0f | agi %5.0f | exp %4d | passa %6.1f | golpes para cair %3d %s" % [
		ed.mhp, ed.agi, ed.exp_reward, Bestiario.passa(ed), golpes,
		"(dentro de %d..%d)" % [int(faixa[0]), int(faixa[1])] if dentro
		else "(FORA de %d..%d)" % [int(faixa[0]), int(faixa[1])]])
	print("  exp_de diz %d; o .tres diz %d %s" % [
		Bestiario.exp_de(ed), ed.exp_reward,
		"(batem)" if Bestiario.exp_de(ed) == ed.exp_reward else "(DIVERGEM)"])
