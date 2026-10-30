extends SceneTree

## AS QUATRO CAMADAS DE CAMINHADA, COMO O JOGO AS LÊ.
##
##   godot --headless --path . --script res://tools/CapturaCamadaDeCaminhada.gd
##
## Isto NÃO gera camada nenhuma e não repete conta de gerador. Ele abre o PNG
## que está no disco PELA VIA DO JOGO — `MascaraDoMundo.mascara()` e
## `MascaraDoMundo.estrada()`, as mesmas duas funções que a tela do mundo-múndi
## chama — e pinta o resultado por cima da arte, para o Diretor olhar.
##
## Por que não aproveitar a captura do gerador: aquela mostra o que o gerador
## tinha na memória no momento de gravar, e o que importa é o que o LEITOR
## devolve. Já aconteceu de bancada e cena discordarem porque a bancada não
## passava pela via do jogador ([[banco-nao-faz-o-que-a-cena-faz]]).
##
## ## O QUE CADA COR MOSTRA
##
##   vermelho   FECHADO     — mar, cânion, lava: não se anda
##   branco     ESTRADA     — se anda
##   sem tinta  terreno     — aberto na camada, mas BARRADO pela regra da
##                            estrada (cliente, 25/10/2026)
##
## Terreno sem tinta é de propósito: quem olha precisa ver a arte por baixo
## para julgar se a estrada passa onde a pintura desenhou traço.

const SAIDA := "res://capturas/camada_%s.png"
const LARGO := 724
const ALTO := 543


func _initialize() -> void:
	print("== AS QUATRO CAMADAS, LIDAS PELA VIA DO JOGO ==\n")
	print("%-11s %8s %8s %8s   %s" % [
		"bioma", "camada?", "fechado", "estrada", "arquivo"])
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var tex := load(String(macro.get("arte", ""))) as Texture2D
		if tex == null:
			continue
		var fechado := MascaraDoMundo.mascara(bioma)
		var estrada := MascaraDoMundo.estrada(bioma)
		var n := MascaraDoMundo.LARGURA * MascaraDoMundo.ALTURA
		var quantas := 0
		for i in n:
			if not estrada.is_empty() and estrada[i] == 1:
				quantas += 1
		var dest := SAIDA % bioma
		_capturar(dest, bioma, tex, fechado, estrada)
		print("%-11s %8s %7.1f%% %7.1f%%   %s" % [
			bioma,
			"LIDA" if MascaraDoMundo.tem_camada(bioma) else "derivada",
			100.0 * MascaraDoMundo.fracao_de(fechado),
			100.0 * quantas / n,
			dest.get_file()])
	quit(0)


## A arte com a camada por cima, no tamanho que se olha na tela.
func _capturar(dest: String, bioma: String, tex: Texture2D,
		fechado: PackedByteArray, estrada: PackedByteArray) -> void:
	var classes := MascaraDoMundo.classes(bioma)
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(LARGO, ALTO, Image.INTERPOLATE_LANCZOS)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	for y in ALTO:
		for x in LARGO:
			var cx := clampi(int(x * L / float(LARGO)), 0, L - 1)
			var cy := clampi(int(y * A / float(ALTO)), 0, A - 1)
			var i := cy * L + cx
			## UMA COR POR CLASSE, e sempre POR CIMA da pintura: o cliente
			## decide olhando se a parede esta onde o olho dele ve parede, e
			## camada em cinza fora de contexto nao responde isso.
			var c := classes[i] if not classes.is_empty() else -1
			var cor := Color.TRANSPARENT
			match c:
				MascaraDoMundo.CLASSE_MAR:
					cor = Color(0.20, 0.45, 1.00)
				MascaraDoMundo.CLASSE_MONTANHA:
					cor = Color(1.00, 0.25, 0.85)
				MascaraDoMundo.CLASSE_RIO:
					cor = Color(1.00, 0.25, 0.20)
				MascaraDoMundo.CLASSE_TRAVESSIA:
					cor = Color(0.30, 1.00, 0.40)
				MascaraDoMundo.CLASSE_ESTRADA:
					cor = Color(1.00, 1.00, 1.00)
			if cor.a > 0.0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(cor, 0.62))
	img.save_png(ProjectSettings.globalize_path(dest))
