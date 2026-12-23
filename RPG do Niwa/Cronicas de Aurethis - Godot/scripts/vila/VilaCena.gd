class_name VilaCena
extends Node

## A vila por dentro, jogável: o grupo anda, os moradores falam, a saída
## devolve ao mapa-múndi.
##
## Ela é montada e destruída inteira pelo `TacticsScene`, como um episódio. Não
## guarda estado entre visitas de propósito: uma vila que lembrasse de posições
## precisaria salvar isso em algum lugar, e não há nada aqui que valha um
## arquivo de save.
##
## ## O que é reusado, e por que isso importa mais do que parece
##
## Chão: `BattleGrid`, a partir da mesma arte ASCII de `TerrainMaps`.
## Relevo: `TerrainBuilder`. Câmera: `TacticsCamera`. Bonecos: `UnitSprite3D`.
## Render: o mesmo SubViewport de resolução baixa ampliado com filtro nearest.
##
## Nada disso é economia de linha. É o que garante que a vila tenha a MESMA
## cara do combate — mesmo pixel, mesma altura de degrau, mesmo boneco, mesma
## sombra. Um segundo pipeline de cenário daria ao jogo dois lugares que
## parecem de jogos diferentes, e o corte entre eles é justamente o momento em
## que o jogador está atento à passagem.
##
## ## O que a vila NÃO tem
##
## Missão ficou fora por decisão do cliente. A LOJA entrou em 17/09/2026: é um
## morador com a chave `loja` (ver `Lojas`), e o balcão abre quando a conversa
## com ele termina.

## O jogador saiu da vila — pela casa de saída ou desistindo.
signal saiu
## Uma compra mudou o `progresso`. Quem montou a vila salva o jogo aqui.
signal progresso_mudou
## Um bicho de masmorra ENCOSTOU no grupo: a batalha comeca no campo dado, com
## o grupo de inimigos dado. Quem escuta desmonta esta cena — a masmorra nao
## sobrevive ao encontro, e nao devia: voltar para ela depois da luta poria o
## jogador em cima do bicho que ele acabou de matar.
signal encontrou_inimigo(campo: String, grupo: Array)

## Altura alvo do render 3D, em linhas. O mesmo número da batalha
## (`TacticsScene.ALTURA_RETRO`), e escrito aqui de novo em vez de importado
## porque as duas cenas não se conhecem: a vila é montada como filha, e depender
## de uma constante da mãe amarraria a ordem de carga das duas.
const ALTURA_RETRO := 540.0

var id := ""
var grade: BattleGrid = null
var terreno: TerrainBuilder = null
var cam: TacticsCamera = null
var hud: VilaHUD = null

var _retro: SubViewportContainer = null
var _mundo: SubViewport = null
var _fator := 1
var _bonecos := {}  ## id do npc -> UnitSprite3D
var _lider: UnitSprite3D = null
var _unidade: TacticalUnit = null
## Quem esta falando agora, para a bolha de fala saber de que cabeca sair.
var _falando: UnitSprite3D = null

## O passeio dos moradores: `id do npc -> {"casa": Vector2i, "espera": float}`.
##
## "casa" e a celula em que ele nasceu, e nao a em que ele esta: o passeio e
## medido a partir dela. Sem um ponto fixo, um morador que sorteasse direcao a
## cada pausa faria um passeio aleatorio de verdade e acabaria do outro lado da
## praca em dois minutos — e o ferreiro estaria no cais.
var _passeio := {}

## Quanto um morador se afasta de casa, em casas.
##
## UM. Nao e timidez de programador: e o que a referencia mostra. Os moradores
## dela nao atravessam a rua — eles trocam de pe, dao um passo para o lado e
## voltam (duas casas desde 17/09/2026, quando as vilas cresceram e a praca de
## um passo so ficou parada demais). Movimento que LEVA a pessoa embora quebra duas coisas de uma vez: o
## jogador que voltou para falar com alguem nao o acha mais, e um morador
## colocado ao lado da bigorna deixa de estar ao lado da bigorna.
const RAIO_PASSEIO := 2
## A pausa entre um passo e o outro, sorteada nesta faixa.
##
## Longa de proposito. Morador que anda sem parar vira formiga; o que se quer e
## a vila parecer VIVA, e vida e sobretudo gente parada que de vez em quando se
## mexe. Na referencia dá para contar os segundos entre dois passos de um NPC.
const PAUSA_MIN := 1.6
const PAUSA_MAX := 4.2

## De onde se veio, para a porta ter volta. Cada entrada empilha
## `{"id": <povoado>, "cell": <a soleira, do lado de fora>}`.
##
## Pilha e nao um campo so, porque nada impede uma sala ter porta para outra —
## e o dia em que tiver, um campo unico levaria o jogador da sala de dentro
## direto para a rua, pulando a sala do meio. Custa uma linha agora e nao custa
## um defeito depois.
var _pilha: Array[Dictionary] = []

## O progresso do grupo, para a loja gastar moedas e guardar o que comprou.
## Quem monta a vila passa o do save; sem ele (teste, captura) a loja usa um
## começo de campanha, e comprar não salva nada.
var progresso: ProgressoMundo = null

## O estado da campanha, para os moradores mudarem de fala conforme a história
## anda. Pode ser nulo: a vila funciona inteira sem ele, e as ferramentas de
## captura montam a cena sem passar campanha nenhuma.
var campanha: Campanha = null

## A missão cuja escolha está na tela agora, ou vazio.
var _missao_em_escolha := ""
## O lojista com quem se está falando: quando a conversa termina, abre o balcão.
var _loja_pendente := {}
## O mesmo, para a estalagem: o balcao abre quando a conversa fecha, e nao por
## cima dela.
var _estalagem_pendente := {}

## Os bichos a vista, em masmorra: id -> UnitSprite3D, e o estado da ronda.
## Vazios em povoado e em sala.
var _bichos := {}
var _ronda := {}
## Um encontro ja disparou. Sem esta trava o mesmo toque dispara duas vezes —
## uma pelo passo do jogador e outra pelo passo do bicho no mesmo quadro.
var _encontro := false
## O foco que acompanha o grupo numa masmorra. Nulo em vila e em sala.
var _tocha: OmniLight3D = null
## Os bichos desta masmorra que ja foram vencidos nesta descida: nao nascem de
## novo. Quem monta a cena passa a lista (ver `TacticsScene`).
var vencidos: Array = []
## O ultimo encontro: qual bicho, onde ele estava e de onde saiu. E dele que sai
## o mapa da batalha (ver `mapa_de_batalha`).
var _ultimo_encontro := {}
## As celulas que `_abrir_vista_do_grupo` pediu da ultima vez: so repinta quando
## o grupo muda de casa.
var _ultima_vista: Array = []

## O bicho anda mais que o morador, e espera menos: ele nao esta cuidando da
## casa, esta rondando. Com a pausa do morador (1,6 a 4,2) a masmorra parecia
## um deposito de estatuas.
const PAUSA_BICHO_MIN := 0.55
const PAUSA_BICHO_MAX := 1.40
## Quantas casas ele se afasta do ponto onde nasceu, quando nao viu ninguem.
const RAIO_RONDA := 3
## E de quantas casas ele VE o grupo e vem atras. Quatro e o que o jogador
## consegue perceber a tempo de desviar: com dois ele descobre a perseguicao
## quando ela ja acabou, e com seis a masmorra inteira converge para cima dele.
const VISTA_BICHO := 4


## Monta a vila `qual`. `quem` é o líder do grupo, para o boneco que anda pela
## praça ser o mesmo que o jogador vê no combate — e não um avatar genérico que
## desmentiria a party inteira.
func montar(qual: String, quem: TacticalUnit) -> void:
	_unidade = quem
	## O sinal da janela e ligado UMA vez, aqui, e nao em `_montar_lugar`:
	## atravessar uma porta remonta o lugar inteiro, e uma ligacao por travessia
	## faria a mesma funcao ser chamada uma vez por porta que o jogador ja
	## cruzou. Isso nao da erro; so fica mais lento a cada casa visitada, que e
	## a forma mais chata de defeito que existe.
	get_viewport().size_changed.connect(_ajustar_render)
	_montar_lugar(qual)


## Monta um lugar — povoado ou sala — do zero. Chamada na entrada e a cada
## travessia de porta.
func _montar_lugar(qual: String) -> void:
	id = qual
	grade = Vilas.grade(qual)
	_falando = null
	_bonecos.clear()
	_passeio.clear()
	_bichos.clear()
	_ronda.clear()
	_encontro = false
	_tocha = null
	_lider = null
	_montar_render()
	_montar_mundo()
	_montar_gente()
	_montar_hud()
	## A dica do rodape e escrita AGORA, e nao no primeiro passo.
	##
	## Ela nascia com o texto padrao da `VilaHUD` — "Enter falar" — e a captura
	## mostrou isso numa masmorra, onde nao ha ninguem com quem falar: o jogador
	## entrava numa caverna e o rodape oferecia conversa. Nada no estado estava
	## errado; so ninguem havia perguntado ao lugar o que ele oferece.
	_atualizar_dica()
	_ajustar_render()


