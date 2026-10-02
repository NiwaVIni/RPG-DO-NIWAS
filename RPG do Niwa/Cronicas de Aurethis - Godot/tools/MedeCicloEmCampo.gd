extends SceneTree

## O CICLO DE PERNAS medido no jogo de verdade, vila CONTRA batalha.
##
##   godot --path . --fixed-fps 60 --script res://tools/MedeCicloEmCampo.gd -- \
##       --demo-tela vila --demo-vila santuario_raizes
##
## Responde UMA pergunta, a que o cliente fez em 30/09/2026 ("o boneco desliza
## com a perna parada"): quando o heroi atravessa uma casa, QUAL desenho aparece
## em cada quadro de tela? Imprime as duas tiras — o mesmo motor de caminhada,
## pela porta da vila e pela porta da batalha.
##
## Por que nao serve o que ja existe: `ConfereCaminhada` chama `andar()` num
## sprite que ela mesma monta, e passa. Ela prova que o MOTOR anda. Ela nao pode
## ver o que so existe dentro da `TacticsScene` — uma pose SEGURADA de acao
## sobrevivendo ao passo, o estado do turno recusando o passo, ou o corpo indo
## por um caminho que nao alimenta `_ciclo_dist`. Medir o motor por uma porta
## que o jogador nao usa nao mede o que o jogador ve.
##
## O que a tira mostra e o veredito:
##   - varios desenhos e `ciclo_dist` subindo  -> o ciclo anda; o defeito e outro;
##   - UM desenho so e `ciclo_dist` subindo    -> o corpo anda e a perna nao:
##                                                alguem esta segurando a pose;
##   - UM desenho e `ciclo_dist` parado        -> o corpo foi por fora de `andar()`;
##   - `anda` nunca liga                       -> o passo foi RECUSADO, e o
##                                                assunto e a casa, nao a perna.
##
## `--fixed-fps 60` e obrigatorio: sem ele o delta e o relogio de parede e a
## contagem de quadros sai da amostragem, nao do motor.

## Longo de proposito: a CORRIDA so comeca depois de `CASAS_PARA_CORRER` (4)
## casas seguidas, e cinco herois correm com a folha de ANDAR. Uma tira de tres
## casas nunca chega la — e era justamente a metade que faltava medir.
const QUADROS := 170

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _nota(texto: String) -> void:
	print("  >> " + texto)
	_falhas.append(texto)


## Uma tira: N quadros de tela, pedindo o passo seguinte assim que o anterior
## acaba — que e o que a seta SEGURADA faz, nos dois lugares.
func _tira(nome: String, titulo: String, s: UnitSprite3D, passo: Callable) -> Dictionary:
	print("\n--- %s ---" % titulo)
	var novos: Array[Image] = []
	print("   q | anda | pose                 |  ciclo_dist | pose_presa |   imagem")
	var desenhos := {}
	## E os PIXELS, nao so o nome da pose. Quatro nomes de pose podem cair no
	## mesmo recorte da folha: ali o `_pose` troca a cada quadro, a medicao passa,
	## e a perna continua parada na tela. O nome e o pedido; a imagem e a
	## entrega, e e a entrega que o cliente ve.
	var imagens := {}
	## A corrida em separado: o ciclo de andar pode estar perfeito e o de correr
	## parado, e e nele que cinco herois caem na folha de andar.
	var correu := {}
	var corr_img := {}
	var andou_algum := false
	var dist0 := float(s.get("_ciclo_dist"))
	var dist_max := dist0
	var recusas := 0
	for q in QUADROS:
		if not s.andando():
			if not bool(passo.call()):
				recusas += 1
		await process_frame
		var anda := s.andando()
		andou_algum = andou_algum or anda
		var pose := s.pose_atual()
		var dist := float(s.get("_ciclo_dist"))
		dist_max = maxf(dist_max, dist)
		var img := _marca_da_imagem(s)
		## O desenho novo entra na tira ANTES de a marca ser anotada: anotada
		## primeiro, `has(img)` seria sempre verdadeiro e a tira sairia vazia.
		if anda and not imagens.has(img):
			var nova := _imagem_da_placa(s)
			if nova != null:
				novos.append(nova.duplicate() as Image)
		if anda:
			desenhos[pose] = int(desenhos.get(pose, 0)) + 1
			imagens[img] = int(imagens.get(img, 0)) + 1
		if anda and bool(s.get("_ciclo_corre")):
			correu[pose] = int(correu.get(pose, 0)) + 1
			corr_img[img] = true
		print("  %3d |  %s  %s | %-20s | %11.4f | %.3f      | %s" % [
			q, ("S" if anda else "."), ("C" if bool(s.get("_ciclo_corre")) else " "),
			pose, dist, float(s.get("_pose_presa")), img])
	print("  poses   DURANTE o passo: %d  %s" % [desenhos.size(), desenhos])
	print("  IMAGENS DURANTE o passo: %d  %s" % [imagens.size(), imagens.keys()])
	if correu.is_empty():
		print("  a CORRIDA nao comecou nesta tira (precisa de %d casas seguidas)"
			% UnitSprite3D.CASAS_PARA_CORRER)
	else:
		print("  CORRENDO: %d poses %s / %d imagens" % [correu.size(), correu, corr_img.size()])
	print("  ciclo_dist andou: %.4f   passos recusados: %d" % [dist_max - dist0, recusas])
	_salvar_tira(nome, novos)
	return {"desenhos": desenhos.size(), "imagens": imagens.size(), "andou": andou_algum,
		"dist": dist_max - dist0, "recusas": recusas,
		"corr_poses": correu.size(), "corr_imagens": corr_img.size()}


