extends SceneTree

## Prova de layout: monta a HUD, as duas telas cheias e a troca em campo FORA da
## batalha, enche tudo com o elenco de dezesseis e um nome absurdamente
## comprido, e mede se alguma peça passa da borda da tela.
##
## Roda em qualquer resolução, e em várias na mesma execução:
##
##   godot --headless --path <projeto> --script res://scripts/ui/_prova_layout.gd \
##       -- --telas 1920x1080,1280x720,540x960
##
## `--telas` aceita lista separada por vírgula; sem ele vale o trio padrão.
## Com `--foto capturas/frente_b` (e SEM `--headless`) salva um PNG por tela e
## por resolução, que é a prova visual da mesma medição.
##
## ## O QUE ESTE INSTRUMENTO NÃO RESPONDE
##
## Ele mede GEOMETRIA: se alguma peça passa da borda. Não mede legibilidade, e
## a diferença já custou caro uma vez — esta prova aprovou a tela do mapa-múndi
## nas três resoluções enquanto o grafo dela desenhava **doze círculos idênticos
## sem nome nenhum**. Nada estourava; nada se lia. A prova não falhou: ela
## respondeu à pergunta dela, e o erro foi ler a resposta como se fosse a
## resposta a outra pergunta.
##
## Também não responde: se a hierarquia visual está certa, se a cor distingue o
## que precisa distinguir, se o texto diz a coisa certa, nem se a tela é
## bonita. Para tudo isso é preciso ABRIR e OLHAR — com `--foto`, ou com
## `--demo-tela <nome> --snap <arquivo>` (e, de novo, sem `--headless`: em modo
## headless a textura da viewport vem nula e a captura estoura).
##
## **Verde aqui não é licença para não olhar.**
##
## **Por que a varredura é da árvore inteira, e não de uma lista de peças.**
## A lista só via o que alguém lembrou de escrever nela, e o defeito que a
## quebrou de verdade foi uma LINHA de lista — a décima terceira de dezesseis —
## saindo pela direita, que nenhuma lista de quatro nomes ia pegar. Aqui todo
## `Control` visível é medido. Subárvore de `ScrollContainer` fica de fora
## porque lá passar da borda é o funcionamento normal: o container recorta e
## oferece rolagem.

## Comprido de propósito, e mais comprido que qualquer nome real: rótulo que
## sobrevive a este sobrevive ao elenco.
const NOME_LONGO := "Ondina Vaisthelmarion das Marés Quietas do Norte Distante"

const TELAS_PADRAO := "1920x1080,1280x720,540x960"

var _falhas := 0
var _prefixo_foto := ""


func _initialize() -> void:
	await _rodar()
	quit(1 if _falhas > 0 else 0)


func _arg(nome: String, padrao: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nome)
	if i >= 0 and i + 1 < args.size() and not args[i + 1].begins_with("--"):
		return args[i + 1]
	return padrao


func _rodar() -> void:
	_prefixo_foto = _arg("--foto", "")
	await process_frame
	for texto: String in _arg("--telas", TELAS_PADRAO).split(",", false):
		var p := texto.strip_edges().split("x")
		if p.size() != 2:
			continue
		await _medir(Vector2i(int(p[0]), int(p[1])))
	print("")
	print("=== %s ===" % ("TUDO OK" if _falhas == 0 else "%d peça(s) VAZA" % _falhas))


## Uma resolução por passagem, e tudo REMONTADO a cada uma.
##
## Redimensionar e remedir o que já estava montado dava medida de mentira: o
## arranjo de uma tela larga só se desfaz quadros depois, e a peça que vazava
## em retrato aparecia como `ok` porque ainda estava com a largura da anterior.
func _medir(tam: Vector2i) -> void:
	root.size = tam
	## Três quadros: um para a janela assentar, um para os containers remedirem
	## e um para o `minimum_size_changed` de quem se corrige sozinho.
	for i: int in range(3):
		await process_frame

	var tela := Vector2(root.get_visible_rect().size)
	print("")
	print("--- %dx%d" % [tela.x, tela.y])

	var loadout := _loadout_de_dezesseis()

	var hud := TacticsHUD.new()
	root.add_child(hud)
	await process_frame
	var u := _unidade(loadout, NOME_LONGO)
	hud.mostrar_unidade(u)
	hud.abrir_menu([
		{"id": "a", "texto": "Habilidade de nome interminável para caber", "nota": "MP 99"},
		{"id": "b", "texto": "Trocar quem está em campo", "nota": "1 turno"},
		{"id": "c", "texto": "Mover", "nota": ""},
	])
	hud.mostrar_descricao("Título muito comprido de habilidade", NOME_LONGO, "9 MP")
	await _assentar(6)
	_conferir("HUD", hud, tela)
	await _fotografar("hud", tam)

	hud.abrir_status(u, null)
	await _assentar(6)
	_conferir("HUD/ficha", hud, tela)
	await _fotografar("ficha", tam)
	hud.fechar_status()

	## Troca em campo, com o banco falso: onze no banco, um deles com o nome
	## comprido e dois indisponíveis.
	hud.abrir_troca(u, TrocaEmCampo.banco_falso(loadout), "Custa o turno de %s." % u.unit_name)
	await _assentar(8)
	_conferir("HUD/troca", hud, tela)
	await _fotografar("troca", tam)
	hud.fechar_troca()
	hud.queue_free()

	var camp := CampScreen.new()
	root.add_child(camp)
	await process_frame
	camp.abrir(loadout)
	await _assentar(8)
	_conferir("Acampamento", camp, tela)
	await _fotografar("acampamento", tam)
	camp.queue_free()

	## O mapa-mundi. Entra na prova pelo mesmo motivo das outras: e a tela com
	## mais texto variavel do jogo — nome de regiao, nome de rota e o MOTIVO de
	## cada destino fechado, tudo em uma coluna que encolhe.
	var mundo := MundoScreen.new()
	root.add_child(mundo)
	await process_frame
	mundo.abrir(ProgressoMundo.inicial())
	await _assentar(8)
	_conferir("Mundo", mundo, tela)
	await _fotografar("mundo", tam)
	mundo.queue_free()

	## A tela da ARVORE. Entrou aqui quando as arvores pessoais foram ligadas:
	## a suite prova que a arvore da pessoa chega na FICHA, e nenhum teste prova
	## que ela chega na TELA. Sao perguntas diferentes, e a segunda so se
	## responde abrindo e olhando.
	var rede := ProgressionScreen.new()
	root.add_child(rede)
	await process_frame
	rede.abrir(loadout, "Garrik")
	await _assentar(8)
	_conferir("Rede", rede, tela)
	await _fotografar("rede", tam)
	rede.queue_free()

	var prep := BattlePrepScreen.new()
	root.add_child(prep)
	await process_frame
	prep.abrir(loadout)
	await _assentar(8)
	_conferir("Preparacao", prep, tela)
	await _fotografar("preparacao", tam)
	prep.queue_free()
	await process_frame


