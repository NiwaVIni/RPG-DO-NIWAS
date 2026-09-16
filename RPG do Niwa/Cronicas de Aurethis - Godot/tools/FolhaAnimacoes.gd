extends Node3D

## As folhas DESENHADAS de habilidade lado a lado com o efeito procedural que
## elas substituem, no mesmo instante. Para o cliente comparar e aprovar.
##
##   godot --path . res://tools/FolhaAnimacoes.tscn -- --snap capturas/_animacoes_prova.png
##
## (Sem `--headless`: capturar quadro precisa de janela.)
##
## Linha de cima: a folha da f9 tocando pelo id, com a âncora no chão.
## Linha de baixo: o que o jogo mostrava antes para a mesma habilidade (o
## procedural da família que `BattleFX.fx_de` escolhe).
## Mesmo palco do `FolhaRemate`: chão escuro, câmera de cima, nada mais.

## Instante da foto, contado do começo dos efeitos. 0,30 s cai no quadro 4 das
## folhas (0,07 s por quadro) — perto do impacto de todas as provas.
const INSTANTE := 0.30
const ESPACO := 2.3
const Animacoes := preload("res://scripts/tactics3d/AnimacoesHabilidade.gd")

var _fx: Node3D = null


func _ready() -> void:
	_montar()
	await get_tree().process_frame
	var ids: Array = Animacoes.indice().keys()
	ids.sort()
	var n := ids.size()
	for i in range(n):
		var id := String(ids[i])
		var x := (float(i) - float(n - 1) * 0.5) * ESPACO
		var s := _habilidade(id)
		var cor := s.cor if s != null else Color.WHITE
		BattleFX.habilidade(_fx, Vector3(x, 0.0, -1.2), cor, BattleFX.fx_de(s) if s else "", id)
		## O procedural da mesma habilidade: sem id, o BattleFX nao acha folha.
		BattleFX.habilidade(_fx, Vector3(x, 0.0, 1.6), cor, BattleFX.fx_de(s) if s else "", "")
		print("  %-28s familia %-15s fx %s" % [id,
			String(Animacoes.dados(id).get("familia", "")), BattleFX.fx_de(s) if s else "?"])
	await get_tree().create_timer(INSTANTE).timeout
	if Snapshot.pedido():
		Snapshot.capturar_e_sair(self)
	else:
		await get_tree().create_timer(1.0).timeout
		get_tree().quit(0)


func _habilidade(id: String) -> TacticalSkill:
	var h := NodeCatalog.habilidade_do_grid(id)
	if not h.is_empty():
		return TacticalSkill.criar(h)
	for quem: String in Identidades.HEROIS:
		var ass: Dictionary = (Identidades.HEROIS[quem] as Dictionary).get("assinatura", {})
		if String(ass.get("id", "")) == id:
			return TacticalSkill.criar(ass)
	return null


func _montar() -> void:
	## Raiz `Node3D` e palco no viewport principal: ver `FolhaRemate._montar`,
	## onde uma raiz `Node` comum deixou a foto vazia.
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(18.0, 10.0)
	chao.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.20, 0.16)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chao.material_override = mat
	add_child(chao)

	var cam := Camera3D.new()
	cam.fov = 46.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 6.4, 8.6), Vector3(0.0, 0.6, 0.2), Vector3.UP)
	cam.current = true

	_fx = Node3D.new()
	add_child(_fx)
