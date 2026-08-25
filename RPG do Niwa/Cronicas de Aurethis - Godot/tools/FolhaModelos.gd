extends Node3D

## Folha de contato dos modelos 3D.
##
## Existe pelo mesmo motivo da folha de sprites: julgar arte por captura de jogo
## não funciona. Em batalha o personagem aparece com dois centímetros de tela,
## de cima, meio escondido pelo HUD — dá para ver que "tem alguém ali" e nada
## mais. Erro de silhueta, elmo cobrindo o rosto, arma que lê como outra coisa:
## tudo isso só aparece com o modelo grande, em fundo neutro e em pose parada.
##
## Uso:
##   godot --path . tools/FolhaModelos.tscn -- --snap folha.png
##   godot --path . tools/FolhaModelos.tscn -- --snap folha.png --pose ataque
##   godot --path . tools/FolhaModelos.tscn -- --snap folha.png --giro 180

## Espaço entre um modelo e o seguinte. Largo o bastante para arma comprida não
## invadir o vizinho.
const PASSO := 1.5
## Quantos modelos por fileira. Sete deixa cada um com espaço suficiente na tela
## para dar para ver o rosto — que é a coisa que mais falhou nas versões
## anteriores e a que menos aparece numa foto de jogo.
const COLUNAS := 7
## Distância entre fileiras.
const FILEIRA := 2.05

var _modelos: Array[CharacterModel3D] = []


func _ready() -> void:
	var pose := Snapshot.arg("--pose", "parado")
	## 180 por padrão: o modelo encara -Z, e a câmera da folha está em +Z. Sem
	## isso a folha inteira sairia de costas.
	var giro := float(Snapshot.arg("--giro", "180"))

	_iluminar()

	var elenco: Array[TacticalUnit] = []
	for id in BuildLibrary.ids():
		elenco.append(UnitFactory.do_personagem(_nome_de(id), id, 8))
	for familia in ["Ecos", "Chefes", "Guardioes de Pedra", "Trapaceiros das Sombras", "Wyrms"]:
		elenco.append(_inimigo_de(familia))

	var linhas := int(ceil(float(elenco.size()) / float(COLUNAS)))
	var largura := float(COLUNAS - 1) * PASSO
	for i in range(elenco.size()):
		var coluna := i % COLUNAS
		var linha := i / COLUNAS
		var m := CharacterModel3D.new()
		add_child(m)
		m.montar(elenco[i])
		## Fileira de cima primeiro: a de baixo fica na frente no eixo Z para
		## nenhuma perna sumir atrás do vizinho de trás.
		m.position = Vector3(float(coluna) * PASSO - largura * 0.5,
			float(linhas - 1 - linha) * FILEIRA, float(linha) * 0.6)
		m.rotation_degrees.y = giro
		m.definir_pose(pose)
		_modelos.append(m)
		_plaqueta(elenco[i], m.position, m.total_de_triangulos())

	_camera(largura, linhas)

	## Deixa as juntas assentarem antes de fotografar. A pose é interpolada, e
	## capturar no primeiro quadro pegaria todo mundo ainda no meio do caminho.
	for _i in range(24):
		await get_tree().process_frame

	_relatar()

	if Snapshot.pedido():
		await get_tree().create_timer(0.4).timeout
		Snapshot.capturar_e_sair(self)


## Nome só para a semente visual variar entre as builds; não vai para o jogo.
func _nome_de(id: String) -> String:
	return id.capitalize()


func _inimigo_de(familia: String) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = familia
	u.is_ally = false
	u.palette_key = "inimigo_" + familia.to_lower().replace(" ", "_")
	u.visual_seed = hash(familia)
	return u


func _iluminar() -> void:
	## Luz de três pontos, chapada. A iluminação por vértice do shader não faz
	## degradê dentro do polígono, então o que separa uma face da outra é o
	## ângulo — e para isso é preciso luz vindo de lados diferentes.
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-34.0, -38.0, 0.0)
	sol.light_energy = 1.35
	add_child(sol)

	var contra := DirectionalLight3D.new()
	contra.rotation_degrees = Vector3(-16.0, 148.0, 0.0)
	contra.light_energy = 0.42
	contra.light_color = Color(0.72, 0.80, 1.0)
	add_child(contra)

	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.14, 0.13, 0.18)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.54, 0.66)
	env.ambient_light_energy = 0.9
	amb.environment = env
	add_child(amb)


func _camera(largura: float, linhas: int) -> void:
	var cam := Camera3D.new()
	## Ortográfica de propósito: numa folha de contato, perspectiva faria os
	## modelos das pontas parecerem tortos e a comparação entre eles morreria.
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	## Travar pela LARGURA: o número de colunas é fixo e é ele que tem que caber.
	## Travando pela altura (o padrão), a folha encolheria conforme a janela e a
	## foto sairia com o elenco do tamanho de formiga — foi o que aconteceu na
	## primeira tentativa.
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = largura + PASSO * 1.15
	var meio := float(linhas - 1) * FILEIRA * 0.5 + CharacterModel3D.ALTURA * 0.5
	cam.position = Vector3(0.0, meio, 9.0)
	cam.current = true
	add_child(cam)


func _plaqueta(u: TacticalUnit, onde: Vector3, tris: int) -> void:
	var r := Label3D.new()
	r.text = "%s\n%d tri" % [u.palette_key.replace("inimigo_", "* "), tris]
	r.font_size = 48
	r.pixel_size = 0.0016
	r.position = onde + Vector3(0.0, -0.16, 0.0)
	r.modulate = Color(0.92, 0.92, 0.98)
	r.outline_size = 12
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(r)


## Relatório de contagem. O orçamento é a parte do estilo que dá para conferir
## sem olhar. O teto de 420 é o topo real da faixa da época para personagem de
## batalha; passar disso arredonda o corpo e o visual escorrega para fora do
## estilo.
func _relatar() -> void:
	var total := 0
	var pior := 0
	print("\n[contagem de triangulos por modelo]")
	for m in _modelos:
		var t := m.total_de_triangulos()
		total += t
		pior = maxi(pior, t)
		var marca := "  " if t <= 420 else "!!"
		print("%s %-28s %4d tri" % [marca, m.unidade.palette_key, t])
	print("  total do elenco: %d | maior: %d" % [total, pior])
	if pior > 420:
		print("  AVISO: algum modelo passou do orcamento de 420 triangulos.")