## O TURNO DA IA, que e o unico caminho que passa a rota INTEIRA de uma vez
## (`andar(rota)`, sem `encadeado`). O jogador nunca entra por aqui.
##
## Existe porque o relato do cliente — "o boneco DESLIZA com a perna parada" —
## descreve corpo andando e perna parada, e no caminho do jogador nao se
## reproduziu em lugar nenhum. Sobra o bicho: se a perna dele parar, o que ele
## viu foi um inimigo atravessando o campo, e nao um heroi.
##
## Aqui nao se pede passo nenhum: quem anda e a IA, no tempo dela. A medicao so
## espera o corpo comecar a se mexer e anota o que o desenho faz enquanto isso.
func _medir_ia(cena: Node, batalha: TacticsBattle) -> void:
	var quem: TacticalUnit = null
	var s: UnitSprite3D = null
	## Espera alguem que NAO e do grupo comecar a andar sozinho.
	for i in 3600:
		await process_frame
		var u: TacticalUnit = batalha.atual
		if u == null or u.is_ally:
			continue
		var sp: UnitSprite3D = (cena.get("_sprites") as Dictionary).get(u)
		if sp != null and sp.andando():
			quem = u
			s = sp
			break
	if s == null:
		print("\n  nenhum bicho andou no tempo da medicao — turno da IA nao coberto")
		return
	print("\n--- TURNO DA IA — %s andando sozinho ---" % quem.unit_name)
	print("   q | anda | pose                 |  ciclo_dist | imagem")
	var poses := {}
	var imagens := {}
	var novos: Array[Image] = []
	var d0 := float(s.get("_ciclo_dist"))
	var dmax := d0
	for q in 120:
		if not s.andando():
			break
		var pose := s.pose_atual()
		var img := _marca_da_imagem(s)
		if not imagens.has(img):
			var nova := _imagem_da_placa(s)
			if nova != null:
				novos.append(nova.duplicate() as Image)
		poses[pose] = int(poses.get(pose, 0)) + 1
		imagens[img] = true
		dmax = maxf(dmax, float(s.get("_ciclo_dist")))
		print("  %3d |  S   | %-20s | %11.4f | %s" % [
			q, pose, float(s.get("_ciclo_dist")), img])
		await process_frame
	print("  poses: %d %s / IMAGENS: %d   ciclo_dist +%.3f" % [
		poses.size(), poses, imagens.size(), dmax - d0])
	_salvar_tira("ia_%s" % quem.unit_name.replace(" ", "_"), novos)
	if imagens.size() <= 1:
		_nota("turno da IA (%s): UMA imagem so durante o passo — a perna do bicho nao anda" % quem.unit_name)
	else:
		print("  ok   turno da IA: %d imagens no passo" % imagens.size())


