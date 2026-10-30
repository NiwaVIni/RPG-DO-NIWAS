extends Node

## AS ESCOLHAS DO JOGADOR SOBRE O JOGO, e não sobre a partida.
##
## Resolução, tela cheia, volume e teclas. Mora separado do save por um motivo
## prático: quem começa um jogo novo não quer o volume de volta no 100 nem a
## tela de volta em janela. A `PartyLoadout` guarda a PARTIDA; isto guarda o
## APARELHO.
##
## Arquivo próprio, em `user://opcoes.json`, legível e editável na mão — mesma
## escolha e mesmos cuidados do save: campo que falta cai no padrão, arquivo
## ilegível não trava o jogo, e nada aqui é derivado de outra coisa.
##
## ## O som existe e a música não, e isso é de propósito
##
## O cliente pediu, em 29/10/2026, que a música ficasse em stand-by: ele vai
## entregar os arquivos depois. Então o que está pronto aqui são **os canais**:
## Mestre, Música e Efeitos, criados no `AudioServer`, com volume que o jogador
## mexe e que sobrevive ao fechamento do jogo.
##
## Medido hoje, antes de escrever: o jogo tinha ZERO `AudioStreamPlayer` e zero
## arquivo de som. Um canal de Música sem música não toca nada — e é por isso
## que ele entra agora e não depois: quando o som chegar, ele chega num jogo que
## já sabe o volume que o jogador escolheu, em vez de obrigar a mexer em tudo de
## novo com o arquivo na mão.

## Onde as opções moram. É `static var` e não constante pelo mesmo motivo da
## `PartyLoadout.caminho_ativo`: suíte que grava no arquivo de verdade muda as
## opções do jogador toda vez que roda.
const CAMINHO := "user://opcoes.json"
static var caminho_ativo := CAMINHO

const VERSAO := 1

## Os tamanhos de janela oferecidos, do menor para o maior.
##
## O menor é 1280x720 e não 1920x1080 porque a interface se escala sozinha
## (`TelaEstilo.escala_de`, com piso em 0.62) e foi medida nessa base. 1366x768
## entra porque é a tela de notebook mais comum que existe, e porque a lista do
## beta diz, em letra grande, que resolução pequena é coisa que ninguém nunca
## mediu aqui — oferecer é o primeiro passo para medir.
const RESOLUCOES := [
	Vector2i(1280, 720),
	Vector2i(1366, 768),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]

## Os canais de som. O Mestre é o que o Godot já cria; os outros dois nascem
## aqui, pendurados nele, para que baixar o Mestre baixe tudo.
const CANAIS := ["Mestre", "Musica", "Efeitos"]
const NOME_DO_CANAL := {
	"Mestre": "Volume geral", "Musica": "Música", "Efeitos": "Efeitos",
}

signal mudou

var _resolucao := 3
var _tela_cheia := false
## canal -> 0..100
var _volume: Dictionary = {}


func _ready() -> void:
	for c: String in CANAIS:
		_volume[c] = 80 if c == "Mestre" else 70
	_montar_canais()
	carregar()
	aplicar_video()
	aplicar_som()


## ----------------------------------------------------------------------- som

## Cria Música e Efeitos se ainda não existirem. O `AudioServer` começa com um
## canal só, o Mestre, e canal pedido pelo nome que não existe toca no Mestre
## sem avisar — então quem vier pôr som depois precisa que estes dois já
## estejam aqui, com estes nomes.
func _montar_canais() -> void:
	for c: String in CANAIS:
		if c == "Mestre":
			continue
		if AudioServer.get_bus_index(c) != -1:
			continue
		var i := AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, c)
		AudioServer.set_bus_send(i, "Master")


func _indice_do_canal(canal: String) -> int:
	if canal == "Mestre":
		return 0
	return AudioServer.get_bus_index(canal)


func volume(canal: String) -> int:
	return int(_volume.get(canal, 0))


func ajustar_volume(canal: String, valor: int) -> void:
	if not _volume.has(canal):
		return
	_volume[canal] = clampi(valor, 0, 100)
	aplicar_som()
	mudou.emit()


## Põe no `AudioServer` o que o jogador escolheu.
##
## Zero MUDO em vez de zero em decibéis: `linear_to_db(0.0)` devolve -inf, e
## -inf escrito num canal é número que contamina conta de mistura. Mudo é o
## estado que o jogador pediu, dito do jeito que o motor entende.
func aplicar_som() -> void:
	for c: String in CANAIS:
		var i := _indice_do_canal(c)
		if i < 0:
			continue
		var v := volume(c)
		AudioServer.set_bus_mute(i, v <= 0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(v) / 100.0, 0.0001)))


## --------------------------------------------------------------------- vídeo

func resolucao() -> int:
	return _resolucao


func tela_cheia() -> bool:
	return _tela_cheia


func texto_da_resolucao(i: int) -> String:
	var r: Vector2i = RESOLUCOES[clampi(i, 0, RESOLUCOES.size() - 1)]
	return "%d × %d" % [r.x, r.y]


