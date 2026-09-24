class_name TacticalUnit
extends RefCounted

## Uma unidade em campo na batalha tática. Junta a ficha (que vem dos
## Resources originais do projeto — CharacterData/ClassData e EnemyData) com o
## estado volátil da batalha: onde está na grade, para onde olha e o que já
## fez neste turno.
##
## Fica em RefCounted de propósito: a unidade é dado puro. Quem desenha é o
## UnitSprite3D, quem arbitra é o TacticsBattle. Assim dá para rodar uma
## batalha inteira sem abrir janela, que é como os testes rodam.

signal hp_changed(atual: float, maximo: float)
signal mp_changed(atual: float, maximo: float)
signal exp_changed(atual: int, necessario: int)
signal morreu()
signal subiu_de_nivel(novo: int)

## --- Identidade ---
var unit_name: String = ""
## Id da build atribuida pelo jogador. Vazio nos inimigos, que nao tem build.
var build_id: String = ""
## Rotulo mostrado no HUD: o nome da build nos aliados, a familia nos inimigos.
var role_name: String = ""
var is_ally: bool = false
## Nos INIMIGOS, a função em campo (ver `Bestiario.PAPEIS`). Vazio nos
## aliados, cujo papel é a build que o jogador escolheu.
var papel: String = ""

## Semente de aparência. Tudo que é desenhado (sprite, retrato, paleta) sai
## daqui, então a mesma unidade fica idêntica entre execuções.
var visual_seed: int = 0
var palette_key: String = "guerreiro"

## --- Identidade pessoal ---
##
## Estes três campos vêm de `Identidades` e NÃO da build. É o que faz o
## personagem continuar sendo ele mesmo quando o jogador troca o papel dele
## na formacão: a build decide os números, a identidade decide a arma que ele
## empunha, o adereço pelo qual ele é reconhecido de longe e o traço que muda
## o jeito de jogá-lo. Vazio nos inimigos, que caem no visual da família.
var arma: String = ""
## Id da arma EQUIPADA (ver `Armory`), ou vazio quando a pessoa está com a
## arma de identidade. `arma` acima é o DESENHO; este é o item.
##
## São dois campos e não um porque o desenho também existe para quem nunca
## equipou nada — e porque a batalha pergunta pelo item (elemento do golpe)
## enquanto o sprite pergunta pelo desenho.
var arma_id: String = ""
var adereco: String = ""
## Id do traço (ver as constantes de `Identidades`). Lido em `UnitFactory`,
## em `TacticalCombat` e em `TacticsBattle`, conforme o momento em que o
## efeito precisa acontecer.
var traco: String = ""


## Se este traço é o desta unidade. Função em vez de comparação solta para o
## resto do código não precisar saber que é uma string.
func tem_traco(qual: String) -> bool:
	return traco != "" and traco == qual


## --- Progressão ---
var level: int = 1
var exp_total: int = 0
var exp_reward: int = 0

## Os itens que ESTA unidade carrega (ids de `Inventory.CATALOGO`).
##
## E do inimigo: o lado do jogador usa a bolsa do grupo (`Inventory`), que e
## compartilhada. Um bicho nao tem bolsa de grupo — o que ele tem e o que esta
## no bolso dele, e acaba quando acaba. Cliente, 23/09/2026.
var itens_carregados: Array[String] = []


## Gasta um item do bolso. Devolve falso quando nao havia — e aí quem chamou
## nao pode encenar o uso.
func gastar_item(id: String) -> bool:
	var i := itens_carregados.find(id)
	if i < 0:
		return false
	itens_carregados.remove_at(i)
	return true

## --- Atributos derivados do nível ---
var max_hp: float = 1.0
var hp: float = 1.0
var max_mp: float = 0.0
var mp: float = 0.0
var atk: float = 0.0
var def: float = 0.0
var mat: float = 0.0
var mdf: float = 0.0
var agi: float = 0.0
var luk: float = 0.0

## Todas as habilidades disponiveis: a da build primeiro, depois as que a rede
## de progressao concedeu. `skill` continua apontando para a principal, para o
## codigo antigo (IA, inimigos, testes) nao precisar mudar de uma vez.
var skills: Array[TacticalSkill] = []