## A marca do que esta NA PLACA agora: oito casas do hash dos bytes da imagem.
## Duas marcas iguais sao o mesmo desenho, com o nome da pose que for.
func _marca_da_imagem(s: UnitSprite3D) -> String:
	var im := _imagem_da_placa(s)
	if im == null:
		return "sem-imagem"
	return "%08x" % (hash(im.get_data()) & 0xFFFFFFFF)


func _imagem_da_placa(s: UnitSprite3D) -> Image:
	var placa: Sprite3D = s.get("_placa")
	if placa == null or placa.texture == null:
		return null
	return placa.texture.get_image()


## A TIRA, em PNG: um quadro ao lado do outro, na ordem em que apareceram.
##
## O contador de imagens distintas ja prova que o desenho troca. A tira existe
## para o cliente PODER OLHAR — foi olhando que ele viu o defeito, e uma contagem
## nao se confere com o olho. Monta a imagem a mao em vez de fotografar a tela:
## a foto do viewport sai nula em headless, e o que interessa aqui e a placa.
func _salvar_tira(nome: String, quadros: Array[Image]) -> void:
	if quadros.is_empty():
		return
	var l := 0
	var a := 0
	for im: Image in quadros:
		l += im.get_width()
		a = maxi(a, im.get_height())
	var folha := Image.create(l, a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.07, 0.07, 0.09, 1.0))
	var x := 0
	for im: Image in quadros:
		var c := im.duplicate() as Image
		c.convert(Image.FORMAT_RGBA8)
		folha.blit_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(x, a - c.get_height()))
		x += c.get_width()
	var pasta := "res://capturas/ciclo"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
	var caminho := "%s/%s.png" % [pasta, nome]
	folha.save_png(caminho)
	print("  tira: %s  (%d quadros, %dx%d)" % [caminho, quadros.size(), l, a])


func _veredito(onde: String, r: Dictionary) -> void:
	if not bool(r["andou"]):
		_nota("%s: o passo nunca ACONTECEU (%d recusas) — e a casa, nao a perna" % [onde, int(r["recusas"])])
	elif int(r["imagens"]) <= 1 and float(r["dist"]) <= 0.001:
		_nota("%s: uma imagem so E ciclo_dist parado — o corpo foi por fora de andar()" % onde)
	elif int(r["desenhos"]) <= 1:
		_nota("%s: uma pose so com ciclo_dist andando %.3f — a POSE esta segurada" % [onde, float(r["dist"])])
	elif int(r["imagens"]) <= 1:
		## O caso que o nome da pose esconde: o jogo PEDE quadros diferentes e a
		## folha devolve o mesmo recorte para todos. Na tela e uma perna parada.
		_nota("%s: %d poses no passo mas UMA imagem so — a folha devolve o mesmo recorte" % [
			onde, int(r["desenhos"])])
	else:
		print("  ok   %s: %d poses / %d imagens no passo, ciclo_dist +%.3f" % [
			onde, int(r["desenhos"]), int(r["imagens"]), float(r["dist"])])
	## A corrida e cobrada por fora: ela pode nem ter comecado, e ai nao ha o que
	## aprovar nem o que reprovar — o silencio aqui e honesto.
	if int(r["corr_poses"]) > 0 and int(r["corr_imagens"]) <= 1:
		_nota("%s CORRENDO: %d poses mas UMA imagem so — a perna para na corrida" % [
			onde, int(r["corr_poses"])])


