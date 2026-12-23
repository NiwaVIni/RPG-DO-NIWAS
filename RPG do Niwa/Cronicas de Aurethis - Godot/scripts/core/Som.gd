class_name Som
extends RefCounted

## Os efeitos sonoros: `Som.tocar("golpe")`, de qualquer lugar.
##
## Entrou em 23/12/2026 — até aqui o jogo tinha os três canais de volume e nada
## tocando neles. Os sons são gerados por conta de onda em `tools/gera_sons.py`,
## logo são autorais e não trazem licença de ninguém. A MÚSICA continua fora,
## por decisão da cliente: ela entrega os arquivos depois.
##
## Estática, como `Controles`, para uma classe estática (o `BattleFX`) poder
## tocar sem depender de autoload.

const PASTA := "res://art/sons/%s.wav"
const CANAL := &"Efeitos"
const VOZES := 12

static var _vozes: Array[AudioStreamPlayer] = []
static var _sons := {}
static var _proxima := 0
## Os últimos nomes pedidos, para a conferência ler o que TOCARIA numa máquina
## sem placa de som.
static var pedidos: Array[String] = []


static func tocar(nome: String, volume_db := 0.0) -> void:
	pedidos.append(nome)
	if pedidos.size() > 64:
		pedidos.pop_front()
	## Suíte sem janela não tem o que ouvir, e um tocador vivo na saída vira
	## aviso de vazamento em todas elas.
	if DisplayServer.get_name() == "headless":
		return
	var som := _som(nome)
	var raiz := _raiz()
	if som == null or raiz == null:
		return
	if _vozes.size() < VOZES or not is_instance_valid(_vozes[_proxima]):
		_vozes.clear()
		_proxima = 0
		for i in VOZES:
			var v := AudioStreamPlayer.new()
			## O menu de pausa para a árvore, e o clique dele tem de soar.
			v.process_mode = Node.PROCESS_MODE_ALWAYS
			v.bus = CANAL if AudioServer.get_bus_index(CANAL) >= 0 else &"Master"
			raiz.add_child(v)
			_vozes.append(v)
	var voz := _vozes[_proxima]
	_proxima = (_proxima + 1) % VOZES
	voz.stream = som
	voz.volume_db = volume_db
	voz.play()


static func _som(nome: String) -> AudioStream:
	if not _sons.has(nome):
		var caminho := PASTA % nome
		_sons[nome] = load(caminho) if ResourceLoader.exists(caminho) else null
		if _sons[nome] == null:
			push_warning("som \"%s\" não existe em art/sons." % nome)
	return _sons[nome]


static func _raiz() -> Node:
	var arvore := Engine.get_main_loop() as SceneTree
	return arvore.root if arvore != null and arvore.root.is_node_ready() else null