## Desfaz o lugar atual, deixando de pe o que atravessa a porta: a `TacticalUnit`
## do lider e a ligacao com a janela.
##
## `free()` e nao `queue_free()`, de proposito. `queue_free` so apaga no fim do
## quadro, entao o lugar novo seria montado com o velho ainda na arvore: duas
## cameras marcadas `current`, dois `SubViewport` desenhando, e o segundo
## `_process` da cena andando por cima do primeiro. Nada disso da erro — da uma
## tela piscando que ninguem sabe explicar.
func _desmontar_lugar() -> void:
	if grade != null and _unidade != null:
		grade.remover(_unidade)
	if hud != null and is_instance_valid(hud):
		hud.free()
	if _retro != null and is_instance_valid(_retro):
		_retro.free()
	hud = null
	_passeio.clear()
	_bichos.clear()
	_ronda.clear()
	_retro = null
	_mundo = null
	terreno = null
	cam = null
	_lider = null
	_falando = null
	_bonecos.clear()


func _montar_render() -> void:
	_retro = SubViewportContainer.new()
	_retro.stretch = true
	_retro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_retro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retro)

	_mundo = SubViewport.new()
	## Mundo 3D PRÓPRIO. Sem isto a vila e o campo de batalha dividem o mesmo, e
	## toda cidade ou sala visitada depois de uma luta aparecia com as pedras do
	## campo no meio dela (fotografado na Taberna da Campina, 23/12/2026).
	_mundo.own_world_3d = true
	_mundo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mundo.handle_input_locally = false
	_mundo.msaa_3d = Viewport.MSAA_DISABLED
	_mundo.positional_shadow_atlas_size = 4096
	_retro.add_child(_mundo)


## O rebaixamento é por `stretch_shrink`, e o fator é sempre INTEIRO: fator
## quebrado dá pixel retangular e a imagem cintila ao girar a câmera.
func _ajustar_render() -> void:
	if _retro == null or not is_inside_tree():
		return
	var tela := get_viewport().get_visible_rect().size
	if tela.y <= 0.0:
		return
	_fator = clampi(int(roundf(tela.y / ALTURA_RETRO)), 1, 4)
	_retro.stretch_shrink = _fator


func _montar_mundo() -> void:
	terreno = TerrainBuilder.new()
	terreno.name = "Terreno"
	_mundo.add_child(terreno)
	## O bioma vem do POVOADO, e tem de ser dito antes de construir.
	##
	## Sem esta linha o construtor pergunta a `TerrainMaps` — o catalogo dos
	## campos de batalha, onde vila nenhuma esta escrita — e cai calado no bioma
	## padrao dele, que e ruina. Era esse o motivo de as casas da praca sairem
	## como colunas quebradas: o cenario certo existia e ninguem o escolhia.
	terreno.definir_bioma(Vilas.bioma(id))
	## O recheio da sala tem de chegar ANTES de construir, como o bioma: os
	## moveis nascem no mesmo laco que percorre as celulas bloqueadas.
	terreno.definir_recheio(Vilas.moveis(id), Vilas.deco_parede(id), Vilas.tapetes(id))
	terreno.definir_objetos(Vilas.objetos(id))
	terreno.construir(grade)

	cam = TacticsCamera.new()
	cam.name = "Camera"
	_mundo.add_child(cam)
	var camera := Camera3D.new()
	camera.current = true
	cam.add_child(camera)
	cam.montar(camera, terreno)
	## A vila nao tem faixa preta embaixo — o rodape dela e uma linha de dica.
	## Sem dizer isto, ela herda o desvio medido contra a tira opaca do combate
	## e gasta o terco de baixo da tela escondendo uma HUD que nao esta la.
	cam.definir_desvio_hud(TacticsCamera.DESVIO_SEM_FAIXA)
	## Dentro de casa a camera enquadra o COMODO, e nao segue a pessoa: uma sala
	## cabe inteira na tela, e seguindo o boneco ela escorrega para cima e sobra
	## tela preta embaixo.
	if Vilas.e_dentro(id):
		cam.enquadrar_sala()
	else:
		cam.enquadrar_povoado()

	_montar_luz()


## A mesma luz de fim de tarde do combate. A vila é o mesmo mundo e a mesma
## hora do dia; iluminá-la diferente diria ao jogador que ele mudou de lugar
## mais do que mudou.
## A luz da vila. Os tres numeros abaixo foram REDUZIDOS pela metade contra a
## textura medida, e vale dizer como isso foi descoberto.
##
## O calcamento saiu BRANCO na tela. A pedra tem albedo 0,23 medido; na captura
## ela apareceu a 0,95 — quatro vezes mais clara. Ninguem sabe olhando a cena se
## a culpa e da cor da pedra ou da luz, entao `tools/VerTextura.tscn` salvou a
## textura sozinha em PNG: 0,23, certa. Sobrou a luz, que somava quase tres
## (sol 1,75 + preenchimento 0,42 + ambiente 0,60) e estourava tudo o que fosse
## claro antes de a cena comecar.
##
## Numa paleta clara isso passava despercebido — o chao antigo tinha 0,60 de
## albedo e o estouro so tirava contraste. Com a paleta medida na referencia,
## que e escura de proposito, a mesma luz apagava a diferenca inteira entre
## calcamento e passeio.
func _montar_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sol.light_energy = 1.02
	sol.light_color = Color(1.0, 0.94, 0.84)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 42.0
	sol.directional_shadow_blend_splits = true
	_mundo.add_child(sol)

	var preenche := DirectionalLight3D.new()
	preenche.rotation_degrees = Vector3(-28.0, 132.0, 0.0)
	preenche.light_energy = 0.24
	## A luz de preenchimento fica AZUL de proposito, e isto foi medido antes de
	## ser mexido: em 03/10/2026 eu a esquentei para `(0.86, 0.80, 0.70)` por
	## causa do calor que falta nas fotos do cliente, e a medicao da captura
	## mostrou o preco — o calor da cidade subiu de +0,040 para +0,066, que e
	## dentro da faixa da referencia, mas a SATURACAO subiu de 0,19 para 0,28,
	## que e fora dela. A referencia e quente E dessaturada: o calor dela esta na
	## LUZ e nao na superficie, e tingir o ambiente empurra toda superficie para
	## o laranja junto.
	##
	## A cidade ja estava, de fato, na faixa certa nas duas medidas (+0,040 e
	## 0,19 contra +0,04 a +0,09 e 0,19 a 0,20). Quem esta fria e a BATALHA,
	## com -0,022, e a luz dela nao e montada aqui.
	preenche.light_color = Color(0.68, 0.76, 0.94)
	_mundo.add_child(preenche)

	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.11, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.40, 0.44, 0.56)
	env.ambient_light_energy = 0.36
	amb.environment = env
	_mundo.add_child(amb)

	if Vilas.e_masmorra(id):
		_escurecer_gruta(sol, preenche, env)


## A luz de masmorra: meia-luz de cima, fundo preto, nevoa e um foco no grupo.
##
## Vem das fotos de gruta que o cliente mandou (17/09/2026). Nelas o centro do
## quadro e claro e as bordas somem no escuro — a rocha e iluminada so perto de
## quem anda. Com a luz de dia da vila a masmorra saia como um patio de pedra a
## pino, e nenhuma troca de textura resolvia isso: o que faltava era o escuro.
##
## O foco segue o grupo em `_process` (ver `_tocha`). E luz de verdade, com
## alcance curto, e nao uma vinheta pintada por cima da tela: vinheta nao sabe
## onde esta a parede, e o foco ilumina a parede perto do grupo e deixa a de
## longe apagada, que e exatamente o que as fotos mostram.
func _escurecer_gruta(sol: DirectionalLight3D, preenche: DirectionalLight3D,
		env: Environment) -> void:
	var b: Dictionary = TerrainBuilder.BIOMAS.get(Vilas.bioma(id), {})
	var nevoa: Color = b.get("nevoa", Color(0.08, 0.09, 0.10))
	sol.light_energy = 0.42
	sol.light_color = Color(0.86, 0.90, 0.92)
	preenche.light_energy = 0.10
	env.background_color = Color(0.0, 0.0, 0.0)
	env.ambient_light_color = nevoa.lightened(0.35)
	env.ambient_light_energy = 0.30
	env.fog_enabled = true
	env.fog_light_color = nevoa
	env.fog_density = 0.035
	_tocha = OmniLight3D.new()
	_tocha.name = "FocoDoGrupo"
	_tocha.light_color = Color(1.0, 0.93, 0.80)
	_tocha.light_energy = 2.4
	_tocha.omni_range = 7.5
	_tocha.omni_attenuation = 1.2
	_tocha.shadow_enabled = false
	_mundo.add_child(_tocha)


