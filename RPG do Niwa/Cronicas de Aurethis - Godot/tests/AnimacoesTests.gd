extends Node

## Suíte das ANIMAÇÕES DESENHADAS de habilidade (arte da f9, 13/09/2026).
##
##   godot --headless --path . res://tests/AnimacoesTests.tscn
##
## Três perguntas, na ordem em que um defeito aparece:
##   1. a folha é o que o manifesto diz (tamanho, quadros, alfa, âncora);
##   2. a arte conta o que a habilidade FAZ — "cura" só em quem cura de verdade,
##      "escudo" só em quem deixa guarda. Regra do cliente: só o Reger cura, e
##      nada fora dele pode ter cara de cura;
##   2b. e a folha ainda é DAQUELA habilidade: mesmo nome, mesmo alvo, mesma
##      área, mesmo alcance. Esta é nova em 17/09/2026, e existe por um
##      defeito: quando a sessão das classes refez os kits pela fonte do Final
##      Fantasy, vinte e uma folhas passaram a contar outra história — a
##      "Varredura Baixa" da Lu virou "Punhal Arremessado" de 2 a 4 casas, o
##      "Laço de Puxada" do Gabideus virou bênção em aliado — e a suíte inteira
##      continuou verde, porque a única conferência olhava a família e mais
##      nada. Quem descobriu foi uma auditoria à mão;
##   3. o jogo toca a folha pelo id, no lugar do procedural, e só quando ela existe.
##
## Separada de `TacticsTests` porque aquele arquivo é escrito por mais de uma
## sessão ao mesmo tempo.

const BATTLEFX := "res://scripts/tactics3d/BattleFX.gd"
## `preload`, e não `class_name`: ver o cabeçalho de `AnimacoesHabilidade.gd`.
const Animacoes := preload("res://scripts/tactics3d/AnimacoesHabilidade.gd")

var _ok_n := 0
var _falhou := 0