## As resoluções que CABEM nesta tela. Oferecer 2560x1440 num notebook de 1366
## é oferecer uma janela maior que o monitor, que no Windows abre cortada e sem
## a barra de título — o jogador perde o jogo de vista e não tem como arrastar.
func resolucoes_possiveis() -> Array[int]:
	var saida: Array[int] = []
	var limite := Vector2i(999999, 999999)
	if not _sem_tela():
		limite = DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	for i in RESOLUCOES.size():
		var r: Vector2i = RESOLUCOES[i]
		if r.x <= limite.x and r.y <= limite.y:
			saida.append(i)
	## Nenhuma cabe (tela minúscula, ou medida que o sistema não soube dar):
	## oferece a menor, que é melhor que uma lista vazia.
	if saida.is_empty():
		saida.append(0)
	return saida


func escolher_resolucao(i: int) -> void:
	_resolucao = clampi(i, 0, RESOLUCOES.size() - 1)
	aplicar_video()
	mudou.emit()


func alternar_tela_cheia() -> void:
	_tela_cheia = not _tela_cheia
	aplicar_video()
	mudou.emit()


## Em tela cheia a resolução pedida NÃO é aplicada: quem manda é o monitor.
## Aplicar as duas coisas junto deixava a janela do tamanho antigo por baixo da
## tela cheia, e ao voltar para janela ela voltava do tamanho errado.
func aplicar_video() -> void:
	if _sem_tela():
		return
	if _tela_cheia:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var r: Vector2i = RESOLUCOES[clampi(_resolucao, 0, RESOLUCOES.size() - 1)]
	DisplayServer.window_set_size(r)
	## Centra: redimensionar pelo canto de cima à esquerda joga a janela para
	## fora do monitor quando o tamanho novo é maior que o antigo.
	var tela := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	var canto := DisplayServer.screen_get_position(DisplayServer.window_get_current_screen())
	DisplayServer.window_set_position(canto + (tela - r) / 2)


## Suíte roda sem janela, e `DisplayServer` sem janela recusa quase tudo que
## está acima. Perguntar antes é o que deixa as opções serem testadas por
## linha de comando.
func _sem_tela() -> bool:
	return DisplayServer.get_name() == "headless"


## --------------------------------------------------------------------- disco

func para_dicionario() -> Dictionary:
	var v: Dictionary = {}
	for c: String in CANAIS:
		v[c] = volume(c)
	return {
		"versao": VERSAO,
		"video": {"resolucao": _resolucao, "tela_cheia": _tela_cheia},
		"som": v,
		"controles": Controles.para_dicionario(),
	}


func salvar() -> Error:
	var f := FileAccess.open(caminho_ativo, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(para_dicionario(), "\t"))
	f.close()
	return OK


## Lê o arquivo, se houver. Arquivo que não existe é o caso NORMAL — primeira
## vez que o jogo abre — e não é erro: fica o padrão.
func carregar() -> void:
	if not FileAccess.file_exists(caminho_ativo):
		return
	var f := FileAccess.open(caminho_ativo, FileAccess.READ)
	if f == null:
		return
	var cru := f.get_as_text()
	f.close()
	## `JSON.new().parse` e nao `JSON.parse_string`: o segundo IMPRIME um erro do
	## motor quando o texto nao e json, e a suite confere justamente o caso do
	## arquivo torto. Suite que imprime ERROR em caso esperado ensina a ignorar
	## ERROR.
	var leitor := JSON.new()
	if leitor.parse(cru) != OK:
		return
	var lido: Variant = leitor.data
	if not (lido is Dictionary):
		## Arquivo ilegível não apaga nada e não trava: fica o padrão, e o
		## jogador pode reescrever abrindo a tela de opções. Mesma regra do save.
		return
	de_dicionario(lido as Dictionary)


func de_dicionario(d: Dictionary) -> void:
	var video := d.get("video", {}) as Dictionary
	_resolucao = clampi(int(video.get("resolucao", _resolucao)), 0, RESOLUCOES.size() - 1)
	_tela_cheia = bool(video.get("tela_cheia", _tela_cheia))
	var som := d.get("som", {}) as Dictionary
	for c: String in CANAIS:
		if som.has(c):
			_volume[c] = clampi(int(som[c]), 0, 100)
	if d.has("controles"):
		Controles.de_dicionario(d["controles"] as Dictionary)


## Tudo de fábrica, das três seções. É o botão da tela de opções, e existe para
## quem se perdeu remapeando: um jogador que trocou "confirmar" para uma tecla
## que o teclado dele não tem fica sem como confirmar nada, inclusive o
## "restaurar" — por isso o botão também responde ao clique do mouse.
func restaurar_padrao() -> void:
	_resolucao = 3
	_tela_cheia = false
	for c: String in CANAIS:
		_volume[c] = 80 if c == "Mestre" else 70
	Controles.padrao()
	aplicar_video()
	aplicar_som()
	mudou.emit()
