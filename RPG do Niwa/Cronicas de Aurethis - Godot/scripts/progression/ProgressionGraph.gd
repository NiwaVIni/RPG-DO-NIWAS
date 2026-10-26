class_name ProgressionGraph
extends RefCounted

## A rede de progressão montada a partir de `NodeCatalog`.
##
## Só regra e geometria: quem é vizinho de quem, quanto custa cada nó, o que
## impede de pegar um nó agora. Não sabe desenhar nem guardar save — isso é do
## `ProgressionScreen` e do `CharacterProgress`.
##
## Fica em RefCounted e é construída uma vez por personagem (`obter(nome)`).
## As rodas pessoais são isoladas: nenhum nó ou aresta é compartilhado entre
## personagens. A roda sem nome existe só para compatibilidade com ferramentas.

## Um nó: id, tipo, anel, setor, posição, custo, efeito, rótulo, descrição.
var nos: Dictionary = {}
## Ordem estável de percurso, para o desenho e os testes não dependerem da
## ordem de iteração de um Dictionary.
var ordem: Array[String] = []
## id -> Array[String] de vizinhos.
var _vizinhos: Dictionary = {}
## Pares [a, b] sem repetição, para desenhar cada linha uma vez.
var _arestas: Array = []

## De quem e esta roda. Vazio = a roda generica de compatibilidade.
var personagem := ""

## Um grafo por chave: "" para a roda generica, o nome para cada roda pessoal.
static var _cache: Dictionary = {}


## A roda de progressao. Sem argumento devolve a GENERICA, que e o que o resto
## do projeto sempre pediu — por isso o parametro e opcional, e por isso nenhum
## arquivo compartilhado precisou mudar para as arvores pessoais existirem.
##
## Com um nome que tenha uma arvore ativa, devolve a roda
## daquela pessoa: um setor unico ocupando os 360 graus, com os aneis dela.
## Nome sem arvore cai na generica apenas para ferramentas/saves antigos.
static func obter(quem := "") -> ProgressionGraph:
	var chave := quem if NodeCatalog.tem_grid_pessoal(quem) else ""
	if not _cache.has(chave):
		var g := ProgressionGraph.new()
		g.personagem = chave
		g._construir()
		_cache[chave] = g
	return _cache[chave]


## Quantos aneis esta roda tem. A pessoal e menor que a generica.
func _aneis() -> Array:
	if personagem != "":
		return NodeCatalog.aneis_do_grid(personagem)
	return NodeCatalog.NOS_POR_SETOR


## --- Construção --------------------------------------------------------------

func _construir() -> void:
	_criar_nucleo()
	_criar_aneis()
	_ligar_nucleo()
	_ligar_circunferencia()
	_ligar_radial()


## O NÚCLEO É ONDE MORA O DEGRAU DE CUSTO ZERO (cliente, 12/10/2026).
##
## Ele é o único nó que todo mundo já tem adquirido — `CharacterProgress`
## garante isso, e não dá para não ter —, então pôr o degrau aqui é o mesmo que
## dizer "ninguém compra, ninguém escolhe, todo herói entra em campo com ele".
## Qualquer outro anel faria do degrau uma compra, e uma habilidade de reserva
## que se compra não é reserva: é mais uma habilidade.
##
## O degrau NÃO está na tabela de habilidades: ele é derivado do kit do próprio
## herói, e `NodeCatalog.habilidade_do_grid()` resolve o id. Daqui ele entra no
## kit pelo caminho de todas as outras (`CharacterProgress.habilidades()` ->
## `UnitFactory`), e é isso que se cobra — não a tabela, a UNIDADE MONTADA.
##
## A rede GENÉRICA (sem personagem) não ganha degrau, e está certo: degrau é
## derivado de quem o usa, e sem dono não há de quem derivar.
##
## O rótulo continua "Semente". O nó não mudou de papel — ele é a origem da
## rede, e passar a se chamar pelo nome do golpe esconderia isso. Mas a
## DESCRIÇÃO nomeia o que ele dá, porque tabuleiro que concede sem dizer o quê
## é tela que mente por omissão.
func _criar_nucleo() -> void:
	var efeito := {}
	var descricao := "O ponto de onde toda trilha parte. Já é seu."
	var degrau: Dictionary = NodeCatalog.DEGRAU.get(personagem, {})
	if not degrau.is_empty():
		efeito = {"skill": String(degrau["id"])}
		descricao = ("O ponto de onde toda trilha parte. Já é seu, e já dá %s — "
			+ "de graça, para quando a ânima acabar.") % [String(degrau["nome"])]
	_registrar({
		"id": NodeCatalog.NUCLEO,
		"tipo": NodeCatalog.ESPECIAL,
		"anel": 0, "setor": "", "indice": 0,
		"pos": Vector2.ZERO,
		"custo": 0,
		"efeito": efeito,
		"rotulo": "Semente",
		"descricao": descricao,
	})


