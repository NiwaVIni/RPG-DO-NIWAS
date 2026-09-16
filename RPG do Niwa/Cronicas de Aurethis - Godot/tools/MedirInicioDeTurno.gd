extends Node

## O herói fica ESTÁTUA no começo do turno? Resposta por medição.
##
## Relato do cliente (13/09/2026): "na maioria das vezes quando algum herói
## inicia o turno ele fica sem se movimentar até eu entrar no grid de
## habilidades".
##
## Uma captura não responde isso — ela pega um quadro, e um quadro de um boneco
## respirando e um quadro de um boneco congelado são iguais. Aqui a batalha de
## verdade roda, o lado do jogador é jogado pelos mesmos métodos que as teclas
## chamam (`_confirmar`, `_executar_ataque`, `_encerrar_turno`,
## `_fechar_encarar`), e a cada começo de turno de herói se anota, por dois
## segundos e meio, o que o sprite dele está fazendo:
##
##   - quantas POSES e quantas TEXTURAS distintas passaram (respirar troca de
##     quadro a cada ~0,36 s quando é a vez dele);
##   - quanto o corpo sobe e desce (o balanço parado);
##   - e o estado interno que pode prender tudo: pose presa, andando, guarda.
##
## Roda com:
##   godot --headless --path . --fixed-fps 60 res://tools/MedirInicioDeTurno.tscn -- --test-lucca
##
## `--test-lucca` entra direto no combate e usa o save de demonstração, então
## nada do save do jogador é tocado.

const AMOSTRA := 2.5
const TURNOS_DE_HEROI := 10

var _cena: Node = null


func _ready() -> void:
	_cena = load("res://scenes/tactics/TacticsScene.tscn").instantiate()
	add_child(_cena)
	await _rodar()
	get_tree().quit()


func _rodar() -> void:
	var feitos := 0
	var congelados := 0
	var ultimo: Object = null
	var espera := 0
	while feitos < TURNOS_DE_HEROI and espera < 60 * 240:
		await get_tree().process_frame
		espera += 1
		var b = _cena.get("batalha")
		if b == null or b.terminou():
			if b != null and b.terminou():
				break
			continue
		var u = b.atual
		if u == null or not u.is_ally or u == ultimo:
			continue
		## Só depois que a cena devolveu o controle ao jogador.
		if int(_cena.get("_estado")) != int(_cena.Estado.MOVER):
			continue
		ultimo = u
		feitos += 1
		var r := await _amostrar(u)
		if r["congelado"]:
			congelados += 1
		print("[turno %d] %s: %d poses %s · %d texturas · balanço %.3f · presa %.2f · andando %s · guarda %s%s" % [
			feitos, u.unit_name, (r["poses"] as Array).size(), str(r["poses"]),
			int(r["texturas"]), float(r["balanco"]), float(r["presa"]),
			str(r["andando"]), str(r["guarda"]),
			"   <<< CONGELADO" if r["congelado"] else ""])
		await _jogar(u)
	print("[resumo] %d turnos de herói medidos, %d congelados" % [feitos, congelados])


func _amostrar(u) -> Dictionary:
	var s: UnitSprite3D = _cena.get("_sprites").get(u, null)
	var poses: Array[String] = []
	var texturas := {}
	var y_min := INF
	var y_max := -INF
	var presa := 0.0
	var andando := false
	var guarda := false
	var t := 0.0
	while t < AMOSTRA and s != null and is_instance_valid(s):
		await get_tree().process_frame
		t += get_process_delta_time()
		var p := s.pose_atual()
		if not poses.has(p):
			poses.append(p)
		if s._placa != null and s._placa.texture != null:
			texturas[s._placa.texture.get_instance_id()] = true
		y_min = minf(y_min, s.position.y)
		y_max = maxf(y_max, s.position.y)
		presa = maxf(presa, s._pose_presa)
		andando = andando or s._andando
		guarda = guarda or s._guarda
	var balanco := y_max - y_min if y_max > y_min else 0.0
	return {
		"poses": poses,
		"texturas": texturas.size(),
		"balanco": balanco,
		"presa": presa,
		"andando": andando,
		"guarda": guarda,
		## Congelado é o que o cliente descreve: nenhuma troca de quadro e nenhum
		## balanço em dois segundos e meio.
		"congelado": texturas.size() <= 1 and balanco < 0.01,
	}


