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


## Passo de cada família do bestiario. Fora daqui, 4.
const PASSO_DA_FAMILIA := {
	"Chefes": 3,
	"Guardioes de Pedra": 2,
	"Geleiformes": 3,
	"Wyrms": 4,
	"Feras da Mare": 5,
	"Trapaceiros das Sombras": 5,
	"Espiritos Elementais": 4,
	"Ecos": 3,

	## As dezesseis novas. O passo é a primeira coisa que o jogador aprende de
	## um bicho — antes do nome e antes da ficha —, então ele é escolhido para
	## SEPARAR as famílias, e não para ficar todo mundo no meio da faixa.
	##
	## Os dois extremos são de propósito: o Fungo anda 1 e a Alcateia anda 6.
	## Nenhuma das oito antigas ocupava nenhuma das duas pontas, e uma faixa em
	## que ninguém está na ponta é uma faixa que não separa nada.
	"Fungos da Mata": 1,
	"Afogados": 2,
	"Ossada": 4,
	"Salteadores da Enseada": 4,
	"Vespario": 5,
	"Asas da Falesia": 5,
	"Cardume": 5,
	"Alcateia da Nevoa": 6,

	## Chefe anda como a parentela dele, e não mais devagar por ser grande. Um
	## chefe lento demais se resolve andando para trás, que é o defeito que o
	## Colosso já tem (passo 3) e que o `arremesso` teve de ir remendar depois.
	"Mae Esporo": 2,
	"Coroa Afogada": 3,
	"Cantor de Pedra": 2,
	"Contramestre": 4,
	"Boca da Enseada": 4,
	"Rei Vespa": 5,
	"Wyrm Branca": 5,
	"Alcateia de Grahl": 6,

	## As quatro do fim do jogo (02/10/2026). O passo separa os quatro trechos
	## antes de qualquer outra coisa, pela mesma razão das dezesseis acima — e
	## nenhuma delas repete o passo da família que vai aparecer ao lado dela:
	##
	##   Areia Cantante (IV) anda 3 ao lado da Ossada, que anda 4;
	##   Vigia de Bronze (V) anda 4, gente de armadura, como os Salteadores;
	##   Ferro Doente (VI) anda 2 — minério que se arrasta, e por isso tem o
	##     tanque mais duro das vinte: quem é lento precisa valer a espera;
	##   Forja Viva (VII) anda 5, a brasa que corre, no teto das não-chefes.
	"Areia Cantante": 3,
	"Vigia de Bronze": 4,
	"Ferro Doente": 2,
	"Forja Viva": 5,
}

## Quem alcança de longe com o ATAQUE BÁSICO — não com a habilidade.
##
## Era uma lista escrita no meio da linha (`if ed.family in [...]`), com duas
## famílias dentro. Vinte e quatro famílias depois, uma lista embutida numa
## condição é o lugar onde alguém esquece de acrescentar a família nova e nada
## avisa: o bicho voador nasce tendo de encostar para bater.
##
## Voa ou atira: são as duas razões aceitas aqui. O Fungo tem alcance 3 porque
## ele anda 1 — sem isso ele seria um alvo parado que nunca chega em ninguém.
const ALCANCE_BASICO := {
	"Ecos": 2,
	"Espiritos Elementais": 2,
	"Asas da Falesia": 2,
	"Vespario": 2,
	"Fungos da Mata": 3,
	"Salteadores da Enseada": 2,
	"Cantor de Pedra": 3,
	"Rei Vespa": 2,
	"Wyrm Branca": 2,
	"Mae Esporo": 3,
	"Coroa Afogada": 3,

	## O Vigia de Bronze atira porque a arma dele é a lança — "voa ou atira"
	## continua sendo a régua, e lança é a segunda. As outras três linhagens
	## novas brigam de perto e por isso NÃO estão aqui: o Ferro Doente anda 2 e
	## alcance de longe por cima faria um bicho sem contrapartida nenhuma.
	"Vigia de Bronze": 2,
}


