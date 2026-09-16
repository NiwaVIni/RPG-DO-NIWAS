extends SceneTree

## O Vicent saiu e o Mirim entrou na vaga (13/09/2026, ADR-017 e ADR-018).
##
## Nasceu cobrando a retirada (15 heróis, save migrado, arma de volta ao baú) e
## passou a cobrar a troca inteira: dezesseis de novo, o Mirim no banco da
## sugestão, e um save antigo que chega sem perder nada de ninguém.
##
##   godot --headless --path . -s res://tests/RetiradaVicentTests.gd

var _falhas := 0
var _passou := 0


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok  ", texto)
	else:
		_falhas += 1
		print("  FALHA  ", texto)


## Grava `l` como um save de ANTES do Mirim (versão 6).
func _gravar_como_v6(l: PartyLoadout) -> void:
	l.salvar()
	var f := FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.READ)
	var dados: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	dados["versao"] = 6
	## Save de antes da versão 8 tinha dois slots por pessoa. A rede de verdade
	## vai no slot ATIVO (o 2) e o slot 1 fica vazio: a migração tem de escolher
	## o ativo, e não o primeiro.
	var slots := {}
	var ativos := {}
	for nome in (dados.get("redes", {}) as Dictionary).keys():
		slots[nome] = [{"nos": []}, dados["redes"][nome]]
		ativos[nome] = 1
	dados.erase("redes")
	dados["slots"] = slots
	dados["ativos"] = ativos
	f = FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.WRITE)
	f.store_string(JSON.stringify(dados, "  "))
	f.close()


func _initialize() -> void:
	print("\n[o Mirim na vaga do Vicent]")
	var nomes := Identidades.nomes()
	_ok(nomes.size() == 16, "o elenco tem 16 identidades (%d)" % nomes.size())
	_ok(nomes.has("Mirim") and not nomes.has("Vicent"), "o Mirim está e o Vicent não")

	var l := PartyLoadout.sugestao()
	_ok(l.elenco.size() == 16 and l.ordem.size() == 5, "a sugestão monta os 16 e põe 5 em campo")
	_ok(l.elenco.has("Mirim") and not l.ordem.has("Mirim"), "o Mirim nasce no banco")
	_ok(l.progresso_de("Mirim").pontos_gastos() == 0, "e com a rede intocada")

	PartyLoadout.caminho_ativo = "user://teste_mirim_na_vaga.json"

	## --- 1. save antigo com o Vicent EM CAMPO e armado ---
	var velho := PartyLoadout.sugestao()
	velho.remover("Mirim")
	velho.elenco.append("Vicent")
	var quem_saiu := velho.ordem[0]
	velho.ordem[0] = "Vicent"
	velho.armas["Vicent"] = "espada_ferro"
	var estoque := velho.estoque("espada_ferro")
	velho.redes["Vicent"] = velho.progresso_de("Alan")
	_ok(velho.equipar("Alan", "pistola_sucata"), "o Alan sai com uma arma do baú")
	## Nós comprados, para a rede do Alan ser diferente de uma rede vazia.
	Demonstracao.gastar(velho.progresso_de("Alan"), 0)
	var rede_alan := JSON.stringify(velho.progresso_de("Alan").para_dicionario())
	_ok(velho.progresso_de("Alan").pontos_gastos() > 0, "o Alan tem nós comprados")
	_gravar_como_v6(velho)

	var m := PartyLoadout.carregar()
	_ok(m.ordem.size() == 5 and m.ordem[0] == "Mirim",
		"o Mirim herda a posição do Vicent em campo (%s)" % str(m.ordem))
	_ok(m.elenco.count("Mirim") == 1 and not m.elenco.has("Vicent"), "no elenco: o Mirim uma vez, o Vicent nenhuma")
	_ok(m.elenco.has(quem_saiu), "quem estava no banco continua no elenco")
	_ok(not m.redes.has("Vicent") and not m.armas.has("Vicent"),
		"nada do Vicent sobra no save")
	_ok(m.estoque("espada_ferro") == estoque + 1, "a espada do Vicent voltou ao baú")
	_ok(m.arma_de("Alan") == "pistola_sucata", "o Alan continua com a arma que equipou")
	_ok(JSON.stringify(m.progresso_de("Alan").para_dicionario()) == rede_alan,
		"o Alan fica com a rede do slot que estava ATIVO")
	_ok(m.nivel == velho.nivel and m.exp_total == velho.exp_total, "nível e EXP do grupo intactos")
	_ok(m.progresso_de("Mirim").pontos_gastos() == 0, "o Mirim chega com a rede intocada")

	## --- 2. save antigo SEM o Vicent (já migrado pela retirada) ---
	var sem := PartyLoadout.sugestao()
	sem.remover("Mirim")
	_gravar_como_v6(sem)
	var m2 := PartyLoadout.carregar()
	_ok(m2.elenco.has("Mirim") and not m2.ordem.has("Mirim"), "save da retirada: o Mirim entra no banco")
	_ok(m2.elenco.size() == 16, "e o elenco volta a 16 (%d)" % m2.elenco.size())

	## --- 3. save NOVO: elenco gravado é escolha, não esquecimento ---
	var novo := PartyLoadout.sugestao()
	novo.remover("Mirim")
	novo.salvar()
	var m3 := PartyLoadout.carregar()
	_ok(not m3.elenco.has("Mirim"), "save da versão 7 sem o Mirim não é remendado")

	DirAccess.remove_absolute(PartyLoadout.caminho_ativo)
	print("\n%d passou, %d falhou" % [_passou, _falhas])
	quit(1 if _falhas > 0 else 0)
