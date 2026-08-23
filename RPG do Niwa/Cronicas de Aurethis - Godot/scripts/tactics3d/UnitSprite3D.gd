class_name UnitSprite3D
extends Node3D

## A unidade vista em campo: o modelo 3D, a sombra no chão e as animações curtas
## de combate.
##
## Divisão de responsabilidade: este nó só sabe MOSTRAR. Ele nunca decide se um
## golpe acertou nem move a unidade na grade — recebe ordens da cena e devolve
## sinal quando a animação acaba. Foi assim que deu para rodar a batalha inteira
## sem janela nos testes.
##
## Antes daqui morava um billboard 2D. A troca para modelo articulado
## (CharacterModel3D) manteve a interface inteira de propósito: a cena continua
## chamando `andar`, `golpear`, `conjurar`, `apanhar` e `cair` do mesmo jeito.
## O que mudou por dentro é que a direção que a unidade encara agora é rotação
## de corpo, não troca de desenho — e as poses são interpoladas.

signal animacao_terminou()

## Balanço parado. Pequeno de propósito — é para a unidade não parecer congelada,
## não para chamar atenção.
const BOB_ALTURA := 0.026
const BOB_PERIODO := 2.2
## Segundos por quadro do vaivem parado. Lento: respiracao, nao agitacao.
const IDLE_QUADRO := 0.62
## Segundos por quadro da caminhada.
const PASSO_QUADRO := 0.17
## O ativo respira mais forte, e é assim que se acha quem é a vez sem HUD.
const BOB_ATIVO := 2.6

const VEL_PASSO := 5.2
## Velocidade com que o corpo gira para a direção nova. Rápido, mas não
## instantâneo: ver o personagem VIRAR é o que denuncia que ele foi pego pelas
## costas.
const VEL_GIRO := 11.0

var unidade: TacticalUnit = null
var terreno: TerrainBuilder = null

var _modelo: CharacterModel3D = null
var _sombra: MeshInstance3D = null
var _base := Vector3.ZERO
var _fase := 0.0
var _ativo := false
var _andando := false
var _flash := 0.0
var _fade := 1.0
## Deslocamento momentâneo do golpe (avanço e recuo).
var _empurrao := Vector3.ZERO

## Pose atual e trava temporaria. `_pose_presa` segura uma pose de acao pelo
## tempo do golpe; sem isso o vaivem parado voltaria no meio da animacao.
var _pose := "parado"
var _pose_presa := 0.0
var _giro_alvo := 0.0


func montar(u: TacticalUnit, terra: TerrainBuilder) -> void:
	unidade = u
	terreno = terra

	_sombra = MeshInstance3D.new()
	var disco := QuadMesh.new()
	disco.size = Vector2(0.80, 0.80)
	_sombra.mesh = disco
	_sombra.rotation_degrees.x = -90.0
	_sombra.position.y = 0.012
	_sombra.material_override = _material_sombra()
	add_child(_sombra)

	_modelo = CharacterModel3D.new()
	add_child(_modelo)
	_modelo.montar(u)

	_fase = float(u.visual_seed % 100) * 0.06  ## dessincroniza o balanço do elenco
	_giro_alvo = _angulo_de(u.facing)
	_modelo.rotation.y = _giro_alvo
	ir_para(u.cell, true)


## Sombra: um disco escuro e macio desenhado em código. Redonda porque a
## silhueta muda com o ângulo e uma sombra fiel ficaria nervosa.
func _material_sombra() -> StandardMaterial3D:
	var tam := 32
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	for y in range(tam):
		for x in range(tam):
			var d := Vector2(float(x) - 15.5, float(y) - 15.5).length() / 15.5
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(0, 0, 0, pow(a, 1.6) * 0.55))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	## Sem escrita de profundidade: a sombra é decalque, não deve recortar o
	## modelo de quem passa por cima dela.
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.no_depth_test = false
	return m


func ir_para(c: Vector2i, imediato := false) -> void:
	_base = terreno.topo(c)
	if imediato:
		position = _base


func marcar_ativo(v: bool) -> void:
	_ativo = v


## Altura de referência para a cena ancorar número de dano e efeito.
func altura_efeito() -> float:
	return CharacterModel3D.ALTURA * 1.05


## Troca a pose. `segurar` mantem ela por N segundos, ignorando o vaivem parado —
## e o que faz o golpe ter forma de golpe do inicio ao fim.
func definir_pose(nome: String, segurar := 0.0) -> void:
	_pose = nome
	if segurar > 0.0:
		_pose_presa = segurar
	if _modelo != null:
		_modelo.definir_pose(nome)


## --- Animações ---

## Caminhada tile a tile. Não corta caminho em linha reta de propósito: ver o
## corpo dobrar a esquina é o que faz o custo de movimento parecer real.
func andar(rota: Array) -> void:
	if rota.size() <= 1:
		animacao_terminou.emit()
		return
	_andando = true
	definir_pose("andar_a")
	var tw := create_tween()
	for i in range(1, rota.size()):
		var destino: Vector3 = terreno.topo(rota[i])
		var passo: Vector3 = destino - terreno.topo(rota[i - 1])
		var tempo := passo.length() / VEL_PASSO
		## Subir degrau custa mais tempo que andar no plano — dá peso ao relevo.
		if absf(passo.y) > 0.01:
			tempo *= 1.45
		tw.tween_callback(func(): _virar_para_passo(rota[i] - rota[i - 1]))
		tw.tween_property(self, "_base", destino, tempo).set_trans(Tween.TRANS_LINEAR)
	tw.tween_callback(func():
		_andando = false
		definir_pose("parado")
		animacao_terminou.emit())