func _criar_aneis() -> void:
	var aneis := _aneis()
	## A roda PESSOAL tem um setor so, e ele da a volta inteira. A generica tem
	## tres de 120 graus. E a unica diferenca entre as duas construcoes — o
	## resto (ligacao de circunferencia, radial, nucleo) e igual, e e por isso
	## que a arvore pessoal nao precisou de codigo de grafo proprio.
	var setores: Array = NodeCatalog.TRILHAS.keys()
	if personagem != "":
		setores = [personagem]
	var arco := 360.0 if personagem != "" else 120.0
	for anel in range(1, aneis.size()):
		var n: int = aneis[anel]
		if n <= 0:
			continue
		for setor: String in setores:
			var conteudo: Array = _conteudo(setor, anel)
			for i in range(n):
				var spec: Array = conteudo[i] if i < conteudo.size() else []
				_criar_no(setor, anel, i, n, spec, arco)


func _conteudo(setor: String, anel: int) -> Array:
	if personagem != "":
		return NodeCatalog.conteudo_pessoal(personagem, anel)
	return NodeCatalog.SETORES[setor][anel]


func _criar_no(setor: String, anel: int, i: int, n: int, spec: Array,
		arco := 120.0) -> void:
	## Os `n` nós do setor se espalham dentro dos 120° dele. Como os três setores
	## têm o mesmo `n`, o anel inteiro acaba com 3n nós igualmente espaçados —
	## que é o que faz as ligações de circunferência ficarem regulares.
	var base := 0.0
	if NodeCatalog.TRILHAS.has(setor):
		base = float(NodeCatalog.TRILHAS[setor]["angulo"])
	var passo := arco / float(n)
	var graus := base + (float(i) - float(n - 1) * 0.5) * passo
	var rad := deg_to_rad(graus)
	var raio := NodeCatalog.RAIO_ANEL * float(anel)

	var d := _interpretar(spec)
	d["id"] = "%s_%d_%d" % [setor, anel, i]
	d["anel"] = anel
	d["setor"] = setor
	d["indice"] = i
	d["angulo"] = graus
	d["pos"] = (NodeCatalog.posicao_pessoal(personagem, anel, i, n)
		if personagem != "" else Vector2(sin(rad), -cos(rad)) * raio)
	## Todo no custa UM passo no tabuleiro, e a esfera que ele pede sai do
	## efeito dele (`Esferas.do_efeito`). Ate 19/09 o custo saia do anel, em BP.
	d["custo"] = NodeCatalog.CUSTO_EM_NIVEIS
	d["esfera"] = Esferas.do_efeito(d.get("efeito", {}) as Dictionary)
	d["custo_bp_legado"] = NodeCatalog.custo_do_no(personagem, anel,
		(d.get("efeito", {}) as Dictionary).has("skill"))
	_registrar(d)


