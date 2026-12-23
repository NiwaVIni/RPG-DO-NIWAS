extends Node

## A cena de batalha tática: junta grade, mundo 3D, câmera, HUD e entrada.
##
## Ela é a ÚNICA que espera. `TacticsBattle` resolve as regras num piscar e
## devolve o resultado; aqui é que se decide quanto tempo cada coisa fica na
## tela. Manter essa fronteira é o que permite a suíte de testes rodar uma
## batalha inteira sem abrir janela.
##
## O campo 3D é desenhado num SubViewport de resolução baixa e ampliado com
## filtro nearest — é daí que vem o pixel grosso de PS1. A HUD fica FORA dele,
## em resolução cheia, senão o texto ficaria ilegível numa tela moderna.

## Altura interna aproximada do render 3D. O fator de ampliação é sempre
## inteiro, senão o pixel sai retangular e a imagem "cintila" ao girar a câmera.
## Altura alvo do render 3D, em linhas.
##
## Subiu de 360 para 540 quando a janela virou Full HD. A 1080p, 360 dava
## fator 3 — o mundo saindo em 640x360 e ampliado três vezes. O pixel ficava
## tão grosso que o relêvo do cenário virava escada de blocos e o sprite
## perdia o rosto. Com 540 o fator é 2: 960x540 ampliado em dobro, que ainda
## é pixel visível e assumido, mas com detalhe suficiente para o cenário
## aguentar ser olhado de perto numa tela grande.
##
## O fator continua sendo sempre INTEIRO. Com fator quebrado o pixel sai
## retangular e a imagem cintila ao girar a câmera, que é pior do que
## qualquer perda de nitidez.
const ALTURA_RETRO := 540.0

## ENCARAR é o último passo de um turno do jogador: a ação já aconteceu e falta
## decidir para que lado a unidade fica olhando até a próxima vez.
##
## Ele existe porque a direção VALE alguma coisa nas regras — golpe pelas
## costas é mais forte — e até aqui ela era escolhida pelo motor, virando quem
## acabou de agir para o inimigo mais perto. Escolher sozinho um valor que
## decide dano é tirar do jogador uma decisão que é dele.
enum Estado { ESPERA, MOVER, MENU, MIRAR, ENCARAR, FIM }

var batalha: TacticsBattle = null
var terreno: TerrainBuilder = null
var overlay: TileOverlay = null
var cam: TacticsCamera = null
var hud: TacticsHUD = null
var fx: BattleFX = null
var rede: ProgressionScreen = null
var prep: BattlePrepScreen = null
var acampamento: CampScreen = null
## A tela de título: a raiz da navegação desde 03/10/2026.
var titulo: TelaDeTitulo = null

## O prólogo da Umbraluna. Vive aqui com as outras telas, pelo mesmo motivo que
## o título: um segundo lugar onde telas nascem é um segundo lugar para alguém
## esquecer de procurar.
var abertura: TelaDeAbertura = null
## O menu de pausa e a tela de opções, de 29/10/2026. Ver `_montar_hud`: os dois
## são os ÚLTIMOS filhos de propósito.
var pausa: MenuDePausa = null
var opcoes: TelaDeOpcoes = null
## Quem abriu as opções: "titulo" ou "pausa". Fechar tem de devolver o jogador
## para onde ele estava, e as duas portas levam ao mesmo lugar.
var _opcoes_de := ""
## A tela do mapa-mundi.
##
## O nome e `mapa_mundi` e nao `mundo` porque este arquivo ja tem um `_mundo`, e
## ele e o SubViewport 3D da batalha — duas coisas sem relacao nenhuma, a um
## sublinhado de distancia. A colisao veio com esta tela; nomear direito custa
## nada agora e economiza uma leitura errada depois.
var mapa_mundi: MundoScreen = null

## A vila aberta agora, ou `null`. Existe enquanto o jogador esta dentro de um
## povoado e e destruida ao sair — ver `_ao_escolher_vila`.
var _vila: VilaCena = null
## O Porto das Velas pintado, quando aberto. Vive no lugar da `VilaCena`.
var _porto: Control = null
## A vila pintada aberta agora (ver `VilasPintadas`). Como as duas de cima, só
## existe enquanto o jogador está dentro dela.
var _pintada: VilaPintada = null
## A luta que a HISTÓRIA pediu, e para onde ela volta: {"luta", "vila", "tela",
## "em"}. Vazio em toda batalha que o jogador escolheu sozinho.
var _volta_historia := {}
## O campo foi escolhido no mapa-múndi? Então a batalha devolve o jogador a ele.
var _veio_do_mapa := false
## O que fazer quando a conversa ou a cena em quadro aberta agora terminar.
var _depois_da_fala := Callable()
var _depois_da_cena := Callable()
var creditos: TelaDeCreditos = null
var fim_da_demo: TelaFimDaDemo = null
var faixa_de_rumo: FaixaDeRumo = null
var _espera_do_rumo := 0.0
## Os inimigos que um encontro de masmorra trouxe, para a batalha seguinte.
var _grupo_do_encontro: Array[String] = []
## Para onde a batalha de masmorra VOLTA: {"id", "cell", "bicho"}. Vazio numa
## batalha escolhida no mapa-mundi.
var _volta_masmorra := {}
## Os bichos ja vencidos em cada masmorra, nesta descida: id -> [ids de bicho].
## Some quando o grupo sai da masmorra pela saida — descer de novo e encontrar
## a gruta povoada outra vez.
var _vencidos_na_masmorra := {}

## O campo que o jogador escolheu no mapa-mundi. Vazio = ninguem escolheu, e
## entao vale o padrao da cena.
var _mapa_id := ""
var bau: ArmoryScreen = null

## O loadout fica guardado porque a tela de progressao mexe nele e a batalha
## precisa reler dali quando ela fecha.
var _loadout: PartyLoadout = null

var _retro: SubViewportContainer = null
var _mundo: SubViewport = null

var _estado := Estado.ESPERA

## Quem está escolhendo a direção, e para onde olhava quando entrou. O segundo
## é o que Esc devolve.
## A linha de rodapé. Vira constante porque o passo de escolher a direção troca
## ela e precisa saber para o que voltar.
const DICA_PADRAO := "Setas mover · Enter confirmar · Esc voltar · P ver rede · Shift+setas câmera · Roda ou +/− aproxima · 0 volta · C centraliza"
## Andando pela área azul: o turno só fecha na ação, e a ação abre no herói.
const DICA_ANDAR := "Setas andam pelo azul · Enter ou Esc abre ações · Shift+setas câmera · Roda ou +/− aproxima · C centraliza"
## Quanto um giro da roda do mouse aproxima ou afasta.
const ZOOM_RODA := 0.6
## Quanto um toque de `+`, `−`, PageUp ou PageDown aproxima ou afasta. Maior que
## o da roda: a roda gira várias vezes por gesto, a tecla é um toque.
const ZOOM_TECLA := 1.2
const DICA_ENCARAR := "Para onde olhar? · Setas viram · Enter confirma · Esc mantém como estava"

var _encarando: TacticalUnit = null
var _facing_ao_entrar := Vector2i(0, 1)
var _sprites: Dictionary = {}          ## TacticalUnit -> UnitSprite3D
var _cursor := Vector2i.ZERO
var _mira_skill: TacticalSkill = null
## Id do item sendo mirado, vazio quando a mira e de ataque ou habilidade.
var _mira_item := ""
## A etiqueta de "estou mirando isto", pendurada em quem age. Guardada porque
## quem a apaga é o fim do estado, e não um cronômetro — ver `BattleFX`.
var _rotulo_acao: Label3D = null
## "acoes" ou "itens" — de qual lista o menu esta mostrando.
var _menu_modo := "acoes"
## Guardados para o cancelamento devolver a unidade exatamente onde estava.
var _origem_turno := Vector2i.ZERO
var _facing_turno := Vector2i.ZERO
var _fator_retro := 2

## Demonstracao automatica: a IA joga TAMBEM o lado do jogador. Existe so para
## conferencia visual — e a unica forma de eu ver movimento, golpe, magia, morte
## e vitoria numa captura, ja que nao consigo operar a janela do jogo.
var _demo_auto := false
## Demonstracao de camera ociosa: ninguem age, so o passeio roda.
var _demo_ocioso := false
## Abre o menu de acao e segura, para eu conferir menu e caixa de descricao.
var _demo_menu := false
## Forca a conjuracao de uma habilidade, para eu conferir o efeito visual dela.
var _demo_magia := false
## `--demo-invocacao <nome>`: o Lucca invoca sozinho e o log conta a ordem.
var _demo_invocacao := ""
var _invocacao_t0 := 0
## Qual tela abrir na conferencia: "menu", "itens" ou "status".
var _demo_tela := ""
## O campo pedido por `--demo-campo`, ou vazio. Ver `_ready`.
var _demo_campo := ""
## Fotografa o primeiro critico que acontecer. Critico e raro por design, entao
## nao da para acertar por cronometro.
var _demo_critico := false
## Tira do GOLPE, começando no quadro em que a animação começa.
##
## Um cronômetro não serve aqui. O ataque leva oito décimos e a partida
## demora o que demorar para chegar nele; pedir a tira com atraso fixo
## fotografa a caminhada, ou o fim, ou a espera da câmera. A tira tem de
## nascer de dentro do momento, e não ao lado dele.
var _demo_golpe := false
## Tira da CAMINHADA, pelo mesmo motivo e com o mesmo formato do golpe.
var _demo_andar := false
## `--sem-hud`: esconde a interface para a captura mostrar só o campo. Ver
## `_esconder_interface()`.
var _sem_hud := false
## Modo DEMONSTRACAO: o jogo aberto para alguem de fora ver.
##
## Nao entra em `_modo_conferencia()` de proposito, e a distincao e o ponto
## inteiro. Conferencia e o jogo se jogando sozinho para eu fotografar;
## demonstracao e uma pessoa jogando na frente de outras. Se este sinalizador
## entrasse naquela lista, a IA assumiria o lado do jogador e nao haveria
## demonstracao nenhuma — so um video.
##
## O que ele muda e uma coisa so: de onde o save vem e para onde ele vai.
var _demonstracao := false


## Rede de seguranca: se a cena morrer no meio de uma parada de impacto, a
## escala de tempo global ficaria em camera lenta para sempre.
func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _ready() -> void:
	## A versão no título da janela: quem testa a alpha relata o defeito com o
	## número à vista, e o número diz qual código ele jogava.
	get_window().title = "%s — %s" % [ProjectSettings.get_setting("application/config/name"),
		ProjectSettings.get_setting("application/config/version", "")]
	_demo_auto = OS.get_cmdline_user_args().has("--demo-auto")
	## Sem vsync o jogo passa de 600 quadros por segundo, e a tira de conferencia
	## conta QUADROS. Sem travar aqui, "a cada 300 quadros" vira meio segundo e a
	## captura cobre um piscar de olhos em vez do trecho que eu quero ver.
	if Snapshot.tira_pedida() or Snapshot.pedido():
		Engine.max_fps = 60
	_demo_ocioso = OS.get_cmdline_user_args().has("--demo-ocioso")
	_demo_menu = OS.get_cmdline_user_args().has("--demo-menu")
	_demo_magia = OS.get_cmdline_user_args().has("--demo-magia")
	_demo_invocacao = Snapshot.arg("--demo-invocacao", "")
	_demo_tela = Snapshot.arg("--demo-tela", "")
	## `--demo-campo <id>` força o campo de batalha da captura, em vez de
	## deixá-lo sair da região. Entrou em 29/10/2026 com os sete campos novos:
	## sem isto, fotografar um campo exige chegar nele JOGANDO — e um campo que
	## custa quatro telas para fotografar é um campo que ninguém confere.
	_demo_campo = Snapshot.arg("--demo-campo", "")
	if _demo_campo != "":
		_mapa_id = _demo_campo
	_demo_critico = OS.get_cmdline_user_args().has("--demo-critico")
	_demo_golpe = OS.get_cmdline_user_args().has("--demo-golpe")
	_demo_andar = OS.get_cmdline_user_args().has("--demo-andar")
	_sem_hud = OS.get_cmdline_user_args().has("--sem-hud")
	_demonstracao = OS.get_cmdline_user_args().has("--demonstracao")
	## Demo e captura NUNCA escrevem no save do jogador. Um roteiro de
	## conferência anda na rede, troca slot e reordena a party; rodar a captura
	## não pode custar a build de ninguém. De quebra, partir sempre da
	## sugestão inicial deixa as capturas iguais entre execuções.
	if _modo_conferencia() or _demonstracao:
		PartyLoadout.caminho_ativo = "user://loadout_demo.json"
		if FileAccess.file_exists(PartyLoadout.caminho_ativo):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(
				PartyLoadout.caminho_ativo))
	## A demonstracao SEMEIA o arquivo que acabou de ser apagado.
	##
	## Apagar e semear parece redundante e nao e: apagar garante que a party
	## nao carrega o que a demonstracao anterior gastou, e semear garante que
	## ela nao abre na semente vazia. Sem o primeiro, mostrar duas vezes seguido
	## da a segunda visita uma party diferente da primeira; sem o segundo, a
	## arvore abre apagada.
	if _demonstracao:
		Demonstracao.loadout().salvar()
	_montar_render()
	_montar_mundo()
	_montar_hud()
	_esconder_interface()
	## O passeio ocioso da câmera é da DEMONSTRAÇÃO, e não do jogo (cliente,
	## 24/09/2026): jogando, ele saía sozinho depois de seis segundos parado e
	## levava embora o que o jogador tinha escolhido olhar. Ver
	## `TacticsCamera.passeio_ligado`.
	if cam != null:
		cam.passeio_ligado = _demonstracao or _demo_ocioso
	_iniciar_batalha()
	get_viewport().size_changed.connect(_ajustar_render)
	_ajustar_render()
	_rodar_demo_se_pedida()


## --- Render retrô ---

func _montar_render() -> void:
	_retro = SubViewportContainer.new()
	_retro.stretch = true
	_retro.set_anchors_preset(Control.PRESET_FULL_RECT)
	## Nearest na AMPLIAÇÃO: é este filtro que transforma 400p em pixel duro em
	## vez de borrão. Sem ele todo o resto do trabalho retrô se perde aqui.
	_retro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retro)

	_mundo = SubViewport.new()
	_mundo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mundo.handle_input_locally = false
	## Suavização de borda desligada: serrilhado é parte da estética, e antialias
	## brigaria com o pixel grosso.
	_mundo.msaa_3d = Viewport.MSAA_DISABLED
	## Atlas de sombra maior junto com a resolução: a 960x540 a sombra de
	## 2048 mostrava o degrau de amostragem na borda das colunas.
	_mundo.positional_shadow_atlas_size = 4096
	_retro.add_child(_mundo)


## O rebaixamento é feito por `stretch_shrink`, e NÃO mexendo em `_mundo.size`.
## Com `stretch` ligado o container reimpõe o próprio tamanho ao SubViewport a
## cada quadro, então atribuir o tamanho à mão não fazia nada — só imprimia um
## aviso e o jogo rodava em resolução cheia, sem nenhum dos pixels grossos que o
## resto do trabalho pressupõe.
##
## `arredondar` e não `truncar`: a 720p o truncamento dava fator 1, ou seja,
## rebaixamento nenhum.
func _ajustar_render() -> void:
	var tela := get_viewport().get_visible_rect().size
	if tela.y <= 0.0:
		return
	_fator_retro = clampi(int(roundf(tela.y / ALTURA_RETRO)), 1, 4)
	_retro.stretch_shrink = _fator_retro


## --- Mundo ---

## O clima do mundo, montado aqui e entregue ao terreno na construção.
var _env: Environment = null


func _montar_mundo() -> void:
	terreno = TerrainBuilder.new()
	terreno.name = "Terreno"
	_mundo.add_child(terreno)

	overlay = TileOverlay.new()
	overlay.name = "Overlay"
	_mundo.add_child(overlay)

	fx = BattleFX.new()
	fx.name = "FX"
	_mundo.add_child(fx)

	cam = TacticsCamera.new()
	cam.name = "Camera"
	_mundo.add_child(cam)
	var camera := Camera3D.new()
	camera.current = true
	cam.add_child(camera)

	_montar_luz()


## Luz de fim de tarde: uma direcional quente com sombra, uma fria fraca de
## preenchimento, e ambiente com névoa. A sombra é o que dá volume ao relevo —
## sem ela um degrau de 0,42 some.
func _montar_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sol.light_energy = 1.75
	sol.light_color = Color(1.0, 0.94, 0.84)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	## Distancia de sombra encurtada de 60 para 42. A sombra direcional tem
	## uma resolução só, espalhada pela distância que ela cobre: cobrindo 60
	## unidades ela gastava metade da textura com o horizonte, que nem sombra
	## projeta. Encolhendo para o tamanho real do campo, o mesmo orçamento
	## desenha a sombra das colunas e das pessoas com o dobro de definição.
	sol.directional_shadow_max_distance = 42.0
	sol.directional_shadow_blend_splits = true
	sol.shadow_blur = 0.8
	_mundo.add_child(sol)

	var frio := DirectionalLight3D.new()
	frio.rotation_degrees = Vector3(-28.0, 145.0, 0.0)
	## A contraluz fria recorta a silhueta contra o chão. Subiu junto com o sol:
	## com iluminação por vértice e sem specular, é ela que impede que o
	## personagem de roupa escura vire uma mancha preta sem forma.
	frio.light_energy = 0.62
	frio.light_color = Color(0.68, 0.78, 1.0)
	frio.shadow_enabled = false
	_mundo.add_child(frio)

	var amb := WorldEnvironment.new()
	var env := Environment.new()
	## Guardado para ser INJETADO no terreno depois de construir. O
	## `TerrainBuilder` sabia ir buscar isto sozinho em `get_world_3d()`;
	## funcionava, mas era busca, e o manual do Godot pede o contrário —
	## "o pai atribui a referência, o filho não a procura". Quem monta o
	## mundo é esta cena, então é ela que entrega o clima.
	_env = env
	env.background_mode = Environment.BG_SKY
	var ceu := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	## Céu de fim de tarde limpo. O azul do alto é mais profundo e o
	## horizonte mais dourado do que antes: o par escuro-em-cima /
	## quente-embaixo é o que faz um degradê de céu parecer céu em vez de
	## parede pintada.
	mat.sky_top_color = Color(0.13, 0.20, 0.44)
	mat.sky_horizon_color = Color(0.94, 0.68, 0.44)
	## A metade de BAIXO do céu também é pintada, e a câmera tática olha para
	## baixo: era ela, e não a névoa, que enchia o quadro de marrom liso.
	## Escura, ela vira o fundo do vale em vez de uma parede.
	## A metade de BAIXO do céu tem de ser ESCURA e FRIA, e isto já foi
	## errado duas vezes também. A câmera tática passa boa parte do tempo
	## olhando abaixo da linha do horizonte, e o que está pintado ali enche
	## metade do quadro. Quente e claro (0.36, 0.27, 0.24), virava uma parede
	## bege lisa atrás do campo; escuro e frio, vira o vale em sombra, e as
	## mesas do horizonte passam a se recortar contra ele.
	mat.ground_bottom_color = Color(0.08, 0.08, 0.11)
	mat.ground_horizon_color = Color(0.27, 0.24, 0.27)
	mat.sun_angle_max = 24.0
	ceu.sky_material = mat
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	## Ambiente um pouco mais baixo agora que a névoa clareou: os dois
	## somavam e o relêvo perdia o contraste entre face iluminada e face
	## de sombra, que é o que desenha o degrau do terreno.
	env.ambient_light_energy = 0.98

	## Névoa distante: esconde a borda do mundo e dá profundidade, do jeito que
	## a geração de PS1 escondia o alcance curto de desenho.
	##
	## A densidade subiu de 0.008 para 0.021 e a cor foi para o tom do
	## horizonte. Com o valor antigo o planalto distante chegava à tela com
	## a cor cheia e ocupava meio quadro como uma parede cinza: o campo
	## parecia montado dentro de um galpão. Agora ele se dissolve no céu, que
	## é o que faz o fundo virar distância em vez de obstáculo.
	env.fog_enabled = true
	## Roxo empoeirado, e não o salmão do horizonte. Com a névoa na cor quente
	## o fundo chegava com a MESMA temperatura do campo e os dois brigavam;
	## fria, a distância recua sozinha e o verde do campo salta.
	## Antes era roxo (0.44, 0.41, 0.54) e o roxo lavava a cena inteira: a
	## grama chegava acinzentada e a pedra chegava lilás. O tom agora é
	## areia morna, que é a cor da luz do fim de tarde que ilumina o campo,
	## e a densidade caiu para a névoa parar de encostar no próprio tabuleiro.
	env.fog_light_color = Color(0.62, 0.55, 0.52)
	env.fog_density = 0.011
	## Começa longe do jogador. Sem início marcado a névoa nasce na câmera
	## e as unidades da frente já chegam desbotadas.
	env.fog_depth_begin = 14.0
	env.fog_depth_end = 90.0
	env.fog_mode = Environment.FOG_MODE_DEPTH
	## Quase sem efeito no céu. Com 0.75 a névoa pintava o céu inteiro da
	## própria cor e o fundo virava uma parede lisa cor de salmão: pior do que
	## o problema que ela veio resolver. Baixo, a névoa some o que está longe e
	## deixa o degradê do céu aparecer atrás.
	## Sobe um pouco (era 0.18): com a névoa agora quente e o céu de baixo
	## frio, um pouco de névoa no céu é o que costura a emenda entre os dois
	## na linha do horizonte. Alto demais, porém, e a névoa volta a pintar o
	## céu inteiro da própria cor — foi o que aconteceu com 0.75.
	env.fog_sky_affect = 0.34

	## Correção final de imagem. Meio ponto de contraste e um pouco de cor:
	## a paleta do cenário é de fim de tarde e sem isto ela chega lavada,
	## porque a iluminação por vértice dos shaders PSX não tem realce nenhum
	## para segurar as altas.
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.24
	env.adjustment_brightness = 1.04

	amb.environment = env
	_mundo.add_child(amb)


## `--sem-hud`: tira a interface da frente para a captura mostrar só o campo.
##
## Existe para MEDIR COR DE CENA. Em 03/10/2026 o DESIGNER MAPS mediu a luz da
## batalha e achou o campo frio, mas os quatro números saíram de uma captura com
## a HUD, o letreiro do turno e a grade azul por cima do chão — o sinal dava para
## confiar, a casa decimal não. Não havia como fotografar o campo limpo: a única
## linha que escondia interface no jogo inteiro servia à tela `ilha` do
## mapa-múndi, e só a ela.
##
## Esconde os PAIS, e não cada peça: a grade azul é repintada a cada turno
## (`overlay.pintar`) e o letreiro nasce de novo a cada anúncio, então apagar o
## que está na tela agora duraria até o próximo quadro. Pai escondido continua
## escondido por mais que os filhos sejam refeitos.
##
## Fica de fora de propósito o que NÃO é interface: os bonecos, os efeitos e o
## terreno continuam visíveis, porque é justamente a cor deles que a medição quer
## ler. Isto não é um modo de jogo — é uma lente de medida, e vale para qualquer
## cena que um dia precise ser medida sem a interface por cima.
func _esconder_interface() -> void:
	if not _sem_hud:
		return
	if hud != null:
		hud.visible = false
	if overlay != null:
		overlay.visible = false


