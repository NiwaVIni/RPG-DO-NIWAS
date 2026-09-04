class_name CeuDoMundo
extends Node3D

## O que se MEXE no mapa-múndi sem ser o jogador: as nuvens à deriva e o bando
## de aves sobre o mar.
##
## ## Por que isto é a coisa mais importante da tela depois do chão
##
## Comparei a captura da nossa ilha com o vídeo que o cliente mandou, e a
## diferença que mais salta não é cor nem detalhe de terreno: é que **a ilha
## dele está viva e a nossa é uma maquete**. Um mapa-múndi parado, por bem
## desenhado que esteja, lê como ilustração de manual — o jogador olha uma vez,
## entende a forma da terra e não olha mais. Duas nuvens atravessando o quadro
## devagar bastam para o quadro virar lugar em vez de figura, e custam duas
## dúzias de quads.
##
## É também o único movimento que existe quando o jogador **está parado**, e é
## por isso que ele carrega tanto: enquanto se anda, o cenário passando já dá
## vida; quando se para para pensar para onde ir, sem isto a imagem congela.
##
## ## Os números saem do vídeo, não do gosto
##
## Medidos em `Mapa mundi.mp4` (rastreando o centroide das manchas brancas e
## descontando o quanto o chão andou no mesmo intervalo, porque a câmera segue
## o personagem e a medida bruta somaria as duas coisas):
##
##   - nuvem: **13,7% da largura da tela** — a 21 unidades de lente e 36 graus
##     de campo, isso é 3,4 unidades de mundo;
##   - deriva: **0,66% da largura da tela por segundo** — 0,16 unidade por
##     segundo, ou seis segundos para atravessar um tile.
##
## Seis segundos por tile parece lento escrito assim, e é exatamente o ponto:
## nuvem que se vê andar vira nuvem de desenho animado. O que se quer é que o
## jogador nunca a pegue em movimento e mesmo assim nunca ache a tela parada.
##
## As aves são o segundo achado do vídeo, e são de outra natureza: elas ficam
## sobre a ÁGUA, andam bem mais rápido que a nuvem e voam em bando. Servem para
## o oceano — que é metade do quadro e não tem nada dentro — deixar de ser uma
## superfície azul e passar a ser distância.

## Altura das nuvens sobre o nível do mar.
##
## Alto o bastante para nunca encostar em copa de árvore (a mais alta tem 0,92)
## e baixo o bastante para a paralaxe não descolar: a lente olha de 58 graus, e
## a esta altura a nuvem se desloca da sombra do chão que ela cobriria por cerca
## de dois tiles e meio. Isso é o que dá a ela um lugar no ar em vez de um
## adesivo no mapa; ao dobro disso ela passa a boiar num plano à parte.
const ALTURA_NUVEM := 4.2

## Largura de nuvem, em unidades de mundo. Ver a medição no cabeçalho.
## O quad e maior que o medido de proposito: os 3,4 sao a MANCHA visivel, e a
## borda desfiada da textura ocupa quase um terco do lado sem pintar quase nada.
## Recortando o quad em 3,4 a mancha sairia com dois terços disso.
const LARGURA_NUVEM := 4.9

## Deriva, em unidades por segundo. Ver a medição no cabeçalho.
const DERIVA := 0.16

## Quantas nuvens no total.
##
## A tela cobre cerca de 25 por 14 unidades. Com dezoito nuvens espalhadas na
## caixa inteira (que é a ilha mais uma folga de dez unidades por lado), caem
## duas ou três dentro do quadro a cada instante — que é o que o vídeo mostra.
## Mais que isso fecha o céu e o mapa vira dia nublado; menos, e passam minutos
## sem nenhuma à vista, o que é o mesmo que não ter.
const QUANTAS_NUVENS := 18

## Aves: altura, tamanho, velocidade e tamanho do bando.
const ALTURA_AVE := 2.4
const LARGURA_AVE := 0.34
const VELOCIDADE_AVE := 1.15
const AVES_NO_BANDO := 7

var _nuvens: Array[Node3D] = []
var _bando: Node3D = null
var _caixa := Rect2()
var _rumo := Vector2(0.82, 0.57).normalized()
var _rumo_ave := Vector2(-0.94, 0.34).normalized()
var _aleatorio := RandomNumberGenerator.new()


## Monta o céu sobre uma ilha de `largura` por `altura` células.
##
## Recebe o tamanho em vez de ir buscar a grade porque este nó não tem nada a
## ver com o que é pisável: ele desenha acima de tudo e não consulta terreno
## nenhum. Um céu que precisasse da grade seria um céu que quebra quando o mapa
## mudar de forma.
func montar(largura: int, altura: int, semente: int = 91) -> void:
	_aleatorio.seed = semente
	## A folga de dez unidades por lado existe para a nuvem entrar em cena já
	## desenhada. Sem ela, a que reaparece do outro lado nasce dentro do quadro
	## e o jogador vê uma nuvem surgir do nada — o defeito que estraga o efeito
	## inteiro, porque denuncia a mecânica.
	var folga := 10.0
	_caixa = Rect2(-folga, -folga,
		float(largura) * TerrainBuilder.TILE + folga * 2.0,
		float(altura) * TerrainBuilder.TILE + folga * 2.0)
	_montar_nuvens()
	_montar_bando()