func _rodar() -> void:
	create_timer(120.0).timeout.connect(func() -> void:
		_nota("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)

	## --- A VILA (o caminho que o cliente diz que funciona) ---
	## Pedida a vila, ESPERA por ela. Quarenta quadros bastavam quase sempre, e
	## "quase sempre" fazia a corrida cair no ramo da batalha normal e medir outra
	## coisa sem avisar. Medicao que muda de assunto por tempo de carga nao mede.
	var quer_vila := Snapshot.arg("--demo-tela", "") == "vila"
	if quer_vila:
		for i in 600:
			if cena.get("_vila") != null:
				break
			await process_frame
	var vila: VilaCena = cena.get("_vila")
	if quer_vila and vila == null:
		_nota("--demo-tela vila foi pedida e a vila nunca apareceu")
		_sair()
		return
	if vila == null:
		## Sem `--demo-tela` o jogo abre direto numa batalha NORMAL. E a outra
		## metade da pergunta: se a perna para nas duas, o conserto de 8fcd718b
		## pegou vila e mundo e nunca pegou o campo.
		print("  batalha NORMAL (sem --demo-tela): a vila fica de fora desta corrida")
		## As bandeiras de demonstracao SAEM agora. Elas serviram para montar a
		## batalha (o jogo normal abre no ACAMPAMENTO, e daqui nao se clica nele),
		## mas com `_demo_ocioso` ligado o turno do aliado para num ramo proprio,
		## e com `_demo_tela` ligado ele cai no menu com `moved = true`. Dos dois
		## jeitos a medicao mediria a demonstracao. Limpas, a vez do aliado entra
		## por `_entrar_mover()` — o caminho do jogador.
		cena.set("_demo_ocioso", false)
		cena.set("_demo_menu", false)
		cena.set("_demo_critico", false)
		cena.set("_demo_tela", "")
		await _medir_batalha(cena, "batalha normal")
		_sair()
		return
	var id := vila.id
	print("  masmorra: %s" % id)
	var lider: UnitSprite3D = vila.get("_lider")
	if lider == null:
		_nota("a vila nao tem lider")
		_sair()
		return
	print("  heroi na vila: %s" % (vila.get("_unidade") as TacticalUnit).unit_name)
	## A ronda PARA: um bicho encostando no grupo no meio da tira trocaria a
	## cena de baixo da medicao.
	for k: String in vila._ronda:
		(vila._ronda[k] as Dictionary)["espera"] = 999.0
	## Uma direcao que de passagem de verdade, e nao a primeira que eu chutar.
	var dv := Vector2i.ZERO
	for d: Vector2i in BattleGrid.CARDEAIS:
		var c: Vector2i = vila.celula_do_grupo() + d
		if vila.grade.pisavel(c) and vila.grade.livre(c):
			dv = d
			break
	if dv == Vector2i.ZERO:
		_nota("o grupo nao tem casa livre ao lado na vila")
	else:
		var rv := await _tira("vila_%s" % id, "VILA (%s) andando para %s" % [id, dv], lider,
			func() -> bool:
				vila.andar_para(dv)
				return true)
		_veredito("vila", rv)

	## --- A BATALHA DA MASMORRA (o caminho de que ele reclama) ---
	## Encosta no bicho pelo caminho do jogador, como a ConfereEncontro faz.
	var bicho: Dictionary = (Vilas.bichos(id) as Array)[0]
	var onde: Vector2i = vila.celulas_dos_bichos().get(String(bicho["id"]), Vector2i(bicho["cell"]))
	var ao_lado := onde + Vector2i(0, 1)
	for d: Vector2i in BattleGrid.CARDEAIS:
		if vila.grade.pisavel(onde + d):
			ao_lado = onde + d
			break
	vila._repor_na_casa(ao_lado)
	await _esperar(2)
	vila.andar_para(onde - ao_lado)
	await _esperar(20)

	## O `--demo-tela` SAI antes da batalha. Com ele ligado o turno do aliado cai
	## direto no menu com `moved = true` (TacticsScene, no ramo `u.is_ally and
	## (_demo_menu or _demo_tela != "")`), e `andar_para` recusa todo passo porque
	## o estado nao e MOVER. Medir com ele ligado mediria a demonstracao, e nao
	## o jogo.
	cena.set("_demo_tela", "")
	cena.call("_ao_confirmar_preparacao")
	await _esperar(60)
	await _medir_batalha(cena, "batalha de masmorra")
	_sair()


## A batalha, heroi por heroi, ate um deles conseguir dar um passo.
##
## Percorre a fila de propósito: o primeiro da vez pode estar com as quatro
## vizinhas ocupadas (o tampao da colocacao), e parar no primeiro confundiria
## "este heroi esta preso" com "a perna nao anda". Cada recusa sai com o motivo
## de cada uma das quatro casas, que e o que separa as duas coisas.
func _medir_batalha(cena: Node, rotulo: String) -> void:
	## A batalha pode ainda estar sendo montada, ou estar atras da tela de
	## PREPARACAO — o jogo normal abre nela. Espera, e confirma se for o caso.
	var batalha: TacticsBattle = cena.get("batalha")
	for i in 600:
		if batalha != null:
			break
		var prep: CanvasLayer = cena.get("prep")
		if prep != null and prep.visible:
			cena.call("_ao_confirmar_preparacao")
		await process_frame
		batalha = cena.get("batalha")
	if batalha == null:
		_nota("%s: nao ha batalha montada" % rotulo)
		return
	## `--so-ia` pula o heroi e vai direto ao bicho. A tira do heroi e longa (170
	## quadros, para a corrida comecar) e o motor tem caido no fim de corridas
	## longas; amarrar a medicao do bicho ao fim dela e perder as duas de uma vez.
	if OS.get_cmdline_user_args().has("--so-ia"):
		for i in 12:
			if batalha.atual != null and not batalha.atual.is_ally:
				break
			cena.call("_encerrar_turno", false)
			await _esperar(20)
		await _medir_ia(cena, batalha)
		return
	var presos: Array[String] = []
	for tentativa in 8:
		var pronto := false
		for i in 900:
			await process_frame
			var q: TacticalUnit = batalha.atual
			if q != null and q.is_ally and int(cena.get("_estado")) == 1 and not q.moved:
				pronto = true
				break
		var alvo: TacticalUnit = batalha.atual
		if not pronto or alvo == null:
			_nota("%s: nenhum aliado chegou a vez com o estado MOVER (estado=%s)" % [
				rotulo, cena.get("_estado")])
			return
		var sb: UnitSprite3D = (cena.get("_sprites") as Dictionary).get(alvo)
		var azul := batalha.tiles_de_movimento()
		print("\n  vez de %s em %s — o azul promete %d casas" % [
			alvo.unit_name, alvo.cell, azul.size()])
		## O PORQUE de cada vizinha, antes de pedir o passo.
		for d: Vector2i in BattleGrid.CARDEAIS:
			var c: Vector2i = alvo.cell + d
			var motivos: Array[String] = []
			if not azul.has(c):
				motivos.append("fora do azul")
			if not batalha.grid.livre(c):
				motivos.append("OCUPADA")
			if not batalha.grid.passagem_livre(alvo, alvo.cell, c):
				motivos.append("sem passagem")
			print("      %s -> %s" % [c, ("livre" if motivos.is_empty() else ", ".join(motivos))])
		var db := Vector2i.ZERO
		for d: Vector2i in BattleGrid.CARDEAIS:
			if bool(cena.call("andar_para", d)):
				db = d
				break
		if db == Vector2i.ZERO:
			presos.append("%s em %s (azul promete %d)" % [alvo.unit_name, alvo.cell, azul.size()])
			cena.call("_encerrar_turno", false)
			await _esperar(30)
			continue
		## SEGUE EM FRENTE enquanto der, e dobra a esquina quando nao der. Repetir
		## uma direcao fixa parava na primeira parede, e parar antes da quarta casa
		## e nunca chegar na CORRIDA — que e metade do que esta tira existe para ver.
		var rb := await _tira("%s_%s" % [rotulo.replace(" ", "_"), alvo.unit_name],
			"%s — %s andando desde %s" % [rotulo, alvo.unit_name, alvo.cell], sb,
			func() -> bool:
				if bool(cena.call("andar_para", db)):
					return true
				for d: Vector2i in BattleGrid.CARDEAIS:
					if bool(cena.call("andar_para", d)):
						return true
				return false)
		_veredito(rotulo, rb)
		if not presos.is_empty():
			_nota("%s: %d heroi(s) sem NENHUMA vizinha aceitavel, com o azul prometendo casas: %s" % [
				rotulo, presos.size(), "; ".join(presos)])
		## E o bicho, que anda por outra porta. Depois do heroi de proposito: o
		## turno da IA so chega quando o grupo passa a vez.
		cena.call("_encerrar_turno", false)
		await _medir_ia(cena, batalha)
		return
	_nota("%s: oito vezes seguidas sem um heroi que possa dar um passo: %s" % [
		rotulo, "; ".join(presos)])


func _sair() -> void:
	print("\n%s" % ("CICLO OK NOS DOIS LUGARES" if _falhas.is_empty()
		else "CICLO: %d ACHADO(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