## `progresso` e opcional: sem ele a unidade sai so com o que a build da, que e
## exatamente o comportamento de antes da rede existir. Com ele, os nos entram
## por cima.
## `arma_id` é o que o jogador equipou (ver `Armory`). Vazio significa "a arma
## de identidade" — e continua sendo o padrão, para todo chamador antigo
## (testes, folhas de contato, prévia de slot) sair exatamente como saía.
static func do_personagem(nome: String, nivel: int,
		progresso: CharacterProgress = null, arma_id: String = "",
		vestes: Array = [], desgaste: Dictionary = {}) -> TacticalUnit:
	## O CORPO vem da pessoa, e não do menu.
	##
	## Não há mais build para escolher: o cliente tirou o sistema em 13/09/2026
	## (ADR-004). A curva, a mobilidade, o alcance e a paleta saem de
	## `Identidades.PERFIL`, e a ÂNCORA (resistência e habilidade extra) é fixa
	## por pessoa, em `Identidades.ancora`. `build_id` na unidade continua
	## gravado, e é sempre o da âncora.
	##
	## Nome sem identidade (ferramenta, nome desconhecido) cai na build padrão:
	## nunca teve perfil para consultar.
	var build := BuildLibrary.obter(Identidades.ancora(nome) \
		if Identidades.tem(nome) else BuildLibrary.PADRAO)
	var tem_perfil := Identidades.tem(nome)
	var u := TacticalUnit.new()
	u.unit_name = nome
	u.build_id = build.id
	u.role_name = NodeCatalog.classe_do_grid(nome) if tem_perfil else build.nome
	u.is_ally = true
	u.level = maxi(1, nivel)
	u.exp_total = TacticalUnit.exp_para_nivel(u.level)

	for stat in ["mhp", "mmp", "atk", "def", "mat", "mdf", "agi", "luk"]:
		var fator := Identidades.fator(nome, stat) if tem_perfil else build.fator(stat)
		var valor := roundf(BuildLibrary.base_de(stat, u.level) * fator)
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

	var perfil := Identidades.perfil(nome)
	u.move_range = int(perfil.get("mobilidade", build.mobilidade))
	u.attack_range = int(perfil.get("alcance", build.alcance))
	u.palette_key = String(perfil.get("paleta", build.paleta))
	## Arma, adereço e traço são da PESSOA — e agora a curva, a mobilidade, o
	## alcance, a cor e o papel também são. O que sobrou da build está na
	## ÂNCORA: a tabela de resistência e a habilidade extra, que são conteúdo
	## escrito e não número de ficha.
	u.arma = Identidades.arma(nome, "")
	u.adereco = Identidades.adereco(nome, "")
	u.traco = Identidades.traco(nome)
	_aplicar_arma_de_identidade(u)
	## A arma equipada entra por cima da de identidade, e só se houver uma.
	## Vem ANTES da rede de propósito: os nós somam valor fixo e as passivas
	## multiplicam o resultado, então a arma precisa já estar na conta quando
	## a porcentagem passar — senão equipar tarde renderia menos que equipar
	## cedo, e nada na tela explicaria por quê.
	_equipar(u, arma_id)
	## Armadura e acessório, pela mesma regra e no mesmo ponto da conta: antes
	## da rede, para as passivas multiplicarem o que eles somam.
	for veste: Variant in vestes:
		_vestir(u, String(veste))
	u.hp = u.max_hp
	u.mp = u.max_mp
	u.definir_habilidades(_habilidades(build, progresso, nome))
	## NINGUÉM do elenco tem resistência elemental. Decisão do cliente,
	## 11/09/2026: os elementos saem do jogo.
	##
	## Aqui havia `u.resistencias = Elements.tabela_de_build(build.id)`, e era o
	## único lugar em que o elemento de um golpe virava número contra um herói.
	## `resistencias` fica vazio, `resistencia_a()` devolve neutro para tudo, e
	## a conta de dano passa reto.
	##
	## O dicionário continua existindo e continua podendo ser preenchido à mão —
	## ver `Elements`. É assim que as invocações do Lucca, que são a única
	## exceção que o cliente manteve, ainda podem ter elemento.
	u.visual_seed = _semente(nome)
	u.facing = Vector2i(0, -1)

	## A rede entra DEPOIS da curva. A ordem importa: o nó da rede soma um valor
	## fixo, então aplicá-lo antes faria o multiplicador do perfil ampliá-lo, e
	## um mesmo nó renderia mais em quem tivesse a curva mais alta.
	_aplicar_rede(u, progresso)

	## Os traços que mexem na FICHA entram aqui, depois de build, rede e
	## passivas. Os que só se sabem no momento do golpe moram em
	## `TacticalCombat`; os que dependem do turno, em `TacticsBattle`.
	_aplicar_traco(u)

	## O DESGASTE entra POR ÚLTIMO, e num lugar só.
	##
	## Esta função enche HP e MP em vários pontos — depois da curva, depois das
	## vestes, depois da rede, e o traço da Maré enche de novo ao mexer no máximo.
	## Isso está certo: cada um desses passos MUDA o máximo, e encher antes
	## deixaria a barra parada no valor antigo.
	##
	## Por isso o desgaste não desliga aqueles enchimentos — ele entra depois de
	## todos. Caçar os seis seria depender da ordem de aplicação em seis lugares,
	## e a ordem muda toda vez que alguém acrescenta um modificador de máximo.
	## Aqui o máximo já é o final, e não há ordem para acertar.
	_aplicar_desgaste(u, desgaste)

	## O .tres serve para retrato e texto de tela, não para número.
	u.source = _carregar_personagem(nome)
	return u


