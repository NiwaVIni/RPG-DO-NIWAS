extends SceneTree

## A DESCIDA DE SEIS LUTAS, PELO CAMINHO DE VERDADE.
##
##   godot --headless --path . --script res://tools/MedeDescidaReal.gd
##   godot --headless --path . --script res://tools/MedeDescidaReal.gd -- --sementes 3
##
## Existe porque o instrumento do balanceamento (`scripts/previews/_prova_desgaste.gd`)
## NAO serve para provar o conserto. Ele e honesto no que faz — roda batalhas de
## verdade — mas aplica a regra de carregar A MAO (`u.hp = u.max_hp * levado[...]`),
## sem passar por `ProgressoMundo`, por `PartyLoadout` nem por `UnitFactory`.
## Rodando-o depois do conserto sairiam os mesmos numeros de antes, porque ele
## nao toca no codigo que eu escrevi: seria devolver a tabela da proposta vestida
## de verificacao.
##
## Aqui a descida passa pelas quatro pecas de verdade:
##   - o grupo e montado por `PartyLoadout.unidade()`, que le o desgaste guardado;
##   - `UnitFactory` aplica a fracao depois de somar tudo;
##   - no fim da luta, `ProgressoMundo.guardar_desgaste()` grava com a volta;
##   - a luta seguinte le o que ficou gravado.
## Se qualquer uma dessas quatro estiver desligada, os numeros aqui mudam.
##
## ## O que estes numeros NAO sao
##
## A IA joga os dois lados e gasta MP pior que gente. Serve para dizer "o
## desgaste esta ligado e cobra tanto"; nao serve para dizer "esta masmorra esta
## dificil". E a construcao do heroi aqui passa pela rede de progressao do
## loadout, enquanto o instrumento do balanceamento montava sem rede — entao os
## numeros nao sao diretamente comparaveis com a tabela da proposta, e eu digo
## isso no relatorio em vez de fingir que sao.

## OS DOIS GRUPOS, refeitos em 12/10/2026 — e o motivo é um defeito desta régua.
##
## Os antigos eram `["Lu", "Bill", "Reger", "Mirim", "Kobbin"]` e
## `["Lu", "Bill", "Mirim", "Kobbin", "Juka"]`, e o segundo se chamava "sem
## curandeiro". **Ele tinha dois.** A cura não vinha da rede nem da assinatura:
## vinha da ÂNCORA — `cantico` ("Cura em grupo", o Refrão de Vigília) no Kobbin
## e no Thauan, `vigilia` (o Bálsamo de Vaelthar) no Reger e no **Bill**.
##
## Três medidas inteiras foram **curandeiro contra curandeiro**, e o empate de
## 15 de 18 que elas devolveram não precisava da teoria que se construiu em
## cima dele. A armadilha é a que o caderno da casa já registrava com outro
## nome: *a âncora entra por fora*.
##
## Agora os dois grupos diferem em UMA pessoa — Alan troca por Reger — e
## ninguém mais tem âncora de cura. `_conferir_grupos()` confere isso rodando,
## pela tabela, e grita em vez de deixar passar: nome de grupo não é prova de
## composição.
const COM_REGER := ["Lu", "Mirim", "Juka", "Ronin", "Reger"]
const SEM_CURANDEIRO := ["Lu", "Mirim", "Juka", "Ronin", "Alan"]
## As âncoras que trazem habilidade de cura junto (`BuildLibrary`).
const ANCORAS_QUE_CURAM := ["vigilia", "cantico"]
const SEMENTES := [11, 23, 37, 49, 61]
const LUTAS := 6
const NIVEL := 13

## DE ONDE SAEM OS BICHOS, e por que isto mudou em 10/10/2026.
##
## Antes era uma lista escrita AQUI: `["Geleiforme_Elite", "Ossada_Coroada",
## "Mae_Esporo"]`. Fui conferir os tres nas tabelas de colocacao do jogo e dois
## deles — o Geleiforme_Elite e a Ossada_Coroada — **nao sao colocados em lugar
## nenhum**. Esta bancada estava medindo o desgaste contra um elenco que o
## jogador nunca encontra, que e o mesmo defeito que derrubou a calibracao de
## dano do outro setor no mesmo dia. Bancada com lista propria nao e um
## instrumento independente: e o mesmo erro com outra roupa.
##
## Agora as seis lutas saem da COLOCACAO REAL de uma masmorra — os grupos que
## `Vilas.bichos()` declara, na ordem em que estao escritos, ciclando se forem
## menos de seis. `santuario_raizes` e a do trecho III, cuja faixa de grupo e
## [13, 16] em `Escalonamento` e portanto a que casa com o nivel 13 daqui.
const MASMORRA := "santuario_raizes"