func _montar_gente() -> void:
	var v := Vilas.obter(id)

	for n: Dictionary in v.get("npcs", []):
		var u := _morador(n)
		var b := UnitSprite3D.new()
		b.name = "NPC_" + String(n["id"])
		## SEM ISTO O BONECO VIRA ERRADO, e foi o defeito que o cliente sentiu
		## andando na praca. `UnitSprite3D` desenha o facing do MUNDO; para o
		## desenho ficar preso ao chao quando a camera gira, ele precisa saber
		## de que quina esta sendo olhado. Sem a camera, `quartos_do_jogador` vale
		## zero para sempre e o boneco desenha como se a camera nunca tivesse
		## girado: depois de um Q, andar para o alto da tela mostrava as costas
		## de quem estava andando de lado.
		##
		## A batalha faz esta ligacao em dois lugares (`TacticsScene`); a vila
		## nao fazia em nenhum. Nada acusava: sem camera o sprite tem um padrao
		## que funciona, e a suite inteira passava. Ha teste agora, e ele monta
		## a cena — teste de tabela nao acha defeito de LIGACAO.
		b.camera = cam
		_mundo.add_child(b)
		b.montar(u, terreno)
		## O morador NAO entra na grade (cliente, 17/09/2026: "npcs sem body
		## block"). O jogador atravessa gente; quem sabe onde cada um esta e
		## `_bonecos`, e a conversa acontece so quando o jogador aperta Enter.
		_bonecos[String(n["id"])] = b
		## O lojista fica no balcao: quem volta para comprar tem de acha-lo onde
		## o deixou. A estalajadeira tambem: o balcao dela e um balcao.
		if n.has("loja") or n.has("estalagem"):
			continue
		## Cada um comeca com uma espera propria, tirada do id: sem isso os
		## quatro moradores da praca dariam o primeiro passo no mesmo quadro, e
		## quatro pessoas se mexendo em sincronia le como maquina, nao como gente.
		_passeio[String(n["id"])] = {
			"casa": u.cell,
			"espera": PAUSA_MIN + float(absi(String(n["id"]).hash()) % 100) * 0.01
				* (PAUSA_MAX - PAUSA_MIN),
		}

	_montar_bichos()

	## O líder entra por último, para ficar por cima na ordem de desenho quando
	## empatar profundidade com um morador na mesma linha.
	_unidade.cell = Vector2i(v["entrada"])
	_unidade.facing = Vector2i(0, 1)
	_lider = UnitSprite3D.new()
	_lider.name = "Lider"
	_lider.camera = cam
	_mundo.add_child(_lider)
	_lider.montar(_unidade, terreno)
	_lider.marcar_ativo(true)
	grade.colocar(_unidade, _unidade.cell)

	cam.focar_unidade(terreno.topo(_unidade.cell))


## Os bichos de uma masmorra. Em povoado e em sala a lista vem vazia e este
## laco nao roda nenhuma vez — e por isso a cena nao precisa de um segundo tipo
## de lugar: ela pergunta quem mora aqui e recebe gente, bicho ou ninguem.
##
## O bicho sai do MESMO `UnitFactory` do combate, do mesmo `.tres`. Um boneco
## de masmorra desenhado por outro caminho seria um segundo Wyrm, que um dia
## deixa de parecer com o primeiro.
func _montar_bichos() -> void:
	## Bau ja aberto nasce aberto: a tampa sai girada.
	for bau: Dictionary in Vilas.baus(id):
		var no := terreno.objeto_em(Vector2i(bau["cell"]))
		if no != null and progresso != null and progresso.achou("bau:" + String(bau["id"])):
			MobiliaRua.abrir_bau(no)
	for b: Dictionary in Vilas.bichos(id):
		var chave_chefe := "chefe:" + String(b["id"])
		## O chefe vencido fica vencido: e o fim da masmorra, e nao volta na
		## proxima descida como o bicho comum volta.
		if bool(b.get("chefe", false)) and progresso != null:
			if vencidos.has(String(b["id"])) and not progresso.achou(chave_chefe):
				progresso.marcar(chave_chefe)
				progresso_mudou.emit.call_deferred()
			if progresso.achou(chave_chefe):
				continue
		if vencidos.has(String(b["id"])):
			continue
		var quais := UnitFactory.carregar_inimigos([String(b["bicho"])])
		if quais.is_empty():
			push_error("VilaCena: masmorra '%s' pede o bicho '%s', que nao existe" % [
				id, String(b["bicho"])])
			continue
		var u: TacticalUnit = quais[0]
		u.cell = Vector2i(b["cell"])
		u.facing = _rumo(u.cell, Vector2i(Vilas.obter(id)["entrada"]))
		var sp := UnitSprite3D.new()
		sp.name = "Bicho_" + String(b["id"])
		sp.camera = cam
		_mundo.add_child(sp)
		sp.montar(u, terreno)
		_bichos[String(b["id"])] = sp
		_ronda[String(b["id"])] = {
			"casa": u.cell,
			"espera": PAUSA_BICHO_MIN + float(absi(String(b["id"]).hash()) % 100) * 0.01
				* (PAUSA_BICHO_MAX - PAUSA_BICHO_MIN),
			## "parado" guarda o posto e so vira para o grupo; "ronda" anda — pela
			## `rota` quando o lugar da uma, ao acaso em volta da casa quando nao.
			"parado": String(b.get("modo", "ronda")) == "parado",
			"rota": b.get("rota", []),
			"i": 0,
		}


## O morador como `TacticalUnit`. Ele nunca luta: não tem perícia, não entra em
## ordem de turno e ninguém lhe pergunta o HP. É `TacticalUnit` porque é isso que
## o `UnitSprite3D` desenha. Não ocupa casa na grade: o jogador passa por ele.
func _morador(n: Dictionary) -> TacticalUnit:
	## Todo morador sai de `Moradores`, que é arte DESENHADA. Não há mais
	## boneco gerado de recuo: o cliente decidiu em 13/09/2026 que gente só
	## aparece desenhada. Um `morador` que não existe é erro, e é cobrado por
	## `CenariosTests` — aqui ele só avisa, para a vila não travar.
	var u := Moradores.unidade(String(n.get("morador", "")))
	if u == null:
		push_error("VilaCena: '%s' aponta para um morador que não existe ('%s')" % [
			String(n["id"]), String(n.get("morador", ""))])
		u = TacticalUnit.new()
		u.is_ally = true
	u.unit_name = String(n["nome"])
	u.cell = Vector2i(n["cell"])
	## Cada morador olha para a entrada. Uma praça em que todos encaram o mesmo
	## rumo lê como fila; encarando quem chega, lê como gente parada de frente.
	u.facing = _rumo(u.cell, Vector2i(Vilas.obter(id)["entrada"]))
	## Semente estável: o mesmo morador tem o mesmo balanço a cada visita. Com
	## semente aleatória a vila mudava de cara entre duas entradas seguidas.
	u.visual_seed = abs(String(n["id"]).hash()) % 1000
	return u


## O cardeal que aponta de `de` para `para`. Sempre um dos quatro: a diagonal
## não existe no jogo de grade, e devolver diagonal aqui faria o desenho cair
## fora da tabela de vistas.
static func _rumo(de: Vector2i, para: Vector2i) -> Vector2i:
	var d := para - de
	if d == Vector2i.ZERO:
		return Vector2i(0, 1)
	if absi(d.x) >= absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y))


func _montar_hud() -> void:
	hud = VilaHUD.new()
	hud.name = "VilaHUD"
	add_child(hud)
	## Sala guarda o proprio nome; povoado nao. Quem tem o nome de um povoado e o
	## `MundoMapa`, porque ele aparece na lista de viagem antes de o lugar
	## existir — e o `MundoMapa` nao conhece interior nenhum.
	## Sala e MASMORRA guardam o proprio nome; povoado nao.
	##
	## A masmorra entrou nesta lista depois da captura: o `MundoMapa` conhece a
	## regiao dela, mas nao tem `vila` nenhuma ali, entao a busca voltava vazia e
	## a tarja mostrava o id cru — "forja_geleira" escrito no alto da tela.
	if Vilas.e_dentro(id) or Vilas.e_masmorra(id):
		hud.nomear(Vilas.nome(id))
	else:
		var regiao := MundoMapa.regiao_da_vila(id)
		hud.nomear(String(MundoMapa.vila_de(regiao).get("nome", id)))
	hud.caixa.terminou.connect(_fala_terminou)
	hud.loja.fechou.connect(_loja_fechou)
	hud.loja.comprou.connect(func(_item: String) -> void: progresso_mudou.emit())
	hud.estalagem.fechou.connect(_loja_fechou)
	hud.escolha.escolheu.connect(_escolheu_na_missao)
	hud.escolha.fechou.connect(_loja_fechou)
	hud.estalagem.descansou.connect(func(_gasto: int) -> void: progresso_mudou.emit())


## --- Entrada ---

## As quatro setas, lidas na TELA. O par de teclas divide a mesma entrada porque
## quem joga de teclado usa uma ou outra e nunca as duas.
const SETAS := {
	KEY_UP: Vector2i(0, 1), KEY_W: Vector2i(0, 1),
	KEY_DOWN: Vector2i(0, -1), KEY_S: Vector2i(0, -1),
	KEY_LEFT: Vector2i(-1, 0), KEY_A: Vector2i(-1, 0),
	KEY_RIGHT: Vector2i(1, 0), KEY_D: Vector2i(1, 0),
}


func _unhandled_input(evento: InputEvent) -> void:
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if evento is InputEventKey and evento.pressed and not evento.echo:
		_tecla(evento as InputEventKey)


