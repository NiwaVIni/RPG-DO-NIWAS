extends Node

## Folha de POLIMENTO: os dezesseis ampliados, sobre uma régua.
##
## As outras folhas perguntam "cada um é diferente do outro?" (`FolhaElenco`) e
## "este gesto se distingue do parado?" (`FolhaEventos`). Esta pergunta uma
## terceira coisa, que é a do item 2.1 do plano:
##
##   **os dezesseis pisam na mesma linha, e têm a mesma altura?**
##
## E ela responde com NÚMERO, não com impressão. Julgar "pés no chão" a olho
## numa folha sem referência é o mesmo que julgar na captura do jogo — a coisa
## que o projeto proíbe. Por isso a folha desenha uma linha de chão contínua
## atravessando os dezesseis e uma linha de topo na altura mediana, e imprime,
## por herói, quanto o pé dele está fora do chão e quanto a altura dele foge da
## mediana. Polir vira uma lista de nomes.
##
##   godot --headless --path . res://tools/FolhaPolimento.tscn
##
## Argumentos depois de `--`:
##   --vista <v>   frente | costas | perfil (padrão: frente)
##   --pose <p>    a pose medida (padrão: parado)
##   --zoom <n>    ampliação (padrão 4)
##
## ## O que este instrumento NÃO responde
##
## Se a arte é BOA. Ele mede alinhamento e escala, que são duas propriedades
## geométricas — não sabe dizer se o rosto lê, se a paleta combina, se a
## silhueta é reconhecível a quarenta pixels. Um herói perfeitamente alinhado
## pode estar feio, e a folha vai aprovar.
##
## Do ruído, ela mede só o que é CONTABILIZÁVEL: cacos soltos e franja de meio
## alfa em volta da silhueta. Não mede mancha de compressão DENTRO do corpo, que
## é alta frequência de cor e pede outra conta.
##
## **Verde aqui não é licença para não olhar a imagem.**

## O mesmo piso que `tools/corta_folhas.py` usa para dizer "isto é corpo".
##
## São 200 de 255, e o número é copiado de lá de propósito. Eu usei 0,9 aqui e
## 200/255 = 0,784 no recortador, e passei uma iteração achando que a limpeza
## não tinha funcionado: o disco dizia zero fantasma e esta folha dizia
## cinquenta. **Dois instrumentos que medem a mesma coisa com limiares
## diferentes não discordam do mundo; discordam um do outro.**
const SOLIDO := 200.0 / 255.0

const MARGEM := 8
const RODAPE := 22