func _montar_hud() -> void:
	hud = TacticsHUD.new()
	hud.name = "HUD"
	add_child(hud)
	hud.comando_escolhido.connect(_ao_comando)
	hud.troca_confirmada.connect(_ao_confirmar_troca)
	hud.troca_cancelada.connect(_ao_cancelar_troca)
	hud.selecao_mudou.connect(_ao_navegar_menu)
	hud.definir_dica(DICA_PADRAO)

	rede = ProgressionScreen.new()
	rede.name = "Rede"
	add_child(rede)
	rede.grupo_mudou.connect(_aplicar_progressao)
	rede.fechado.connect(_ao_fechar_rede)

	## A PRIMEIRA tela do jogo. Entra aqui junto com as outras, e não numa cena
	## própria antes desta: todas as telas já moram na `TacticsScene`, e um
	## segundo lugar onde telas nascem seria um segundo lugar para alguém
	## esquecer de procurar quando uma delas ficar órfã.
	titulo = TelaDeTitulo.new()
	titulo.name = "Titulo"
	add_child(titulo)
	titulo.comecar.connect(_ao_escolher_no_titulo)

	abertura = TelaDeAbertura.new()
	abertura.name = "Abertura"
	add_child(abertura)
	abertura.terminou.connect(_ao_fim_da_abertura)

	prep = BattlePrepScreen.new()
	prep.name = "Preparacao"
	add_child(prep)
	prep.comecar.connect(_ao_confirmar_preparacao)
	prep.voltar.connect(_voltar_ao_acampamento)

	## O acampamento entra ANTES da preparação e é de onde a rede abre
	## destravada. É a separação entre montar a build e escolher com o que
	## entrar; ver [CampScreen] para o porquê.
	acampamento = CampScreen.new()
	acampamento.name = "Acampamento"
	add_child(acampamento)
	acampamento.abrir_rede.connect(_abrir_rede_de)
	acampamento.abrir_armas.connect(_abrir_bau_de)
	acampamento.iniciar_batalha.connect(_ao_sair_do_acampamento)

	## O mapa-mundi, agora DENTRO do ciclo: acampamento -> mundo -> preparacao.
	##
	## Ele existia, desenhava as doze regioes e deixava viajar, e nada o
	## chamava — so o gancho de captura (`--demo-tela mundo`). Ficou assim de
	## proposito por um tempo, porque ligar isto muda o ciclo do jogo e essa
	## decisao nao se toma de dentro de um gancho. O cliente a tomou em
	## 30/08/2026.
	##
	## As tres conexoes sao aditivas: `iniciar_batalha` continua indo direto
	## para a preparacao, e o botao do mapa entrou AO LADO dele e nao no lugar.
	## Quem nao quiser passar pelo mapa continua nao passando.
	mapa_mundi = MundoScreen.new()
	mapa_mundi.name = "MapaMundi"
	add_child(mapa_mundi)
	acampamento.abrir_mundo.connect(_ao_abrir_mundo)
	mapa_mundi.entrar_no_campo.connect(_ao_escolher_campo)
	mapa_mundi.entrar_na_vila.connect(_ao_escolher_vila)
	## Masmorra monta pela MESMA funcao da vila: e a mesma cena, e o que muda
	## esta nos dados do lugar. Uma segunda funcao aqui seria uma segunda copia
	## do desmonta-HUD, esconde-mapa, liga-sinal.
	mapa_mundi.entrar_na_masmorra.connect(_ao_escolher_vila)
	mapa_mundi.fechar.connect(_ao_fechar_mundo)

	## O baú de armas. Abre por cima do acampamento e só dele: equipar é
	## decisão de preparo, e deixar equipar no meio da batalha faria da troca
	## de arma a jogada gratuita que a troca de personagem custou caro para
	## não ser.
	bau = ArmoryScreen.new()
	bau.name = "Bau"
	add_child(bau)
	bau.mudou.connect(_ao_trocar_arma)
	bau.fechado.connect(_ao_fechar_bau)

	## A PAUSA E AS OPÇÕES ENTRAM POR ÚLTIMO, e a ordem é o mecanismo.
	##
	## O Godot entrega o evento de entrada em ordem INVERSA à da árvore: o
	## último filho ouve primeiro. Como toda tela daqui marca a tecla como
	## tratada, uma pausa montada antes do acampamento nunca receberia a tecla
	## dela — o acampamento engoliria. Montadas por último, elas ouvem antes de
	## todas, e só ficam com o que é delas.
	##
	## A `VilaCena` nasce depois (ela é criada ao entrar no povoado) e por isso
	## passa à frente destas duas. É por isso que a pausa NÃO é pedida por tecla
	## lida aqui: quem repara no pedido é a `Controles.na_porta`, que toda tela
	## chama na primeira linha — inclusive a vila.
	pausa = MenuDePausa.new()
	pausa.name = "Pausa"
	add_child(pausa)
	pausa.continuar.connect(_ao_continuar_da_pausa)
	pausa.abrir_opcoes.connect(_ao_abrir_opcoes_da_pausa)
	pausa.voltar_ao_titulo.connect(_ao_voltar_ao_titulo)
	pausa.salvar_agora.connect(_ao_pedir_para_salvar)
	pausa.sair.connect(_ao_sair_do_jogo)

	opcoes = TelaDeOpcoes.new()
	opcoes.name = "Opcoes"
	add_child(opcoes)
	opcoes.fechou.connect(_ao_fechar_opcoes)

	titulo.abrir_opcoes.connect(_ao_abrir_opcoes_do_titulo)

	fim_da_demo = TelaFimDaDemo.new()
	fim_da_demo.name = "FimDaDemo"
	add_child(fim_da_demo)
	fim_da_demo.escolheu.connect(_ao_escolher_no_fim_da_demo)

	creditos = TelaDeCreditos.new()
	creditos.name = "Creditos"
	add_child(creditos)
	creditos.fechou.connect(_ao_fechar_creditos)
	titulo.abrir_creditos.connect(_abrir_creditos)

	faixa_de_rumo = FaixaDeRumo.new()
	faixa_de_rumo.name = "FaixaDeRumo"
	add_child(faixa_de_rumo)

	## Por último de todos: ver `SomDeInterface`.
	var cliques := SomDeInterface.new()
	cliques.name = "SomDeInterface"
	cliques.em_menu = _ha_menu_aberto
	add_child(cliques)
	Controles.ao_pedir_pausa = _pedir_pausa


## --- Início ---

## A batalha começa em duas etapas: primeiro a preparação, onde o jogador
## escolhe o slot de cada um e a ordem de entrada; só quando ele confirma é
## que o grupo é montado. Montar antes e remontar depois seria mais simples
## de escrever e mentiria na tela de preparação, que mostra a ficha de quem
## ainda não existe.
## Estamos numa execução automatizada (demo ou captura), e não com um jogador
## na frente? Reunido numa função só porque a resposta decide três coisas
## diferentes: onde o loadout é gravado, se a preparação aparece e se a
## captura por cronômetro dispara.
func _modo_conferencia() -> bool:
	if OS.get_cmdline_user_args().has("--test-lucca") or Snapshot.arg("--grupo", "") != "":
		return true
	return _demo_auto or _demo_ocioso or _demo_menu or _demo_magia or _demo_critico or _demo_tela != "" or _demo_campo != "" or _demo_invocacao != "" or Snapshot.pedido() or Snapshot.tira_pedida()


func _iniciar_batalha() -> void:
	_loadout = PartyLoadout.carregar()
	if OS.get_cmdline_user_args().has("--test-lucca"):
		_loadout.ordem.assign(["Lucca", "Alan", "Ronin"])
	## `--grupo Mirim,Lu,Reger`: quem entra em campo numa conferência, para
	## fotografar herói que a sugestão deixa no banco (o Mirim nasce lá).
	var grupo := Snapshot.arg("--grupo", "")
	if grupo != "":
		_loadout.ordem.assign(Array(grupo.split(",", false)).filter(
			func(n: String) -> bool: return _loadout.elenco.has(n)))
	## Captura e demo entram direto no combate: a preparação é decisão do
	## jogador, e não há jogador nesses modos. A exceção é a captura da
	## própria tela de preparação.
	if _demo_tela == "acampamento":
		acampamento.abrir(_loadout)
		return
	## AS OPÇÕES E A PAUSA, capturadas SOBRE o acampamento, que é de onde o
	## jogador as abre. Tela fotografada sozinha não mostra se a cortina cobre o
	## que está atrás — e esconder o que está atrás é metade do trabalho dela.
	if _demo_tela == "opcoes":
		acampamento.abrir(_loadout)
		opcoes.abrir()
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "pausa":
		acampamento.abrir(_loadout)
		## Aberta DIRETO, e não por `_pedir_pausa`: em conferência o pedido é
		## recusado de propósito, para que um F10 perdido não pare uma gravação.
		## E SEM parar a árvore — ver `MenuDePausa.abrir`.
		pausa.abrir(false)
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	## O baú, com o acampamento montado por baixo: capturado assim porque é
	## assim que o jogador o vê, e uma tela conferida fora do contexto dela
	## esconde justamente os problemas de sobreposição.
	if _demo_tela == "bau":
		acampamento.abrir(_loadout)
		var quem := Snapshot.arg("--quem", "Thauan")
		if not _loadout.elenco.has(quem):
			push_warning("--quem %s não está no elenco; usando o primeiro." % quem)
			quem = String(_loadout.elenco[0])
		_abrir_bau_de(quem)
		return
	if _demo_tela == "mundo":
		_abrir_mapa()
		## `--demo-bioma <id>` folheia até outra pintura, para capturar uma região
		## ainda fechada sem jogar a campanha até lá.
		var bioma := Snapshot.arg("--demo-bioma", "")
		for _i in MundoMapa.MACROBIOMAS.size():
			if bioma == "" or mapa_mundi.bioma_visto() == bioma:
				break
			mapa_mundi.folhear(1)
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	## `--demo-tela vila` entra direto num povoado, e `--demo-vila <id>` diz em
	## qual. Existe pela mesma razao que os outros atalhos daqui: alcancar a
	## vila pelo caminho do jogador sao quatro telas, e uma captura que custa
	## quatro telas e uma captura que ninguem repete.
	if _demo_tela == "vila":
		var qual := Snapshot.arg("--demo-vila", Vilas.ordem()[0])
		_ao_escolher_vila(qual)
		## `--girar N` tambem na vila, e pelo mesmo motivo que no campo: a camera
		## da vila E a camera do combate, entao girar a praca e a segunda
		## conferencia de que ninguem se descola do chao ao girar. Sem este
		## gancho a unica prova possivel era alguem sentar e apertar Q quatro
		## vezes, e prova que depende de alguem sentar nao se repete.
		## `--demo-falar` abre uma conversa, para a captura mostrar a caixa e nao
		## so a praca. Vira para tras porque e la que fica o vizinho da entrada
		## em toda vila — quem chega da de cara com alguem, de proposito.
		if OS.get_cmdline_user_args().has("--demo-falar"):
			await get_tree().process_frame
			_vila.andar_para(Vector2i(0, -1))
			_vila._falar()
		## `--demo-estalagem` abre o balcao da estalagem, para a captura mostrar
		## o descanso pago (cliente, 10/10/2026). Passa pela MESMA funcao que a
		## conversa com a estalajadeira chama — `abrir_estalagem` —, e nao por
		## uma montagem propria.
		##
		## O DESGASTE E SEMEADO AQUI, e isso esta dito em vez de escondido: uma
		## captura do grupo intacto mostraria "O grupo esta inteiro" e nenhuma
		## conta. Os numeros semeados sao os que uma luta de verdade deixaria —
		## a volta de quem termina em 40%, que e 70% de vida e 55% de anima — e
		## o caido, que levanta em 50% e 55%.
		if OS.get_cmdline_user_args().has("--demo-estalagem") and _vila != null:
			await get_tree().process_frame
			var mundo := _loadout.mundo
			if mundo.desgaste.is_empty():
				for quem: String in _loadout.ordem:
					mundo.desgaste[quem] = {"hp": 0.7, "mp": 0.55}
				if not _loadout.ordem.is_empty():
					mundo.desgaste[String(_loadout.ordem[0])] = {"hp": 0.5, "mp": 0.55}
			for n: Variant in Vilas.obter(_vila.id).get("npcs", []):
				if (n as Dictionary).has("estalagem"):
					var figs := _vila.figuras_na_tela()
					var onde: Array = EstalagemPainel.melhor_lugar(figs)
					print("BALCAO %s: %d figuras no quadro -> %s %s, tapando %d"
						% [_vila.id, figs.size(),
							"topo" if int(onde[0]) == BoxContainer.ALIGNMENT_BEGIN else "rodape",
							"esquerda" if int(onde[1]) == BoxContainer.ALIGNMENT_BEGIN
								else ("direita" if int(onde[1]) == BoxContainer.ALIGNMENT_END else "centro"),
							int(onde[2])])
					_vila.abrir_estalagem(n as Dictionary)
					break
		## `--demo-porta` atravessa a primeira porta do povoado, para a captura
		## mostrar o INTERIOR. Entra pelo mesmo `entrar_em` que a soleira chama:
		## um atalho que montasse a sala por fora provaria que a sala existe e
		## nao que se chega nela.
		if OS.get_cmdline_user_args().has("--demo-porta") and _vila != null:
			var portas: Array = Vilas.obter(_vila.id).get("portas", [])
			if not portas.is_empty():
				await get_tree().process_frame
				_vila.entrar_em(String(portas[0]["para"]), Vector2i(portas[0]["cell"]))
		## O giro vem DEPOIS da porta: atravessar uma porta remonta o lugar
		## inteiro, camera incluida, entao um giro pedido antes era desfeito no
		## caminho — e a captura saia na quina inicial fingindo ser a segunda.
		## `--demo-escolha <missao>`: abre a tela de escolha de uma missao para
		## haver captura dela. So em conferencia, e NAO mexe no save - a missao
		## e aberta num estado de campanha de mentira, montado aqui.
		var qual_escolha := Snapshot.arg("--demo-escolha", "")
		if qual_escolha != "" and _vila != null:
			var finta := Campanha.new()
			finta.abertura_vista = true
			finta.abrir_missao(qual_escolha)
			_vila.campanha = finta
			_vila._missao_em_escolha = qual_escolha
			_vila.hud.escolha.abrir(
				FalasDaCampanha.pergunta_da_missao(qual_escolha),
				FalasDaCampanha.opcoes_da_missao(qual_escolha))
		var giros_vila := int(Snapshot.arg("--girar", "0"))
		if giros_vila != 0 and _vila != null and _vila.cam != null:
			_vila.cam.girar_conferencia(TacticsCamera.PASSO_GIRO * float(giros_vila))
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	## `--demo-tela rede` abre a roda de progressao direto, e `--demo-quem <nome>`
	## diz a de quem. Mesmo motivo dos outros atalhos daqui: chegar na roda pelo
	## caminho do jogador sao quatro telas mais um turno de batalha, e captura
	## que custa isso e captura que ninguem repete — que foi como a roda cresceu
	## de dezesseis nos para vinte e um sem ninguem olhar para ela.
	## `--demo-tela ilha` abre o mapa-mundi POR ONDE SE ANDA, e `--demo-onde
	## <regiao>` diz de que praca o grupo parte. E o gancho novo desta rodada,
	## pelo mesmo motivo dos outros: alcancar o mundo pelo caminho do jogador sao
	## tres telas, e captura que custa tres telas ninguem repete.
	if _demo_tela == "ilha":
		## A HUD de combate sai de cena. Ela nao pertence ao mundo — mostra HP,
		## MP e ordem de turno, e no mapa-mundi os tres estao vazios: a primeira
		## captura saiu com duas barras zeradas cruzando o rodape da ilha.
		if hud != null:
			hud.visible = false
		var cena := MundoCena.new()
		cena.name = "MundoCena"
		add_child(cena)
		cena.montar(Snapshot.arg("--demo-onde", "campina_do_sol"),
			UnitFactory.do_personagem(Identidades.nomes()[0], 8))
		if Snapshot.pedido():
			await get_tree().create_timer(
				float(Snapshot.arg("--snap-atraso", "1.2"))).timeout
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "rede":
		var quem_rede := Snapshot.arg("--demo-quem", Identidades.nomes()[0])
		_abrir_rede_de(quem_rede)
		if Snapshot.pedido():
			await get_tree().create_timer(
				float(Snapshot.arg("--snap-atraso", "2.5"))).timeout
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "preparacao":
		prep.abrir(_loadout)
		return
	## O TÍTULO. Ele é a única tela que a conferência não alcança sozinha — ela
	## existe JUSTAMENTE para pular o título (ver a nota logo abaixo) —, e por
	## isso ela não tinha captura nenhuma. Esta porta é só para fotografar: a
	## opção "Opções" entrou nele em 29/10/2026, e tela nova sem captura é tela
	## que ninguém olhou.
	##
	## `--demo-save` manda a tela mostrar o "Continuar": o menu tem três linhas
	## ou quatro conforme exista partida salva, e as duas formas têm de ser
	## conferidas.
	## `--demo-tela abertura`: o prólogo da Umbraluna. Pela mesma razão do
	## título — ele só se alcança escolhendo "Novo jogo" com a campanha não
	## começada, e nenhuma captura chega lá sozinha. Aqui ele abre direto, sem
	## passar pelo save: a conferência não pode marcar a abertura como vista.
	if _demo_tela == "abertura":
		var qual_cena := Snapshot.arg("--cena", FalasDaCampanha.CENA_DA_ABERTURA)
		_contar_em_quadro(qual_cena, Callable(), qual_cena == FalasDaCampanha.CENA_DA_ABERTURA)
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "creditos":
		creditos.abrir()
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "fim-da-demo":
		fim_da_demo.abrir()
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	if _demo_tela == "titulo":
		titulo.abrir(OS.get_cmdline_user_args().has("--demo-save"))
		if Snapshot.pedido():
			Snapshot.capturar_e_sair(self)
		return
	if _modo_conferencia():
		_montar_batalha()
		return
	## O JOGO ABRE NO TÍTULO (03/10/2026).
	##
	## Até aqui ele abria no acampamento, com a interface de combate montada por
	## baixo — `Navegacao` chegava a declarar o `TacticsHUD` como raiz. Quem
	## abria o executável pela primeira vez não via o nome do jogo, não sabia se
	## havia partida salva e não tinha como sair a não ser fechando a janela.
	##
	## Repare que isto fica DEPOIS do `_modo_conferencia()`, e é de propósito: as
	## conferências e as capturas montam esta cena às dezenas, e um título
	## esperando Enter faria todas elas pararem na primeira tela para sempre. É a
	## mesma razão pela qual a demonstração entra direto no combate — não há
	## jogador nesses modos para apertar nada.
	_abrir_titulo()


## Abre o título, perguntando ao disco se há partida salva.
##
## Quem sabe onde o save mora é daqui, e não da tela: ela só recebe sim ou não.
## Uma tela que fosse procurar o arquivo sozinha precisaria saber o caminho
## ativo, que os testes trocam por um descartável — e aí a tela mentiria para o
## jogador em toda execução de suíte.
func _abrir_titulo() -> void:
	titulo.abrir(FileAccess.file_exists(PartyLoadout.caminho_ativo))


## O jogador escolheu no título. `continuar` carrega o save; o contrário começa
## do zero.
##
## COMEÇAR DE NOVO NÃO APAGA O SAVE AQUI. Ele monta a sugestão inicial e segue
## para o acampamento; o arquivo no disco só é sobrescrito quando o jogador
## gravar alguma coisa. Apagar na hora da escolha seria destruir uma partida por
## um clique que ainda não levou a lugar nenhum, e sem perguntar duas vezes.
func _ao_escolher_no_titulo(continuar: bool) -> void:
	if not continuar:
		_loadout = PartyLoadout.sugestao()
	## O prólogo entra ENTRE o título e o acampamento, e só na primeira vez.
	## Quando ele toca, é ele que chama o acampamento ao terminar — senão as
	## duas telas abririam juntas, com o acampamento vivo por baixo do preto e
	## recebendo as teclas que o jogador acha que são da abertura.
	if _tocar_abertura():
		return
	acampamento.abrir(_loadout)


## O prólogo, se for a hora dele. Devolve `true` quando assumiu a tela.
##
## Toca também para quem escolheu CONTINUAR com um save antigo, e isso é de
## propósito: save de antes de 06/11 é de um jogo em que a campanha não existia,
## e quem jogou aquilo nunca viu a abertura. `Campanha.de_dicionario` já trata
## esse save como campanha não começada, e aqui a consequência aparece.
func _tocar_abertura() -> bool:
	if abertura == null or _loadout == null or _loadout.campanha == null:
		return false
	if _loadout.campanha.comecou():
		return false
	## Mesma regra das cenas de vila: conferência não toca, a não ser com
	## `--demo-cena`, que existe para haver captura da abertura.
	if _modo_conferencia() 			and not OS.get_cmdline_user_args().has("--demo-cena"):
		return false
	## Três quadros em fila: que mundo é este, o prólogo da cliente (que termina
	## no nome do jogo) e quem é o Lucca. Esc pula um quadro, e não os três.
	return _contar_em_quadro("cin00_mundo", func() -> void:
		_contar_em_quadro(FalasDaCampanha.CENA_DA_ABERTURA, func() -> void:
			_contar_em_quadro("cin00_lucca", _comecar_no_porto), true))


## O prólogo acabou — por ter chegado ao fim ou por ter sido pulado. As duas
## saídas marcam igual: quem pulou VIU a abertura e decidiu não assistir, e
## fazê-la voltar na próxima partida seria cobrar duas vezes pela mesma decisão.
## Uma cena em tela cheia, com pintura atrás, e o que vem depois dela.
func _contar_em_quadro(cena: String, depois: Callable, com_cartaz := false) -> bool:
	if abertura == null:
		return false
	_depois_da_cena = depois
	return abertura.abrir(FalasDaCampanha.conversa(cena), cena, com_cartaz)


func _ao_fim_da_abertura() -> void:
	var depois := _depois_da_cena
	_depois_da_cena = Callable()
	if depois.is_valid():
		depois.call()


func _comecar_no_porto() -> void:
	if _loadout != null and _loadout.campanha != null:
		_loadout.campanha.abertura_vista = true
		_loadout.campanha.ver_cena(FalasDaCampanha.CENA_DA_ABERTURA)
		if not _modo_conferencia():
			_loadout.salvar()
	## DEPOIS DA ABERTURA O JOGO COMEÇA NO PORTO, e não no acampamento.
	##
	## Decisão da cliente em 10/11/2026, depois de testar: *"não pode começar na
	## batalha simplesmente"*. O caminho era abertura -> acampamento ->
	## preparação -> batalha, e o jogador caía numa luta sem ter visto o mundo.
	##
	## Porto das Velas é onde a carta chega — é a cena `cin01_docas` do próprio
	## pacote, que toca sozinha na primeira chegada. O acampamento continua a
	## existir e a ser alcançável; deixou é de ser a primeira coisa.
	_ao_escolher_vila(GatilhosDaCampanha.LUGAR_DAS_DOCAS)


## --- Pausa e opções (29/10/2026) ---

## O jogador pediu "SALVAR" na pausa (item 3.5 da lista do beta, 10/11/2026).
##
## Até aqui o jogo gravava em quatro momentos — vitória, troca de arma, compra
## e tela de progressão — e **nenhum era "quando você quer"**. Quem andasse pelo
## mapa-múndi e fechasse o jogo não tinha como pedir a gravação.
##
## A resposta vai para a TELA, e os três casos são diferentes de propósito:
## gravou, não havia partida, ou o disco recusou. "Gravado" dito sem olhar o
## resultado seria a mesma mentira tranquilizadora que a guarda do `.bat`
## dizia quando nunca disparava.
func _ao_pedir_para_salvar() -> void:
	if _loadout == null:
		pausa.dizer("Não há partida para gravar.", false)
		return
	var erro := _loadout.salvar()
	if erro == OK:
		pausa.dizer("Partida gravada.")
	else:
		pausa.dizer("O disco recusou a gravação (erro %d)." % erro, false)

## O jogador pediu pausa (tecla da pausa, ou o Esc onde não havia nada para
## cancelar). Recusa calada em três casos, e os três são deliberados:
##
## - no TÍTULO, porque lá "Sair" e "Opções" já estão na tela e pausar uma tela
##   que não é jogo não quer dizer nada;
## - com a pausa ou as opções JÁ abertas, para a tecla não empilhar tela sobre
##   tela;
## - em conferência e demonstração, porque captura e roteiro automático não
##   podem parar no meio — um F10 perdido numa gravação invalidaria a tira.
func _pedir_pausa() -> void:
	if pausa == null or opcoes == null:
		return
	if _modo_conferencia() or _demonstracao:
		return
	if titulo != null and titulo.aberto():
		return
	if pausa.aberto() or opcoes.aberto():
		return
	pausa.abrir()


func _ao_continuar_da_pausa() -> void:
	pass


func _ao_abrir_opcoes_da_pausa() -> void:
	_opcoes_de = "pausa"
	opcoes.abrir()


func _ao_abrir_opcoes_do_titulo() -> void:
	## O título NÃO se fecha: ele fica por baixo (camada 70 contra 90) e a arte
	## continua na tela. Tela de opções sobre fundo preto, vindo de uma tela com
	## pintura, lê como se o jogo tivesse recomeçado.
	_opcoes_de = "titulo"
	opcoes.abrir()


func _ao_fechar_opcoes() -> void:
	if _opcoes_de == "pausa" and pausa != null:
		pausa.reabrir()
	_opcoes_de = ""


## Grava a partida, se houver partida. Chamado ao sair do mapa-múndi, ao voltar
## ao título e ao sair do jogo.
##
## Em conferência e demonstração não grava: o `caminho_ativo` já é um arquivo
## descartável nesses modos, mas gravar ali escreveria o estado de uma captura
## como se fosse jogo — e a próxima captura começaria de onde a outra parou.
func _gravar_partida() -> void:
	if _loadout == null or _modo_conferencia() or _demonstracao:
		return
	_loadout.salvar()


## Volta ao título REMONTANDO A CENA.
##
## Desmontar na mão uma batalha em andamento significa liberar nós que uma
## corrotina ainda vai acordar e procurar — e metade das animações deste jogo
## são `await`. Remontar a cena resolve isso pela raiz: nada do estado antigo
## sobrevive, e `_ready` abre o título de novo porque é o que ele faz sem
## bandeira de conferência.
##
## Despausa ANTES. Cena nova nascida com a árvore pausada é um jogo que abre e
## não responde, e o jogador não tem como saber que o problema foi o caminho de
## volta ao título.
##
## As opções e as teclas atravessam a remontagem: elas moram em autoload.
func _ao_voltar_ao_titulo() -> void:
	_gravar_partida()
	if pausa != null:
		pausa.esconder()
	get_tree().paused = false
	get_tree().reload_current_scene.call_deferred()


func _ao_sair_do_jogo() -> void:
	_gravar_partida()
	get_tree().paused = false
	get_tree().quit()


func _ao_confirmar_preparacao() -> void:
	prep.fechar()
	_montar_batalha()


## O ENCONTRO AUTORAL DE VAELTHAR, e só dele.
##
## Estes cinco eram o `return` final de `_grupo_inimigo()` e, por isso, eram o
## grupo de **toda batalha fora de masmorra, em toda região e em todo trecho** —
## porque nada enchia `_grupo_do_encontro` fora das cinco masmorras. Uma luta
## escrita à mão para um campo servia de padrão universal.
##
## **Uma constante que faz dois trabalhos não pode ser conferida para nenhum dos
## dois** (10/10/2026): não dava para cobrar "o encontro de Vaelthar é este" sem
## cobrar "toda região sorteia estes cinco", e a segunda era um defeito
## disfarçado de padrão. Agora é uma coisa só.
const ENCONTRO_DE_VAELTHAR := [
	"Eco_Comum", "Eco_Elite", "Guardiao_de_Pedra_Comum",
	"Trapaceiro_Comum", "Eco_Comum",
]