func _ready() -> void:
	Animacoes.recarregar()
	_teste_folhas_batem_com_o_manifesto()
	_teste_arte_conta_o_que_a_habilidade_faz()
	_teste_folha_e_da_habilidade_de_hoje()
	_teste_folha_assenta_na_ancora()
	_teste_battlefx_toca_a_folha_primeiro()

	print("\n%d passou, %d falhou" % [_ok_n, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_ok_n += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		print("  FALHA " + texto)


## A habilidade de um id: da roda (NodeCatalog) ou a assinatura de alguém.
func _habilidade(id: String) -> TacticalSkill:
	var h := NodeCatalog.habilidade_do_grid(id)
	if not h.is_empty():
		return TacticalSkill.criar(h)
	for quem: String in Identidades.HEROIS:
		var ass: Dictionary = (Identidades.HEROIS[quem] as Dictionary).get("assinatura", {})
		if String(ass.get("id", "")) == id:
			return TacticalSkill.criar(ass)
	return null


## id da habilidade -> nome do herói dono. Montado como a roda é montada, e
## não por uma lista escrita: herói que ganhar uma técnica amanhã entra aqui
## sozinho.
func _dono_de_cada_id() -> Dictionary:
	var dono := {}
	for quem: String in Identidades.HEROIS:
		var ass: Dictionary = (Identidades.HEROIS[quem] as Dictionary).get("assinatura", {})
		if not ass.is_empty():
			dono[String(ass.get("id", ""))] = quem
		for anel in range(1, NodeCatalog.aneis_do_grid(quem).size()):
			for spec: Array in NodeCatalog.conteudo_pessoal(quem, anel):
				if spec.size() >= 2 and String(spec[0]) == "skill":
					dono[String(spec[1])] = quem
	return dono


func _teste_folhas_batem_com_o_manifesto() -> void:
	print("\n[cada folha e o que o manifesto diz]")
	var idx := Animacoes.indice()
	_ok(idx.size() >= 6, "o manifesto lista as folhas de prova (%d)" % idx.size())
	var erros: Array[String] = []
	for id: String in idx:
		var d: Dictionary = idx[id]
		var p := String(d["caminho"])
		if not FileAccess.file_exists(p):
			erros.append("%s: falta %s" % [id, p])
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		var q := int(d.get("quadros", 0))
		var w := int(d.get("largura", 0))
		var a := int(d.get("altura", 0))
		if img == null or img.get_width() != q * w or img.get_height() != a:
			erros.append("%s: folha %dx%d, manifesto %d quadros de %dx%d" % [
				id, img.get_width() if img else -1, img.get_height() if img else -1, q, w, a])
			continue
		var ancora: Array = d.get("ancora", [])
		if ancora.size() != 2 or float(ancora[0]) < 0 or float(ancora[0]) > w \
				or float(ancora[1]) < 0 or float(ancora[1]) > a:
			erros.append("%s: ancora fora do quadro %s" % [id, str(ancora)])
		var imp := int(d.get("quadro_de_impacto", -1))
		if imp < 0 or imp >= q:
			erros.append("%s: quadro de impacto %d fora de 0..%d" % [id, imp, q - 1])
		## Alfa binário por contrato: borda semitransparente some ou vira halo com
		## o descarte de alfa da placa.
		var meio := 0
		for y in range(0, img.get_height(), 2):
			for x in range(0, img.get_width(), 2):
				var al := img.get_pixel(x, y).a
				if al > 0.02 and al < 0.98:
					meio += 1
		if meio > 0:
			erros.append("%s: %d pixels de alfa pela metade" % [id, meio])
		## E cada quadro tem desenho: quadro vazio no meio da folha pisca.
		for f in range(q):
			var usado := img.get_region(Rect2i(f * w, 0, w, a)).get_used_rect()
			if usado.size == Vector2i.ZERO:
				erros.append("%s: quadro %d vazio" % [id, f])
	_ok(erros.is_empty(), "tamanho, quadros, ancora, impacto e alfa conferem%s" % (
		"" if erros.is_empty() else " — " + "; ".join(erros)))


func _teste_arte_conta_o_que_a_habilidade_faz() -> void:
	print("
[a arte conta o que a habilidade faz]")
	var idx := Animacoes.indice()
	var sem_dono: Array[String] = []
	var errada: Array[String] = []
	for id: String in idx:
		var s := _habilidade(id)
		if s == null:
			sem_dono.append(id)
			continue
		var familia := String((idx[id] as Dictionary).get("familia", ""))
		## A regra fechada do cliente, e a razão desta suíte existir: SÓ O REGER
		## CURA. Cobrada nos dois sentidos de propósito — quem cura de verdade
		## sai com arte de cura, e ninguém mais pode sair com ela. Escudo e
		## apoio parecem cura quando a luz sobe, e foi por aí que a regra quase
		## se perdeu duas vezes.
		if (familia == "cura") != (s.tipo == "cura"):
			errada.append("%s: familia '%s', habilidade tipo %s" % [id, familia, s.tipo])
	_ok(sem_dono.is_empty(), "toda folha e de uma habilidade que existe%s" % (
		"" if sem_dono.is_empty() else " — " + ", ".join(sem_dono)))
	_ok(errada.is_empty(), "arte de cura so em quem cura de verdade%s" % (
		"" if errada.is_empty() else " — " + "; ".join(errada)))
	## A família certa de CADA folha (escudo, apoio, frasco, golpe) é cobrada
	## logo abaixo, junto com nome, alvo, área e alcance: é a mesma pergunta.


func _teste_folha_e_da_habilidade_de_hoje() -> void:
	print("
[a folha ainda e da habilidade que o jogo tem hoje]")
	var idx := Animacoes.indice()
	var dono := _dono_de_cada_id()

	## Uma folha por habilidade, nos dois sentidos: nada de habilidade muda em
	## campo, nada de folha orfa tocando por um id que saiu do jogo.
	var sem_folha: Array[String] = []
	for id: String in dono:
		if not idx.has(id):
			sem_folha.append("%s (%s)" % [id, dono[id]])
	var sem_habilidade: Array[String] = []
	for id: String in idx:
		if not dono.has(id):
			sem_habilidade.append(id)
	_ok(sem_folha.is_empty(), "toda habilidade do jogo tem folha%s" % (
		"" if sem_folha.is_empty() else " — falta " + ", ".join(sem_folha)))
	_ok(sem_habilidade.is_empty(), "nenhuma folha sobrando%s" % (
		"" if sem_habilidade.is_empty() else " — sobra " + ", ".join(sem_habilidade)))

	## E o conteúdo: nome, família, alvo, área e alcance saem da habilidade de
	## hoje, pela mesma regra que a ferramenta de desenho usa.
	var velhas: Array[String] = []
	for id: String in idx:
		if not dono.has(id):
			continue
		var s := _habilidade(id)
		if s == null:
			continue
		var arma := String((Identidades.HEROIS[dono[id]] as Dictionary).get("arma", ""))
		var d: Dictionary = idx[id]
		var dif: Array[String] = []
		if String(d.get("nome", "")) != s.nome:
			dif.append('nome "%s", kit "%s"' % [d.get("nome", ""), s.nome])
		var fam := Animacoes.familia_de_desenho(s, arma)
		if String(d.get("familia", "")) != fam:
			dif.append("familia %s, kit %s" % [d.get("familia", ""), fam])
		if String(d.get("alvo", "")) != s.alvo:
			dif.append("alvo %s, kit %s" % [d.get("alvo", ""), s.alvo])
		var area := Animacoes.area_de_desenho(s)
		if String(d.get("area", "")) != area:
			dif.append("area %s, kit %s" % [d.get("area", ""), area])
		var alc: Array = d.get("alcance", [])
		if alc.size() != 2 or int(alc[0]) != s.alcance_min or int(alc[1]) != s.alcance_max:
			dif.append("alcance %s, kit %d-%d" % [str(alc), s.alcance_min, s.alcance_max])
		if not dif.is_empty():
			velhas.append("%s: %s" % [id, ", ".join(dif)])
	_ok(velhas.is_empty(), "%d folhas contam o que a habilidade faz hoje%s" % [idx.size(),
		"" if velhas.is_empty() else " — " + "; ".join(velhas)])

	## A área serve para uma decisão só, e é bom que ela continue certa: folha
	## de alvo único toca no centro; folha de área toca em cada casa.
	var por_casa: Array[String] = []
	for id: String in idx:
		var d: Dictionary = idx[id]
		if bool(d.get("por_casa", false)) != (String(d.get("area", "")) != "alvo único"):
			por_casa.append(id)
	_ok(por_casa.is_empty(), "so folha de area toca casa por casa%s" % (
		"" if por_casa.is_empty() else " — " + ", ".join(por_casa)))


func _teste_folha_assenta_na_ancora() -> void:
	print("\n[a folha monta com os quadros, a densidade e a ancora do manifesto]")
	var pai := Node3D.new()
	add_child(pai)
	var id := "bill_fio_torto"
	_ok(Animacoes.tem(id), "a prova do escudo esta no indice")
	var d := Animacoes.dados(id)
	var s := Animacoes.tocar(pai, Vector3(2, 1, 3), id)
	_ok(s != null, "a folha monta")
	if s == null:
		pai.queue_free()
		return
	var ancora: Array = d["ancora"]
	var esperado := Vector2(float(d["largura"]) * 0.5 - float(ancora[0]),
		float(ancora[1]) - float(d["altura"]) * 0.5)
	_ok(s.hframes == int(d["quadros"]) and s.frame == 0,
		"um quadro por coluna da folha, comecando no primeiro (%d)" % s.hframes)
	_ok(s.offset.is_equal_approx(esperado),
		"o pe do efeito fica na ancora: offset %s, esperado %s" % [s.offset, esperado])
	_ok(is_equal_approx(s.pixel_size, UnitSprite3D.PIXEL / 2.0),
		"e o pixel e do tamanho do pixel dos herois")
	_ok(s.global_position.is_equal_approx(Vector3(2, 1, 3)), "no chao da casa pedida")
	_ok(Animacoes.tocar(pai, Vector3.ZERO, "habilidade_sem_folha") == null,
		"sem folha, nao monta nada")
	pai.queue_free()


func _teste_battlefx_toca_a_folha_primeiro() -> void:
	print("\n[o BattleFX toca a folha pelo id, e so quando ela existe]")
	var com := Node3D.new()
	add_child(com)
	BattleFX.habilidade(com, Vector3.ZERO, Color.WHITE, "escudo", "bill_fio_torto")
	var so_folha := com.get_child_count() == 1 and com.get_child(0) is Sprite3D
	_ok(so_folha, "com folha: um Sprite3D e nenhum pedaco procedural (%d filhos)" % com.get_child_count())
	com.queue_free()

	var sem := Node3D.new()
	add_child(sem)
	## Id fictício: desde que a f9 entregou as 109 folhas, toda habilidade real
	## tem a sua, e o caso "sem folha" só existe para o que ainda vai chegar.
	BattleFX.habilidade(sem, Vector3.ZERO, Color.WHITE, "escudo", "habilidade_ainda_sem_folha")
	var procedural := sem.get_child_count() > 1
	for n in sem.get_children():
		if n is Sprite3D:
			procedural = false
	_ok(procedural, "sem folha: o escudo procedural continua (%d pedacos)" % sem.get_child_count())
	sem.queue_free()

	var fonte := FileAccess.get_file_as_string(BATTLEFX)
	var i_folha := fonte.find("FOLHAS.tem(assinatura)")
	var i_assin := fonte.find("ASSINATURAS.has(assinatura)")
	_ok(i_folha >= 0 and i_assin >= 0 and i_folha < i_assin,
		"a folha vem antes das assinaturas procedurais no BattleFX")
