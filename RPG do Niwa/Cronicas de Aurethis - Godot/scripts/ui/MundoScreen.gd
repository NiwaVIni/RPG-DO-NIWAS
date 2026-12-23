class_name MundoScreen
extends CanvasLayer

## O mapa-múndi jogável: a PINTURA em tela cheia, o grupo andando por cima dela.
##
## ## O que as fotos do cliente mostram (23/09/2026)
##
## O cliente mandou doze capturas do jogo que ele quer e mandou descartar o que
## não fosse aquilo. No mapa-múndi as fotos dizem quatro coisas, e as quatro
## mudaram esta tela:
##
## 1. **A pintura ocupa a tela inteira.** Não há painel ao lado, não há moldura,
##    não há título em barra. A arte é a tela.
## 2. **Os lugares já estão DESENHADOS na pintura** — o porto com os píeres, as
##    roças da campina, o castelo no alto. Marcador geométrico em cima disso é
##    legenda sobre o desenho: saiu. O nome aparece numa plaquinha pequena
##    quando o grupo chega perto, como na foto.
## 3. **A lente acompanha o grupo.** A foto mostra um PEDAÇO da ilha, não a ilha
##    inteira: o boneco é grande o bastante para se reconhecer quem é. Aqui a
##    pintura é desenhada ampliada (`ZOOM`) e rola atrás do boneco, presa nas
##    bordas da arte.
## 4. **Quase nada de interface.** Uma linha de dica embaixo e, quando há o que
##    escolher no lugar em que se está, uma listinha curta ali mesmo — e não uma
##    coluna permanente ocupando um terço da tela.
##
## ## O que esta tela NÃO decide
##
## Quem pode ir aonde continua sendo `MundoMapa.alcancaveis` com os meios
## ganhos: a trava de bioma é decisão do cliente (ADR-020) e não muda por causa
## de aparência. Destino fechado continua DIZENDO o motivo — é a mesma regra do
## menu de batalha, e ela vale mais aqui, onde a distância entre ver e poder é a
## progressão inteira do jogo. O que mudou é onde o motivo aparece: na plaquinha
## do lugar, quando o grupo chega nele, em vez de numa lista que ninguém leu.

## O jogador escolheu uma batalha desta região.
signal entrar_no_campo(id: String)
## O jogador entrou na vila desta região.
##
## Sinal SEPARADO, e não um `entrar(tipo, id)` que servisse aos dois. Campo e
## vila levam a cenas diferentes, com regras diferentes: um gasta o grupo numa
## batalha, o outro não gasta nada. Um sinal só obrigaria quem escuta a
## desempacotar o tipo antes de saber o que fazer, e é exatamente aí que um dia
## alguém esquece um caso.
signal entrar_na_vila(id: String)
## O jogador vai DESCER numa das cinco masmorras. E a mesma cena da vila: um
## lugar por onde se anda. O que muda e quem mora nele (ver `Vilas.bichos`).
signal entrar_na_masmorra(id: String)
## O jogador fechou o mapa.
signal fechar()

## Proporção das pinturas do Codex (1448×1086). A arte nunca estica: pintura
## deformada é pintura errada.
const PROPORCAO_ARTE := 1448.0 / 1086.0
const ARTE := Vector2(1448.0, 1086.0)

## Quanto a pintura é ampliada além de caber na altura da tela.
##
## Medido nas fotos: o quadro do cliente mostra cerca de metade da largura da
## ilha, e o boneco tem uns 12% da altura da tela. Com a pintura apenas caindo
## dentro da tela (zoom 1), a mesma ilha aparecia inteira e o boneco ficava do
## tamanho de um marcador — foi o que ele recusou.
const ZOOM := 1.9

## Altura do boneco, em fração da altura da tela.
const ALTO_DO_HEROI := 0.13

## A posição do boneco, na fração da pintura (0..1), como o `pos` das regiões.
var heroi := Vector2(-1.0, -1.0)
## Para onde o boneco olha: baixo, cima, esquerda, direita, na tela.
var olhar := Vector2i(0, 1)
## Qual chibi de `art/mundo_herois` anda no mapa (o líder). Quem abre o mapa
## pode trocar; sem troca é o Niwa.
var arte_do_heroi := "niwa_final"
## Fração da LARGURA da pintura por segundo. Mais devagar que a primeira versão:
## com a pintura ampliada, 0,20 atravessava a tela em três segundos.
const VELOCIDADE_HEROI := 0.12

## --- A caminhada do chibi -----------------------------------------------------
##
## Até 02/10/2026 `quadro_do_heroi` devolvia 9, 5 ou 1 — um quadro FIXO por
## direção —, e os três são o PARADO de cada vista. O boneco atravessava a
## pintura inteira segurando o mesmo desenho: é a frase do cliente, "o boneco
## desliza com a perna parada". Nove décimos dos 192 chibis nunca chegaram à tela.
##
## Os doze quadros de cada herói, MEDIDOS e não deduzidos da numeração
## (diferença de pixel entre todos os pares, largura do corpo e do pé, e olho na
## folha de contato): 0-3 frente, 4-7 perfil olhando para a DIREITA, 8-11
## costas; dentro de cada vista a coluna 0 é o contato de um pé, a 1 a passagem,
## a 2 o contato do outro e a 3 a passagem de volta.
##
## O quadro sai da DISTÂNCIA ANDADA, como no resto do jogo (`UnitSprite3D`):
## andar devagar e andar depressa dão cadência diferente sozinhos, sem relógio
## nenhum, e o pé não escorrega porque a troca de desenho acompanha o chão
## coberto. Encostar de leve na direção também não faz o quadro piscar entre
## passagem e contato: o desenho é função monótona do caminho andado.
const CHIBI_POR_VISTA := 4
const CHIBI_FRENTE := 0
const CHIBI_PERFIL := 4
const CHIBI_COSTAS := 8
## Parar no quadro de PASSAGEM, e não no de contato: é a regra da casa para quem
## tem caminhada desenhada (`ArteImportada.PARADO_DA_CAMINHADA`). Parado no
## contato, o boneco fica em pé com a perna aberta.
const CHIBI_PARADO := 1
## A célula do chibi é 192x160, com o pé na linha 152.
const CHIBI_ALTO := 160.0
## Recuo de quem não tiver célula para medir: a média do elenco medido (43 a 50
## px de passo), e não um número escolhido.
const PASSADA_PADRAO := 46.0

