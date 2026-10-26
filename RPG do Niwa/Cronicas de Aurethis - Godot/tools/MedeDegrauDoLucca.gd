extends SceneTree

## OS TRÊS NÚMEROS DO DEGRAU DO LUCCA (pedido do Diretor, 25/10/2026).
##
##   godot --headless --path . --script res://tools/MedeDegrauDoLucca.gd
##
## O degrau do Lucca deriva de `lucca_chamado_shiva` — a Morana —, que é uma
## INVOCAÇÃO. A cobrança das invocações reprova porque afirma dezesseis e agora
## existem dezessete. Qual dos dois muda depende de três coisas, e de mais nada:
##
##   1. o degrau PÕE CORPO no tabuleiro, ou a criatura entra, acerta e sai?
##   2. quantas vezes ele sai numa luta, com a recarga que tem?
##   3. o que ele entrega comparado ao ATAQUE BÁSICO do Lucca?
##
## Nada aqui é ficha: as lutas são reais (`TacticsBattle` + `TacticsAI`), o dano
## sai da diferença de HP dos inimigos em campo, e a contagem de corpos é feita
## no tabuleiro, antes e depois de cada lançamento. Prévia não é o golpe.

## A masmorra de onde saem os GRUPOS de bicho, e o CENARIO onde a luta corre,
## sao dois ids diferentes — e trocar um pelo outro nao da erro: da trinta
## lutas sem inimigo nenhum e todos os numeros em zero.
const MASMORRA := "santuario_raizes"
const CENARIO := "vaelthar"
const LUTAS := 30
const SEMENTE := 90125
const GRUPO: Array[String] = ["Lucca", "Kobbin", "Juka", "Lu", "Reger"]

var _corpos_antes := 0
var _corpos_depois := 0
var _lancamentos := 0
var _turnos_do_lucca := 0
var _dano_degrau := 0.0
var _dano_ataque := 0.0
var _ataques := 0
## QUANTOS NAO ENCOSTARAM EM NINGUEM. Media sobre lancamento que errou mede
## a decisao da IA, nao a forca do golpe — e as duas respostas sao diferentes.
var _degrau_em_branco := 0
var _ataque_em_branco := 0
var _degrau_maior := 0.0
## O DENOMINADOR. "4,7 de dano" nao se le sozinho: le-se contra a vida do
## bicho que levou. Sem isto o numero parece grande ou pequeno a gosto.
var _vida_dos_bichos := 0.0
var _quantos_bichos := 0
## A LUTA ACABOU? Medir magnitude em luta que nao fecha e medir no cenario
## errado: no nivel 8 o grupo bate 1,3 num bicho de 278 e o passo-limite
## estoura. Sem esta conta, 4,7 de dano parece um numero e e um artefato.
var _fechadas := 0
var _estouradas := 0
var _passos := 0


