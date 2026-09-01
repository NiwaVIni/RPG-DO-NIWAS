class_name VilaCena
extends Node

## A vila por dentro, jogável: o grupo anda, os moradores falam, a saída
## devolve ao mapa-múndi.
##
## Ela é montada e destruída inteira pelo `TacticsScene`, como um episódio. Não
## guarda estado entre visitas de propósito: uma vila que lembrasse de posições
## precisaria salvar isso em algum lugar, e não há nada aqui que valha um
## arquivo de save.
##
## ## O que é reusado, e por que isso importa mais do que parece
##
## Chão: `BattleGrid`, a partir da mesma arte ASCII de `TerrainMaps`.
## Relevo: `TerrainBuilder`. Câmera: `TacticsCamera`. Bonecos: `UnitSprite3D`.
## Render: o mesmo SubViewport de resolução baixa ampliado com filtro nearest.
##
## Nada disso é economia de linha. É o que garante que a vila tenha a MESMA
## cara do combate — mesmo pixel, mesma altura de degrau, mesmo boneco, mesma
## sombra. Um segundo pipeline de cenário daria ao jogo dois lugares que
## parecem de jogos diferentes, e o corte entre eles é justamente o momento em
## que o jogador está atento à passagem.
##
## ## O que a vila NÃO tem
##
## Loja e missão ficaram fora desta rodada por decisão do cliente. Não há
## esboço delas aqui: código de loja desligado é código que ninguém testa e que
## alguém acha ligado depois.

## O jogador saiu da vila — pela casa de saída ou desistindo.
signal saiu

## Altura alvo do render 3D, em linhas. O mesmo número da batalha
## (`TacticsScene.ALTURA_RETRO`), e escrito aqui de novo em vez de importado
## porque as duas cenas não se conhecem: a vila é montada como filha, e depender
## de uma constante da mãe amarraria a ordem de carga das duas.
const ALTURA_RETRO := 540.0

var id := ""
var grade: BattleGrid = null
var terreno: TerrainBuilder = null
var cam: TacticsCamera = null
var hud: VilaHUD = null

var _retro: SubViewportContainer = null
var _mundo: SubViewport = null
var _fator := 1
var _bonecos := {}  ## id do npc -> UnitSprite3D
var _lider: UnitSprite3D = null
var _unidade: TacticalUnit = null


## Monta a vila `qual`. `quem` é o líder do grupo, para o boneco que anda pela
## praça ser o mesmo que o jogador vê no combate — e não um avatar genérico que
## desmentiria a party inteira.
func montar(qual: String, quem: TacticalUnit) -> void:
	id = qual
	grade = Vilas.grade(qual)
	_unidade = quem
	_montar_render()
	_montar_mundo()
	_montar_gente()
	_montar_hud()
	get_viewport().size_changed.connect(_ajustar_render)
	_ajustar_render()


func _montar_render() -> void:
	_retro = SubViewportContainer.new()
	_retro.stretch = true
	_retro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_retro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retro)

	_mundo = SubViewport.new()
	_mundo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mundo.handle_input_locally = false
	_mundo.msaa_3d = Viewport.MSAA_DISABLED
	_mundo.positional_shadow_atlas_size = 4096
	_retro.add_child(_mundo)


## O rebaixamento é por `stretch_shrink`, e o fator é sempre INTEIRO: fator
## quebrado dá pixel retangular e a imagem cintila ao girar a câmera.
func _ajustar_render() -> void:
	if _retro == null or not is_inside_tree():
		return
	var tela := get_viewport().get_visible_rect().size
	if tela.y <= 0.0:
		return
	_fator = clampi(int(roundf(tela.y / ALTURA_RETRO)), 1, 4)
	_retro.stretch_shrink = _fator


func _montar_mundo() -> void:
	terreno = TerrainBuilder.new()
	terreno.name = "Terreno"
	_mundo.add_child(terreno)
	## O bioma vem do POVOADO, e tem de ser dito antes de construir.
	##
	## Sem esta linha o construtor pergunta a `TerrainMaps` — o catalogo dos
	## campos de batalha, onde vila nenhuma esta escrita — e cai calado no bioma
	## padrao dele, que e ruina. Era esse o motivo de as casas da praca sairem
	## como colunas quebradas: o cenario certo existia e ninguem o escolhia.
	terreno.definir_bioma(Vilas.bioma(id))
	terreno.construir(grade)

	cam = TacticsCamera.new()
	cam.name = "Camera"
	_mundo.add_child(cam)
	var camera := Camera3D.new()
	camera.current = true
	cam.add_child(camera)
	cam.montar(camera, terreno)
	## A vila nao tem faixa preta embaixo — o rodape dela e uma linha de dica.
	## Sem dizer isto, ela herda o desvio medido contra a tira opaca do combate
	## e gasta o terco de baixo da tela escondendo uma HUD que nao esta la.
	cam.definir_desvio_hud(TacticsCamera.DESVIO_SEM_FAIXA)

	_montar_luz()


