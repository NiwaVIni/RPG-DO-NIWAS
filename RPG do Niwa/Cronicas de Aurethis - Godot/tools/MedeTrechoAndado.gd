extends SceneTree

## UM JOGADOR QUE SEGURA UMA DIREÇÃO CHEGA AO LUGAR VIZINHO?
##
##   godot --headless --path . --script res://tools/MedeTrechoAndado.gd
##
## É o critério de aceitação da repintura (Diretor, 26/10/2026), e foi escolhido
## por SOBREVIVER ao defeito: ele não mede célula nem classe nem fração — mede
## se o jogador chega. Camada quebrada de qualquer jeito derruba este número.
##
## ## Por que não serve a cobrança que já existia
##
## `_andar_pela_estrada`, em `tests/CenariosTests.gd`, faz BUSCA a cada quadro:
## ela escolhe o passo que leva ao destino. O jogador não busca — ele segura uma
## direção. A suíte andava de Porto das Velas a Campina do Sol e passava verde
## com o cliente preso, porque o banco tinha um poder que a cena não dá a
## ninguém. Não é mentira nem descuido: é instrumento medindo outra coisa.
##
## ## O jogador daqui é o MAIS BURRO POSSÍVEL, e isto é ressalva, não defeito
##
## Ele anda no eixo que falta mais e, quando barra, tenta o outro. Uma pessoa VÊ
## a estrada e desvia de propósito. Então um trecho que ele não atravessa NÃO
## prova que um humano não atravessa; prova que o caminho exige olhar célula por
## célula. O contrário vale inteiro: trecho que o burro atravessa, qualquer um
## atravessa. É piso, e é por isso que serve de cobrança.
##
## Os 50 trechos: cada uma das 25 regiões até a VIZINHA MAIS PRÓXIMA do mesmo
## bioma, nos dois sentidos.

const QUADRO := 1.0 / 60.0
const LIMITE_DE_QUADROS := 1800
const CHEGOU := 0.03


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	print("== O JOGADOR BURRO CHEGA? ==")
	print("segura o eixo que falta mais; desliza no outro quando barra\n")
	var tela := MundoScreen.new()
	get_root().add_child(tela)
	await process_frame

	var pares := _pares()
	var chegaram := 0
	var faltaram: Array[String] = []
	## OS QUE NAO CHEGARAM SE DIVIDEM EM DOIS, e so a divisao e util: trecho sem
	## caminho e mundo partido, trecho com caminho e burrice do instrumento. O
	## alagamento e de QUATRO vizinhos — diagonal passa por fresta de uma celula,
	## e fresta de uma celula nao e caminho para quem tem largura.
	var sem_caminho: Array[String] = []
	var so_burrice := 0
	for par: Array in pares:
		var de := String(par[0])
		var para := String(par[1])
		var bioma := MundoMapa.bioma_de(de)
		var p := ProgressoMundo.inicial()
		p.regiao = de
		tela.livre = true
		tela.abrir(p)
		var destino: Vector2 = MundoMapa.REGIOES[para]["pos"]
		tela.heroi = MundoMapa.REGIOES[de]["pos"]
		var andou := _ir(tela, destino)
		if andou:
			chegaram += 1
		else:
			var tem := _alaga_ate(bioma, MundoMapa.REGIOES[de]["pos"], destino)
			if tem:
				so_burrice += 1
			else:
				sem_caminho.append("%s->%s (%s)" % [de, para, bioma])
			faltaram.append("%s->%s (%s, parou a %.3f, caminho %s)" % [de, para,
				bioma, (tela.heroi - destino).length(), "EXISTE" if tem else "NAO EXISTE"])
	## ESTE NUMERO NAO E PORTAO, E A NOTA EXISTE PARA ELE NAO VIRAR UM.
	##
	## Medido em 26/10/2026: dos trechos que o andarilho NAO atravessou, 23 de
	## 23 TINHAM caminho e 0 nao tinham. Ou seja, o numero mede a BURRICE DO
	## INSTRUMENTO e nao o mundo — e portao que mede o instrumento SOBE SOZINHO
	## quando alguem melhora o instrumento, sem o mundo ter mudado. Promove-lo a
	## criterio de aceitacao por "parecer numero de qualidade" seria trocar uma
	## medida do mundo por uma medida de nos mesmos.
	##
	## O PORTAO e a linha de baixo: alagamento de quatro vizinhos, zero pares sem
	## caminho. Este aqui e PISO DECLARADO: nao pode regredir de 27, e nada mais.
	print("CHEGOU EM %d DE %d TRECHOS" % [chegaram, pares.size()])
	print("  dos que nao chegaram: %d TEM caminho (burrice do instrumento), %d NAO tem"
		% [so_burrice, sem_caminho.size()])
	if not sem_caminho.is_empty():
		print("  MUNDO PARTIDO nestes: %s" % [sem_caminho])
	if not faltaram.is_empty():
		print("nao chegaram:")
		for f: String in faltaram:
			print("  %s" % f)
	quit(0)