func _montar_nuvens() -> void:
	## UM material para as dezoito, e uma textura para as dezoito.
	##
	## Nuvem tem forma reconhecível, e dezoito recortes diferentes seriam
	## dezoito texturas na memória para uma diferença que ninguém vê de cima —
	## o que varia de verdade na tela é o TAMANHO e a opacidade, e os dois saem
	## do nó, não da imagem.
	var mat := PSXMaterial.vidro(RetroTexture.nuvem(70))
	for i: int in range(QUANTAS_NUVENS):
		var no := MeshInstance3D.new()
		var q := QuadMesh.new()
		## A variação de tamanho é de mais ou menos um terço em volta do medido.
		## Nuvens todas iguais leem como padrão repetido, que é justamente o que
		## um céu não pode parecer.
		var l := LARGURA_NUVEM * _aleatorio.randf_range(0.72, 1.34)
		q.size = Vector2(l, l * _aleatorio.randf_range(0.58, 0.78))
		no.mesh = q
		no.material_override = mat
		## Deitada: o quad nasce em pé, virado para o +Z, e o que se quer é uma
		## mancha no plano do chão vista de cima.
		no.rotation_degrees = Vector3(-90.0, _aleatorio.randf_range(0.0, 360.0), 0.0)
		no.position = Vector3(
			_aleatorio.randf_range(_caixa.position.x, _caixa.end.x),
			ALTURA_NUVEM + _aleatorio.randf_range(-0.6, 0.9),
			_aleatorio.randf_range(_caixa.position.y, _caixa.end.y))
		## Sem sombra e sem receber luz: a nuvem já traz a própria sombra
		## pintada na textura, e uma nuvem que escurecesse ao entrar na sombra
		## do sol seria uma nuvem embaixo de outra coisa.
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.name = "Nuvem%d" % i
		add_child(no)
		_nuvens.append(no)


## O bando: sete aves em V frouxo, andando juntas.
##
## É um nó só com sete filhos, e não sete nós soltos, porque bando é uma coisa
## que se move junto — soltas, elas viram sete pontos brancos aleatórios, que é
## ruído e não vida. O V é frouxo de propósito: o V perfeito de livro de
## desenho lê como ícone.
func _montar_bando() -> void:
	_bando = Node3D.new()
	_bando.name = "Bando"
	add_child(_bando)
	var mat := PSXMaterial.vidro(RetroTexture.nuvem(71))
	for i: int in range(AVES_NO_BANDO):
		var no := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(LARGURA_AVE, LARGURA_AVE * 0.5)
		no.mesh = q
		no.material_override = mat
		no.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		var fila := float((i + 1) / 2)
		var lado := 1.0 if i % 2 == 0 else -1.0
		no.position = Vector3(fila * 0.42 * lado, 0.0,
			fila * 0.34 + _aleatorio.randf_range(-0.10, 0.10))
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.name = "Ave%d" % i
		_bando.add_child(no)
	_bando.position = Vector3(_caixa.end.x, ALTURA_AVE, _caixa.get_center().y)


func _process(delta: float) -> void:
	var d := _rumo * DERIVA * delta
	for no: Node3D in _nuvens:
		no.position.x += d.x
		no.position.z += d.y
		_reentrar(no)
	if _bando != null:
		_bando.position.x += _rumo_ave.x * VELOCIDADE_AVE * delta
		_bando.position.z += _rumo_ave.y * VELOCIDADE_AVE * delta
		_reentrar(_bando)


## Quem sai por um lado volta pelo outro, com a travessa sorteada de novo.
##
## Sortear a travessa importa: sem isso as nuvens viram uma esteira, cada uma
## repetindo eternamente a mesma linha, e em dois minutos de mapa o jogador
## reconhece a passada. Com o sorteio, o céu nunca se repete e continua custando
## dezoito quads.
func _reentrar(no: Node3D) -> void:
	if no.position.x > _caixa.end.x:
		no.position.x = _caixa.position.x
		no.position.z = _aleatorio.randf_range(_caixa.position.y, _caixa.end.y)
	elif no.position.x < _caixa.position.x:
		no.position.x = _caixa.end.x
		no.position.z = _aleatorio.randf_range(_caixa.position.y, _caixa.end.y)
	if no.position.z > _caixa.end.y:
		no.position.z = _caixa.position.y
	elif no.position.z < _caixa.position.y:
		no.position.z = _caixa.end.y


## Onde estão as nuvens agora. Para o teste poder perguntar sem ler nó por nó.
func posicoes_das_nuvens() -> Array[Vector3]:
	var saida: Array[Vector3] = []
	for no: Node3D in _nuvens:
		saida.append(no.position)
	return saida


## Quantas nuvens caem dentro de um retângulo do mapa. É como o teste pergunta
## "tem nuvem à vista?" sem depender de câmera.
func nuvens_dentro(r: Rect2) -> int:
	var n := 0
	for no: Node3D in _nuvens:
		if r.has_point(Vector2(no.position.x, no.position.z)):
			n += 1
	return n