## QUEM CURA EM CADA GRUPO, dito pela tabela e não pelo nome do grupo.
##
## Existe porque o nome mentiu por três medidas: "sem curandeiro" tinha dois.
## Confere a âncora (de onde a cura entrava por fora) e o kit da rede, e grita
## quando o grupo de controle tem alguém que cura. Régua que não confere a
## própria montagem mede outra coisa e não avisa.
func _conferir_grupos() -> void:
	for par: Array in [["com curandeiro", COM_REGER], ["controle", SEM_CURANDEIRO]]:
		var rotulo := String(par[0])
		var grupo: Array = par[1]
		var curam: Array[String] = []
		for quem: String in grupo:
			var motivos: Array[String] = []
			if ANCORAS_QUE_CURAM.has(Identidades.ancora(quem)):
				motivos.append("ancora %s" % Identidades.ancora(quem))
			for anel in range(0, 6):
				for item: Variant in NodeCatalog.conteudo_pessoal(quem, anel):
					var it := item as Array
					if it.size() >= 2 and String(it[0]) == "skill" \
							and String(NodeCatalog.habilidade_do_grid(String(it[1])).get("tipo", "")) == "cura":
						motivos.append("kit")
						break
			if not motivos.is_empty():
				curam.append("%s (%s)" % [quem, ", ".join(motivos)])
		print("  grupo %-16s %s  ->  cura: %s" % [
			rotulo, grupo, curam if not curam.is_empty() else "ninguem"])
		if rotulo == "controle" and not curam.is_empty():
			push_error("MedeDescidaReal: o grupo de CONTROLE tem quem cure — %s" % [curam])
	print("")


## Os grupos de inimigos desta masmorra, um por encontro colocado.
static func _grupos_da_masmorra() -> Array:
	var fora: Array = []
	for b: Variant in Vilas.bichos(MASMORRA):
		var d := b as Dictionary
		var g: Array = d.get("grupo", [d.get("bicho", "")])
		if not g.is_empty():
			fora.append(g)
	return fora


func _init() -> void:
	var quantas := int(Snapshot.arg("--sementes", str(SEMENTES.size())))
	print("== DESCIDA PELO CAMINHO REAL ==")
	print("%d lutas, nivel %d, %d semente(s), contra %s" % [
		LUTAS, NIVEL, quantas,
		"os encontros colocados em %s (%d grupos)" % [
			MASMORRA, _grupos_da_masmorra().size()]])
	print("regra em vigor: volta %.0f%% da vida perdida e %.0f%% da anima perdida" % [
		ProgressoMundo.VOLTA_DE_VIDA * 100.0, ProgressoMundo.VOLTA_DE_ANIMA * 100.0])
	print("rampa de ofensa do bicho: %.2f\n" % UnitFactory.RAMPA_OFENSA)
	_conferir_grupos()

	for cen: Array in [["com Reger", COM_REGER], ["sem curandeiro", SEM_CURANDEIRO]]:
		_medir(String(cen[0]), cen[1] as Array, quantas)
	quit(0)