func _initialize() -> void:
	var d := NodeCatalog.degrau_de("Lucca")
	print("== OS TRES NUMEROS DO DEGRAU DO LUCCA ==")
	print("degrau: %s (de %s), poder %.2f, alvo %s, forma %s, recarga %d, custo %d\n" % [
		String(d.get("id", "")),
		String(NodeCatalog.referencia_do_degrau("Lucca").get("id", "")),
		float(d.get("poder", 0.0)), String(d.get("alvo", "?")),
		String(d.get("forma", "?")), int(d.get("recarga", 0)),
		int(d.get("custo_mp", 0))])

	## NA FAIXA DECLARADA, e dito em voz alta.
	##
	## A primeira corrida usou `PartyLoadout.sugestao()` cru, que da nivel 8,
	## contra uma masmorra cuja faixa de grupo e 13..16 pela regua do proprio
	## projeto (`Escalonamento.faixa_do_grupo`). Cinco niveis abaixo: o soco do
	## Lucca entregava 1,3 num bicho de 278 de vida, e "o degrau vale 3,65x o
	## soco" era artefato de cenario, nao medida. Ver a memoria
	## [[medir-no-cenario-errado]].
	var faixa: Array = Escalonamento.faixa_do_grupo(MASMORRA)
	var l := PartyLoadout.sugestao()
	if faixa.size() >= 2:
		l.nivel = int(round((float(faixa[0]) + float(faixa[1])) / 2.0))
	print("faixa de grupo declarada para %s: %s — medindo no nivel %d
" % [
		MASMORRA, faixa, l.nivel])
	if faixa.size() >= 2 and (l.nivel < int(faixa[0]) or l.nivel > int(faixa[1])):
		push_error("FORA DA FAIXA: nivel %d contra faixa %s. Nao se mede aqui."
			% [l.nivel, faixa])
		quit(1)
		return

	for luta in range(LUTAS):
		var b := TacticsBattle.new(SEMENTE + luta * 7)
		var aliados: Array[TacticalUnit] = []
		for quem: String in GRUPO:
			aliados.append(l.unidade(quem))
		var inimigos: Array[TacticalUnit] = []
		var grupos := _grupos_da_masmorra()
		var deste: Array = grupos[luta % grupos.size()] if not grupos.is_empty() else []
		for id: String in deste:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed != null:
				inimigos.append(UnitFactory.do_inimigo(ed))
		if inimigos.is_empty():
			continue
		for i: TacticalUnit in inimigos:
			_vida_dos_bichos += i.max_hp
			_quantos_bichos += 1
		b.iniciar(CENARIO, aliados, inimigos)
		_rodar(b, String(d.get("id", "")))

	## SEM OBSERVACAO NAO HA CONCLUSAO. A primeira corrida desta bancada deu
	## zero lancamentos e ainda assim imprimiu "nao poe corpo" — conclusao
	## tirada de populacao vazia, que e o defeito que esta casa persegue.
	if _lancamentos == 0 or _turnos_do_lucca == 0:
		push_error(("SEM OBSERVACAO: %d turnos do Lucca, %d lancamentos em %d "
			+ "lutas. Nenhum dos tres numeros foi medido — nao ha o que ler "
			+ "abaixo.") % [_turnos_do_lucca, _lancamentos, LUTAS])
		quit(1)
		return

	print("0. AS LUTAS FECHARAM?")
	print("   fecharam: %d de %d, estouraram o passo-limite: %d, %.0f passos por luta"
		% [_fechadas, LUTAS, _estouradas, float(_passos) / LUTAS])
	## O passo-limite nao e criterio de faixa — ele e criterio de luta que
	## travou. Duas de trinta estourando com o grupo CINCO niveis abaixo foram
	## o sintoma; a faixa quem diz e o `Escalonamento`, e ela e conferida antes
	## de a primeira luta comecar. Aqui so se avisa que a media exclui as que
	## nao fecharam.
	if _estouradas > 0:
		print("   -> %d luta(s) travaram no passo-limite; a magnitude abaixo as inclui."
			% _estouradas)
	print("")
	print("1. CORPO NO TABULEIRO")
	print("   unidades em campo antes dos lancamentos: %d" % _corpos_antes)
	print("   unidades em campo depois:                %d" % _corpos_depois)
	print("   -> %s\n" % ("PÕE CORPO" if _corpos_depois > _corpos_antes
		else "NAO poe corpo: a criatura nao fica no tabuleiro"))

	print("2. FREQUENCIA, em %d lutas reais" % LUTAS)
	print("   turnos do Lucca:   %d" % _turnos_do_lucca)
	print("   lancamentos do degrau: %d (%.2f por luta, %.0f%% dos turnos dele)" % [
		_lancamentos, float(_lancamentos) / LUTAS,
		100.0 * _lancamentos / maxf(1.0, _turnos_do_lucca)])

	print("\n3. ENTREGA, contra o ataque basico DELE")
	var vida := _vida_dos_bichos / maxf(1.0, float(_quantos_bichos))
	print("   vida media do bicho desta masmorra: %.0f (%d bichos)" % [
		vida, _quantos_bichos])
	var md := _dano_degrau / maxf(1.0, _lancamentos)
	var ma := _dano_ataque / maxf(1.0, _ataques)
	print("   degrau: %d lancamentos, %.1f de dano por lancamento" % [_lancamentos, md])
	print("   atacar: %d golpes, %.1f de dano por golpe" % [_ataques, ma])
	print("   -> degrau vale %.2fx o soco dele" % (md / maxf(0.01, ma)))
	print("   -> em vida de bicho: degrau %.1f%%, soco %.1f%% por uso" % [
		100.0 * md / maxf(1.0, vida), 100.0 * ma / maxf(1.0, vida)])
	print("")
	print("   EM BRANCO (nao encostou em ninguem):")
	print("     degrau: %d de %d (%.0f%%)" % [_degrau_em_branco, _lancamentos,
		100.0 * _degrau_em_branco / maxf(1.0, float(_lancamentos))])
	print("     atacar: %d de %d (%.0f%%)" % [_ataque_em_branco, _ataques,
		100.0 * _ataque_em_branco / maxf(1.0, float(_ataques))])
	var acertos := _lancamentos - _degrau_em_branco
	var acertos_a := _ataques - _ataque_em_branco
	print("   SO OS QUE ACERTARAM:")
	print("     degrau: %d acertos, %.1f por acerto (maior: %.1f)" % [
		acertos, _dano_degrau / maxf(1.0, float(acertos)), _degrau_maior])
	print("     atacar: %d acertos, %.1f por acerto" % [
		acertos_a, _dano_ataque / maxf(1.0, float(acertos_a))])
	quit(0)


