extends RefCounted

## As animações DESENHADAS de habilidade (pedido do cliente em 13/09/2026).
##
## SEM `class_name`, de propósito: quem usa carrega com `preload`. Um
## `class_name` novo só vale depois que o cache de classes do Godot é refeito
## (editor aberto ou `--import`), e o import é combinado entre as sessões. Na
## primeira versão, com `class_name`, o `BattleFX` deixou de compilar até esse
## import — e com ele a batalha inteira.
##
## A arte vem da sessão f9 em `art/animacoes_habilidades_generated/<heroi>/`:
## uma folha horizontal por habilidade e um `manifesto.json` por herói. Aqui só
## se LÊ o manifesto e se toca a folha pelo id da habilidade. Quem decide QUANDO
## tocar é `BattleFX.habilidade`, que já recebe o id.
##
## Habilidade sem folha continua com o efeito procedural de sempre. A arte chega
## por família, aos poucos, e um arquivo que falta não pode apagar efeito nenhum.

const PASTA := "res://art/animacoes_habilidades_generated/"
## Segundos por quadro. Oito quadros dão 0,56 s, a mesma ordem dos efeitos
## procedurais, que a cena já espera antes de mostrar os números.
const TEMPO_DO_QUADRO := 0.07

static var _indice: Dictionary = {}
static var _lido := false


## id da habilidade -> dados do manifesto, com o `caminho` do PNG já montado.
## Lido uma vez por execução; `recarregar` existe para teste e ferramenta.
static func indice() -> Dictionary:
	if _lido:
		return _indice
	_lido = true
	_indice = {}
	var dir := DirAccess.open(PASTA)
	if dir == null:
		return _indice
	for heroi in dir.get_directories():
		var caminho := PASTA + heroi + "/manifesto.json"
		if not FileAccess.file_exists(caminho):
			continue
		var dados_lidos: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		if not (dados_lidos is Dictionary):
			push_warning("manifesto ilegivel: %s" % caminho)
			continue
		var habs: Dictionary = (dados_lidos as Dictionary).get("habilidades", {})
		for id: String in habs:
			var h: Dictionary = (habs[id] as Dictionary).duplicate()
			h["heroi"] = heroi
			h["caminho"] = PASTA + heroi + "/" + String(h.get("arquivo", id + ".png"))
			_indice[id] = h
	return _indice


static func recarregar() -> void:
	_lido = false


static func tem(id: String) -> bool:
	return id != "" and indice().has(id)


static func dados(id: String) -> Dictionary:
	return indice().get(id, {})


## A textura da folha. Importada, quando o PNG já passou pelo `--import`; antes
## disso, lida crua do disco. O import é combinado entre as sessões e pode
## demorar, e a arte nova precisa poder ser vista antes dele.
static func textura(id: String) -> Texture2D:
	var p := String(dados(id).get("caminho", ""))
	if p == "":
		return null
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


## Toca a folha com a âncora do manifesto no chão de `pos` e devolve o nó, que
## se apaga sozinho depois do último quadro. Null quando não há folha: aí quem
## chamou segue com o efeito procedural.
static func tocar(pai: Node3D, pos: Vector3, id: String) -> Sprite3D:
	var d := dados(id)
	var tex := textura(id)
	if pai == null or tex == null or d.is_empty():
		return null
	var quadros := maxi(1, int(d.get("quadros", 1)))
	var largura := float(d.get("largura", tex.get_width() / quadros))
	var altura := float(d.get("altura", tex.get_height()))
	var ancora: Array = d.get("ancora", [largura * 0.5, altura])

	var s := Sprite3D.new()
	s.name = "Animacao_%s" % id
	s.texture = tex
	s.hframes = quadros
	s.frame = 0
	## A mesma densidade de pixel dos heróis desenhados (128x160 a `PIXEL / 2`):
	## efeito e herói lado a lado têm pixel do mesmo tamanho.
	s.pixel_size = UnitSprite3D.PIXEL / 2.0
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	## Descarte, e não mistura: o alfa da folha é binário por contrato com a f9.
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = false
	s.centered = true
	## Pivô na ÂNCORA. `centered` põe o meio do quadro na origem; o `offset` leva
	## a âncora até lá. A âncora é contada de cima (x, y do PNG) e o Y do offset
	## sobe — mesma conta de `InvocacaoCena`, com o chão a `altura - ancora.y`
	## pixels da borda de baixo.
	s.offset = Vector2(largura * 0.5 - float(ancora[0]), float(ancora[1]) - altura * 0.5)
	pai.add_child(s)
	s.global_position = pos

	var tw := s.create_tween()
	tw.tween_method(func(f: float) -> void: s.frame = mini(quadros - 1, int(f)),
		0.0, float(quadros), float(quadros) * TEMPO_DO_QUADRO)
	tw.tween_callback(s.queue_free)
	return s