## A mesma luz de fim de tarde do combate. A vila é o mesmo mundo e a mesma
## hora do dia; iluminá-la diferente diria ao jogador que ele mudou de lugar
## mais do que mudou.
func _montar_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sol.light_energy = 1.75
	sol.light_color = Color(1.0, 0.94, 0.84)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 42.0
	sol.directional_shadow_blend_splits = true
	_mundo.add_child(sol)

	var preenche := DirectionalLight3D.new()
	preenche.rotation_degrees = Vector3(-28.0, 132.0, 0.0)
	preenche.light_energy = 0.42
	preenche.light_color = Color(0.68, 0.76, 0.94)
	_mundo.add_child(preenche)

	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.11, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.40, 0.44, 0.56)
	env.ambient_light_energy = 0.60
	amb.environment = env
	_mundo.add_child(amb)


func _montar_gente() -> void:
	var v := Vilas.obter(id)

	for n: Dictionary in v.get("npcs", []):
		var u := _morador(n)
		var b := UnitSprite3D.new()
		b.name = "NPC_" + String(n["id"])
		_mundo.add_child(b)
		b.montar(u, terreno)
		grade.colocar(u, u.cell)
		_bonecos[String(n["id"])] = b

	## O líder entra por último, para ficar por cima na ordem de desenho quando
	## empatar profundidade com um morador na mesma linha.
	_unidade.cell = Vector2i(v["entrada"])
	_unidade.facing = Vector2i(0, 1)
	_lider = UnitSprite3D.new()
	_lider.name = "Lider"
	_mundo.add_child(_lider)
	_lider.montar(_unidade, terreno)
	_lider.marcar_ativo(true)
	grade.colocar(_unidade, _unidade.cell)

	cam.focar_unidade(terreno.topo(_unidade.cell))


## O morador como `TacticalUnit`. Ele nunca luta: não tem perícia, não entra em
## ordem de turno e ninguém lhe pergunta o HP. Ser uma `TacticalUnit` mesmo
## assim é o que o faz ocupar casa no `BattleGrid` — e ocupar casa é o que
## impede o jogador de atravessar uma pessoa, sem uma segunda regra de colisão
## escrita só para a vila.
func _morador(n: Dictionary) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = String(n["nome"])
	u.palette_key = String(n["paleta"])
	u.is_ally = true  ## "não é inimigo": o desenho vem de `PALETAS`, e não de `PALETAS_INIMIGO`
	u.cell = Vector2i(n["cell"])
	## Cada morador olha para a entrada. Uma praça em que todos encaram o mesmo
	## rumo lê como fila; encarando quem chega, lê como gente parada de frente.
	u.facing = _rumo(u.cell, Vector2i(Vilas.obter(id)["entrada"]))
	## Semente estável: o mesmo morador tem o mesmo balanço a cada visita. Com
	## semente aleatória a vila mudava de cara entre duas entradas seguidas.
	u.visual_seed = abs(String(n["id"]).hash()) % 1000
	return u


## O cardeal que aponta de `de` para `para`. Sempre um dos quatro: a diagonal
## não existe no jogo de grade, e devolver diagonal aqui faria o desenho cair
## fora da tabela de vistas.
static func _rumo(de: Vector2i, para: Vector2i) -> Vector2i:
	var d := para - de
	if d == Vector2i.ZERO:
		return Vector2i(0, 1)
	if absi(d.x) >= absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y))


func _montar_hud() -> void:
	hud = VilaHUD.new()
	hud.name = "VilaHUD"
	add_child(hud)
	var regiao := MundoMapa.regiao_da_vila(id)
	hud.nomear(String(MundoMapa.vila_de(regiao).get("nome", id)))
	hud.caixa.terminou.connect(_fala_terminou)


## --- Entrada ---

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		_tecla(evento as InputEventKey)


