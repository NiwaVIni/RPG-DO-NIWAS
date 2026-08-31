extends Node

## Mede o balanço jogando, em vez de afirmar que ele está certo.
##
## Existe porque eu escrevi no `EQUIPE.md` que os números das condições **não
## foram balanceados por medição** — e uma pendência declarada só vale se alguém
## constrói o instrumento que a fecha. Sem isto, "as habilidades que ganharam
## condição ficaram mais fortes" é palpite; com isto, é um número.
##
##   godot --headless --path . res://tools/Simulacao.tscn -- --n 200
##
## Argumentos depois de `--`:
##   --n <int>          quantas batalhas (padrão 120)
##   --sem-condicoes    arranca a condição de toda habilidade antes de jogar.
##                      É o braço de controle: a MESMA rodada, com as mesmas
##                      sementes e os mesmos personagens, e a única diferença
##                      sendo a coisa que se quer medir.
##   --inimigos <a,b>   nomes do bestiário (padrão: um grupo misto de quatro)
##   --skill <id>       a habilidade que o grupo leva (padrão: sopro_frio)
##
## ## O que este instrumento NÃO responde
##
## Se a batalha é DIVERTIDA, se a animação lê, ou se o jogador entende por que
## perdeu. Ele conta turnos e vitórias, e é só isso que ele sabe. **Verde aqui
## não é licença para não jogar.**
##
## ## Por que os dois lados são jogados pela mesma IA
##
## Porque isto NÃO mede se a IA é boa — mede se uma mudança de conteúdo desloca
## o resultado. Com a mesma cabeça dos dois lados, o que sobra na diferença entre
## duas rodadas é a mudança, e não a habilidade de quem joga. Medir "a IA ficou
## mais difícil" exigiria um adversário de referência que não muda, e isso é
## outro instrumento.
##
## ## O que o número NÃO diz
##
## Que o jogo está balanceado para uma PESSOA. Uma pessoa vê a tela inteira,
## lembra do turno passado e joga pelo terreno; a IA pontua um turno por vez. A
## taxa daqui é um sinal de deslocamento, não um veredito de dificuldade.

const TETO_DE_TURNOS := 400


func _ready() -> void:
	var quantas := int(_arg("--n", "120"))
	var sem := OS.get_cmdline_user_args().has("--sem-condicoes")
	var nomes := _arg("--inimigos",
		"Eco_Comum,Eco_Elite,Guardiao_de_Pedra_Comum,Trapaceiro_Comum").split(",")
	var qual := _arg("--skill", "sopro_frio")

	var vitorias := 0
	var turnos_total := 0
	var estourou := 0
	## Quantas vezes cada condição chegou a pegar em alguém. Uma condição que
	## nunca aparece em duzentas batalhas está desenhada e não está no jogo — e
	## isso é uma informação diferente de "está forte" ou "está fraca".
	var aplicadas := {}
	var vida_de_condicao := 0.0
	## Quantas vezes cada habilidade foi ESCOLHIDA em campo.
	##
	## Existe por uma lição cara: dei a cada família do bestiario um segundo
	## golpe, escrevi um teste cobrando que os dois existem e cobrem situações
	## diferentes, e o teste passou. **Existir e ser escolhido são perguntas
	## diferentes.** Uma habilidade que a IA nunca prefere está na ficha e não
	## está no jogo, e nenhum teste de tabela sabe disso.
	var usos := {}

	for i in range(quantas):
		var r := _uma_batalha(i, nomes, qual, sem, aplicadas, usos)
		if r["venceu"]:
			vitorias += 1
		turnos_total += int(r["turnos"])
		if bool(r["estourou"]):
			estourou += 1
		vida_de_condicao += float(r["dano_de_condicao"])

	print("")
	print("=== %d batalhas · condições %s ===" % [
		quantas, "FORA" if sem else "dentro"])
	print("  o grupo venceu ......... %d de %d  (%.1f%%)" % [
		vitorias, quantas, 100.0 * float(vitorias) / maxf(1.0, float(quantas))])
	print("  turnos por batalha ..... %.1f" % [
		float(turnos_total) / maxf(1.0, float(quantas))])
	print("  dano vindo de condição .. %.1f por batalha" % [
		vida_de_condicao / maxf(1.0, float(quantas))])
	if estourou > 0:
		print("  <<< %d batalhas bateram no teto de %d turnos" % [
			estourou, TETO_DE_TURNOS])
	if not sem:
		print("  condições que chegaram a pegar:")
		var mortas: Array[String] = []
		for id in Condicoes.TABELA.keys():
			var n := int(aplicadas.get(id, 0))
			print("    %-14s %d" % [Condicoes.nome_de(String(id)), n])
			if n == 0:
				mortas.append(Condicoes.nome_de(String(id)))
		if not mortas.is_empty():
			print("  <<< NUNCA APARECEU: %s" % ", ".join(mortas))

	## As habilidades que o BESTIARIO tinha para usar, e quantas vezes usou.
	## Zero numa que estava disponível é conteúdo morto — a mesma linha de
	## raciocínio do medidor de poses da frente de arte.
	print("  habilidades escolhidas em campo:")
	var oferecidas := {}
	for nome_i in nomes:
		var ed := load("res://data/enemies/%s.tres" % String(nome_i)) as EnemyData
		if ed == null:
			continue
		for sk: TacticalSkill in Bestiario.habilidades_de(ed):
			oferecidas[sk.nome] = true
	for chave in usos.keys():
		print("    %-22s %d" % [String(chave), int(usos[chave])])
	var nunca: Array[String] = []
	for nome_h in oferecidas.keys():
		if int(usos.get(nome_h, 0)) == 0:
			nunca.append(String(nome_h))
	if not nunca.is_empty():
		print("  <<< OFERECIDA E NUNCA ESCOLHIDA: %s" % ", ".join(nunca))
	get_tree().quit(0)