## Traduz uma linha da tabela de `SETORES` em tipo, efeito, rótulo e descrição.
func _interpretar(spec: Array) -> Dictionary:
	if spec.is_empty():
		return {"tipo": NodeCatalog.ESPECIAL, "efeito": {},
			"rotulo": "Vazio", "descricao": ""}

	var cabeca := String(spec[0])

	if cabeca == "skill":
		var sid := String(spec[1])
		var h: Dictionary = NodeCatalog.habilidade_do_grid(sid)
		return {
			"tipo": String(h.get("tipo_no", NodeCatalog.ESPECIAL)),
			"efeito": {"skill": sid},
			"rotulo": String(h["nome"]),
			"descricao": String(h["descricao"]),
		}

	if cabeca == "passiva":
		var pid := String(spec[1])
		var p: Dictionary = NodeCatalog.PASSIVAS[pid]
		return {
			"tipo": NodeCatalog.ESPECIAL,
			"efeito": {"passiva": pid},
			"rotulo": String(spec[2]) if spec.size() >= 3 else String(p["nome"]),
			"descricao": String(spec[3]) if spec.size() >= 4 else String(p["descricao"]),
		}

	var stat := String(spec[1])
	var valor := int(spec[2])
	var nome := NodeCatalog.nome_de_atributo(stat)
	return {
		"tipo": cabeca,
		"efeito": {"stat": stat, "valor": valor},
		"rotulo": "%s +%d" % [nome, valor],
		"descricao": "Aumenta %s em %d, de forma permanente." % [nome, valor],
	}


func _registrar(d: Dictionary) -> void:
	nos[d["id"]] = d
	ordem.append(String(d["id"]))
	_vizinhos[d["id"]] = [] as Array[String]


## --- Ligações ----------------------------------------------------------------

func _ligar_nucleo() -> void:
	var primeiro := _do_anel(1)
	if primeiro.is_empty():
		return
	if personagem != "":
		## No FFX o marcador começa em um ponto definido da roda. Só esse ponto
		## nasce ligado ao nucleo; os outros nos iniciais ficam para a caminhada.
		_ligar(NodeCatalog.NUCLEO, primeiro[0])
		return
	for id in primeiro:
		_ligar(NodeCatalog.NUCLEO, id)


## Dentro de um anel, cada nó liga no vizinho angular dos dois lados, e o último
## fecha no primeiro. É esta volta fechada que permite entrar no setor de outro
## arquétipo sem voltar ao centro — a liberdade de misturar mora aqui.
func _ligar_circunferencia() -> void:
	for anel in range(1, _aneis().size()):
		var lista := _do_anel(anel)
		if lista.size() < 2:
			continue
		lista.sort_custom(func(a, b): return float(nos[a]["angulo"]) < float(nos[b]["angulo"]))
		for i in range(lista.size()):
			_ligar(lista[i], lista[(i + 1) % lista.size()])


## Entre anéis, cada nó se liga ao mais próximo em ângulo do anel vizinho — nos
## dois sentidos. Fazer só num sentido deixaria nós do anel de fora sem caminho
## de entrada quando os anéis têm contagens diferentes.
func _ligar_radial() -> void:
	for anel in range(1, _aneis().size() - 1):
		var dentro := _do_anel(anel)
		var fora := _do_anel(anel + 1)
		if dentro.is_empty() or fora.is_empty():
			continue
		for id in fora:
			_ligar(id, _mais_proximo_em_angulo(id, dentro))
		for id in dentro:
			_ligar(id, _mais_proximo_em_angulo(id, fora))


func _mais_proximo_em_angulo(id: String, candidatos: Array[String]) -> String:
	var alvo := float(nos[id]["angulo"])
	var melhor := candidatos[0]
	var menor := 999.0
	for c in candidatos:
		## Distância angular pelo caminho curto: sem o `wrapf` um nó a 355° e
		## outro a 5° pareceriam estar a 350° de distância.
		var d := absf(wrapf(float(nos[c]["angulo"]) - alvo, -180.0, 180.0))
		if d < menor:
			menor = d
			melhor = c
	return melhor


func _ligar(a: String, b: String) -> void:
	if a == b:
		return
	if not _vizinhos[a].has(b):
		_vizinhos[a].append(b)
		_vizinhos[b].append(a)
		_arestas.append([a, b])


func _do_anel(anel: int) -> Array[String]:
	var saida: Array[String] = []
	for id in ordem:
		if int(nos[id]["anel"]) == anel:
			saida.append(id)
	return saida


## --- Consulta ----------------------------------------------------------------

func existe(id: String) -> bool:
	return nos.has(id)