## Registra a lista e mantem `skill` sincronizada com a primeira.
func definir_habilidades(lista: Array[TacticalSkill]) -> void:
	skills = lista
	skill = lista[0] if not lista.is_empty() else null


## --- Estado na grade ---
var cell: Vector2i = Vector2i.ZERO
## Direção que o corpo encara. Só as quatro cardeais — é uma grade tática.
var facing: Vector2i = Vector2i(0, 1)
var move_range: int = 4
var attack_range: int = 1

## Consumidos dentro do turno da unidade e devolvidos em `iniciar_turno`.
## `moved` quer dizer "o movimento desta rodada foi GASTO", e ele é gasto por
## atacar, por conjurar e por Aguardar, mesmo sem a unidade sair do lugar. É o
## que fecha o turno, e está certo assim.
var moved: bool = false
var acted: bool = false

## `andou` quer dizer outra coisa: a unidade MUDOU DE CASA nesta rodada.
##
## Os dois eram o mesmo campo, e isso matou a MURALHA do Kobbin inteira.
##
## O traço vale quarenta por cento de defesa "enquanto ele não tiver andado", e
## a conta lia `not moved`. Só que `moved` vira verdadeiro assim que ele faz
## QUALQUER coisa — inclusive **Aguardar**, que é o comando cujo propósito
## inteiro é segurar posição. Como o inimigo ataca depois do turno dele, o
## bônus nunca estava ligado na hora em que precisava estar: o traço que define
## o jeito de jogar o personagem valia zero em cem por cento das batalhas.
##
## Achado medindo, e não lendo: uma simulação de 200 batalhas contou 1198
## turnos do Kobbin e ZERO em postura de guarda. Nenhum teste pegava, porque
## todos perguntavam o que a fórmula faz com `moved` e nenhum perguntava se
## `moved` significa o que o traço precisa que ele signifique.
var andou: bool = false

## Ficha de origem. Nos aliados serve so para retrato e texto; os numeros vem
## todos da build. Nos inimigos e a fonte de verdade.
var source: Resource = null

## A unica habilidade da unidade, ja resolvida na criacao. Guardada aqui em vez
## de consultada por classe porque quem decide o que a unidade sabe fazer e a
## build, e a build pode mudar entre batalhas.
var skill: TacticalSkill = null

## Resistencia por elemento: multiplicador do dano recebido. Ausente = 1.0.
var resistencias: Dictionary = {}

## id de habilidade -> turnos que faltam para poder usar de novo.
var _recargas: Dictionary = {}

## Condições temporais penduradas nesta unidade. Ver `Condicoes`.
var condicoes: Array[Condicoes.Ativa] = []

## Os atributos como eram ANTES de qualquer condição.
##
## `atk`, `def`, `mat`, `mdf` e `agi` continuam sendo os valores EFETIVOS, e
## é de propósito: há cento e quarenta e três lugares no projeto lendo esses
## campos direto — combate, HUD, IA, ferramentas de conferência — e trocar
## todos por uma chamada de método seria uma reescrita grande com um ganho
## nenhum, com a certeza de esquecer algum e criar um lugar onde o bônus
## simplesmente não vale.
##
## Então o empurrão é aplicado NO CAMPO, e a base fica guardada aqui para
## poder desfazer. O retrato é tirado tarde, na primeira condição que chega,
## porque até lá a build e a rede ainda estão mexendo nos números — tirar cedo
## congelaria a ficha antes de ela ficar pronta.
var _base_atributos: Dictionary = {}


func is_alive() -> bool:
	return hp > 0.0


## O turno acaba quando a unidade já andou e já agiu — ou quando ela escolhe
## Aguardar, que marca as duas coisas de uma vez.
func turno_terminado() -> bool:
	return moved and acted


