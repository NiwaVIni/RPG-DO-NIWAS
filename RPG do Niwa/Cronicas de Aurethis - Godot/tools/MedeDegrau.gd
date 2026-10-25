extends SceneTree

## O DEGRAU DE CUSTO ZERO: a conta existe, ou os dezesseis números teriam de ser
## escolhidos a dedo?
##
##   godot --headless --path . --script res://tools/MedeDegrau.gd
##
## Pergunta ao `NodeCatalog` o kit de cada herói e imprime, por herói, a
## habilidade PAGA mais barata que não é cura — que é a referência de onde o
## poder do degrau sairia — com o custo e o poder dela.
##
## Serve para responder uma coisa só, antes de escrever conteúdo: **dá para
## derivar?** Se a mais barata de cada um existir e não for cura, o degrau é uma
## conta e a régua é a fonte dos números. Se faltar em algum, aquele herói
## precisa de decisão à mão e isso tem de ser dito antes.


## A faixa em que `poder` é multiplicador e não valor absoluto.
const PODER_MINIMO := 0.30
const PODER_MAXIMO := 3.00
## A fração do poder da referência que o degrau teria, no molde dos 55% do
## item de cura contra a magia.
const FRACAO := 0.55


func _initialize() -> void:
	print("== REFERÊNCIA DO DEGRAU, POR HERÓI ==")
	print("%-10s %-26s %5s %6s   %s" % ["heroi", "mais barata (nao-cura)", "custo", "poder", "quantas no kit"])
	var sem_referencia: Array[String] = []
	var iguais: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var ids := _habilidades_de(quem)
		var melhor := {}
		for id: String in ids:
			var h: Dictionary = NodeCatalog.habilidade_do_grid(id)
			if h.is_empty():
				continue
			## A referência tem de ser uma habilidade de DANO com poder em
			## multiplicador. Três coisas ficam de fora, e cada uma por um
			## motivo que a medição mostrou:
			##   - cura, pela regra (degrau não cura);
			##   - apoio com `poder` zero — o Kobbin, o Bill e o Thauan têm a
			##     mais barata sem dano nenhum, e 55% de zero é um degrau que
			##     não faz nada;
			##   - valor ABSOLUTO disfarçado de poder — o Éter do Mirim marca
			##     20,00, que é ânima devolvida e não multiplicador; derivar
			##     dali daria um degrau de poder 11.
			if String(h.get("tipo", "")) == "cura":
				continue
			var p := float(h.get("poder", 0.0))
			if p < PODER_MINIMO or p > PODER_MAXIMO:
				continue
			## A REFERÊNCIA É A MAIS BARATA QUE DIFERE DO SOCO EM ESPÉCIE, e não
			## simplesmente a mais barata. Medido em 12/10: pela mais barata, a
			## da Lu, do Tico e do Niwa é golpe físico de alcance 1 e alvo único
			## — o próprio ataque básico com outro nome —, e 55% disso é um
			## degrau que perde para o soco por construção.
			if _difere_do_soco(h).is_empty():
				continue
			if melhor.is_empty() or float(h["custo_mp"]) < float(melhor["custo_mp"]):
				melhor = h
		if melhor.is_empty():
			sem_referencia.append(quem)
			print("%-10s %-26s %5s %6s   %d" % [quem, "— NENHUMA NAO-CURA —", "-", "-", ids.size()])
			continue
		## AS QUATRO DIFERENÇAS CONTRA O ATAQUE BÁSICO (`TacticsBattle.atacar`:
		## poder 1,0, físico, custo zero, alcance 1, um alvo, sem condição).
		##
		## É a comparação que importa: o degrau não concorre com a habilidade de
		## onde deriva, concorre com o SOCO, que é de graça. Diferir só em força
		## faz o degrau perder por construção, qualquer que seja a fração.
		var dif := _difere_do_soco(melhor)
		if dif.is_empty():
			iguais.append(quem)
		## A RECARGA é o freio, e ela sobe: o degrau é sempre mais raro que a
		## habilidade paga de onde veio. Pagar tem de comprar FREQUÊNCIA, não só
		## força — senão a versão de graça domina a paga.
		var rec := maxi(2, int(melhor.get("recarga", 1)) + 1)
		print("%-10s %-24s %4.0f %5.2f -> %.2f  rec %d->%d   %s" % [
			quem, String(melhor["nome"]), float(melhor["custo_mp"]),
			float(melhor.get("poder", 0.0)),
			snappedf(float(melhor.get("poder", 0.0)) * FRACAO, 0.01),
			int(melhor.get("recarga", 1)), rec,
			"SO FORCA (perde para o soco)" if dif.is_empty() else ", ".join(dif)])
	if sem_referencia.is_empty():
		print("\nTODOS têm referência.")
	else:
		print("\nSEM referência (só cura no kit): %s" % [sem_referencia])
	print("DIFEREM do ataque básico em espécie: %d de %d. Só em força: %s" % [
		16 - iguais.size(), 16, iguais if not iguais.is_empty() else "nenhum"])
	quit(0)


## EM QUE esta habilidade difere do ataque básico (`TacticsBattle.atacar`:
## poder 1,0, físico, custo zero, alcance 1, alvo único, sem condição).
##
## Vazio quer dizer "é o soco com outro nome", e aí 55% dela é um degrau que
## perde para o soco por construção — diferir só em FORÇA não serve.
func _difere_do_soco(h: Dictionary) -> Array[String]:
	var dif: Array[String] = []
	if int(h.get("alcance_max", 1)) > 1:
		dif.append("alcance %d" % int(h["alcance_max"]))
	if h.get("elemento", Elements.FISICO) != Elements.FISICO:
		dif.append("elemento")
	if String(h.get("forma", "unico")) != "unico" or int(h.get("tamanho", 1)) > 1:
		dif.append("area")
	if String(h.get("condicao", "")) != "":
		dif.append("condicao %s" % String(h["condicao"]))
	return dif


## Os ids de habilidade que a rede pessoal deste herói ensina.
func _habilidades_de(quem: String) -> Array[String]:
	var saida: Array[String] = []
	for anel in range(0, 6):
		for item: Variant in NodeCatalog.conteudo_pessoal(quem, anel):
			var par := item as Array
			if par.size() >= 2 and String(par[0]) == "skill":
				saida.append(String(par[1]))
	return saida