## Avanço curto, golpe, recuo. É a coreografia inteira de um ataque físico: o
## impacto quem marca é o flash e o número, não um deslocamento grande.
func golpear(direcao: Vector3, forca := 1.0) -> void:
	var dir := direcao.normalized() if direcao.length() > 0.01 else Vector3.FORWARD
	definir_pose("ataque", 0.46)
	var tw := create_tween()
	tw.tween_property(self, "_empurrao", dir * 0.10, 0.10).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_empurrao", dir * (0.42 * forca), 0.07).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.05)
	tw.tween_property(self, "_empurrao", Vector3.ZERO, 0.22).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(func(): animacao_terminou.emit())


## Conjurar: agacha e sobe. Sem deslocamento lateral, para ler diferente de
## ataque físico mesmo sem o efeito ainda ter aparecido.
func conjurar() -> void:
	definir_pose("magia", 0.62)
	var tw := create_tween()
	tw.tween_property(self, "_empurrao", Vector3(0, -0.14, 0), 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_empurrao", Vector3(0, 0.20, 0), 0.16).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_empurrao", Vector3.ZERO, 0.24).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): animacao_terminou.emit())


## Tomar dano: recua e pisca branco.
func apanhar(de: Vector3) -> void:
	_flash = 1.0
	definir_pose("dano", 0.34)
	var dir := (global_position - de)
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.BACK
	var tw := create_tween()
	tw.tween_property(self, "_empurrao", dir * 0.22, 0.08).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_empurrao", Vector3.ZERO, 0.26).set_trans(Tween.TRANS_ELASTIC)


func curar_efeito() -> void:
	_flash = 0.8


## Comemoração de vitória, para a cena chamar no fim.
func comemorar() -> void:
	definir_pose("vitoria", 3.0)


## Queda: o corpo tomba de lado, afunda e desbota. O nó só é liberado no fim,
## para a cena não precisar coordenar o tempo disso.
func cair() -> void:
	definir_pose("dano", 9.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_modelo, "rotation_degrees:z", 82.0, 0.55).set_trans(Tween.TRANS_BACK)
	## Descer junto: tombado, o corpo tem que encostar no chão, senão fica
	## deitado no ar.
	tw.tween_property(_modelo, "position:y", -CharacterModel3D.ALTURA * 0.32, 0.55).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_sombra, "scale", Vector3(1.25, 1.0, 1.25), 0.55)
	tw.chain().tween_property(self, "_fade", 0.0, 0.35)
	tw.chain().tween_callback(func():
		animacao_terminou.emit()
		queue_free())


## --- Quadro a quadro ---

func _process(delta: float) -> void:
	_fase += delta

	_atualizar_pose(delta)

	## Balanço parado. Some enquanto anda, senão o passo fica saltitante.
	var bob := 0.0
	if not _andando:
		var ritmo := BOB_PERIODO / (BOB_ATIVO if _ativo else 1.0)
		bob = sin(_fase * TAU / ritmo) * BOB_ALTURA * (1.6 if _ativo else 1.0)

	position = _base + _empurrao + Vector3(0.0, bob, 0.0)
	## A sombra fica colada no chão: ela não acompanha o balanço nem o empurrão
	## vertical, senão o personagem parece flutuar junto com ela.
	if _sombra:
		_sombra.global_position = Vector3(global_position.x, _base.y + 0.012, global_position.z)

	_atualizar_giro(delta)
	_atualizar_tinta(delta)


## Gira o corpo para a direção da grade. Interpolação por caminho curto
## (`lerp_angle`), senão virar de 350° para 10° daria uma pirueta completa.
func _atualizar_giro(delta: float) -> void:
	if unidade == null or _modelo == null:
		return
	_giro_alvo = _angulo_de(unidade.facing)
	var t := 1.0 - exp(-VEL_GIRO * delta)
	_modelo.rotation.y = lerp_angle(_modelo.rotation.y, _giro_alvo, t)


## O modelo olha para -Z quando não está girado; esta é a rotação que leva -Z
## até a direção pedida.
static func _angulo_de(f: Vector2i) -> float:
	if f == Vector2i.ZERO:
		return 0.0
	return atan2(-float(f.x), -float(f.y))


func _atualizar_tinta(delta: float) -> void:
	if _modelo == null:
		return
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 3.4)
	var c := Color(1, 1, 1, _fade)
	if _flash > 0.0:
		c = Color(1.0 + 2.0 * _flash, 1.0 + 2.0 * _flash, 1.0 + 2.0 * _flash, _fade)
	_modelo.tingir(c)


func _virar_para_passo(passo: Vector2i) -> void:
	if unidade != null and passo != Vector2i.ZERO:
		unidade.facing = Vector2i(signi(passo.x), signi(passo.y)) if absi(passo.x) >= absi(passo.y) else Vector2i(0, signi(passo.y))


## Cicla os quadros de vaivem e de caminhada, e solta a pose presa quando o
## tempo dela acaba.
func _atualizar_pose(delta: float) -> void:
	if _pose_presa > 0.0:
		_pose_presa = maxf(0.0, _pose_presa - delta)
		if _pose_presa > 0.0:
			return
		definir_pose("parado")
		return

	var alvo := ""
	if _andando:
		alvo = "andar_a" if int(_fase / PASSO_QUADRO) % 2 == 0 else "andar_b"
	else:
		## Quem esta na vez respira mais rapido. E como se acha o personagem
		## ativo sem precisar olhar para o HUD.
		var ritmo := IDLE_QUADRO / (1.7 if _ativo else 1.0)
		alvo = "parado" if int(_fase / ritmo) % 2 == 0 else "parado2"

	if alvo != _pose:
		definir_pose(alvo)