func iniciar_turno() -> void:
	moved = false
	acted = false
	## A provocação queima no COMEÇO do turno de quem provocou, e não no fim.
	##
	## É o que faz "provoca 2" querer dizer duas rodadas inteiras de inimigo: ele
	## grita no turno dele, a provocação atravessa o turno de todo mundo, e só
	## encolhe quando a vez volta para ele. Descontar no fim do próprio turno
	## apagaria o grito antes de qualquer inimigo ter chance de responder a ele.
	provocando = maxi(0, provocando - 1)
	## `andou` só zera aqui, e não no fim do turno: ele precisa continuar valendo
	## durante os turnos dos OUTROS, que é exatamente quando a Muralha é lida.
	andou = false
	girar_recargas()
	## Sede de Trevas (Vicent; a constante ainda se chama MARE, do nome antigo):
	## 8% do MP de volta a cada turno DELE.
	##
	## Fica no começo do turno, e não no fim da rodada, porque é assim que
	## o jogador conta o tempo — em turnos dele, como as recargas. E é
	## percentual do MÁXIMO, então investir em MP na rede também aumenta a
	## reposição: o traço cresce junto com a build em vez de virar migalha.
	if tem_traco(Identidades.MARE) and max_mp > 0.0:
		recuperar_mp(maxf(1.0, roundf(max_mp * 0.08)))


## Turnos que ainda restam de provocação. Enquanto for maior que zero, a IA
## inimiga prefere bater NESTA unidade — ver `TacticsAI.PESO_PROVOCADO`.
var provocando: int = 0


func encerrar_turno() -> void:
	moved = true
	acted = true


## --- Condições temporárias ---

## Pendura uma condição. Reaplicar a mesma RENOVA a duração e fica com o poder
## maior dos dois; não empilha.
##
## Empilhar seria o caminho óbvio e é o errado: dois venenos viram quatro,
## quatro viram oito, e a conta de dano deixa de caber na cabeça de quem joga.
## Renovar mantém a decisão interessante — reenvenenar tem valor, e não tem
## valor infinito.
func aplicar_condicao(id: String, poder: float, turnos := -1) -> bool:
	if not is_alive() or not Condicoes.existe(id):
		return false
	var r := Condicoes.receita(id)
	var dura: int = turnos if turnos > 0 else int(r.get("turnos", 1))
	for a: Condicoes.Ativa in condicoes:
		if a.id == id:
			a.turnos = maxi(a.turnos, dura)
			a.poder = maxf(a.poder, poder)
			_recalcular_atributos()
			return true
	condicoes.append(Condicoes.Ativa.new(id, dura, poder))
	_recalcular_atributos()
	return true


func tem_condicao(id: String) -> bool:
	for a: Condicoes.Ativa in condicoes:
		if a.id == id:
			return true
	return false


func limpar_condicoes(so_ruins := true) -> int:
	var antes := condicoes.size()
	var sobra: Array[Condicoes.Ativa] = []
	for a: Condicoes.Ativa in condicoes:
		if so_ruins and Condicoes.eh_boa(a.id):
			sobra.append(a)
	condicoes = sobra
	_recalcular_atributos()
	return antes - condicoes.size()


## Roda o relógio de todas as condições e devolve o dano total sofrido.
##
## Quem chama é `TacticsBattle`, no começo do turno da vítima, e não aqui
## dentro de `iniciar_turno`: o dano precisa passar por `_aplicar`, que é quem
## sabe anunciar número na tela e derrubar quem chegou a zero. Veneno que mata
## em silêncio é a mesma regra invisível de sempre.
func girar_condicoes() -> float:
	var total := 0.0
	var sobra: Array[Condicoes.Ativa] = []
	for a: Condicoes.Ativa in condicoes:
		total += Condicoes.fatia_de_dano(a, self)
		a.turnos -= 1
		if a.turnos > 0:
			sobra.append(a)
	condicoes = sobra
	_recalcular_atributos()
	return total


## Reaplica todos os modificadores sobre a base. Chamado sempre que a lista
## muda — nunca incrementalmente, porque somar e subtrair empurrão a cada
## evento acumula erro de arredondamento e, depois de uma batalha longa, o
## atributo não volta ao que era.
func _recalcular_atributos() -> void:
	if _base_atributos.is_empty():
		for nome: String in Condicoes.STATS:
			_base_atributos[nome] = get(nome)
	for nome: String in Condicoes.STATS:
		var v: float = float(_base_atributos[nome])
		for a: Condicoes.Ativa in condicoes:
			var r := Condicoes.receita(a.id)
			if String(r.get("familia", "")) != Condicoes.MODIFICADOR:
				continue
			if String(r.get("stat", "")) != nome:
				continue
			v *= float(r.get("fator", 1.0))
		if Condicoes.INTEIROS.has(nome):
			set(nome, maxi(int(Condicoes.INTEIROS[nome]), int(floor(v))))
		else:
			set(nome, v)