## O jogador burro: o eixo que falta mais, e o outro quando o primeiro barra.
func _ir(tela: MundoScreen, destino: Vector2) -> bool:
	for _q in range(LIMITE_DE_QUADROS):
		var falta := destino - tela.heroi
		if falta.length() < CHEGOU:
			return true
		var dir := Vector2(signf(falta.x), 0.0) if absf(falta.x) >= absf(falta.y) \
			else Vector2(0.0, signf(falta.y))
		var antes := tela.heroi
		tela.andar(dir, QUADRO)
		if (tela.heroi - antes).length() < 0.00001:
			## Barrou: tenta o outro eixo, que e tudo que um burro sabe fazer.
			var outro := Vector2(0.0, signf(falta.y)) if dir.x != 0.0 \
				else Vector2(signf(falta.x), 0.0)
			if outro == Vector2.ZERO:
				return false
			tela.andar(outro, QUADRO)
			if (tela.heroi - antes).length() < 0.00001:
				return false
	return false


## Cada regiao ate a vizinha mais proxima do mesmo bioma, nos dois sentidos.
func _pares() -> Array:
	var saida: Array = []
	for de: String in MundoMapa.REGIOES:
		var bioma := MundoMapa.bioma_de(de)
		var meu: Vector2 = MundoMapa.REGIOES[de]["pos"]
		var perto := ""
		var dist := 1e9
		for outro: String in MundoMapa.regioes_do_bioma(bioma):
			if outro == de:
				continue
			var d := (Vector2(MundoMapa.REGIOES[outro]["pos"]) - meu).length()
			if d < dist:
				dist = d
				perto = outro
		if perto == "":
			continue
		saida.append([de, perto])
		saida.append([perto, de])
	return saida


## Da deste ponto ate aquele, alagando o andavel por quatro vizinhos?
##
## Esta e a mesma conta da recusa (f) do gravador — "saindo da casa de uma
## regiao se alcanca as casas de TODAS as regioes do bioma" —, escrita uma vez e
## usada nas duas: aqui para separar mundo partido de burrice, e la para recusar
## antes de o PNG existir.
func _alaga_ate(bioma: String, de: Vector2, para: Vector2) -> bool:
	var m := MascaraDoMundo.mascara(bioma)
	if m.is_empty():
		return true
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var inicio := Vector2i(clampi(int(de.x * L), 0, L - 1), clampi(int(de.y * A), 0, A - 1))
	var fim := Vector2i(clampi(int(para.x * L), 0, L - 1), clampi(int(para.y * A), 0, A - 1))
	if m[inicio.y * L + inicio.x] == 0 or m[fim.y * L + fim.x] == 0:
		return false
	var visto := PackedByteArray()
	visto.resize(L * A)
	var fila: Array[Vector2i] = [inicio]
	visto[inicio.y * L + inicio.x] = 1
	while not fila.is_empty():
		var c: Vector2i = fila.pop_back()
		if c == fim:
			return true
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= L or n.y >= A:
				continue
			var i := n.y * L + n.x
			if visto[i] == 1 or m[i] == 0:
				continue
			visto[i] = 1
			fila.append(n)
	return false