## Quantos bichos o sorteio de região monta. Cinco porque era quantos o encontro
## autoral tinha: trocar identidade e tamanho do grupo no mesmo passo mudaria o
## ritmo junto com o elenco, e nenhuma medida saberia a qual dos dois responder.
const BICHOS_POR_ENCONTRO := 5


## SORTEIO SEM REPOSIÇÃO.
##
## A primeira versão desta ligação fazia `lista.pick_random()` cinco vezes, que é
## **com** reposição. Medido em vinte mil sorteios por região: com lista de 6
## fichas, **91% das batalhas saíam com pelo menos um repetido e 21% com três ou
## mais idênticos**, média de 3,6 distintos em 5. Ou seja devolvia a queixa do
## cliente **exatamente onde o bestiário é mais escasso**, e cinco Ecos iguais
## saídos da fonte nova são indistinguíveis do quinteto velho para quem joga.
##
## O saco esvazia antes de ser refeito: enquanto a lista der, ninguém repete.
## Repetição só acontece com lista menor que o grupo, e aí é inevitável e mínima.
##
## É `static` de propósito. Até 11/10/2026 **nenhuma das 687 cobranças passava
## por `_grupo_inimigo()`**, e foi por isso que uma ligação que travava o jogo na
## primeira batalha atravessou duas suítes verdes — caminho novo não tem cobrança
## por construção, ele é novo. Estática, ela é cobrável sem montar a cena.
static func sortear(lista: Array, quantos: int) -> Array[String]:
	var saida: Array[String] = []
	if lista.is_empty() or quantos <= 0:
		return saida
	var saco: Array = []
	while saida.size() < quantos:
		if saco.is_empty():
			saco = lista.duplicate()
			saco.shuffle()
		saida.append(String(saco.pop_back()))
	return saida


## O grupo inimigo da batalha.
##
## Fora de masmorra o grupo é SORTEADO da lista da região (`Povoamento`), que dá
## de 6 a 20 fichas conforme o lugar. A ordem: o grupo que o bicho da masmorra
## trouxe manda em tudo; depois os argumentos de conferência; depois o sorteio da
## região; e o encontro autoral só quando não há região — que é o campo dele.
##
## A REGIÃO SAI DO PROGRESSO, e não de tela nenhuma: `_loadout.mundo.regiao`, o
## mesmo campo que o `MundoScreen` escreve antes de emitir `entrar_no_campo`
## (`MundoScreen:394-395`). A primeira versão perguntou ao nó `mapa_mundi` e
## **travou o jogo na primeira batalha**: `mapa_mundi` é um `MundoScreen`
## (CanvasLayer, tela) e `regiao_atual()` vive no `MundoCena` (o mundo 3D). São
## dois mapas-múndi de nome parecido e já relataram errado antes. Progresso não é
## tela, então ler dele tira a pergunta "qual dos dois" do caminho inteiro.
##
## O encontro autoral traz três famílias das oito, e as outras cinco nunca
## apareciam em jogo — nem para conferir desenho, nem para conferir habilidade.
## Dois argumentos de linha de comando resolvem isso sem mexer no encontro:
##
##   --familia "Feras da Mare"   monta os três postos daquela família
##   --bicho Colosso_Ancestral    monta cinco cópias de um bicho só
##
## São ferramenta de conferência, e por isso reclamam alto quando o nome não
## casa: argumento digitado errado que cai calado no padrão faz a pessoa
## olhar a captura achando que está vendo outra coisa.
func _grupo_inimigo() -> Array[TacticalUnit]:
	## O grupo do ENCONTRO manda em tudo, e e consumido de uma vez: ele veio do
	## bicho em que o jogador encostou, e usa-lo duas vezes faria a batalha
	## seguinte, escolhida no mapa, repetir os bichos da masmorra.
	if not _grupo_do_encontro.is_empty():
		var doencontro := UnitFactory.carregar_inimigos(_grupo_do_encontro)
		_grupo_do_encontro.clear()
		if not doencontro.is_empty():
			return doencontro
	var familia := Snapshot.arg("--familia", "")
	var bicho := Snapshot.arg("--bicho", "")
	if bicho != "":
		var muitos := UnitFactory.carregar_inimigos(
			[bicho, bicho, bicho, bicho, bicho])
		if muitos.is_empty():
			push_warning("--bicho %s não existe; usando o grupo padrão." % bicho)
		else:
			return muitos
	if familia != "":
		var ids := UnitFactory.ids_da_familia(familia)
		if ids.is_empty():
			push_warning("--familia %s não casa com nenhum .tres." % familia)
		else:
			return UnitFactory.carregar_inimigos(ids)
	## `--demo-onde <regiao>` tambem manda aqui, e nao so na tela da ilha. Sem
	## isto a prova do sorteio so rodaria na regiao que o save guarda — que e o
	## comeco do jogo, lista de 20 fichas, o caso CONFORTAVEL. Prova boa roda no
	## caso difícil: a regiao de lista curta, onde a repeticao apareceria se o
	## sorteio sem reposicao nao tivesse pegado.
	var regiao: String = Snapshot.arg("--demo-onde", "")
	var de_onde := "--demo-onde"
	if regiao == "" and _loadout != null and _loadout.mundo != null:
		regiao = String(_loadout.mundo.regiao)
		de_onde = "progresso"
	## A DEMO DIZ QUAL RAMO PEGOU, SEMPRE — inclusive quando cai no autoral.
	##
	## A primeira prova desta ligação imprimiu NADA e eu quase li o silêncio como
	## sucesso: sem região, a função caía no encontro autoral calada, e o log
	## ficava igual ao de uma ligação funcionando. Ramo que não se anuncia é a
	## mesma família do `continue` que pulava região seca — o instrumento não
	## olhou e passou por verde.
	if _demo_auto and regiao == "":
		print("[grupo inimigo] SEM REGIAO (loadout %s, mundo %s) — encontro autoral de Vaelthar" % [
			"nulo" if _loadout == null else "ok",
			"nulo" if _loadout == null or _loadout.mundo == null else "ok"])
	if regiao != "":
		var lista: Array = Povoamento.lista_de(regiao)
		if lista.is_empty():
			## GRITA, e nao cai calado no autoral. Regiao declarada sem lista e
			## defeito de povoamento, e o jogador veria uma luta plausivel em vez
			## de um erro — que e como defeito atravessa meses de suite verde.
			push_error("Povoamento: regiao '%s' sem bicho de onde sortear; caindo no encontro de Vaelthar." % regiao)
		else:
			var sorteados := sortear(lista, BICHOS_POR_ENCONTRO)
			## Imprime SO na demo: uma linha por batalha no jogo publicado seria
			## ruido, e sem ela quem confere nao tem o que olhar no log.
			if _demo_auto:
				print("[grupo inimigo] regiao %s (por %s), lista de %d, sorteados: %s" % [
					regiao, de_onde, lista.size(), ", ".join(sorteados)])
			return UnitFactory.carregar_inimigos(sorteados)

	return UnitFactory.carregar_inimigos(ENCONTRO_DE_VAELTHAR)


## Uma unidade entrou no tabuleiro com a batalha em curso.
##
## Quem sai tem o sprite liberado; quem entra ganha um sprite novo e a
## animação de entrada, que dura 0,80 s e começa por 0,18 s de sombra
## sozinha. O desenho do corpo é gerado nesse intervalo — medido em 25 ms,
## cabe folgado — e por isso a entrada não engasga.
##
## `saiu` vem nulo quando ninguém saiu: é a entrada de emergência, quando o
## tabuleiro esvaziou e o banco não.
func _ao_substituir(saiu: TacticalUnit, entrou: TacticalUnit) -> void:
	if saiu != null and _sprites.has(saiu):
		var velho: UnitSprite3D = _sprites[saiu]
		_sprites.erase(saiu)
		velho.queue_free()
	if entrou == null or _sprites.has(entrou):
		return
	var s := UnitSprite3D.new()
	_mundo.add_child(s)
	## A câmera vai junto: é dela que sai a quina de onde o campo é visto, e o
	## desenho da unidade precisa dela para ficar ancorado ao chão quando o
	## jogador gira. Sem isto o reforço entraria em campo desenhado pela quina
	## inicial enquanto todo o resto já estava girado.
	s.camera = cam
	s.montar(entrou, terreno)
	_sprites[entrou] = s
	s.entrar()
	hud.avisar("%s entra em campo." % entrou.unit_name,
		Color(0.72, 0.92, 0.78))


## O nome do campo em cartaz. Um lugar só de onde todo anúncio o lê.
func _nome_do_campo() -> String:
	var m := TerrainMaps.ativo()
	return String(m.get("nome", "Campo de batalha"))


func _montar_batalha() -> void:
	var party := UnitFactory.party_do_loadout(_loadout)
	## O banco: quem está no elenco e não entrou no tabuleiro. Entra na
	## batalha como reserva chamável, não como unidade em campo.
	var reservas: Array[TacticalUnit] = []
	for nome in _loadout.banco():
		reservas.append(_loadout.unidade(nome))
	var inimigos := _grupo_inimigo()

	batalha = TacticsBattle.new()
	## A bolsa leva o que foi comprado nas lojas das vilas (ver `Lojas`).
	batalha.inventario = _loadout.mundo.bolsa_de_batalha()
	## O campo da batalha. Enquanto não houver roteiro escolhendo, o padrão
	## é Vaelthar e `-- --mapa <id>` troca pela linha de comando — é assim
	## que cada cenário é capturado sem editar a cena.
	## O campo escolhido no mapa-mundi manda; sem escolha, vale o padrao e a
	## linha de comando. A ordem importa: se `id_escolhido` viesse primeiro,
	## `-- --mapa` calaria o clique do jogador, e o argumento de captura passaria
	## a mandar no jogo de quem esta jogando.
	var campo := _mapa_id if _mapa_id != "" else TerrainMaps.id_escolhido("vaelthar")
	batalha.iniciar(campo, party, inimigos, reservas)

	terreno.construir(batalha.grid)
	if _env != null:
		terreno.aplicar_ambiente(_env)
	overlay.montar(terreno)
	## Os bonecos da luta ANTERIOR saem aqui. O terreno se refaz sozinho e eles
	## não: ficavam de pé no campo novo, sem unidade nenhuma por trás.
	for velho: Node in _mundo.get_children():
		if velho is UnitSprite3D:
			velho.queue_free()
	_sprites.clear()
	cam.montar(_mundo.get_camera_3d(), terreno)
	## A distância que o jogador escolheu na batalha passada vale nesta também.
	cam.lembrar_zoom()

	for u in batalha.aliados + batalha.inimigos:
		var s := UnitSprite3D.new()
		_mundo.add_child(s)
		## Ver `_ao_substituir`: a vista desenhada é relativa à quina da câmera.
		s.camera = cam
		s.montar(u, terreno)
		_sprites[u] = s

	batalha.turno_iniciou.connect(_ao_turno_iniciar)
	batalha.unidade_caiu.connect(_ao_cair)
	batalha.aviso.connect(func(t): hud.avisar(t, Color(0.85, 0.92, 1.0)))
	batalha.batalha_terminou.connect(_ao_fim)
	batalha.substituicao_feita.connect(_ao_substituir)
	batalha.exp_ganho.connect(_ao_exp)

	cam.plano_geral()
	_atualizar_candidatos_camera()
	## O nome sai do mapa, e não de uma string escrita aqui: com seis
	## campos, o jogo anunciava "Ruínas de Vaelthar" dentro de uma floresta.
	hud.anunciar_turno(_nome_do_campo())
	## Um respiro antes de entregar o controle: a primeira coisa que o jogador
	## vê é o campo, não um menu.
	await get_tree().create_timer(1.6).timeout
	_ao_turno_iniciar(batalha.atual)


## --- Turnos ---

func _ao_turno_iniciar(u: TacticalUnit) -> void:
	if u == null or batalha.terminou():
		return
	for outro in _sprites.keys():
		## A SETA do herói da vez também é interface, e com `--sem-hud` ela sai.
		##
		## Não estava na lista de quem pediu a bandeira — a lista era HUD,
		## letreiro e grade azul —, mas a primeira captura limpa a mostrou
		## sozinha sobre o campo, branca e saturada. Numa medição de cor de cena
		## isso é exatamente o pior tipo de sujeira: um pixel claríssimo que
		## mexe no brilho e na saturação medidos, que são duas das réguas de
		## parada da especificação da luz.
		##
		## Aqui e não no `_esconder_interface`: a seta é religada a cada turno,
		## então apagá-la uma vez duraria até a vez seguinte.
		_sprites[outro].marcar_ativo(outro == u and not _sem_hud)
	## A guarda cai no começo do PRÓPRIO turno: `moved` acaba de ser zerado,
	## então quem estava valendo mais por não ter andado não está mais. Largar
	## a postura aqui, e não no fim do turno anterior, é o que faz a guarda
	## durar exatamente o tempo em que ela vale alguma coisa.
	if _sprites.has(u):
		(_sprites[u] as UnitSprite3D).defender(false)

	_origem_turno = u.cell
	_facing_turno = u.facing
	hud.mostrar_unidade(u)
	_atualizar_candidatos_camera()

	if _demo_ocioso:
		## Ninguem age: e exatamente o cenario de "deixei o jogo aberto e sai".
		_estado = Estado.MOVER
		overlay.pintar("movimento", batalha.tiles_de_movimento())
		overlay.mostrar_cursor(true)
		overlay.mover_cursor(u.cell)
		return

	## Conferência do passo de escolher a direção: aguarda de cara, para cair
	## direto na pergunta que fecha o turno.
	if u.is_ally and _demo_tela == "encarar":
		cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
		## `--girar N` dá N quartos de volta antes da foto. É assim que se PROVA em
		## imagem que girar a câmera não vira ninguém: a mesma cena, dois ângulos,
		## os mesmos bonecos no mesmo desenho.
		##
		## O passo aqui acompanha o do jogo — se o jogo gira noventa graus, a
		## prova tem de girar noventa também, ou ela prova outra coisa.
		var giros := int(Snapshot.arg("--girar", "0"))
		cam.girar_conferencia(TacticsCamera.PASSO_GIRO * float(giros))
		batalha.aguardar()
		_encerrar_turno()
		return

	## Conferência da prévia: cursor em cima de um inimigo, durante o meu
	## turno. É a única captura que mostra as três informações juntas — o meu
	## azul, o passo dele e a ameaça dele.
	if u.is_ally and _demo_tela == "previa":
		_entrar_mover()
		var perto: TacticalUnit = null
		var menor := 999
		for e2: TacticalUnit in batalha.inimigos:
			var d := absi(e2.cell.x - u.cell.x) + absi(e2.cell.y - u.cell.y)
			if e2.is_alive() and d < menor:
				menor = d
				perto = e2
		if perto != null:
			_cursor = perto.cell
			overlay.mover_cursor(_cursor)
			hud.mostrar_unidade(perto)
			_previa_de_alcance()
			print("[previa] %s anda %d, alcanca %d; %s anda %d" % [
				perto.unit_name, perto.move_range, perto.attack_range,
				u.unit_name, u.move_range])
		cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
		cam.aproximar(0.7)
		return

	## Conferência do alcance da magia AINDA NO MENU, antes de mirar.
	if u.is_ally and _demo_tela == "previa_magia":
		u = batalha.atual
		cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
		u.moved = true
		batalha.fase = TacticsBattle.Fase.MENU
		_entrar_menu()
		## Desce até parar numa habilidade de verdade. Contar linhas não
		## funciona: "Atacar" some da seleção quando não há inimigo colado,
		## e aí o passo fixo cai no item errado.
		for _t in range(8):
			if String(hud.item_selecionado()).begins_with("hab_"):
				break
			hud.mover_selecao(1)
		_ao_navegar_menu(String(hud.item_selecionado()))
		var ls := batalha.habilidades_de(u)
		if not ls.is_empty():
			print("[previa] %s: %s alcanca %d..%d, area %s %d" % [
				u.unit_name, ls[0].nome, ls[0].alcance_min, ls[0].alcance_max,
				ls[0].forma, ls[0].tamanho])
		return

	if u.is_ally and _demo_invocacao != "":
		_forcar_invocacao(u)
		return

	if u.is_ally and _demo_magia:
		_forcar_magia(u)
		return

	if u.is_ally and (_demo_menu or _demo_tela != ""):
		cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
		u.moved = true
		batalha.fase = TacticsBattle.Fase.MENU
		_entrar_menu()
		match _demo_tela:
			"itens":
				_abrir_menu_itens()
				hud.mover_selecao(1)
			"status":
				hud.abrir_status(u, batalha)
			"troca":
				## Prova da troca pelo caminho REAL: banco de verdade, montado a
				## partir do elenco, e não o banco falso que a interface usou
				## enquanto a mecânica não existia. Se um dia divergirem, é aqui
				## que aparece.
				u.moved = false
				u.acted = false
				batalha.fase = TacticsBattle.Fase.MOVER
				hud.abrir_troca(u, candidatos_para_troca(u), custo_da_troca(u))
				print("[troca] %d no banco, custo: %s" % [
					candidatos_para_troca(u).size(), custo_da_troca(u)])
			"troca_feita":
				## O caminho inteiro, ponta a ponta: menu -> painel -> mecânica ->
				## sprite novo em campo. É a única prova de que as três peças, cada
				## uma escrita por uma frente diferente, se encaixam de verdade.
				u.moved = false
				u.acted = false
				batalha.fase = TacticsBattle.Fase.MOVER
				var lista := candidatos_para_troca(u)
				if lista.is_empty():
					push_warning("banco vazio; nada a trocar")
					return
				var quem := String(lista[0]['nome'])
				var casa := u.cell
				_ao_confirmar_troca(quem)
				await get_tree().create_timer(0.55).timeout
				print("[troca] %s saiu, %s entrou na casa %s (ocupante agora: %s)" % [
					u.unit_name, quem, str(casa),
					batalha.grid.ocupante(casa).unit_name])
			"bicho":
				## Câmera EM CIMA do grupo inimigo, e não do meu.
				##
				## Sem isto, cinco das oito famílias nunca são vistas em jogo:
				## a captura padrão enquadra o lado do jogador e os bichos
				## ficam fora da tela, do outro lado do mapa. Serve com
				## `--familia` ou `--bicho` para conferir desenho de criatura
				## com terreno, luz e câmera de verdade — a folha de contato
				## mostra o sprite ampliado sobre fundo liso, e isso perdoa
				## quase tudo.
				var vivos_ini := batalha.vivos(batalha.inimigos)
				if not vivos_ini.is_empty():
					var meio := Vector2i.ZERO
					for e3: TacticalUnit in vivos_ini:
						meio += e3.cell
					meio /= vivos_ini.size()
					for e3: TacticalUnit in vivos_ini:
						var sp2: UnitSprite3D = _sprites.get(e3, null)
						if sp2 != null:
							sp2.definir_pose("parado", 30.0)
					cam.focar_unidade(terreno.topo(meio))
					cam.aproximar(0.75)
					hud.mostrar_unidade(vivos_ini[0])
					print("[bicho] %d em campo, familia %s" % [
						vivos_ini.size(), vivos_ini[0].palette_key])
			"mira":
				## Para na MIRA de uma habilidade de area, que e o unico estado
				## em que o contorno branco da mira e a etiqueta de acao existem
				## ao mesmo tempo — e portanto o unico quadro em que da para
				## conferir os dois contra o video de referencia.
				##
				## Escolhe a primeira habilidade que TEM area. Sem esse filtro a
				## captura caia numa habilidade de alvo unico e saia sem contorno
				## nenhum, e a conferencia dava "nao mudou nada" com a mudanca
				## inteira no lugar.
				## Procura em TODO MUNDO em campo — meu lado e o do bicho — e
				## fica com a MAIOR area, nao com a primeira.
				##
				## Duas licoes, cada uma de um tropeco. Olhar so quem joga o
				## turno: quem calhou de comecar nao tinha magia de area nenhuma,
				## e a captura saiu com o menu aberto fingindo que nada mudara.
				## Ficar com a primeira: a primeira e quase sempre a menor, e
				## contorno num tile so nao responde a pergunta que esta captura
				## existe para responder, que e se o contorno branco AGUENTA um
				## anel grande. A sessao do bestiario avisou que agora ha losango
				## de tamanho dois — treze tiles, contra cinco do maior de antes.
				##
				## `--demo-hab <nome>` manda por cima, para conferir uma forma
				## nomeada sem depender de quem entrou na partida.
				var pedida := Snapshot.arg("--demo-hab", "")
				var com_area: TacticalSkill = null
				var maior := -1
				for quem: TacticalUnit in batalha.aliados + batalha.inimigos:
					for h: TacticalSkill in quem.skills:
						if not h.area_ativa():
							continue
						if pedida != "":
							if h.nome == pedida:
								com_area = h
						else:
							var q := GridPathfinder.area(batalha.grid, u.cell,
								h.forma, h.tamanho).size()
							if q > maior:
								maior = q
								com_area = h
				## Se ninguem em campo tiver a habilidade PEDIDA, monta ela do
				## catalogo. Ver `CatalogoDeHabilidades` — a lista de tabelas
				## ficava aqui, e ficava INCOMPLETA.
				if com_area == null and pedida != "":
					com_area = CatalogoDeHabilidades.por_nome(pedida)
				if com_area == null:
					push_warning("nenhuma habilidade de area em campo%s" % (
						" nem no catalogo com o nome '%s'" % pedida if pedida != "" else ""))
					return
				_entrar_mira(com_area)
				print("[mira] %s mirando %s (%s %d, %d tiles)" % [
					u.unit_name, com_area.nome, com_area.forma, com_area.tamanho,
					GridPathfinder.area(batalha.grid, _cursor,
						com_area.forma, com_area.tamanho).size()])
			"rede":
				_abrir_rede()
			"poses":
				## Põe cada aliado numa pose diferente e trava todas. É o único jeito
				## de conferir a arte de andar, atacar, conjurar e apanhar em TAMANHO
				## REAL dentro do cenário — na folha de contato os sprites saem
				## ampliados e sobre fundo liso, que perdoa quase tudo.
				var quais := ["parado", "andar_a", "ataque", "magia", "dano"]
				for i in range(batalha.aliados.size()):
					var a2: TacticalUnit = batalha.aliados[i]
					var sp: UnitSprite3D = _sprites.get(a2, null)
					if sp != null:
						sp.definir_pose(quais[i % quais.size()], 30.0)
				## Câmera em cima do grupo, e não no plano geral: no plano geral a
				## party some no canto e a conferência de arte não serve para nada.
				cam.focar_unidade(terreno.topo(batalha.aliados[0].cell))
				cam.aproximar(0.62)
				## Um quarto de volta, para tirar a party de costas. Encarando o
				## inimigo, ela fica de costas para quem joga, e de costas não dá para
				## julgar rosto, cinto nem fivela.
				##
				## Noventa graus, que é o que este atalho sempre fez — o texto antigo
				## dizia "meia volta" e a conta era de um quarto. O ângulo da folha
				## fica como estava; o que muda é a frase passar a descrevê-lo.
				cam.girar_conferencia(90.0)
				hud.fechar_menu()
				hud.esconder_descricao()
			"escala":
				## O plano geral SEM menu nenhum. E a captura que responde a
				## pergunta que mais importa nesta direcao de arte: o personagem
				## e menor que o cenario? Com HUD por cima nao da para julgar.
				cam.plano_geral()
				## Meia volta: no enquadramento inicial a party fica atrás da faixa de
				## HUD, e a captura de escala precisa dos dois times visíveis.
				cam.girar_conferencia(180.0)
				hud.fechar_menu()
				hud.esconder_descricao()
			"vizinho":
				## Aliado e inimigo lado a lado, de perto. E onde se compara o
				## tamanho dos dois times e se ve se o sprite encosta no tile.
				var perto: TacticalUnit = null
				var menor := 999
				for a2: TacticalUnit in batalha.aliados:
					for e2: TacticalUnit in batalha.inimigos:
						var d := absi(a2.cell.x - e2.cell.x) + absi(a2.cell.y - e2.cell.y)
						if d < menor:
							menor = d
							perto = a2
				if perto != null:
					cam.focar_unidade(terreno.topo(perto.cell))
					cam.aproximar(0.5)
				hud.fechar_menu()
				hud.esconder_descricao()
			"derrota":
				## A queda, que é a única pose que some sozinha depois de rodar.
				for i in range(batalha.aliados.size()):
					var a3: TacticalUnit = batalha.aliados[i]
					var sp2: UnitSprite3D = _sprites.get(a3, null)
					if sp2 != null and i % 2 == 0:
						sp2.definir_pose("dano", 30.0)
				cam.plano_geral()
			"rede_consulta":
				## Prova por linha de comando que a rede aberta DENTRO da batalha não
				## gasta BP. O número antes e depois tem de ser o mesmo; se um dia
				## alguém tirar a guarda, esta captura denuncia na hora.
				var quem := batalha.atual.unit_name
				var pc := _loadout.progresso_de(quem)
				var bp_antes := pc.pontos()
				var nos_antes := pc.adquiridos.size()
				_abrir_rede()
				var g_consulta := ProgressionGraph.obter(quem)
				for id in g_consulta.ordem:
					if g_consulta.pode_adquirir(id, pc.adquiridos, pc.pontos()):
						rede._sel = id
						break
				rede._tentar_adquirir()
				rede._confirmar_modal()
				print("[consulta] %s: BP %d -> %d, nós %d -> %d (tem de ser igual)" % [
					quem, bp_antes, pc.pontos(), nos_antes, pc.adquiridos.size()])
			"rede_confirma":
				## A caixa de confirmação de compra, que agora aparece em toda
				## compra e precisa mostrar preço E efeito.
				_abrir_rede(false)
				## Escolhe um nó que REALMENTE dá para comprar. Navegar às cegas caía
				## num nó bloqueado e a captura saía sem a caixa que ela existe para
				## mostrar.
				var pr := _loadout.progresso_de(batalha.atual.unit_name)
				var g_confirma := ProgressionGraph.obter(batalha.atual.unit_name)
				for id in g_confirma.ordem:
					if g_confirma.pode_adquirir(id, pr.adquiridos, pr.pontos()):
						rede._sel = id
						rede._atualizar()
						break
				rede._tentar_adquirir()
			"rede_andada":
				## Anda alguns nós e compra um, para a captura mostrar a rede
				## com trilha percorrida em vez de recém-aberta.
				_abrir_rede(false)
				for i in range(3):
					rede._navegar(Vector2(0.4, -1.0))
					rede._tentar_adquirir()
					## Toda compra passa por confirmação agora; sem este
					## Enter a demo pararia na primeira caixa.
					rede._confirmar_modal()
			_:
				hud.mover_selecao(1)
		return

	if u.is_ally and not _demo_auto:
		hud.anunciar_turno("Turno de %s" % u.unit_name, Color(0.78, 0.92, 1.0))
		cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
		_entrar_mover()
	else:
		hud.anunciar_turno("%s age" % u.unit_name, Color(1.0, 0.76, 0.72))
		_turno_ia(u)