func _tecla(e: InputEventKey) -> void:
	## Enquanto alguém fala, o teclado inteiro pertence à caixa. Deixar o grupo
	## andar durante a fala poria o jogador longe de quem está falando com ele,
	## e a conversa seguiria vinda do outro lado da praça.
	if hud.caixa.aberta():
		match e.keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				hud.caixa.avancar()
			KEY_ESCAPE, KEY_BACKSPACE:
				hud.caixa.fechar()
		get_viewport().set_input_as_handled()
		return

	match e.keycode:
		KEY_Q:
			cam.girar(-1)
		KEY_E:
			cam.girar(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_falar()
		KEY_ESCAPE, KEY_BACKSPACE:
			sair()
		_:
			var passo := Vector2i.ZERO
			match e.keycode:
				KEY_UP, KEY_W: passo = Vector2i(0, 1)
				KEY_DOWN, KEY_S: passo = Vector2i(0, -1)
				KEY_LEFT, KEY_A: passo = Vector2i(-1, 0)
				KEY_RIGHT, KEY_D: passo = Vector2i(1, 0)
			if passo != Vector2i.ZERO:
				## A seta é lida na tela e traduzida para a grade pela câmera:
				## com a câmera girada, "para cima" tem de continuar sendo para
				## o alto da tela. Sem esta tradução, girar a câmera troca o
				## significado das quatro setas de uma vez.
				_andar(cam.direcao_de_tela(passo))
	get_viewport().set_input_as_handled()


func _andar(dir: Vector2i) -> void:
	if dir == Vector2i.ZERO or _lider == null:
		return
	## Virar vem antes de andar, e acontece mesmo quando o passo é recusado.
	## Empurrar contra uma parede tem de virar o boneco: é assim que o jogador
	## se alinha a um morador que está no canto.
	_unidade.facing = dir
	var destino := _unidade.cell + dir
	if not _pode_pisar(destino):
		_atualizar_dica()
		return
	grade.remover(_unidade)
	_unidade.cell = destino
	grade.colocar(_unidade, destino)
	_lider.ir_para(destino)
	cam.focar_unidade(terreno.topo(destino))

	if destino == Vector2i(Vilas.obter(id)["saida"]):
		sair()
		return
	_atualizar_dica()


func _pode_pisar(c: Vector2i) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c):
		return false
	if not grade.livre(c):
		return false
	## O mesmo degrau da batalha. Uma vila em que se escala parede seria uma
	## vila que só existe fora do combate.
	return absi(grade.altura(c) - grade.altura(_unidade.cell)) <= BattleGrid.DEGRAU_MAXIMO


## Fala com quem estiver na casa da frente. Só a da frente: falar com qualquer
## vizinho faria o jogador puxar conversa de costas, e a direção é justamente o
## que ele acabou de escolher com a seta.
func _falar() -> void:
	var alvo := _unidade.cell + _unidade.facing
	var n := Vilas.npc_em(id, alvo)
	if n.is_empty():
		return
	var b: UnitSprite3D = _bonecos.get(String(n["id"]))
	if b != null and b.unidade != null:
		## Quem fala vira para quem chegou. É a única vez que um morador se
		## mexe, e é o que separa "cenário com gente pintada" de "gente".
		b.unidade.facing = _rumo(b.unidade.cell, _unidade.cell)
	hud.esconder_dica(true)
	hud.caixa.abrir(Falas.conversa(String(n["dialogo"])))


func _fala_terminou() -> void:
	hud.esconder_dica(false)
	_atualizar_dica()


## O rodapé diz o que dá para fazer daqui, e muda conforme o grupo anda. Uma
## linha de comandos fixa é decoração; esta é informação.
func _atualizar_dica() -> void:
	var frente := _unidade.cell + _unidade.facing
	var n := Vilas.npc_em(id, frente)
	if not n.is_empty():
		hud.dizer("Enter falar com %s   ·   Q/E girar   ·   Esc sair" % String(n["nome"]))
		return
	if frente == Vector2i(Vilas.obter(id)["saida"]):
		hud.dizer("Um passo à frente sai da vila   ·   Q/E girar   ·   Esc sair")
		return
	hud.dizer("Setas/WASD andar   ·   Q/E girar a câmera   ·   Enter falar   ·   Esc sair")


func sair() -> void:
	## Tira o grupo do tabuleiro antes de desmontar: a `TacticalUnit` do líder
	## sobrevive a esta cena — é a mesma que volta ao combate — e sair daqui
	## deixando-a registrada numa grade destruída é como um bug nasce três telas
	## depois.
	if grade != null and _unidade != null:
		grade.remover(_unidade)
	saiu.emit()
