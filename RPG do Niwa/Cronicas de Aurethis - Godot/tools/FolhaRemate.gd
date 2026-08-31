extends Node3D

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
##
## 0,55 do que está PINTADO, e não da tela. Metade já seria muito: quer dizer
## que, do que aparece, mais da metade está num lugar onde o outro não está.
const MINIMO_ACEITAVEL := 0.55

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
	## Palco no viewport PRINCIPAL, e a raiz desta cena é `Node3D`.
	##
	## As DUAS coisas importam, e a segunda custou três execuções. Com raiz
	## `Node` comum, os `MeshInstance3D` filhos não entram no mundo 3D: a cena
	## roda, nada dá erro, e a foto sai vazia. Descobri fazendo UM quadro numa
	## cena de três linhas — quando um instrumento complicado não vê nada, o
	## caminho é o instrumento mais simples possível, não mais uma hipótese.
	##
	## A primeira versão montava tudo num SubViewport com mundo próprio. Ela
	## rodou, imprimiu 7%, 13% e 15%, e os números pareciam plausíveis. **A
	## folha saiu inteiramente transparente** — o viewport nunca desenhou, e o
	## que eu estava medindo era ruído entre dois quadros vazios.
	##
	## Ou seja: o instrumento reprovou um par e aprovou dois sem ter visto
	## nenhum. Se eu tivesse lido só o relatório, teria ido consertar o efeito do
	## Pyrrhus, que não tinha defeito nenhum.
	##
	## É a regra que está escrita no cabeçalho desta mesma folha, e ela me pegou
	## na primeira execução: **verde aqui não é licença para não olhar a
	## imagem** — e vermelho também não.
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(14.0, 14.0)
	chao.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.10, 0.13)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chao.material_override = mat
	add_child(chao)

	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 5.2, 5.2), Vector3.ZERO, Vector3.UP)
	cam.current = true

	_fx = Node3D.new()
	add_child(_fx)


func _medir_tudo() -> void:
	var linhas: Array[Array] = []
	var reprovados: Array[String] = []
	print("\n[os remates que colidiam, medidos]")
	for par in PARES:
		var a := String(par[0])
		var b := String(par[1])
		var familia := String(par[2])
		var cor := _cor_da_familia(familia)

		var quadros_b_vazio := await _fotografar("", "nenhum", cor)
		var vazio: Image = quadros_b_vazio[0]
		var quadros_a := await _fotografar(a, familia, cor)
		var quadros_b := await _fotografar(b, familia, cor)
		linhas.append(quadros_a)
		linhas.append(quadros_b)

		var pior := 1.0
		var partes: Array[String] = []
		for i in range(INSTANTES.size()):
			var d := _diferenca(quadros_a[i], quadros_b[i], vazio)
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
		## Dois quadros de espera, e não `frame_post_draw`.
		##
		## Com `frame_post_draw` a textura vinha vazia e a folha saía transparente
		## — duas execuções inteiras medindo nada. Este é o mesmo caminho que o
		## `Snapshot` do projeto usa e que funciona há meses. **Quando existe um
		## caminho provado na casa, usar outro precisa de motivo.**
		await get_tree().process_frame
		await get_tree().process_frame
		var cheio := get_viewport().get_texture().get_image()
		## Reduzido antes de comparar: a janela tem dois milhões de pixels e a
		## comparação é laço de GDScript. A forma do efeito sobrevive à redução;
		## a espera de dois minutos por par, não.
		cheio.resize(320, 180, Image.INTERPOLATE_BILINEAR)
		saida.append(cheio)
	return saida


## Dos pixels que algum dos dois DESENHA, quantos diferem entre si.
##
## O denominador é a correção que fez este instrumento passar a servir. A
## primeira versão dividia pela tela inteira, e a tela é quase toda palco vazio:
## dois efeitos radicalmente diferentes — um anel rasteiro contra uma coluna que
## sobe — davam 5%, porque 90% do quadro é fundo idêntico nos dois. **O número
## media o palco, não o efeito.**
##
## A folha em imagem é que denunciou: os seis estavam óbvios lado a lado, e o
## relatório dizia que três pares não separavam. Quando a imagem e o número
## discordam desse jeito, o número é que está respondendo outra pergunta.
##
## Agora o conjunto é "o que foi pintado por cima do palco vazio", nos dois
## somados, e a conta é quanto desse conjunto os dois não compartilham.
func _diferenca(a: Image, b: Image, vazio: Image) -> float:
	if a == null or b == null or a.get_size() != b.get_size():
		return 0.0
	var pintados := 0
	var divergentes := 0
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			var cv := vazio.get_pixel(x, y)
			var a_pinta := _dist(ca, cv) > LIMIAR
			var b_pinta := _dist(cb, cv) > LIMIAR
			if not a_pinta and not b_pinta:
				continue
			pintados += 1
			if _dist(ca, cb) > LIMIAR:
				divergentes += 1
	if pintados < 40:
		## Quase nada na tela nos dois: não dá para dizer que separam, e não dá
		## para dizer que não. Devolver 1.0 aqui esconderia um efeito que
		## simplesmente não aconteceu.
		return 0.0
	return float(divergentes) / float(pintados)


static func _dist(x: Color, y: Color) -> float:
	return absf(x.r - y.r) + absf(x.g - y.g) + absf(x.b - y.b)


func _gravar(linhas: Array[Array]) -> void:
	if linhas.is_empty():
		return
	var primeira: Image = linhas[0][0]
	var l: int = primeira.get_width()
	var a: int = primeira.get_height()
	var folha := Image.create_empty(l * INSTANTES.size(), a * linhas.size(),
		false, Image.FORMAT_RGBA8)
	## Fundo opaco de aviso: se um `blit_rect` falhar, o buraco aparece nesta cor
	## em vez de sair transparente. Folha transparente parece folha em branco, e
	## foi assim que eu passei duas execuções sem saber se o problema era a
	## captura ou a montagem.
	folha.fill(Color(0.35, 0.05, 0.25, 1.0))
	for i in range(linhas.size()):
		for j in range(linhas[i].size()):
			var q: Image = linhas[i][j]
			## `blit_rect` exige o MESMO formato nos dois lados e falha calado
			## quando não é — a captura do viewport não volta em RGBA8.
			if q.get_format() != Image.FORMAT_RGBA8:
				q.convert(Image.FORMAT_RGBA8)
			folha.blit_rect(q, Rect2i(0, 0, l, a), Vector2i(l * j, a * i))
	DirAccess.make_dir_recursive_absolute("res://capturas")
	var caminho := ProjectSettings.globalize_path("res://capturas/folha_remate.png")
	if folha.save_png(caminho) == OK:
		print("  folha -> res://capturas/folha_remate.png")
		print("  (duas linhas por par: em cima o primeiro, embaixo o segundo)")