## A caminhada e LIDA A CADA QUADRO, e nao por evento de tecla. Esta e a
## diferenca inteira entre o que havia e o que a referencia faz.
##
## Por evento, segurar a seta dava UM passo: `_unhandled_input` descarta os
## eventos de repeticao (`echo`), entao o jogador tinha de martelar a tecla uma
## vez por casa. No video de referencia o personagem anda enquanto a direcao
## estiver pedida, sem pausa entre casas, e a camera desliza junto com ele.
##
## Aqui a casa seguinte e pedida no quadro em que a anterior termina, e o passo
## sai `encadeado` — sem a agachada de partida e sem o amortecimento de chegada,
## que sao pontuacao de uma caminhada que acabou. Emendadas, elas engasgavam.
func _process(delta: float) -> void:
	if _lider == null or _unidade == null:
		return

	## A camera segue o CORPO, quadro a quadro, e nao a casa de destino. Presa a
	## casa, ela saltava de tile em tile enquanto o boneco deslizava por dentro
	## do salto — o mundo pulava e o personagem nao. Sai do pe no chao, sem o
	## balanco parado nem o arco do passo (ver `base_no_chao`).
	## A parede da frente some conforme a camera gira. So a sala tem paredes;
	## nos povoados a chamada nao faz nada, e por isso ela pode ficar aqui em vez
	## de virar um caso especial na entrada.
	## `angulo()` e nao `angulo_alvo()`: a troca tem de acontecer quando a lente
	## CRUZA a diagonal, e nao quando o jogador aperta Q. Pelo alvo, a parede
	## nova reaparecia no primeiro quadro do giro e ficava atravessada na frente
	## do comodo durante a varredura inteira.
	terreno.mostrar_paredes(cam.angulo())
	_abrir_vista_do_grupo()
	if _tocha != null and is_instance_valid(_tocha):
		_tocha.position = _lider.base_no_chao() + Vector3(0.0, 2.6, 0.6)

	## Os moradores passeiam mesmo enquanto o grupo anda: uma vila em que a vida
	## para quando o jogador se mexe e um diorama.
	_passear(delta)
	_rondar(delta)

	## A camera mira o grupo SEMPRE, e nao so enquanto ele anda.
	##
	## Parada, ela ficava no enquadramento da montagem — o lugar inteiro, de
	## longe. Numa praca de 15 casas quase nao se notava; na masmorra nova, de
	## 25 por 21, a captura mostrou o mapa inteiro em miniatura.
	cam.focar_unidade(_lider.base_no_chao())
	if _lider.andando():
		return

	## Falando, ninguem anda: o teclado inteiro pertence a caixa. Mas a bolha
	## precisa continuar colada em quem fala — a camera nao para so porque
	## alguem abriu a boca.
	if hud.caixa.aberta():
		_ancorar_fala()
		return
	if hud.loja.aberta() or hud.estalagem.aberta() or hud.escolha.aberta():
		return

	var passo := Vector2i.ZERO
	## A pergunta vai pelo VERBO e não pela tecla (`Controles`): a seta citada
	## aqui é a de fábrica, e quem remapeou anda com a que escolheu — inclusive
	## com o direcional do controle.
	for tecla: int in SETAS:
		if Controles.canonica_segurada(tecla):
			passo = SETAS[tecla]
			break
	if passo != Vector2i.ZERO:
		## A seta e lida na tela e traduzida para a grade pela camera: com a
		## camera girada, "para cima" tem de continuar sendo para o alto da
		## tela. Sem esta traducao, girar troca o significado das quatro setas
		## de uma vez.
		andar_para(cam.direcao_de_tela(passo))


func _tecla(e: InputEventKey) -> void:
	if hud.loja.aberta():
		hud.loja.tecla(e.keycode)
		get_viewport().set_input_as_handled()
		return
	if hud.estalagem.aberta():
		hud.estalagem.tecla(e.keycode)
		get_viewport().set_input_as_handled()
		return
	if hud.escolha.aberta():
		hud.escolha.tecla(e.keycode)
		get_viewport().set_input_as_handled()
		return
	## Enquanto alguém fala, o teclado inteiro pertence à caixa. Deixar o grupo
	## andar durante a fala poria o jogador longe de quem está falando com ele,
	## e a conversa seguiria vinda do outro lado da praça.
	if hud.caixa.aberta():
		match e.keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				hud.caixa.avancar()
			KEY_ESCAPE, KEY_BACKSPACE:
				hud.caixa.fechar()
		get_viewport().set_input_as_handled()
		return

	## Sem Q/E: a câmera não gira mais em cena nenhuma (11/09/2026). Quem vira
	## é o morador e quem caminha, pelo `facing`.
	match e.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			## A soleira vem ANTES de falar: pisar nela e ato deliberado, e a
			## dica ja esta dizendo que o Enter atravessa. Um morador parado em
			## frente a uma porta continua alcancavel de qualquer outra casa
			## vizinha — e a dica nunca promete os dois.
			if not atravessar():
				_falar()
		KEY_ESCAPE, KEY_BACKSPACE:
			sair()
	## As setas NAO sao tratadas aqui: quem anda e `_process`, lendo a tecla
	## segurada. Duas fontes para o mesmo movimento dariam um passo a mais no
	## quadro em que a tecla e apertada.
	get_viewport().set_input_as_handled()


## UM passo na direcao dada, em coordenadas de GRADE (a traducao da tela para a
## grade e de quem chama). Publica porque e por onde o jogo inteiro se move
## dentro de um povoado: entrar numa casa, sair dela e falar com alguem sao
## todos consequencia de um passo, e um teste que nao possa dar um passo so
## consegue conferir os atalhos.
func andar_para(dir: Vector2i) -> void:
	if dir == Vector2i.ZERO or _lider == null:
		return
	## Virar vem antes de andar, e acontece mesmo quando o passo é recusado.
	## Empurrar contra uma parede tem de virar o boneco: é assim que o jogador
	## se alinha a um morador que está no canto.
	_unidade.facing = dir
	var destino := _unidade.cell + dir
	var origem := _unidade.cell
	## Morador no caminho não trava nada: ele não está na grade, e o jogador
	## passa por dentro dele. Ver `_montar_gente`.
	if not _pode_pisar(destino):
		_atualizar_dica()
		return
	grade.remover(_unidade)
	_unidade.cell = destino
	grade.colocar(_unidade, destino)
	## `andar` e nao `ir_para`: `ir_para` assenta o corpo na casa nova no mesmo
	## quadro, que e teleporte com outro nome. A travessia com arco, quatro
	## quadros de perna e a troca do pe que lidera ja existia — era usada so no
	## combate, e a vila a ignorava.
	##
	## `true` e o passo ENCADEADO: sem agachada de partida e sem amortecimento de
	## chegada, para uma casa emendar na seguinte. Desde 22/09/2026 e tambem o
	## que faz o grupo CORRER — o motor conta as casas seguidas e, passadas
	## `UnitSprite3D.CASAS_PARA_CORRER`, troca para o ciclo de corrida; soltando
	## a seta, entra o quadro de freio antes do parado. A cena nao decide nada
	## disso: ela so continua pedindo UMA casa de cada vez.
	_lider.andar([origem, destino], true)

	## O bicho nao bloqueia o passo — ele e o encontro. Conferir DEPOIS de andar
	## e o que faz "entrar na casa dele" e "ele entrar na sua" valerem o mesmo.
	if _conferir_encontro():
		return

	## PISAR NA SOLEIRA NAO ATRAVESSA MAIS (cliente, 08/10/2026: "somente entro
	## em alguma casa quando eu interagir com a porta").
	##
	## Ate hoje o passo fazia as duas coisas: andava e entrava. Quem so queria
	## passar em frente a casa era engolido por ela, e a unica forma de voltar
	## era atravessar de novo. Agora o passo PARA na soleira e a dica muda; a
	## travessia e do botao, como falar, abrir bau e comprar.
	##
	## A saida do povoado foi junto, pela mesma razao: ser ejetado da vila por
	## andar demais para a beirada e o mesmo defeito com outro nome. O Esc
	## continua saindo de qualquer lugar — isso e menu, nao soleira.
	##
	## O que NAO mudou: o bicho continua comecando a briga a vista, sem botao.
	## Encontro nao e travessia — ele acontece com o jogador, nao por escolha
	## dele.
	_atualizar_dica()


## A TRAVESSIA SOB OS PES: a porta em que o grupo esta parado, ou a saida do
## povoado. Vazio quando nao ha nenhuma.
##
## Uma funcao so, consultada pela DICA e pelo ENTER, de proposito. Dica que
## promete uma coisa e botao que faz outra sao duas contas que discordam, e
## este projeto ja pagou por isso mais de uma vez. Enquanto as duas saem daqui,
## nao ha como a tela mentir sobre o que a tecla faz.
func travessia_aqui() -> Dictionary:
	if _unidade == null or not Vilas.existe(id):
		return {}
	var c := _unidade.cell
	if c == Vector2i(Vilas.obter(id)["saida"]):
		return {"tipo": "saida", "nome": _nome_da_saida()}
	var p := Vilas.porta_em(id, c)
	if not p.is_empty():
		return {"tipo": "porta", "para": String(p["para"]), "nome": String(p["nome"])}
	return {}


## QUE TIPO de saida e esta: "rua" (de dentro de uma casa), "masmorra" ou
## "vila". Uma fonte so, porque duas frases diferentes falam dela — a de quem
## esta em cima da soleira e a de quem esta chegando — e as duas tem de
## concordar sobre o lugar. "Sai da vila" numa caverna foi o que a captura
## pegou, e e esse o erro que isto impede de voltar por um dos dois caminhos.
func _tipo_da_saida() -> String:
	if not _pilha.is_empty():
		return "rua"
	return "masmorra" if Vilas.e_masmorra(id) else "vila"


