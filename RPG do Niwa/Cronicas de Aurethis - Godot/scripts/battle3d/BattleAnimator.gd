class_name BattleAnimator
extends Node

## Fila de animação da batalha, separada da cena.
##
## O BattleManager resolve as regras de forma síncrona e pode disparar várias
## ações seguidas (o grupo age, depois o inimigo responde). Aqui elas entram
## numa fila e tocam EM ORDEM, uma esperando a outra terminar.
##
## A cena continua dona da interface: este nó só avisa, por sinal, quando o
## HP exibido deve mudar e quando a fila começa e termina.
##
## A câmera não mora mais aqui: quem enquadra é o BattleCameraController. Este
## nó apenas diz QUANDO cada enquadramento entra, porque é ele que conhece o
## tempo exato de cada beat da animação (avanço, contato, viagem da magia).

## O HP a mostrar nos cards mudou (mapa Combatant -> int).
signal hp_exibido_mudou(mapa: Dictionary)
## A fila começou a tocar — hora de recolher menus.
signal fila_iniciou()
## A fila esvaziou — a interface volta ao normal.
signal fila_terminou()

## Nó onde os efeitos visuais são criados (a própria cena de batalha).
var cena: Node3D
var cam: BattleCameraController
## Mapa vivo Combatant -> BattleActor3D, mantido pela cena.
var atores: Dictionary = {}

var fila: Array = []
var animando := false

func configurar(cena_dona: Node3D, camera_ctrl: BattleCameraController, mapa_atores: Dictionary) -> void:
	cena = cena_dona
	cam = camera_ctrl
	atores = mapa_atores

func _ator(c: Combatant) -> BattleActor3D:
	return atores.get(c)

# --------------------------------------------------------------------- fila

func enfileirar(ator: Combatant, alvos: Array, tipo: String, tier: int, cor: String) -> void:
	# Fotografa o HP de todos ANTES da ação: é dessa diferença que sai o
	# número de dano, já que o BattleManager aplica o efeito na hora.
	var snapshot := {}
	for c in atores.keys():
		snapshot[c] = c.hp
	fila.append({
		"ator": ator, "alvos": alvos, "tipo": tipo,
		"tier": tier, "cor": cor, "hp_antes": snapshot,
	})
	if not animando:
		_processar_fila()

func _processar_fila() -> void:
	animando = true
	fila_iniciou.emit()

	while not fila.is_empty():
		var acao: Dictionary = fila.pop_front()
		hp_exibido_mudou.emit(acao["hp_antes"].duplicate())

		# O HP resultante desta ação é o estado de antes da PRÓXIMA da fila,
		# ou o valor real se esta foi a última.
		var hp_depois := {}
		if fila.is_empty():
			for c in atores.keys():
				hp_depois[c] = c.hp
		else:
			hp_depois = fila[0]["hp_antes"].duplicate()
		acao["hp_depois"] = hp_depois

		await _tocar(acao)

		hp_exibido_mudou.emit(hp_depois.duplicate())
		_atualizar_mortos()
		await get_tree().create_timer(0.12).timeout

	animando = false
	_reassentar()
	fila_terminou.emit()

## Depois da fila, devolve câmera e modelos ao lugar. Uma animação interrompida
## (alvo que morre no meio, troca de personagem) deixaria o boneco fora da
## marca, e o erro se acumularia a cada rodada.
func _reassentar() -> void:
	if cam:
		cam.camera_retorno()
	for c in atores.keys():
		var a: BattleActor3D = _ator(c)
		if a and a.position.distance_to(a.posicao_base) > 0.01:
			var ta := a.create_tween()
			ta.tween_property(a, "position", a.posicao_base, 0.25)

## Quanto de HP esta ação tirou (positivo) ou devolveu (negativo) do alvo.
func _delta_hp(acao: Dictionary, alvo: Combatant) -> int:
	var antes: Dictionary = acao["hp_antes"]
	var depois: Dictionary = acao.get("hp_depois", {})
	if not antes.has(alvo) or not depois.has(alvo):
		return 0
	return int(antes[alvo]) - int(depois[alvo])

# ----------------------------------------------------------------- execução

func _tocar(acao: Dictionary) -> void:
	var ator_c: Combatant = acao["ator"]
	var ator: BattleActor3D = _ator(ator_c)
	if ator == null:
		return

	var alvos: Array = acao["alvos"]
	var tipo: String = acao["tipo"]

	# Quem age é um inimigo? Então isto é uma interrupção do ponto de vista do
	# jogador: a câmera VIRA para ele, mais rápido e com giro maior, em vez de
	# fazer a aproximação suave de quem escolheu o comando.
	if cam:
		if ator_c.is_enemy:
			cam.camera_focar_interrupcao(ator)
			await get_tree().create_timer(0.16).timeout
		else:
			cam.camera_focar_ator(ator, 0.30)

	match tipo:
		"ataque":
			await _tocar_ataque(acao, ator, alvos)
		"elemento", "cura":
			await _tocar_elemento(acao, ator, alvos, tipo)
		"defesa":
			if cam:
				cam.camera_focar_ator(ator, 0.30)
			await ator.animar_defesa()