func _entrar_mover() -> void:
	_estado = Estado.MOVER
	overlay.limpar_tudo()
	overlay.pintar("movimento", batalha.tiles_de_movimento())
	_cursor = batalha.atual.cell
	## Sem cursor: quem anda é o próprio herói, pelas setas (`andar_para`).
	overlay.mostrar_cursor(false)
	overlay.mover_cursor(_cursor)
	hud.mostrar_unidade(batalha.atual)
	hud.definir_dica(DICA_ANDAR)


## --- Substituição em campo ---------------------------------------------------
##
## Estas três são o contrato com a tela de troca (`TrocaEmCampo`). A tela não
## sabe nada de batalha: ela recebe uma lista pronta, mostra, e devolve um
## nome. Toda regra vive aqui.

## Quem está no banco e pode entrar no lugar de `sai`.
##
## Quem NÃO pode entrar continua na lista, apagado e com o motivo escrito.
## Sumir com a pessoa faria o jogador achar que a perdeu — e a diferença
## entre "morreu" e "está aqui, mas não agora" é exatamente o que ele precisa
## saber para decidir.
func candidatos_para_troca(sai: TacticalUnit) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	if batalha == null or sai == null:
		return saida
	for u: TacticalUnit in batalha.banco:
		var nome := u.unit_name
		var vivo := u.is_alive()
		saida.append({
			"nome": nome,
			## A unidade vai INTEIRA, já montada com o slot ativo dela. Todo
			## número da tela sai daqui, e por isso nenhum número é digitado
			## duas vezes — ficha e campo não podem discordar.
			"unidade": u,
			"bp_parado": _loadout.progresso_de(nome).pontos(),
			"disponivel": vivo,
			"motivo": "" if vivo else "Caiu nesta batalha.",
		})
	return saida


## A frase do preço, pronta para a tela. O preço é o turno inteiro de quem
## sai, e quem entra chega esgotado — sem isso a troca seria a jogada óbvia
## de todo turno em vez de uma decisão.
func custo_da_troca(sai: TacticalUnit) -> String:
	if sai == null:
		return ""
	return "Custa o turno de %s." % sai.unit_name


## Por que a troca está fechada agora. Menu cinza e mudo é o jeito mais
## rápido de fazer o jogador achar que o jogo travou.
func _motivo_sem_troca(u: TacticalUnit) -> String:
	if batalha == null or u == null:
		return ""
	if u.andou or u.acted:
		return "só antes de andar"
	if batalha.candidatos_de_troca().is_empty():
		return "banco vazio"
	return ""


func executar_troca(sai: TacticalUnit, entra: String) -> bool:
	if batalha == null or sai == null:
		return false
	for u: TacticalUnit in batalha.banco:
		if u.unit_name == entra:
			return batalha.substituir(u)
	return false


func _ao_confirmar_troca(nome: String) -> void:
	var sai := batalha.atual
	hud.fechar_troca()
	if not executar_troca(sai, nome):
		hud.avisar("%s não pode entrar agora." % nome, Color(1.0, 0.72, 0.62))
		_entrar_menu()
		return
	## A troca NÃO consome o turno (ADR-005; pedido do cliente de novo em
	## 13/09/2026: "não quero mais que quando eu trocar de herói no meio da
	## batalha ele perca o turno").
	##
	## A batalha já estava certa desde 11/09 — `substituir` chama
	## `iniciar_turno` em quem entra e deixa a fase em MOVER. Quem ainda cobrava o
	## pedágio era ESTA função: esperava a entrada e chamava `_encerrar_turno()`,
	## que perguntava a direção e passava a vez de quem acabou de chegar.
	##
	## Agora a espera é só pela animação de entrada, com a cena parada para
	## nenhuma tecla cair no meio dela, e depois quem entrou começa o turno pelo
	## mesmo caminho de quem recebe a vez pela fila.
	_estado = Estado.ESPERA
	await get_tree().create_timer(0.9).timeout
	if batalha.atual != null and not batalha.terminou():
		_ao_turno_iniciar(batalha.atual)


func _ao_cancelar_troca() -> void:
	## Cancelar não custa nada: o jogador volta ao menu com o turno intacto.
	_entrar_menu()


func _entrar_menu() -> void:
	_estado = Estado.MENU
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.definir_dica(DICA_PADRAO)
	var u := batalha.atual

	_menu_modo = "acoes"
	var itens := [
		{"id": "atacar", "texto": "Atacar", "ativo": _tem_alvo_de_ataque(u),
		 "nota": "alc %d" % u.attack_range},
	]
	## Uma linha por habilidade. Antes era uma so, porque a build dava uma so —
	## a rede de progressao pode conceder mais, e esconder as extras num submenu
	## faria o investimento parecer nao ter acontecido.
	var lista := batalha.habilidades_de(u)
	for i in range(lista.size()):
		var s: TacticalSkill = lista[i]
		## Item desabilitado sempre diz POR QUE. Menu cinza mudo e o jeito mais
		## rapido de fazer o jogador achar que o jogo travou.
		var pode := batalha.pode_usar(u, s)
		var nota := "MP %d" % int(s.custo_mp)
		if not pode:
			nota = batalha.motivo_bloqueio(u, s)
		itens.append({"id": "hab_%d" % i, "texto": s.nome, "ativo": pode, "nota": nota})

	var bolsa_cheia := batalha.inventario != null and not batalha.inventario.vazia()
	itens.append({"id": "item", "texto": "Item", "ativo": bolsa_cheia,
		"nota": "%d" % _total_de_itens() if bolsa_cheia else "vazia"})
	itens.append({"id": "voltar", "texto": "Refazer", "ativo": not u.acted, "nota": ""})
	itens.append({"id": "aguardar", "texto": "Aguardar", "ativo": true, "nota": ""})
	itens.append({"id": "status", "texto": "Status", "ativo": true, "nota": ""})
	## A troca fica ANTES de "Ver rede" e depois de "Status": é uma ação
	## que consome o turno, e ação mora perto de ação. Desabilitada, ela
	## continua visível e diz por quê — sumir com a linha faria o jogador
	## achar que o jogo não tem essa possibilidade.
	var pode_trocar := batalha.pode_substituir()
	var nota_troca := custo_da_troca(u)
	if not pode_trocar:
		nota_troca = _motivo_sem_troca(u)
	## Rótulo curto de propósito: com a nota do custo à direita, o título
	## longo era elidido para "Trocar ..." e virava um item mudo.
	##
	## E a NOTA também é curta aqui. `custo_da_troca` devolve uma frase inteira
	## ("Custa o turno de Alan."), que é o texto certo na tela de troca, onde há
	## largura para ela — no menu ela empurrava o nome do comando para fora. No
	## menu a nota é preço, uma palavra; a frase inteira o jogador lê na caixa de
	## descrição, logo abaixo, que é onde ela sempre esteve.
	itens.append({"id": "trocar", "texto": "Trocar",
		"ativo": pode_trocar, "nota": nota_troca if not pode_trocar else "turno"})
	## "Ver rede", e não "Rede": daqui não se anda nela. A build inteira é
	## montada na preparação, antes de a batalha começar, e em campo o
	## jogador só confere o que escolheu.
	itens.append({"id": "rede", "texto": "Ver rede", "ativo": true,
		"nota": ""})

	hud.abrir_menu(itens)
	cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
	## Ja no quadro da abertura, para a caixa nao piscar no canto antes de
	## achar o dono.
	_ancorar_menu_na_unidade()


## Conjura a habilidade da unidade no primeiro alvo valido ao alcance, ou passa
## a vez se nao houver. Existe so para conferencia do efeito visual.
func _forcar_magia(u: TacticalUnit) -> void:
	var s := batalha.habilidade_de(u)
	u.moved = true
	batalha.fase = TacticsBattle.Fase.MENU
	if s == null or not batalha.pode_usar(u, s):
		batalha.aguardar()
		_encerrar_turno()
		return
	## Procura um tile que realmente cubra alguem — para habilidade de area, ter
	## alvo valido nao basta, o efeito precisa alcancar alguem de fato.
	for c in batalha.tiles_de_habilidade(s):
		if not batalha.alvo_valido(s, c):
			continue
		var pega := false
		for a in GridPathfinder.area(batalha.grid, c, s.forma, s.tamanho):
			var quem := batalha.grid.ocupante(a)
			if quem == null or not quem.is_alive():
				continue
			if s.eh_apoio() == (quem.is_ally == u.is_ally):
				pega = true
		if pega:
			await _executar_habilidade(s, c)
			return
	batalha.aguardar()
	_encerrar_turno()


func _total_de_itens() -> int:
	var n := 0
	for id in batalha.inventario.disponiveis():
		n += batalha.inventario.quantidade(String(id))
	return n


## Submenu da bolsa. Reaproveita o mesmo menu vertical: uma segunda janela com
## regras proprias seria mais codigo e mais coisa para o jogador aprender.
func _abrir_menu_itens() -> void:
	_menu_modo = "itens"
	var itens: Array = []
	for id in batalha.inventario.disponiveis():
		var d: Dictionary = Inventory.info(String(id))
		itens.append({
			"id": String(id), "texto": String(d["nome"]), "ativo": true,
			"nota": "x%d" % batalha.inventario.quantidade(String(id))})
	itens.append({"id": "voltar_acoes", "texto": "Voltar", "ativo": true, "nota": ""})
	hud.abrir_menu(itens)
	_ancorar_menu_na_unidade()


## A caixa de descricao acompanha a navegacao do menu. Ler o que a habilidade
## faz ANTES de gastar MP nela nao deveria exigir tentar e descobrir.
func _ao_navegar_menu(id: String) -> void:
	if _estado != Estado.MENU:
		return
	var u := batalha.atual

	if _menu_modo == "itens":
		if id == "voltar_acoes":
			hud.mostrar_descricao("Voltar", "Retorna ao menu de ações.", "")
		else:
			var d: Dictionary = Inventory.info(id)
			if not d.is_empty():
				var si := batalha.item_de(id)
				hud.mostrar_descricao(String(d["nome"]), String(d["descricao"]),
					"x%d · %s" % [batalha.inventario.quantidade(id), si.resumo()])
		return

	if id.begins_with("hab_"):
		var s := _habilidade_do_item(u, id)
		if s != null:
			hud.mostrar_descricao(s.nome, s.descricao, s.resumo())
		_previa_do_menu(s, false)
		return

	match id:
		"atacar":
			_previa_do_menu(null, true)
			hud.mostrar_descricao("Atacar",
				"Golpe com a arma. De cima ou pelas costas machuca mais.",
				"Alcance %d" % u.attack_range)
		"voltar":
			_previa_do_menu(null, false)
			hud.mostrar_descricao("Refazer", "Desfaz o movimento e escolhe outro destino.", "")
		"item":
			_previa_do_menu(null, false)
			hud.mostrar_descricao("Item", "Usa algo da bolsa do grupo. Gasta a ação, não o passo.", "")
		"status":
			_previa_do_menu(null, false)
			hud.mostrar_descricao("Status", "Abre a ficha completa: atributos, alcance e resistências.", "")
		"rede":
			_previa_do_menu(null, false)
			hud.mostrar_descricao("Ver rede",
				"Mostra a rede de habilidades. Andar nela só no acampamento.",
				"%d níveis de grid guardados" % _loadout.progresso_de(u.unit_name).pontos())
		"aguardar":
			_previa_do_menu(null, false)
			hud.mostrar_descricao("Aguardar", "Encerra o turno segurando a posição.", "")
		_:
			_previa_do_menu(null, false)
			hud.esconder_descricao()


## Traduz o id do menu ("hab_2") na habilidade correspondente. Guardar o indice
## no id, e nao a habilidade inteira, mantem o HUD sem saber o que e uma skill.
func _habilidade_do_item(u: TacticalUnit, id: String) -> TacticalSkill:
	var lista := batalha.habilidades_de(u)
	var i := int(id.substr(4))
	return lista[i] if i >= 0 and i < lista.size() else null


func _tem_alvo_de_ataque(u: TacticalUnit) -> bool:
	for c in batalha.tiles_de_ataque(u):
		var o := batalha.grid.ocupante(c)
		if o != null and o.is_alive() and o.is_ally != u.is_ally:
			return true
	return false


func _entrar_mira(s: TacticalSkill) -> void:
	_estado = Estado.MIRAR
	_mira_skill = s
	_mira_item = ""
	hud.fechar_menu()
	overlay.limpar_tudo()

	var tiles: Array = batalha.tiles_de_ataque() if s == null else batalha.tiles_de_habilidade(s)
	var camada := "ataque"
	if s != null and s.eh_apoio():
		camada = "apoio"
	overlay.pintar(camada, tiles)

	if s != null:
		hud.mostrar_descricao(s.nome, s.descricao, s.resumo())

	## Começa mirado em algo válido, se houver. Obrigar o jogador a caçar o
	## primeiro alvo com as setas é atrito puro.
	_cursor = _primeiro_alvo(tiles, s)
	overlay.mostrar_cursor(true)
	overlay.mover_cursor(_cursor)
	_marcar_acao_em_curso("Atacar" if s == null else s.nome)
	_atualizar_mira()


## Mira de item. O item vira uma habilidade temporaria, entao alcance, area e
## validacao de alvo passam pelo mesmo caminho da magia. Vem da batalha, e nao
## do catalogo: `item_de` ja soma o Braco de Boticario do Mirim, e a mira tem de
## mostrar o mesmo alcance que `usar_item` aceita.
func _entrar_mira_item(id: String) -> void:
	var s := batalha.item_de(id)
	if s == null:
		return
	_mira_item = id
	_entrar_mira(s)
	_mira_item = id


func _primeiro_alvo(tiles: Array, s: TacticalSkill) -> Vector2i:
	for c in tiles:
		if s == null:
			var o := batalha.grid.ocupante(c)
			if o != null and o.is_alive() and o.is_ally != batalha.atual.is_ally:
				return c
		elif batalha.alvo_valido(s, c) and batalha.grid.ocupante(c) != null:
			return c
	return tiles[0] if not tiles.is_empty() else batalha.atual.cell


## Põe (ou troca) a etiqueta de ação sobre quem está agindo. Ver
## `BattleFX.rotulo_acao`.
func _marcar_acao_em_curso(texto: String) -> void:
	_limpar_rotulo_de_acao()
	if batalha == null or batalha.atual == null or terreno == null:
		return
	_rotulo_acao = BattleFX.rotulo_acao(fx, terreno.topo(batalha.atual.cell), texto)


func _limpar_rotulo_de_acao() -> void:
	if _rotulo_acao != null and is_instance_valid(_rotulo_acao):
		_rotulo_acao.queue_free()
	_rotulo_acao = null


## Redesenha a prévia de área e mostra a ficha de quem está sob o cursor. É o
## que permite decidir antes de confirmar, em vez de descobrir depois.
func _atualizar_mira() -> void:
	overlay.limpar("area")
	if _mira_skill != null and _mira_skill.area_ativa():
		overlay.pintar("area", GridPathfinder.area(batalha.grid, _cursor,
			_mira_skill.forma, _mira_skill.tamanho))

	var sob := batalha.grid.ocupante(_cursor)
	hud.mostrar_unidade(sob if sob != null else batalha.atual)


## --- Prévia de alcance ---

## Mostra até onde chega QUEM ESTÁ SOB O CURSOR, mesmo que não seja a vez
## dele.
##
## Era a informação que faltava para o turno ser planável. Sem ela, decidir
## onde parar é chute: eu via as minhas casas azuis e não tinha como saber se
## o tile que escolhi está dentro ou fora do passo do inimigo. Passar o
## cursor por cima de alguém responde as duas perguntas de uma vez — quantas
## casas ele anda, e de onde ele consegue me alcançar depois de andar.
##
## Vale para os dois lados de propósito: passar por cima de um aliado que
## ainda não jogou mostra o alcance DELE, que é como se planeja quem vai
## tapar o buraco no turno seguinte.
func _previa_de_alcance() -> void:
	overlay.limpar("previa")
	overlay.limpar("previa_golpe")
	if _estado != Estado.MOVER:
		return
	var sob := batalha.grid.ocupante(_cursor)
	if sob == null or not sob.is_alive() or sob == batalha.atual:
		return

	var r := GridPathfinder.varrer(batalha.grid, sob)
	overlay.pintar("previa", r.paradas)
	## Ameaça, e não alcance parado: o vermelho claro cobre tudo que ele
	## alcança DEPOIS de andar. É a resposta à pergunta que importa — “se eu
	## parar aqui, ele me pega?” —, e o anél colado no corpo dele sozinho
	## responderia errado.
	overlay.pintar("previa_golpe", _ameaca_de(sob, r.paradas))


## União dos anéis de ataque em volta de cada parada possível, tirando as
## próprias paradas — que já estão pintadas de azul e ficariam com duas cores
## somadas em cima.
func _ameaca_de(u: TacticalUnit, paradas: Array) -> Array:
	var vistos := {}
	for p in paradas:
		vistos[p] = true
	var saida: Array[Vector2i] = []
	var alcance := maxi(1, u.attack_range)
	for s in u.skills:
		alcance = maxi(alcance, s.alcance_max)
	for p in paradas:
		for c in GridPathfinder.anel(batalha.grid, p, 1, alcance):
			if not vistos.has(c):
				vistos[c] = true
				saida.append(c)
	return saida


## Pinta o alcance da ação SELECIONADA no menu, antes de confirmar.
##
## O jogador precisa saber quantas casas a magia cobre para escolher a magia
## — e não depois de escolher. Antes o campo só acendia ao entrar na mira,
## quando a decisão já tinha sido tomada; se o alcance fosse curto demais,
## restava cancelar e tentar outra. Aqui o alcance aparece enquanto a barra
## de seleção passa por cima do nome.
func _previa_do_menu(s: TacticalSkill, basico: bool) -> void:
	for camada in ["movimento", "ataque", "apoio", "area"]:
		overlay.limpar(camada)
	if batalha.atual == null:
		return
	if basico:
		overlay.pintar("ataque", batalha.tiles_de_ataque())
		return
	if s == null:
		return
	var camada := "apoio" if s.eh_apoio() else "ataque"
	overlay.pintar(camada, batalha.tiles_de_habilidade(s))
	## A forma da explosão desenhada em volta do próprio conjurador. Não é
	## onde ela vai cair — ainda não há alvo —, é o TAMANHO dela, que é o
	## segundo número que decide entre uma magia e outra.
	if s.area_ativa():
		overlay.pintar("area", GridPathfinder.area(batalha.grid,
			batalha.atual.cell, s.forma, s.tamanho))


## --- Comandos ---

func _ao_comando(id: String) -> void:
	## No submenu da bolsa, qualquer id que nao seja "voltar_acoes" e um item.
	if _menu_modo == "itens":
		if id == "voltar_acoes":
			_entrar_menu()
		else:
			_entrar_mira_item(id)
		return

	if id.begins_with("hab_"):
		_entrar_mira(_habilidade_do_item(batalha.atual, id))
		return

	match id:
		"atacar":
			_entrar_mira(null)
		"item":
			_abrir_menu_itens()
		"status":
			hud.abrir_status(batalha.atual, batalha)
		"trocar":
			var quem := batalha.atual
			hud.abrir_troca(quem, candidatos_para_troca(quem),
				custo_da_troca(quem))
		"rede":
			_abrir_rede()
		"voltar":
			if batalha.cancelar_movimento(_origem_turno, _facing_turno):
				_sprites[batalha.atual].ir_para(_origem_turno, true)
				_entrar_mover()
		"aguardar":
			batalha.aguardar()
			_encerrar_turno()


func _confirmar() -> void:
	match _estado:
		Estado.MOVER:
			## Andando pelas setas, Enter não escolhe casa: abre as ações.
			_abrir_acoes_andando()
		Estado.MIRAR:
			if _mira_item != "":
				await _executar_item(_mira_item, _cursor)
			elif _mira_skill == null:
				await _executar_ataque(_cursor)
			else:
				await _executar_habilidade(_mira_skill, _cursor)
		Estado.ENCARAR:
			_fechar_encarar()
		_:
			pass


func _cancelar() -> void:
	## A ficha e o primeiro a fechar: ela esta por cima de tudo.
	if hud.status_aberto():
		hud.fechar_status()
		return
	if _estado == Estado.MENU and _menu_modo == "itens":
		_entrar_menu()
		return

	match _estado:
		Estado.MIRAR:
			hud.esconder_descricao()
			_entrar_menu()
		Estado.MENU:
			## Fecha o menu e volta a andar de onde ele está. Desfazer tudo é o
			## "Refazer" do menu, ou Esc de novo já andando.
			if batalha.voltar_a_andar():
				_entrar_mover()
		Estado.MOVER:
			## Esc andando também abre as ações (pedido do cliente). Voltar à
			## casa de origem é o "Refazer" do menu.
			_abrir_acoes_andando()
		Estado.ENCARAR:
			## Esc aqui devolve a direção de antes e ENCERRA. Não há para onde
			## voltar — a ação do turno já aconteceu — e um cancelar que não sai
			## do lugar deixaria o jogador preso numa pergunta sem saída.
			if _encarando != null:
				_encarando.facing = _facing_ao_entrar
			_fechar_encarar()
		_:
			## ESPERA: não há seleção para cancelar, e até 29/10/2026 o Esc aqui
			## não fazia NADA — o jogador em batalha não tinha saída nenhuma.
			## Agora ele abre a pausa, que é onde moram "voltar ao título" e
			## "sair". O Esc continua sendo o "voltar" do menu de ações nos
			## outros estados: ninguém perdeu um gesto, só o nada ganhou um.
			_pedir_pausa()


## Qual GESTO o lançador faz, pela natureza da habilidade.
##
## Isto era `conjurar()` para tudo, e metade das habilidades é física: a Ceifa
## do Léo, a Chuva de Flechas do Thauan, a Dança Curva do Bill. Todas se
## recolhiam sobre a arma baixa e ABRIAM os braços no alto — o gesto de quem
## conjura. Um ladino ceifando com pose de mago, e ninguém tinha reparado
## porque nenhum teste olha para qual animação toca.
##
## Três gestos, e a contagem 15/1 está escrita no `BattleFX`: quinze remates são
## área no tile, e neles o olho lê o chão — por isso duas famílias bastam. O
## único que toca CORPO é a Misericórdia do Ronin, e só ele ganha gesto próprio.
## Devolve o instante em que o efeito deve nascer, contado do começo do gesto.
func _gesto_da_habilidade(sp: UnitSprite3D, s: TacticalSkill) -> float:
	if s.id == "ronin_golpe_de_misericordia":
		sp.misericordia()
		return _ate_o_quadro(UnitSprite3D.TEMPOS_DA_MISERICORDIA, 1)
	if s.tipo == "fisico":
		sp.varrer()
		return _ate_o_quadro(UnitSprite3D.TEMPOS_DA_VARREDURA, 2)
	sp.conjurar()
	return _ate_o_quadro(UnitSprite3D.TEMPOS_DA_MAGIA, 2)


## Soma os tempos até o quadro de índice `i` — o quadro em que a coisa acontece:
## a arma na frente do corpo, ou os braços abertos no alto.
##
## Somado da tabela, e não escrito à mão: quem mexer num tempo lá não precisa
## lembrar de vir mexer aqui, e o efeito não sai do lugar em silêncio.
func _ate_o_quadro(tabela: Array[Dictionary], i: int) -> float:
	var t := 0.0
	for k in range(mini(i, tabela.size())):
		t += float(tabela[k]["seg"])
	return t


## --- Execução ---

