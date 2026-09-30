extends SceneTree

## Instrumento de levantamento do BALANCEAMENTO (30/09/2026). Mede na UNIDADE
## MONTADA, com a roda inteira acesa, duas coisas que o Diretor pediu:
##
##   1. quem devolve VIDA, e por qual fonte (assinatura, ancora ou roda);
##   2. o kit do Mirim: o que ele pendura de ruim no inimigo.
##
## Roda com:
##   godot --headless --path . --script res://scripts/previews/_medir_cura_e_status.gd
##
## Nao e teste e nao afirma nada: imprime numero para o relatorio. A regra que
## ele confere de verdade esta na suite.


func _init() -> void:
	_cura()
	print("")
	_status_do_mirim()
	quit()


## A roda inteira acesa, que e o pior caso: o kit maximo do heroi.
func _rede_cheia(quem: String, nivel: int) -> CharacterProgress:
	var p := CharacterProgress.inicial(quem, nivel)
	p.adquiridos.assign(ProgressionGraph.obter(quem).ordem)
	return p


## De onde a tecnica entrou no kit — a pergunta que o teste das tabelas nao faz.
func _fonte(quem: String, sid: String) -> String:
	var ass: Dictionary = Identidades.HEROIS.get(quem, {}).get("assinatura", {})
	if String(ass.get("id", "")) == sid:
		return "assinatura"
	var ancora := String(Identidades.PERFIL.get(quem, {}).get("ancora", ""))
	var b := BuildLibrary.obter(ancora)
	if b != null:
		var sa := b.skill()
		if sa != null and sa.id == sid:
			return "ancora:" + ancora
	if not NodeCatalog.habilidade_do_grid(sid).is_empty():
		return "roda"
	return "?"


func _cura() -> void:
	print("== QUEM DEVOLVE VIDA, NA UNIDADE MONTADA (roda cheia, nivel 20) ==")
	print("curandeiros declarados: %s | cura de verdade a partir de %.2f" % [
		str(Identidades.CURANDEIROS), Identidades.CURA_DE_VERDADE])
	for quem: String in Identidades.PERFIL:
		var u := UnitFactory.do_personagem(quem, 20, _rede_cheia(quem, 20))
		var achadas: Array[String] = []
		for s: TacticalSkill in u.skills:
			## O que devolve VIDA no motor: `tipo == "cura"` cai em
			## `resolver_cura`, e `enche_vida` em `resolver_cura_fixa`. O
			## `tipo == "apoio"` NAO devolve vida — pendura condicao.
			if s.tipo == "cura" or s.enche_vida:
				achadas.append("%s (%s, poder %.2f, %s)" % [
					s.nome, s.id, s.poder, _fonte(quem, s.id)])
		if not achadas.is_empty():
			var marca := "OK" if Identidades.CURANDEIROS.has(quem) else "FORA DA REGRA"
			print("  %-10s %-14s %s" % [quem, marca, ", ".join(achadas)])
	print("  (quem nao aparece acima nao devolve vida nenhuma)")

	## E o vizinho da regra: o ANTEPARO, que e `tipo: \"apoio\"` e so pendura
	## guarda. Vale imprimir junto para o Diretor ver que o Bill continua
	## protegendo — o que sai dele e a VIDA, e nao a protecao.
	print("")
	print("== ANTEPARO DO BILL (apoio: pendura condicao, nao devolve vida) ==")
	var bill := UnitFactory.do_personagem("Bill", 20, _rede_cheia("Bill", 20))
	for s: TacticalSkill in bill.skills:
		print("  %-22s tipo %-7s poder %.2f cond %-10s %s" % [
			s.nome, s.tipo, s.poder, s.condicao, _fonte("Bill", s.id)])


func _status_do_mirim() -> void:
	print("== KIT DO MIRIM, NA UNIDADE MONTADA (roda cheia, nivel 20) ==")
	var u := UnitFactory.do_personagem("Mirim", 20, _rede_cheia("Mirim", 20))
	var com_status := 0
	for s: TacticalSkill in u.skills:
		var cond := s.condicao
		var fam := String(Condicoes.receita(cond).get("familia", "")) if cond != "" else ""
		var ruim := (not Condicoes.eh_boa(cond)) if cond != "" else false
		if ruim:
			com_status += 1
		print("  %-24s tipo %-7s alvo %-8s poder %.2f cond %-12s %s%s" % [
			s.nome, s.tipo, s.alvo, s.poder, cond, fam,
			" (RUIM)" if ruim else ""])
	print("  tecnicas que penduram status ruim: %d de %d" % [com_status, u.skills.size()])

	## Contra CHEFE imune a status: a pergunta do Diretor. Quanto sobra do kit
	## dele quando nada pega?
	print("")
	print("== O MIRIM CONTRA QUEM NAO ACEITA STATUS ==")
	print("  imunidade declarada por bicho: %s" % str(_tem_imunidade()))
	var sem_status := 0
	var dano_util := 0
	for s: TacticalSkill in u.skills:
		if s.condicao == "" or Condicoes.eh_boa(s.condicao):
			sem_status += 1
		if s.poder > 0.0 and (s.tipo == "fisico" or s.tipo == "magico"):
			dano_util += 1
	print("  tecnicas que continuam valendo sem status: %d" % sem_status)
	print("  tecnicas que causam dano por conta propria: %d" % dano_util)


## O motor tem campo de imunidade a status? A resposta muda a proposta.
func _tem_imunidade() -> Array[String]:
	var achados: Array[String] = []
	for prop: Dictionary in EnemyData.new().get_property_list():
		var n := String(prop.get("name", ""))
		if "imun" in n or "resist" in n:
			achados.append(n)
	return achados