## O que o Enter FAZ, para quem ja esta na soleira.
func _nome_da_saida() -> String:
	match _tipo_da_saida():
		"rua": return "volta para a rua"
		"masmorra": return "sai da masmorra"
	return "sai da vila"


## Onde o proximo passo CHEGA, para quem ainda esta na rua olhando a soleira.
func _saida_a_frente() -> String:
	match _tipo_da_saida():
		"rua": return "porta de volta para a rua"
		"masmorra": return "saida da masmorra"
	return "saida da vila"


## Atravessa o que estiver sob os pes. E o que o Enter chama.
func atravessar() -> bool:
	var t := travessia_aqui()
	if t.is_empty():
		return false
	if String(t["tipo"]) == "saida":
		sair()
		return true
	entrar_em(String(t["para"]), _unidade.cell)
	return true


## Atravessa uma porta. `de_onde` e a casa em que o jogador estava na rua, e e
## para ela que ele volta — nao para a entrada do povoado. Sair de uma casa e
## reaparecer na praca inteira do outro lado seria teletransporte com porta.
func entrar_em(destino_id: String, de_onde: Vector2i) -> void:
	if not Vilas.existe(destino_id):
		push_warning("porta para \"%s\", que nao existe." % destino_id)
		return
	_pilha.push_back({"id": id, "cell": de_onde})
	_desmontar_lugar()
	_montar_lugar(destino_id)


## Em que casa o grupo esta. Existe para o teste poder perguntar: a travessia de
## porta so esta certa se o jogador VOLTA no lugar de onde saiu, e isso e uma
## coordenada, nao um estado que se veja de fora.
func celula_do_grupo() -> Vector2i:
	return _unidade.cell if _unidade != null else Vector2i.ZERO


func _pode_pisar(c: Vector2i) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c):
		return false
	if not grade.livre(c):
		return false
	## O mesmo degrau da batalha. Uma vila em que se escala parede seria uma
	## vila que só existe fora do combate.
	return absi(grade.altura(c) - grade.altura(_unidade.cell)) <= BattleGrid.DEGRAU_MAXIMO


## Os moradores dao um passo de vez em quando.
##
## Quem fala NAO passeia — sair de perto de quem esta conversando com voce e a
## unica coisa que um morador nao pode fazer, e e o erro que aparece primeiro se
## a conversa e o passeio nao se conhecem.
func _passear(delta: float) -> void:
	if hud.caixa.aberta():
		return
	for chave: String in _passeio:
		var b: UnitSprite3D = _bonecos.get(chave)
		if b == null or b.unidade == null or b.andando():
			continue
		var estado: Dictionary = _passeio[chave]
		estado["espera"] = float(estado["espera"]) - delta
		if float(estado["espera"]) > 0.0:
			continue
		estado["espera"] = randf_range(PAUSA_MIN, PAUSA_MAX)
		_dar_um_passo(b, Vector2i(estado["casa"]))


## A ronda dos bichos: eles andam sozinhos e VEM ATRAS do grupo quando o veem.
##
## Perseguir e o que separa "bicho a vista" de "obstaculo que anda". Sem isso o
## jogador atravessa a masmorra em linha reta e nunca luta, porque desviar de
## quem anda ao acaso e facil demais; com perseguicao, ele escolhe entre passar
## pelo corredor curto e brigar, ou dar a volta.
func _rondar(delta: float) -> void:
	if _ronda.is_empty() or _encontro or hud.caixa.aberta() or hud.loja.aberta() 			or hud.estalagem.aberta() or hud.escolha.aberta():
		return
	for chave: String in _ronda:
		var sp: UnitSprite3D = _bichos.get(chave)
		if sp == null or sp.unidade == null or sp.andando():
			continue
		var estado: Dictionary = _ronda[chave]
		estado["espera"] = float(estado["espera"]) - delta
		if float(estado["espera"]) > 0.0:
			continue
		estado["espera"] = randf_range(PAUSA_BICHO_MIN, PAUSA_BICHO_MAX)
		_um_passo_de_bicho(sp, estado)
	_conferir_encontro()


## Um passo de ronda, agora, em todo bicho. So conferencia e captura chamam,
## pelo mesmo motivo de `passear_conferencia`: prova que depende de alguem
## sentar e olhar a caverna nao se repete.
func rondar_conferencia() -> void:
	for chave: String in _ronda:
		var sp: UnitSprite3D = _bichos.get(chave)
		if sp == null or sp.unidade == null:
			continue
		_um_passo_de_bicho(sp, _ronda[chave] as Dictionary)
	_conferir_encontro()


## Onde cada bicho esta agora: `id -> celula`. Para o teste olhar sem desmontar.
func celulas_dos_bichos() -> Dictionary:
	var saida := {}
	for chave: String in _bichos:
		var sp: UnitSprite3D = _bichos[chave]
		if sp != null and sp.unidade != null:
			saida[chave] = sp.unidade.cell
	return saida


## Um passo de um bicho, pelo modo dele (masmorras de 22/09/2026):
## - PARADO (sentinela, chefe): nao sai do posto; so vira para o grupo quando o
##   ve. A luta com ele comeca por contato ou pelo Enter de frente.
## - RONDA com `rota`: vai de ponto em ponto da rota, e volta ao comeco.
## - RONDA sem rota: ao acaso em volta da casa, como antes.
## Quem anda persegue o grupo quando o ve, e larga a rota enquanto isso.
func _um_passo_de_bicho(sp: UnitSprite3D, estado: Dictionary) -> void:
	var u := sp.unidade
	var casa := Vector2i(estado.get("casa", u.cell))
	var perto := maxi(absi(u.cell.x - _unidade.cell.x), absi(u.cell.y - _unidade.cell.y))
	if bool(estado.get("parado", false)):
		if perto <= VISTA_BICHO:
			u.facing = _rumo(u.cell, _unidade.cell)
		return
	var rota: Array = estado.get("rota", [])
	var na_rota := not rota.is_empty() and perto > VISTA_BICHO
	var opcoes: Array[Vector2i] = []
	for d in BattleGrid.CARDEAIS:
		if _bicho_pode_pisar(u, casa, u.cell + d, perto <= VISTA_BICHO or na_rota):
			opcoes.append(d)
	if opcoes.is_empty():
		return
	var d2: Vector2i = opcoes[randi() % opcoes.size()]
	if na_rota:
		var i := int(estado.get("i", 0)) % rota.size()
		if u.cell == Vector2i(rota[i]):
			i = (i + 1) % rota.size()
			estado["i"] = i
		var alvo := Vector2i(rota[i])
		var menor := 999
		for d4: Vector2i in opcoes:
			var c4 := u.cell + d4
			var dist4 := absi(c4.x - alvo.x) + absi(c4.y - alvo.y)
			if dist4 < menor:
				menor = dist4
				d2 = d4
	elif perto <= VISTA_BICHO:
		## Viu: escolhe o passo que mais encurta a distancia. Empate fica com o
		## primeiro, e isso basta — bicho que calcula rota faz o jogador jogar
		## contra um caminhador, e aqui a graca e a ameaca simples.
		var melhor := 99
		for d3: Vector2i in opcoes:
			var c := u.cell + d3
			var dist := maxi(absi(c.x - _unidade.cell.x), absi(c.y - _unidade.cell.y))
			if dist < melhor:
				melhor = dist
				d2 = d3
	u.facing = d2
	var destino := u.cell + d2
	u.cell = destino
	sp.andar([destino - d2, destino], true)


## Onde um bicho pode pisar. Igual ao do morador em tudo, menos duas coisas: ele
## PODE pisar na casa do jogador (e assim que o encontro acontece) e, quando
## esta perseguindo, ele sai do raio da ronda.
func _bicho_pode_pisar(u: TacticalUnit, casa: Vector2i, c: Vector2i,
		perseguindo: bool) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c):
		return false
	if absi(grade.altura(c) - grade.altura(u.cell)) > BattleGrid.DEGRAU_MAXIMO:
		return false
	## Dois bichos na mesma casa viram um so na tela, e o encontro passa a
	## depender de qual deles a varredura achou primeiro.
	if _bicho_em_casa(c) != null:
		return false
	## E ninguem para em cima da saida: um bicho parado ali prenderia o jogador
	## na masmorra, que e a mesma armadilha da porta tapada.
	if c == Vector2i(Vilas.obter(id)["saida"]):
		return false
	if not perseguindo and maxi(absi(c.x - casa.x), absi(c.y - casa.y)) > RAIO_RONDA:
		return false
	return true


func _bicho_em_casa(c: Vector2i) -> UnitSprite3D:
	for chave: String in _bichos:
		var sp: UnitSprite3D = _bichos[chave]
		if sp != null and sp.unidade != null and sp.unidade.cell == c:
			return sp
	return null


## O bicho que esta na casa do grupo, se houver, e o encontro que ele abre.
## Devolve true quando a batalha foi pedida.
func _conferir_encontro() -> bool:
	if _encontro or _unidade == null:
		return false
	for chave: String in _bichos:
		var sp: UnitSprite3D = _bichos[chave]
		if sp == null or sp.unidade == null or sp.unidade.cell != _unidade.cell:
			continue
		return _comecar_encontro(chave, sp)
	return false