func _assentar(quantos: int) -> void:
	for i: int in range(quantos):
		await process_frame


func _fotografar(qual: String, tam: Vector2i) -> void:
	if _prefixo_foto == "":
		return
	var destino := "%s_%s_%dx%d.png" % [_prefixo_foto, qual, tam.x, tam.y]
	var img := root.get_texture().get_image()
	if img == null:
		return
	if img.save_png(destino) == OK:
		print("     foto -> %s" % ProjectSettings.globalize_path(destino))


## Elenco inteiro, com um nome comprido no meio.
##
## Testar com cinco era o furo: cinco linhas cabem em qualquer tela, e a lista
## que estoura em dezesseis passava por boa. O nome comprido entra na posição
## 13 de propósito — quem só olha as três primeiras linhas não o encontra.
func _loadout_de_dezesseis() -> PartyLoadout:
	var l := PartyLoadout.new()
	l.nivel = 8
	var nomes := Identidades.nomes()
	l.ordem.assign(nomes)
	if l.ordem.size() >= 13:
		l.ordem[12] = NOME_LONGO
	## `elenco` TAMBÉM, e esta linha faltava.
	##
	## O acampamento e a tela da rede montam a lista a partir de `elenco`, não de
	## `ordem` — `ordem` é quem entra em campo, `elenco` é quem existe. Sem esta
	## linha as duas abriam com ZERO pessoas e desenhavam uma tela vazia, e a
	## medição dizia `ok` porque tela vazia não tem peça que vaze.
	##
	## Ficou assim por muito tempo e ninguém viu, porque o instrumento respondia
	## à pergunta dele com honestidade: nada estourava. Só apareceu quando eu
	## pedi a FOTO e olhei — o acampamento saiu cinza inteiro. É o mesmo defeito
	## que esta prova já cometeu com o mapa-múndi (doze círculos sem nome, todos
	## dentro da borda), agora um degrau mais fundo: lá a tela estava feia, aqui
	## ela não estava.
	l.elenco.assign(l.ordem)
	return l


func _unidade(l: PartyLoadout, nome: String) -> TacticalUnit:
	var p := l.slot_de(nome, l.slot_ativo(nome))
	return UnitFactory.do_personagem(nome, p.build, l.nivel, p, l.arma_de(nome))


## --- Medição -----------------------------------------------------------------

func _conferir(titulo: String, raiz: Node, tela: Vector2) -> void:
	var achados: Array[String] = []
	_varrer(raiz, tela, "", achados)
	if achados.is_empty():
		print("  %-14s ok" % titulo)
		return
	print("  %-14s %d VAZA" % [titulo, achados.size()])
	_falhas += achados.size()
	for linha: String in achados:
		print("      " + linha)


func _varrer(no: Node, tela: Vector2, caminho: String, achados: Array[String]) -> void:
	var c := no as Control
	var meu := caminho
	if c != null:
		if not c.is_visible_in_tree():
			return
		meu = caminho + "/" + c.name
		var r := Rect2(c.global_position, c.size)
		## Peça de tamanho zero não vaza nada: é rótulo vazio ou espaçador.
		if r.size.x > 0.5 and r.size.y > 0.5:
			var folga := 0.5
			if r.position.x < -folga or r.position.y < -folga \
					or r.end.x > tela.x + folga or r.end.y > tela.y + folga:
				achados.append("%s  pos %s tam %s" % [
					meu, str(r.position.round()), str(r.size.round())])
		## Dentro de rolagem, passar da borda é o comportamento correto: o
		## container recorta e dá barra. Descer aí só produziria falso positivo.
		if c is ScrollContainer:
			return
	for f in no.get_children():
		_varrer(f, tela, meu, achados)