## Põe o herói no estado em que a última batalha o deixou. Dicionário vazio —
## quem nunca lutou, e todo caminho que não passa pelo mundo — entra cheio.
##
## A conta é com FRAÇÃO porque é assim que `ProgressoMundo` guarda (ver a nota
## de lá): fração não tem como ficar acima do máximo, e é por construção que
## trocar uma veste por outra de menos Vida não deixa o herói com mais pontos do
## que ele pode ter.
static func _aplicar_desgaste(u: TacticalUnit, desgaste: Dictionary) -> void:
	if desgaste.is_empty():
		return
	if desgaste.has("hp"):
		u.hp = clampf(float(desgaste["hp"]), 0.0, 1.0) * u.max_hp
	if desgaste.has("mp"):
		u.mp = clampf(float(desgaste["mp"]), 0.0, 1.0) * u.max_mp


## Põe a arma equipada na mão da unidade: troca o DESENHO e soma os números.
##
## O desenho é o ponto todo do sistema de armas: o cliente pediu que trocar
## arco por espada apareça no personagem. Como a chave do cache de sprite já
## inclui `u.arma`, mudar esta string é o suficiente para o tabuleiro inteiro
## — parado, andando, atacando e no retrato — mostrar a arma nova.
##
## Id desconhecido cai de volta na arma de identidade em vez de deixar a
## unidade desarmada: save antigo citando arma removida é caso normal, e
## sprite sem arma lê como desenho quebrado.
static func _equipar(u: TacticalUnit, arma_id: String) -> void:
	if arma_id == "" or not Armory.tem(arma_id):
		return
	u.arma_id = arma_id
	var desenho := Armory.visual(arma_id)
	if desenho != "":
		u.arma = desenho
	u.atk += float(Armory.modificador(arma_id, "atk"))
	u.mat += float(Armory.modificador(arma_id, "mat"))
	u.def += float(Armory.modificador(arma_id, "def"))
	u.mdf += float(Armory.modificador(arma_id, "mdf"))
	u.agi += float(Armory.modificador(arma_id, "agi"))
	u.luk += float(Armory.modificador(arma_id, "luk"))
	u.attack_range += Armory.modificador(arma_id, "alcance")
	u.move_range += Armory.modificador(arma_id, "mobilidade")
	## Piso de 1: uma arma pesada não pode zerar o passo nem o alcance. Uma
	## unidade com alcance 0 não consegue atacar nada, e a tela não teria
	## como dizer que a culpa é da espada.
	u.attack_range = maxi(1, u.attack_range)
	u.move_range = maxi(1, u.move_range)