func no(id: String) -> Dictionary:
	return nos.get(id, {})


func vizinhos(id: String) -> Array[String]:
	return _vizinhos.get(id, [] as Array[String])


func arestas() -> Array:
	return _arestas


## A esfera que este no pede para acender (ver `Esferas`). Vazio no nucleo e
## na entrada, que nascem acesos.
func esfera(id: String) -> String:
	return String(no(id).get("esfera", ""))


## O que este no custava em BP ate 19/09. So a migracao de save olha para isto.
func custo_bp_legado(id: String) -> int:
	return int(no(id).get("custo_bp_legado", 0))


func custo(id: String) -> int:
	return int(no(id).get("custo", 0))


func tipo(id: String) -> String:
	return String(no(id).get("tipo", NodeCatalog.ESPECIAL))


func posicao(id: String) -> Vector2:
	return no(id).get("pos", Vector2.ZERO)


## Retângulo que contém a rede inteira. A tela usa para caber tudo sem números
## mágicos de zoom.
func limites() -> Rect2:
	var r := Rect2(Vector2.ZERO, Vector2.ZERO)
	var primeiro := true
	for id in ordem:
		var p: Vector2 = posicao(id)
		if primeiro:
			r = Rect2(p, Vector2.ZERO)
			primeiro = false
		else:
			r = r.expand(p)
	return r


## O nó inicial de uma trilha: o primeiro nó do anel 1 daquele setor. É por onde
## o arquétipo escolhido começa.
func entrada_da_trilha(trilha: String) -> String:
	for id in ordem:
		var d: Dictionary = nos[id]
		if String(d.get("setor", "")) == trilha and int(d["anel"]) == 1:
			return id
	return NodeCatalog.NUCLEO


## --- Regras ------------------------------------------------------------------

## Vizinho de alguma coisa já adquirida. É a condição de alcance: a rede se
## percorre a pé, nunca se pula para o outro lado do mapa.
func alcancavel(id: String, adquiridos: Array) -> bool:
	if not existe(id):
		return false
	for v in vizinhos(id):
		if adquiridos.has(v):
			return true
	return false


## Quantos nós de um setor já foram adquiridos. Só conta o que tem setor —
## o núcleo não pertence a nenhum.
func adquiridos_no_setor(setor: String, adquiridos: Array) -> int:
	var n := 0
	for id in adquiridos:
		if existe(id) and String(no(id).get("setor", "")) == setor:
			n += 1
	return n


## Motivo pelo qual o nó NÃO pode ser tomado agora, em texto pronto para a tela.
## String vazia significa que pode.
##
## Devolver o motivo, e não só um `false`, é deliberado: nó cinza sem explicação
## é o jeito mais rápido de o jogador achar que a tela travou.
func motivo_bloqueio(id: String, adquiridos: Array, pontos: int) -> String:
	if not existe(id):
		return "Nó desconhecido."
	if adquiridos.has(id):
		return "Já adquirido."
	if not alcancavel(id, adquiridos):
		return "Sem caminho até aqui."

	var d: Dictionary = no(id)
	if int(d["anel"]) >= _aneis().size() - 1:
		var setor := String(d["setor"])
		var tem := adquiridos_no_setor(setor, adquiridos)
		if tem < NodeCatalog.EXIGENCIA_CAPSTONE:
			return "Exige %d nós de %s (você tem %d)." % [
				NodeCatalog.EXIGENCIA_CAPSTONE,
				NodeCatalog.nome_da_trilha(setor), tem]

	var c := custo(id)
	if pontos < c:
		return "Precisa de %d nível de grid; você tem %d." % [c, pontos]
	return ""


func pode_adquirir(id: String, adquiridos: Array, pontos: int) -> bool:
	return motivo_bloqueio(id, adquiridos, pontos) == ""


## Nó que dá para pegar se houvesse pontos. Serve para o pulso da tela: um nó
## alcançável mas caro demais ainda merece brilhar, só que em outro tom.
func na_fronteira(id: String, adquiridos: Array) -> bool:
	return (not adquiridos.has(id)) and alcancavel(id, adquiridos)