## Quanto o boneco já andou na pintura, em fração da LARGURA dela. NUNCA é
## zerado ao parar: zerar no fim de cada toque é o defeito que a caminhada da
## vila já teve — o ciclo recomeçava a cada tecla e a perna não saía do primeiro
## quadro.
var _dist_andada := 0.0
var _andando := false

## Quão perto do lugar, na fração da largura, o boneco "está" nele.
const RAIO_CHEGADA := 0.045
const DICA_ANDAR := "WASD / setas / controle andam    ·    Q / E olham outra região    ·    Esc fecha."

var _progresso: ProgressoMundo = null
var _escala := 1.0

## Qual das quatro pinturas está na tela. Abre na do lugar onde o grupo está;
## Q e E folheiam as outras, para o jogador ver o mundo inteiro sem viajar. A
## pintura FOLHEADA aparece inteira, e não ampliada: ali não há boneco para
## seguir, e o que se quer é a vista de longe.
var _bioma_visto := ""
var _texturas := {}

var _raiz: Control = null
var _mapa: Control = null
var _dica: Label = null

## MODO LIVRE, so para teste: qualquer lugar do mapa abre ao confirmar,
## sem barca, sem provisao e sem o castelo do bioma anterior. Liga com
## `-- --mundo-livre` na linha de comando (ver TESTES/MUNDO_LIVRE.bat). O jogo
## normal nao tem como ligar isto: a trava de bioma e decisao do cliente
## (ADR-020), e o modo livre existe para ele conferir cidade e masmorra sem
## precisar vencer a campanha ate la. No modo livre os lugares ganham um ponto
## desenhado, que o jogo normal nao tem: quem testa precisa achar a masmorra sem
## conhecer a pintura de cor.
var livre := OS.get_cmdline_user_args().has("--mundo-livre")


func _ready() -> void:
	## Acima do acampamento (50) e abaixo da rede (60): o mapa abre por cima do
	## preparo e sai de baixo da rede quando ela é chamada de dentro dele.
	layer = 52
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false


func abrir(p: ProgressoMundo) -> void:
	_progresso = p
	_bioma_visto = MundoMapa.bioma_de(p.regiao)
	## O boneco reaparece ONDE PAROU, e só cai na âncora da região quando não há
	## posição guardada — save de antes de 10/11, ou grupo que nunca pisou aqui.
	##
	## Até 10/11 esta linha era só a âncora, sempre, e por isso andar pela
	## pintura não valia nada entre uma sessão e a seguinte.
	if p.pos_mundo != ProgressoMundo.SEM_POSICAO:
		heroi = p.pos_mundo
	elif MundoMapa.existe(p.regiao):
		heroi = MundoMapa.REGIOES[p.regiao]["pos"]
	visible = true
	_remontar()


## --- Montagem ----------------------------------------------------------------

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.04, 0.05, 0.07)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(fundo)
	add_child(_raiz)

	_escala = TelaEstilo.escala_de(_tela())

	## Uma superfície só, do tamanho da tela: pintura, boneco, plaquinha e a
	## listinha do lugar são desenhados nela, em ordem. Com nós de interface
	## por cima da arte, cada um traria o próprio fundo e a moldura voltava
	## pela porta de trás.
	_mapa = Control.new()
	_mapa.name = "Mapa"
	_mapa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mapa.draw.connect(_desenhar_mapa)
	## Sem clique (cliente, 22/09/2026): o grupo ANDA pela pintura e confirma
	## em cima do lugar. O clique nas linhas entre cidades saiu inteiro.
	_mapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_mapa)

	## A dica é a única coisa que continua sendo texto de interface, porque ela
	## muda a cada passo e tem de poder ser lida sem esforço.
	_dica = TelaEstilo.rotulo(DICA_ANDAR, int(12.0 * _escala), TelaEstilo.TEXTO)
	_dica.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dica.offset_left = 12.0 * _escala
	_dica.offset_top = -26.0 * _escala
	_dica.offset_bottom = -6.0 * _escala
	_raiz.add_child(_dica)


func _remontar() -> void:
	if _progresso == null:
		return
	if _dica != null:
		_dica.text = _dica_do_lugar()
	_mapa.queue_redraw()


## --- O grupo anda pela pintura (cliente, 22/09/2026) -----------------------
##
## "O personagem anda livre pelo mapa com WASD, setas e controle. Cidades e
## masmorras sao pontos: o jogador chega e confirma para entrar." Ir e a pe e
## sem custo; o que continua valendo e a TRAVA: o lugar so abre se
## `MundoMapa.alcancaveis` o alcanca com os meios ganhos (barca, passagem do
## castelo). Pintura nao tem mapa de colisao: o boneco anda por toda a arte.