## Armadura e acessório: só número, nunca desenho. Id de arma aqui é ignorado
## — a arma tem lugar próprio, e somá-la duas vezes seria o bug do baú.
static func _vestir(u: TacticalUnit, id: String) -> void:
	var lugar := Armory.slot(id)
	if lugar == "" or lugar == Armory.ARMA:
		return
	u.max_hp += float(Armory.modificador(id, "mhp"))
	u.max_mp += float(Armory.modificador(id, "mmp"))
	u.atk += float(Armory.modificador(id, "atk"))
	u.mat += float(Armory.modificador(id, "mat"))
	u.def += float(Armory.modificador(id, "def"))
	u.mdf += float(Armory.modificador(id, "mdf"))
	u.agi += float(Armory.modificador(id, "agi"))
	u.luk += float(Armory.modificador(id, "luk"))
	u.attack_range = maxi(1, u.attack_range + Armory.modificador(id, "alcance"))
	u.move_range = maxi(1, u.move_range + Armory.modificador(id, "mobilidade"))


## Armas pessoais não passam pelo `Armory`, porque não ocupam baú. Ainda assim,
## quando a identidade é claramente de distância, o ataque básico precisa ler
## como distância no tabuleiro.
static func _aplicar_arma_de_identidade(u: TacticalUnit) -> void:
	match u.arma:
		"pistola":
			u.attack_range = maxi(u.attack_range, 3)
		"rifle":
			u.attack_range = maxi(u.attack_range, 4)
		"violao":
			u.attack_range = maxi(u.attack_range, 3)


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

	## As passivas de atributo entram DEPOIS dos nós, e em porcentagem.
	## A ordem importa: aplicadas antes, elas multiplicariam só a curva da
	## build e o jogador não veria o ganho crescer conforme a rede anda.
	_aplicar_passivas_de_atributo(u, progresso)

	## Só depois de tudo somado: encher a barra antes deixaria HP e MP
	## parados no valor antigo e a unidade nasceria com a barra pela metade.
	u.hp = u.max_hp
	u.mp = u.max_mp


## Passivas que mexem em número da ficha. Cada uma multiplica UM atributo, e
## a porcentagem é lida em cima do total já somado (curva da build + nós da
## rede), que é o que faz a passiva valer mais em quem investiu naquilo.
##
## Toda passiva de `NodeCatalog.PASSIVAS` precisa de efeito real — aqui ou em
## `_habilidades`. `ProgressionTests` percorre a tabela inteira e reprova
## qualquer uma que não mude nada.
static func _aplicar_passivas_de_atributo(u: TacticalUnit,
		progresso: CharacterProgress) -> void:
	if progresso.tem_passiva("reserva_funda"):
		u.max_mp = roundf(u.max_mp * 1.15)
	if progresso.tem_passiva("folego_longo"):
		u.max_hp = roundf(u.max_hp * 1.12)
	if progresso.tem_passiva("couraca_batida"):
		u.def = roundf(u.def * 1.12)
	if progresso.tem_passiva("foco_aceso"):
		u.mat = roundf(u.mat * 1.12)
	if progresso.tem_passiva("sangue_frio"):
		u.luk = roundf(u.luk * 1.15)


