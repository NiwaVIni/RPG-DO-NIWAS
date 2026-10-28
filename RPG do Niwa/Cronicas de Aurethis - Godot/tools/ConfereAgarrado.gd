extends SceneTree

## O GRUPO FICA AGARRADO? — a queixa do cliente de 26/10/2026, medida.
##
##   godot --headless --path . --script res://tools/ConfereAgarrado.gd
##
## *"ao tentar andar no mapa eu fico agarrado na cidade"*.
##
## A suite diz que se anda de uma cidade a outra, e diz a verdade — mas o banco
## dela PROCURA caminho (`_andar_pela_estrada` faz busca a cada quadro). O
## jogador nao procura nada: ele segura uma direcao, e no maximo troca de
## direcao quando para. Esta ferramenta mede o que o JOGADOR faz.
##
## Tres medidas, e as tres saem da propria tela (`MundoScreen._ate_onde_da`) e
## nao de copia da regra:
##
##   1. a casa de cada uma das 25 regioes e estrada? e aberta?
##   2. saindo de cima do lugar, quantas das oito direcoes andam?
##   3. um JOGADOR (nao um busca-caminho) chega da regiao a vizinha dela?
##
## O passo 3 e o que importa. O "jogador" aqui e o mais burro possivel de
## proposito: aponta para o alvo pelo eixo que falta mais, e quando barra tenta
## o outro eixo. E exatamente o que uma pessoa faz com WASD, e se ISSO nao
## chega, o mapa esta agarrado mesmo com a suite verde.

const QUADROS := 30
const DELTA := 1.0 / 60.0
## Um jogador segurando a tecla por 40 segundos. Se nao chegou, nao chega.
const QUADROS_DA_VIAGEM := 2400

const DIRECOES := {
	"esq": Vector2(-1.0, 0.0),
	"dir": Vector2(1.0, 0.0),
	"cima": Vector2(0.0, -1.0),
	"baixo": Vector2(0.0, 1.0),
	"esq-cima": Vector2(-0.7071, -0.7071),
	"dir-cima": Vector2(0.7071, -0.7071),
	"esq-baixo": Vector2(-0.7071, 0.7071),
	"dir-baixo": Vector2(0.7071, 0.7071),
}

var _tela: MundoScreen = null


func _initialize() -> void:
	_tela = MundoScreen.new()
	_tela.livre = true
	print("\n== 1 e 2: A CASA DO LUGAR, E SAIR DE CIMA DELA ==")
	print("%-24s %-6s %-7s %s" % ["lugar", "camada", "estrada", "direcoes que andam"])
	var presos := 0
	for id: String in MundoMapa.REGIOES.keys():
		var pos: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var bioma := MundoMapa.bioma_de(id)
		_tela._bioma_visto = bioma
		var aberta := MascaraDoMundo.caminhavel(bioma, pos)
		var fita := MascaraDoMundo.na_estrada(bioma, pos)
		var quais: Array[String] = []
		for nome: String in DIRECOES:
			var onde := pos
			for _q in QUADROS:
				onde = _tela._ate_onde_da(onde, Vector2(DIRECOES[nome].x,
					DIRECOES[nome].y * MundoScreen.PROPORCAO_ARTE)
					* MundoScreen.VELOCIDADE_HEROI * DELTA)
			if (onde - pos).length() > 0.001:
				quais.append(nome)
		if quais.is_empty():
			presos += 1
		print("%-24s %-6s %-7s %d  %s%s" % [id, "abre" if aberta else "FECHA",
			"sim" if fita else "NAO", quais.size(), ",".join(quais),
			"   <<< PRESO" if quais.is_empty() else ""])
	print("\nPRESOS nas oito direcoes, em cima do proprio lugar: %d de %d"
		% [presos, MundoMapa.REGIOES.size()])

	print("\n== 3: UM JOGADOR VAI DE UM LUGAR AO VIZINHO ==")
	var chegou := 0
	var tentou := 0
	for id: String in MundoMapa.REGIOES.keys():
		var bioma := MundoMapa.bioma_de(id)
		for r: Dictionary in MundoMapa.rotas_de(id):
			var alvo := String(r["para"])
			if MundoMapa.bioma_de(alvo) != bioma:
				continue
			tentou += 1
			_tela._bioma_visto = bioma
			var de: Vector2 = MundoMapa.REGIOES[id]["pos"]
			var ate: Vector2 = MundoMapa.REGIOES[alvo]["pos"]
			var fim := _jogador_vai(de, ate)
			var perto := ((ate - fim) * Vector2(1.0,
				1.0 / MundoScreen.PROPORCAO_ARTE)).length()
			var ok := perto <= MundoScreen.RAIO_CHEGADA
			if ok:
				chegou += 1
			print("%-24s -> %-24s %s  (faltou %.3f, andou %.3f)" % [id, alvo,
				"chegou" if ok else "PAROU ", perto, (fim - de).length()])
	print("\nO jogador chegou em %d de %d trechos da malha." % [chegou, tentou])
	_tela.free()
	quit(0)


## O jogador mais burro possivel: o eixo que falta mais; barrado, o outro eixo.
func _jogador_vai(de: Vector2, ate: Vector2) -> Vector2:
	var onde := de
	for _q in QUADROS_DA_VIAGEM:
		var falta := ate - onde
		if ((falta) * Vector2(1.0, 1.0 / MundoScreen.PROPORCAO_ARTE)).length() \
				<= MundoScreen.RAIO_CHEGADA:
			return onde
		var eixos: Array[Vector2] = []
		if absf(falta.x) >= absf(falta.y):
			eixos = [Vector2(signf(falta.x), 0.0), Vector2(0.0, signf(falta.y))]
		else:
			eixos = [Vector2(0.0, signf(falta.y)), Vector2(signf(falta.x), 0.0)]
		var andou := false
		for d: Vector2 in eixos:
			if d == Vector2.ZERO:
				continue
			var novo := _tela._ate_onde_da(onde, Vector2(d.x,
				d.y * MundoScreen.PROPORCAO_ARTE)
				* MundoScreen.VELOCIDADE_HEROI * DELTA)
			if (novo - onde).length() > 0.0000001:
				onde = novo
				andou = true
				break
		if not andou:
			return onde
	return onde
