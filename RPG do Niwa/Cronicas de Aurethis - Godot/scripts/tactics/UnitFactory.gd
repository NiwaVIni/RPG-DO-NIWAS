class_name UnitFactory
extends RefCounted

## Monta as unidades de campo.
##
## Aliados: nome e retrato vêm do personagem; TUDO que é mecânica vem da build
## escolhida pelo jogador. O `class_data` dos .tres é ignorado de propósito no
## modo tático — se a ficha continuasse mandando nos atributos, escolher build
## seria enfeite.
##
## Inimigos: continuam vindo do bestiário (EnemyData), porque ali a ficha É o
## design. O jogador não monta inimigo.

const CHARACTER_DIR := "res://data/characters/"
const ENEMY_DIR := "res://data/enemies/"


## `progresso` e opcional: sem ele a unidade sai so com o que a build da, que e
## exatamente o comportamento de antes da rede existir. Com ele, os nos entram
## por cima.
static func do_personagem(nome: String, build_id: String, nivel: int,
		progresso: CharacterProgress = null) -> TacticalUnit:
	var build := BuildLibrary.obter(build_id)
	var u := TacticalUnit.new()
	u.unit_name = nome
	u.build_id = build.id
	u.role_name = build.nome
	u.is_ally = true
	u.level = maxi(1, nivel)
	u.exp_total = TacticalUnit.exp_para_nivel(u.level)

	for stat in ["mhp", "mmp", "atk", "def", "mat", "mdf", "agi", "luk"]:
		var valor := roundf(BuildLibrary.base_de(stat, u.level) * build.fator(stat))
		match stat:
			"mhp": u.max_hp = valor
			"mmp": u.max_mp = valor
			"atk": u.atk = valor
			"def": u.def = valor
			"mat": u.mat = valor
			"mdf": u.mdf = valor
			"agi": u.agi = valor
			"luk": u.luk = valor
	u.hp = u.max_hp
	u.mp = u.max_mp

	u.move_range = build.mobilidade
	u.attack_range = build.alcance
	u.palette_key = build.paleta
	u.definir_habilidades(_habilidades(build, progresso))
	## A resistencia vem da build, nao da pessoa: e mais uma coisa que a
	## escolha do jogador decide, e nao a ficha do personagem.
	u.resistencias = Elements.tabela_de_build(build.id)
	u.visual_seed = _semente(nome)
	u.facing = Vector2i(0, -1)

	## A rede entra DEPOIS da build. A ordem importa: o no da rede soma um valor
	## fixo, entao aplicá-lo antes faria o multiplicador da build ampliá-lo, e um
	## mesmo no renderia o dobro em quem estivesse na build certa.
	_aplicar_rede(u, progresso)

	## O .tres serve para retrato e texto de tela, não para número.
	u.source = _carregar_personagem(nome)
	return u


## Soma os nos de atributo da rede. Valores fixos, nunca percentuais: o jogador
## precisa conseguir olhar "+5 Golpe" e achar esse 5 na ficha.
static func _aplicar_rede(u: TacticalUnit, progresso: CharacterProgress) -> void:
	if progresso == null:
		return
	var b := progresso.bonus()
	u.max_hp += float(b.get("mhp", 0))
	u.max_mp += float(b.get("mmp", 0))
	u.atk += float(b.get("atk", 0))
	u.def += float(b.get("def", 0))
	u.mat += float(b.get("mat", 0))
	u.mdf += float(b.get("mdf", 0))
	u.agi += float(b.get("agi", 0))
	u.luk += float(b.get("luk", 0))
	u.move_range += int(b.get("mobilidade", 0))
	u.attack_range += int(b.get("alcance", 0))
	u.hp = u.max_hp
	u.mp = u.max_mp


## Monta a lista de habilidades: a da build primeiro, as da rede depois, com as
## passivas aplicadas por cima de todas.
static func _habilidades(build: TacticalBuild,
		progresso: CharacterProgress) -> Array[TacticalSkill]:
	var lista: Array[TacticalSkill] = []
	var principal := build.skill()
	if principal != null:
		lista.append(principal)

	if progresso != null:
		for sid in progresso.habilidades():
			var d: Variant = NodeCatalog.HABILIDADES.get(sid, null)
			if d != null:
				lista.append(TacticalSkill.criar(d))

		## As passivas so existem se mudarem um numero visivel na ficha. Sao
		## aplicadas a TODAS as habilidades, inclusive a da build — passiva que
		## valesse so para o que veio da rede seria uma pegadinha.
		if progresso.tem_passiva("economia"):
			for s2 in lista:
				s2.custo_mp = maxf(1.0, roundf(s2.custo_mp * 0.8))
		if progresso.tem_passiva("projecao"):
			for s3 in lista:
				s3.alcance_max += 1

	return lista


static func do_inimigo(ed: EnemyData) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.source = ed
	u.unit_name = ed.enemy_name
	u.role_name = ed.family
	u.is_ally = false
	u.level = maxi(1, ed.level)
	u.exp_reward = ed.exp_reward

	u.max_hp = ed.mhp
	u.max_mp = ed.mmp
	u.atk = ed.atk
	u.def = ed.def
	u.mat = ed.mat
	u.mdf = ed.mdf
	u.agi = ed.agi
	u.luk = ed.luk
	u.hp = u.max_hp
	u.mp = u.max_mp

	## Corpo grande anda menos; corpo sem corpo alcança mais longe. Sai da
	## família, que é o que o bestiário do GDD define.
	u.move_range = 3 if ed.family in ["Colossos", "Guardioes de Pedra"] else 4
	u.attack_range = 2 if ed.family in ["Ecos", "Espiritos"] else 1
	u.palette_key = "inimigo_" + ed.family.to_lower().replace(" ", "_")
	u.skill = TacticalSkillbook.da_familia(ed.family)
	u.resistencias = Elements.tabela_de_familia(ed.family)
	u.visual_seed = _semente(ed.enemy_name)
	u.facing = Vector2i(0, 1)
	return u


## Monta o grupo inteiro a partir do loadout do jogador.
static func party_do_loadout(l: PartyLoadout) -> Array[TacticalUnit]:
	var saida: Array[TacticalUnit] = []
	for nome in l.ordem:
		saida.append(do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome)))
	return saida


static func _carregar_personagem(nome: String) -> Resource:
	var caminho := CHARACTER_DIR + nome + ".tres"
	if not ResourceLoader.exists(caminho):
		return null
	return load(caminho)


static func carregar_inimigos(ids: Array) -> Array[TacticalUnit]:
	var saida: Array[TacticalUnit] = []
	for id in ids:
		var caminho := ENEMY_DIR + String(id) + ".tres"
		if not ResourceLoader.exists(caminho):
			push_warning("Inimigo não encontrado: " + caminho)
			continue
		saida.append(do_inimigo(load(caminho) as EnemyData))
	return saida


## Hash estável do nome (FNV-1a). Serve de semente de aparência: o mesmo
## personagem sai idêntico em toda execução, sem eu precisar guardar isso.
static func _semente(texto: String) -> int:
	var h := 2166136261
	for i in range(texto.length()):
		h = (h ^ texto.unicode_at(i)) * 16777619
		h = h & 0x7FFFFFFF
	return h