## Uma batalha inteira, com os dois lados na mão da IA.
func _uma_batalha(semente: int, nomes: PackedStringArray, qual: String,
		sem: bool, aplicadas: Dictionary, usos: Dictionary) -> Dictionary:
	var b := TacticsBattle.new(semente)
	var l := PartyLoadout.sugestao()
	var grupo: Array[TacticalUnit] = []
	## Dois do grupo, para a batalha caber em tempo de medição e ainda ter
	## alguém para curar e alguém para bater.
	for quem in ["Brenna", "Tobias"]:
		var u := UnitFactory.do_personagem(quem, l.build_de(quem), l.nivel,
			l.progresso_de(quem))
		## A habilidade ATIVA é imposta, e não comprada na rede.
		##
		## Isto é o experimento, e a primeira versão errou justamente aqui: eu
		## deixei o grupo com a build padrão e mandei jogar, e nenhuma das sete
		## condições apareceu em sessenta batalhas — porque as habilidades que
		## as carregam moram na REDE, e um grupo que não comprou aqueles nós
		## nunca as tem. A medição dizia "condição não aparece" e o que estava
		## sendo medido era "ninguém comprou a habilidade".
		##
		## `TacticsAI` decide pela habilidade Única de `u.skill`, então trocar
		## esse campo é o jeito mais direto e mais honesto de pôr a habilidade
		## em campo: o grupo joga com ELA, e a rodada de controle joga com a
		## MESMA, sem a condição.
		var d: Variant = NodeCatalog.HABILIDADES.get(qual, null)
		if d != null:
			u.skill = TacticalSkill.criar(d)
			## O braço de CONTROLE arranca a condição da habilidade já criada.
			##
			## A primeira tentativa mexia em `NodeCatalog.HABILIDADES` antes de
			## jogar, e não funcionava: a tabela é `const`, a escrita não pegava,
			## e as duas rodadas saíam décimo por décimo idênticas — o que eu
			## quase li como "a condição não muda nada". **Igualdade perfeita
			## demais entre dois braços não é resultado; é sintoma de que os dois
			## braços são o mesmo braço.**
			if sem:
				u.skill.condicao = ""
			u.skills.append(u.skill)
		grupo.append(u)
	var inimigos := UnitFactory.carregar_inimigos(Array(nomes))
	b.iniciar("vaelthar", grupo, inimigos)

	var dano_cond := [0.0]
	b.condicao_tocou.connect(func(_u, id, dano):
		aplicadas[id] = int(aplicadas.get(id, 0)) + (1 if dano <= 0.0 else 0)
		dano_cond[0] += dano)

	var venceu := [false]
	b.batalha_terminou.connect(func(v): venceu[0] = v)

	var passos := 0
	while not b.terminou() and passos < TETO_DE_TURNOS:
		passos += 1
		var u := b.atual
		if u == null:
			break
		var plano := TacticsAI.decidir(b, u)
		if plano.destino != u.cell:
			if u.is_ally:
				b.mover_para(plano.destino)
			else:
				## O inimigo é reposicionado direto: o caminho animado é da
				## cena, e aqui só interessa onde ele termina.
				b.grid.colocar(u, plano.destino)
				u.moved = true
		match plano.acao:
			"atacar":
				usos["(ataque comum)"] = int(usos.get("(ataque comum)", 0)) + 1
				b.atacar(plano.alvo)
			"habilidade":
				var nome_h: String = plano.habilidade.nome
				usos[nome_h] = int(usos.get(nome_h, 0)) + 1
				b.usar_habilidade(plano.habilidade, plano.alvo)
		b.avancar_turno()

	return {
		"venceu": venceu[0], "turnos": passos,
		"estourou": passos >= TETO_DE_TURNOS,
		"dano_de_condicao": dano_cond[0],
	}


func _arg(chave: String, padrao: String) -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(chave)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else padrao