## Monta a lista de habilidades: a da build primeiro, as da rede depois, com as
## passivas aplicadas por cima de todas.
static func _habilidades(build: TacticalBuild,
		progresso: CharacterProgress, nome := "") -> Array[TacticalSkill]:
	var lista: Array[TacticalSkill] = []
	## A ASSINATURA vem primeiro, antes até da habilidade da build.
	##
	## A ordem é a prova da promessa: seja qual for a build, a primeira
	## linha do menu depois de Atacar é sempre a habilidade daquela pessoa.
	## Se ela viesse depois, uma build com muitos nós de rede empurraria a
	## assinatura para o fim da lista e o personagem sumiria dentro do papel.
	##
	## Quem é só a rede (o Lucca: invocações e Atacar) não leva assinatura nem
	## a habilidade da âncora. Ver `NodeCatalog.SO_HABILIDADES_DA_REDE`.
	## Quem é só a rede chega com a habilidade inicial dele, no lugar da
	## assinatura que ele não tem. Ver `NodeCatalog.HABILIDADE_INICIAL`.
	if NodeCatalog.so_habilidades_da_rede(nome):
		var de_partida := NodeCatalog.habilidade_inicial(nome)
		if de_partida != "":
			var d0 := NodeCatalog.habilidade_do_grid(de_partida)
			if not d0.is_empty():
				lista.append(TacticalSkill.criar(d0))
	if not NodeCatalog.so_habilidades_da_rede(nome):
		var propria := Identidades.assinatura(nome)
		if propria != null:
			lista.append(propria)
		var principal := build.skill()
		if principal != null:
			lista.append(principal)

	if progresso != null:
		for sid in progresso.habilidades():
			var d: Dictionary = NodeCatalog.habilidade_do_grid(sid)
			if d.is_empty():
				continue
			## Sem repetir a de partida: quando a roda acende o nó do Duende, ele
			## não pode virar duas linhas iguais no menu.
			var ja_tem := false
			for s_atual: TacticalSkill in lista:
				ja_tem = ja_tem or s_atual.id == String(d.get("id", sid))
			if not ja_tem:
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
		## Recarga um turno menor, nunca abaixo de zero. Vale mais nas
		## habilidades caras, que é onde a espera realmente pesa.
		if progresso.tem_passiva("cadencia"):
			for s4 in lista:
				s4.recarga = maxi(0, s4.recarga - 1)

	## SÓ O REGER CURA — e a régua é a FORÇA, não a procedência.
	##
	## Este é o ÚNICO filtro de cura do kit, e ele roda no FIM da montagem, sobre
	## tudo que entrou: assinatura, âncora, roda e cântico. Um filtro por porta
	## perde a porta que alguém abrir amanhã, e este arquivo já perdeu duas.
	##
	## ## A HISTÓRIA, porque ela explica o número
	##
	## O cliente pegou jogando em 23/09/2026 que o Bill curava. A cura não estava
	## na roda nem na assinatura dele — vinha da ÂNCORA (`vigilia`, o Bálsamo de
	## Vaelthar, poder 1,50), que a build soma a todo mundo. O teste que existia
	## percorria as TABELAS e nunca a unidade montada, então a âncora passava por
	## baixo dele: ficha montada não é o .tres.
	##
	## Em 30/09 fechou-se a terceira porta, a RODA — o filtro rodava antes dela e
	## o que a roda acendia entrava sem ninguém olhar. E aí apareceu a quarta, o
	## `cantico` (Refrão de Vigília, poder 0,90, em Kobbin e Thauan).
	##
	## ## POR QUE A FORÇA, E NÃO O TIPO (cliente, 02/10/2026)
	##
	## Fechar isto pelo TIPO derrubava cinco nós da trilha `guardiao`:
	## `guarda_interna` (0,55), `postura_firme` (0,60), `eco_curativo` (0,70),
	## `abrigo_de_luz` (0,85) e `foco_vital` (0,95). São `tipo: "cura"` de força
	## baixa — ANTEPARO, e não cura.
	##
	## E medindo os dois lados ficou claro que o tipo não podia ser a régua:
	## `abrigo_de_luz` (0,85, sem condição, área de aliados, PERMITIDO) e
	## `refrao_de_vigilia` (0,90, sem condição, área de aliados, PROIBIDO até
	## aqui) são a mesma habilidade. A única diferença era por qual porta entravam.
	##
	## O cliente decidiu pela força: **anteparo que devolve pouco vale para
	## qualquer um, venha de onde vier; cura de verdade continua só do Reger.**
	## A força é princípio — está escrita em `Identidades.CURA_DE_VERDADE` (1,0), e
	## todo anteparo do jogo fica em 0,95 ou menos. A origem é acidente: diz apenas
	## qual tabela alguém editou primeiro.
	##
	## O `enche_vida` fica como guarda e HOJE NÃO PODE DISPARAR: a única
	## habilidade com ele (`reger_carteada`) também é `tipo: "cura"` de poder 1,0,
	## e em `TacticsBattle.usar_habilidade` aquele ramo só é alcançado depois de
	## `apoio` e de `mp`. Está escrito para ninguém supor que é coberto por teste.
	if not Identidades.CURANDEIROS.has(nome):
		var limpa: Array[TacticalSkill] = []
		for s: TacticalSkill in lista:
			var cura_de_verdade: bool = s.enche_vida or (
				s.tipo == "cura" and s.poder >= Identidades.CURA_DE_VERDADE)
			if not cura_de_verdade:
				limpa.append(s)
		lista = limpa

	return lista