func _tocar_ataque(acao: Dictionary, ator: BattleActor3D, alvos: Array) -> void:
	var alvo_c: Combatant = alvos[0] if not alvos.is_empty() else null
	var alvo: BattleActor3D = _ator(alvo_c) if alvo_c else null
	if alvo == null:
		return

	var tier := int(acao["tier"])

	# A câmera entra no avanço JUNTO com o personagem, não depois: ela precisa
	# estar chegando enquanto ele corre, senão o movimento vira um corte tardio.
	if cam:
		cam.camera_ataque(ator, alvo, tier)
	await ator.animar_ataque(tier, alvo.global_position)

	var ponto := alvo.global_position + Vector3(0, 1.0, 0)
	var delta := _delta_hp(acao, alvo_c)
	if delta > 0:
		# Contato: fecha em cima do alvo no mesmo quadro em que o corte aparece.
		if cam:
			cam.camera_impacto(ator, alvo, tier)
		SpellFX.corte(cena, ponto, tier)
		# O peso da reação acompanha o nível do golpe.
		alvo.animar_dano(tier)
		DamageNumber.mostrar(cena, ponto, delta)
		# Feroz sacode a câmera, dando peso ao golpe mais caro.
		if tier >= AttackTiers.FEROZ and cam:
			cam.tremor(0.10, 0.22)
	else:
		DamageNumber.mostrar(cena, ponto, 0, "erro")

	# Deixa o impacto respirar e volta para o enquadramento do ator — é nele
	# que o menu de combo reabre, então a câmera já espera lá.
	await get_tree().create_timer(0.22).timeout
	if cam:
		cam.camera_focar_ator(ator, 0.40)

## Magia em cinco tempos: conjuração, carga, liberação, viagem e impacto.
## A câmera segue os mesmos cinco tempos.
func _tocar_elemento(acao: Dictionary, ator: BattleActor3D, alvos: Array, tipo: String) -> void:
	var cor_nome: String = acao["cor"]

	# Primeiro o conjurador: o jogador precisa ver de onde a magia sai.
	if cam:
		cam.camera_magia(ator, alvos)
	await ator.animar_conjuracao(SpellFX.cor_de(cor_nome))

	var orbe := SpellFX.carga(cena, ator.ponto_cast.global_position, cor_nome)
	await get_tree().create_timer(SpellFX.DURACAO_CARGA).timeout

	ator.animar_liberacao()

	var pontos: Array[Vector3] = []
	var atores_alvo: Array = []
	for alvo_c in alvos:
		var a: BattleActor3D = _ator(alvo_c)
		if a:
			atores_alvo.append(a)
			pontos.append(a.global_position + Vector3(0, 1.0, 0))

	# A câmera acompanha o projétil: sai do conjurador na mesma hora em que a
	# orbe sai, e chega no alvo junto com ela.
	if cam:
		cam.camera_magia_impacto(atores_alvo, SpellFX.DURACAO_VIAGEM + 0.10)

	if is_instance_valid(orbe):
		if not pontos.is_empty():
			await SpellFX.viajar(orbe, pontos[0])
		orbe.queue_free()

	# Assinatura (tier 5) sacode a câmera.
	if int(acao["tier"]) >= 5 and cam:
		cam.tremor(0.14, 0.30)

	for i in alvos.size():
		var alvo: BattleActor3D = _ator(alvos[i])
		if alvo == null:
			continue
		var ponto := alvo.global_position + Vector3(0, 1.0, 0)
		var delta := _delta_hp(acao, alvos[i])
		if tipo == "cura":
			SpellFX.cura(cena, ponto)
			if delta < 0:
				DamageNumber.mostrar(cena, ponto, -delta, "cura")
		else:
			SpellFX.impacto(cena, ponto, cor_nome)
			if delta > 0:
				# Magia empurra como um golpe forte.
				alvo.animar_dano(AttackTiers.FORTE)
				DamageNumber.mostrar(cena, ponto, delta)

	await get_tree().create_timer(0.45).timeout

func _atualizar_mortos() -> void:
	for c in atores.keys():
		if not c.is_alive():
			var a: BattleActor3D = _ator(c)
			if a and not a.has_meta("morto"):
				a.set_meta("morto", true)
				a.animar_morte()