func _ready() -> void:
	var vista := _arg("--vista", SpriteFactory.FRENTE)
	var pose := _arg("--pose", "parado")
	var zoom := int(_arg("--zoom", "4"))

	var nomes := Identidades.nomes()
	var l := PartyLoadout.sugestao()

	## Mede antes de desenhar: a linha de chão e a de topo saem da mediana dos
	## dezesseis, e não de um número escrito à mão. Uma régua fixa diria que os
	## dezesseis estão errados juntos se a folha inteira subisse um pixel.
	var medidas: Array[Dictionary] = []
	for quem in nomes:
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome))
		var img := SpriteFactory.sprite(u, pose, vista).get_image()
		medidas.append(_medir(nome, img))

	var chao := _mediana(medidas, "pe")
	var topo := _mediana(medidas, "cabeca")
	var altura_tipica := maxf(1.0, chao - topo)

	## --- Relatório -----------------------------------------------------------
	print("\n[os dezesseis sobre a régua — %s / %s]" % [pose, vista])
	print("  chão mediano na linha %d, topo mediano na linha %d (altura %d)" % [
		int(chao), int(topo), int(altura_tipica)])
	print("  %-10s %6s %8s %8s" % ["quem", "pé", "altura", "desvio"])
	var fora: Array[String] = []
	for m in medidas:
		var desvio_pe := float(m["pe"]) - chao
		var alt := float(m["pe"]) - float(m["cabeca"])
		var desvio_alt := 100.0 * (alt - altura_tipica) / altura_tipica
		## A largura e a contagem de tinta entram no relatório por segurança, e
		## não por curiosidade: se os dezesseis saírem com pé e altura idênticos
		## ao pixel, a primeira hipótese tem de ser que eu estou medindo a mesma
		## imagem dezesseis vezes, e não que o recorte é perfeito. Largura e tinta
		## diferentes provam que são dezesseis desenhos.
		print("  %-10s %+6d %8d %+7.1f%%  larg %3d  tinta %5d" % [
			m["nome"], int(desvio_pe), int(alt), desvio_alt,
			int(m["dir"]) - int(m["esq"]) + 1, int(m["tinta"])])
		## Um pixel de folga no pé e cinco por cento na altura. Abaixo disso é
		## recorte, não desalinho: as folhas de origem não são milimétricas e
		## exigir zero produziria uma lista com dezesseis nomes, que é o mesmo
		## que uma lista vazia.
		if absf(desvio_pe) > 1.0 or absf(desvio_alt) > 5.0:
			fora.append("%s (pé %+d, altura %+.0f%%)" % [
				m["nome"], int(desvio_pe), desvio_alt])
	if fora.is_empty():
		print("  todos dentro da folga.")
	else:
		print("  <<< FORA DA RÉGUA: %s" % ", ".join(fora))

	## --- Sujeira de contorno -------------------------------------------------
	##
	## Duas coisas contadas, e as duas são o item 2.1 na parte "contorno limpo":
	##
	## `cacos`  ilhas de tinta desligadas do corpo. Ponta de lança que ficou de
	##          outra célula, respingo de sombra, letra de marca d'água. Uma
	##          ilha pequena longe do corpo é lixo com certeza.
	## `franja` pixels de meio alfa que NÃO encostam em pixel opaco. É a
	##          assinatura de JPEG: o recorte por limiar deixa um halo de tinta
	##          fantasma que, ampliado quatro vezes, vira uma auréola suja.
	##
	## Franja colada no corpo NÃO conta: ali meio alfa é antisserrilhado, que é
	## desejado. A diferença entre as duas é exatamente a vizinhança, e foi por
	## isso que a conta ficou assim.
	print("
[sujeira de contorno]")
	var sujos: Array[String] = []
	for m in medidas:
		var d := _sujeira(m["img"])
		if int(d["cacos"]) > 0 or int(d["franja"]) > 12:
			print("  %-10s cacos %3d (%d px)   franja solta %4d" % [
				m["nome"], int(d["cacos"]), int(d["px_cacos"]), int(d["franja"])])
			sujos.append(String(m["nome"]))
	if sujos.is_empty():
		print("  nenhum contorno sujo.")
	else:
		print("  <<< %d de %d precisam de limpeza: %s" % [
			sujos.size(), medidas.size(), ", ".join(sujos)])

	_desenhar(medidas, chao, topo, zoom, pose, vista)
	get_tree().quit(0)


## Pé, cabeça e largura de tinta de uma imagem de sprite.
##
## O pé é a ÚLTIMA linha com tinta, e não o `CHAO` da célula: o que interessa é
## onde o corpo termina de verdade, que é justamente o que pode estar errado.
func _medir(nome: String, img: Image) -> Dictionary:
	var pe := -1
	var cabeca := img.get_height()
	var esq := img.get_width()
	var dir := -1
	var tinta := 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a <= 0.02:
				continue
			tinta += 1
			pe = maxi(pe, y)
			cabeca = mini(cabeca, y)
			esq = mini(esq, x)
			dir = maxi(dir, x)
	return {
		"nome": nome, "img": img,
		"pe": float(pe if pe >= 0 else img.get_height() - 1),
		"cabeca": float(cabeca if dir >= 0 else 0),
		"esq": esq, "dir": dir, "tinta": tinta,
	}


## Cacos soltos e franja de meio alfa, por inundação a partir da maior ilha.
func _sujeira(img: Image) -> Dictionary:
	var l := img.get_width()
	var a := img.get_height()
	var visto := PackedByteArray()
	visto.resize(l * a)
	var ilhas: Array[int] = []
	var maior := 0
	var maior_i := -1
	## Todas as ilhas de tinta, por largura primeiro. O corpo é a maior; o resto
	## é caco por definição.
	for y0 in range(a):
		for x0 in range(l):
			var i0 := y0 * l + x0
			if visto[i0] == 1 or img.get_pixel(x0, y0).a <= 0.02:
				continue
			var fila: Array[int] = [i0]
			visto[i0] = 1
			var n := 0
			while not fila.is_empty():
				var i: int = fila.pop_back()
				n += 1
				var x := i % l
				var y := i / l
				## Oito vizinhos, como no limpador. Esta foi a TERCEIRA vez nesta
				## mesma passada em que o medidor e o limpador discordaram por
				## definição e não por defeito — limiar, depois vizinhança da
				## franja, agora vizinhança da ilha. Um par de pixels preso ao
				## corpo pela diagonal era um só corpo para quem limpa e um caco
				## solto para quem mede.
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						var nx: int = x + int(dx)
						var ny: int = y + int(dy)
						if nx < 0 or ny < 0 or nx >= l or ny >= a:
							continue
						var ni: int = ny * l + nx
						if visto[ni] == 1 or img.get_pixel(nx, ny).a <= 0.02:
							continue
						visto[ni] = 1
						fila.append(ni)
			if n > maior:
				maior = n
				maior_i = ilhas.size()
			ilhas.append(n)

	var cacos := 0
	var px := 0
	for i in range(ilhas.size()):
		if i == maior_i:
			continue
		cacos += 1
		px += ilhas[i]

	## Franja: meio alfa sem vizinho opaco. Colada no corpo é antisserrilhado.
	var franja := 0
	for y in range(a):
		for x in range(l):
			var c := img.get_pixel(x, y).a
			if c <= 0.02 or c >= SOLIDO:
				continue
			## Vizinhança de OITO, e não de quatro. É a mesma que `corta_folhas.py`
			## usa para limpar, e têm de ser a mesma pelo mesmo motivo do limiar:
			## um pixel que toca o corpo só na diagonal é antisserrilhado de
			## quina, e é desejado.
			##
			## Custou a segunda iteração desta mesma passada. Com quatro vizinhos
			## o disco dizia zero e a folha dizia trinta, e eu cheguei a suspeitar
			## do importador do Godot antes de desconfiar de mim. **Quando dois
			## instrumentos meus discordam, o primeiro suspeito é a definição, e
			## não o mundo.**
			var encosta := false
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var nx: int = x + int(dx)
					var ny: int = y + int(dy)
					if nx < 0 or ny < 0 or nx >= l or ny >= a:
						continue
					if img.get_pixel(nx, ny).a >= SOLIDO:
						encosta = true
						break
				if encosta:
					break
			if not encosta:
				franja += 1
	return {"cacos": cacos, "px_cacos": px, "franja": franja}


func _mediana(medidas: Array[Dictionary], chave: String) -> float:
	var v: Array[float] = []
	for m in medidas:
		v.append(float(m[chave]))
	v.sort()
	return v[v.size() / 2]


func _desenhar(medidas: Array[Dictionary], chao: float, topo: float, zoom: int,
		pose: String, vista: String) -> void:
	var cel_l := SpriteFactory.L * zoom
	var cel_a := SpriteFactory.A * zoom
	var largura := MARGEM * 2 + cel_l * medidas.size()
	var altura := MARGEM * 2 + cel_a + RODAPE
	var folha := Image.create_empty(largura, altura, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.09, 0.09, 0.12, 1.0))

	for i in range(medidas.size()):
		var x0 := MARGEM + cel_l * i
		## Faixa alternada: sem ela dezesseis bonecos ampliados viram uma parede
		## e o olho perde a conta de qual coluna é qual.
		if i % 2 == 1:
			_faixa(folha, x0, MARGEM, cel_l, cel_a, Color(1, 1, 1, 0.03))
		FolhaComum.colar(folha, medidas[i]["img"], x0, MARGEM, cel_l, cel_a)

	## A régua vem POR CIMA dos bonecos, e é o ponto da folha: uma linha que
	## passa atrás do pé não deixa ver se o pé a atravessa.
	var y_chao := MARGEM + int(chao) * zoom
	var y_topo := MARGEM + int(topo) * zoom
	_linha(folha, y_chao, Color(0.95, 0.45, 0.35, 0.85))
	_linha(folha, y_topo, Color(0.45, 0.70, 0.95, 0.55))

	var caminho := "res://capturas/folha_polimento.png"
	DirAccess.make_dir_recursive_absolute("res://capturas")
	var erro := folha.save_png(ProjectSettings.globalize_path(caminho))
	if erro != OK:
		push_error("Nao salvou a folha: %d" % erro)
		return
	print("  folha -> %s  (%s / %s, zoom %d)" % [caminho, pose, vista, zoom])


func _linha(folha: Image, y: int, cor: Color) -> void:
	if y < 0 or y >= folha.get_height():
		return
	for x in range(folha.get_width()):
		folha.set_pixel(x, y, folha.get_pixel(x, y).lerp(cor, cor.a))


func _faixa(folha: Image, x0: int, y0: int, l: int, a: int, cor: Color) -> void:
	for y in range(y0, mini(y0 + a, folha.get_height())):
		for x in range(x0, mini(x0 + l, folha.get_width())):
			folha.set_pixel(x, y, folha.get_pixel(x, y).lerp(cor, cor.a))


func _arg(chave: String, padrao: String) -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(chave)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else padrao