func _heroi_na_tela() -> bool:
	return _progresso != null and _bioma_visto == MundoMapa.bioma_de(_progresso.regiao)


## A direcao pedida agora: setas e controle pelas acoes `ui_*`, WASD a parte.
func _direcao_pedida() -> Vector2:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		v.y += 1.0
	return v.limit_length(1.0)


func _process(delta: float) -> void:
	if not visible or _progresso == null:
		return
	var dir := _direcao_pedida()
	if dir == Vector2.ZERO:
		parar()
		return
	## Andar olhando outra regiao traz a pintura de volta para onde o grupo esta.
	if not _heroi_na_tela():
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	andar(dir, delta)


## Anda o boneco. Publico para o teste. A pintura e 4:3, entao o passo em Y e
## corrigido pela proporcao: a mesma velocidade na tela nas duas direcoes.
func andar(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	var antes := heroi
	heroi = _ate_onde_da(antes,
		Vector2(dir.x, dir.y * PROPORCAO_ARTE) * VELOCIDADE_HEROI * delta)
	## O progresso acompanha o passo. Guardar aqui e não ao sair é de
	## propósito: sair da tela tem muitas portas (vila, masmorra, campo,
	## fronteira, Esc), e uma delas um dia seria esquecida. O passo é uma porta
	## só. Isto NÃO grava em disco — só mantém o estado certo; quem grava é o
	## `salvar()`, e é por isso que existe "SALVAR" na pausa.
	if _progresso != null:
		_progresso.pos_mundo = heroi
	## O chão coberto, na mesma unidade da passada: fração da LARGURA. O passo
	## em Y é corrigido por `PROPORCAO_ARTE` lá em cima justamente para que as
	## duas direções andem o mesmo NA TELA, então aqui a correção é desfeita
	## para a distância sair em tela e não em pintura.
	##
	## Sai do que ANDOU, e não do que foi PEDIDO. Com a conta no pedido, o grupo
	## encostado no mar ficava batendo perna parado na areia: a caminhada é
	## desenhada a partir desta distância (`quadro_do_heroi`), e distância que
	## cresce sem ninguém sair do lugar é exatamente um boneco correndo parado.
	var andou := heroi - antes
	_dist_andada += Vector2(andou.x, andou.y / PROPORCAO_ARTE).length()
	_andando = true
	if absf(dir.x) >= absf(dir.y):
		olhar = Vector2i(1 if dir.x > 0.0 else -1, 0)
	else:
		olhar = Vector2i(0, 1 if dir.y > 0.0 else -1)
	_dica.text = _dica_do_lugar()
	_mapa.queue_redraw()


## Ate onde o passo chega sem entrar no mar.
##
## Barrado numa direcao, o passo DESLIZA na outra. Sem isso, andar na diagonal
## contra a costa gruda o grupo: as duas componentes morrem juntas porque UMA
## delas nao cabia, e o jogador fica empurrando a seta contra uma parede que
## nao esta na direcao em que ele esta indo.
##
## A borda da pintura continua sendo um `clamp` e nao a mascara: ela vale para
## as quatro pinturas, inclusive as tres que ainda nao tem regra de terreno.
func _ate_onde_da(de: Vector2, passo: Vector2) -> Vector2:
	var alvo := (de + passo).clamp(Vector2(0.02, 0.03), Vector2(0.98, 0.97))
	if _caminhavel(alvo):
		return alvo
	if passo.x != 0.0 and _caminhavel(Vector2(alvo.x, de.y)):
		return Vector2(alvo.x, de.y)
	if passo.y != 0.0 and _caminhavel(Vector2(de.x, alvo.y)):
		return Vector2(de.x, alvo.y)
	return de


## Da para pisar neste ponto da pintura?
##
## A pergunta vai para o bioma QUE ESTA NA TELA e nao para o do grupo, porque e
## na pintura da tela que o boneco esta sendo desenhado. Pintura sem camada
## responde SIM para tudo.
##
## ## QUEM BARRA E O TERRENO, E NAO A ESTRADA (cliente, 26/10/2026)
##
## Em 25/10 ele disse *"nao posso atravessar os caminhos fora a estrada"* e esta
## funcao passou a exigir `na_estrada()`. Em 26/10, depois de jogar: *"ao tentar
## andar no mapa eu fico agarrado na cidade, adicione um comando para eu entrar
## na cidade porem deixe eu passar por cima dela livremente mas mantenha sem
## poder subir montanhas ou andar nos rios fora dos caminhos corretos"*.
##
## As duas frases ficam escritas lado a lado porque a segunda e troca de ideia
## INFORMADA, igual a malha cheia -> minima: ele jogou e viu. E o que decidiu a
## leitura foi medida, nao gosto — se a estrada continuasse sendo a unica coisa
## andavel, a frase sobre montanha e rio seria redundante, porque fora da
## estrada ja barrava tudo, montanha e rio inclusive. Ele so precisa pedir
## "mantenha montanha e rio" num mundo em que o RESTO passa a andar.
##
## O numero que fechou a leitura: um jogador que segura uma direcao chegou ao
## lugar vizinho em 0 de 50 trechos, e da estrada que ele PINTOU so 10% virou
## fita andavel, enquanto metade da fita e invencao nossa em cima da arte dele.
## Ele seguiu com os olhos a estrada que desenhou e bateu em parede invisivel.
##
## A ESTRADA NAO PERDE FUNCAO: ela continua sendo a rota pintada, e e por ela
## que o tracado existe na arte. Se um dia andar fora dela tiver de custar algo,
## o lugar e TEMPO ou ENCONTRO, e nunca parede — e e por isso que
## `MascaraDoMundo.na_estrada()` fica de pe, fora do caminho quente, em vez de
## ser apagada. O que fecha agora e classe de terreno: mar, montanha e rio.
func _caminhavel(p: Vector2) -> bool:
	return MascaraDoMundo.caminhavel(_bioma_visto, p)


## O lugar debaixo do boneco, ou "". So os da pintura em que ele esta.
func lugar_aqui() -> String:
	if _progresso == null:
		return ""
	var melhor := ""
	var perto := RAIO_CHEGADA
	for id: String in MundoMapa.regioes_do_bioma(MundoMapa.bioma_de(_progresso.regiao)):
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var d := ((p - heroi) * Vector2(1.0, 1.0 / PROPORCAO_ARTE)).length()
		if d <= perto:
			perto = d
			melhor = id
	return melhor


func _aberto(id: String) -> bool:
	return livre or MundoMapa.alcancaveis(_progresso.vencidos).has(id)


## Por que este lugar ainda nao abre: o bioma trancado, ou o meio que falta.
func _motivo_de(id: String) -> String:
	var nome := String(MundoMapa.REGIOES[id]["nome"])
	for r: Dictionary in MundoMapa.rotas_de(id):
		var meio := String(r["meio"])
		if not _progresso.meios().has(meio) and MundoMapa.MEIOS.has(meio):
			return "%s: precisa de %s." % [nome, String(MundoMapa.MEIOS[meio]["nome"])]
	return "%s: %s." % [nome, _motivo_do_bloqueio()]


## A rota que sai deste lugar para OUTRA pintura, ou vazio.
func _fronteira(id: String) -> Dictionary:
	for r: Dictionary in MundoMapa.rotas_de(id):
		if MundoMapa.bioma_de(String(r["para"])) != MundoMapa.bioma_de(id):
			return r
	return {}


## O QUE O ENTER FAZ NESTE LUGAR, em uma frase.
##
## Extraida de `_dica_do_lugar()` em 27/10/2026 porque agora DUAS coisas dizem a
## mesma frase — o rodape e o rotulo em cima da cidade — e frase repetida em
## dois lugares e frase que divergence no primeiro conserto por recado. Quem
## mudar o verbo muda aqui, e os dois mudam juntos.
## Devolve "" quando o Enter NAO faz nada aqui — e aí o convite não aparece.
##
## Até 29/10/2026 esta função dizia "ficar em <lugar>" para tudo que não fosse
## vila nem masmorra, e o `confirmar()` desses lugares gravava a região,
## remontava a tela e NÃO EMITIA NADA, devolvendo sucesso. Os quatro castelos
## do jogo — Vigília Verde, Sol de Bronze, Aurora, Fornalhas — ofereciam
## "Enter / A: ficar em Castelo da Vigília Verde" e o Enter não fazia coisa
## alguma. É o defeito que esta casa já batizou: **tela que promete escolha que
## não existe.**
##
## O conserto não inventa interior nenhum: onde há campo de batalha, o Enter
## faz o que as teclas de número já faziam — entra no PRIMEIRO campo —, e o
## verbo passa a ser "lutar em". Onde não há campo nem vila nem masmorra, não
## há promessa: a frase sai vazia e o rodapé não oferece Enter.
func _o_que_fazer_em(id: String) -> String:
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		return "entrar em %s" % String(v["nome"])
	if Vilas.e_masmorra(id):
		return "descer em %s" % Vilas.nome(id)
	if not (MundoMapa.REGIOES[id]["campos"] as Array).is_empty():
		return "lutar em %s" % String(MundoMapa.REGIOES[id]["nome"])
	return ""


func _dica_do_lugar() -> String:
	var id := lugar_aqui()
	if id == "":
		return DICA_ANDAR
	if not _aberto(id):
		return _motivo_de(id)
	var fazer := _o_que_fazer_em(id)
	## Sem verbo, sem convite: o rodapé deixa de oferecer uma tecla que não faz
	## nada, em vez de oferecer e falhar calado.
	var texto := "Enter / A: %s" % fazer if fazer != "" else "Aqui só se passa."
	if not (MundoMapa.REGIOES[id]["campos"] as Array).is_empty():
		texto += "    ·    1-%d: batalhas" % (MundoMapa.REGIOES[id]["campos"] as Array).size()
	var f := _fronteira(id)
	if not f.is_empty():
		texto += "    ·    F / Y: seguir para %s" % String(
			MundoMapa.REGIOES[String(f["para"])]["nome"])
	return texto


## Confirma o lugar debaixo do boneco. Devolve "" quando entrou, ou o motivo.
## Vila e masmorra abrem direto; lugar so de batalha vira o lugar atual, e as
## batalhas dele saem pelas teclas de numero.
func confirmar() -> String:
	var id := lugar_aqui()
	if id == "":
		return "Ande até uma cidade ou masmorra para entrar."
	if not _aberto(id):
		return _motivo_de(id)
	_progresso.regiao = id
	_remontar()
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		entrar_na_vila.emit(String(v["id"]))
		return ""
	if Vilas.e_masmorra(id):
		entrar_na_masmorra.emit(id)
		return ""
	## CASTELO E REGIÃO DE CAMPO: o Enter entra na primeira batalha, que é o
	## que a tecla 1 já fazia. Antes, este caminho devolvia sucesso sem emitir
	## sinal nenhum — ver `_o_que_fazer_em`.
	if not (MundoMapa.REGIOES[id]["campos"] as Array).is_empty():
		return escolher_batalha(1)
	return "Aqui não há onde entrar nem com quem lutar."


## A batalha de número `n` (1 a 9) do lugar em que o grupo está. Devolve "" ao
## abrir, ou o motivo. As batalhas saíram da coluna lateral para cá: o painel
## permanente é o que as fotos do cliente não têm.
func escolher_batalha(n: int) -> String:
	var id := lugar_aqui()
	if id == "" or not _aberto(id):
		return "Ande até um lugar aberto para lutar."
	var campos: Array = MundoMapa.REGIOES[id]["campos"]
	if n < 1 or n > campos.size():
		return "Aqui não há batalha %d." % n
	_progresso.regiao = id
	entrar_no_campo.emit(String(campos[n - 1]))
	return ""


## Atravessa para a outra pintura pela rota de fronteira deste lugar (o castelo
## vencido abre a passagem). Devolve "" quando foi, ou o motivo.
func seguir_fronteira() -> String:
	var id := lugar_aqui()
	var f := _fronteira(id) if id != "" else {}
	if f.is_empty():
		return "Daqui não há fronteira."
	var para := String(f["para"])
	if not livre and not _progresso.meios().has(String(f["meio"])):
		return _motivo_de(para)
	_progresso.regiao = para
	_bioma_visto = MundoMapa.bioma_de(para)
	heroi = MundoMapa.REGIOES[para]["pos"]
	## A travessia MUDA de pintura, então a posição guardada tem de mudar com
	## ela: deixar a antiga poria o boneco, na próxima partida, numa coordenada
	## da pintura de onde ele saiu.
	_progresso.pos_mundo = heroi
	_remontar()
	return ""


## Avisa que o jogador soltou a direção. Pública para o teste e para a captura.
func parar() -> void:
	if not _andando:
		return
	_andando = false
	_mapa.queue_redraw()


## O comprimento de UM passo do chibi, em pixel da célula, MEDIDO no desenho.
##
## A mesma conta de `ArteImportada.passada_em_casas`: no quadro de CONTATO de
## perfil, a largura ocupada pelos dois pés menos o comprimento de um pé (12%
## da altura do corpo). Medir é o que impede o passo picado e a perna correndo
## mais que o corpo — escolher o número de cabeça dá patinar, só que ao
## contrário. Medido: 47,7 px no Thauan, 47,9 no Niwa, 50,1 no Bill, 43,3 no
## Mirim; a diferença é de estatura, e por isso a conta é por herói.
static var _passada_do_chibi := {}


static func passada_do_chibi(arte: String) -> float:
	if _passada_do_chibi.has(arte):
		return float(_passada_do_chibi[arte])
	var medida := PASSADA_PADRAO
	var caminho := "res://art/mundo_herois/%s_%d.png" % [arte, CHIBI_PERFIL]
	if ResourceLoader.exists(caminho):
		var img := (load(caminho) as Texture2D).get_image()
		var r := img.get_used_rect()
		if r.size.y > 8:
			var faixa := maxi(2, int(r.size.y * 0.06))
			var x0 := img.get_width()
			var x1 := -1
			for y in range(r.end.y - faixa, r.end.y):
				for x in range(r.position.x, r.end.x):
					if img.get_pixel(x, y).a > 0.5:
						x0 = mini(x0, x)
						x1 = maxi(x1, x)
			if x1 > x0:
				medida = clampf(float(x1 - x0) - float(r.size.y) * 0.12, 20.0, 90.0)
	_passada_do_chibi[arte] = medida
	return medida


## O passo na mesma unidade da posição do boneco: fração da LARGURA da pintura.
##
## Não depende do tamanho da janela, e vale a pena ver por quê. O boneco é
## desenhado com `ALTO_DO_HEROI` da altura da TELA, e a pintura ampliada tem
## `altura_da_tela * ZOOM * PROPORCAO_ARTE` de largura; a altura da tela
## cancela, e sobram só constantes. Tela grande e tela pequena andam a mesma
## quantidade de passos de uma ponta à outra do mapa.
static func passada_na_pintura(arte: String) -> float:
	return passada_do_chibi(arte) * ALTO_DO_HEROI \
		/ (CHIBI_ALTO * ZOOM * PROPORCAO_ARTE)


## O quadro do chibi: a VISTA pelo olhar, a COLUNA pela distância andada.
##
## Meio ciclo (dois quadros) cobre um passo, então o ciclo inteiro cobre dois —
## é o que casa o desenho com o chão: do contato de um pé ao contato do outro
## vai exatamente uma passada desenhada, e o pé de apoio não escorrega.
func quadro_do_heroi() -> int:
	var base := CHIBI_FRENTE
	if olhar.y < 0:
		base = CHIBI_COSTAS
	elif olhar.x != 0:
		base = CHIBI_PERFIL
	if not _andando:
		return base + CHIBI_PARADO
	var ciclo := passada_na_pintura(arte_do_heroi) * 2.0
	if ciclo <= 0.0:
		return base + CHIBI_PARADO
	var fase := _dist_andada / ciclo
	return base + int(fase * CHIBI_POR_VISTA) % CHIBI_POR_VISTA


## --- A pintura ----------------------------------------------------------------
##
## O mapa é a pintura do Codex do macrobioma visto. Até 16/09/2026 isto era um
## grafo de pontos sobre fundo liso, e o cliente o recusou: o mapa do mundo é o
## que o Codex pintou (ADR-020). Em 23/09 ele recusou a segunda versão pelo
## motivo oposto — a pintura estava lá, mas encolhida num quadro com painel ao
## lado. Agora ela é a tela.

func _desenhar_mapa() -> void:
	if _progresso == null:
		return
	var tam := _mapa.size
	if tam.x <= 4.0 or tam.y <= 4.0:
		return
	if _bioma_visto == "":
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	## Com o grupo nesta pintura, a vista é ampliada e rola atrás dele; olhando
	## outra região, a pintura aparece inteira.
	var area := vista_da_arte(tam) if _heroi_na_tela() else retangulo_da_arte(tam)
	var macro := MundoMapa.macrobioma(_bioma_visto)
	var tex := _textura(String(macro.get("arte", "")))
	if tex != null:
		_mapa.draw_texture_rect(tex, area, false)
	else:
		_mapa.draw_rect(area, Color(0.10, 0.12, 0.16))

	var alcance := MundoMapa.alcancaveis(_progresso.vencidos)
	var aberto := false
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		if alcance.has(id):
			aberto = true
			break

	## Os lugares NÃO ganham marcador: eles já estão pintados na arte. O que
	## aparece é o nome, e só do que está perto do grupo — é a plaquinha da foto.
	## No modo livre entra um ponto em cada um, porque quem testa não conhece a
	## pintura de cor.
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		var c := _ponto(id, area)
		if livre:
			_mapa.draw_circle(c, 5.0 * _escala, Color(1, 1, 1, 0.55))
		var perto := ((MundoMapa.REGIOES[id]["pos"] as Vector2) - heroi).length()
		if _heroi_na_tela() and perto <= RAIO_CHEGADA * 3.0:
			_rotulo_com_fundo(c + Vector2(0.0, 10.0 * _escala),
				String(MundoMapa.REGIOES[id]["nome"]), int(13.0 * _escala),
				Color(1, 1, 1) if alcance.has(id) else Color(0.78, 0.74, 0.70), true)
			## O CONVITE ONDE A CIDADE ESTA (cliente, 26/10/2026).
			##
			## Ele pediu *"adicione um comando para eu entrar na cidade"* — e o
			## comando JA EXISTIA: `ui_accept`, medido por evento de verdade, com
			## a frase no rodape. Entao o que falhou nao foi a tecla, foi a DICA:
			## treze pixels no pe da tela, enquanto ele estava ocupado
			## descobrindo que nao conseguia andar. Pedido de comando que ja
			## existe e relatorio de dica invisivel.
			##
			## O convite aparece so quando ele esta EM CIMA do lugar (e nao a
			## tres raios, que e a distancia do nome), porque convite que
			## aparece onde o Enter nao faz nada e promessa falsa — a tela
			## prometendo escolha que nao existe.
			## FRASE VAZIA, CONVITE NENHUM. `_o_que_fazer_em` devolve "" onde o
			## Enter nao faz nada, e o rodape ja trata isso dizendo "Aqui so se
			## passa.". Sem esta guarda o mapa desenhava "Enter / A: " sem verbo
			## no mesmo lugar em que o rodape dizia que nao ha o que fazer — os
			## dois lendo a MESMA funcao e mesmo assim discordando na tela,
			## porque o tratamento do vazio morava so num deles.
			var fazer_aqui := _o_que_fazer_em(id)
			if id == lugar_aqui() and _aberto(id) and fazer_aqui != "":
				_rotulo_com_fundo(c + Vector2(0.0, 28.0 * _escala),
					"Enter / A: %s" % fazer_aqui, int(12.0 * _escala),
					TelaEstilo.PONTO, true)

	_desenhar_rumo(area)
	_desenhar_heroi(area)

	## Região ainda fechada: a pintura aparece, escurecida, com o motivo.
	## Esconder o mundo que falta não ensina nada; mostrar e dizer o que abre
	## é o que faz o jogador querer chegar lá.
	if livre:
		aberto = true
		_rotulo_com_fundo(Vector2(12.0, 12.0) * _escala,
			"MODO LIVRE (teste) — todo lugar abre", int(13.0 * _escala), TelaEstilo.PONTO)
	if not aberto:
		_mapa.draw_rect(Rect2(Vector2.ZERO, tam), Color(0, 0, 0, 0.55))
		_rotulo_com_fundo(tam * 0.5, _motivo_do_bloqueio(), int(16.0 * _escala),
			TelaEstilo.TITULO, true)

	_desenhar_placa(tam)


## A plaquinha do canto: onde o grupo está, a provisão e, quando ele pisa num
## lugar com batalhas, a lista numerada delas. É o canto de baixo da foto do
## cliente, e nada mais que isso.
## A região para onde a história aponta agora. Quem diz é o `RumoDaCampanha`;
## o mapa só põe o sinal.
var rumo := ""


func _desenhar_rumo(area: Rect2) -> void:
	if rumo == "" or not MundoMapa.existe(rumo) \
			or MundoMapa.bioma_de(rumo) != _bioma_visto:
		return
	var c := _ponto(rumo, area) + Vector2(0.0,
		(-26.0 - 5.0 * sin(Time.get_ticks_msec() * 0.004)) * _escala)
	var r := 11.0 * _escala
	var losango := PackedVector2Array([c + Vector2(0.0, -r * 1.3), c + Vector2(r, 0.0),
		c + Vector2(0.0, r * 1.3), c + Vector2(-r, 0.0)])
	_mapa.draw_colored_polygon(losango, TelaEstilo.PONTO)
	losango.append(losango[0])
	_mapa.draw_polyline(losango, Color(0.10, 0.08, 0.02), 2.0 * _escala, true)


func _desenhar_placa(tam: Vector2) -> void:
	var corpo := int(13.0 * _escala)
	var linha := 22.0 * _escala
	## A pilha começa ACIMA da linha de dica, e não em cima dela: na primeira
	## captura a lista de batalhas caiu sobre o texto do rodapé e as duas
	## ficaram ilegíveis.
	var y := tam.y - 78.0 * _escala
	var aqui := lugar_aqui()
	var campos: Array = MundoMapa.REGIOES[aqui]["campos"] if aqui != "" else []
	if aqui != "" and _aberto(aqui):
		for i in range(campos.size() - 1, -1, -1):
			var campo := String(campos[i])
			var m := TerrainMaps.obter(campo)
			_rotulo_com_fundo(Vector2(12.0 * _escala, y),
				"%d  %s  %s" % [i + 1, "✓" if _progresso.venceu(campo) else "•",
					String(m["nome"])], corpo,
				TelaEstilo.TEXTO_FRACO if _progresso.venceu(campo) else TelaEstilo.TEXTO)
			y -= linha
	var onde := String(MundoMapa.REGIOES[_progresso.regiao]["nome"]) \
		if MundoMapa.existe(_progresso.regiao) else "Aurethis"
	_rotulo_com_fundo(Vector2(12.0 * _escala, y),
		"Provisões %d/%d    ·    %d moedas" % [_progresso.provisoes,
			ProgressoMundo.PROVISAO_MAXIMA, _progresso.moedas], corpo,
		TelaEstilo.TEXTO_FRACO)
	y -= linha * 1.2
	_rotulo_com_fundo(Vector2(12.0 * _escala, y), onde, int(16.0 * _escala),
		TelaEstilo.TITULO)
	## Qual das quatro pinturas está na tela, no alto à direita: no rodapé ela
	## disputava lugar com a plaquinha.
	var macro := MundoMapa.macrobioma(_bioma_visto)
	var i2 := _indice_do_bioma(_bioma_visto)
	_rotulo_com_fundo(Vector2(tam.x - 260.0 * _escala, 12.0 * _escala),
		"Q ◀   %s  (%d/%d)   ▶ E" % [String(macro.get("nome", "")), i2 + 1,
			MundoMapa.MACROBIOMAS.size()], int(14.0 * _escala), TelaEstilo.TITULO)


func _desenhar_heroi(area: Rect2) -> void:
	if not _heroi_na_tela():
		return
	var tex := _textura("res://art/mundo_herois/%s_%d.png" % [arte_do_heroi, quadro_do_heroi()])
	var pe := area.position + area.size * heroi
	var alto := _mapa.size.y * ALTO_DO_HEROI
	var larg := alto * 192.0 / 160.0
	## A sombra vem primeiro e é o que assenta o boneco na pintura: sem ela ele
	## flutua sobre a arte, e isso a captura mostra na hora.
	_mapa.draw_circle(pe, alto * 0.14, Color(0, 0, 0, 0.38))
	if tex == null:
		_mapa.draw_circle(pe - Vector2(0.0, alto * 0.2), alto * 0.16, TelaEstilo.PONTO)
		return
	## O pe da folha esta na linha 152 de 160.
	var r := quadro_na_tela(pe, alto)
	if olhar.x < 0:
		## ESPELHO POR TRANSFORMAÇÃO, e não por Rect2 de largura negativa.
		##
		## `Rect2(x + larg, y, -larg, alto)` é o jeito antigo e NÃO DESENHA NADA
		## aqui: medido em 02/10/2026 com duas fotos da tela real, andando para a
		## direita o boneco aparece e andando para a esquerda sobra só a sombra,
		## sozinha, deslizando pela pintura. A sombra é outro desenho e por isso
		## sobreviveu — foi ela que denunciou.
		##
		## O eixo do espelho é o PÉ (`pe.x`): `x` vira `2*pe.x - x`, então o
		## boneco vira de lado sem sair do lugar. Espelhar com o eixo no canto
		## jogaria o corpo para fora do quadro e daria o mesmo sumiço.
		_mapa.draw_set_transform_matrix(espelho_no_pe(pe.x))
		_mapa.draw_texture_rect(tex, r, false)
		_mapa.draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		_mapa.draw_texture_rect(tex, r, false)


## Onde o boneco é desenhado, dado o pé na tela e a altura dele. A largura é
## SEMPRE positiva: o jeito antigo de espelhar era um `Rect2` de largura
## negativa, e um retângulo de área negativa não desenha — era por isso que
## andando para a esquerda sobrava só a sombra.
static func quadro_na_tela(pe: Vector2, alto: float) -> Rect2:
	var larg := alto * 192.0 / 160.0
	## O pé da folha está na linha 152 de 160.
	return Rect2(pe - Vector2(larg * 0.5, alto * 152.0 / 160.0), Vector2(larg, alto))


## O espelho de quem olha para a esquerda, com o eixo no PÉ: `x` vira
## `2*pe_x - x`, então o desenho vira de lado e ocupa exatamente o mesmo
## pedaço de tela. Espelhar com o eixo no canto jogaria o corpo para fora.
static func espelho_no_pe(pe_x: float) -> Transform2D:
	return Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2(pe_x * 2.0, 0.0))


