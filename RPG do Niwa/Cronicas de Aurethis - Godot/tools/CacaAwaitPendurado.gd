extends SceneTree

## De ONDE saem os 1157 "Object was deleted while awaiting a callback" da
## TacticsTests, e a queda que vem depois deles.
##
##   godot --headless --path . --script res://tools/CacaAwaitPendurado.gd > caca.log 2>&1
##
## Roda os testes da `TacticsTests` UM A UM, com um marcador impresso antes e
## depois de cada um e alguns quadros no meio para as liberacoes adiadas
## (`queue_free`) acontecerem. Os erros do motor saem no mesmo stdout, entao
## cair ENTRE dois marcadores e o que diz de quem eles sao.
##
## Por que nao se acha isso lendo: a mensagem do motor nao diz nem o arquivo nem
## a linha, e procurar `await` no fonte ja enganou duas vezes nesta caçada. Da
## primeira contou-se `await` num arquivo que a suite nao executa (ela le o
## `TacticsScene.gd` como TEXTO, para cobrancas de fonte). Da segunda, o unico
## candidato que sobrou — `UnitSprite3D.andar()` — tinha o `await` DENTRO DE UM
## COMENTARIO. Contar palavra em arquivo nao e medir o que roda.
##
## Esta ferramenta e de DIAGNOSTICO e nao conserta nada. Ela tambem nao altera a
## suite: carrega o script dela e chama os testes por fora, sem deixar o `_ready`
## rodar tudo de uma vez.

var _suite: Node = null
var _nomes: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


## A lista sai do PROPRIO `_ready` da suite, lido como texto. Escrever os 84
## nomes aqui seria uma segunda lista para alguem esquecer de atualizar.
func _ler_nomes() -> void:
	var txt := FileAccess.get_file_as_string("res://tests/TacticsTests.gd")
	var dentro := false
	for linha in txt.split("\n"):
		if linha.begins_with("func _ready"):
			dentro = true
			continue
		if dentro:
			if linha.begins_with("func "):
				break
			var s := linha.strip_edges()
			if s.begins_with("_teste") and s.ends_with("()"):
				_nomes.append(s.substr(0, s.length() - 2))


func _rodar() -> void:
	_ler_nomes()
	print("### testes encontrados: %d" % _nomes.size())
	var roteiro: Script = load("res://tests/TacticsTests.gd")
	## MODO A/B: `--como-a-suite` roda os 84 numa INSTANCIA SO e sem quadro
	## nenhum entre eles — exatamente como o `_ready` da suite faz — e so muda
	## uma coisa: quantos quadros ociosos passam antes do `quit`, por
	## `--esperar N`. Com N=0 reproduz a suite; com N alto, nao.
	##
	## As duas pernas sao precisas uma sem a outra: a corrida um-a-um ja mostrou
	## zero erro, mas ela mudou DUAS coisas (instancia por teste e quadros no
	## meio). Esta isola a segunda.
	if OS.get_cmdline_user_args().has("--como-a-suite"):
		var esperar := int(Snapshot.arg("--esperar", "0"))
		## NA ARVORE, sem disparar o `_ready`: entra um `Node` pelado e o script
		## e posto DEPOIS. `_ready` so corre na entrada na arvore, entao ele nao
		## corre — e a suite fica, ainda assim, dentro da arvore de verdade.
		##
		## Isso importa porque `create_tween()` so funciona para no que esta na
		## arvore. Fora dela, os testes rodam e nenhuma animacao chega a existir;
		## foi por isso que as duas primeiras corridas deram zero erro e nao
		## provaram nada sobre a suite real.
		var uma: Node = Node.new()
		if OS.get_cmdline_user_args().has("--na-arvore"):
			root.add_child(uma)
			uma.set_script(roteiro)
		else:
			uma.free()
			uma = roteiro.new()
		## `--de N --ate M` roda so um pedaco da lista: e com isso que se bisseca
		## qual teste traz a queda, sem tocar no arquivo da suite.
		var de := int(Snapshot.arg("--de", "0"))
		var ate := int(Snapshot.arg("--ate", str(_nomes.size())))
		for i in range(de, mini(ate, _nomes.size())):
			var nome: String = _nomes[i]
			if uma.has_method(nome):
				print("### %d %s" % [i, nome])
				uma.call(nome)
		print("### rodaram %d..%d numa instancia so; vou esperar %d quadro(s)" % [
			de, ate, esperar])
		await _esperar(esperar)
		print("### agora o quit")
		quit(0)
		return
	for nome in _nomes:
		## Uma INSTANCIA NOVA por teste, e liberada logo depois: o que se quer
		## saber e qual teste deixa coisa pendurada, e uma instancia so levaria
		## toda a sujeira para o fim.
		_suite = roteiro.new()
		print("### INICIO %s" % nome)
		if _suite.has_method(nome):
			_suite.call(nome)
		else:
			print("###   (sem o metodo)")
		print("### FIM %s" % nome)
		_suite.free()
		await _esperar(4)
		print("### LIBERADO %s" % nome)
	print("### fim da caçada")
	quit(0)
