extends SceneTree

## O QUE CADA DEGRAU FAZ EM CAMPO, E O QUE ELE PERDEU NO CAMINHO.
##
##   godot --headless --path . --script res://tools/MedeDegrauEmCampo.gd
##
## O degrau é a referência duplicada com id, nome e descrição PRÓPRIOS. Isso é
## o que se quer para a ficha — e é exatamente o que QUEBRA tudo que é indexado
## por id de habilidade. `Invocacoes.POR_HABILIDADE` é indexada assim, e a
## pergunta que abriu esta bancada foi do Diretor: o degrau do Lucca é uma
## invocação de graça?
##
## Aqui se mede, para os dezesseis: a forma do golpe (alvo e área, que é o que
## o jogador sente), e se o id novo ainda é achado por quem indexa por id.

## `AnimacoesHabilidade` nao tem `class_name`, entao entra por preload.
const _Anim := preload("res://scripts/tactics3d/AnimacoesHabilidade.gd")
const _FX := preload("res://scripts/tactics3d/BattleFX.gd")


func _initialize() -> void:
	print("== O DEGRAU EM CAMPO ==\n")
	print("%-10s %-20s %-18s %6s %5s %4s  %s" % [
		"heroi", "degrau", "referencia", "poder", "alvo", "rec", "criatura?"])
	var sem_criatura: Array[String] = []
	var ref_com_criatura: Array[String] = []
	for quem: String in NodeCatalog.DEGRAU:
		var d := NodeCatalog.degrau_de(quem)
		if d.is_empty():
			print("%-10s SEM DEGRAU" % quem)
			continue
		var ref := NodeCatalog.referencia_do_degrau(quem)
		var id := String(d["id"])
		var id_ref := String(ref.get("id", ""))
		var tem := Invocacoes.tem(id)
		var tem_ref := Invocacoes.tem(id_ref)
		if tem_ref and not tem:
			sem_criatura.append("%s (%s -> %s)" % [quem, id_ref, id])
		if tem_ref:
			ref_com_criatura.append(quem)
		print("%-10s %-20s %-18s %6.2f %5s %4d  %s" % [
			quem, id, id_ref, float(d.get("poder", 0.0)),
			String(d.get("alvo", "?")), int(d.get("recarga", 0)),
			("%s" % Invocacoes.criatura(id)) if tem
				else ("PERDEU (%s tinha %s)" % [id_ref, Invocacoes.criatura(id_ref)])
					if tem_ref else "nao tem, nem a referencia"])
	## E A FOLHA DESENHADA, que e o MESMO buraco visto de outro lado:
	## `AnimacoesHabilidade` tambem indexa por id, e id novo nao tem folha. A
	## familia de desenho, essa sim, sai das PROPRIEDADES (tipo, fx, forma),
	## entao o degrau herda o desenho generico — o que ele perde e o proprio.
	print("")
	var sem_folha: Array[String] = []
	var ref_com_folha := 0
	for quem: String in NodeCatalog.DEGRAU:
		var dd := NodeCatalog.degrau_de(quem)
		if dd.is_empty():
			continue
		var id_novo := String(dd["id"])
		var id_velho := String(NodeCatalog.referencia_do_degrau(quem).get("id", ""))
		if _Anim.tem(id_velho):
			ref_com_folha += 1
			if not _Anim.tem(id_novo):
				sem_folha.append(quem)
	## O QUE APARECE NA TELA quando a folha falta. A cadeia do `BattleFX` tem
	## tres degraus: folha desenhada por id -> assinatura por id -> ramo do
	## `fx`, e o `fx` sai das PROPRIEDADES do golpe, nao do id. Entao o degrau
	## nunca fica sem imagem: ele cai no procedural do proprio elemento, e no
	## pior caso no ramo `_:`, que e clarao mais anel na cor do golpe.
	print("")
	var ramos := ["cura", "escudo", "apoio", "chama", "gelo", "eco", "terra", "arco"]
	var no_padrao: Array[String] = []
	var conta := {}
	for quem: String in NodeCatalog.DEGRAU:
		var dd := NodeCatalog.degrau_de(quem)
		if dd.is_empty():
			continue
		var s := TacticalSkill.criar(dd)
		var fx := _FX.fx_de(s)
		var ramo: String = fx if fx in ramos else "_ (clarao + anel)"
		conta[ramo] = int(conta.get(ramo, 0)) + 1
		if not (fx in ramos):
			no_padrao.append("%s fx=%s" % [quem, fx if fx != "" else "(vazio)"])
	print("ramo do BattleFX que cada degrau acende: %s" % [conta])
	print("degraus que caem no ramo padrao: %d -> %s" % [
		no_padrao.size(), no_padrao if not no_padrao.is_empty() else "nenhum"])
	print("referencias com FOLHA propria: %d de 16" % ref_com_folha)
	print("degraus que PERDERAM a folha por causa do id novo: %d -> %s" % [
		sem_folha.size(), sem_folha if not sem_folha.is_empty() else "nenhum"])
	## E A ASSINATURA PROCEDURAL, o segundo degrau da cadeia do `BattleFX`:
	## folha desenhada por id -> assinatura por id -> familia generica. Perder
	## as duas primeiras nao deixa o golpe sem imagem: deixa ele com a imagem
	## GENERICA, que e coisa diferente de defeito e precisa ser dita como tal.
	print("")
	var sem_assinatura: Array[String] = []
	var ref_com_assinatura := 0
	for quem: String in NodeCatalog.DEGRAU:
		var dd := NodeCatalog.degrau_de(quem)
		if dd.is_empty():
			continue
		var id_velho := String(NodeCatalog.referencia_do_degrau(quem).get("id", ""))
		if _FX.ASSINATURAS.has(id_velho):
			ref_com_assinatura += 1
			if not _FX.ASSINATURAS.has(String(dd["id"])):
				sem_assinatura.append(quem)
	print("referencias com ASSINATURA procedural: %d de 16" % ref_com_assinatura)
	print("degraus que PERDERAM a assinatura: %d" % sem_assinatura.size())
	print("\nreferencias que SAO invocacao: %s" % [
		ref_com_criatura if not ref_com_criatura.is_empty() else "nenhuma"])
	print("degraus que PERDERAM a criatura por causa do id novo: %s" % [
		sem_criatura if not sem_criatura.is_empty() else "nenhum"])
	quit(0)