## O bicho na casa da FRENTE do grupo, pelo id, ou "". E o Enter que puxa briga.
func bicho_na_frente() -> String:
	if _unidade == null:
		return ""
	var sp := _bicho_em_casa(_unidade.cell + _unidade.facing)
	if sp == null:
		return ""
	for chave: String in _bichos:
		if _bichos[chave] == sp:
			return chave
	return ""


## Abre o encontro com este bicho. Contato e Enter de frente chegam aqui.
func _comecar_encontro(chave: String, sp: UnitSprite3D) -> bool:
	if _encontro:
		return false
	## O grupo sai do ID do bicho, e nao da casa em que ele nasceu. A
	## primeira versao buscava pela casa de nascimento guardada na ronda, e
	## a conferencia de ponta a ponta (tools/ConfereEncontro.gd) mostrou o
	## defeito: sem a ronda, o encontro quebrava no meio, com a masmorra ja
	## fora de cena e a batalha nunca aberta.
	var b := Vilas.bicho_por_id(id, chave)
	var grupo: Array = b.get("grupo", [String(sp.unidade.unit_name)])
	_ultimo_encontro = {"bicho": chave, "cell": sp.unidade.cell,
		"casa": Vector2i((_ronda[chave] as Dictionary).get("casa", sp.unidade.cell))
			if _ronda.has(chave) else sp.unidade.cell}
	_encontro = true
	hud.dizer("%s vem para cima!" % String(sp.unidade.unit_name))
	encontrou_inimigo.emit(Vilas.campo_de(id), grupo)
	return true


## O bicho do ultimo encontro, ou "".
func bicho_do_encontro() -> String:
	return String(_ultimo_encontro.get("bicho", ""))


## O MAPA DA BATALHA, tirado desta masmorra: o mesmo desenho, a mesma paleta, o
## grupo onde o jogador esta e os inimigos do lado de onde o bicho veio.
##
## O encontro acontece com os dois na MESMA casa, entao a ancora dos inimigos nao
## pode ser a casa do bicho — seria em cima do grupo. Ela e a casa de onde o
## bicho SAIU para perseguir (a casa da ronda): os inimigos entram de cinco a nove
## passos do grupo, pelo lado de la. O grupo fica a ate dois passos de onde esta.
## Assim a batalha comeca com a distancia de uma batalha — ninguem colado em
## ninguem — e no lugar exato em que o jogador estava andando.
## Ate onde o grupo se espalha em volta do encontro, e a partir de onde os bichos
## entram em campo.
##
## Eram dois passos. Num corredor de tres casas de largura, nove herois em raio
## dois viram ROLHA: na medicao de 30/09/2026 o Lu saiu em (4,16) com as quatro
## vizinhas ocupadas por aliados. O passo pela seta ja foi consertado para
## atravessar aliado (`TacticsScene.casa_da_seta`), entao ninguem fica mais
## preso — mas comecar a batalha com o grupo empilhado continua sendo desenho
## ruim: um grupo em bloco nao tem formacao, e as primeiras tres jogadas viram
## desmanchar o bolo.
const PASSOS_DO_GRUPO := 4
const FOLGA_ATE_O_BICHO := 3
## Quantas casas a colocacao devolve para cada lado.
const CASAS_POR_LADO := 9


func mapa_de_batalha() -> Dictionary:
	var v := Vilas.obter(id)
	var origem := celula_do_grupo()
	var ancora: Vector2i = _ultimo_encontro.get("casa", origem)
	var dist := _passos_a_pe(origem)
	var perto_do_grupo: Array[Vector2i] = []
	var lado_do_bicho: Array[Vector2i] = []
	for c: Vector2i in dist:
		var d := int(dist[c])
		if d <= PASSOS_DO_GRUPO:
			perto_do_grupo.append(c)
		## A FOLGA e o que impede alguem de comecar colado no inimigo. Ja foi
		## descoberta uma vez na marra: com o grupo a dois passos e o bicho a
		## tres, a conferencia de ponta a ponta achou quatro pares colados no
		## Santuario. Agora ela e uma distancia escrita em relacao ao raio do
		## grupo, e nao dois numeros soltos que alguem tem de lembrar de mexer
		## juntos — foi exatamente o que aconteceu ao espalhar o grupo.
		elif d >= PASSOS_DO_GRUPO + FOLGA_ATE_O_BICHO \
				and d <= PASSOS_DO_GRUPO + FOLGA_ATE_O_BICHO + 4:
			lado_do_bicho.append(c)
	perto_do_grupo.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if int(dist[a]) != int(dist[b]):
			return int(dist[a]) < int(dist[b])
		return a.distance_squared_to(ancora) > b.distance_squared_to(ancora))
	lado_do_bicho.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(ancora) < b.distance_squared_to(ancora))
	return {
		"id": "masmorra_" + id,
		"nome": Vilas.nome(id),
		"descricao": "A batalha no lugar do encontro.",
		"bioma": Vilas.bioma(id),
		"mapa": v["mapa"],
		"aliados": _espalhados(perto_do_grupo),
		"inimigos": lado_do_bicho.slice(0, CASAS_POR_LADO),
		"segredos": {},
	}


## As casas do grupo, ESPALHADAS: pega da lista de perto para longe, pulando
## quem ficaria colado em alguem ja escolhido.
##
## O corredor estreito e o caso que manda aqui. Nele nem sempre existem nove
## casas soltas, e quando faltam o resto entra pela ordem de perto mesmo — deixar
## um heroi fora da batalha para manter o espacamento seria trocar um defeito de
## desenho por um defeito de regra.
func _espalhados(casas: Array[Vector2i]) -> Array[Vector2i]:
	var escolhidas: Array[Vector2i] = []
	var encostadas: Array[Vector2i] = []
	for c: Vector2i in casas:
		if escolhidas.size() >= CASAS_POR_LADO:
			break
		var colada := false
		for d: Vector2i in BattleGrid.CARDEAIS:
			if escolhidas.has(c + d):
				colada = true
				break
		if colada:
			encostadas.append(c)
		else:
			escolhidas.append(c)
	for c: Vector2i in encostadas:
		if escolhidas.size() >= CASAS_POR_LADO:
			break
		escolhidas.append(c)
	return escolhidas


## Quantos passos a pe de `de` ate cada casa pisavel, com o mesmo degrau do
## jogo. So as casas alcancaveis entram.
func _passos_a_pe(de: Vector2i) -> Dictionary:
	var dist := {de: 0}
	var fila: Array[Vector2i] = [de]
	while not fila.is_empty():
		var a: Vector2i = fila.pop_front()
		for d: Vector2i in BattleGrid.CARDEAIS:
			var c := a + d
			if dist.has(c) or not grade.dentro(c) or not grade.pisavel(c):
				continue
			if absi(grade.altura(c) - grade.altura(a)) > BattleGrid.DEGRAU_MAXIMO:
				continue
			dist[c] = int(dist[a]) + 1
			fila.append(c)
	return dist


## As casas terreas que ficam ENTRE a camera e o grupo somem enquanto ele esta
## atras delas: a casa uma ou duas fileiras ao sul do grupo, na coluna dele e nas
## vizinhas. Sem isto, quem andava pela rua de tras de um quarteirao sumia atras
## do telhado — a captura mostrou isso com um morador (so o chapeu aparecia).
## Vale so para a casa do miolo: a parede alta da borda nunca fica entre a
## camera e a rua.
func _abrir_vista_do_grupo() -> void:
	if terreno == null or _unidade == null:
		return
	var c := _unidade.cell
	var ocultas: Array = []
	for dy in [1, 2]:
		for dx in [-1, 0, 1]:
			ocultas.append(c + Vector2i(dx, dy))
	if ocultas == _ultima_vista:
		return
	_ultima_vista = ocultas
	terreno.ocultar_terreas(ocultas)


## Um passo em TODO morador, agora, sem esperar relogio nem tween.
##
## So conferencia e captura chamam — o jogo nunca. Existe pelo mesmo motivo que
## `TacticsCamera.girar_conferencia`: a unica prova possivel do passeio seria
## alguem sentar e olhar a praca por dois minutos, e prova que depende de alguem
## sentar nao se repete. Com isto, sessenta passos cabem num teste de um segundo.
func passear_conferencia() -> void:
	for chave: String in _passeio:
		var b: UnitSprite3D = _bonecos.get(chave)
		if b == null or b.unidade == null:
			continue
		_dar_um_passo(b, Vector2i((_passeio[chave] as Dictionary)["casa"]))


## Onde cada morador esta agora: `id -> celula`. Para o teste poder olhar sem
## desmontar a cena.
func celulas_dos_moradores() -> Dictionary:
	var saida := {}
	for chave: String in _bonecos:
		var b: UnitSprite3D = _bonecos[chave]
		if b != null and b.unidade != null:
			saida[chave] = b.unidade.cell
	return saida