func _executar_ataque(alvo_celula: Vector2i) -> void:
	var atacante := batalha.atual
	var alvo := batalha.grid.ocupante(alvo_celula)
	if alvo == null or alvo.is_ally == atacante.is_ally or not alvo.is_alive():
		return
	var golpe := batalha.atacar(alvo_celula)
	if golpe == null:
		return

	_estado = Estado.ESPERA
	cam.travar(true)
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.esconder_descricao()

	var de := terreno.topo(atacante.cell)
	var para := terreno.topo(alvo_celula)
	cam.focar_golpe(de, para)
	## A câmera CHEGA antes de a arma subir. Era um cronômetro de 0,30 s, e não
	## bastava: o enquadre continuava escorregando por baixo das poses seguradas
	## do golpe, e a imobilidade que dá peso ao ataque virava o chão deslizando.
	await cam.esperar_enquadre()

	var sa: UnitSprite3D = _sprites[atacante]
	if _demo_golpe and Snapshot.tira_pedida():
		_demo_golpe = false  ## só o primeiro golpe da partida
		_gravar_tira_do_golpe()
	## O CRÍTICO estica a varrida.
	##
	## `golpear` já aceitava uma força e já sabia usá-la — o passo da varrida é
	## dividido por ela, e a tabela de tempos marca esse passo com
	## `estica_com_forca` justamente para isto. O que faltava era alguém passar
	## um número diferente de 1: a cena resolvia o golpe ANTES de animar, já
	## sabia que tinha sido crítico, e jogava a informação fora. O crítico
	## chegava ao jogador só como um número maior e mais alaranjado.
	##
	## Esticar, e não acelerar: o quadro da lâmina atravessando o corpo fica
	## MAIS TEMPO na tela. É o mesmo recurso do preparo — peso vem de segurar o
	## quadro, não de mexer o boneco.
	##
	## Como `golpear` divide o tempo pela força, esticar pede um número MENOR
	## que 1, e 0,70 é o menor que ele aceita (`maxf(0.7, forca)`). Ou seja: o
	## crítico usa o alongamento máximo que a tabela já previa — 0,30 s viram
	## 0,43 s naquele passo. O teto estava escrito lá e nunca tinha sido usado.
	sa.golpear(para - de, 0.70 if golpe.critico else 1.0)
	## Espera o QUADRO do impacto, e não um cronômetro fixo. Com 0,17 s
	## cravado, mexer no tempo da investida bastava para o número de dano
	## nascer antes de a arma encostar — e nada faz um golpe parecer mais
	## falso do que o efeito chegar fora do tempo da causa.
	await sa.impacto

	await _aplicar_visual_do_golpe(atacante, golpe, para)
	## Encurtou de 0,55 para 0,30: a espera migrou para DENTRO do golpe,
	## onde ela vira animação. Somar as duas deixava um segundo inteiro de
	## tela parada entre um turno e o outro.
	await get_tree().create_timer(0.30).timeout
	_encerrar_turno()


## O chão de cada casa que a habilidade cobre, para a folha desenhada com
## `por_casa` tocar em todas (ver `BattleFX.habilidade`). É a mesma área que a
## batalha resolve (`GridPathfinder.area`), aparada na borda do mapa. Alvo único
## devolve vazio, e a folha toca só no centro.
func _chao_da_area(s: TacticalSkill, centro: Vector2i) -> Array:
	var saida: Array = []
	if s == null or not s.area_ativa():
		return saida
	for c: Vector2i in GridPathfinder.area(batalha.grid, centro, s.forma, s.tamanho):
		saida.append(terreno.topo(c))
	return saida


func _executar_habilidade(s: TacticalSkill, centro: Vector2i) -> void:
	var lancador := batalha.atual
	var golpes := batalha.usar_habilidade(s, centro)
	if golpes.is_empty():
		## Nada foi atingido. A regra garante que nem MP nem turno foram gastos,
		## entao o certo aqui e devolver o jogador ao menu — nunca deixar a maquina
		## de estados pendurada, que foi como o jogo travou na primeira versao.
		if batalha.pode_usar(lancador, s):
			hud.avisar("Sem alvo", Color(0.85, 0.82, 0.70))
		if _estado != Estado.ESPERA:
			_entrar_menu()
		return

	_estado = Estado.ESPERA
	cam.travar(true)
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.esconder_descricao()

	var de := terreno.topo(lancador.cell)
	var alvo_pos := terreno.topo(centro)
	cam.focar_golpe(de, alvo_pos)

	## Conjuração: primeiro quem lança, depois o efeito, depois os números. A
	## ordem importa — mostrar o dano antes do efeito rouba o impacto dele.
	var sl: UnitSprite3D = _sprites[lancador]
	var espera := _gesto_da_habilidade(sl, s)
	## O efeito nasce no quadro em que o corpo ABRE — nem antes, senão ele
	## aparece com o lançador ainda recolhido e a magia parece não ter sido
	## lançada por ninguém.
	##
	## Era um 0,34 escrito à mão, casado com `conjurar()`. Com três gestos de
	## durações diferentes isso passou a ser um número certo para um caso e errado
	## para dois: na Misericórdia do Ronin o golpe só sai aos 0,62 s, e o efeito
	## teria estourado quase trinta centésimos antes de a arma descer.
	##
	## Agora o instante vem de quem escolheu o gesto, somando a própria tabela.
	await get_tree().create_timer(espera).timeout

	## Invocação do Lucca: quem faz o efeito é a criatura, e o turno só fecha
	## depois de ela ir embora. O fim do turno vai DENTRO da sequência, e não
	## depois deste `if`, para ninguém conseguir encerrar antes da saída.
	if Invocacoes.tem(s.id):
		await _encenar_invocacao(lancador, s, centro, golpes, true)
		return

	BattleFX.habilidade(fx, alvo_pos, s.cor, BattleFX.fx_de(s), s.id, _chao_da_area(s, centro))
	cam.tremer(0.0 if s.eh_apoio() else 0.5)

	## Gatilho de conferencia: o efeito dura fracao de segundo e nao da para
	## acertar esse instante por cronometro de fora. Disparar a captura DAQUI e a
	## unica forma de eu ver o quadro que interessa.
	if _demo_magia and Snapshot.pedido():
		await get_tree().create_timer(0.16).timeout
		Snapshot.capturar_e_sair(self)
		return

	await get_tree().create_timer(0.22).timeout

	for g in golpes:
		await _aplicar_visual_do_golpe(lancador, g, terreno.topo(g.alvo.cell))
	await get_tree().create_timer(0.65).timeout
	_encerrar_turno()


## --- Invocações do Lucca ---
##
## Pedido do cliente em 13/09/2026: a criatura ENTRA no campo, faz a habilidade,
## o efeito resolve, ela SAI, e só então o turno do Lucca termina. Ela não vira
## unidade e não ganha turno. A conta (dano, condição, custo, recarga) já foi
## feita por `batalha.usar_habilidade` antes de chegar aqui, igual a qualquer
## habilidade — a criatura muda o que se VÊ, não o que acontece.
##
## A ordem mora em `InvocacaoCena.encenar`; aqui só se diz o que é o efeito e o
## que é o fim.
func _encenar_invocacao(lancador: TacticalUnit, s: TacticalSkill, centro: Vector2i,
		golpes: Array, fecha_turno: bool) -> void:
	var de := terreno.topo(lancador.cell)
	var alvo_pos := terreno.topo(centro)
	var porte := String(Invocacoes.medidas(Invocacoes.criatura(s.id)).get("porte", "medio"))
	var onde := _lugar_da_invocacao(centro, porte)
	var inv := InvocacaoCena.criar(fx, s.id, onde, s.cor,
		_alvo_a_esquerda_na_tela(de, onde, alvo_pos))

	if _demo_invocacao != "" and inv != null:
		var ao_surgir := func() -> void:
			_log_invocacao("surgiu %s em %s" % [inv.criatura, str(onde)])
		var ao_usar := func() -> void:
			_log_invocacao("usou %s (pose %d)" % [s.nome, inv.pose])
			if Snapshot.pedido():
				_capturar_invocacao()
		var ao_sair := func() -> void:
			_log_invocacao("saiu (ainda no campo: %s)" % str(inv.is_inside_tree()))
		inv.surgiu.connect(ao_surgir)
		inv.usou.connect(ao_usar)
		inv.saiu.connect(ao_sair)

	var efeito := func() -> void:
		BattleFX.habilidade(fx, alvo_pos, s.cor, BattleFX.fx_de(s), s.id, _chao_da_area(s, centro))
		cam.tremer(0.0 if s.eh_apoio() else 0.5)
		await get_tree().create_timer(0.22).timeout
		for g in golpes:
			await _aplicar_visual_do_golpe(lancador, g, terreno.topo(g.alvo.cell))
		## Um respiro com o resultado na tela antes de a criatura recolher.
		await get_tree().create_timer(0.30).timeout
		if _demo_invocacao != "":
			_log_invocacao("efeito resolvido (%d alvo(s))" % golpes.size())
	var fim := func() -> void:
		if _demo_invocacao != "":
			_log_invocacao("fim do turno pedido (criatura no campo: %s)" % str(
				is_instance_valid(inv) and inv.is_inside_tree()))
		if fecha_turno:
			_encerrar_turno()
	await InvocacaoCena.encenar(inv, efeito, fim)


## Onde a criatura pisa: uma casa ATRÁS do centro do alvo, do lado oposto à
## câmera.
##
## A primeira versão a punha uma casa antes do alvo, do lado do Lucca, e a
## captura reprovou nos dois sentidos: com o alvo perto, o Ifrit e o Bahamut
## nasciam colados no Lucca e o cobriam; com a câmera atrás do grupo, o Duende
## nascia entre a lente e o Lucca e sumia atrás dele. Atrás do alvo, longe da
## lente, ela fica junto do que faz, quem apanha fica NA FRENTE dela (e o número
## de dano não nasce atrás de um desenho), e ninguém mais perto da câmera a
## esconde — ela é maior que qualquer um em campo.
##
## "Longe da lente" é decidido no MUNDO, e não na grade: a câmera gira, então
## compara o passo de cada vizinho com a direção para onde ela olha.
##
## Na BORDA do mapa a casa de trás não existe. Aí vale a de lado; só a da FRENTE
## (entre o alvo e a lente) fica proibida, porque é a que cobre quem apanha.
##
## E a casa precisa estar LIVRE e ser pisável: na borda, o Ifrit foi para o lado
## e nasceu em cima de outro inimigo, cobrindo-o. Casa ocupada ou sem chão perde
## pontos, e só é usada se não houver outra.
##
## Criatura PEQUENA prefere o lado. Atrás de um herói ela some: o Duende, com o
## Lucca na frente, não aparecia na captura. Média e colosso são mais altos que
## qualquer um em campo e continuam preferindo atrás.
##
## FORA DA GRADE também serve, e é por isso que a função devolve um ponto do
## mundo e não uma casa. Na primeira linha do mapa, com as duas casas de lado
## ruins (um inimigo numa, uma coluna na outra), o Ifrit e a Salamandra acabavam
## na da coluna — entre o Lucca e o alvo, cobrindo o Lucca. A criatura não é
## unidade e não precisa de chão de verdade: aparecer logo além da borda, atrás
## do alvo, lê como aparição. Vale menos que uma casa livre e mais que uma casa
## ocupada ou sem chão. O ponto de fora é o de dentro espelhado pelo centro.
func _lugar_da_invocacao(centro: Vector2i, porte := "medio") -> Vector3:
	var base := terreno.topo(centro)
	## A câmera do CAMPO, e não a do viewport desta cena: o campo é desenhado
	## num SubViewport (`_montar_render`), e `get_viewport().get_camera_3d()`
	## aqui devolvia nulo — a criatura caía sempre no centro do alvo.
	var c3: Camera3D = cam.camera if cam != null else null
	if c3 == null:
		if _demo_invocacao != "":
			_log_invocacao("lugar: sem camera 3D, fica no centro")
		return base
	var olhar := -c3.global_transform.basis.z
	olhar.y = 0.0
	if olhar.length() < 0.001:
		return base
	olhar = olhar.normalized()
	var melhor := base
	var rotulo := "centro"
	var maior := -INF
	var relato: Array[String] = []
	for passo: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var viz := centro + passo
		var dentro := batalha.grid.dentro(viz)
		var ponto := Vector3.ZERO
		if dentro:
			ponto = terreno.topo(viz)
		elif batalha.grid.dentro(centro - passo):
			ponto = base - (terreno.topo(centro - passo) - base)
			ponto.y = base.y
		else:
			relato.append("%s sem referencia" % str(viz))
			continue
		var d := ponto - base
		d.y = 0.0
		if d.length() < 0.001:
			relato.append("%s sem passo" % str(viz))
			continue
		var alinhado := d.normalized().dot(olhar)
		if alinhado < -0.5:
			relato.append("%s frente" % str(viz))
			continue
		var nota := (1.0 - absf(alinhado)) if porte == "pequeno" else alinhado
		if dentro:
			var quem := batalha.grid.ocupante(viz)
			if quem != null and quem.is_alive():
				nota -= 0.6
			if not batalha.grid.pisavel(viz):
				nota -= 0.4
		else:
			nota -= 0.3
		relato.append("%s%s %.2f/%.2f" % [str(viz), "" if dentro else " fora", alinhado, nota])
		if nota > maior:
			maior = nota
			melhor = ponto
			rotulo = str(viz) + ("" if dentro else " (alem da borda)")
	if _demo_invocacao != "":
		_log_invocacao("lugar: olhar %s; %s -> %s" % [str(olhar), ", ".join(relato), rotulo])
	return melhor


## Se o alvo fica à esquerda DA CRIATURA, na tela. É a tela que decide, e não a
## grade: a câmera gira, e "oeste" pode estar à direita do jogador.
##
## Da criatura, e não do Lucca: na borda do mapa ela pisa AO LADO do alvo, e a
## Salamandra à direita dele soprava para a direita, para longe de quem devia
## queimar. Quando criatura e alvo ficam alinhados na tela (ela atrás dele), a
## direção que sobra é a de quem chamou: do Lucca para o alvo.
func _alvo_a_esquerda_na_tela(de: Vector3, onde: Vector3, alvo: Vector3) -> bool:
	## A câmera do campo (ver `_casa_da_invocacao`). Com a do viewport da cena,
	## nula, nenhuma criatura espelhava nunca.
	var c3: Camera3D = cam.camera if cam != null else null
	if c3 == null:
		return false
	var xo := c3.unproject_position(onde).x
	var xa := c3.unproject_position(alvo).x
	if absf(xa - xo) >= 3.0:
		return xa < xo
	return xa < c3.unproject_position(de).x


func _log_invocacao(texto: String) -> void:
	print("[invocacao] %.2fs %s" % [(Time.get_ticks_msec() - _invocacao_t0) / 1000.0, texto])


## Com `--snap`, a demonstração captura a criatura na pose de PODER e sai.
##
## Capturar e CONTINUAR (`Snapshot.capturar_agora`) derrubava o processo com
## janela logo depois de gravar: a imagem saía certa e o jogo caía antes de a
## criatura ir embora. Sem `--snap`, com a mesma janela, a sequência inteira
## rodava e saía limpa — então a queda era da leitura do quadro no meio do
## desenho, e não da invocação. O caminho que já funcionava no projeto
## (`capturar_e_sair`) espera o quadro assentar e encerra. A prova da ORDEM
## inteira fica com o log, que não depende de captura.
func _capturar_invocacao() -> void:
	await get_tree().create_timer(0.30).timeout
	Snapshot.capturar_e_sair(self)


func _encerrar_demo_invocacao(quem: TacticalUnit, lucca: TacticalUnit) -> void:
	if quem != lucca:
		return
	_log_invocacao("turno_terminou %s" % quem.unit_name)
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(0)


## `--demo-invocacao <nome>`: o Lucca invoca sozinho pelo caminho REAL.
##
## Menu nenhum, mas a mesma `_executar_habilidade` que o jogador dispara, com a
## mesma batalha, a mesma criatura e o mesmo `_encerrar_turno`. O log marca o
## instante de cada passo — surgiu, usou, efeito, saiu, fim do turno, e o
## `turno_terminou` da própria batalha — e é nele que se lê a ordem. Com `--snap`
## captura a criatura na pose de poder. Quem não é o Lucca aguarda até a vez
## chegar nele.
func _forcar_invocacao(u: TacticalUnit) -> void:
	u.moved = true
	batalha.fase = TacticsBattle.Fase.MENU
	if u.unit_name != "Lucca":
		batalha.aguardar()
		_encerrar_turno()
		return
	var s: TacticalSkill = null
	for h: TacticalSkill in batalha.habilidades_de(u):
		if h.nome == _demo_invocacao:
			s = h
	## A demonstração parte do loadout inicial, em que nem toda página da roda
	## está aberta: monta a pedida do catálogo, com os números do catálogo.
	if s == null:
		s = CatalogoDeHabilidades.por_nome(_demo_invocacao)
		if s != null:
			u.skills.append(s)
	if s == null or not Invocacoes.tem(s.id):
		push_warning("[invocacao] '%s' nao e invocacao do Lucca" % _demo_invocacao)
		get_tree().quit(1)
		return
	u.mp = u.max_mp
	var centro := _casa_que_pega(u, s)
	if centro == Vector2i(-999, -999):
		## Daqui não pega ninguém: no começo da partida os lados estão longe. A
		## demonstração põe o Lucca numa casa LIVRE perto de quem a habilidade
		## pega (inimigo para golpe, aliado para apoio), de onde ela alcance.
		var origem := u.cell
		var perto: Array[Vector2i] = []
		for quem: TacticalUnit in (batalha.aliados if s.eh_apoio() else batalha.inimigos):
			if quem == u or not quem.is_alive():
				continue
			for dy in range(-s.alcance_max, s.alcance_max + 1):
				for dx in range(-s.alcance_max, s.alcance_max + 1):
					var c := quem.cell + Vector2i(dx, dy)
					if batalha.grid.dentro(c) and batalha.grid.livre(c) and not perto.has(c):
						perto.append(c)
		for c: Vector2i in perto:
			batalha.grid.colocar(u, c)
			centro = _casa_que_pega(u, s)
			if centro != Vector2i(-999, -999):
				(_sprites[u] as UnitSprite3D).ir_para(c, true)
				break
		if centro == Vector2i(-999, -999):
			batalha.grid.colocar(u, origem)
			push_warning("[invocacao] ninguem ao alcance de %s" % s.nome)
			get_tree().quit(1)
			return
	## A espera mora num MÉTODO, e não no lambda: lambda ligado com disparo único
	## é solto da conexão logo depois de chamado, e retomar um `await` de dentro
	## dele derrubava o jogo com janela (a captura saía, e o processo caía).
	batalha.turno_terminou.connect(_encerrar_demo_invocacao.bind(u), CONNECT_ONE_SHOT)
	_invocacao_t0 = Time.get_ticks_msec()
	_log_invocacao("Lucca chama %s (id %s, MP %d, alvo %s)" % [s.nome, s.id, int(s.custo_mp), str(centro)])
	await _executar_habilidade(s, centro)


func _casa_que_pega(u: TacticalUnit, s: TacticalSkill) -> Vector2i:
	for c in batalha.tiles_de_habilidade(s, u):
		if not batalha.alvo_valido(s, c):
			continue
		for a in GridPathfinder.area(batalha.grid, c, s.forma, s.tamanho):
			var quem := batalha.grid.ocupante(a)
			if quem != null and quem.is_alive() and s.eh_apoio() == (quem.is_ally == u.is_ally):
				return c
	return Vector2i(-999, -999)


## Usa um item. Segue o mesmo roteiro da habilidade — sem conjuracao, porque
## quem age e o objeto, nao o personagem.
func _executar_item(id: String, centro: Vector2i) -> void:
	var usuario := batalha.atual
	var s := batalha.item_de(id)
	var golpes := batalha.usar_item(id, centro)
	if golpes.is_empty():
		hud.avisar("Sem alvo", Color(0.85, 0.82, 0.70))
		if _estado != Estado.ESPERA:
			_entrar_menu()
		return

	_estado = Estado.ESPERA
	cam.travar(true)
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.esconder_descricao()

	var alvo_pos := terreno.topo(centro)
	cam.focar_golpe(terreno.topo(usuario.cell), alvo_pos)
	await get_tree().create_timer(0.26).timeout

	## O GESTO de usar, antes do efeito.
	##
	## Sem ele o frasco se abria sozinho no ar: o clarão nascia sobre o alvo
	## enquanto quem tirou o objeto da bolsa continuava parado no vaivém. É o
	## mesmo defeito que a conjuração já tinha antes de ganhar o recolhimento —
	## efeito sem causa visível —, e ele sobreviveu aqui porque item entrou no
	## jogo como "habilidade sem conjuração" e o "sem conjuração" acabou virando
	## "sem nada".
	var su: UnitSprite3D = _sprites.get(usuario, null)
	if su:
		su.usar_item()
		## Os dois tempos da tabela do item somam 0,36 s. Esperar por eles é o
		## que faz o efeito sair da mão e não do nada.
		await get_tree().create_timer(0.36).timeout

	BattleFX.habilidade(fx, alvo_pos, s.cor, BattleFX.fx_de(s), s.id, _chao_da_area(s, centro))
	await get_tree().create_timer(0.18).timeout
	for g in golpes:
		await _aplicar_visual_do_golpe(usuario, g, terreno.topo(g.alvo.cell))
	await get_tree().create_timer(0.5).timeout
	_encerrar_turno()


## Traduz um golpe já resolvido em imagem: número, etiqueta, tremor e queda.
func _aplicar_visual_do_golpe(autor: TacticalUnit, g: TacticalCombat.Golpe, pos: Vector3) -> void:
	var alvo_sprite: UnitSprite3D = _sprites.get(g.alvo, null)

	if g.mp > 0.0:
		BattleFX.numero(fx, pos, "+%d MP" % int(g.mp), Color(0.50, 0.80, 0.99))
		hud.mostrar_unidade(g.alvo)
		return

	if g.cura > 0.0:
		BattleFX.numero(fx, pos, "+%d" % int(g.cura), Color(0.55, 0.98, 0.66))
		if alvo_sprite:
			alvo_sprite.curar_efeito()
		hud.mostrar_unidade(g.alvo)
		return

	## APOIO QUE SO PENDURA CONDICAO — bencao e maldicao.
	##
	## Ate 08/10/2026 isto caia no galho FINAL e o alvo fazia a POSE DE DANO com
	## um "0" na cara. O Duende do Lucca da `poder 0.0` e `condicao "barreira"`:
	## `acertou` verdadeiro, dano zero, cura zero, MP zero — nenhum dos `return`
	## acima pegava. O cliente viu no Duende, mas valia para as SETE condicoes,
	## e as 18 cobrancas de `AnimacoesTests` nao pegaram nenhuma.
	##
	## Pergunta `apoio`, e NAO "dano == 0": golpe de ataque absorvido tambem
	## chega aqui com zero, e esse tem de continuar mostrando impacto. Foi por
	## isso que o conserto precisou de DADO NOVO no `Golpe` em vez de um `if`.
	if g.apoio and g.condicao != "":
		BattleFX.etiqueta(fx, pos, Condicoes.nome_de(g.condicao),
			Condicoes.cor_de(g.condicao))
		## O clarao e de bencao. Maldicao pendurada por apoio — o Mirim faz isso
		## — passa por este mesmo galho e NAO pode brilhar como cura.
		if alvo_sprite and Condicoes.eh_boa(g.condicao):
			alvo_sprite.curar_efeito()
		hud.mostrar_unidade(g.alvo)
		return

	if not g.acertou:
		## Errar é o segundo resultado mais comum de um ataque neste jogo, e era
		## o único sem imagem: saía a palavra "Errou" e o alvo continuava no
		## vaivém parado enquanto uma lâmina atravessava o lugar onde ele
		## estava. Agora ele SAI da linha do golpe — e o número que não apareceu
		## deixa de ser a única prova de que o ataque falhou.
		if alvo_sprite:
			alvo_sprite.esquivar(terreno.topo(autor.cell))
		Som.tocar("errou")
		BattleFX.etiqueta(fx, pos, "Errou", Color(0.82, 0.84, 0.90))
		return

	## Imunidade e resistencia sao ditas em voz alta. O jogador precisa entender
	## por que o feitiço rendeu pouco, senão parece que o jogo comeu o dano.
	if g.fator_elemental <= 0.01:
		BattleFX.etiqueta(fx, pos, "Imune", Elements.cor_do_rotulo(0.0))
		if alvo_sprite:
			alvo_sprite.curar_efeito()
		return

	if alvo_sprite:
		alvo_sprite.apanhar(terreno.topo(autor.cell))
	## Estôuro ALARANJADO em cima do corpo, e não o clarão pálido de antes.
	## No vídeo esta é a coisa mais visível do golpe inteiro: uma bola quente
	## que cobre metade do alvo por oito quadros e se desfaz para o lado de
	## onde a arma veio. Era o que faltava — o creme claro sumia contra a
	## pedra e o golpe acabava sem nada acontecer na tela.
	Som.tocar("critico" if g.critico else "golpe")
	BattleFX.impacto(fx, pos, Color(1.0, 0.46, 0.24))
	## O NUMERO MOSTRA A FORCA DO GOLPE, E NAO O QUE A BARRA PERDE.
	##
	## `g.dano` e o valor CALCULADO. Quem tira vida e `receber_dano`, que
	## devolve o APLICADO — ja cortado pelo que restava de vida. Alvo com 3
	## de vida levando 50 ve "50" na tela e perde 3 na barra.
	##
	## **ISSO E ESCOLHA DA CLIENTE, de 13/12/2026**, levada a ela com as duas
	## opcoes: o numero bate com a barra, ou o numero diz a forca do golpe.
	## Ela escolheu a forca, que e o que quase todo JRPG faz — e no golpe que
	## mata, o alvo sai de cena e a diferenca morre com ele.
	##
	## Esta nota existe porque a divergencia E MEDIVEL e parece defeito: sem
	## ela, alguem mede "o numero nao bate com a barra", chama de erro e
	## conserta uma decisao. Trocar para o retorno de `receber_dano` e uma
	## linha — e so se a cliente mudar de ideia.
	BattleFX.numero(fx, pos, str(int(g.dano)), Color(1.0, 0.85, 0.55) if not g.critico else Color(1.0, 0.55, 0.35), g.critico)

	var rot_elem := Elements.rotulo(g.fator_elemental)
	if rot_elem != "":
		BattleFX.etiqueta(fx, pos, rot_elem, Elements.cor_do_rotulo(g.fator_elemental))

	if g.critico and _demo_critico and Snapshot.pedido():
		BattleFX.estouro(fx, pos, Color(1.0, 0.66, 0.36))
		BattleFX.etiqueta(fx, pos, "Crítico", Color(1.0, 0.62, 0.38))
		hud.avisar("Crítico", Color(1.0, 0.66, 0.40))
		cam.tremer(1.4)
		await get_tree().create_timer(0.14).timeout
		Snapshot.capturar_e_sair(self)
		return

	if g.critico:
		BattleFX.estouro(fx, pos, Color(1.0, 0.66, 0.36))
		BattleFX.etiqueta(fx, pos, "Crítico", Color(1.0, 0.62, 0.38))
		cam.tremer(1.4)
		hud.avisar("Crítico", Color(1.0, 0.66, 0.40))
		await _parada_de_impacto(0.09)
	elif g.pelas_costas:
		BattleFX.etiqueta(fx, pos, "Pelas costas", Color(0.78, 0.62, 0.98))
		cam.tremer(0.42)
	elif g.vantagem_altura > 0:
		BattleFX.etiqueta(fx, pos, "De cima", Color(0.72, 0.88, 0.98))
		cam.tremer(0.36)
	else:
		## Tremor curto, e NENHUMA parada de tempo.
		##
		## O congelamento de quatro centésimos em todo golpe foi ideia minha,
		## não da referência — no vídeo o jogo não para em golpe comum, nem
		## por um quadro. Com o corpo do atacante já parado, a pausa virou
		## engasgo: duas coisas travando ao mesmo tempo. O crítico mantém a
		## dele, e aí ela volta a significar alguma coisa.
		cam.tremer(0.30)

	hud.mostrar_unidade(g.alvo)
	## Espera o alvo TERMINAR a pose de dano antes de seguir. No vídeo o
	## atingido fica visivelmente parado na pose por meio segundo, com o
	## número subindo por cima; cortar antes disso é o que fazia a batalha
	## parecer apressada mesmo com as animações certas.
	await get_tree().create_timer(0.34).timeout


