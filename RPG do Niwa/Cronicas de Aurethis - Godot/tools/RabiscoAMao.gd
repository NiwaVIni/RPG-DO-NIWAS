extends SceneTree

## O RABISCO DE MONTANHA, FEITO A MAO E MEDIDO NA GRADE.
##
##   godot --headless --path . --script res://tools/RabiscoAMao.gd [-- --bioma <id>]
##
## O cliente autorizou em 29/10/2026 pintar montanha a mao, com ele conferindo
## depois. Esta ferramenta e esse "a mao": as formas abaixo foram lidas na
## grade de `tools/GradeNaPintura.gd` e nos cortes ampliados de
## `tools/_corte.gd`, olhando a pintura — nao derivadas por cor, porque esta
## medido que cor nao separa montanha (ver `tools/MedeClassesNovas.gd` e o
## documento da camada: as faixas de brilho, cinzice e textura se sobrepoem em
## tudo nos quatro mapas).
##
## Ela NAO grava camada. Ela escreve o mesmo arquivo de rabisco que o cliente
## escreveria — `<arte>_montanha.png`, a arte com as areas marcadas — e quem
## grava continua sendo `tools/ImportaMontanhaPintada.gd`, com as suas cinco
## recusas e a conferencia em duas fases. Assim a mao nao tem atalho: ela entra
## pela mesma porta que a dele.
##
## ## POR QUE SO O VEU RUBRO TEM FORMA AQUI
##
## Olhei as quatro pinturas inteiras antes de marcar uma celula:
##
##   · VALECLARO e costa, falesia e plato florestado. NAO HA montanha pintada;
##   · AMBAR e canion e mesas de rocha. A parede de mesa barra de verdade, mas
##     ela E o relevo do mapa inteiro: fechar com generosidade fecha o mapa;
##   · FIORDES e rocha por toda parte com os caminhos TALHADOS nela. Nao existe
##     "a serra" separada do terreno;
##   · VEU RUBRO tem uma CALDEIRA no alto a esquerda, com lago de lava dentro e
##     flancos ingremes em volta — essa e a unica montanha inequivoca dos quatro.
##
## Montanha zero nos outros tres e MOTIVO, nao pendencia: o mapa nao tem o que
## barrar. Pintar parede onde a arte nao tem relevo seria decidir como tres
## mapas se jogam escondido dentro de uma tarefa de camada.
##
## E uma correcao minha, registrada porque o numero chegou a sair: eu havia
## dito DOIS cones no Veu Rubro. O corte ampliado da faixa de baixo mostrou que
## o segundo nao e cone — e encosta e campo de enxofre com duas fumarolas, ao
## lado da vila mineira. E UM.

const SUFIXO := "_montanha.png"
const SUFIXO_TRAVESSIA := "_travessia.png"
const MARCA := Color(1, 0, 1, 1)

## Elipses marcadas a mao, em fracao da pintura: centro, raio, por bioma.
## Fracao e nao pixel, porque a pintura pode ser trocada por uma de outro
## tamanho e a marca tem de sobreviver a isso.
const MONTANHAS := {
	"veu_rubro": [
		## A CALDEIRA. Centro no lago de lava, lido na grade em (0.16, 0.11);
		## o macico vai de x 0.00 a 0.34 e de y 0.00 a 0.32, e o raio sai dessa
		## caixa. O portao da estrada fica em (0.235, 0.317), na borda de baixo
		## — e e por isso que o raio em y para antes: a estrada passa por ali e
		## ESTRADA GANHA DE MONTANHA, mas marcar por cima dela seria pedir a
		## regra para desfazer o que a mao fez.
		{"centro": Vector2(0.16, 0.11), "raio": Vector2(0.18, 0.15)},
	],
}


## AS TRAVESSIAS, tambem lidas a mao na grade.
##
## So o AMBAR tem o que marcar, e isto foi MEDIDO e nao suposto: sondei doze
## pontes pintadas nos quatro mapas e perguntei a camada o que havia embaixo.
## No Valeclaro as duas pontes de pedra estao sobre terreno aberto (o vau fica
## aberto por decisao do cliente); nos Fiordes as duas travessias estao
## abertas; no Veu Rubro as tres pontes sobre lava estao abertas, duas delas ja
## como estrada. SO no Ambar a pintura mostra passagem e o jogo recusa:
##
##   aqueduto, meio do vao  (0,55 . 0,50)  FECHADO
##   aqueduto, lado oeste   (0,51 . 0,50)  FECHADO
##   aqueduto, lado leste   (0,60 . 0,48)  FECHADO
##   ponte do rio, a leste  (0,76 . 0,52)  FECHADO
##
## A RAZAO DE MARCAR NAO E CONECTIVIDADE: ela ja esta em zero inalcancaveis,
## entao isto nao conserta travessia nenhuma. E FIDELIDADE A ARTE — impede que
## o jogo desminta a propria pintura. Quem ve um aqueduto de pedra atravessando
## o canion espera atravessa-lo, e hoje bate numa parede invisivel em cima da
## ponte desenhada.
const TRAVESSIAS := {
	"ambar": [
		## O vao do aqueduto: faixa achatada ao longo do vao, do lado oeste ao
		## leste. Os tres pontos sondados caem dentro dela.
		{"centro": Vector2(0.555, 0.492), "raio": Vector2(0.070, 0.026)},
		## A ponte sobre o rio, a leste, junto da vila.
		{"centro": Vector2(0.765, 0.520), "raio": Vector2(0.028, 0.016)},
	],
}


func _initialize() -> void:
	var so := Snapshot.arg("--bioma", "")
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		if so != "" and bioma != so:
			continue
		var arte := String(macro.get("arte", ""))
		_pintar(bioma, arte, MONTANHAS.get(bioma, []), SUFIXO, "montanha")
		_pintar(bioma, arte, TRAVESSIAS.get(bioma, []), SUFIXO_TRAVESSIA, "travessia")
	quit(0)


func _pintar(bioma: String, arte: String, formas: Array, sufixo: String,
		o_que: String) -> void:
	if formas.is_empty():
		print("%-11s sem %s pintada: MOTIVO, nao pendencia (ver cabecalho)"
			% [bioma, o_que])
		return
	var tex := load(arte) as Texture2D
	if tex == null:
		push_error("%s: a arte nao abriu" % bioma)
		return
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var L := img.get_width()
	var A := img.get_height()
	var marcadas := 0
	for y in A:
		for x in L:
			var p := Vector2(float(x) / L, float(y) / A)
			for f: Dictionary in formas:
				var c: Vector2 = f["centro"]
				var r: Vector2 = f["raio"]
				var d := Vector2((p.x - c.x) / r.x, (p.y - c.y) / r.y)
				if d.length() <= 1.0:
					img.set_pixel(x, y, MARCA)
					marcadas += 1
					break
	var destino := arte.get_basename() + sufixo
	img.save_png(ProjectSettings.globalize_path(destino))
	print("%-11s %s: %d de %d pixels (%.1f%%) -> %s"
		% [bioma, o_que, marcadas, L * A, 100.0 * marcadas / float(L * A),
			destino.get_file()])
