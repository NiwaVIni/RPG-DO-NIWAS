class_name InvocacaoCena
extends Node3D

## A criatura que o Lucca chama: ENTRA, faz UMA coisa, SAI. Pedido do cliente em
## 13/09/2026.
##
## Ela não é unidade. Não entra em `TacticsBattle`, não ocupa casa, não tem ficha,
## não tem turno e não pode ser alvo: é um nó de cena que vive o tempo da
## habilidade e some. A conta da habilidade (dano, condição, custo) já foi
## resolvida por `TacticsBattle.usar_habilidade` antes de ela aparecer — a
## criatura só ENCENA o que aconteceu, igual ao gesto de qualquer lançador.
##
## As três poses da folha são os três tempos da regra:
##   0 manifestação — surge e fica de pé enquanto o olho a reconhece;
##   1 poder        — a pose em que o efeito e os números nascem;
##   2 recuperação  — recolhe, e some.
##
## A ORDEM mora em `encenar`, e não na cena de batalha, por dois motivos. O
## primeiro é a regra do cliente: o turno do Lucca só termina DEPOIS de a
## criatura ir embora, e isso é uma sequência de `await` fácil de estragar sem
## ver (basta um `_encerrar_turno` subir uma linha). O segundo é o teste: com a
## ordem num lugar só, `InvocacoesTests` PERCORRE a mesma função que o jogo
## chama, em vez de reproduzir a sequência do lado dele.

signal surgiu
signal usou
signal saiu

enum Pose { MANIFESTACAO, PODER, RECUPERACAO }

## Tempos em segundos. Tabela, e não número solto, pelo mesmo motivo de
## `UnitSprite3D.TEMPOS_DA_MAGIA`: quem mexer num tempo mexe num lugar só.
##
## A pose PODER não tem tempo aqui porque quem decide quanto ela dura é o
## efeito: ela fica na tela enquanto o anel, os números e as condições saem, e
## só então a recuperação começa. Um cronômetro fixo deixaria a criatura
## recolher com o número de dano ainda subindo.
const TEMPOS := {
	"surge": 0.26,
	"manifesta": 0.40,
	"recupera": 0.36,
	"some": 0.28,
}

var criatura := ""
var pose := -1
var cor := Color.WHITE
var _placa: Sprite3D = null
var _texturas: Array[Texture2D] = []


## Monta a criatura sobre `pos` (topo do tile, onde o pé encosta). Devolve null
## quando a habilidade não é invocação ou falta o recorte — e aí `encenar` segue
## sem criatura, porque um desenho que faltou não pode travar o turno.
static func criar(pai: Node3D, skill_id: String, pos: Vector3, cor_do_efeito: Color,
		alvo_a_esquerda := false) -> InvocacaoCena:
	var qual := Invocacoes.criatura(skill_id)
	if qual == "" or pai == null:
		return null
	var inv := InvocacaoCena.new()
	inv.criatura = qual
	inv.cor = cor_do_efeito
	inv.name = "Invocacao_%s" % qual
	for i in range(Invocacoes.POSES):
		inv._texturas.append(Invocacoes.textura(qual, i))
	if inv._texturas.has(null):
		push_warning("invocacao %s sem recorte em %s" % [qual, Invocacoes.PASTA])
		inv.free()
		return null
	pai.add_child(inv)
	inv.global_position = pos
	inv._montar(alvo_a_esquerda)
	return inv


## A sequência inteira de uma invocação.
##
##   entrada -> efeito -> saída -> fim
##
## `efeito` é quem mostra o que a habilidade fez (anel, números, condições) e
## pode ser corrotina: é esperado. `fim` é o encerramento do turno e é chamado
## por ÚLTIMO, com a criatura já fora da árvore. Sem criatura (`inv` nulo), o
## efeito e o fim acontecem do mesmo jeito e na mesma ordem.
static func encenar(inv: InvocacaoCena, efeito: Callable, fim: Callable) -> void:
	if inv != null:
		await inv.surgir()
		inv.poder()
	await efeito.call()
	if inv != null:
		await inv.sair()
	fim.call()


func _montar(alvo_a_esquerda: bool) -> void:
	var md := Invocacoes.medidas(criatura)
	_placa = Sprite3D.new()
	_placa.name = "Placa"
	## Mesma densidade de pixel da arte desenhada dos heróis (128x160 a
	## `PIXEL / 2`): criatura e herói lado a lado têm pixel do mesmo tamanho, e
	## o porte vem do recorte, não de um esticão aqui.
	_placa.pixel_size = UnitSprite3D.PIXEL / 2.0
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	## Pré-passe opaco, e não descarte: a criatura precisa APARECER e SUMIR
	## pelo alfa, e o descarte ignora o esmaecer (ela pisca de uma vez na metade).
	## O pré-passe ainda escreve profundidade onde o desenho é cheio, então ela
	## continua se ordenando contra o terreno. O alfa do recorte é binarizado.
	_placa.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	_placa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_placa.shaded = false
	_placa.centered = true
	var altura := float(md.get("altura", _texturas[0].get_height()))
	var chao := float(md.get("chao", 0))
	## Pivô no PÉ, como `UnitSprite3D`: o `offset` sobe o desenho para a origem
	## ficar na linha do chão do recorte.
	_placa.offset = Vector2(0.0, altura * 0.5 - chao)
	_placa.flip_h = alvo_a_esquerda and Invocacoes.olha_para_direita(criatura)
	_placa.modulate = Color(1, 1, 1, 0)
	add_child(_placa)
	_definir_pose(Pose.MANIFESTACAO)


func _definir_pose(p: int) -> void:
	pose = p
	if _placa != null and p >= 0 and p < _texturas.size():
		_placa.texture = _texturas[p]


func placa() -> Sprite3D:
	return _placa


func surgir() -> void:
	_definir_pose(Pose.MANIFESTACAO)
	BattleFX.estouro(get_parent(), global_position + Vector3(0, 0.5, 0), cor)
	var tw := create_tween()
	tw.tween_property(_placa, "modulate:a", 1.0, float(TEMPOS["surge"]))
	await tw.finished
	surgiu.emit()
	await get_tree().create_timer(float(TEMPOS["manifesta"])).timeout


func poder() -> void:
	_definir_pose(Pose.PODER)
	usou.emit()


## Recolhe, some e SAI DA ÁRVORE antes de devolver. Sair da árvore aqui, e não
## só `queue_free`, é o que deixa "a criatura foi embora" ser verdade no instante
## em que `encenar` chama o fim do turno — `queue_free` sozinho a deixaria na
## cena até o fim do quadro.
func sair() -> void:
	_definir_pose(Pose.RECUPERACAO)
	await get_tree().create_timer(float(TEMPOS["recupera"])).timeout
	var tw := create_tween()
	tw.tween_property(_placa, "modulate:a", 0.0, float(TEMPOS["some"]))
	await tw.finished
	var pai := get_parent()
	if pai != null:
		BattleFX.estouro(pai, global_position + Vector3(0, 0.5, 0), cor)
		pai.remove_child(self)
	saiu.emit()
	queue_free()