## Congela o jogo por um instante REAL. E o truque mais barato e mais eficaz de
## peso num golpe: o quadro para, o jogador registra o numero, e o movimento
## volta. O temporizador ignora a escala de tempo, senao ele congelaria junto.
func _parada_de_impacto(segundos: float) -> void:
	Engine.time_scale = 0.06
	await get_tree().create_timer(segundos, true, false, true).timeout
	Engine.time_scale = 1.0


func _ao_cair(u: TacticalUnit) -> void:
	var s: UnitSprite3D = _sprites.get(u, null)
	Som.tocar("queda")
	if s:
		s.cair()
	_sprites.erase(u)
	_atualizar_candidatos_camera()


func _ao_exp(u: TacticalUnit, quanto: int, subiu: int) -> void:
	BattleFX.etiqueta(fx, terreno.topo(u.cell), "+%d EXP" % quanto, Color(0.92, 0.72, 0.88))
	hud.mostrar_unidade(u)
	if subiu <= 0:
		return
	## Subir de nivel ganha encenacao propria: a EXP aparece primeiro, o jogador
	## registra, e so entao vem a luz. Tudo junto vira ruido.
	_subir_de_nivel(u, subiu)


func _subir_de_nivel(u: TacticalUnit, quantos: int) -> void:
	await get_tree().create_timer(0.35).timeout
	var sprite: UnitSprite3D = _sprites.get(u, null)
	if sprite:
		sprite.definir_pose("magia", 1.0)
	Som.tocar("nivel")
	BattleFX.nivel(fx, terreno.topo(u.cell))
	cam.tremer(0.35)
	hud.avisar("Nível %d" % u.level if quantos == 1 else "Nível %d!" % u.level,
		Color(1.0, 0.88, 0.45))
	hud.anunciar_turno("%s subiu de nível" % u.unit_name, Color(1.0, 0.90, 0.52))
	hud.mostrar_unidade(u)


## `perguntar` só é falso quando quem jogou o turno não foi o jogador: a IA, e a
## demonstração automática. Perguntar a direção para a IA travaria a partida
## esperando uma tecla que ninguém vai apertar.
func _encerrar_turno(perguntar := true) -> void:
	cam.travar(false)
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.fechar_menu()
	hud.esconder_descricao()
	_marcar_guarda(batalha.atual)
	if batalha.terminou():
		return
	if perguntar and _pode_perguntar_direcao(batalha.atual):
		_entrar_encarar()
		return
	batalha.avancar_turno()


## Só unidade do grupo, viva, e fora das demonstrações — que rodam sem ninguém
## no teclado e parariam para sempre nesta pergunta.
func _pode_perguntar_direcao(u: TacticalUnit) -> bool:
	if u == null or not u.is_ally or not u.is_alive():
		return false
	## "encarar" é a confêrencia visual DESTA pergunta, então é a única
	## demonstração que precisa dela.
	if _demo_auto or _demo_ocioso or _demo_invocacao != "" \
			or (_demo_tela != "" and _demo_tela != "encarar"):
		return false
	return true


func _entrar_encarar() -> void:
	_estado = Estado.ENCARAR
	_encarando = batalha.atual
	_facing_ao_entrar = _encarando.facing
	overlay.limpar_tudo()
	## O cursor fica na própria casa e a casa encarada fica pintada. Sem essa
	## marca a pergunta não teria resposta visível: o sprite muda de vista, mas
	## frente e costas de um boneco de quarenta pixels são parecidas demais para
	## se ler como direção sem nada apontando o lado.
	overlay.mostrar_cursor(true)
	overlay.mover_cursor(_encarando.cell)
	hud.mostrar_unidade(_encarando)
	## A dica de rodapé e não um aviso passageiro: o aviso some sozinho em
	## poucos segundos, e esta pergunta fica aberta até alguém responder.
	hud.definir_dica(DICA_ENCARAR)
	_pintar_encarar()


func _pintar_encarar() -> void:
	if _encarando == null:
		return
	var alvo := _encarando.cell + _encarando.facing
	overlay.limpar("ataque")
	if batalha.grid.dentro(alvo):
		overlay.pintar("ataque", [alvo])


## Vira quem está escolhendo. `d` já vem convertido de tecla para casa pela
## câmera, então "seta para cima" quer dizer "para o fundo da tela" em qualquer
## ângulo — é a mesma regra do cursor de movimento, e tem de ser a mesma, ou o
## jogador aprenderia duas.
func _virar_escolhendo(d: Vector2i) -> void:
	if _encarando == null or d == Vector2i.ZERO:
		return
	_encarando.facing = d
	_pintar_encarar()


func _fechar_encarar() -> void:
	hud.definir_dica(DICA_PADRAO)
	_encarando = null
	_estado = Estado.ESPERA
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	batalha.avancar_turno()


## Quem tem MURALHA e terminou o turno sem andar fica na postura de guarda.
##
## O traço vale quarenta por cento de defesa a mais enquanto a unidade não
## tiver andado (ver `TacticalCombat`), e essa era uma regra que só existia
## dentro da conta do dano: na tela, Kobbin parado valendo o dobro e Kobbin
## parado à toa eram o mesmo boneco no mesmo vaivém. O jogador tinha de saber
## de cor, e "saber de cor" é como se chama uma regra que o jogo não mostra.
##
## Só quem TEM o traço muda de postura, e é o ponto. Pôr todo mundo que não
## andou em guarda seria bonito e mentiroso — a postura passaria a significar
## "parei aqui" quando ela precisa significar "estou valendo mais".
func _marcar_guarda(u: TacticalUnit) -> void:
	if u == null or not _sprites.has(u):
		return
	var s: UnitSprite3D = _sprites[u]
	s.defender(u.tem_traco(Identidades.MURALHA) and not u.andou)


## --- Turno inimigo ---

## Turno conduzido pela IA. Serve para inimigo e, em demonstracao, tambem para
## o grupo — TacticsAI nao pergunta de que lado a unidade esta.
func _turno_ia(u: TacticalUnit) -> void:
	_estado = Estado.ESPERA
	cam.travar(true)
	## Um instante olhando para quem vai agir: sem isso o inimigo age fora da
	## tela e o jogador só vê o resultado.
	cam.focar_unidade(TacticsCamera.mira_de_campo(terreno.topo(u.cell), terreno.centro()))
	await get_tree().create_timer(0.5).timeout

	var plano := TacticsAI.decidir(batalha, u)

	if plano.destino != u.cell:
		## Pela `TacticsAI.mover_pela_ia`, que anda E tira a Muralha. Antes esta
		## cena fazia `varrer`/`caminho`/`grid.colocar` a mao e nunca escrevia
		## `andou`, entao unidade movida pela IA atravessava o tabuleiro com os
		## +40% de defesa da Muralha de pe. Ver o cabecalho da funcao.
		var rota := TacticsAI.mover_pela_ia(batalha, u, plano.destino)
		if not rota.is_empty():
			overlay.pintar("ataque", [plano.destino])
			var s: UnitSprite3D = _sprites.get(u, null)
			if s:
				if _demo_andar and Snapshot.tira_pedida():
					_demo_andar = false
					_gravar_tira_do_golpe()
				s.andar(rota)
				await s.animacao_terminou
			overlay.limpar("ataque")
	u.moved = true

	match plano.acao:
		"atacar":
			await _executar_ataque_ia(u, plano.alvo)
		"habilidade":
			await _executar_habilidade_ia(u, plano.habilidade, plano.alvo)
		_:
			await get_tree().create_timer(0.35).timeout

	_encerrar_turno(false)


func _executar_ataque_ia(u: TacticalUnit, alvo_celula: Vector2i) -> void:
	var golpe := batalha.atacar(alvo_celula)
	if golpe == null:
		return
	var de := terreno.topo(u.cell)
	var para := terreno.topo(alvo_celula)
	cam.focar_golpe(de, para)
	await cam.esperar_enquadre()
	var s: UnitSprite3D = _sprites.get(u, null)
	if s:
		## O mesmo gancho do golpe do jogador. Ele precisa estar nos DOIS
		## caminhos: numa demo automática ninguém ataca pelo menu, e um gancho
		## só no lado do jogador nunca dispararia.
		if _demo_golpe and Snapshot.tira_pedida():
			_demo_golpe = false
			_gravar_tira_do_golpe()
		s.golpear(para - de, 1.0)
		await s.impacto
	else:
		await get_tree().create_timer(0.17).timeout
	await _aplicar_visual_do_golpe(u, golpe, para)
	await get_tree().create_timer(0.5).timeout


func _executar_habilidade_ia(u: TacticalUnit, s: TacticalSkill, centro: Vector2i) -> void:
	var golpes := batalha.usar_habilidade(s, centro)
	if golpes.is_empty():
		return
	var alvo_pos := terreno.topo(centro)
	cam.focar_golpe(terreno.topo(u.cell), alvo_pos)
	var sp: UnitSprite3D = _sprites.get(u, null)
	if sp:
		sp.conjurar()
	await get_tree().create_timer(0.42).timeout
	## Mesmo caminho do jogador. Aqui o fim do turno é de `_turno_ia`, que só
	## volta a andar quando esta função devolve — e ela só devolve depois da saída.
	if Invocacoes.tem(s.id):
		await _encenar_invocacao(u, s, centro, golpes, false)
		return
	BattleFX.habilidade(fx, alvo_pos, s.cor, BattleFX.fx_de(s), s.id, _chao_da_area(s, centro))
	cam.tremer(0.5)
	await get_tree().create_timer(0.22).timeout
	for g in golpes:
		await _aplicar_visual_do_golpe(u, g, terreno.topo(g.alvo.cell))
	await get_tree().create_timer(0.6).timeout


## --- Fim ---

## O que a batalha rendeu entra no save: EXP, AP, moedas, esferas e drops.
##
## Só na VITÓRIA: perder não paga. Sem isso o jogador aprenderia que dá para
## moer meio grupo inimigo, morrer de propósito e voltar mais forte, e a
## batalha deixaria de ter aposta.
##
## Grava na hora. O nível é a única coisa que atravessa uma batalha, e perdê-lo
## porque o jogo fechou de um jeito que o save não esperava é a perda que
## ninguém perdoa.
func _guardar_recompensa() -> void:
	if _loadout == null:
		return
	## Tudo que a vitoria rende sai de UMA conta (`espolio_da_vitoria`) e entra
	## por UMA porta (`receber_espolio`): EXP do grupo, AP de quem lutou,
	## moedas, esferas e o que o chefe deixou. Cliente, 22/09/2026.
	var espolio := batalha.espolio_da_vitoria()
	var quem: Array[String] = []
	for u: TacticalUnit in batalha.vivos(batalha.aliados):
		quem.append(u.unit_name)
	var r := _loadout.receber_espolio(espolio, quem)
	_loadout.salvar()
	if int(r["exp"]) <= 0 and int(r["moedas"]) <= 0:
		return
	await get_tree().create_timer(0.9).timeout
	hud.anunciar_turno("+%d EXP · +%d AP · +%s" % [int(r["exp"]), int(r["ap"]),
		Economia.quanto(int(r["moedas"]))], Color(0.92, 0.76, 0.92))
	if int(r["esferas"]) > 0:
		await get_tree().create_timer(0.9).timeout
		hud.anunciar_turno("Esferas recolhidas: %d" % int(r["esferas"]),
			Color(0.72, 0.92, 1.0))
	if not (r["itens"] as Array).is_empty():
		await get_tree().create_timer(0.9).timeout
		hud.anunciar_turno("O chefe deixou: %s" % ", ".join(r["itens"]),
			Color(1.0, 0.86, 0.60))
	if int(r["niveis"]) > 0:
		## O nivel de grid ganha anuncio proprio: e ele que abre a rede, e
		## "+120 AP" sozinho nao diz a ninguem que da para andar no tabuleiro.
		await get_tree().create_timer(1.0).timeout
		hud.anunciar_turno("+%d nível de grid para quem lutou" % int(r["niveis"]),
			Color(1.0, 0.88, 0.45))
	if int(r["subiu"]) > 0:
		await get_tree().create_timer(1.0).timeout
		hud.anunciar_turno("Nível do grupo %d" % _loadout.nivel, Color(1.0, 0.88, 0.45))


func _ao_fim(vitoria: bool) -> void:
	_estado = Estado.FIM
	_loadout.mundo.acertar_bolsa(batalha.inventario)
	## O DESGASTE atravessa a porta (cliente, 02/10/2026, nível médio): o que
	## sobrou de vida e de ânima fica guardado no mundo, com PARTE do perdido
	## voltando — ver `ProgressoMundo.VOLTA_DE_VIDA` e `VOLTA_DE_ANIMA`, que são
	## fatores DIFERENTES. A próxima batalha monta o grupo assim.
	##
	## O número não se repete aqui de propósito. Este comentário é sobre a
	## porta, não sobre a conta, e quando ele dizia "metade do perdido" estava
	## errado — a quarta cópia da mesma frase, em quatro arquivos de três
	## autores. Texto que afirma o que não é o seu assunto não é mantido por
	## ninguém. Só um lugar diz os números, e é o que tem teste.
	##
	## Aqui e não no começo da próxima: é aqui que as unidades da batalha ainda
	## existem com o estado final delas. Um quadro depois a cena já se desmontou.
	##
	## Guarda na DERROTA também, e de propósito. Perder e recomeçar com o grupo
	## cheio seria a derrota curando — e o jogador aprenderia a perder de
	## propósito para descansar.
	_loadout.mundo.guardar_desgaste(batalha.aliados)
	overlay.limpar_tudo()
	overlay.mostrar_cursor(false)
	hud.fechar_menu()
	hud.esconder_descricao()
	await get_tree().create_timer(0.7).timeout

	## Vitória sem perder ninguém tem anúncio próprio. É um detalhe que só
	## aparece para quem joga bem, e é de graça.
	var intactos := batalha.vivos(batalha.aliados).size() == batalha.aliados.size()
	cam.travar(true)
	## Enquadra quem sobrou, e nao o centro do mapa: a tela de desfecho e sobre o
	## grupo, e mirar o meio do tabuleiro jogava os sobreviventes para a beirada.
	var sobreviventes: Array = []
	for u in batalha.vivos(batalha.aliados):
		sobreviventes.append(terreno.topo(u.cell))
	if sobreviventes.is_empty():
		cam.plano_geral()
	else:
		cam.focar_grupo(sobreviventes)

	## O rodape volta a falar do grupo. Terminar a partida com a ficha do ultimo
	## inimigo morto na tela e um detalhe pequeno que estraga o desfecho inteiro.
	Som.tocar("vitoria" if vitoria else "derrota")
	if vitoria:
		## Marca o campo como vencido no mapa-múndi. É isto que ganha a barca e as
		## passagens entre as quatro regiões, e até 23/12/2026 NINGUÉM chamava: o
		## teste do mundo aberto simulava as vitórias e o jogo não as contava.
		## Antes de `_guardar_recompensa`, que é quem grava.
		if _veio_do_mapa and _volta_masmorra.is_empty() and _volta_historia.is_empty() \
				and TerrainMaps.existe(_mapa_id):
			_loadout.mundo.vencer(_mapa_id)
	var vivos_agora := batalha.vivos(batalha.aliados)
	if not vivos_agora.is_empty():
		hud.mostrar_unidade(vivos_agora[0])

	if vitoria:
		## Comemoracao em cascata: cada sobrevivente ergue os bracos com um
		## intervalo curto. Todos ao mesmo tempo lia como bug de animacao.
		## A POSE sai daqui desde 24/09/2026: cada herói tem a comemoração dele
		## (`ComemoracoesDosHerois`), e quem a toca é a tela de vitória, uma vez
		## só. Forçar "magia" por 4 s aqui era o mesmo gesto para os dezesseis —
		## e atropelava a coreografia que começa logo depois.
		for u in batalha.vivos(batalha.aliados):
			BattleFX.celebrar(fx, terreno.topo(u.cell))
			await get_tree().create_timer(0.16).timeout

		hud.anunciar_turno("%s — campo limpo" % _nome_do_campo(),
			Color(1.0, 0.92, 0.58))
		await get_tree().create_timer(0.3).timeout
		## Vencer sem perder ninguem tem anuncio proprio. So aparece para quem joga
		## bem, e nao custa nada.
		hud.avisar("Vitória impecável" if intactos else "Vitória",
			Color(0.72, 0.98, 0.82) if intactos else Color(0.98, 0.88, 0.45))
		_guardar_recompensa()
		if batalha.segredos_achados() > 0:
			await get_tree().create_timer(1.1).timeout
			hud.anunciar_turno("Segredos encontrados: %d" % batalha.segredos_achados(),
				Color(0.80, 0.92, 1.0))
	else:
		await _parada_de_impacto(0.25)
		hud.avisar("Derrota", Color(0.90, 0.42, 0.40))
		hud.anunciar_turno("%s fica para trás" % _nome_do_campo(),
			Color(0.86, 0.56, 0.54))

	## A camera solta no fim: a batalha acabou, o passeio pode voltar a rodar.
	await get_tree().create_timer(1.6).timeout
	cam.travar(false)

	## Gatilho de conferencia do desfecho — o unico jeito de eu fotografar a
	## vitoria, que so acontece depois de uma batalha inteira.
	if _demo_auto and Snapshot.pedido():
		Snapshot.capturar_e_sair(self)
		return
	## TODA vitória toca a tela de vitória (cliente, 30/09/2026: "a batalha
	## termina sem animação nenhuma").
	##
	## Ela estava DENTRO do `if not _volta_masmorra.is_empty()`, e `_volta_masmorra`
	## só é preenchido por encontro de masmorra. Então a única vitória que via a
	## tela era a que tinha vindo de uma masmorra: batalha normal e batalha do
	## mapa-múndi acabavam no letreiro do HUD e mais nada, e as dezesseis
	## comemorações desenhadas para os heróis não apareciam no jogo normal.
	##
	## As duas coisas são independentes e agora estão separadas: a tela de vitória
	## é sobre TER VENCIDO, e a volta para a masmorra é sobre DE ONDE se veio.
	## Nessa ordem, porque a tela espera o Enter do jogador e trocar a cena por
	## baixo dela tiraria da tela o que ele ainda está lendo.
	if vitoria:
		await _animacao_de_vitoria()
	if not _volta_masmorra.is_empty():
		_voltar_a_masmorra(vitoria)
	elif not _volta_historia.is_empty():
		_voltar_da_historia(vitoria)
	elif not _modo_conferencia() and not _demonstracao:
		## Toda batalha devolve o jogador. Até 23/12/2026 só a de masmorra
		## devolvia: quem vencia um campo escolhido no mapa ficava olhando o
		## campo vazio, e a única saída era a pausa e o título.
		if _veio_do_mapa:
			_abrir_mapa()
		else:
			acampamento.abrir(_loadout)


## Depois da batalha de masmorra, de volta para ela (cliente, 22/09/2026: "quando
## acabar a batalha que volte para o mapa da dungeon em questao onde o jogador
## esta explorando").
##
## Vitoria: o grupo reaparece na casa em que estava, e o bicho vencido nao nasce
## mais nesta descida. Derrota: o grupo volta para a ENTRADA da masmorra, com o
## bicho ainda la — perder nao pode deixar o jogador em cima de quem o venceu.
## A animacao de vitoria, que e da ANIMACOES (cliente, 22/09/2026). O script
## entra por caminho, e nao por class_name, para nao pedir --import; enquanto
## ele nao existir, a batalha segue direto para a volta, com a comemoracao que
## `_ao_fim` ja faz. Quando existir, ele toca aqui e so depois o jogo volta
## para a masmorra.
const ANIMACAO_VITORIA := "res://scripts/tactics3d/AnimacaoVitoria.gd"


func _animacao_de_vitoria() -> void:
	if not ResourceLoader.exists(ANIMACAO_VITORIA) or batalha == null:
		return
	var roteiro: Script = load(ANIMACAO_VITORIA)
	if roteiro == null or not roteiro.has_method("tocar"):
		return
	var no: Object = roteiro.call("tocar", self, batalha.vivos(batalha.aliados),
		batalha.exp_da_batalha, [])
	if no != null and no.has_signal("terminou"):
		await no.terminou


func _voltar_a_masmorra(vitoria: bool) -> void:
	var volta := _volta_masmorra
	_volta_masmorra = {}
	var id := String(volta["id"])
	if vitoria and String(volta.get("bicho", "")) != "":
		var lista: Array = _vencidos_na_masmorra.get(id, [])
		lista.append(String(volta["bicho"]))
		_vencidos_na_masmorra[id] = lista
	_ao_escolher_vila(id)
	if _vila != null and vitoria:
		_vila._repor_na_casa(Vector2i(volta["cell"]))

## --- Acampamento e preparação ---

## Sai do acampamento para a preparação. As duas telas são irmãs e não se
## empilham: quem está escolhendo o slot não precisa da lista de builds atrás.
##
## ## O ACAMPAMENTO NÃO DESCANSA MAIS (cliente, 10/10/2026, decisão 5)
##
## Até aqui, sair do acampamento para a batalha chamava
## `_descansar_ao_sair_do_acampamento()` e devolvia tudo, de graça. Duas coisas
## derrubaram isso, as duas medidas em `tools/MedeBuracoDoAcampamento.gd`:
##
## - **era de graça e bastava um ciclo**: sair do jogo e voltar devolvia 461 de
##   vida e 176 de ânima num grupo de cinco, 100% do que a luta tinha custado,
##   sem custar moeda, provisão nem tempo;
## - **e valia só por UMA das duas saídas**: quem saía pelo mapa-múndi
##   (`_ao_abrir_mundo`) continuava desgastado. Duas portas da mesma tela com
##   respostas diferentes, e o jogador que escolhia o caminho mais longo era
##   punido por isso.
##
## Agora as duas portas se comportam igual: **nenhuma descansa**. O descanso
## mudou para a hospedaria de Águas Claras e a estalagem do Oásis Tâmara, e
## custa moeda — a regra está em `scripts/tactics/Descanso.gd`, com o preço em
## função do tamanho do buraco.
##
## `ProgressoMundo.descansar()` continua existindo: é o que a estalagem usa no
## pagamento cheio, e é o que as ferramentas de medição chamam para começar uma
## descida do zero.
func _ao_sair_do_acampamento() -> void:
	_veio_do_mapa = false
	if acampamento != null:
		acampamento.fechar()
	## A preparação mostra só quem vai (pedido do cliente em 13/09/2026).
	prep.abrir(_loadout)


## Acampamento -> mapa-mundi.
## Abre o mapa-múndi com o LÍDER do grupo andando nele. As artes dos dezesseis
## existiam desde 22/09/2026 e o mapa mostrava sempre o Niwa: ninguém dizia quem.
func _abrir_mapa() -> void:
	var arte := ArteImportada.arquetipo_de(_lider_do_grupo())
	if ResourceLoader.exists("res://art/mundo_herois/%s_0.png" % arte):
		mapa_mundi.arte_do_heroi = arte
	mapa_mundi.abrir(_loadout.mundo)


func _ao_abrir_mundo() -> void:
	if acampamento != null:
		acampamento.fechar()
	_abrir_mapa()