## Texto com uma faixa escura por trás. Sobre a pintura, texto solto não se lê.
func _rotulo_com_fundo(onde: Vector2, texto: String, corpo: int, cor: Color,
		centrado := false) -> void:
	var fonte := _mapa.get_theme_default_font()
	var med := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo)
	var x := onde.x - (med.x * 0.5 if centrado else 0.0)
	var folga := 4.0 * _escala
	_mapa.draw_rect(Rect2(Vector2(x - folga, onde.y), med + Vector2(folga * 2.0, folga)),
		Color(0, 0, 0, 0.62))
	_mapa.draw_string(fonte, Vector2(x, onde.y + med.y - folga * 0.5), texto,
		HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo, cor)


func _motivo_do_bloqueio() -> String:
	var i := _indice_do_bioma(_bioma_visto)
	if i <= 0:
		return "Região fechada"
	var anterior: Dictionary = MundoMapa.MACROBIOMAS[i - 1]
	var castelo := String(MundoMapa.REGIOES[String(anterior["castelo"])]["nome"])
	return "Fechada — vença o %s" % castelo


func _indice_do_bioma(id: String) -> int:
	for i in MundoMapa.MACROBIOMAS.size():
		if String(MundoMapa.MACROBIOMAS[i]["id"]) == id:
			return i
	return 0