func _medir(rotulo: String, grupo: Array, quantas: int) -> void:
	var rodadas := 0.0
	var mp_por_luta := 0.0
	var mp_fim := 0.0
	var hp_fim := 0.0
	var secou := 0
	var por_heroi_mp := {}
	var vitorias := 0
	## Somado por semente e dividido no fim, como os outros numeros daqui.
	var preco_do_descanso := 0
	var erguidos_hp := {}
	var erguidos_mp := {}
	cura_entregue = 0.0
	cura_por_autor = {}
	var derrotas := 0
	## O PISO: o grupo comeca a descida ja no pior estado que a regra permite.
	## `_depois_da_volta` le o FIM de cada luta e nao acumula, entao quem termina
	## zerado reentra sempre nos fatores da volta — e esse e o piso. A pergunta
	## que isto mede nao e "o piso existe" (existe por construcao), e sim "o
	## piso e jogavel": sem dinheiro para a estalagem, e daqui que o jogador
	## tem de sair sozinho.
	var do_piso := "--piso" in OS.get_cmdline_user_args()

	for i in range(mini(quantas, SEMENTES.size())):
		var semente := int(SEMENTES[i])
		## Um loadout NOVO por semente, com o mundo zerado: cada descida comeca
		## do acampamento, que e o que o jogo faz.
		var l := PartyLoadout.sugestao()
		l.nivel = NIVEL
		l.ordem.assign(grupo)
		l.mundo.descansar()
		if do_piso:
			for quem: String in grupo:
				## O PISO de verdade: com a severa, `VOLTA_*` é zero e quem
				## segura o grupo é `PISO_*`. Semear na volta seria semear em
				## zero, que é o grupo morto e não o pior estado jogável.
				l.mundo.desgaste[quem] = {
					"hp": ProgressoMundo.PISO_DE_VIDA, "mp": ProgressoMundo.PISO_DE_ANIMA}

		for luta in range(LUTAS):
			var b := TacticsBattle.new(semente + luta * 7)
			var aliados: Array[TacticalUnit] = []
			for quem: String in grupo:
				## O CAMINHO REAL: nada de pôr hp/mp a mao. O desgaste guardado
				## no mundo entra aqui dentro.
				aliados.append(l.unidade(quem))
			var inimigos: Array[TacticalUnit] = []
			var grupos := _grupos_da_masmorra()
			var deste: Array = grupos[luta % grupos.size()] if not grupos.is_empty() else []
			for id: String in deste:
				var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
				if ed != null:
					inimigos.append(UnitFactory.do_inimigo(ed))
			b.iniciar("vaelthar", aliados, inimigos)

			var mp_antes := 0.0
			var pote := 0.0
			for u: TacticalUnit in b.aliados:
				mp_antes += u.mp
				pote += u.max_mp
			_rodar_batalha(b)
			var mp_depois := 0.0
			for u: TacticalUnit in b.aliados:
				mp_depois += u.mp
			rodadas += float(b.rodada)
			mp_por_luta += maxf(0.0, mp_antes - mp_depois) / maxf(1.0, pote)

			## QUANTAS VEZES O CHÃO LEVANTA CADA UM.
			##
			## Com `VOLTA_DE_VIDA` e `VOLTA_DE_ANIMA` em zero — a severa —, o
			## que a regra guardaria sem o chão é exatamente a fração que
			## sobrou, então comparar `hp / max_hp` com o piso dá o mesmo
			## resultado que a regra. **Se a volta deixar de ser zero, esta
			## conta para de valer e tem de ser refeita.**
			for u: TacticalUnit in b.aliados:
				if u == null or not u.is_ally or u.unit_name == "":
					continue
				if u.max_hp > 0.0 and u.hp / u.max_hp < ProgressoMundo.PISO_DE_VIDA:
					erguidos_hp[u.unit_name] = int(erguidos_hp.get(u.unit_name, 0)) + 1
				if u.max_mp > 0.0 and u.mp / u.max_mp < ProgressoMundo.PISO_DE_ANIMA:
					erguidos_mp[u.unit_name] = int(erguidos_mp.get(u.unit_name, 0)) + 1

			if b.vivos(b.inimigos).is_empty():
				vitorias += 1
			else:
				derrotas += 1

			## E O FIM DA LUTA GRAVA, pela mesma funcao que a `TacticsScene` usa.
			l.mundo.guardar_desgaste(b.aliados)

		preco_do_descanso += Descanso.preco(l.mundo)

		## Depois da sexta: com que fracao o grupo chega ao chefe.
		var soma_hp := 0.0
		var soma_mp := 0.0
		for quem: String in grupo:
			var g := l.mundo.desgaste_de(quem)
			var fh := float(g.get("hp", 1.0))
			var fm := float(g.get("mp", 1.0))
			soma_hp += fh
			soma_mp += fm
			por_heroi_mp[quem] = float(por_heroi_mp.get(quem, 0.0)) + fm
			if fm <= 0.30:
				secou += 1
		hp_fim += soma_hp / float(grupo.size())
		mp_fim += soma_mp / float(grupo.size())

	var n := float(mini(quantas, SEMENTES.size()))
	print("--- %s ---" % rotulo)
	print("  vitorias/derrotas: %d / %d%s" % [vitorias, derrotas,
		"   (comecando no PISO)" if do_piso else ""])
	print("  rodadas por luta : %.1f" % (rodadas / (n * float(LUTAS))))
	print("  MP gasto por luta: %.0f%% do pote" % (mp_por_luta / (n * float(LUTAS)) * 100.0))
	print("  MP no fim        : %.0f%%" % (mp_fim / n * 100.0))
	print("  HP no fim        : %.0f%%" % (hp_fim / n * 100.0))
	## A GRANDEZA SOB CONTROLE do descanso pago (Diretor, 10/10/2026): nao e o
	## `AURES_POR_HEROI`, e sim quanto a noite na estalagem custa em relacao ao
	## que a descida paga. A renda e FIXA (25 por vitoria) e a falta cresce com
	## o desgaste; se esta fracao sair da faixa, o caso vai ao cliente em vez de
	## alguem reajustar a constante por conta.
	preco_do_descanso = int(roundf(preco_do_descanso / n))
	var renda := LUTAS * ProgressoMundo.MOEDAS_POR_VITORIA
	print("  descanso na estalagem: %d aures, %.0f%% da renda da descida (%d)" % [
		preco_do_descanso, 100.0 * preco_do_descanso / float(renda), renda])
	## O QUE SOBRA depois de dormir, que é a pergunta que "ele consegue pagar?"
	## não responde: vencer e sair sem nada é estar preso com outro nome.
	print("  o chao levanta, por heroi, em quantas das %d lutas:" % LUTAS)
	for quem: String in grupo:
		print("     %-9s vida %.1f de %d   anima %.1f de %d" % [
			quem, float(erguidos_hp.get(quem, 0)) / n, LUTAS,
			float(erguidos_mp.get(quem, 0)) / n, LUTAS])
	print("  sobra depois de dormir: %d aures (%.0f%% da renda)" % [
		renda - preco_do_descanso,
		100.0 * (renda - preco_do_descanso) / float(renda)])
	## QUEM secou, e nao so quanto: a proposta avisa que o pote varia 3,2 vezes e
	## que uma regra global pesa sobre quem tem o pote pequeno. Este recorte e o
	## que mostra isso em numero em vez de em principio.
	var secos: Array[String] = []
	for quem: String in por_heroi_mp:
		var media := float(por_heroi_mp[quem]) / n
		secos.append("%s %.0f%%" % [quem, media * 100.0])
	secos.sort()
	print("  anima no fim, por heroi: %s" % ", ".join(secos))
	print("  cura entregue por luta : %.0f pontos de vida"
		% (cura_entregue / (n * float(LUTAS))))
	var autores: Array[String] = []
	for a: String in cura_por_autor:
		autores.append("%s %.0f" % [a, float(cura_por_autor[a]) / (n * float(LUTAS))])
	autores.sort()
	print("  de quem veio, por luta : %s\n" % ", ".join(autores))