## Mapa-mundi -> preparacao, com o campo que o jogador escolheu.
##
## O id fica guardado em `_mapa_id` e so e lido la na montagem da batalha,
## porque entre escolher o campo e entrar nele ainda ha a tela de preparacao —
## e o jogador pode voltar dela.
func _ao_escolher_campo(id: String) -> void:
	mapa_mundi.visible = false
	_veio_do_mapa = true
	_mapa_id = id
	prep.abrir(_loadout)


## Mapa-mundi -> vila, e direto: nao ha tela de preparacao no meio.
##
## Entrar numa vila nao pede escolha nenhuma. A preparacao existe antes de uma
## batalha porque ali se decide quem entra em campo e com que arma; numa praca
## nao se decide nada, e uma tela de confirmacao entre o mapa e o povoado seria
## um passo que so cobra clique.
##
## A vila e montada como FILHA desta cena e destruida ao sair. Ela traz o
## proprio SubViewport, a propria camera e a propria luz, entao enquanto existe
## ela e o jogo inteiro — por isso o mapa-mundi some, e por isso `_ao_sair_da_vila`
## devolve o jogador exatamente onde ele estava.
func _ao_escolher_vila(id: String) -> void:
	if _pintada != null:
		return
	if _vila != null:
		return
	## Povoado que nao existe nao monta NADA.
	##
	## `Vilas.grade` devolve `null` para id desconhecido, e a `VilaCena` seguia
	## em frente com ele: a montagem quebrava no meio, com o mapa-mundi ja
	## escondido e a HUD ja apagada, e o que sobrava na tela era um mundo vazio
	## sem saida. Falhar aqui, ANTES de esconder qualquer coisa, deixa o jogador
	## exatamente onde estava. O caminho normal nunca passa por aqui — o
	## mapa-mundi so oferece povoado que existe —, mas o atalho de conferencia
	## e um save antigo passam.
	if not Vilas.existe(id):
		push_warning("povoado \"%s\" nao existe; nada a abrir." % id)
		return
	mapa_mundi.visible = false
	## A HUD do combate sai de cena junto.
	##
	## Ela e criada uma vez no `_montar_hud` e vive o jogo inteiro por baixo das
	## telas, o que sempre funcionou porque toda tela ate hoje era um
	## `CanvasLayer` OPACO por cima dela. A vila nao e: ela e um mundo 3D, e a
	## HUD ficou aparecendo em cima da praca com o painel de HP vazio e a linha
	## de comandos do combate por cima do nome do lugar. Foi a primeira captura
	## da vila que mostrou isso — nenhum teste veria, porque nada esta errado no
	## estado, so na ordem de desenho.
	if hud != null:
		hud.visible = false
	## PORTO DAS VELAS ENTRA PINTADO, e não em 3D (cliente, 11/11/2026).
	##
	## É a primeira cidade do caminho pintado — a decisão de 23/09 que esperava
	## desde então. A arte e as regras já existiam: a pintura contínua de
	## 2172×724 do Codex, os quatro interiores, o `cidade.json` com o polígono
	## de caminhada e a máscara de oclusão. O que faltava era isto: o jogo abrir
	## aquilo em vez da praça gerada por código.
	##
	## As outras quinze continuam em 3D até terem a mesma arte. **O jogo fica
	## com duas linguagens visuais enquanto isso durar**, e isso é consequência
	## assumida de fazer uma cidade primeiro em vez de dezesseis de uma vez.
	if id == PORTO_PINTADO:
		_abrir_porto_pintado()
		return
	if VilasPintadas.existe(id):
		_abrir_vila_pintada(id)
		return
	_vila = VilaCena.new()
	_vila.name = "Vila"
	_vila.vencidos = _vencidos_na_masmorra.get(id, [])
	add_child(_vila)
	_vila.saiu.connect(_ao_sair_da_vila)
	_vila.encontrou_inimigo.connect(_ao_encontrar_inimigo)
	_vila.progresso = _loadout.mundo
	_vila.campanha = _loadout.campanha
	_vila.progresso_mudou.connect(func() -> void: _loadout.salvar())
	_vila.montar(id, _lider_do_grupo())
	_cena_da_campanha(id)


## A cena de campanha devida neste lugar, se houver — o disparo das falas da
## Umbraluna (05/11/2026).
##
## Fica DEPOIS do `montar` de propósito: a caixa de diálogo nasce dentro da HUD
## da vila, no `_montar_hud`, e abrir a cena antes disso falaria com uma HUD que
## ainda não existe. `montar` é síncrono, então aqui a bolha já está pronta.
##
## ## Não toca em conferência, e isso não é cautela: é prova que não se estraga
##
## Toda captura de vila deste projeto vale como evidência — é com elas que se
## compara antes e depois de uma mudança de cenário. Uma bolha de diálogo
## aberta por cima da praça mudaria TODAS as fotos novas sem mudar nada no
## cenário, e a comparação com as fotos antigas passaria a medir a bolha.
## `_modo_conferencia()` já cobre `Snapshot.pedido()` e os atalhos de demo.
##
## `--demo-cena` pede o contrário: abre a cena numa conferência, de propósito,
## para existir uma captura DA CENA. É o único jeito de provar que a bolha
## aparece em cima da praça certa sem alguém atravessar quatro telas à mão.
##
## ## Conferência NÃO GRAVA no save do jogador
##
## Esta é a parte que quase passou. Uma captura que marcasse a cena como vista
## escreveria no `user://loadout.json` de verdade, e a cliente abriria o jogo
## com a cena do capítulo I já consumida — perdida, sem erro nenhum na tela e
## sem jeito de descobrir por quê. A regra já existe no projeto, no
## `_gravar_partida` (algumas centenas de linhas acima): conferência não salva.
## Aqui ela vale igual. O que GRAVA é o `_loadout.salvar()` direto, como o
## `progresso_mudou` da vila logo acima — e não o `_gravar_partida`, que
## recusaria o save da versão de demonstração, onde o arquivo é outro
## (`loadout_demo.json`) e gravar é o certo.
func _cena_da_campanha(lugar: String) -> void:
	if _vila == null or _loadout == null or _loadout.campanha == null:
		return
	var conferindo := _modo_conferencia()
	if conferindo and not OS.get_cmdline_user_args().has("--demo-cena"):
		return
	var campanha := _loadout.campanha
	## O capítulo vem PRIMEIRO. Dois lugares oferecem as duas coisas — o Passo
	## tem o capítulo I e a missão do mapa, a boca da mina tem o capítulo II e a
	## missão da lanterna —, e é a ordem desta pergunta que resolve: a linha
	## principal na primeira visita, a missão numa visita seguinte. Inverter
	## faria o jogador conhecer a missão de um lugar antes de saber por que veio.
	var cena := GatilhosDaCampanha.cena_de_chegada(lugar, campanha)
	var missao := ""
	if cena.is_empty():
		missao = GatilhosDaCampanha.missao_de_chegada(lugar, campanha)
		if missao.is_empty():
			return
		cena = FalasDaCampanha.cena_de_inicio(missao)
	if not _vila.abrir_cena(FalasDaCampanha.conversa(cena)):
		return
	if conferindo:
		return
	## A marca entra DEPOIS de a bolha abrir, e não antes: marcar primeiro e
	## falhar ao abrir perderia a cena para sempre — o save diria que o jogador
	## viu uma conversa que nunca apareceu na tela dele.
	campanha.ver_cena(cena)
	if not missao.is_empty():
		campanha.abrir_missao(missao)
	_loadout.salvar()


## A cidade que já é pintada. Uma só, por enquanto.
const PORTO_PINTADO := "selane_docas"
const CENA_DO_PORTO := "res://scenes/previews/PortoContinuo.tscn"


## Abre o Porto das Velas pintado como a cidade do jogo.
##
## A cena nasce igual à `VilaCena`: filha desta, dona da tela enquanto existe, e
## destruída ao sair. A diferença é que ela não gera terreno — desenha uma
## pintura e põe os bonecos por cima.
func _abrir_porto_pintado() -> void:
	var cena: PackedScene = load(CENA_DO_PORTO)
	if cena == null:
		push_warning("a cena do Porto pintado não abriu; nada a mostrar.")
		return
	mapa_mundi.visible = false
	if hud != null:
		hud.visible = false
	_porto = cena.instantiate() as Control
	_porto.name = "PortoPintado"
	## Quem anda é o PRIMEIRO DA ORDEM, como na vila 3D — e é por isso que a
	## cliente pôs o Lucca em primeiro: a decisão dela chega aqui sozinha.
	_porto.set("heroi_pedido", String(_loadout.ordem[0]))
	## Dentro do jogo, Esc devolve ao mapa e não fecha a janela.
	_porto.set("solta", false)
	_porto.set("progresso", _loadout.mundo)
	add_child(_porto)
	_porto.connect("saiu", _ao_sair_do_porto)
	_porto.connect("entrou_na_sala", _ao_entrar_na_sala_do_porto)
	_porto.connect("progresso_mudou", func() -> void: _loadout.salvar())
	## A CAMPANHA FALA AQUI TAMBÉM. Sem esta linha, trocar a praça 3D pela
	## pintura apagaria em silêncio a cena das docas e a missão da carta — e o
	## Porto é exactamente onde as duas acontecem.
	_cena_da_campanha_no_porto()


## A cena de campanha devida no Porto pintado.
##
## Faz o mesmo que `_cena_da_campanha`, com uma diferença só: a conversa abre na
## caixa do Porto e não na HUD da vila. A decisão de QUAL cena toca é a mesma
## função de sempre — `GatilhosDaCampanha` — porque a história não muda por o
## cenário ser pintado.
func _cena_da_campanha_no_porto() -> void:
	if _porto == null or _loadout == null or _loadout.campanha == null:
		return
	var conferindo := _modo_conferencia()
	if conferindo and not OS.get_cmdline_user_args().has("--demo-cena"):
		return
	var campanha := _loadout.campanha
	var cena := GatilhosDaCampanha.cena_de_chegada(PORTO_PINTADO, campanha)
	var missao := ""
	if cena.is_empty():
		missao = GatilhosDaCampanha.missao_de_chegada(PORTO_PINTADO, campanha)
		if missao.is_empty():
			return
		cena = FalasDaCampanha.cena_de_inicio(missao)
	if not bool(_porto.call("abrir_cena", FalasDaCampanha.conversa(cena))):
		return
	if conferindo:
		return
	campanha.ver_cena(cena)
	if not missao.is_empty():
		campanha.abrir_missao(missao)
	_loadout.salvar()


## O jogador entrou numa das quatro portas da pintura.
##
## As salas são as do `cidade.json` do Codex, e **duas delas são balcão**
## (cliente, 11/11/2026): a Botica das Ervas é a loja do Porto e a Estalagem é
## a hospedaria que o Porto não tinha. As outras duas abrem e mostram o
## interior pintado, sem serviço — e isso é dito aqui para ninguém procurar o
## balcão que não existe.
##
## O NOME que aparece no balcão é o da PINTURA, não o do cadastro: quem entra
## numa porta escrita "Botica das Ervas" não pode ser atendido por um letreiro
## que diz outra coisa.
const SALAS_COM_BALCAO := {
	"botica": "Botica das Ervas",
	"estalagem": "Estalagem",
}


func _ao_entrar_na_sala_do_porto(sala: String) -> void:
	if _porto == null or not SALAS_COM_BALCAO.has(sala):
		return
	var nome := String(SALAS_COM_BALCAO[sala])
	if sala == "estalagem":
		_porto.call("abrir_estalagem", nome)
	else:
		_porto.call("abrir_loja", nome, PORTO_PINTADO)


func _ao_sair_do_porto() -> void:
	if _porto != null:
		_porto.queue_free()
		_porto = null
	if hud != null:
		hud.visible = true
	mapa_mundi.visible = true
	_abrir_mapa()


## Bicho de masmorra encostou no grupo: a masmorra sai de cena e a batalha
## comeca no campo dela, com o grupo que o bicho trouxe.
##
## Passa pela tela de PREPARACAO, como qualquer batalha. Pular a preparacao aqui
## poria o jogador em campo com a party que ele montou tres telas atras, sem
## poder trocar ninguem — e a batalha de masmorra e justamente a que ele nao
## escolheu.
func _ao_encontrar_inimigo(campo: String, grupo: Array) -> void:
	## A batalha acontece NO LUGAR do encontro (cliente, 22/09/2026). O mapa sai
	## da propria masmorra antes de ela ser desmontada, e e ele — e nao o campo
	## fixo da regiao — que a preparacao vai abrir.
	if _vila != null and Vilas.e_masmorra(_vila.id):
		var aqui := _vila.mapa_de_batalha()
		TerrainMaps.registrar(String(aqui["id"]), aqui)
		campo = String(aqui["id"])
		_volta_masmorra = {"id": _vila.id, "cell": _vila.celula_do_grupo(),
			"bicho": _vila.bicho_do_encontro()}
	if _vila != null:
		_vila.queue_free()
		_vila = null
	if hud != null:
		hud.visible = true
	mapa_mundi.visible = false
	_grupo_do_encontro.assign(grupo)
	if campo != "":
		_mapa_id = campo
	prep.abrir(_loadout)


## Quem anda pela praca e o primeiro da ordem do grupo — o mesmo boneco que o
## jogador ve liderando o combate. Um avatar generico aqui desmentiria a party
## que ele acabou de montar duas telas atras.
func _lider_do_grupo() -> TacticalUnit:
	var quem := String(_loadout.ordem[0])
	return UnitFactory.do_personagem(quem,
		_loadout.nivel, _loadout.progresso_de(quem), _loadout.arma_de(quem))


## Sair da vila devolve ao mapa-mundi, e nao ao acampamento: o jogador entrou
## por ali e e para la que ele espera voltar. Devolver ao acampamento faria a
## visita a uma vila custar duas telas de caminho de volta.
func _ao_sair_da_vila() -> void:
	## Sair da masmorra pela saida repovoa a gruta: a proxima descida comeca
	## cheia de novo.
	if _vila != null and Vilas.e_masmorra(_vila.id):
		_vencidos_na_masmorra.erase(_vila.id)
	if _vila != null:
		_vila.queue_free()
		_vila = null
	if hud != null:
		hud.visible = true
	mapa_mundi.visible = true
	_abrir_mapa()


## Esc no mapa devolve ao acampamento, e nao a lugar nenhum. Tela que se fecha
## para o vazio e a mesma familia de defeito que tela sem rota de entrada.
func _ao_fechar_mundo() -> void:
	## GRAVA AO SAIR DO MAPA (item 3.5 da lista do beta, 29/10/2026). O save era
	## escrito na vitória, na troca de arma, na compra e na rede — nunca ao
	## andar. Meia hora atravessando o mundo e fechar o jogo perdia o caminho
	## andado, porque a região só ia para o disco na próxima gravação de outra
	## coisa.
	_gravar_partida()
	if acampamento != null:
		acampamento.abrir(_loadout)


## Volta da preparação para o acampamento. Existe porque a preparação não
## abre mais a rede: quem chegou até aqui e percebeu que quer mexer numa
## build precisa de um caminho de volta, e não de um beco.
func _voltar_ao_acampamento() -> void:
	prep.fechar()
	## Desistir na preparação larga a luta combinada. Sem isto o grupo do
	## encontro ficava guardado e aparecia na batalha seguinte, noutro campo.
	_grupo_do_encontro.clear()
	if not _volta_masmorra.is_empty():
		_voltar_a_masmorra(false)
		return
	if not _volta_historia.is_empty():
		_voltar_da_historia(false)
		return
	if acampamento != null:
		acampamento.abrir(_loadout)


## --- Rede de progressão ---

## Abre a rede de um personagem escolhido na preparação. A rede fica numa
## camada acima da preparação, então voltar dela cai de volta na lista em
## vez de cair na batalha que ainda nem começou.
## Abre a rede DESTRAVADA, a partir do acampamento. É o único caminho em
## que o jogador anda na rede: dentro da batalha ela abre em consulta.
## O baú deste personagem.
func _abrir_bau_de(quem: String) -> void:
	bau.abrir(_loadout, quem)


## A arma mudou de mão: grava e redesenha quem estiver na tela.
##
## Gravar na hora, e não ao sair, é de propósito: equipamento é a decisão mais
## barata do jogo, e perder meia hora de arrumação porque o jogo fechou de
## um jeito que o save não esperava é o tipo de perda que ninguém perdoa.
func _ao_trocar_arma() -> void:
	_loadout.salvar()
	if acampamento != null and acampamento.aberto():
		acampamento.revalidar()


func _ao_fechar_bau() -> void:
	if acampamento != null and acampamento.aberto():
		acampamento.revalidar()


func _abrir_rede_de(nome: String) -> void:
	if rede == null or _loadout == null:
		return
	rede.abrir(_loadout, nome, false)


## `consulta` liga o modo só-leitura. O padrão é `true` porque o único caminho
## do JOGADOR até aqui é de dentro da batalha; as capturas da tela de edição
## passam `false` de propósito.
func _abrir_rede(consulta := true) -> void:
	if rede == null or _loadout == null:
		return
	hud.fechar_menu()
	hud.esconder_descricao()
	## A cena para de responder enquanto a rede está aberta. Sem isso a batalha
	## continuaria escutando teclas por baixo e o cursor do mapa andaria junto
	## com o cursor da rede.
	_estado = Estado.ESPERA
	cam.travar(true)
	rede.abrir(_loadout, batalha.atual.unit_name if batalha.atual != null else "", consulta)


func _ao_fechar_rede() -> void:
	## Fechou a rede com uma tela de preparo aberta atrás: volta para ela,
	## e não para uma batalha que ainda nem foi montada. O acampamento vem
	## primeiro porque é dele que a rede abre destravada.
	if acampamento != null and acampamento.aberto():
		acampamento.revalidar()
		return
	if prep != null and prep.aberto():
		prep.revalidar()
		return
	if batalha == null or batalha.fase == TacticsBattle.Fase.FIM:
		return
	hud.mostrar_unidade(batalha.atual)
	## Volta exatamente para onde o jogador estava: se ele ainda não moveu, para
	## o passo; se já moveu, para o menu de ações.
	if batalha.atual != null and batalha.atual.moved:
		_entrar_menu()
	else:
		_entrar_mover()


## Reconstrói cada aliado vivo a partir do loadout novo, sem interromper a
## batalha. É o que faz a promessa da tela valer: trocar build ali muda o número
## aqui, no mesmo turno, sem reiniciar nada.
##
## A vida e a ânima são preservadas em PROPORÇÃO, não em valor absoluto. Trocar
## para uma build de mais HP com o valor absoluto preservado deixaria o
## personagem ferido sem motivo; preservar a proporção mantém a situação tática
## que o jogador construiu.
func _aplicar_progressao() -> void:
	if batalha == null or _loadout == null:
		return
	for u in batalha.aliados:
		if not u.is_alive():
			continue
		var razao_hp := u.hp / maxf(1.0, u.max_hp)
		var razao_mp := u.mp / maxf(1.0, u.max_mp)
		var paleta_antiga := u.palette_key

		var novo := UnitFactory.do_personagem(u.unit_name, _loadout.nivel,
			_loadout.progresso_de(u.unit_name), _loadout.arma_de(u.unit_name))

		u.role_name = novo.role_name
		u.max_hp = novo.max_hp
		u.max_mp = novo.max_mp
		u.atk = novo.atk
		u.def = novo.def
		u.mat = novo.mat
		u.mdf = novo.mdf
		u.agi = novo.agi
		u.luk = novo.luk
		u.move_range = novo.move_range
		u.attack_range = novo.attack_range
		u.palette_key = novo.palette_key
		u.resistencias = novo.resistencias
		u.definir_habilidades(novo.skills)
		u.hp = clampf(roundf(razao_hp * u.max_hp), 1.0, u.max_hp)
		u.mp = clampf(roundf(razao_mp * u.max_mp), 0.0, u.max_mp)

		if u.palette_key != paleta_antiga:
			_refazer_modelo(u)

	hud.mostrar_unidade(batalha.atual)


## Troca o modelo 3D quando a build muda de paleta. O modelo é montado uma vez
## no `montar`, então mudar a aparência exige um nó novo — mas a posição na
## grade é da unidade, não do nó, e por isso nada se perde.
func _refazer_modelo(u: TacticalUnit) -> void:
	var velho: UnitSprite3D = _sprites.get(u, null)
	if velho != null:
		velho.queue_free()
	var s := UnitSprite3D.new()
	_mundo.add_child(s)
	s.montar(u, terreno)
	s.marcar_ativo(u == batalha.atual and not _sem_hud)
	_sprites[u] = s


## --- Entrada ---

func _unhandled_input(evento: InputEvent) -> void:
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if evento is InputEventKey and evento.pressed and not evento.echo:
		_tecla(evento as InputEventKey)
	elif evento is InputEventMouseButton and evento.pressed:
		_clique(evento as InputEventMouseButton)
	elif evento is InputEventMouseMotion:
		var m := evento as InputEventMouseMotion
		## Botão do meio segurado ARRASTA o campo, e nesse gesto o ponteiro não
		## mira casa nenhuma — senão o cursor correria atrás da mão.
		if m.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			if _pode_mexer_camera():
				cam.arrastar_pixels(m.relative, get_viewport().get_visible_rect().size.y)
			return
		_apontar(m.position)


func _tecla(e: InputEventKey) -> void:
	## Qualquer tecla acorda a câmera do passeio, mesmo as que não fazem nada
	## aqui — se o jogador voltou ao teclado, ele voltou ao jogo.
	cam.acordar()

	## Q e E giravam o tabuleiro um quarto de volta. Saíram por pedido do
	## cliente em 11/09/2026: a câmera não gira mais, em cena nenhuma. Quem
	## muda de direção é o PERSONAGEM, pelo estado `ENCARAR` — ver
	## `TacticsCamera`, seção "A câmera não gira".
	## Shift com seta é a CÂMERA, e não o cursor. A câmera lê a tecla SEGURADA
	## em `_process`, para andar enquanto a mão estiver nela; aqui só se impede
	## que o mesmo toque mova o cursor junto.
	if e.shift_pressed and e.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT,
			KEY_W, KEY_A, KEY_S, KEY_D]:
		return

	match e.keycode:
		KEY_C, KEY_HOME:
			_centrar_camera()
			return
		KEY_PAGEUP, KEY_EQUAL, KEY_KP_ADD:
			_mexer_no_zoom(-ZOOM_TECLA)
			return
		KEY_PAGEDOWN, KEY_MINUS, KEY_KP_SUBTRACT:
			_mexer_no_zoom(ZOOM_TECLA)
			return
		KEY_0, KEY_KP_0:
			## Volta ao enquadramento de jogo sem mexer no arraste. `C` devolve o
			## olhar a quem joga; isto devolve a DISTÂNCIA. São dois gestos
			## diferentes e o jogador pode querer um sem o outro.
			if _pode_mexer_camera():
				cam.zoom_padrao()
				hud.avisar(cam.rotulo_do_zoom(), Color(0.80, 0.86, 0.95))
			return
		KEY_P:
			## Atalho direto para CONSULTAR a rede. O menu de ações tem o mesmo
			## item; quem já sabe onde ele fica não deveria passar pelo menu.
			if _estado != Estado.ESPERA or batalha.atual != null:
				_abrir_rede()
			return

	var passo := Vector2i.ZERO
	match e.keycode:
		KEY_UP, KEY_W: passo = Vector2i(0, 1)
		KEY_DOWN, KEY_S: passo = Vector2i(0, -1)
		KEY_LEFT, KEY_A: passo = Vector2i(-1, 0)
		KEY_RIGHT, KEY_D: passo = Vector2i(1, 0)

	if passo != Vector2i.ZERO:
		## Andando, a seta é lida SEGURADA em `_process`. Tratar o toque aqui
		## também daria um passo a mais no quadro em que a tecla desce.
		if _estado == Estado.MOVER:
			return
		if _estado == Estado.MENU:
			hud.mover_selecao(-passo.y if passo.y != 0 else 0)
		elif _estado == Estado.ENCARAR:
			_virar_escolhendo(cam.direcao_de_tela(passo))
		else:
			_mover_cursor(cam.direcao_de_tela(passo))
		return

	match e.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _estado == Estado.MENU:
				hud.confirmar()
			else:
				_confirmar()
		KEY_ESCAPE, KEY_BACKSPACE:
			_cancelar()