## --- Dano e cura ---

func receber_dano(quanto: float) -> float:
	if not is_alive():
		return 0.0
	var antes := hp
	hp = maxf(0.0, hp - quanto)
	hp_changed.emit(hp, max_hp)
	if hp <= 0.0:
		morreu.emit()
	return antes - hp


func curar(quanto: float) -> float:
	if not is_alive():
		return 0.0
	var antes := hp
	hp = minf(max_hp, hp + quanto)
	hp_changed.emit(hp, max_hp)
	return hp - antes


func gastar_mp(quanto: float) -> bool:
	if mp < quanto:
		return false
	mp -= quanto
	mp_changed.emit(mp, max_mp)
	return true


func recuperar_mp(quanto: float) -> void:
	mp = minf(max_mp, mp + quanto)
	mp_changed.emit(mp, max_mp)


## --- Experiência ---

## Curva quadrática suave: subir cedo é rápido, subir tarde custa. Fica em
## função para o HUD conseguir desenhar a barra sem saber a fórmula.
static func exp_para_nivel(nivel: int) -> int:
	return int(round(24.0 * pow(float(nivel), 1.55)))


func exp_no_nivel() -> int:
	return exp_total - exp_para_nivel(level)


func exp_do_nivel() -> int:
	return exp_para_nivel(level + 1) - exp_para_nivel(level)


func exp_ratio() -> float:
	var faixa := exp_do_nivel()
	if faixa <= 0:
		return 0.0
	return clampf(float(exp_no_nivel()) / float(faixa), 0.0, 1.0)


## Devolve quantos níveis subiu, para a cena saber se toca o aviso de nível.
func ganhar_exp(quanto: int) -> int:
	if quanto <= 0 or not is_alive():
		return 0
	exp_total += quanto
	var subiu := 0
	while exp_total >= exp_para_nivel(level + 1):
		level += 1
		subiu += 1
		subiu_de_nivel.emit(level)
	exp_changed.emit(exp_no_nivel(), exp_do_nivel())
	return subiu


func hp_ratio() -> float:
	return clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0)


func mp_ratio() -> float:
	if max_mp <= 0.0:
		return 0.0
	return clampf(mp / max_mp, 0.0, 1.0)


## --- Direção ---

## Encara o alvo pela componente dominante. Diagonal não existe na grade, então
## a maior das duas distâncias decide; empate favorece a horizontal, que é a
## leitura mais clara num sprite de perfil.
func olhar_para(alvo: Vector2i) -> void:
	var d := alvo - cell
	if d == Vector2i.ZERO:
		return
	if absi(d.x) >= absi(d.y):
		facing = Vector2i(signi(d.x), 0)
	else:
		facing = Vector2i(0, signi(d.y))


## --- Resistencia e recarga ---

## Multiplicador do dano deste elemento sobre esta unidade. 0 = imune.
func resistencia_a(elemento: String) -> float:
	return float(resistencias.get(elemento, Elements.NEUTRO))


## Turnos que ainda faltam. Zero significa pronta para usar.
func recarga_de(id: String) -> int:
	return int(_recargas.get(id, 0))


func pronta(s: TacticalSkill) -> bool:
	return s == null or s.eh_item or recarga_de(s.id) <= 0


func iniciar_recarga(s: TacticalSkill) -> void:
	if s == null or s.eh_item or s.recarga <= 0:
		return
	_recargas[s.id] = s.recarga


## Desconta um turno de cada recarga. Chamado no inicio do turno da unidade, e
## nao no fim da rodada, para a espera ser contada em turnos DELA — que e como o
## jogador conta.
func girar_recargas() -> void:
	for id in _recargas.keys():
		_recargas[id] = maxi(0, int(_recargas[id]) - 1)
		if int(_recargas[id]) <= 0:
			_recargas.erase(id)