## Traços de ficha: alcance, movimento e MP inicial.
##
## Cada um destes muda um número que o jogador VÊ na tela de status — essa é
## a regra do arquivo `Identidades`, e ela existe porque traço invisível é
## indistinguível de traço inexistente.
static func _aplicar_traco(u: TacticalUnit) -> void:
	match u.traco:
		Identidades.LONGO_ALCANCE:
			u.attack_range += 1
			for s in u.skills:
				s.alcance_max += 1
		Identidades.CONTA_LONGA:
			## O Aritmetico da fonte e o mais lento do jogo e o que enxerga mais
			## longe. Os dois numeros aparecem na ficha, e o de baixo DOI: ele ja
			## e o mais frouxo do elenco, e agora recua um passo mais devagar.
			u.move_range = maxi(1, u.move_range - 1)
			for s5 in u.skills:
				s5.alcance_max += 1
		Identidades.VENTO:
			u.move_range += 1
		Identidades.MARE:
			## Começa com uma reserva maior, e ainda repõe por turno em
			## `TacticsBattle`. Os dois juntos são o que a faz durar a batalha
			## inteira lançando, que é o jeito de jogar dela.
			u.max_mp = roundf(u.max_mp * 1.10)
			u.mp = u.max_mp


## Onde a rampa está desligada, e onde ela chega ao cheio e para.
##
## 9 é o topo da faixa de bicho do trecho I (`Escalonamento.POR_REGIAO`), e isso
## não é folga: o trecho I pediu fator ×1,00 pela medida, e ele é o GRUPO DE
## CONTROLE do conserto. Ancorar aqui faz o controle valer por construção, e não
## por sorte — se um número do trecho I se mexer, a rampa vazou.
const RAMPA_NIVEL_SECO := 9
const RAMPA_NIVEL_CHEIO := 16
## Quanto a ofensa do bicho sobe no topo da rampa. É O BOTÃO: o cliente volta a
## mexer nele, e é por isso que ele mora aqui e não dentro de 34 fichas.
const RAMPA_OFENSA := 0.12


