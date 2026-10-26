extends SceneTree

## O DEGRAU CHEGOU À UNIDADE MONTADA, OU SÓ EXISTE NO CATÁLOGO?
##
##   godot --headless --path . --script res://tools/MedeDegrauNaUnidade.gd
##
## `tools/MedeDegrau.gd` mede a DERIVAÇÃO: se cada herói tem referência e que
## números saem dela. Isto é outra pergunta, e é a que o jogador sente: o degrau
## está no kit da unidade que entra em batalha?
##
## A distinção não é cerimônia. Já aconteceu duas vezes nesta casa de uma regra
## de kit estar certa na tabela e não chegar à unidade montada, e a cobrança da
## tabela passar verde o tempo todo ([[kit-montado-e-a-verdade]]). Então aqui se
## monta `UnitFactory.do_personagem()` e se olha `u.skills`.

const NIVEL := 20



func _initialize() -> void:
	print("== O DEGRAU NO KIT MONTADO ==")
	print("monta UnitFactory.do_personagem() e olha u.skills\n")
	print("%-10s %-24s %7s %7s   %s" % [
		"heroi", "degrau esperado", "no kit?", "custo", "quantas de graca no kit"])
	var com := 0
	var de_graca_alheias := 0
	for quem: String in NodeCatalog.DEGRAU:
		var esperado := String((NodeCatalog.DEGRAU[quem] as Dictionary)["id"])
		## COM PROGRESSO DE VERDADE. Com `progresso = null` o `UnitFactory`
		## pula a rede inteira (`if progresso != null`), e o kit sai só da
		## identidade — ou seja: medir sem progresso media o lugar onde o
		## degrau nunca poderia estar, e devolvia 0 de 16 para sempre.
		var prog := CharacterProgress.inicial(quem, NIVEL)
		var u := UnitFactory.do_personagem(quem, NIVEL, prog)
		var achou := false
		var custo := -1.0
		var zeradas: Array[String] = []
		for h in u.skills:
			if h.id == esperado:
				achou = true
				custo = h.custo_mp
			if h.custo_mp <= 0.0 and not h.eh_item:
				zeradas.append(h.id)
		if achou:
			com += 1
		for z in zeradas:
			if z != esperado:
				de_graca_alheias += 1
		print("%-10s %-24s %7s %7s   %s" % [
			quem, esperado, "SIM" if achou else "nao",
			"-" if custo < 0.0 else "%.0f" % custo,
			zeradas if not zeradas.is_empty() else "nenhuma"])
	print("\nNO KIT MONTADO: %d de %d" % [com, (NodeCatalog.DEGRAU as Dictionary).size()])
	print("habilidades de graca que NAO sao o degrau: %d" % de_graca_alheias)
	quit(0)