## A CURA ENTREGUE na última batalha rodada, somada em pontos de vida.
##
## É o desempate entre dois modelos de por que o grupo perde (Diretor, 12/10):
## se com dano maior o grupo sem curandeiro piorar, é o TAMANHO DO GOLPE que
## derruba; se o empate persistir, é preciso saber se a cura subiu (as duas
## forças se cancelaram) ou ficou igual (é o ACÚMULO que derruba).
##
## Mede somando os ganhos de vida de aliados entre uma ação e a seguinte — a
## única cura que existe em campo. Não separa quem curou: a pergunta é quanta
## cura o grupo recebeu, não de quem.
var cura_entregue := 0.0
var cura_por_autor := {}


func _rodar_batalha(b: TacticsBattle) -> void:
	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var antes := {}
		for a: TacticalUnit in b.aliados:
			antes[a] = a.hp
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			continue
		var plano := TacticsAI.decidir(b, u)
		if plano != null:
			if plano.destino != u.cell:
				b.mover_para(plano.destino)
			if plano.acao == "habilidade" and plano.habilidade != null:
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				b.atacar(plano.alvo)
		## Só conta quem GANHOU vida entre uma ação e a seguinte: é a única cura
		## que existe em campo.
		for a2: TacticalUnit in b.aliados:
			var subiu: float = a2.hp - float(antes.get(a2, a2.hp))
			if subiu > 0.0:
				cura_entregue += subiu
				## DE QUEM veio: a cura é creditada a quem agiu naquele passo.
				## "Sem curandeiro" não quer dizer "sem cura" — 212 pontos por
				## luta entram mesmo sem o Reger em campo, e saber de onde muda
				## o que o empate de 15 de 18 queria dizer.
				var autor := "%s (%s)" % [u.unit_name, plano.acao if plano != null else "-"]
				cura_por_autor[autor] = float(cura_por_autor.get(autor, 0.0)) + subiu
		b.avancar_turno()