## Quanto a ofensa do bicho é multiplicada, pelo nível dele.
##
## Decisão do cliente de 10/10/2026: derrubar um herói tem de custar ~8 golpes do
## começo ao fim da campanha, mexendo no bicho e **não** na vida do herói.
##
## O DEFEITO NÃO ERA O BICHO SER FRACO — era a INCLINAÇÃO: ao longo da campanha
## a ofensa do bestiário cresce menos que a vida e a defesa do herói. O bicho não
## enfraquece em absoluto; enfraquece EM RELAÇÃO ao herói, e é por isso que o
## jogador sente que "os bichos ficaram burros" no meio do jogo e não no começo —
## a sensação acompanha a razão, não o bicho.
##
## ONDE MORAM OS NÚMEROS, e por que não estão aqui: a medida vive em
## `scripts/previews/_prova_pesos.gd`, que a reproduz, e a leitura de cada rodada
## no `STATUS.md`. Comentário que carrega número vira mentira sem ninguém
## perceber, porque nada o lê senão gente — e este bloco já foi mentira duas
## vezes: dizia uma amplitude que a constante acima não tem, e carregava como
## fato de projeto uma medida RETRATADA em 22/10/2026 ("zero turnos de perigo"),
## que media luta avulsa com elenco inventado em vez da descida real. A
## retratação está no `STATUS.md`.
##
## E EM 26/10/2026 descobriu-se que a bancada montava o grupo SEM progresso,
## enquanto o jogador tem no mínimo o núcleo e o nó de entrada acesos. Os números
## desta decisão estão sendo remedidos em três réguas — sem progresso, pelo funil
## do jogo e com a roda cheia — antes de qualquer valor novo ser cravado.
##
## POR QUE A AMPLITUDE É PEQUENA, e isto é relação e não medida: `TacticalCombat`
## faz `bruto = ofensa * poder - defesa * PESO_DEFESA`. A defesa é SUBTRAÍDA e não
## escala quando a ofensa é multiplicada, então um fator F no dano pede só
## `k = F - (F-1) * D/O` na ofensa, com D a defesa e O a ofensa medidas em campo.
## Multiplicar a ofensa pelo mesmo fator que se quer no dano passaria do ponto por
## um fator inteiro.
##
## E POR QUE ELA PARA no nível do topo: o fator que o último trecho pede é
## praticamente o mesmo que o primeiro trecho errado pede, porque D/O cresce junto
## com F e os dois se cancelam. A inclinação errada mora no começo da campanha;
## depois dela não há inclinação a consertar, e continuar subindo seria inventar
## outro defeito.
##
## RAMPA E NÃO DEGRAU: o defeito é de inclinação, e degrau conserta a média e
## inventa uma parede na passagem do trecho III para o IV. Trocar "os bichos são
## burros" por "o trecho IV é um muro" é entregar outra reclamação. A rampa também
## é o que torna aceitável a ressalva de que os trechos II, III, V e VI não foram
## medidos: inferir ao longo de uma função contínua é razoável, inferir através de
## uma descontinuidade não é.
##
## FICA AQUI E NÃO NAS FICHAS de propósito: a ficha é afirmação de projeto sobre
## quem a criatura é, e isto é botão de campanha. Assado dentro do conteúdo, o
## próximo valor pediria 34 arquivos reabertos; aqui pede uma linha, e desfazer
## também.
##
## CASO DE BORDA CONHECIDO, levantado pelo Diretor: a rampa é função do nível do
## BICHO e não do trecho. Um bicho de nível alto alcançável cedo levaria o fator
## cheio onde o herói ainda não cresceu, e o jogador acharia uma parede isolada.
## Medido no fecho do passo 1 e anotado ali.
static func ofensa_da_campanha(nivel: int) -> float:
	var t := clampf(
		float(nivel - RAMPA_NIVEL_SECO) / float(RAMPA_NIVEL_CHEIO - RAMPA_NIVEL_SECO),
		0.0, 1.0)
	return 1.0 + RAMPA_OFENSA * t