## Um passo de morador, se houver para onde.
##
## Ele SEMPRE vira, mesmo quando o passo e recusado. E o mesmo do jogador, e pelo
## mesmo motivo: virar e movimento barato que le como decisao, e um morador que
## so muda de rumo quando consegue andar fica congelado num canto apertado.
func _dar_um_passo(b: UnitSprite3D, casa: Vector2i) -> void:
	var u := b.unidade
	var opcoes: Array[Vector2i] = []
	for d in BattleGrid.CARDEAIS:
		if _morador_pode_pisar(u, casa, u.cell + d):
			opcoes.append(d)
	if opcoes.is_empty():
		return
	var d2: Vector2i = opcoes[randi() % opcoes.size()]
	u.facing = d2
	var destino := u.cell + d2
	u.cell = destino
	b.andar([destino - d2, destino], true)
	## O rodape diz com quem se fala daqui, e quem esta ali acabou de mudar.
	_atualizar_dica()


## O boneco de morador que está nesta casa agora, ou null.
func _boneco_em(c: Vector2i) -> UnitSprite3D:
	for chave: String in _bonecos:
		var b: UnitSprite3D = _bonecos[chave]
		if b != null and b.unidade != null and b.unidade.cell == c:
			return b
	return null


## Onde um morador pode pisar. Mais restrito que o do jogador de proposito.
func _morador_pode_pisar(u: TacticalUnit, casa: Vector2i, c: Vector2i) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c) or not grade.livre(c):
		return false
	## `livre` já recusa a casa do jogador, que é o único na grade. Os outros
	## moradores não estão nela, então quem evita dois na mesma casa é isto.
	if _boneco_em(c) != null:
		return false
	if absi(grade.altura(c) - grade.altura(u.cell)) > BattleGrid.DEGRAU_MAXIMO:
		return false
	## Nunca sai do quarteirao dele. Ver `RAIO_PASSEIO`.
	if maxi(absi(c.x - casa.x), absi(c.y - casa.y)) > RAIO_PASSEIO:
		return false
	## E nunca pisa numa saida ou numa soleira.
	##
	## Nao e cuidado exagerado: um morador parado em cima da porta da taberna e
	## uma porta que nao abre, e nada avisa — o jogador empurra contra ele e
	## conclui que a casa nao tem entrada. O mesmo vale para a saida da vila, que
	## e a unica coisa que separa "vila" de "armadilha".
	var v := Vilas.obter(id)
	if c == Vector2i(v["saida"]) or c == Vector2i(v["entrada"]):
		return false
	return Vilas.porta_em(id, c).is_empty()


## Quem esta NESTA casa agora.
##
## Substituiu `Vilas.npc_em`, que le a tabela — e a tabela diz onde o morador
## NASCEU, nao onde ele esta. Enquanto ninguem se mexia as duas respostas eram a
## mesma; com o passeio ligado, a tabela passa a mentir, e o defeito e do tipo
## que enlouquece: o jogador fica de frente para o taberneiro e o Enter nao faz
## nada, porque a tabela ainda acha que ele esta uma casa a esquerda.
func _npc_em(c: Vector2i) -> Dictionary:
	for chave: String in _bonecos:
		var b: UnitSprite3D = _bonecos[chave]
		if b != null and b.unidade != null and b.unidade.cell == c:
			return Vilas.npc_por_id(id, chave)
	return {}


## Fala com quem estiver na casa da frente. Só a da frente: falar com qualquer
## vizinho faria o jogador puxar conversa de costas, e a direção é justamente o
## que ele acabou de escolher com a seta.
func _falar() -> void:
	## Na masmorra o Enter de frente puxa briga com o bicho ou abre o bau.
	var alvo := bicho_na_frente()
	if alvo != "":
		_comecar_encontro(alvo, _bichos[alvo])
		return
	if abrir_bau_da_frente() != "":
		return
	var n := _npc_para_falar()
	if n.is_empty():
		return
	var b: UnitSprite3D = _bonecos.get(String(n["id"]))
	if b != null and b.unidade != null:
		## Quem fala vira para quem chegou. É a única vez que um morador se
		## mexe, e é o que separa "cenário com gente pintada" de "gente".
		b.unidade.facing = _rumo(b.unidade.cell, _unidade.cell)
	_falando = b
	_loja_pendente = n if n.has("loja") else {}
	_estalagem_pendente = n if n.has("estalagem") else {}
	hud.esconder_dica(true)
	## A fala de HISTÓRIA ganha da fala de sempre, quando existe uma.
	##
	## `FalasDaCampanha.reacao` devolve vazio para a esmagadora maioria dos
	## moradores, e vazio aqui não é erro: é o morador não ter nada de novo a
	## dizer. A fala cotidiana do `Falas.gd` continua a ser a dele — o pacote é
	## explícito em não substituir o texto antigo, só acrescentar estados.
	var dito := String(n["dialogo"])
	## MISSÃO ABERTA COM ESTE MORADOR VEM PRIMEIRO, antes da fala reativa e
	## antes da fala de sempre: quem tem uma decisão pendente com o jogador não
	## comenta o tempo. Se ele cancelar com Esc, a missão continua aberta e a
	## próxima conversa volta a oferecer.
	var pendente := GatilhosDaCampanha.missao_a_fechar(dito, campanha)
	if not pendente.is_empty():
		_missao_em_escolha = pendente
		hud.escolha.abrir(FalasDaCampanha.pergunta_da_missao(pendente),
			FalasDaCampanha.opcoes_da_missao(pendente))
		return
	var nova := FalasDaCampanha.reacao(dito, campanha)
	hud.caixa.abrir(nova if not nova.is_empty() else Falas.conversa(dito))
	_ancorar_fala()


## Abre o bau da casa da frente. Devolve o que ele deu, "vazio" se ja estava
## aberto, ou "" se nao ha bau ali. O que ele da vai para o `progresso` e o jogo
## salva (sinal `progresso_mudou`), como numa compra.
func abrir_bau_da_frente() -> String:
	if _unidade == null:
		return ""
	var c := _unidade.cell + _unidade.facing
	var bau := Vilas.bau_em(id, c)
	if bau.is_empty():
		return ""
	if progresso == null:
		progresso = ProgressoMundo.inicial()
	var ganhou := progresso.abrir_bau(bau)
	var no := terreno.objeto_em(c) if terreno != null else null
	if no != null:
		MobiliaRua.abrir_bau(no)
	if ganhou == "":
		hud.dizer("O baú está vazio.")
		return "vazio"
	hud.dizer("Baú aberto: %s." % ganhou)
	progresso_mudou.emit()
	return ganhou


## Abre uma cena de HISTÓRIA — conversa que não sai da boca de um morador que o
## jogador foi cutucar, e sim de um evento do roteiro (ver
## `GatilhosDaCampanha`).
##
## Mora aqui, e não na `TacticsScene`, porque são três detalhes de HUD que a
## vila conhece e quem está fora dela não: a dica de tecla tem de sair da
## frente, a bolha tem de perder a âncora (ninguém está falando de um lugar
## específico do mapa) e `_falando` tem de ficar nulo, senão o
## `_ancorar_fala` do `_process` puxaria a bolha para a cabeça do último
## morador com quem se conversou.
##
## Devolve `false` quando não havia nada para abrir, que é o caso de conversa
## vazia — id trocado numa tabela chegaria aqui como lista sem caixas, e abrir
## uma caixa de diálogo em branco é pior que não abrir.
func abrir_cena(conversa: Array) -> bool:
	if conversa.is_empty() or hud == null:
		return false
	_falando = null
	_loja_pendente = {}
	_estalagem_pendente = {}
	hud.esconder_dica(true)
	hud.caixa.ancorar(Vector2.INF)
	hud.caixa.abrir(conversa)
	return true


## O jogador escolheu uma das duas saídas da missão.
##
## Fecha a missão no estado e TOCA A CONCLUSÃO. Quando a missão não tem fala de
## conclusão — só a `sq05_carta`, cuja consequência o pacote põe no epílogo —,
## o jogo narra a decisão numa linha, como já faz com o baú. Fechar em silêncio
## deixaria o jogador sem saber se a escolha foi registada.
func _escolheu_na_missao(opcao: String) -> void:
	var missao := _missao_em_escolha
	_missao_em_escolha = ""
	if campanha == null or missao.is_empty():
		return
	if not campanha.fechar_missao(missao, opcao):
		push_warning("missao \"%s\" recusou a escolha \"%s\"." % [missao, opcao])
		_atualizar_dica()
		return
	progresso_mudou.emit()
	var cena := FalasDaCampanha.cena_de_fim(missao, opcao)
	if cena.is_empty():
		hud.dizer("Decidido.")
		_atualizar_dica()
		return
	campanha.ver_cena(cena)
	abrir_cena(FalasDaCampanha.conversa(cena))


func _fala_terminou() -> void:
	_falando = null
	hud.caixa.ancorar(Vector2.INF)
	if not _loja_pendente.is_empty():
		abrir_loja(_loja_pendente)
		_loja_pendente = {}
		return
	if not _estalagem_pendente.is_empty():
		abrir_estalagem(_estalagem_pendente)
		_estalagem_pendente = {}
		return
	hud.esconder_dica(false)
	_atualizar_dica()


## Com quem o Enter fala: o morador da casa da frente e, se não houver, o que
## está na MESMA casa do jogador — sem body block os dois podem se sobrepor, e
## apertar Enter em cima de alguém tem de puxar conversa.
func _npc_para_falar() -> Dictionary:
	var n := _npc_em(_unidade.cell + _unidade.facing)
	return n if not n.is_empty() else _npc_em(_unidade.cell)