func _textura(caminho: String) -> Texture2D:
	if caminho == "":
		return null
	if not _texturas.has(caminho):
		_texturas[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _texturas[caminho]


## Onde a pintura fica quando ela aparece INTEIRA: o maior retângulo 4:3 que
## cabe, centrado. É a vista de quem folheia outra região — e a prova, no teste,
## de que a arte não estica.
func retangulo_da_arte(tam: Vector2) -> Rect2:
	var larg := tam.x
	var alt := larg / PROPORCAO_ARTE
	if alt > tam.y:
		alt = tam.y
		larg = alt * PROPORCAO_ARTE
	return Rect2((tam - Vector2(larg, alt)) * 0.5, Vector2(larg, alt))


## Onde a pintura fica quando o GRUPO está nela: ampliada por `ZOOM` e centrada
## no boneco, presa nas bordas da arte para não sobrar fundo vazio. Pública para
## o teste: é ela que garante as duas coisas que a foto exige — a pintura cobre
## a tela e a arte não estica.
func vista_da_arte(tam: Vector2) -> Rect2:
	var s := (tam.y / ARTE.y) * ZOOM
	var desenho := ARTE * s
	var pos := tam * 0.5 - heroi * desenho
	## Presa nas bordas: quando a pintura ampliada é maior que a tela, ela nunca
	## deixa aparecer o vazio; quando é menor (tela muito larga), ela centra.
	pos.x = clampf(pos.x, tam.x - desenho.x, 0.0) if desenho.x >= tam.x \
		else (tam.x - desenho.x) * 0.5
	pos.y = clampf(pos.y, tam.y - desenho.y, 0.0) if desenho.y >= tam.y \
		else (tam.y - desenho.y) * 0.5
	return Rect2(pos, desenho)


func _ponto(id: String, area: Rect2) -> Vector2:
	var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
	return area.position + area.size * p


## Qual pintura está na tela. Público para teste e captura.
func bioma_visto() -> String:
	return _bioma_visto


func folhear(passo: int) -> void:
	var n := MundoMapa.MACROBIOMAS.size()
	var i := (_indice_do_bioma(_bioma_visto) + passo + n) % n
	_bioma_visto = String(MundoMapa.MACROBIOMAS[i]["id"])
	_mapa.queue_redraw()


## --- Ajuste -------------------------------------------------------------------

func _tela() -> Vector2:
	return Vector2(get_viewport().get_visible_rect().size)


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(_tela())
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.offset_left = 12.0 * _escala
	_dica.offset_top = -26.0 * _escala
	_dica.offset_bottom = -6.0 * _escala
	_remontar()


func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if evento is InputEventKey and evento.pressed and not evento.echo:
		var tecla := (evento as InputEventKey).keycode
		if tecla == KEY_Q:
			folhear(-1)
			get_viewport().set_input_as_handled()
			return
		if tecla == KEY_E:
			folhear(1)
			get_viewport().set_input_as_handled()
			return
		if tecla >= KEY_1 and tecla <= KEY_9:
			_dica.text = _ou_dica(escolher_batalha(int(tecla) - int(KEY_1) + 1))
			get_viewport().set_input_as_handled()
			return
		if (evento as InputEventKey).physical_keycode == KEY_F:
			_dica.text = _ou_dica(seguir_fronteira())
			get_viewport().set_input_as_handled()
			return
	if evento is InputEventJoypadButton and evento.pressed \
			and (evento as InputEventJoypadButton).button_index == JOY_BUTTON_Y:
		_dica.text = _ou_dica(seguir_fronteira())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_accept"):
		_dica.text = _ou_dica(confirmar())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_cancel"):
		visible = false
		fechar.emit()
		get_viewport().set_input_as_handled()


func _ou_dica(motivo: String) -> String:
	return motivo if motivo != "" else _dica_do_lugar()
