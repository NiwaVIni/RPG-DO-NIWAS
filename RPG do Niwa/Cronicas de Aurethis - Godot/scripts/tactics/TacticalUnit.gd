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

## Semente de aparência. Tudo que é desenhado (sprite, retrato, paleta) sai
## daqui, então a mesma unidade fica idêntica entre execuções.
var visual_seed: int = 0
var palette_key: String = "guerreiro"

## --- Progressão ---
var level: int = 1
var exp_total: int = 0
var exp_reward: int = 0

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
var moved: bool = false
var acted: bool = false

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


func is_alive() -> bool:
	return hp > 0.0


## O turno acaba quando a unidade já andou e já agiu — ou quando ela escolhe
## Aguardar, que marca as duas coisas de uma vez.
func turno_terminado() -> bool:
	return moved and acted


func iniciar_turno() -> void:
	moved = false
	acted = false
	girar_recargas()


func encerrar_turno() -> void:
	moved = true
	acted = true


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