## Abre o balcão deste lojista. Pública para o teste comprar sem conversar.
func abrir_loja(n: Dictionary) -> void:
	if progresso == null:
		progresso = ProgressoMundo.inicial()
	hud.esconder_dica(true)
	## A CIDADE vai junto: o estoque e o preco sao dela (`Lojas.POR_CIDADE`), e
	## a lista do lojista so vale para cidade que ainda nao esta na tabela.
	hud.loja.abrir(String(n["nome"]), n.get("loja", []), progresso, id)


## Abre o balcao da estalagem (cliente, 10/10/2026, decisao 5: o acampamento
## deixou de descansar e o descanso virou servico pago da hospedaria).
##
## Sem cidade no meio, ao contrario da loja: o preco do descanso nao e de
## tabela, sai do tamanho do buraco do grupo — ver `Descanso`.
func abrir_estalagem(n: Dictionary) -> void:
	if progresso == null:
		progresso = ProgressoMundo.inicial()
	hud.esconder_dica(true)
	hud.estalagem.abrir(String(n["nome"]), progresso, figuras_na_tela())


## Onde esta cada figura do quadro, em FRACAO de tela: o personagem do jogador
## e todos os moradores. Quem esta atras da camera fica de fora.
##
## Serve para o balcao da estalagem nao cobrir ninguem que importe; ver
## `EstalagemPainel.abrir`. Publica porque a regua pergunta a MESMA funcao que
## a tela usa — numero medido por fora seria outra conta.
func figuras_na_tela() -> Array:
	var camera := _mundo.get_camera_3d() if _mundo != null else null
	if camera == null:
		return []
	var tela := camera.get_viewport().get_visible_rect().size
	if tela.x <= 0.0 or tela.y <= 0.0:
		return []
	var nos: Array = []
	if _lider != null:
		nos.append(["o personagem do jogador", _lider])
	for chave: Variant in _bonecos.keys():
		var b: UnitSprite3D = _bonecos[chave]
		if b != null:
			nos.append([String(chave), b])
	var fora: Array = []
	for par: Array in nos:
		var no: Node3D = par[1]
		if camera.is_position_behind(no.global_position):
			continue
		var p := camera.unproject_position(no.global_position)
		fora.append(Vector2(p.x / tela.x, p.y / tela.y))
	return fora


## O mesmo, com o nome de cada um ao lado: `[[quem, Vector2], ...]`.
##
## Serve para a regua dizer QUEM esta onde, em vez de so quantos. Duas vezes
## num dia so eu disse de quem era uma silhueta olhando a captura, e as duas
## vezes a silhueta era de outro.
func figuras_com_nome() -> Array:
	var camera := _mundo.get_camera_3d() if _mundo != null else null
	if camera == null:
		return []
	var tela := camera.get_viewport().get_visible_rect().size
	var fora: Array = []
	if _lider != null and not camera.is_position_behind(_lider.global_position):
		var pl := camera.unproject_position(_lider.global_position)
		fora.append(["o personagem do jogador", Vector2(pl.x / tela.x, pl.y / tela.y)])
	for chave: Variant in _bonecos.keys():
		var b: UnitSprite3D = _bonecos[chave]
		if b == null or camera.is_position_behind(b.global_position):
			continue
		var p := camera.unproject_position(b.global_position)
		fora.append([String(chave), Vector2(p.x / tela.x, p.y / tela.y)])
	return fora


func _loja_fechou() -> void:
	hud.esconder_dica(false)
	_atualizar_dica()


## Cola a bolha de fala na cabeca de quem esta falando.
##
## Quando o ponto nao existe — ninguem falando, boneco fora do quadro, camera
## por tras dele — a bolha volta ao rodape em vez de sumir. Fala que some porque
## o falante saiu de vista seria pior que fala no lugar errado: o jogador ficaria
## esperando um texto que ja passou.
func _ancorar_fala() -> void:
	if _falando == null or not is_instance_valid(_falando):
		hud.caixa.ancorar(Vector2.INF)
		return
	var alto := _falando.global_position + Vector3(0.0, _falando.altura_efeito(), 0.0)
	hud.caixa.ancorar(_ponto_de_tela(alto))


## Um ponto do mundo em pixels de JANELA.
##
## Sao duas conversoes e nao uma, e a segunda e a que se esquece: a vila desenha
## num `SubViewport` de resolucao baixa que depois e ampliado, entao
## `unproject_position` devolve pixel do viewport pequeno. Sem dividir pela
## escala, a bolha fica a um terco do caminho ate quem fala — perto o bastante
## para parecer certo numa captura e errado em toda tela que nao seja a do teste.
func _ponto_de_tela(p: Vector3) -> Vector2:
	var camera := _mundo.get_camera_3d() if _mundo != null else null
	if camera == null or not camera.is_inside_tree():
		return Vector2.INF
	## Atras da camera `unproject_position` devolve numero sem sentido, e nao
	## avisa. Perguntar antes e mais barato que descobrir na captura.
	if camera.is_position_behind(p):
		return Vector2.INF
	var janela := get_viewport().get_visible_rect().size
	if janela.x <= 0.0 or janela.y <= 0.0 or _mundo.size.x <= 0:
		return Vector2.INF
	return camera.unproject_position(p) / (Vector2(_mundo.size) / janela)


## O rodapé diz o que dá para fazer daqui, e muda conforme o grupo anda. Uma
## linha de comandos fixa é decoração; esta é informação.
func _atualizar_dica() -> void:
	var frente := _unidade.cell + _unidade.facing
	## Primeiro o que esta SOB OS PES, porque e o que o Enter vai fazer.
	var aqui := travessia_aqui()
	if not aqui.is_empty():
		hud.dizer("Enter %s   ·   Esc sair" % (
			String(aqui["nome"]) if String(aqui["tipo"]) == "saida"
			else "entra em %s" % String(aqui["nome"])))
		return
	var n := _npc_para_falar()
	if not n.is_empty():
		hud.dizer("Enter %s %s   ·   Esc sair" % [
			"comprar com" if n.has("loja") else "falar com", String(n["nome"])])
		return
	var porta := Vilas.porta_em(id, frente)
	if not porta.is_empty():
		hud.dizer("Um passo à frente chega à porta de %s   ·   Esc sair"
			% String(porta["nome"]))
		return
	if frente == Vector2i(Vilas.obter(id)["saida"]):
		## Dica de APROXIMACAO: aqui o grupo ainda esta na rua, olhando a
		## soleira. Quem nomeia o lugar de onde se sai e `_nome_da_saida()`, e
		## ele so aparece quando o grupo JA esta em cima dela — "sai da vila"
		## numa caverna foi o que a captura pegou, e e por isso que o nome mora
		## numa funcao so.
		hud.dizer("Um passo à frente chega à %s   ·   Esc sair" % _saida_a_frente())
		return
	if Vilas.e_masmorra(id):
		var alvo := bicho_na_frente()
		if alvo != "":
			hud.dizer("Enter lutar com %s   ·   Esc sair" % String(
				(_bichos[alvo] as UnitSprite3D).unidade.unit_name))
			return
		var bau := Vilas.bau_em(id, frente)
		if not bau.is_empty():
			var aberto := progresso != null and progresso.achou("bau:" + String(bau["id"]))
			hud.dizer(("Baú já aberto" if aberto else "Enter abrir o baú") + "   ·   Esc sair")
			return
		hud.dizer("Setas/WASD andar   ·   encostar ou Enter num bicho começa a luta   ·   Esc sair")
		return
	hud.dizer("Setas/WASD andar   ·   Enter falar   ·   Esc sair")


func sair() -> void:
	## Dentro de casa, "sair" e voltar para a rua — e nao para o mapa-mundi. A
	## mesma tecla, o mesmo passo na soleira, e o jogador nunca precisa saber
	## que ha duas coisas acontecendo.
	if not _pilha.is_empty():
		var volta: Dictionary = _pilha.pop_back()
		_desmontar_lugar()
		_montar_lugar(String(volta["id"]))
		_repor_na_casa(Vector2i(volta["cell"]))
		return
	## Tira o grupo do tabuleiro antes de desmontar: a `TacticalUnit` do líder
	## sobrevive a esta cena — é a mesma que volta ao combate — e sair daqui
	## deixando-a registrada numa grade destruída é como um bug nasce três telas
	## depois.
	if grade != null and _unidade != null:
		grade.remover(_unidade)
	saiu.emit()


## Poe o grupo de volta na casa em que ele estava antes de entrar.
##
## Vale conferir se a casa serve: entre a saida e a volta o povoado foi montado
## de novo, e um morador pode estar em cima dela. Casa ocupada devolve o grupo a
## entrada do povoado, que e sempre livre — melhor reaparecer no lugar errado do
## que dentro de outra pessoa.
func _repor_na_casa(c: Vector2i) -> void:
	if _lider == null or _unidade == null:
		return
	var bom := c if (grade.dentro(c) and grade.pisavel(c) and grade.livre(c)) \
		else Vector2i(Vilas.obter(id)["entrada"])
	grade.remover(_unidade)
	_unidade.cell = bom
	grade.colocar(_unidade, bom)
	_lider.ir_para(bom, true)
	cam.focar_unidade(terreno.topo(bom))
	_atualizar_dica()