## Aperta uma tecla DE VERDADE: o evento entra pela viewport e passa por todas
## as telas que escutam `_input` antes de chegar em `_unhandled_input` da
## batalha — o mesmo caminho do teclado do jogador. Chamar `_confirmar` direto
## pularia exatamente o trecho em que uma tela escondida poderia engolir a tecla.
func _tecla(codigo: Key) -> void:
	for apertada: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = codigo
		ev.physical_keycode = codigo
		ev.pressed = apertada
		get_viewport().push_input(ev)
		await get_tree().process_frame


## Joga o turno como o jogador jogaria: anda para uma casa qualquer do alcance,
## bate se tiver alguém colado, senão aguarda, e responde a direção.
func _jogar(u) -> void:
	var b = _cena.get("batalha")
	var casas: Array = b.tiles_de_movimento()
	## `--enter-na-casa`: o que o jogador faz de reflexo — Enter com o cursor
	## ainda em cima do próprio herói, que é "ficar parado". Depois de meio
	## segundo a cena tem de estar no MENU de ações; se ficou em ESPERA, travou.
	if OS.get_cmdline_user_args().has("--enter-na-casa"):
		await _tecla(KEY_ENTER)
		for _q in range(30):
			await get_tree().process_frame
		var estado := int(_cena.get("_estado"))
		var nome_estado: String = _cena.Estado.keys()[estado]
		print("    Enter na propria casa: estado %s%s" % [nome_estado,
			"   <<< TRAVOU" if estado == int(_cena.Estado.ESPERA) else ""])
		if estado == int(_cena.Estado.ESPERA):
			## Destrava como o jogador destrava, para a medição seguir.
			_cena._abrir_rede()
			await get_tree().process_frame
			_cena._ao_fechar_rede()
		b.aguardar()
		_cena._encerrar_turno()
		var lim := 0
		while lim < 600 and not b.terminou():
			if int(_cena.get("_estado")) == int(_cena.Estado.ENCARAR):
				_cena._fechar_encarar()
				return
			if b.atual != u:
				return
			await get_tree().process_frame
			lim += 1
		return
	## Primeiro o TECLADO. Desde 13/09/2026 não há cursor: a seta anda com o
	## herói casa a casa (`TacticsScene.andar_para`, lida segurada em `_process`)
	## e Enter abre as ações onde ele parou.
	var andou_por_tecla := false
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if _cena.andar_para(d):
			andou_por_tecla = true
			break
	if andou_por_tecla:
		var s: UnitSprite3D = (_cena.get("_sprites") as Dictionary)[u]
		var t := 0
		while s.andando() and t < 600:
			await get_tree().process_frame
			t += 1
	await _tecla(KEY_ENTER)
	print("    teclado: seta %s · Enter %s" % [
		"fez andar" if andou_por_tecla else "NAO FEZ ANDAR",
		"abriu as ações" if int(_cena.get("_estado")) == int(_cena.Estado.MENU) else "NAO ABRIU o menu"])
	if b.terminou() or b.atual != u:
		return
	var alvo = null
	for c in b.tiles_de_ataque(u):
		var o = b.grid.ocupante(c)
		if o != null and o.is_alive() and o.is_ally != u.is_ally:
			alvo = c
			break
	if alvo != null:
		await _cena._executar_ataque(alvo)
	else:
		b.aguardar()
		_cena._encerrar_turno()
	var limite := 0
	while limite < 600 and not b.terminou():
		if int(_cena.get("_estado")) == int(_cena.Estado.ENCARAR):
			_cena._fechar_encarar()
			return
		if b.atual != u:
			return
		await get_tree().process_frame
		limite += 1