## UM passo do herói da vez, em coordenadas de GRADE (a tradução da seta para a
## grade é de quem chama). Pública pelo mesmo motivo da `VilaCena.andar_para`:
## uma ferramenta que não possa dar um passo só confere atalhos.
##
## Só entra em casa do azul do começo do turno, livre, e alcançável DIRETO — um
## degrau alto ao lado não vira um desvio de três casas. Recusado, o herói vira
## para o lado pedido mesmo assim: é como ele se alinha com quem está colado.
## Onde a SETA põe o herói, ou a casa dele mesmo se aquela seta não leva a lugar
## nenhum. É a regra do passo livre, num lugar só.
##
## ATRAVESSA O ALIADO e para na primeira casa livre daquela direção.
##
## Cliente, 30/09/2026: "os personagens não andam". Medido na masmorra, o Lu saía
## em (4,16) com as QUATRO vizinhas ocupadas por aliados — e o azul prometendo
## vinte casas na mesma hora. Zero passos possíveis: ele ficava respirando
## enquanto a seta era apertada.
##
## A causa não era a arrumação do grupo; era as duas contas do movimento
## discordarem. A área azul sai de `passagem_livre`, que deixa atravessar aliado
## e só barra inimigo; o passo pela seta exigia a casa VIZINHA livre. Cercado de
## amigos, o herói via vinte casas azuis e não alcançava nenhuma — a tela
## prometia uma escolha que não existia.
##
## Agora o passo acompanha o azul: escorrega por cima de quantos aliados houver
## na direção pedida e para na primeira casa vaga. Quem decide se a casa vale
## continua sendo o azul do começo do turno (`mover_para` cobra
## `alcance.paradas`), então isto não dá movimento de graça — gasta o caminho
## inteiro. Inimigo continua parando o passo, e ninguém termina em cima de
## ninguém: o destino é sempre uma casa livre.
##
## É pública e separada de `andar_para` porque a cobrança que prende esta regra
## no lugar — para toda casa azul existe uma sequência de setas que chega nela —
## precisa PERGUNTAR onde a seta leva sem mover ninguém. Uma conferência que
## reescrevesse a conta concordaria consigo mesma para sempre, inclusive no dia
## em que a do jogo mudasse.
func casa_da_seta(u: TacticalUnit, de: Vector2i, dir: Vector2i) -> Vector2i:
	if batalha == null or u == null or dir == Vector2i.ZERO:
		return de
	var destino := de + dir
	## O limite é a diagonal do mapa: sem ele, uma direção em que a passagem
	## nunca falha viraria laço infinito num quadro de jogo.
	var limite := batalha.grid.width + batalha.grid.height
	while limite > 0 and batalha.grid.dentro(destino) \
			and not batalha.grid.livre(destino) \
			and batalha.grid.passagem_livre(u, destino - dir, destino):
		destino += dir
		limite -= 1
	if not batalha.tiles_de_movimento().has(destino) or not batalha.grid.livre(destino) \
			or not batalha.grid.passagem_livre(u, destino - dir, destino):
		return de
	return destino


func andar_para(dir: Vector2i) -> bool:
	if _estado != Estado.MOVER or batalha == null or batalha.atual == null or dir == Vector2i.ZERO:
		return false
	var u := batalha.atual
	var s: UnitSprite3D = _sprites.get(u)
	if s == null or s.andando():
		return false
	u.facing = dir
	var de := u.cell
	var destino := casa_da_seta(u, de, dir)
	if destino == de:
		return false
	var rota := batalha.mover_para(destino)
	## Passo a passo a rota tinha duas casas sempre. Escorregando por cima de
	## aliados ela tem uma por casa atravessada, e é ela que a caminhada anima.
	if rota.size() < 2:
		return false
	if _demo_andar and Snapshot.tira_pedida():
		_demo_andar = false
		_gravar_tira_do_golpe()
	s.andar(rota, true)
	_cursor = destino
	overlay.mover_cursor(destino)
	hud.mostrar_unidade(u)
	return true


## Enter ou Esc andando: abre as ações onde o herói está.
func _abrir_acoes_andando() -> void:
	var u := batalha.atual
	if u == null or (_sprites.has(u) and (_sprites[u] as UnitSprite3D).andando()):
		return
	if not batalha.mover_para(u.cell).is_empty():
		_entrar_menu()


## Move o cursor um tile, respeitando a borda do mapa.
func _mover_cursor(d: Vector2i) -> void:
	if _estado != Estado.MOVER and _estado != Estado.MIRAR:
		return
	var novo := _cursor + d
	if not batalha.grid.dentro(novo):
		return
	_cursor = novo
	overlay.mover_cursor(_cursor)
	if _estado == Estado.MIRAR:
		_atualizar_mira()
	else:
		var sob := batalha.grid.ocupante(_cursor)
		hud.mostrar_unidade(sob if sob != null else batalha.atual)
		_previa_de_alcance()


## --- Ponteiro ---

func _apontar(pos_tela: Vector2) -> void:
	var c: Variant = _celula_sob(pos_tela)
	if c == null or _estado == Estado.ESPERA or _estado == Estado.FIM:
		return
	## Escolhendo a direção, apontar VIRA em vez de mover o cursor: mirar um
	## lado com o mouse é mais direto do que somar setas até chegar nele.
	if _estado == Estado.ENCARAR:
		cam.acordar()
		if _encarando != null and c != _encarando.cell:
			_encarando.olhar_para(c)
			_pintar_encarar()
		return
	if c == _cursor:
		return
	cam.acordar()
	_cursor = c
	overlay.mover_cursor(_cursor)
	if _estado == Estado.MIRAR:
		_atualizar_mira()
	else:
		var sob := batalha.grid.ocupante(_cursor)
		hud.mostrar_unidade(sob if sob != null else batalha.atual)
		_previa_de_alcance()


func _clique(e: InputEventMouseButton) -> void:
	cam.acordar()
	## A roda aproxima e afasta. Vem antes do resto porque um giro de roda chega
	## como clique, e sem esta saída ele cairia no "não é o esquerdo" e seria
	## jogado fora.
	if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_mexer_no_zoom(-ZOOM_RODA if e.button_index == MOUSE_BUTTON_WHEEL_UP else ZOOM_RODA)
		return
	if e.button_index == MOUSE_BUTTON_RIGHT:
		_cancelar()
		return
	if e.button_index != MOUSE_BUTTON_LEFT:
		return
	var c: Variant = _celula_sob(e.position)
	if c == null:
		return
	if _estado == Estado.ENCARAR:
		if _encarando != null and c != _encarando.cell:
			_encarando.olhar_para(c)
		_fechar_encarar()
		return
	_cursor = c
	overlay.mover_cursor(_cursor)
	_confirmar()


## Raio da câmera até o tile sob o ponteiro. A posição precisa ser convertida
## para dentro do SubViewport, senão o raio sai do lugar errado — o campo é
## desenhado em resolução menor que a janela.
func _celula_sob(pos_tela: Vector2):
	var camera := _mundo.get_camera_3d()
	if camera == null:
		return null
	var escala := Vector2(_mundo.size) / get_viewport().get_visible_rect().size
	var p := pos_tela * escala

	var de := camera.project_ray_origin(p)
	var para := de + camera.project_ray_normal(p) * 200.0
	var consulta := PhysicsRayQueryParameters3D.create(de, para)
	## O mundo do SubViewport só existe depois do primeiro quadro dele. Mexer
	## o mouse antes disso chamava `direct_space_state` em nulo e enchia o
	## console de erro — barulho que esconde erro de verdade.
	var espaco := _mundo.world_3d.direct_space_state if _mundo.world_3d != null else null
	if espaco == null:
		return null
	var achado := espaco.intersect_ray(consulta)
	if achado.is_empty():
		return null
	var corpo = achado.get("collider", null)
	if corpo == null or not corpo.has_meta("celula"):
		return null
	return corpo.get_meta("celula")


## Converte um ponto do mundo na coordenada da JANELA. Inverso de `_celula_sob`:
## `unproject_position` devolve pixel do SubViewport, que e MENOR que a janela,
## e sem desfazer a escala o menu ancoraria encolhido para o canto superior
## esquerdo. Devolve `Vector2.INF` quando nao ha para onde projetar.
func _ponto_de_tela(p: Vector3) -> Vector2:
	var camera := _mundo.get_camera_3d() if _mundo != null else null
	if camera == null or not camera.is_inside_tree():
		return Vector2.INF
	## Atras da camera `unproject_position` devolve numero sem sentido — e ele
	## nao avisa. Perguntar antes e mais barato que descobrir na captura.
	if camera.is_position_behind(p):
		return Vector2.INF
	var janela := get_viewport().get_visible_rect().size
	if janela.x <= 0.0 or janela.y <= 0.0 or _mundo.size.x <= 0:
		return Vector2.INF
	var escala := Vector2(_mundo.size) / janela
	return camera.unproject_position(p) / escala


## Cola o menu de acao em quem age agora. Fora do turno do jogador nao ha "quem
## age" nenhum, e o menu volta ao canto.
func _ancorar_menu_na_unidade() -> void:
	var u := batalha.atual if batalha != null else null
	if u == null or not u.is_alive() or terreno == null:
		hud.desancorar_menu()
		return
	var pos := _ponto_de_tela(terreno.topo(u.cell))
	if pos == Vector2.INF:
		hud.desancorar_menu()
		return
	hud.ancorar_menu(pos)


## --- Câmera ociosa ---

## Mantém a lista de pontos que o passeio pode escolher olhar. Sem isto a câmera
## passearia em torno do centro geométrico e nunca mostraria ninguém.
func _atualizar_candidatos_camera() -> void:
	var pontos: Array = []
	for u in _sprites.keys():
		if u.is_alive():
			pontos.append(terreno.topo(u.cell))
	cam.definir_candidatos(pontos)


func _process(delta: float) -> void:
	_espera_do_rumo -= delta
	if _espera_do_rumo <= 0.0:
		_espera_do_rumo = 0.25
		_atualizar_rumo()
	## Manche segurado repete na lista, como a seta. Só em menu: quem anda já o
	## lê a cada quadro, e receberia as duas coisas (ver `Controles.bombear`).
	if _ha_menu_aberto():
		Controles.bombear()
	## Shift + setas (ou WASD) arrastam a câmera enquanto estiverem seguradas.
	## Lido a cada quadro, e não por evento, pelo mesmo motivo da caminhada da
	## vila: evento de tecla dá um toque só, e a câmera tem de andar enquanto a
	## mão estiver na tecla. Ver `TacticsCamera.arrastar`.
	if Controles.canonica_segurada(KEY_SHIFT) and _pode_mexer_camera():
		var d := Vector2.ZERO
		if Controles.canonica_segurada(KEY_LEFT) or Controles.canonica_segurada(KEY_A):
			d.x -= 1.0
		if Controles.canonica_segurada(KEY_RIGHT) or Controles.canonica_segurada(KEY_D):
			d.x += 1.0
		if Controles.canonica_segurada(KEY_UP) or Controles.canonica_segurada(KEY_W):
			d.y -= 1.0
		if Controles.canonica_segurada(KEY_DOWN) or Controles.canonica_segurada(KEY_S):
			d.y += 1.0
		if d != Vector2.ZERO:
			cam.arrastar(d.normalized() * TacticsCamera.ARRASTE_VEL * delta)

	## ANDAR PELAS SETAS (cliente, 13/09/2026): o herói da vez anda casa a casa
	## enquanto a seta estiver segurada, como na vila — sem cursor e sem Enter
	## para confirmar destino. O passo seguinte só é pedido quando o anterior
	## acaba, então segurar não encavala passos.
	if _estado == Estado.MOVER and not Controles.canonica_segurada(KEY_SHIFT) \
			and batalha != null and batalha.atual != null and _sprites.has(batalha.atual):
		var quem: UnitSprite3D = _sprites[batalha.atual]
		if quem.andando():
			cam.focar_unidade(quem.base_no_chao())
		else:
			var seta := Vector2i.ZERO
			if Controles.canonica_segurada(KEY_UP) or Controles.canonica_segurada(KEY_W):
				seta = Vector2i(0, 1)
			elif Controles.canonica_segurada(KEY_DOWN) or Controles.canonica_segurada(KEY_S):
				seta = Vector2i(0, -1)
			elif Controles.canonica_segurada(KEY_LEFT) or Controles.canonica_segurada(KEY_A):
				seta = Vector2i(-1, 0)
			elif Controles.canonica_segurada(KEY_RIGHT) or Controles.canonica_segurada(KEY_D):
				seta = Vector2i(1, 0)
			if seta != Vector2i.ZERO:
				andar_para(cam.direcao_de_tela(seta))

	## O passeio só é permitido quando ninguém está agindo. A trava precisa
	## espelhar o estado nos DOIS sentidos: se ela só ligasse, o estado ESPERA do
	## primeiro quadro travaria a câmera para sempre e o passeio nunca começaria.
	cam.travar(_estado == Estado.ESPERA)
	if cam.esta_passeando():
		## Durante o passeio a lista precisa acompanhar quem ainda está vivo.
		_atualizar_candidatos_camera()
	## A etiqueta de ação se apaga quando o estado deixa de ser MIRAR, e isso é
	## conferido AQUI e não nas saídas.
	##
	## Sai-se da mira por dez portas — confirmou, cancelou, o alvo morreu, o
	## turno passou, a batalha acabou —, e uma limpeza escrita em cada porta é
	## uma limpeza que a décima primeira porta vai esquecer. Uma etiqueta
	## esquecida fica flutuando sobre um campo em que ninguém está mirando nada,
	## e o jogador não tem como saber que ela mente.
	if _estado != Estado.MIRAR and _rotulo_acao != null:
		_limpar_rotulo_de_acao()

	## O menu acompanha quem age, todo quadro.
	##
	## Ancorar so na abertura nao basta: `focar_unidade` move a camera POR
	## ANIMACAO, entao no quadro em que o menu abre o boneco ainda esta onde
	## estava antes. A caixa nascia num lugar e o dono dela ia parar noutro.
	if hud != null and hud.menu_aberto():
		_ancorar_menu_na_unidade()


## Afasta ou aproxima e DIZ na tela em que ponto ficou.
##
## O aviso existe porque a faixa do zoom é grande desde 23/09/2026 — vai do
## corpo inteiro ao campo inteiro — e num gesto de roda o jogador perde a conta
## de onde está. O texto some sozinho; a câmera, não.
func _mexer_no_zoom(delta: float) -> void:
	if not _pode_mexer_camera():
		return
	var antes := cam.rotulo_do_zoom()
	cam.aproximar(delta)
	var agora := cam.rotulo_do_zoom()
	if agora != antes:
		hud.avisar(agora, Color(0.80, 0.86, 0.95))


## Se o jogador pode mexer na câmera agora: batalha de pé, vez de alguém do
## grupo, e nenhuma tela por cima. Durante o turno inimigo e durante a animação
## (`ESPERA`) a câmera é da cena, que precisa mostrar o golpe.
func _pode_mexer_camera() -> bool:
	if cam == null or batalha == null or batalha.terminou():
		return false
	if _estado == Estado.ESPERA or _estado == Estado.FIM:
		return false
	if rede != null and rede.aberto():
		return false
	return hud == null or not hud.status_aberto()


## Devolve o olhar a quem está jogando. É a mesma chamada do começo do turno.
func _centrar_camera() -> void:
	if batalha == null or batalha.atual == null or not _pode_mexer_camera():
		return
	cam.focar_unidade(terreno.topo(batalha.atual.cell))


## --- Captura para conferência ---

## Suporte às capturas de tela que uso para verificar o resultado visual, já que
## a janela do jogo não pode ser inspecionada de fora.
## A tira do golpe roda em paralelo com a animação, e não antes dela: ela
## precisa fotografar os quadros ENQUANTO eles acontecem. Por isso é uma função
## separada, chamada sem `await`, que só no fim encerra o jogo.
func _gravar_tira_do_golpe() -> void:
	await Snapshot.gravar_tira(self, Snapshot.tira_prefixo(),
		Snapshot.tira_quantos(), Snapshot.tira_cada())
	get_tree().quit(0)


func _rodar_demo_se_pedida() -> void:
	if Snapshot.tira_pedida() and not _demo_golpe:
		var atraso := float(Snapshot.arg("--demo-atraso", "0"))
		if atraso > 0.0:
			await get_tree().create_timer(atraso).timeout
		Snapshot.gravar_tira(self, Snapshot.tira_prefixo(),
			Snapshot.tira_quantos(), Snapshot.tira_cada())
	elif Snapshot.pedido() and not _tem_gatilho_proprio():
		await get_tree().create_timer(float(Snapshot.arg("--snap-atraso", "2.5"))).timeout
		Snapshot.capturar_e_sair(self)


## Alguns modos de conferencia disparam a captura de dentro do momento que
## interessa (o clarao da magia, a tela de vitoria). Nesses, a captura por
## cronometro tem que ficar calada — senao ela fotografa o comeco da partida e
## some com o jogo antes de a cena acontecer.
func _tem_gatilho_proprio() -> bool:
	return _demo_auto or _demo_magia or _demo_critico or _demo_golpe or _demo_andar


## --- A história andando: vilas pintadas, a carroça e o Capítulo I ----------

## As duas lutas que a história pede. Os grupos foram MEDIDOS no nível em que o
## jogador chega (`tools/MedeAberturaDoCapitulo.gd`): a da estrada dura umas 2
## rodadas e ensina; a do capítulo dura umas 13 e deixa o grupo com ~60% da vida.
const LUTAS_DA_HISTORIA := {
	"estrada": {"campo": "passo", "grupo": ["Eco_Comum", "Eco_Comum", "Eco_Comum"]},
	"c1_linha_que_falta": {"campo": "passo",
		"grupo": ["Colosso_Elite", "Eco_Comum", "Eco_Comum"]},
}


func _abrir_vila_pintada(id: String, tela := "", onde := Vector2.INF) -> void:
	mapa_mundi.visible = false
	if hud != null:
		hud.visible = false
	_pintada = VilaPintada.new()
	_pintada.name = "VilaPintada"
	add_child(_pintada)
	_pintada.progresso = _loadout.mundo
	_pintada.campanha = _loadout.campanha
	_pintada.saiu.connect(_ao_sair_da_pintada)
	_pintada.progresso_mudou.connect(_gravar_partida)
	_pintada.gesto.connect(_ao_gesto_da_vila)
	_pintada.montar(id, _lider_do_grupo(), tela, onde)
	if tela == "":
		_cena_da_chegada_pintada()


func _fechar_vila_pintada() -> void:
	_depois_da_fala = Callable()
	if _pintada != null:
		_pintada.queue_free()
		_pintada = null


func _ao_sair_da_pintada() -> void:
	_fechar_vila_pintada()
	if hud != null:
		hud.visible = true
	_abrir_mapa()


## A cena da campanha que este lugar deve, se deve alguma. No Passo ela espera o
## largo: é lá que o Cartógrafo está, e o grupo chega pela guarita.
func _cena_da_chegada_pintada() -> void:
	if _pintada == null or _loadout.campanha == null:
		return
	if _modo_conferencia() and not OS.get_cmdline_user_args().has("--demo-cena"):
		return
	var campanha := _loadout.campanha
	if _pintada.id == RumoDaCampanha.CAMPINA:
		if campanha.comecou() and not campanha.cena_vista(RumoDaCampanha.CENA_DA_CAMPINA):
			_contar_na_vila(RumoDaCampanha.CENA_DA_CAMPINA, _pintada.reunir)
		return
	if _pintada.id == RumoDaCampanha.PASSO and _pintada.qual != "praca":
		return
	var cena := GatilhosDaCampanha.cena_de_chegada(_pintada.id, campanha)
	if cena != "":
		_contar_na_vila(cena)
		return
	var missao := GatilhosDaCampanha.missao_de_chegada(_pintada.id, campanha)
	if missao != "" and _contar_na_vila(FalasDaCampanha.cena_de_inicio(missao)):
		campanha.abrir_missao(missao)
		_gravar_partida()


## Uma conversa da campanha dentro da vila, marcada como vista.
func _contar_na_vila(cena: String, depois := Callable()) -> bool:
	if _pintada == null or not _pintada.abrir_cena(FalasDaCampanha.conversa(cena)):
		return false
	_depois_da_fala = depois
	_loadout.campanha.ver_cena(cena)
	_gravar_partida()
	return true


func _ao_gesto_da_vila(gesto: String) -> void:
	match gesto:
		"fala_terminou":
			var depois := _depois_da_fala
			_depois_da_fala = Callable()
			if depois.is_valid():
				depois.call()
		"chegou_praca":
			_cena_da_chegada_pintada()
		"carroca":
			if _loadout.campanha.cena_vista(RumoDaCampanha.CENA_DA_CARROCEIRA):
				_perguntar_da_carroca()
			else:
				_contar_na_vila(RumoDaCampanha.CENA_DA_CARROCEIRA, _perguntar_da_carroca)
		"viajar:sim":
			_partir_na_carroca()
		"mirante":
			if _loadout.campanha.cena_vista(RumoDaCampanha.CENA_DO_MIRANTE):
				_perguntar_da_estrada_nova()
			else:
				_contar_na_vila(RumoDaCampanha.CENA_DO_MIRANTE, _perguntar_da_estrada_nova)
		"descer:sim":
			_lutar_pela_historia(RumoDaCampanha.CAPITULO_UM)


func _perguntar_da_carroca() -> void:
	_pintada.perguntar("viajar", "Subir na carroça e ir para o Passo das Caravanas?",
		[{"id": "sim", "texto": "Subir na carroça"}, {"id": "nao", "texto": "Ainda não"}])


func _perguntar_da_estrada_nova() -> void:
	_pintada.perguntar("descer", "Descer até a estrada nova? Lá embaixo vai ter luta.",
		[{"id": "sim", "texto": "Descer agora"}, {"id": "nao", "texto": "Ainda não"}])


func _partir_na_carroca() -> void:
	var campanha := _loadout.campanha
	if campanha.cena_vista(RumoDaCampanha.CENA_DEPOIS_DA_ESTRADA):
		_fechar_vila_pintada()
		_abrir_vila_pintada(RumoDaCampanha.PASSO)
		return
	## Quem perdeu a luta da estrada e tenta de novo já ouviu a cena.
	if campanha.cena_vista(RumoDaCampanha.CENA_DA_ESTRADA):
		_lutar_pela_historia("estrada")
		return
	_contar_em_quadro(RumoDaCampanha.CENA_DA_ESTRADA, func() -> void:
		_contar_em_quadro("cin03_como_lutar", func() -> void:
			campanha.ver_cena(RumoDaCampanha.CENA_DA_ESTRADA)
			_lutar_pela_historia("estrada")))


func _lutar_pela_historia(luta: String) -> void:
	var dados: Dictionary = LUTAS_DA_HISTORIA[luta]
	var lugar := _pintada.lugar_do_grupo()
	_volta_historia = {"luta": luta, "vila": _pintada.id,
		"tela": lugar["tela"], "em": lugar["em"]}
	_fechar_vila_pintada()
	if hud != null:
		hud.visible = true
	_veio_do_mapa = false
	_mapa_id = String(dados["campo"])
	_grupo_do_encontro.assign(dados["grupo"])
	Som.tocar("encontro")
	prep.abrir(_loadout)


## Depois da luta da história. Derrota (ou desistência na preparação) devolve ao
## lugar de onde se saiu, e a mesma conversa oferece a luta de novo.
func _voltar_da_historia(vitoria: bool) -> void:
	var volta := _volta_historia
	_volta_historia = {}
	_mapa_id = ""
	if vitoria and String(volta["luta"]) == "estrada":
		_contar_em_quadro(RumoDaCampanha.CENA_DEPOIS_DA_ESTRADA, func() -> void:
			_loadout.campanha.ver_cena(RumoDaCampanha.CENA_DEPOIS_DA_ESTRADA)
			_gravar_partida()
			_abrir_vila_pintada(RumoDaCampanha.PASSO))
		return
	_abrir_vila_pintada(String(volta["vila"]), String(volta["tela"]), Vector2(volta["em"]))
	if vitoria:
		_fechar_o_capitulo(String(volta["luta"]))


## O fim de um capítulo: a conversa do depois, o fecho, e só então ele conta como
## fechado. Fechar antes da conversa perderia a cena de quem saísse no meio.
func _fechar_o_capitulo(capitulo: String) -> void:
	var fim := func() -> void:
		_loadout.campanha.fechar_capitulo(capitulo)
		_gravar_partida()
		Som.tocar("rumo")
		if TelaFimDaDemo.e_demo():
			fim_da_demo.abrir()
	var fecho := func() -> void:
		if capitulo != RumoDaCampanha.CAPITULO_UM \
				or not _contar_na_vila(RumoDaCampanha.CENA_DO_FECHO, fim):
			fim.call()
	if not _contar_na_vila(FalasDaCampanha.cena_pos_batalha(capitulo), fecho):
		fecho.call()


func _ao_escolher_no_fim_da_demo(id: String) -> void:
	match id:
		"creditos":
			fim_da_demo.fechar()
			_abrir_creditos()
		"titulo":
			fim_da_demo.fechar()
			_ao_voltar_ao_titulo()
		_:
			fim_da_demo.fechar()


func _abrir_creditos() -> void:
	creditos.abrir()


## Créditos abertos do fim da demo voltam para ele; os do título, para o título.
func _ao_fechar_creditos() -> void:
	if titulo != null and not titulo.aberto() and _pintada != null:
		fim_da_demo.abrir()


## A faixa com o próximo passo, só onde o jogador está livre para andar.
func _atualizar_rumo() -> void:
	if faixa_de_rumo == null or mapa_mundi == null:
		return
	var rumo := RumoDaCampanha.atual(_loadout.campanha) if _loadout != null else {}
	mapa_mundi.rumo = String(rumo.get("regiao", ""))
	var andando := mapa_mundi.visible or _porto != null or _pintada != null
	if _porto != null and (bool(_porto.call("falando")) or bool(_porto.call("no_balcao"))):
		andando = false
	if _pintada != null and _pintada.ocupada():
		andando = false
	for tela: Node in [titulo, prep, acampamento, pausa, opcoes, bau, rede, fim_da_demo]:
		if tela != null and bool(tela.call("aberto")):
			andando = false
	if (abertura != null and abertura.aberta()) or (creditos != null and creditos.visible):
		andando = false
	if andando:
		faixa_de_rumo.mostrar(String(rumo.get("texto", "")))
	else:
		faixa_de_rumo.esconder()


func _ha_menu_aberto() -> bool:
	for tela: Node in [titulo, prep, acampamento, pausa, opcoes, bau, rede, fim_da_demo]:
		if tela != null and bool(tela.call("aberto")):
			return true
	if _pintada != null and _pintada.ocupada() and not _pintada.hud.caixa.aberta():
		return true
	return hud != null and hud.visible and hud.menu_aberto()