static func do_inimigo(ed: EnemyData) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.source = ed
	u.unit_name = ed.enemy_name
	## O rótulo do HUD junta família e papel: "Ecos · Suporte". Sem o papel,
	## dois Ecos que fazem coisas opostas apareciam com a mesma legenda, e o
	## jogador só descobria a diferença apanhando.
	u.role_name = "%s · %s" % [ed.family,
		Bestiario.nome_do_papel(Bestiario.papel_de(ed))]
	u.is_ally = false
	u.level = maxi(1, ed.level)
	u.exp_reward = ed.exp_reward
	## O que ele leva no bolso, se for de um corpo que usa item. Ver
	## `Bestiario.ITENS_DO_BICHO`.
	u.itens_carregados = Bestiario.itens_de(ed)

	u.papel = Bestiario.papel_de(ed)
	u.max_hp = ed.mhp
	## O MP sai da CONTA, e não do `.tres`.
	##
	## Todo inimigo do jogo tinha `mmp = 0` e toda habilidade de família
	## custa MP, então `pode_usar` recusava sempre: oito truques
	## desenhados e nenhum disparado uma vez. O `.tres` continua com o
	## campo por compatibilidade, mas quem manda é `Bestiario.mp_de`,
	## para um bicho novo nunca mais nascer mudo.
	u.max_mp = maxf(ed.mmp, Bestiario.mp_de(ed))
	u.atk = ed.atk
	u.def = ed.def
	u.mat = ed.mat
	u.mdf = ed.mdf
	u.agi = ed.agi
	u.luk = ed.luk

	## A RAMPA DE OFENSA DA CAMPANHA — ver `ofensa_da_campanha`.
	u.atk *= ofensa_da_campanha(u.level)
	u.mat *= ofensa_da_campanha(u.level)

	u.hp = u.max_hp
	u.mp = u.max_mp

	## Passo por família, na mesma faixa 2..5 dos aliados.
	##
	## Antes eram dois valores para o bestiario inteiro (3 ou 4) e o campo
	## ficava sem geografia: qualquer inimigo cobria a mesma distância, então
	## reconhecer QUEM está vindo não mudava nada no plano. Com a tabela, o
	## jogador aprende o bestiario pelo passo — o Trapaceiro chega antes de
	## todo mundo, o Colosso demora dois turnos e dá tempo de sair da frente.
	u.move_range = int(PASSO_DA_FAMILIA.get(ed.family, 4))
	u.attack_range = int(ALCANCE_BASICO.get(ed.family, 1))
	u.palette_key = "inimigo_" + ed.family.to_lower().replace(" ", "_")
	u.skills = Bestiario.habilidades_de(ed)
	u.skill = u.skills[0] if not u.skills.is_empty() else null
	## Nem o bestiário: os elementos saíram do jogo em 11/09/2026, e com eles
	## a tabela por família. O que decidia o dano aqui era
	## `Elements.tabela_de_familia(ed.family)`.
	u.visual_seed = _semente(ed.enemy_name)
	u.facing = Vector2i(0, 1)
	return u


## Monta o grupo inteiro a partir do loadout do jogador.
static func party_do_loadout(l: PartyLoadout) -> Array[TacticalUnit]:
	var saida: Array[TacticalUnit] = []
	for nome in l.ordem:
		saida.append(l.unidade(nome))
	return saida


static func _carregar_personagem(nome: String) -> Resource:
	var caminho := CHARACTER_DIR + nome + ".tres"
	if not ResourceLoader.exists(caminho):
		return null
	return load(caminho)


## Todos os ids de uma família, em ordem de posto. Serve ao harness de
## captura: sem isto, a maioria das famílias nunca aparece em jogo, porque o
## grupo do mapa é fixo e só traz umas poucas.
##
## **O NÚMERO SAIU DAQUI DE PROPÓSITO, 23/10/2026.** Esta linha dizia "cinco das
## **oito** famílias", e oito era verdade quando foi escrita. Hoje as fichas
## declaram **28 famílias distintas** (contadas pelo campo `family` dos `.tres`),
## e o comentário continuou dizendo oito — **envelheceu sem ninguém perceber,
## porque nada lê comentário senão gente.** Uma cobrança foi ancorada nele e
## reprovou contra a verdade.
##
## Donde a regra que ficou: **documento > dado > comentário.** Se precisar do
## número de famílias, conte o campo `family` das fichas — é dado, muda junto com
## o mundo. A cobrança que guarda isso vive em `BalancoTests`
## (`_teste_toda_familia_esta_registrada`) e compara **pertencimento**, não
## contagem: duas coleções do mesmo tamanho podem ser disjuntas.
##
## A família sai do `.tres` lido, e não do nome do arquivo: nome de arquivo
## é convenção, `family` é dado.
static func ids_da_familia(familia: String) -> Array[String]:
	var saida: Array[String] = []
	var dir := DirAccess.open(ENEMY_DIR)
	if dir == null:
		push_warning("Sem pasta de inimigos: " + ENEMY_DIR)
		return saida
	for arquivo in dir.get_files():
		if not arquivo.ends_with(".tres"):
			continue
		var ed := load(ENEMY_DIR + arquivo) as EnemyData
		if ed != null and ed.family == familia:
			saida.append(arquivo.trim_suffix(".tres"))
	saida.sort()
	return saida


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
