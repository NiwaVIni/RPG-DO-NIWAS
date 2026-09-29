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


## QUEM tem folha desenhada, e quais habilidades de cada um. Uma lista de donos:
## `{"quem", "classe", "arma", "habilidades": [{"anel", "dados", "bicho"}]}`,
## com `dados` no formato que `TacticalSkill.criar` aceita.
##
## Mora aqui pelo mesmo motivo da família logo abaixo: a ferramenta que desenha
## e a suíte que cobra precisam da MESMA resposta, e cada uma com a sua lista foi
## exatamente o que deixou vinte folhas envelhecerem caladas (ADR-022).
##
## Os dezesseis heróis, e desde 18/09/2026 o BESTIÁRIO, por pedido do cliente: a
## assinatura de cada ficha de papel "chefe" e as magias de papel. O critério é o
## papel da ficha, e não uma lista de nomes — um chefe novo ganha a vez de ser
## desenhado no dia em que nasce, e a suíte reprova até a folha dele existir.
## Bicho comum e mini-chefe ficam no efeito procedural: não entraram no pedido.
static func donos_com_folha() -> Array:
	var donos: Array = []
	for quem: String in Identidades.HEROIS:
		var ident: Dictionary = Identidades.HEROIS[quem]
		var lista: Array = []
		var ass: Dictionary = ident.get("assinatura", {})
		if not ass.is_empty():
			lista.append({"anel": "assinatura", "dados": ass, "bicho": ""})
		for anel in range(1, NodeCatalog.aneis_do_grid(quem).size()):
			for spec: Array in NodeCatalog.conteudo_pessoal(quem, anel):
				if spec.size() >= 2 and String(spec[0]) == "skill":
					var d := NodeCatalog.habilidade_do_grid(String(spec[1]))
					if not d.is_empty():
						lista.append({"anel": "anel %d" % anel, "dados": d, "bicho": ""})
		donos.append({
			"quem": quem, "arma": String(ident.get("arma", "")),
			"classe": "%s (%s)" % [NodeCatalog.classe_do_grid(quem), NodeCatalog.categoria_do_grid(quem)],
			"habilidades": lista,
		})

	var bicho: Array = []
	var pasta := "res://data/enemies/"
	var arquivos := Array(DirAccess.get_files_at(pasta))
	arquivos.sort()
	for arq: String in arquivos:
		if not arq.ends_with(".tres"):
			continue
		var ed := load(pasta + arq) as EnemyData
		if ed == null or ed.papel != "chefe":
			continue
		var d: Variant = TacticalSkillbook.POR_INIMIGO.get(ed.enemy_name, null)
		if d != null:
			bicho.append({"anel": "assinatura de %s" % ed.enemy_name, "dados": d, "bicho": ed.family})
	for id: String in TacticalSkillbook.MAGIAS:
		bicho.append({"anel": "magia de papel", "dados": TacticalSkillbook.MAGIAS[id], "bicho": ""})
	donos.append({"quem": "Bestiário", "arma": "", "classe": "chefes e magias de papel",
		"habilidades": bicho})
	return donos


## A FAMÍLIA de desenho de uma habilidade, e a ÁREA que ela cobre, ditas em uma
## só regra. Moram aqui, e não na ferramenta que desenha, porque duas pessoas
## precisam da mesma resposta: a ferramenta, quando escolhe o pincel, e a suíte,
## quando cobra que a folha ainda conte o que a habilidade faz. Enquanto a regra
## esteve escrita só do lado de fora (na lista de `CLAUDE_ANIMACOES_HABILIDADES.md`),
## vinte e uma folhas envelheceram caladas.
static func familia_de_desenho(s: TacticalSkill, arma: String) -> String:
	if s == null:
		return ""
	if s.tipo == "cura":
		return "cura"
	## O frasco é a ARMA do alquimista: a roda inteira dele sai do vidro, mesmo
	## a parte que hoje só limpa condição. Sem esta linha, metade da roda perde
	## o frasco e vira um anel de apoio genérico.
	if s.fx == "frasco" or (arma == "frascos" and s.eh_apoio()):
		return "frasco"
	if s.fx == "escudo":
		return "limpeza_escudo" if s.limpa else "escudo"
	if s.fx == "apoio":
		## A PRESSA desenha como BÊNÇÃO (Fada, 24/09/2026): o anel e as faíscas
		## saem do corpo para fora, que é a leitura de quem vai andar na frente.
		## Sem esta linha ela caía no "apoio" genérico, que não tem desenho — e a
		## folha continuava contando a habilidade velha.
		if s.condicao == "pressa":
			return "bencao"
		return s.condicao if s.condicao in ["bencao", "foco"] else "apoio"
	return "golpe_magico" if s.tipo == "magico" else "golpe_fisico"


## Em texto, do jeito que o manifesto guarda. As formas do Aritmético do
## Bradesko (`regra_*`) escolhem as casas por uma conta, e não por um desenho
## fixo: não têm tamanho, e por isso saem sem número.
static func area_de_desenho(s: TacticalSkill) -> String:
	if s == null:
		return ""
	if s.forma == "unico":
		return "alvo único"
	if s.forma.begins_with("regra_"):
		return s.forma
	return "%s %d" % [s.forma, s.tamanho]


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
