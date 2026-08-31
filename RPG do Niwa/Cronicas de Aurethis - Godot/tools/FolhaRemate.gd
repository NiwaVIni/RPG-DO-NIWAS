extends Node

## Dois remates que colidem, lado a lado, e um NÚMERO dizendo se dá para
## separá-los.
##
## A pergunta é a que a direção fez: *Ymira e Ondina, os dois remates de gelo em
## losango — o jogador consegue dizer qual é qual sem ler o texto?* Isso não se
## responde olhando e achando que sim. Olhar é o último passo, não o primeiro.
##
## ## O que ela mede
##
## Toca o efeito A e o efeito B nas MESMAS condições — mesma câmera, mesma
## posição, mesmo fundo, mesmos instantes — e compara os quadros par a par.
## O número é a fração de pixels que diferem além de um limiar de cor.
##
## Isso mede DIFERENÇA, que é necessária e não suficiente: dois efeitos podem
## diferir em muitos pixels e ainda assim ler como "a mesma coisa piscando".
## Por isso a folha também sai em imagem, com os dois em cima um do outro, e a
## imagem é que fecha a conferência.
##
##   godot --path . res://tools/FolhaRemate.tscn
##
## (Sem `--headless`: capturar quadro precisa de janela.)
##
## ## O que este instrumento NÃO responde
##
## Se o efeito é BONITO, se combina com o resto do jogo, ou se o jogador vai
## entender o que ele significa. Ele responde uma coisa só: os dois são
## distinguíveis a olho no mesmo instante. **Verde aqui não é licença para não
## olhar a folha.**

## Os pares que dividem elemento, cor e forma de área. Vem de `BattleFX`, e não
## copiado: uma lista própria mente no dia em que alguém mexer só de um lado.
const PARES := [
	["pyrrhus_incendio_curto", "sable_forno", "chama"],
	["ondina_mare_alta", "ymira_inverno", "gelo"],
	["sela_coro_final", "tobias_ultimo_capitulo", "eco"],
]

## Instantes em que cada efeito é fotografado, contados do começo dele.
##
## Três e não um: um efeito pode ser idêntico ao outro no pico e diferente na
## abertura, e é a abertura que o jogador vê primeiro. Medir só o pico premiaria
## exatamente o defeito que a folha existe para achar.
const INSTANTES := [0.10, 0.26, 0.48]

## Quanto dois pixels precisam diferir para contar como diferentes. 0.12 em
## distância de cor: abaixo disso é ruído de amostragem da mesma forma.
const LIMIAR := 0.12

## Abaixo disto os dois são "a mesma coisa em cores diferentes".
const MINIMO_ACEITAVEL := 0.10

var _viewport: SubViewport = null
var _fx: Node3D = null


func _ready() -> void:
	_montar()
	await get_tree().process_frame
	await _medir_tudo()
	get_tree().quit(0)


## Um palco mínimo: chão escuro, câmera de cima como a do jogo, e nada mais.
##
## Nada mais é o ponto. Se houvesse terreno, sprite ou HUD no quadro, a fração
## de pixels diferentes seria diluída pelo que os dois efeitos têm em comum e
## que não é efeito nenhum — o número mediria o palco.
func _montar() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(320, 240)
	_viewport.transparent_bg = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	## Mundo próprio: sem isto o SubViewport compartilha o mundo da cena, que
	## aqui está vazio, e as fotos saem pretas.
	_viewport.own_world_3d = true
	add_child(_viewport)

	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(14.0, 14.0)
	chao.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.10, 0.13)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chao.material_override = mat
	_viewport.add_child(chao)

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 5.2, 5.2)
	cam.look_at_from_position(Vector3(0.0, 5.2, 5.2), Vector3.ZERO, Vector3.UP)
	cam.fov = 42.0
	_viewport.add_child(cam)

	_fx = Node3D.new()
	_viewport.add_child(_fx)


func _medir_tudo() -> void:
	var linhas: Array[Array] = []
	var reprovados: Array[String] = []
	print("\n[os remates que colidiam, medidos]")
	for par in PARES:
		var a := String(par[0])
		var b := String(par[1])
		var familia := String(par[2])
		var cor := _cor_da_familia(familia)

		var quadros_a := await _fotografar(a, familia, cor)
		var quadros_b := await _fotografar(b, familia, cor)
		linhas.append(quadros_a)
		linhas.append(quadros_b)

		var pior := 1.0
		var partes: Array[String] = []
		for i in range(INSTANTES.size()):
			var d := _diferenca(quadros_a[i], quadros_b[i])
			partes.append("%.0f%%" % (d * 100.0))
			pior = minf(pior, d)
		var marca := "" if pior >= MINIMO_ACEITAVEL else "   <<< NAO SEPARAM"
		print("  %-22s x %-24s [%s]  pior %.0f%%%s" % [
			a, b, ", ".join(partes), pior * 100.0, marca])
		if pior < MINIMO_ACEITAVEL:
			reprovados.append("%s x %s" % [a, b])

	if reprovados.is_empty():
		print("  os tres pares separam nos tres instantes.")
	else:
		printerr("  %d par(es) ainda leem como o mesmo efeito." % reprovados.size())
	_gravar(linhas)


## A cor que o jogo daria a esta família, lida do catálogo real.
##
## Copiar uma cor bonita aqui faria a folha medir um efeito que ninguém joga.
func _cor_da_familia(familia: String) -> Color:
	for id in NodeCatalog.HABILIDADES.keys():
		var d: Dictionary = NodeCatalog.HABILIDADES[id]
		if String(d.get("fx", "")) == familia:
			return Color(d.get("cor", Color.WHITE))
	return Color.WHITE


## Dispara um efeito e devolve um quadro por instante da lista.
func _fotografar(assinatura: String, familia: String, cor: Color) -> Array[Image]:
	for c in _fx.get_children():
		c.queue_free()
	await get_tree().process_frame

	BattleFX.habilidade(_fx, Vector3.ZERO, cor, familia, assinatura)
	var saida: Array[Image] = []
	var passado := 0.0
	for t: float in INSTANTES:
		await get_tree().create_timer(t - passado).timeout
		passado = t
		await RenderingServer.frame_post_draw
		saida.append(_viewport.get_texture().get_image())
	return saida


## Fração de pixels que diferem além do limiar.
func _diferenca(a: Image, b: Image) -> float:
	if a == null or b == null or a.get_size() != b.get_size():
		return 0.0
	var n := 0
	var total := a.get_width() * a.get_height()
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			var d := absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b)
			if d > LIMIAR:
				n += 1
	return float(n) / maxf(1.0, float(total))


func _gravar(linhas: Array[Array]) -> void:
	if linhas.is_empty():
		return
	var l := linhas[0][0].get_width()
	var a := linhas[0][0].get_height()
	var folha := Image.create_empty(l * INSTANTES.size(), a * linhas.size(),
		false, Image.FORMAT_RGBA8)
	for i in range(linhas.size()):
		for j in range(linhas[i].size()):
			folha.blit_rect(linhas[i][j], Rect2i(0, 0, l, a), Vector2i(l * j, a * i))
	DirAccess.make_dir_recursive_absolute("res://capturas")
	var caminho := ProjectSettings.globalize_path("res://capturas/folha_remate.png")
	if folha.save_png(caminho) == OK:
		print("  folha -> res://capturas/folha_remate.png")
		print("  (duas linhas por par: em cima o primeiro, embaixo o segundo)")