func _rodar(b: TacticsBattle, id_degrau: String) -> void:
	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			continue
		var plano := TacticsAI.decidir(b, u)
		var e_lucca: bool = u.unit_name == "Lucca"
		if e_lucca:
			_turnos_do_lucca += 1
		var hp_antes := _hp_dos_inimigos(b)
		var corpos := b.aliados.size() + b.inimigos.size()
		var lancou := false
		var socou := false
		if plano != null:
			if plano.destino != u.cell:
				b.mover_para(plano.destino)
			if plano.acao == "habilidade" and plano.habilidade != null:
				lancou = e_lucca and plano.habilidade.id == id_degrau
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				socou = e_lucca
				b.atacar(plano.alvo)
		if lancou:
			_lancamentos += 1
			var saiu := maxf(0.0, hp_antes - _hp_dos_inimigos(b))
			if saiu <= 0.0:
				_degrau_em_branco += 1
			_degrau_maior = maxf(_degrau_maior, saiu)
			_corpos_antes += corpos
			_corpos_depois += b.aliados.size() + b.inimigos.size()
			_dano_degrau += maxf(0.0, hp_antes - _hp_dos_inimigos(b))
		elif socou:
			_ataques += 1
			var bateu := maxf(0.0, hp_antes - _hp_dos_inimigos(b))
			if bateu <= 0.0:
				_ataque_em_branco += 1
			_dano_ataque += bateu
		b.avancar_turno()
	_passos += 400 - limite
	if b.fase == TacticsBattle.Fase.FIM:
		_fechadas += 1
	else:
		_estouradas += 1


func _hp_dos_inimigos(b: TacticsBattle) -> float:
	var soma := 0.0
	for i: TacticalUnit in b.inimigos:
		soma += maxf(0.0, i.hp)
	return soma


static func _grupos_da_masmorra() -> Array:
	var fora: Array = []
	for b: Variant in Vilas.bichos(MASMORRA):
		var d := b as Dictionary
		var g: Array = d.get("grupo", [d.get("bicho", "")])
		if not g.is_empty():
			fora.append(g)
	return fora
