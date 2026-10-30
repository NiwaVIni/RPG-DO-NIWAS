extends SceneTree

## CENSO DO CONTEUDO, para a listagem de 01-Planejamento/Falta-Para-o-Beta.md.
##
##   godot --headless --path . --script res://tools/CensoDoBeta.gd
##
## CENSO, NAO COBRANCA: nao reprova nada, so conta e diz o nome de quem faltou.
## Quem reprova colocacao, chefe sem lugar e faixa errada e a suite.
##
## FICA NA ARVORE: produziu numeros publicados ao cliente (102 moradores, 164
## linhas de fala, 16 de 16 lojas sem nivel, 4 baus por masmorra). Instrumento
## que produziu numero publicado nao se joga fora, senao o numero publicado
## deixa de ter como ser conferido.
##
## ARMADILHA JA PISADA, 29/10/2026: a primeira versao perguntou so a
## Vilas.ordem(), que devolve os 16 EXTERIORES. Deu "42 conversas que ninguem
## usa", e as 42 eram dos interiores, que a varredura nao tinha olhado. Por isso
## a lista de lugares aqui soma os tres: exteriores, interiores e masmorras.


func _init() -> void:
	var ids: Array[String] = []
	ids.append_array(Vilas.ordem())
	ids.append_array(Vilas.interiores())
	ids.append_array(Vilas.masmorras())
	print("--- lugares ---")
	print("cidades=%d  interiores=%d  masmorras=%d" % [
		Vilas.ordem().size(), Vilas.interiores().size(), Vilas.masmorras().size()])

	print("--- npcs e falas ---")
	var npcs := 0
	var sem_dialogo: Array[String] = []
	var dialogo_fantasma: Array[String] = []
	var usados := {}
	var com_loja := 0
	for id in ids:
		var tem_loja := false
		for n: Dictionary in (Vilas.obter(id).get("npcs", []) as Array):
			npcs += 1
			if n.has("loja"):
				tem_loja = true
			var d := String(n.get("dialogo", ""))
			if d == "":
				sem_dialogo.append("%s/%s" % [id, String(n.get("id", "?"))])
				continue
			usados[d] = true
			if not Falas.existe(d):
				dialogo_fantasma.append("%s/%s -> %s" % [id, String(n.get("id", "?")), d])
		if tem_loja:
			com_loja += 1
	print("npcs=%d  conversas no catalogo=%d  conversas usadas=%d" % [
		npcs, Falas.ids().size(), usados.size()])
	print("npc sem dialogo (%d): %s" % [sem_dialogo.size(), str(sem_dialogo)])
	print("dialogo apontando para o vazio (%d): %s" % [
		dialogo_fantasma.size(), str(dialogo_fantasma)])
	var orfas: Array[String] = []
	for c in Falas.ids():
		if not usados.has(c):
			orfas.append(c)
	print("conversa que ninguem usa (%d): %s" % [orfas.size(), str(orfas)])
	var linhas := 0
	for c in Falas.ids():
		linhas += Falas.conversa(c).size()
	print("linhas de fala no total=%d" % linhas)
	print("cidades com lojista=%d de %d" % [com_loja, Vilas.ordem().size()])

	print("--- lojas ---")
	var a_definir: Array[String] = []
	for id in Vilas.ordem():
		if Lojas.nivel_da_cidade(id) == Lojas.NIVEL_A_DEFINIR:
			a_definir.append(id)
	print("nivel a definir em %d de %d cidades" % [a_definir.size(), Vilas.ordem().size()])

	print("--- baus das masmorras ---")
	for id in Vilas.masmorras():
		print("  %-22s baus=%d  bichos=%d  campo=%s" % [
			id, Vilas.baus(id).size(), Vilas.bichos(id).size(), Vilas.campo_de(id)])
	print("--- fichas e habilidades ---")
	print("herois=%d  classes=%d  bichos=%d" % [
		DirAccess.get_files_at("res://data/characters").size(),
		DirAccess.get_files_at("res://data/classes").size(),
		DirAccess.get_files_at("res://data/enemies").size()])
	print("nos de habilidade no catalogo=%d" % NodeCatalog.HABILIDADES.size())
	quit()
