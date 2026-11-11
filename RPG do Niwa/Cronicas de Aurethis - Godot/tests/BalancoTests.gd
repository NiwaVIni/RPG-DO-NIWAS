extends Node

## Suíte de BALANÇO: cobra do bestiário o que ele promete.
##
## As outras suítes perguntam "funciona?". Esta pergunta **"é justo?"**, que é
## uma pergunta diferente e que nenhum teste de mecânica alcança: um inimigo com
## dez mil de vida funciona perfeitamente.
##
## Tudo aqui é medido em GOLPES DE REFERÊNCIA — quantos ataques de um personagem
## da curva base, no nível do próprio bicho, ele aguenta. É a unidade que o
## jogador sente, e a única em que faz sentido comparar um Trapaceiro de nível 5
## com um Colosso de nível 20.
##
##   godot --headless --path . res://tests/BalancoTests.tscn

const PASTA := "res://data/enemies/"

## As faixas de cada papel, em golpes de referência.
##
## São largas de propósito: a suíte existe para pegar o inimigo que está FORA da
## própria categoria, não para engessar o desenho. Faixa apertada vira uma suíte
## que reprova toda ideia nova, e aí alguém a desliga.
const FAIXAS := {
	"comum": [3, 10],
	"rapido": [2, 10],
	"magico": [3, 12],
	"suporte": [5, 14],
	"raro": [1, 3],
	"tanque": [10, 30],
	"mini_chefe": [12, 30],
	"chefe": [25, 60],
}

var _ok_n := 0
var _falhou := 0
var _fichas: Array[EnemyData] = []

## Quantos `.tres` existem na pasta, contados antes de qualquer `load`.
##
## Existe para a guarda de vacuidade ter com o que se comparar. A guarda era
## `_fichas.size() >= 27` com **83 fichas na pasta** — ou seja ela pegava o vazio
## total e **não pegava perda parcial**: se o `load` devolvesse nulo para
## cinquenta fichas, as 38 cobranças deste arquivo varreriam 33 e passariam todas
## verdes, porque **todas elas afirmam "nenhuma ficha violou a regra"** e ficha
## que não carregou não viola nada.
##
## E perda parcial não é hipótese remota: `load(...) as EnemyData` devolve nulo em
## silêncio quando a classe muda de nome, quando o `.tres` é salvo por uma versão
## incompatível, ou quando o script da classe não compila. **Trunca calado em vez
## de recusar**, que é a família de defeito mais caro deste projeto.
var _tres_na_pasta := 0


func _ready() -> void:
	_carregar()
	_teste_toda_ficha_tem_papel()
	_teste_o_documento_conta_as_fichas_certas()
	_teste_recompensa_bate_com_a_formula()
	_teste_ninguem_e_invulneravel()
	_teste_faixa_de_cada_papel()
	_teste_promessa_do_tanque()
	_teste_promessa_do_rapido()
	_teste_promessa_do_magico()
	_teste_promessa_do_suporte()
	_teste_promessa_do_raro()
	_teste_cada_papel_tem_o_truque_dele()
	_teste_o_rapido_chega_antes_do_grupo()
	_teste_ninguem_fora_de_chefe_vira_muro()
	_teste_cada_espirito_tem_o_proprio_elemento()
	_teste_o_bestiario_conjura_as_tres_coisas()
	_teste_a_barreira_do_inimigo_nao_cura()
	_teste_o_inimigo_paga_e_deixa_esfera()
	_teste_a_loja_e_de_cada_cidade()
	_teste_a_vitoria_entrega_tudo()
	_teste_o_inimigo_escala_pela_regiao()
	_teste_a_regua_mede_a_lista_de_combate()
	_teste_toda_masmorra_e_povoada_na_faixa()
	_teste_toda_regiao_tem_de_onde_sortear_bicho()
	_teste_todo_papel_tem_habilidade_declarada()
	_teste_o_chefe_tem_segundo_ato()
	_teste_o_elite_conjura()
	_teste_todo_bicho_responde_sobre_item()
	_teste_o_item_e_o_ultimo_recurso_da_ia()
	_teste_o_item_cura_menos_que_a_magia()
	_teste_todo_chefe_tem_assinatura()
	_teste_o_chefe_nao_age_sempre_por_ultimo()
	_teste_o_mini_chefe_nao_cai_como_bicho_comum()
	_teste_todo_inimigo_pode_usar_a_habilidade()
	_teste_o_grupo_de_abertura_paga_o_ritmo()
	_teste_exp_vira_nivel_e_nivel_vira_bp()
	_teste_o_suporte_realmente_cura()
	_teste_toda_familia_esta_registrada()
	_teste_orcamento_das_vestes()
	_teste_ninguem_e_outra_pessoa_menos_alguma_coisa()
	_teste_nenhuma_ancora_e_outra_menos_alguma_coisa()
	_teste_o_mirim_e_o_debuffer()
	_teste_o_debuff_sobrevive_a_imunidade()
	_teste_nenhum_arquivo_da_arvore_tem_texto_quebrado()
	_teste_o_contador_de_triplas_esta_em_repouso()

	print("\n%d passou, %d falhou" % [_ok_n, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_ok_n += 1
		print("  ok   ", texto)
	else:
		_falhou += 1
		print("  FALHA ", texto)


func _carregar() -> void:
	var dir := DirAccess.open(PASTA)
	if dir == null:
		push_error("Sem pasta de inimigos.")
		return
	var arquivos := dir.get_files()
	arquivos.sort()
	for arquivo in arquivos:
		if not arquivo.ends_with(".tres"):
			continue
		## Conta o ARQUIVO antes de tentar carregar, e é isso que dá à guarda de
		## vacuidade um número contra o qual se comparar. Ver `_tres_na_pasta`.
		_tres_na_pasta += 1
		var ed := load(PASTA + arquivo) as EnemyData
		if ed != null:
			_fichas.append(ed)


## Quem tem este papel, entre todas as fichas.
func _do_papel(papel: String) -> Array[EnemyData]:
	var saida: Array[EnemyData] = []
	for ed: EnemyData in _fichas:
		if Bestiario.papel_de(ed) == papel:
			saida.append(ed)
	return saida


## A leva de um bicho: os outros do mesmo nível, mais ou menos. Comparar um
## elite com um comum de outra faixa não diz nada — o que importa é se, DENTRO
## da mesma altura de jogo, o tanque é mais duro que o comum.
func _comum_da_leva(ed: EnemyData) -> EnemyData:
	var melhor: EnemyData = null
	var menor := 999
	for outro: EnemyData in _do_papel(Bestiario.COMUM):
		var d: int = absi(outro.level - ed.level)
		if d < menor:
			menor = d
			melhor = outro
	return melhor


## A vida média de uma família. Serve para medir cura e ameaça contra o corpo
## que elas de fato encontram em campo.
func _vida_media_da_familia(familia: String) -> float:
	var soma := 0.0
	var n := 0
	for ed: EnemyData in _fichas:
		if ed.family == familia:
			soma += ed.mhp
			n += 1
	return soma / maxf(1.0, float(n))


## --- Os testes ----------------------------------------------------------------

func _teste_toda_ficha_tem_papel() -> void:
	print("\n[todo bicho declara a função dele]")
	## A GUARDA DE VACUIDADE DE TODO ESTE ARQUIVO, e ela compara com a PASTA.
	##
	## As 38 cobranças daqui varrem `_fichas` e afirmam "nenhuma violou a regra".
	## Ficha que não carregou não viola nada, então **toda cobrança deste arquivo
	## fica mais fraca na proporção das fichas perdidas** — e perdidas em silêncio,
	## porque `load(...) as EnemyData` devolve nulo sem reclamar. Esta é a única
	## linha que separa "conferi as 83" de "conferi as 33 que carregaram".
	##
	## Era `>= 27` contra 83 na pasta: pegava o vazio total e deixava passar a
	## perda de dois terços. Agora é IGUALDADE com a contagem de arquivos, que é o
	## único número que não envelhece quando se acrescenta bicho ao bestiário —
	## um `>= 80` chapado reprovaria no dia em que alguém somasse a 84ª ficha, e
	## um limiar que incomoda é um limiar que alguém afrouxa.
	_ok(_tres_na_pasta > 0 and _fichas.size() == _tres_na_pasta,
		"as %d fichas da pasta carregaram todas (%d lidas)" % [
			_tres_na_pasta, _fichas.size()])

	## Os OITO papéis que o cliente listou têm de existir de verdade. Antes desta
	## passada faltavam dois: nenhum inimigo curava, e nenhum pagava caro por ser
	## incomum. "Suporte" e "raro" existiam na lista de desejos e em lugar nenhum
	## no jogo.
	var vazios: Array[String] = []
	for papel: String in Bestiario.PAPEIS:
		if _do_papel(papel).is_empty():
			vazios.append(papel)
	_ok(vazios.is_empty(), "os oito papéis têm ao menos um representante%s" % (
		"" if vazios.is_empty() else " — faltam: " + ", ".join(vazios)))


func _teste_o_documento_conta_as_fichas_certas() -> void:
	print("\n[o documento conta as fichas que existem]")
	## A ÂNCORA DO TEXTO QUE O CLIENTE LÊ, e ela existe porque o número andou
	## sozinho de 60 para 83 sem nada reprovar.
	##
	## A guarda de vacuidade lá em cima compara `_fichas` com a PASTA, e por isso
	## nunca envelhece — mas também nunca olha para fora do código. Em 30/10/2026
	## o `README.md`, o `STATUS.md` em três linhas e o `Glossario.md` diziam 60
	## fichas e "50 comuns + 10 chefes", e a pasta tinha 83 com doze mini-chefes.
	## Foram vinte e três bichos acrescentados em semanas diferentes sem que nada
	## obrigasse quem acrescentou a tocar no texto. O `STATUS.md` chegou a
	## discordar de si mesmo: uma QUARTA linha dele já dizia "40 das 83 fichas".
	##
	## ## As três formas que esta cobrança NÃO tem, cada uma descartada por medida
	##
	## **Varrer todo "N fichas" dos documentos** reprovaria o certo. Medido: o
	## `STATUS.md` fala de "5 das 8 fichas dos cenários", "6 fichas (trecho VI)" e
	## "15 bichos" — recortes legítimos. Vermelha que grita no caso certo é
	## vermelha que alguém afrouxa.
	##
	## **Exigir só que o arquivo contenha o número** passa de leve: um `83` em
	## qualquer parágrafo deixaria a linha errada de pé com o `60` nela.
	##
	## **Fixar a frase inteira** — a primeira versão desta cobrança, escrita hoje
	## mesmo — pune o conserto: reescrever a prosa sem mexer no número fica
	## vermelho, e vermelho de redação ensina a desligar. A ressalva é do SISTEMAS,
	## e é procedente.
	##
	## O que sobra é ancorar por ASSUNTO DA LINHA: o pedaço estável que diz do que
	## a frase trata tem de existir, e a linha onde ele mora tem de carregar o
	## número da pasta. A prosa em volta fica livre; o número, não. E o recorte é
	## por NOME DE ARQUIVO, que é o que mantém de fora as três menções históricas
	## preservadas de propósito: as "60 fichas antigas" que o `AfinarBestiario`
	## regravou (comentário desta própria suíte), as "39 das 60 fichas velhas" do
	## `BESTIARIO_15_A_24.md` e o item fechado do `Backlog.md`. Medida de estado
	## passado não envelhece, e reescrevê-la apagaria o registro de uma rodada que
	## aconteceu.
	var contratos := [
		["res://README.md", "Bestiário de"],
		["res://STATUS.md", "fichas em `data/enemies/`"],
		["res://STATUS.md", "fichas de bicho"],
		["res://00-Coordenacao/Glossario.md", "lado a lado"],
	]
	var quantas := str(_tres_na_pasta)
	for c: Array in contratos:
		var caminho := String(c[0])
		var assunto := String(c[1])
		var texto := FileAccess.get_file_as_string(caminho)
		## Documento que não abriu não é documento que concorda, e assunto que
		## sumiu não é assunto que confere. Sem estas duas linhas, apagar o README
		## — ou reescrever a frase até o assunto desaparecer — deixaria a cobrança
		## VERDE: texto que não existe não contém número errado nenhum.
		_ok(not texto.is_empty(), "%s abriu para ser conferido" % caminho)
		var achadas: Array[String] = []
		for linha: String in texto.split("\n"):
			if linha.contains(assunto):
				achadas.append(linha.strip_edges())
		_ok(achadas.size() == 1, "%s tem UMA linha sobre \"%s\" (achei %d)" % [
			caminho, assunto, achadas.size()])
		if achadas.size() != 1:
			continue
		## E A LINHA DIZ O NÚMERO DA PASTA. A vermelha imprime a linha inteira
		## porque dizer só "o número está errado" deixa quem lê a dois greps de
		## saber qual número está lá — e essa distância é o que faz um leitor
		## apressado consertar o lado errado da âncora: trocar o número do teste é
		## mais fácil que contar a pasta.
		_ok(achadas[0].contains(quantas),
			"%s diz %s na linha sobre \"%s\" — a linha é: %s" % [
				caminho, quantas, assunto, achadas[0]])


func _teste_recompensa_bate_com_a_formula() -> void:
	print("\n[a recompensa sai da conta, e não do gosto]")
	## Este é o teste que impede a tabela de voltar a ser digitada à mão. Todo
	## comum dava 12, todo elite 23 — o Guardião de Pedra custava cinco vezes e
	## meia o trabalho do Trapaceiro pelo mesmo pagamento.
	var fora: Array[String] = []
	for ed: EnemyData in _fichas:
		var esperado := Bestiario.exp_de(ed)
		if ed.exp_reward != esperado:
			fora.append("%s (%d, devia ser %d)" % [
				ed.enemy_name, ed.exp_reward, esperado])
	_ok(fora.is_empty(), "todo .tres bate com `Bestiario.exp_de`%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora)))

	## E ninguém paga zero: bicho que não vale nada é bicho que o jogador
	## aprende a contornar, e contornar inimigo é o oposto de um jogo tático.
	var sem_paga: Array[String] = []
	for ed: EnemyData in _fichas:
		if ed.exp_reward <= 0:
			sem_paga.append(ed.enemy_name)
	_ok(sem_paga.is_empty(), "ninguém vale zero%s" % (
		"" if sem_paga.is_empty() else " — " + ", ".join(sem_paga)))

	## E o MP também, que é a metade desta régua que ninguém estava cobrando.
	##
	## Descoberto em 06/10/2026: rodar `AfinarBestiario` regravou o `mmp` de 39
	## das 60 fichas antigas. Nunca a EXP — só o MP. Elas estavam desafinadas
	## havia tempo e **nenhum teste podia pegar**, porque
	## `UnitFactory.do_inimigo` faz `max_mp = maxf(ed.mmp, Bestiario.mp_de(ed))`:
	## o motor já usava o maior dos dois, então o arquivo mentia sem machucar
	## ninguém, e a mentira era invisível de fora.
	##
	## É o "ficha montada não é o `.tres`" pelo avesso: ali a unidade montada
	## tinha mais verdade que a tabela, e aqui o motor CORRIGIA a tabela em
	## silêncio. As duas vezes o defeito foi o mesmo — cobrar no lugar onde a
	## resposta já estava consertada.
	var mp_torto: Array[String] = []
	for ed: EnemyData in _fichas:
		var mp_esperado := Bestiario.mp_de(ed)
		if not is_equal_approx(ed.mmp, mp_esperado):
			mp_torto.append("%s (%d, devia ser %d)" % [
				ed.enemy_name, int(ed.mmp), int(mp_esperado)])
	_ok(mp_torto.is_empty(), "e todo .tres bate com `Bestiario.mp_de`%s" % (
		"" if mp_torto.is_empty() else " — " + ", ".join(mp_torto)))


func _teste_ninguem_e_invulneravel() -> void:
	print("\n[ninguém é parede pelos dois lados]")
	## Um inimigo pode ser imune ao braço (é o que faz um tanque interessante),
	## mas não pode ser imune às duas vias ao mesmo tempo: aí não há grupo que o
	## derrube, e a batalha vira uma parede sem porta.
	var presos: Array[String] = []
	for ed: EnemyData in _fichas:
		var golpes := Bestiario.golpes_para_cair(ed)
		if golpes > 60:
			presos.append("%s (%d golpes)" % [ed.enemy_name, golpes])
	_ok(presos.is_empty(), "ninguém precisa de mais de 60 golpes%s" % (
		"" if presos.is_empty() else " — " + ", ".join(presos)))

	## E ninguém é inofensivo: um bicho que não consegue tirar vida nenhuma de
	## um alvo da curva base é decoração que come turno.
	var inofensivos: Array[String] = []
	for ed: EnemyData in _fichas:
		if Bestiario.ameaca(ed) <= 1.5:
			inofensivos.append(ed.enemy_name)
	_ok(inofensivos.is_empty(), "ninguém é inofensivo%s" % (
		"" if inofensivos.is_empty() else " — " + ", ".join(inofensivos)))


func _teste_faixa_de_cada_papel() -> void:
	print("\n[cada papel cai na faixa de dureza dele]")
	var fora: Array[String] = []
	for ed: EnemyData in _fichas:
		var papel := Bestiario.papel_de(ed)
		var faixa: Array = FAIXAS.get(papel, [])
		if faixa.is_empty():
			continue
		var golpes := Bestiario.golpes_para_cair(ed)
		if golpes < int(faixa[0]) or golpes > int(faixa[1]):
			fora.append("%s: %d golpes, faixa de %s é %d..%d" % [
				ed.enemy_name, golpes, papel, int(faixa[0]), int(faixa[1])])
	_ok(fora.is_empty(), "nenhum bicho está fora da faixa do papel dele%s" % (
		"" if fora.is_empty() else "\n         " + "\n         ".join(fora)))


func _teste_promessa_do_tanque() -> void:
	print("\n[tanque: %s]" % Bestiario.PROMESSAS[Bestiario.TANQUE])
	var fracos: Array[String] = []
	## QUEM SAI DA CONTA TEM DE DEIXAR NOME: sem esta lista o caso saia
	## calado e a cobranca abaixo ficava VERDE sobre menos sujeitos.
	var sem_leva: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.TANQUE):
		var comum := _comum_da_leva(ed)
		if comum == null:
			sem_leva.append(ed.enemy_name)
			continue
		var meu := Bestiario.golpes_para_cair(ed)
		var dele := Bestiario.golpes_para_cair(comum)
		if meu < dele * 2:
			fracos.append("%s aguenta %d contra os %d de %s" % [
				ed.enemy_name, meu, dele, comum.enemy_name])
	_ok(fracos.is_empty(), "todo tanque aguenta o dobro do comum da leva%s" % (
		"" if fracos.is_empty() else " — " + ", ".join(fracos)))
	_ok(sem_leva.is_empty(),
		"e nenhum tanque ficou sem comum da leva para comparar%s" % (
			"" if sem_leva.is_empty() else " - %d sairam da conta calados: %s"
				% [sem_leva.size(), ", ".join(sem_leva)]))


func _teste_promessa_do_rapido() -> void:
	print("\n[rápido: %s]" % Bestiario.PROMESSAS[Bestiario.RAPIDO])
	var lentos: Array[String] = []
	## QUEM SAI DA CONTA TEM DE DEIXAR NOME: sem esta lista o caso saia
	## calado e a cobranca abaixo ficava VERDE sobre menos sujeitos.
	var sem_leva_rapido: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.RAPIDO):
		var comum := _comum_da_leva(ed)
		if comum == null:
			sem_leva_rapido.append(ed.enemy_name)
			continue
		if ed.agi <= comum.agi:
			lentos.append("%s (%d) não passa de %s (%d)" % [
				ed.enemy_name, int(ed.agi), comum.enemy_name, int(comum.agi)])
	_ok(lentos.is_empty(), "todo rápido é mais ágil que o comum da leva%s" % (
		"" if lentos.is_empty() else " — " + ", ".join(lentos)))
	_ok(sem_leva_rapido.is_empty(),
		"e nenhum rapido ficou sem comum da leva para comparar%s" % (
			"" if sem_leva_rapido.is_empty() else " - %d sairam calados: %s"
				% [sem_leva_rapido.size(), ", ".join(sem_leva_rapido)]))


func _teste_promessa_do_magico() -> void:
	print("\n[mágico: %s]" % Bestiario.PROMESSAS[Bestiario.MAGICO])
	## Esta pegou uma incoerência real: metade da família dos Ecos estava
	## marcada como mágica e feria muito mais pelo Golpe que pelo Dom. Fantasma
	## que dá porrada é um desenho possível, mas então não é o mágico do
	## bestiário, e a etiqueta estava mentindo para o jogador.
	var socadores: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.MAGICO):
		if ed.mat <= ed.atk:
			socadores.append("%s: Dom %d, Golpe %d" % [
				ed.enemy_name, int(ed.mat), int(ed.atk)])
	_ok(socadores.is_empty(), "todo mágico fere mais pelo Dom%s" % (
		"" if socadores.is_empty() else " — " + ", ".join(socadores)))


func _teste_promessa_do_suporte() -> void:
	print("\n[suporte: %s]" % Bestiario.PROMESSAS[Bestiario.SUPORTE])
	var lista := _do_papel(Bestiario.SUPORTE)
	_ok(not lista.is_empty(), "existe suporte no bestiário (%d)" % lista.size())
	for ed: EnemyData in lista:
		var s := Bestiario.habilidade_de(ed)
		_ok(s != null and s.tipo == "cura",
			"%s leva uma habilidade de CURA (%s)" % [
				ed.enemy_name, s.nome if s != null else "nenhuma"])
		var comum := _comum_da_leva(ed)
		if comum != null:
			_ok(ed.atk < comum.atk,
				"%s bate menos que %s (%d contra %d) — ele não ganha sozinho" % [
					ed.enemy_name, comum.enemy_name, int(ed.atk), int(comum.atk)])
		## E a cura tem de valer alguma coisa: um curandeiro que devolve 5 de
		## vida por turno é um inimigo que só faz a luta durar.
		if s != null:
			## A régua é a vida de quem ele CURA — os companheiros de família —
			## e não a do comum da leva. O suporte dos Ecos remenda Ecos; medir
			## contra um Wyrm de outra família reprovava por comparar com a
			## barra errada, que é pior que não medir.
			var cura := ed.mat * s.poder
			var alvo_tipico := _vida_media_da_familia(ed.family)
			_ok(cura >= alvo_tipico * 0.20,
				"o Remendo devolve %d, contra os %d de vida típicos da família" % [
					int(cura), int(alvo_tipico)])


func _teste_promessa_do_raro() -> void:
	print("\n[raro: %s]" % Bestiario.PROMESSAS[Bestiario.RARO])
	var lista := _do_papel(Bestiario.RARO)
	_ok(not lista.is_empty(), "existe raro no bestiário (%d)" % lista.size())
	## O maior pagamento de um comum, para o raro ter de superá-lo.
	var teto := 0
	for ed: EnemyData in _do_papel(Bestiario.COMUM):
		teto = maxi(teto, ed.exp_reward)
	for ed: EnemyData in lista:
		_ok(Bestiario.golpes_para_cair(ed) <= 3,
			"%s cai em %d golpes" % [ed.enemy_name, Bestiario.golpes_para_cair(ed)])
		_ok(ed.exp_reward > teto,
			"e paga %d, acima dos %d do melhor comum" % [ed.exp_reward, teto])


func _teste_cada_papel_tem_o_truque_dele() -> void:
	print("\n[o papel promete, e agora o papel TEM o que cumprir a promessa]")

	## Antes daqui, três papéis eram só faixa de dureza: o tanque aguentava o
	## dobro e ninguém precisava bater nele, o rápido chegava antes e chegar
	## antes não pesava, e o raro caía em dois golpes sem ter como cobrar os dois.
	## A ficha dizia a função; o turno não.
	var tanque := TacticalSkillbook.do_papel(Bestiario.TANQUE)
	_ok(tanque != null and tanque.provoca > 0 and tanque.condicao == "guarda",
		"o tanque puxa o golpe e fecha a guarda (%s)" % (
			"nenhuma" if tanque == null else "%s, provoca %d, %s" % [
				tanque.nome, tanque.provoca, tanque.condicao]))
	var rapido := TacticalSkillbook.do_papel(Bestiario.RAPIDO)
	_ok(rapido != null and rapido.golpes >= 2,
		"o rápido bate duas vezes no turno que ganhou (%s)" % (
			"nenhuma" if rapido == null else "%s, %d golpes" % [rapido.nome, rapido.golpes]))
	var raro := TacticalSkillbook.do_papel(Bestiario.RARO)
	_ok(raro != null and raro.condicao == "cegueira",
		"o raro atrapalha a mira de quem veio buscá-lo (%s)" % (
			"nenhuma" if raro == null else "%s, %s" % [raro.nome, raro.condicao]))

	## E o truque do papel chega mesmo ao bicho, que é onde ele conta.
	var sem_truque: Array[String] = []
	for ed: EnemyData in _fichas:
		var papel := Bestiario.papel_de(ed)
		if not [Bestiario.TANQUE, Bestiario.RAPIDO, Bestiario.RARO].has(papel):
			continue
		var achou := false
		for s: TacticalSkill in Bestiario.habilidades_de(ed):
			if s.id == TacticalSkillbook.POR_PAPEL[papel]["id"]:
				achou = true
		if not achou:
			sem_truque.append(ed.enemy_name)
	_ok(sem_truque.is_empty(), "e todo bicho desses papéis leva o truque em campo%s" % (
		"" if sem_truque.is_empty() else " — " + ", ".join(sem_truque)))


func _teste_o_rapido_chega_antes_do_grupo() -> void:
	print("\n[rápido: antes do GRUPO, e não só antes do irmão de leva]")

	## A promessa antiga comparava o rápido com o comum da própria família, e
	## quatro deles passavam sendo mais lentos que o personagem de referência do
	## nível deles — ou seja, o jogador agia primeiro, sempre. "Rápido" era um
	## nome no papel: quem chega depois do grupo inteiro não é rápido, é comum
	## com outra etiqueta.
	var lentos: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.RAPIDO):
		var regua := Bestiario.agi_ref(ed.level)
		if ed.agi < regua:
			lentos.append("%s (%d contra %d)" % [ed.enemy_name, int(ed.agi), int(regua)])
	_ok(lentos.is_empty(), "todo rápido passa da régua de agilidade do nível dele%s" % (
		"" if lentos.is_empty() else " — " + ", ".join(lentos)))


func _teste_ninguem_fora_de_chefe_vira_muro() -> void:
	print("\n[fora dos chefes, a luta tem fim]")

	## O teto geral é 60 golpes, e ele existe para o caso extremo. Um bicho de
	## encontro comum precisa de um teto MUITO mais baixo: derrubar um tanque de
	## vinte e sete golpes é meia batalha num inimigo só, e isso some na média.
	var muros: Array[String] = []
	for ed: EnemyData in _fichas:
		var papel := Bestiario.papel_de(ed)
		if papel == Bestiario.CHEFE or papel == Bestiario.MINI_CHEFE:
			continue
		var golpes := Bestiario.golpes_para_cair(ed)
		if golpes > 20:
			muros.append("%s (%d)" % [ed.enemy_name, golpes])
	_ok(muros.is_empty(), "nenhum bicho de encontro comum passa de 20 golpes%s" % (
		"" if muros.is_empty() else " — " + ", ".join(muros)))


func _teste_cada_espirito_tem_o_proprio_elemento() -> void:
	print("\n[quatro espíritos, quatro elementos — e não quatro nomes]")

	## Os quatro Espíritos Elementais tinham ficha idêntica, família idêntica e o
	## mesmo par de truques: o elemento estava só no nome. Um espírito de fogo
	## que não queima e um de gelo que não prende são o mesmo bicho pintado de
	## cores diferentes.
	var vistos := {}
	var faltando: Array[String] = []
	for ed: EnemyData in _fichas:
		if ed.family != "Espiritos Elementais":
			continue
		var propria := TacticalSkillbook.do_inimigo(ed.enemy_name)
		if propria == null:
			faltando.append(ed.enemy_name)
			continue
		vistos[propria.elemento] = ed.enemy_name
	_ok(faltando.is_empty(), "cada espírito tem uma habilidade própria%s" % (
		"" if faltando.is_empty() else " — sem: " + ", ".join(faltando)))
	_ok(vistos.size() == 4, "e os quatro não repetem elemento (%d elementos)" % vistos.size())


func _teste_o_bestiario_conjura_as_tres_coisas() -> void:
	print("\n[o inimigo conjura: dano, cura e barreira]")

	## Cliente, 17/09/2026. Antes daqui o bestiário só sabia UMA pergunta por
	## bicho: o mágico feria de longe e o suporte costurava. Ninguém erguia
	## proteção em ninguém, e o grupo aprendia o encontro na primeira vez —
	## a resposta certa era sempre a mesma porque o outro lado não tinha resposta.
	var por_tipo := {"dano": 0, "cura": 0, "barreira": 0}
	for id: String in TacticalSkillbook.MAGIAS:
		var s := TacticalSkill.criar(TacticalSkillbook.MAGIAS[id])
		if s.tipo == "cura":
			por_tipo["cura"] += 1
		elif s.tipo == "apoio" and s.condicao == "guarda":
			por_tipo["barreira"] += 1
		elif s.tipo == "magico" or s.tipo == "fisico":
			por_tipo["dano"] += 1
	_ok(por_tipo["dano"] > 0 and por_tipo["cura"] > 0 and por_tipo["barreira"] > 0,
		"o livro de magias tem as três: %d de dano, %d de cura, %d de barreira" % [
			por_tipo["dano"], por_tipo["cura"], por_tipo["barreira"]])

	## E elas chegam ao campo, que é onde contam: o mágico ganha área e cura, o
	## suporte e o tanque erguem barreira em OUTRO — a Postura de Parede já fecha
	## a guarda do próprio tanque, então a barreira dele precisa alcançar longe.
	var faltando: Array[String] = []
	for ed: EnemyData in _fichas:
		var papel := Bestiario.papel_de(ed)
		var esperadas: Array = TacticalSkillbook.MAGIAS_DO_PAPEL.get(papel, [])
		if esperadas.is_empty():
			continue
		var ids := {}
		for s: TacticalSkill in Bestiario.habilidades_de(ed):
			ids[s.id] = true
		for id: String in esperadas:
			if not ids.has(id):
				faltando.append("%s sem %s" % [ed.enemy_name, id])
	_ok(faltando.is_empty(), "e todo bicho do papel leva as magias dele%s" % (
		"" if faltando.is_empty() else " — " + ", ".join(faltando)))

	var barreira := TacticalSkill.criar(TacticalSkillbook.MAGIAS["anteparo_de_bruma"])
	_ok(barreira.alvo == "aliado" and barreira.alcance_max >= 1,
		"a barreira é erguida em OUTRO, e não em si mesmo (alcance %d)" % barreira.alcance_max)

	## E o MP tem de dar conta da mais cara, senão a magia nova nasce morta —
	## foi assim que oito habilidades ficaram anos sem serem usadas.
	var sem_mp: Array[String] = []
	for ed: EnemyData in _fichas:
		var caro := 0.0
		for s: TacticalSkill in Bestiario.habilidades_de(ed):
			caro = maxf(caro, s.custo_mp)
		if Bestiario.mp_de(ed) < caro:
			sem_mp.append(ed.enemy_name)
	_ok(sem_mp.is_empty(), "e o Ânima do bicho paga a magia mais cara dele%s" % (
		"" if sem_mp.is_empty() else " — " + ", ".join(sem_mp)))


## --- A economia de 22/09/2026 ------------------------------------------------

## Cada inimigo derrubado paga em moeda e deixa uma esfera. É o pedido do
## cliente, e é o que liga a batalha às duas compras do jogo: o balcão e a rede.
func _teste_o_inimigo_paga_e_deixa_esfera() -> void:
	print("\n[todo bicho derrubado paga em moeda e deixa esfera]")
	var sem_moeda: Array[String] = []
	var escrito_a_mao: Array[String] = []
	var sem_esfera: Array[String] = []
	for ed: EnemyData in _fichas:
		if Economia.moedas_de(ed) < 1:
			sem_moeda.append(ed.enemy_name)
		## A ficha não escreve o valor: quem decide é a conta, para o bestiário
		## inteiro. Ver `EnemyData.moedas`.
		if ed.moedas >= 0:
			escrito_a_mao.append(ed.enemy_name)
		if Esferas.de_inimigo(ed).is_empty():
			sem_esfera.append(ed.enemy_name)
	_ok(sem_moeda.is_empty(), "todo inimigo paga pelo menos uma moeda%s" % (
		"" if sem_moeda.is_empty() else " — " + ", ".join(sem_moeda)))
	_ok(escrito_a_mao.is_empty(), "e nenhum tem o valor escrito na ficha%s" % (
		"" if escrito_a_mao.is_empty() else " — " + ", ".join(escrito_a_mao)))
	_ok(sem_esfera.is_empty(), "e todo inimigo deixa uma esfera%s" % (
		"" if sem_esfera.is_empty() else " — " + ", ".join(sem_esfera)))

	## O chefe é o fim do trecho: paga mais que o bicho comum mais caro.
	var maior_comum := 0
	var menor_chefe := 1 << 30
	for ed2: EnemyData in _fichas:
		if Bestiario.papel_de(ed2) == Bestiario.CHEFE:
			menor_chefe = mini(menor_chefe, Economia.moedas_de(ed2))
		elif Bestiario.papel_de(ed2) != Bestiario.MINI_CHEFE:
			maior_comum = maxi(maior_comum, Economia.moedas_de(ed2))
	_ok(menor_chefe > maior_comum,
		"o chefe mais barato (%d) paga mais que o bicho comum mais caro (%d)" % [
			menor_chefe, maior_comum])

	## A esfera sai do que o bicho É: quem aguenta deixa Defesa, quem corre
	## deixa Velocidade, e quem é raro ou chefe deixa a de Habilidade, que é a
	## que abre técnica.
	var sem_habilidade: Array[String] = []
	for ed3: EnemyData in _fichas:
		if not Bestiario.papel_de(ed3) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE, Bestiario.RARO]:
			continue
		if not Esferas.de_inimigo(ed3).has(Esferas.HABILIDADE):
			sem_habilidade.append(ed3.enemy_name)
	_ok(sem_habilidade.is_empty(),
		"chefe, mini-chefe e raro deixam a Esfera de Habilidade%s" % (
			"" if sem_habilidade.is_empty() else " — sem: " + ", ".join(sem_habilidade)))
	var comum_com_habilidade: Array[String] = []
	for ed5: EnemyData in _fichas:
		if Bestiario.papel_de(ed5) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE, Bestiario.RARO]:
			continue
		if Esferas.de_inimigo(ed5).has(Esferas.HABILIDADE):
			comum_com_habilidade.append(ed5.enemy_name)
	_ok(comum_com_habilidade.is_empty(),
		"e o bicho comum NÃO deixa: é ela que abre técnica%s" % (
			"" if comum_com_habilidade.is_empty() else " — " + ", ".join(comum_com_habilidade)))
	var tipos_de_atributo := {}
	for ed4: EnemyData in _fichas:
		if Bestiario.papel_de(ed4) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE, Bestiario.RARO]:
			continue
		for tipo2: String in Esferas.de_inimigo(ed4):
			tipos_de_atributo[tipo2] = true
	_ok(tipos_de_atributo.size() >= 3,
		"e o bestiário comum deixa %d tipos diferentes de esfera" % tipos_de_atributo.size())

	## O NOME DA MOEDA: "Aure", plural "aures", fechado pelo cliente em
	## 30/09/2026.
	##
	## Este teste cobrava o nome LENDO A CONSTANTE nos dois lados da igualdade —
	## `quanto(1) == "1 %s" % NOME_DA_MOEDA` — e isso passa com qualquer nome,
	## inclusive com o placeholder que era para ter saido. Era tautologia: provava
	## que `quanto` sabe escolher singular de plural, e NADA sobre o nome.
	##
	## Agora o nome esta LITERAL aqui. Se alguem mexer em `Economia` sem que o
	## cliente tenha rebatizado a moeda, este teste reprova — que e exatamente o
	## servico que ele nao estava prestando.
	_ok(Economia.quanto(1) == "1 Aure" and Economia.quanto(2) == "2 aures",
		"a moeda e o Aure, e o plural e aures (%s / %s)" % [
			Economia.quanto(1), Economia.quanto(2)])
	_ok(Lojas.preco("provisao") == Economia.preco("provisao")
		and Economia.preco("gibao_de_couro") > 0 and Economia.preco("esfera_habilidade") > 0,
		"e a tabela de preços cobre provisão, equipamento e esfera")
	## Até 23/09/2026 isto cobrava o contrário — "a erva que cura continua fora
	## do balcão (só o Reger cura)". A ADR-024 reabriu o item de cura, e quem
	## segura o equilíbrio agora é a régua de `Inventory.FRACAO_DA_MAGIA`, não a
	## porta da loja.
	_ok(Economia.preco("erva_vaelthar") > 0 and Lojas.pode_vender("erva_vaelthar"),
		"a erva de cura voltou ao balcão (%s)" % Economia.quanto(Economia.preco("erva_vaelthar")))
	var so_de_chefe: Array[String] = []
	for peca: String in ["coroa_afogada", "lamina_de_geada"]:
		if Lojas.pode_vender(peca):
			so_de_chefe.append(peca)
	_ok(so_de_chefe.is_empty(), "e o que só cai de chefe continua fora dele%s" % (
		"" if so_de_chefe.is_empty() else " — " + ", ".join(so_de_chefe)))


## A loja é de cada CIDADE, com estoque e preço próprios — e o NÍVEL de cada
## uma fica em branco até o cliente dizer qual é inicial e qual é avançada.
func _teste_a_loja_e_de_cada_cidade() -> void:
	print("\n[cada cidade tem o balcão dela, e o nível em branco]")
	var decididas: Array[String] = []
	var sem_tabela: Array[String] = []
	for cidade: String in Lojas.POR_CIDADE:
		if Lojas.nivel_da_cidade(cidade) != Lojas.NIVEL_A_DEFINIR:
			decididas.append(cidade)
	for vila: String in Vilas.VILAS:
		var tem_loja := false
		for n: Dictionary in (Vilas.VILAS[vila] as Dictionary).get("npcs", []):
			tem_loja = tem_loja or n.has("loja")
		if tem_loja and not Lojas.POR_CIDADE.has(vila):
			sem_tabela.append(vila)
	_ok(decididas.is_empty(), "nenhuma cidade tem nível decidido: é do cliente%s" % (
		"" if decididas.is_empty() else " — " + ", ".join(decididas)))
	_ok(sem_tabela.is_empty(), "toda vila com lojista está na tabela%s" % (
		"" if sem_tabela.is_empty() else " — " + ", ".join(sem_tabela)))

	var qualquer := String(Lojas.POR_CIDADE.keys()[0])
	var lista := Lojas.itens_da_cidade(qualquer)
	_ok(lista.has(Esferas.FORCA) and lista.has("gibao_de_couro"),
		"o balcão vende esfera e equipamento, e não só provisão")
	var cura: Array[String] = []
	for cidade2: String in Lojas.POR_CIDADE:
		for item: String in Lojas.itens_da_cidade(cidade2):
			if not Lojas.pode_vender(item):
				cura.append("%s: %s" % [cidade2, item])
	_ok(cura.is_empty(), "e nenhuma cidade vende o que não pode ser vendido%s" % (
		"" if cura.is_empty() else " — " + ", ".join(cura)))

	## Prateleira contada: o que sai não volta, e fica gravado por cidade.
	var p := ProgressoMundo.inicial()
	p.moedas = 9999
	var contado := "gibao_de_couro"
	var antes := Lojas.restam(p, qualquer, contado)
	_ok(antes > 0, "o gibão tem estoque contado nesta cidade (%d)" % antes)
	_ok(Lojas.comprar_em(p, qualquer, contado) == "", "comprou um")
	_ok(Lojas.restam(p, qualquer, contado) == antes - 1,
		"e a prateleira desceu (%d)" % Lojas.restam(p, qualquer, contado))
	var outra := String(Lojas.POR_CIDADE.keys()[1])
	_ok(Lojas.restam(p, outra, contado) == antes,
		"a loja da outra cidade continua cheia: o estoque é DELA")
	_ok(Lojas.restam(p, qualquer, "provisao") == Lojas.ILIMITADO,
		"e a provisão nunca acaba")
	while Lojas.comprar_em(p, qualquer, contado) == "":
		pass
	_ok(Lojas.comprar_em(p, qualquer, contado) == "Acabou por aqui." and p.moedas > 0,
		"quando acaba, o balcão diz e não cobra")

	## O preço da cidade manda; sem ele, vale a tabela geral.
	_ok(Lojas.preco_em(qualquer, "provisao") == Economia.preco("provisao"),
		"sem preço próprio, a cidade cobra o da tabela")


## O que a vitória rende chega ao grupo inteiro: EXP, AP, moeda, esfera e o que
## o chefe deixou. O caminho do drop de chefe existe HOJE, com a tabela vazia.
func _teste_a_vitoria_entrega_tudo() -> void:
	print("\n[a vitória entrega EXP, AP, moeda, esfera e o que o chefe deixou]")
	var l := PartyLoadout.sugestao()
	var b := TacticsBattle.new(99)
	var heroi := UnitFactory.do_personagem("Lu", 8)
	var bicho := UnitFactory.do_inimigo(load(PASTA + "Eco_Comum.tres") as EnemyData)
	var outro := UnitFactory.do_inimigo(load(PASTA + "Trapaceiro_Comum.tres") as EnemyData)
	b.iniciar("vaelthar", [heroi], [bicho, outro])
	_ok(b.espolio_da_vitoria()["moedas"] == 0,
		"com os bichos de pé, a vitória não rende nada")
	bicho.hp = 0.0
	outro.hp = 0.0
	var espolio := b.espolio_da_vitoria()
	var esperado := Economia.moedas_de(bicho.source as EnemyData) \
		+ Economia.moedas_de(outro.source as EnemyData)
	_ok(int(espolio["moedas"]) == esperado,
		"derrubados, pagam a soma das duas fichas (%d)" % int(espolio["moedas"]))
	_ok(int(espolio["ap"]) > 0 and int(espolio["exp"]) > 0, "e rendem AP e EXP")

	var moedas_antes := l.mundo.moedas
	var ap_antes := l.progresso_de("Lu").ap_total
	var parado := l.progresso_de("Tico").ap_total
	espolio["itens"] = ["cota_de_malha", Esferas.HABILIDADE, "pedra_brasa"]
	var r := l.receber_espolio(espolio, ["Lu"])
	_ok(l.mundo.moedas == moedas_antes + int(espolio["moedas"]), "a moeda entra no bolso do grupo")
	_ok(l.progresso_de("Lu").ap_total == ap_antes + int(espolio["ap"]),
		"o AP vai para quem lutou")
	_ok(l.progresso_de("Tico").ap_total == parado, "e não para quem ficou no banco")
	_ok(int(r["esferas"]) > 0 and Esferas.quantas(l.esferas, Esferas.HABILIDADE) > 0,
		"as esferas entram na bolsa do grupo")
	_ok(l.estoque("cota_de_malha") == 1 and int(l.mundo.bolsa.get("pedra_brasa", 0)) == 1,
		"e o que o chefe deixou vai para o baú e para a bolsa")

	## A tabela de drops foi aprovada inteira em 22/09/2026: os dez chefes, e
	## nenhum nome inventado — chave errada é drop que nunca cai e ninguém vê.
	var sem_drop: Array[String] = []
	var id_morto: Array[String] = []
	for ed: EnemyData in _fichas:
		if Bestiario.papel_de(ed) != Bestiario.CHEFE:
			continue
		if Espolio.do_chefe(ed).is_empty():
			sem_drop.append(ed.enemy_name)
	for nome: String in Espolio.DE_CHEFE:
		var achou_ficha := false
		for ed2: EnemyData in _fichas:
			achou_ficha = achou_ficha or ed2.enemy_name == nome
		if not achou_ficha:
			id_morto.append(nome)
		for id: Variant in Espolio.DE_CHEFE[nome]:
			var s := String(id)
			if not (Inventory.CATALOGO.has(s) or Armory.existe(s) or Esferas.eh_esfera(s)):
				id_morto.append("%s: %s" % [nome, s])
	_ok(sem_drop.is_empty() and Espolio.DE_CHEFE.size() == 10,
		"os dez chefes deixam alguma coisa (%d)%s" % [Espolio.DE_CHEFE.size(),
			"" if sem_drop.is_empty() else " — sem: " + ", ".join(sem_drop)])
	_ok(id_morto.is_empty(), "e nenhuma linha cita nome ou item que não existe%s" % (
		"" if id_morto.is_empty() else " — " + ", ".join(id_morto)))

	## As duas peças de chefe não estão à venda em lugar nenhum: é o que as
	## separa do resto do baú.
	var a_venda: Array[String] = []
	for peca: String in ["coroa_afogada", "lamina_de_geada"]:
		if Economia.preco(peca) > 0 or Lojas.pode_vender(peca):
			a_venda.append(peca)
		for cidade: String in Lojas.POR_CIDADE:
			if Lojas.itens_da_cidade(cidade).has(peca):
				a_venda.append("%s em %s" % [peca, cidade])
	_ok(a_venda.is_empty(), "a Coroa Afogada e a Lâmina de Geada não se compram%s" % (
		"" if a_venda.is_empty() else " — " + ", ".join(a_venda)))
	_ok(Armory.pontos("coroa_afogada") == Armory.orcamento("coroa_afogada")
		and Armory.pontos("lamina_de_geada") == Armory.orcamento("lamina_de_geada"),
		"e as duas fecham a régua do grau delas (%d e %d)" % [
			Armory.pontos("coroa_afogada"), Armory.pontos("lamina_de_geada")])

	## E o drop do último chefe chega mesmo ao baú, pelo caminho de verdade.
	var ysbra := load(PASTA + "Ysbra_a_Wyrm_Branca.tres") as EnemyData
	var l2 := PartyLoadout.sugestao()
	l2.receber_espolio({"itens": Espolio.do_chefe(ysbra)}, [])
	_ok(l2.estoque("lamina_de_geada") == 1
		and Esferas.quantas(l2.esferas, Esferas.HABILIDADE) > Esferas.quantas(Esferas.inicial(), Esferas.HABILIDADE),
		"vencer a Ysbra põe a Lâmina de Geada no baú e as esferas na bolsa")


## --- Escalonamento (cliente, 22/09/2026) -------------------------------------

## A régua de faixa mede QUEM ENTRA EM CAMPO, e não só o líder do encontro.
##
## O defeito que isto cobra (achado em 06/10/2026): `fora_da_faixa` lia a chave
## `bicho` de cada encontro — um id só — enquanto `VilaCena._comecar_encontro`
## monta a batalha com a chave `grupo`, que tem até quatro. Os escoltas nunca
## passaram por régua nenhuma: via 15 colocações num mundo que tem 41.
##
## Não é relatório incompleto, é balanço de trecho decidido sobre um quarto do
## campo. O caso que fecha: o chefe da Necrópole das Areias entra com Ossada
## Rasa de NÍVEL 3 ao lado, numa região cuja faixa comum é 15 a 18.
##
## ## Por que a primeira cobrança é sobre `lista_de_combate` e não sobre o relatório
##
## As 26 colocações erradas têm conserto escrito esperando a vez. Quando ele
## entrar, qualquer cobrança feita por CONTAGEM passa a comparar zero com zero —
## e a régua poderia voltar a ler só o líder sem ninguém perceber. Uma cobrança
## que só tem dentes enquanto o mundo está errado não é cobrança, é termômetro.
##
## `lista_de_combate` é cobrável com o mundo limpo: ela responde "quem entra em
## campo", e a resposta não depende de nível nenhum.
func _teste_a_regua_mede_a_lista_de_combate() -> void:
	print("
[a régua mede a lista de combate inteira, e não só o líder]")

	## --- O MECANISMO, que sobrevive ao conserto das colocações ---
	var erradas: Array[String] = []
	var ilegiveis_grupo: Array[String] = []
	var com_escolta := 0
	for lugar: String in Vilas.VILAS:
		for b: Variant in Vilas.bichos(lugar):
			var e := b as Dictionary
			var esperado: Array[String] = []
			for nome: Variant in e.get("grupo", [String(e.get("bicho", ""))]):
				if String(nome) != "" and not esperado.has(String(nome)):
					esperado.append(String(nome))
			if esperado.size() > 1:
				com_escolta += 1
			if Escalonamento.lista_de_combate(e) != esperado:
				erradas.append("%s/%s" % [lugar, String(e.get("id", "?"))])
	_ok(erradas.is_empty(),
		"a lista de combate de todo encontro é o `grupo` inteiro%s" % (
			"" if erradas.is_empty() else " — erram: " + ", ".join(erradas)))
	## Guarda contra cobrança vazia: se um dia nenhum encontro tiver escolta, a
	## cobrança de cima passa sem ter comparado nada que importe, e é ESTA linha
	## que acende em vez de o verde mentir.
	_ok(com_escolta > 0,
		"e existem %d encontros com escolta para ela ter o que medir" % com_escolta)

	## --- O RELATÓRIO, que depende das colocações de hoje ---
	## Esta parte perde força quando a troca das masmorras aterrissar, e é de
	## propósito que ela é uma PROPRIEDADE e não um caso escrito à mão: escrever
	## "Ossada Rasa escolta o chefe da Necrópole" deixaria a suíte vermelha no
	## dia em que alguém consertar exatamente isso.
	var divergem: Array[String] = []
	var sem_dizer_quem: Array[String] = []
	var medidos := 0
	for lugar2: String in Vilas.VILAS:
		var regiao := String(Vilas.obter(lugar2).get("regiao", ""))
		if not Escalonamento.tem(regiao):
			continue
		var linhas := Escalonamento.fora_da_faixa(lugar2)
		var esperado2 := 0
		for b2: Variant in Vilas.bichos(lugar2):
			var e2 := b2 as Dictionary
			var lider := String(e2.get("bicho", ""))
			## Lê o `grupo` AQUI em vez de chamar `lista_de_combate`: derivar a
			## expectativa da mesma função que está sendo cobrada faz a conta
			## concordar consigo mesma. Com o conserto desfeito, as duas passavam
			## a enxergar 15 e esta linha ficava verde sobre o defeito.
			var membros: Array[String] = []
			for nome: Variant in e2.get("grupo", [lider]):
				if String(nome) != "" and not membros.has(String(nome)):
					membros.append(String(nome))
			for id: String in membros:
				var ed := load(PASTA + "%s.tres" % id) as EnemyData
				## NULO e "NAO SEI"; `cabe` e "ESTA CERTO". Juntas num `or`, a ficha
				## ilegivel herdava o veredito favoravel e saia COMO SE TIVESSE PASSADO.
				if ed == null:
					ilegiveis_grupo.append(id)
					continue
				if Escalonamento.cabe(ed, regiao):
					continue
				esperado2 += 1
				if id == lider:
					continue
				## Quem escolta tem de aparecer DIZENDO quem escolta: contar
				## quantos destoam não ajuda quem vai consertar se o texto não
				## diz em qual encontro procurar.
				var disse := false
				for linha: String in linhas:
					if linha.contains(ed.enemy_name) and linha.contains("escoltando"):
						disse = true
				if not disse:
					sem_dizer_quem.append("%s em %s" % [ed.enemy_name, lugar2])
		medidos += esperado2
		if linhas.size() != esperado2:
			divergem.append("%s: a régua achou %d, o campo tem %d"
				% [lugar2, linhas.size(), esperado2])
	_ok(divergem.is_empty(),
		"toda colocação fora da faixa é vista, nas %d do mundo%s" % [
			medidos, "" if divergem.is_empty() else " — " + "; ".join(divergem)])
	_ok(ilegiveis_grupo.is_empty(),
		"e nenhuma ficha de grupo ficou ilegivel%s" % (
			"" if ilegiveis_grupo.is_empty() else " - %d: %s"
				% [ilegiveis_grupo.size(), ", ".join(ilegiveis_grupo)]))
	_ok(sem_dizer_quem.is_empty(),
		"e o escolta fora da faixa aparece dizendo quem ele escolta%s" % (
			"" if sem_dizer_quem.is_empty() else " — mudos: " + ", ".join(sem_dizer_quem)))


## Toda masmorra é povoada DENTRO da faixa da região dela, medido pela lista de
## combate e não pelo líder.
##
## Esta cobrança não existia e não podia existir: até 06/10/2026 havia 15
## colocações fora da faixa e ela nasceria vermelha. O teste vizinho
## (`_teste_a_regua_mede_a_lista_de_combate`) cobra o MECANISMO justamente por
## isso, e com razão.
##
## O que me fez escrever esta: rodei Cenários ANTES e DEPOIS de trocar 26 dos 30
## encontros das cinco masmorras — 540 e 540, zero falhas nas duas. Uma suíte que
## não se move quando o mundo muda não estava medindo o mundo. O conserto inteiro
## era invisível para as sete suítes, e podia regredir em silêncio.
##
## É o inverso de "cobrança que morre no sucesso": lá o mundo certo tira os
## dentes do teste; aqui foi o mundo certo que PERMITIU o teste nascer. Quando um
## conserto grande aterriza, a pergunta seguinte é "o que agora passa a ser
## cobrável que antes não era?".
func _teste_toda_masmorra_e_povoada_na_faixa() -> void:
	print("
[toda masmorra é povoada dentro da faixa da região]")
	var fora: Array[String] = []
	var ilegiveis_colocacao: Array[String] = []
	var medidos := 0
	var lugares := 0
	for lugar: String in Vilas.VILAS:
		var regiao := String(Vilas.obter(lugar).get("regiao", ""))
		if not Escalonamento.tem(regiao):
			continue
		var bichos: Array = Vilas.bichos(lugar)
		if bichos.is_empty():
			continue
		lugares += 1
		for b: Variant in bichos:
			var e := b as Dictionary
			var lider := String(e.get("bicho", ""))
			## A lista de combate é `grupo`, que é o que vai no
			## `encontrou_inimigo.emit`. Medir o líder foi o defeito original.
			for nome: Variant in e.get("grupo", [lider]):
				var ed := load(PASTA + "%s.tres" % String(nome)) as EnemyData
				if ed == null:
					ilegiveis_colocacao.append(String(nome))
					continue
				medidos += 1
				if not Escalonamento.cabe(ed, regiao):
					fora.append("%s (nível %d) em %s/%s, faixa %s" % [
						ed.enemy_name, int(ed.level), lugar,
						String(e.get("id", "?")), str(Escalonamento.faixa_dos_bichos(regiao))])
	## Vermelha de classe DÍVIDA DE CONTEÚDO MEDIDA, e não pergunta ao cliente.
	##
	## Acesa em 27/10/2026 pelo conserto do `Escalonamento.cabe()`, do SISTEMAS:
	## a isenção de chefe e mini-chefe valia para QUALQUER nível, quando o
	## comentário dela sempre disse "teto" — para cima. Com o código dizendo o
	## que o comentário já dizia, seis colocações abaixo do piso apareceram.
	##
	## O conserto óbvio — subir o `level` até caber — está RECUSADO e medido: a
	## ficha do inimigo sai inteira e absoluta do `.tres` (`UnitFactory:564-589`)
	## e o `level` entra em duas coisas só, o rótulo e `ofensa_da_campanha`, que
	## multiplica atk e mat. Subir o nível trocaria o rótulo, apagaria esta
	## vermelha, e deixaria vida, def, mdf, agi e sorte onde estão.
	##
	## ESTE PARÁGRAFO DIZIA TAMBÉM "e levantaria a ofensa", E ERA FALSO PARA
	## QUATRO DAS CINCO FICHAS — retratado em 03/11, por mim, que o escrevi.
	## Medido com `tools/MedeRampaDeOfensa.gd`: a rampa satura nas duas pontas
	## (`1 + 0,12 * clamp((nivel - 9) / 7, 0, 1)`), e os quatro Ancestrais estão
	## no nível 20, já no teto — subir para 22 muda a ofensa em **0,0%**. Só o
	## `Colosso_Comum`, ENTÃO no nível 5 (hoje 22, ficha reescrita em 03/11),
	## atravessa a rampa inteira: +12% de ofensa e
	## +22,6% de dano. Logo mexer nos quatro é conserto de RÓTULO E NADA MAIS, o
	## que torna a recusa mais forte do que a razão errada dizia.
	##
	## E a rampa AGE em todas as fichas (as de 16+ recebem o fator cheio 1,12),
	## ela só não RESPONDE a nível fora da janela 9..15. Insensível não é sem
	## efeito, e trocar uma pela outra levaria alguém a tirar a rampa.
	##
	## O PADRÃO, porque esta é a terceira vez neste mesmo parágrafo: as três
	## frases que caíram eram afirmações sobre MECANISMO escritas ao lado de uma
	## conclusão certa sobre o que fazer. **Recusa que vem com uma razão: a
	## razão é afirmação separada e precisa de medida separada.**
	##
	## ESTE PARÁGRAFO DIZIA "então ela fica de pé até a remedição da rampa", e
	## isso estava ERRADO — retratado em 31/10/2026, por mim, que o escrevi.
	##
	## A rampa é inocente desta vermelha por duas vias, as duas verificáveis
	## lendo código e sem medir número nenhum. Primeira: `Escalonamento.cabe`
	## (`:130-142`) compara `ed.level` CRU contra `faixa_dos_bichos`, e nem
	## `ofensa_da_campanha` nem `RAMPA_OFENSA` aparecem nesse caminho — censo
	## por duas ferramentas independentes: o único uso funcional da rampa é
	## `UnitFactory:588-589`, em atk e mat. Qualquer valor dela dá a MESMA
	## vermelha. Segunda: a recusa escrita três parágrafos acima vale para
	## QUALQUER valor da rampa, porque hp, def, mdf, agi e sorte ficam parados
	## com 0,12, com 0,21 e com zero.
	##
	## **PENDÊNCIA VIZINHA NÃO É PRÉ-REQUISITO.** As duas afirmações eram
	## verdadeiras separadas — a rampa ESTÁ pendente, o conserto óbvio ESTÁ
	## recusado — e o "até" inventou causalidade entre dois fatos que só
	## compartilham o assunto. Ninguém confere uma conjunção, porque as duas
	## metades resistem à leitura. A linha fica escrita porque o sufixo dela
	## mandou o projeto esperar uma medida que não desbloqueava nada.
	##
	## Medido o que ela esconde, em 31/10/2026, e a POPULAÇÃO desta frase é
	## outra que a desta cobrança — a versão anterior dizia "dos seis
	## Ancestrais colocados, três dominam" e citava número de população
	## ERRADA: `tools/MedeDominioDoMiniChefe.gd` julga SETE Ancestrais e dá
	## **4 de 7**, e nessa lista há Trapaceiro, Eco e Fera da Maré, que não
	## estão aqui, e falta o `Colosso_Comum`, que está. Contagem sem
	## população e sem data é inauditável.
	##
	## DAS CINCO FICHAS DESTA COBRANÇA, pelo critério de domínio: `Wyrm` e
	## `Colosso Ancestral` DOMINAM a região em que estão; o `Geleiforme` fica
	## abaixo da mediana em def e mdf; o `Guardiao de Pedra` está 3 de 3 acima
	## do que fere e reprova só pela vida (1,10× onde se pede 1,5×), porque a
	## multidão da `forja_geleira` tem mediana de vida 525 contra 270 da
	## `cidadela_cinza` — **a MESMA faixa [22,24] com o dobro de força**. E o
	## `Colosso_Comum` é pergunta aberta ao cliente, item 2.6.
	##
	## E o par que este achado fecha, porque as duas pontas vieram de frentes
	## diferentes no mesmo dia: o `level` do bicho não mexe em vida, def, mdf,
	## agi nem sorte, e o cabeçalho de trecho da bancada dizia "nivel 19" com as
	## fichas em 15 a 18. **O número que se lê e o bicho que se enfrenta são duas
	## afirmações diferentes, e só uma delas é verificada.**
	##
	## A CLASSE MORA NO SUFIXO e não na afirmação, de propósito: o `_ok` imprime
	## a mensagem nos DOIS estados, então ela tem de ser verdadeira nos dois. Uma
	## linha VERDE começando com "DÍVIDA DE CONTEÚDO MEDIDA" mentiria exatamente
	## no dia em que a dívida fosse paga — e mentiria no estado em que ninguém lê
	## com atenção, porque está verde.
	_ok(fora.is_empty(), "nenhum bicho fora da faixa nas %d colocações de %d lugares%s" % [
		medidos, lugares, "" if fora.is_empty() else
		" — DÍVIDA DE CONTEÚDO MEDIDA: os quatro estão no nível 20 e a "
		+ "rampa de ofensa SATURA em 16, então subir o nível até a faixa "
		+ "não mudaria NADA neles — nem vida, def, mdf, agi e sorte, que o "
		+ "`level` nunca governou, nem a ofensa, que já está no teto. Seria "
		+ "conserto de rótulo e nada mais; o conserto real é decisão de "
		+ "conteúdo: " + "; ".join(fora)])

	## Guarda contra cobrança vazia, que é o jeito desta cobrança morrer: se um dia
	## `Vilas.bichos` devolver vazio para todos, ou a pasta de fichas mudar de
	## lugar, a linha de cima passa sem ter olhado nada. É ESTA que acende.
	_ok(medidos >= 30 and lugares >= 5,
		"e mediu as cinco masmorras de verdade (%d colocações, %d lugares)" % [
			medidos, lugares])
	_ok(ilegiveis_colocacao.is_empty(),
		"e nenhuma colocacao ficou ilegivel%s" % (
			"" if ilegiveis_colocacao.is_empty() else " - %d: %s"
				% [ilegiveis_colocacao.size(), ", ".join(ilegiveis_colocacao)]))


## TODA REGIÃO DECLARADA TEM DE ONDE SORTEAR BICHO.
##
## Esta cobrança nasce VERMELHA de propósito, e o número dela é o defeito:
## **20 das 25 regiões não têm bicho nenhum de onde sortear.** Só as cinco
## masmorras têm lista. Fora delas, `TacticsScene._grupo_inimigo()` cai num
## quinteto fixo escrito no código — os mesmos cinco bichos em toda região e em
## todo trecho do jogo.
##
## POR QUE ELA EXISTE, e por que é cobrança e não aviso: o vizinho de cima,
## `_teste_toda_masmorra_e_povoada_na_faixa`, faz `continue` quando o lugar não
## tem bichos. Ou seja região sem roster era **pulada em silêncio** pela única
## cobrança que olhava colocação, e passava por verde. Em 10/10/2026 isso custou
## um dia inteiro de calibração de dano: o balanço foi afinado três vezes contra
## elencos que o jogador não encontra — primeiro fichas órfãs, depois masmorras
## reais, e no fim descobriu-se que não existe colocação por região nenhuma.
## Quatro dos defeitos daquele dia foram instrumento falhando calado e passando
## por verde, e **aviso é exatamente o mecanismo que falhou**: aviso espera
## alguém notar, cobrança reprova.
##
## O que ela NÃO cobra, de propósito: se o roster é bom, se cabe na faixa (isso é
## do vizinho de cima), ou se o sorteio é variado. Só cobra que **existe de onde
## sortear**. Uma cobrança que pergunta uma coisa só é uma cobrança que se sabe
## ler quando reprova.
##
## LÊ A `Povoamento`, QUE É O QUE A BATALHA LÊ — e isso é metade da cobrança.
##
## A primeira versão desta linha (10/10/2026) lia `Escalonamento` mais as
## colocações do `Vilas`, porque era o único lugar onde roster existia, e
## reprovava com 20 das 25 regiões secas. Quando a fonte nasceu, apontá-la para
## cá deixou de ser arrumação e passou a ser obrigação: **cobrança que continua
## lendo a fonte velha reprova com o mundo já consertado.** É o mesmo defeito de
## ler `habilidade_de` quando o campo usa `habilidades_de` — a régua tem de ler
## por onde o jogo lê, e `TacticsScene._grupo_inimigo` lê a `Povoamento`.
func _teste_toda_regiao_tem_de_onde_sortear_bicho() -> void:
	print("
[toda região declarada tem de onde sortear bicho]")
	var secas: Array[String] = []
	var regioes := 0
	var menor := 9999
	var nome_da_magra := ""
	## A mais magra ENTRE AS QUE SORTEIAM. As cinco masmorras têm lista à mão, e
	## nelas a batalha usa o grupo que o bicho trouxe — o sorteio não passa por
	## lá. Então a região que merece olho é a mais magra entre as DERIVADAS, e é
	## ela que o nome serve para apontar: prova de sorteio roda no caso difícil.
	var menor_sorteada := 9999
	var nome_da_sorteada := ""
	var total := 0
	for regiao: String in Povoamento.regioes():
		regioes += 1
		var lista: Array = Povoamento.lista_de(regiao)
		if lista.is_empty():
			secas.append(regiao)
			continue
		if lista.size() < menor:
			menor = lista.size()
			nome_da_magra = regiao
		if not Povoamento.tem_mao(regiao) and lista.size() < menor_sorteada:
			menor_sorteada = lista.size()
			nome_da_sorteada = regiao
		total += lista.size()

	## A mensagem é cortada em cinco nomes: uma reversão que despeja vinte linhas
	## esconde o número, que é a parte que importa.
	var amostra: Array[String] = []
	for i in mini(5, secas.size()):
		amostra.append(secas[i])
	_ok(secas.is_empty(), "as %d regiões têm bicho de onde sortear (a mais magra é %s com %d; a mais magra que SORTEIA é %s com %d; %d colocações somadas)%s" % [
		regioes, nome_da_magra, menor if menor < 9999 else 0,
		nome_da_sorteada, menor_sorteada if menor_sorteada < 9999 else 0, total,
		"" if secas.is_empty() else " — %d SECAS: %s%s" % [
			secas.size(), ", ".join(amostra),
			", ..." if secas.size() > 5 else ""]])

	## Guarda contra cobrança vazia. Se a `POR_REGIAO` encolher, a linha de cima
	## passa sem ter olhado nada — e passaria justamente por não achar região
	## para cobrar.
	_ok(regioes >= 20, "e olhou região de verdade (%d declaradas)" % [regioes])

	## E A MAIS MAGRA AINDA DEIXA ESCOLHER. Sem esta linha, uma fonte que
	## devolvesse UMA ficha por região passaria na primeira: "tem de onde
	## sortear" seria verdade e "sortear" seria mentira, e o jogador veria o mesmo
	## bicho em toda luta daquele lugar — que é o defeito do quinteto fixo de
	## volta com outro nome.
	_ok(menor < 9999 and menor >= 3,
		"e a mais magra ainda deixa escolher (%d fichas; o quinteto fixo dava UM encontro possível)" % [
			menor if menor < 9999 else 0])


## A regra que não se quebra: o inimigo escala pela progressão ESPERADA da
## região, nunca por uma cópia do nível do jogador.
func _teste_o_inimigo_escala_pela_regiao() -> void:
	print("\n[o inimigo escala pela região, e nunca pelo nível do jogador]")
	var fora: Array[String] = []
	for regiao: String in MundoMapa.REGIOES:
		if not Escalonamento.tem(regiao):
			fora.append(regiao)
	_ok(fora.is_empty(), "toda região do mundo tem trecho e faixa%s" % (
		"" if fora.is_empty() else " — sem: " + ", ".join(fora)))

	## A faixa nunca desce indo para a frente, e o bicho fica de um a três
	## níveis abaixo do topo esperado do grupo.
	var desce: Array[String] = []
	var margem_errada: Array[String] = []
	var teto_do_trecho := {}
	for regiao2: String in Escalonamento.POR_REGIAO:
		var t := Escalonamento.trecho_de(regiao2)
		var grupo := Escalonamento.faixa_do_grupo(regiao2)
		var bichos := Escalonamento.faixa_dos_bichos(regiao2)
		teto_do_trecho[t] = int(grupo[1])
		var diferenca := int(grupo[1]) - int(bichos[1])
		if diferenca < int(Escalonamento.MARGEM_ABAIXO_DO_TOPO[0]) \
				or diferenca > int(Escalonamento.MARGEM_ABAIXO_DO_TOPO[1]):
			margem_errada.append("%s (%d)" % [regiao2, diferenca])
	for t2 in range(1, Escalonamento.TRECHOS.size()):
		if int(teto_do_trecho.get(t2, 0)) < int(teto_do_trecho.get(t2 - 1, 0)):
			desce.append(Escalonamento.TRECHOS[t2])
	_ok(desce.is_empty(), "e a faixa nunca desce indo para a frente%s" % (
		"" if desce.is_empty() else " — " + ", ".join(desce)))
	_ok(margem_errada.is_empty(),
		"o bicho comum fica de %d a %d níveis abaixo do topo do grupo%s" % [
			int(Escalonamento.MARGEM_ABAIXO_DO_TOPO[0]),
			int(Escalonamento.MARGEM_ABAIXO_DO_TOPO[1]),
			"" if margem_errada.is_empty() else " — fora: " + ", ".join(margem_errada)])

	## NADA no caminho do inimigo olha para o nível do grupo. A prova é a ficha
	## montada: ela tem de sair idêntica à do .tres, com o grupo no nível 8 ou
	## no 30. Se um dia alguém somar o nível da party aqui, este número muda.
	var ed := load(PASTA + "Eco_Comum.tres") as EnemyData
	var l := PartyLoadout.sugestao()
	l.nivel = 8
	var com_grupo_fraco := UnitFactory.do_inimigo(ed)
	l.nivel = 30
	l.ganhar_exp(100000)
	var com_grupo_forte := UnitFactory.do_inimigo(ed)
	_ok(is_equal_approx(com_grupo_fraco.max_hp, com_grupo_forte.max_hp)
		and is_equal_approx(com_grupo_fraco.atk, com_grupo_forte.atk)
		and is_equal_approx(com_grupo_fraco.max_hp, ed.mhp),
		"a ficha do bicho é a do .tres, com o grupo no 8 ou no 30 (%d de vida)" % [
			int(com_grupo_forte.max_hp)])

	## E quem upou acima do esperado SENTE: derruba o mesmo bicho em menos
	## golpes. É a outra metade da regra do cliente.
	var no_esperado := UnitFactory.do_personagem("Lu", 11)
	var acima := UnitFactory.do_personagem("Lu", 14)
	var alvo := UnitFactory.do_inimigo(ed)
	var campo := TacticsBattle.new(11)
	campo.iniciar("vaelthar", [no_esperado, acima], [alvo])
	campo.grid.colocar(alvo, Vector2i(3, 3))
	campo.grid.colocar(no_esperado, Vector2i(3, 4))
	campo.grid.colocar(acima, Vector2i(2, 3))
	var dano_esperado := TacticalCombat.dano_esperado(campo.grid, no_esperado, alvo, 1.0, false)
	var dano_acima := TacticalCombat.dano_esperado(campo.grid, acima, alvo, 1.0, false)
	_ok(dano_acima > dano_esperado,
		"três níveis acima do esperado batem mais forte (%d contra %d)" % [
			int(dano_acima), int(dano_esperado)])
	_ok(ceili(alvo.max_hp / dano_acima) < ceili(alvo.max_hp / dano_esperado),
		"e derrubam o bicho em menos golpes (%d contra %d)" % [
			ceili(alvo.max_hp / dano_acima), ceili(alvo.max_hp / dano_esperado)])


## O chefe tem DOIS atos: acima de metade da vida ele bate em quem rende mais;
## abaixo, caça quem cura e fecha a guarda. Sem isso, chefe é vida alta e o
## mesmo turno repetido.
func _teste_o_chefe_tem_segundo_ato() -> void:
	print("\n[abaixo de metade da vida, o chefe muda de padrão]")
	var b := TacticsBattle.new(7)
	var chefe := UnitFactory.do_inimigo(load(PASTA + "Grahl_o_Alfa_de_Nevoa.tres") as EnemyData)
	## O Reger cura; a Lu não. Os dois entram colados no chefe, para a distância
	## não ser o que decide.
	var curandeiro := UnitFactory.do_personagem("Reger", 12,
		_rede_cheia("Reger"))
	var espada := UnitFactory.do_personagem("Lu", 12)
	b.iniciar("vaelthar", [curandeiro, espada], [chefe])
	b.grid.colocar(chefe, Vector2i(4, 4))
	b.grid.colocar(espada, Vector2i(5, 4))
	b.grid.colocar(curandeiro, Vector2i(3, 4))
	_ok(TacticsAI.cura_o_time(curandeiro) and not TacticsAI.cura_o_time(espada),
		"o Reger é quem cura o time, e a Lu não")

	chefe.hp = chefe.max_hp
	_ok(not TacticsAI.chefe_ferido(chefe), "inteiro, o chefe está no primeiro ato")
	chefe.iniciar_turno()
	var plano_inteiro := TacticsAI.decidir(b, chefe)

	chefe.hp = chefe.max_hp * 0.3
	_ok(TacticsAI.chefe_ferido(chefe), "com 30% de vida, ele entra no segundo ato")
	chefe.iniciar_turno()
	var plano_ferido := TacticsAI.decidir(b, chefe)
	_ok(plano_ferido.alvo == curandeiro.cell,
		"e passa a mirar quem cura (%s)" % str(plano_ferido.alvo))
	_ok(plano_inteiro.alvo != plano_ferido.alvo,
		"que não era o alvo dele inteiro (%s)" % str(plano_inteiro.alvo))

	## E o segundo ato é só do CHEFE: bicho comum ferido continua sendo bicho.
	var comum := UnitFactory.do_inimigo(load(PASTA + "Lobo_da_Nevoa.tres") as EnemyData)
	comum.hp = comum.max_hp * 0.2
	_ok(not TacticsAI.chefe_ferido(comum), "um lobo com 20% de vida não vira chefe")


## O degrau do meio conjura. Era o único sem nada próprio: mesma habilidade do
## Comum, números maiores.
func _teste_o_elite_conjura() -> void:
	print("\n[o Elite ganha uma magia; o Comum da mesma família, não]")
	var mudos: Array[String] = []
	var elites := 0
	for ed: EnemyData in _fichas:
		if Bestiario.degrau_de(ed) != Bestiario.DEGRAU_ELITE:
			continue
		elites += 1
		var tem_magia := false
		for s: TacticalSkill in Bestiario.habilidades_de(ed):
			tem_magia = tem_magia or TacticalSkillbook.MAGIAS.has(s.id)
		if not tem_magia:
			mudos.append(ed.enemy_name)
	_ok(elites > 0 and mudos.is_empty(), "os %d Elites conjuram%s" % [elites,
		"" if mudos.is_empty() else " — mudos: " + ", ".join(mudos)])

	## E o Comum de papel sem magia continua sem: se ele também ganhasse, o
	## degrau não separaria nada.
	var comuns_com_magia: Array[String] = []
	for ed2: EnemyData in _fichas:
		if Bestiario.degrau_de(ed2) != Bestiario.DEGRAU_COMUM:
			continue
		if not TacticalSkillbook.MAGIAS_DO_PAPEL.get(Bestiario.papel_de(ed2), []).is_empty():
			continue
		for s2: TacticalSkill in Bestiario.habilidades_de(ed2):
			if TacticalSkillbook.MAGIAS.has(s2.id):
				comuns_com_magia.append(ed2.enemy_name)
				break
	_ok(comuns_com_magia.is_empty(), "e o Comum sem papel de magia continua sem%s" % (
		"" if comuns_com_magia.is_empty() else " — " + ", ".join(comuns_com_magia)))


## Uma rede com tudo aceso, para o herói entrar em campo com o kit completo.
##
## O nível tem valor padrão porque quem chamava isto antes de 30/09/2026 só
## media no 12. Padrão, e não uma segunda função: duas `_rede_cheia` no mesmo
## arquivo não compilam, e um arquivo que não compila faz a suíte sair LIMPA sem
## rodar teste nenhum — foi assim que este arquivo passou verde por engano hoje.
func _rede_cheia(quem: String, nivel := 12) -> CharacterProgress:
	var p := CharacterProgress.inicial(quem, nivel)
	p.adquiridos.assign(ProgressionGraph.obter(quem).ordem)
	return p


## --- Item na mão do bicho (cliente, 23/09/2026) ------------------------------

## Qualquer um pode usar item, DESDE QUE seja plausível. A resposta é da ficha,
## e o que se cobra aqui é que ela exista para todo bicho e que a família
## inteira responda igual — corpo é da família, não do indivíduo.
func _teste_todo_bicho_responde_sobre_item() -> void:
	print("\n[todo bicho responde se usa item, e a família responde junta]")
	var mudos: Array[String] = []
	var por_familia := {}
	var discordam: Array[String] = []
	for ed: EnemyData in _fichas:
		if not Bestiario.respondeu_sobre_item(ed):
			mudos.append("%s (%s)" % [ed.enemy_name, ed.usa_item])
			continue
		if por_familia.has(ed.family) and por_familia[ed.family] != ed.usa_item:
			discordam.append("%s: %s contra %s" % [ed.family, ed.enemy_name,
				por_familia[ed.family]])
		por_familia[ed.family] = ed.usa_item
	_ok(mudos.is_empty(), "os %d bichos do bestiário respondem%s" % [_fichas.size(),
		"" if mudos.is_empty() else " — sem resposta: " + ", ".join(mudos)])
	_ok(discordam.is_empty(), "e cada família responde uma coisa só%s" % (
		"" if discordam.is_empty() else " — " + ", ".join(discordam)))

	## E a resposta separa de verdade: há quem use e há quem não use. Um
	## bestiário todo "nao" passaria nas duas asserções acima sem significar nada.
	var usam := 0
	for ed2: EnemyData in _fichas:
		if Bestiario.usa_item(ed2):
			usam += 1
	_ok(usam > 0 and usam < _fichas.size(),
		"%d de %d usam item: o corpo decide" % [usam, _fichas.size()])

	## O critério, cobrado onde ele é óbvio: pedra não bebe frasco, e gente sim.
	var pedra := load(PASTA + "Guardiao_de_Pedra_Comum.tres") as EnemyData
	var gente := load(PASTA + "Capanga_de_Porao.tres") as EnemyData
	_ok(not Bestiario.usa_item(pedra), "o Guardião de Pedra não usa item")
	_ok(Bestiario.usa_item(gente), "e o Capanga de Porão usa")

	## Quem não usa item não leva item, MESMO que a tabela da família dele diga
	## o contrário. A tabela de verdade nasce vazia, então a regra é exercida
	## com uma tabela de teste — sem isso, esta asserção passaria sozinha.
	var tabela := {
		"Guardioes de Pedra": ["erva_vaelthar"],
		"Salteadores da Enseada": ["erva_vaelthar"],
	}
	_ok(Bestiario.itens_de(pedra, tabela).is_empty(),
		"a pedra não leva frasco nem quando a tabela manda")
	var do_bandido := Bestiario.itens_de(gente, tabela)
	_ok(do_bandido.size() == 1 and do_bandido[0] == "erva_vaelthar",
		"e o bandido leva o que a tabela da família dele diz")
	## A tabela saiu do vazio em 23/09/2026. E o teste tem de REPROVAR se ela
	## voltar a esvaziar — foi assim que uma asserção desta suíte passou à toa
	## antes: com a tabela vazia, "quem não usa item não leva item" nunca era
	## exercido.
	var familias_que_usam := {}
	for ed3: EnemyData in _fichas:
		if Bestiario.usa_item(ed3):
			familias_que_usam[ed3.family] = true
	var sem_frasco: Array[String] = []
	for fam: String in familias_que_usam:
		if not Bestiario.ITENS_DO_BICHO.has(fam):
			sem_frasco.append(fam)
	_ok(not Bestiario.ITENS_DO_BICHO.is_empty() and sem_frasco.is_empty(),
		"toda família que usa item carrega alguma coisa (%d famílias)%s" % [
			familias_que_usam.size(),
			"" if sem_frasco.is_empty() else " — sem: " + ", ".join(sem_frasco)])

	## E a quantidade sai do PAPEL: chefe leva DOIS, bicho comum leva UM. Os
	## números vão escritos aqui de propósito — comparar com a própria constante
	## seria uma tautologia, e foi assim que esta asserção passou à toa uma vez.
	var comum := load(PASTA + "Capanga_de_Porao.tres") as EnemyData
	var chefe_com_frasco := load(PASTA + "A_Coroa_Afogada.tres") as EnemyData
	var n_comum := Bestiario.itens_de(comum).size()
	var n_chefe := Bestiario.itens_de(chefe_com_frasco).size()
	_ok(n_comum == 1 and n_chefe == 2,
		"o comum leva um frasco (%d) e o chefe leva dois (%d)" % [n_comum, n_chefe])


## A RÉGUA do cliente (23/09/2026, ADR-024), virada conta: o item cura no máximo
## 55% do que a magia do Reger devolve no nível em que o item passa a existir.
##
## Era o defeito que estava no jogo: a Erva de Vaelthar curava 90 fixo, contra
## 51 da magia no nível 8 — o item era quase o DOBRO da magia, e quem tivesse
## dinheiro não precisava do Reger.
func _teste_o_item_cura_menos_que_a_magia() -> void:
	print("\n[todo item de cura cura menos que a magia do nível dele]")
	var magia := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("reger_punhalada"))
	if magia == null or magia.tipo != "cura":
		## O id da magia de referência mudou de nome: melhor reprovar do que
		## medir contra zero e dizer que está tudo bem.
		_ok(false, "achei a magia de cura de referência do Reger")
		return

	var fortes: Array[String] = []
	var sem_nivel: Array[String] = []
	var longe: Array[String] = []
	for id: String in Inventory.CATALOGO:
		var item := TacticalSkill.criar(Inventory.CATALOGO[id])
		if item.tipo != "cura":
			continue
		if not Inventory.NIVEL_DE_ACESSO.has(id):
			sem_nivel.append(id)
			continue
		var nivel := int(Inventory.NIVEL_DE_ACESSO[id])
		var reger := UnitFactory.do_personagem("Reger", nivel)
		var teto := reger.mat * magia.poder * Inventory.FRACAO_DA_MAGIA
		if item.poder > teto:
			fortes.append("%s cura %d, e o teto do nível %d é %d" % [
				id, int(item.poder), nivel, int(teto)])
		## E o alcance: o frasco é de perto, a magia é de longe. É a outra
		## metade do "menos eficiente", e não aparece em nenhum número de cura.
		if item.alcance_max >= magia.alcance_max:
			longe.append(id)
	_ok(sem_nivel.is_empty(), "todo item de cura declara o nível de acesso dele%s" % (
		"" if sem_nivel.is_empty() else " — sem: " + ", ".join(sem_nivel)))
	_ok(fortes.is_empty(), "e nenhum passa de %d%% da magia daquele nível%s" % [
		int(Inventory.FRACAO_DA_MAGIA * 100.0),
		"" if fortes.is_empty() else " — " + ", ".join(fortes)])
	_ok(longe.is_empty(), "e nenhum alcança tão longe quanto ela%s" % (
		"" if longe.is_empty() else " — " + ", ".join(longe)))

	## A provisão é a mais fraca das três: é a que se compra desde o começo.
	var provisao := TacticalSkill.criar(Inventory.CATALOGO["provisao"])
	var balsamo := TacticalSkill.criar(Inventory.CATALOGO["balsamo_de_aurethis"])
	_ok(provisao.poder < balsamo.poder,
		"a provisão (%d) cura menos que o bálsamo (%d)" % [
			int(provisao.poder), int(balsamo.poder)])

	## E a provisão comprada chega à batalha como frasco: era ela que não fazia
	## nada desde que a viagem parou de gastá-la.
	var p := ProgressoMundo.inicial()
	var quantas := p.provisoes
	var bolsa := p.bolsa_de_batalha()
	_ok(quantas > 0 and bolsa.quantidade(Lojas.PROVISAO) >= quantas,
		"e as %d provisões do grupo entram na bolsa da batalha" % quantas)
	for _i in range(3):
		bolsa.consumir(Lojas.PROVISAO)
	p.acertar_bolsa(bolsa)
	_ok(p.provisoes == quantas - 3, "o que foi comido sai do contador (%d)" % p.provisoes)


## O item é o ÚLTIMO recurso: só com a vida baixa e só quando não há magia de
## cura. Se ele vier antes, deixa de ser desespero e vira atalho.
func _teste_o_item_e_o_ultimo_recurso_da_ia() -> void:
	print("\n[a IA só bebe o frasco no aperto, e quando não há magia]")
	var b := TacticsBattle.new(13)
	var bandido := UnitFactory.do_inimigo(load(PASTA + "Capanga_de_Porao.tres") as EnemyData)
	var heroi := UnitFactory.do_personagem("Lu", 10)
	b.iniciar("vaelthar", [heroi], [bandido])
	b.grid.colocar(bandido, Vector2i(4, 4))
	b.grid.colocar(heroi, Vector2i(5, 4))

	## A tabela de itens do bestiário nasce vazia (os números esperam o cliente),
	## então o frasco entra aqui na mão, que é o que o caminho precisa provar.
	bandido.itens_carregados = ["erva_vaelthar"]

	bandido.hp = bandido.max_hp
	bandido.iniciar_turno()
	var inteiro := TacticsAI.decidir(b, bandido)
	_ok(inteiro.habilidade == null or not inteiro.habilidade.eh_item,
		"de vida cheia ele não bebe nada")

	bandido.hp = bandido.max_hp * 0.2
	bandido.iniciar_turno()
	var ferido := TacticsAI.decidir(b, bandido)
	_ok(ferido.habilidade != null and ferido.habilidade.eh_item
		and ferido.alvo == bandido.cell,
		"com 20% de vida ele bebe o próprio frasco")

	## E beber GASTA: frasco infinito é frasco que não é decisão de ninguém.
	b.atual = bandido
	b.fase = TacticsBattle.Fase.MENU
	var vida_antes := bandido.hp
	b.usar_habilidade(ferido.habilidade, bandido.cell)
	_ok(bandido.hp > vida_antes, "o frasco fecha ferida (%d → %d)" % [
		int(vida_antes), int(bandido.hp)])
	_ok(bandido.itens_carregados.is_empty(), "e sai do bolso dele")

	## Com magia de cura no repertório, o frasco NÃO sai — e o caso que prova a
	## regra é o do CHEFE: a habilidade principal dele é a assinatura, que não
	## cura, então ele passa direto pelo plano de cura e chega ao do item com a
	## sutura ainda na manga. Se o item viesse aqui, viraria atalho.
	var chefe := UnitFactory.do_inimigo(load(PASTA + "Grahl_o_Alfa_de_Nevoa.tres") as EnemyData)
	var b2 := TacticsBattle.new(13)
	b2.iniciar("vaelthar", [UnitFactory.do_personagem("Lu", 10)], [chefe])
	chefe.itens_carregados = ["erva_vaelthar"]
	chefe.hp = chefe.max_hp * 0.2
	chefe.iniciar_turno()
	chefe.mp = chefe.max_mp
	var tem_cura := false
	for s: TacticalSkill in b2.habilidades_usaveis(chefe):
		tem_cura = tem_cura or s.tipo == "cura"
	_ok(tem_cura, "o chefe tem magia de cura no repertório")
	_ok(TacticsAI._plano_de_item(b2, chefe) == null,
		"e por isso não bebe o frasco, mesmo ferido")


func _teste_a_barreira_do_inimigo_nao_cura() -> void:
	print("\n[a barreira protege, e só isso]")

	## A mesma regra do elenco, do outro lado do tabuleiro: barreira é guarda, e
	## não meia cura escondida num poder baixo.
	var b := TacticsBattle.new(4242)
	var conjurador := UnitFactory.do_inimigo(load(PASTA + "Eco_Coral.tres") as EnemyData)
	var ferido := UnitFactory.do_inimigo(load(PASTA + "Eco_Comum.tres") as EnemyData)
	var heroi := UnitFactory.do_personagem("Niwa", 8)
	b.iniciar("vaelthar", [heroi], [conjurador, ferido])
	ferido.hp = 40.0
	ferido.mp = 5.0
	b.atual = conjurador
	conjurador.iniciar_turno()
	conjurador.mp = conjurador.max_mp
	b.fase = TacticsBattle.Fase.MENU
	## Colado, para o alcance não ser o que decide o teste.
	var ao_lado: Vector2i = conjurador.cell + Vector2i(1, 0)
	if b.grid.livre(ao_lado):
		b.grid.colocar(ferido, ao_lado)
	var barreira := TacticalSkill.criar(TacticalSkillbook.MAGIAS["anteparo_de_bruma"])
	b.usar_habilidade(barreira, ferido.cell)
	_ok(ferido.tem_condicao("guarda"), "o Anteparo de Bruma deixa a guarda no ferido")
	_ok(is_equal_approx(ferido.hp, 40.0) and is_equal_approx(ferido.mp, 5.0),
		"e não fecha ferida nem devolve Ânima (%.0f de vida, %.0f de ânima)" % [
			ferido.hp, ferido.mp])


func _teste_todo_chefe_tem_assinatura() -> void:
	print("\n[cada chefe tem a habilidade que faz dele aquele chefe]")

	## Os dez chefes levavam para o campo os MESMOS dois golpes do bicho comum
	## da família deles. O encontro final do capítulo era o encontro do corredor
	## com mais vida: nada no turno dizia que aquilo era um chefe.
	var sem_assinatura: Array[String] = []
	var sem_magia: Array[String] = []
	var ids_usados := {}
	for ed: EnemyData in _fichas:
		if Bestiario.papel_de(ed) != Bestiario.CHEFE:
			continue
		var propria := TacticalSkillbook.do_inimigo(ed.enemy_name)
		if propria == null:
			sem_assinatura.append(ed.enemy_name)
		else:
			ids_usados[propria.id] = ed.enemy_name
		var tipos := {}
		for s: TacticalSkill in Bestiario.habilidades_de(ed):
			if s.tipo == "cura":
				tipos["cura"] = true
			elif s.tipo == "apoio" and s.condicao == "guarda":
				tipos["barreira"] = true
			elif s.area_ativa() and (s.tipo == "magico" or s.tipo == "fisico"):
				tipos["area"] = true
		if tipos.size() < 3:
			sem_magia.append("%s (%d de 3)" % [ed.enemy_name, tipos.size()])
	_ok(sem_assinatura.is_empty(), "todo chefe tem assinatura própria%s" % (
		"" if sem_assinatura.is_empty() else " — sem: " + ", ".join(sem_assinatura)))
	_ok(ids_usados.size() == 10, "e são dez assinaturas diferentes, uma por chefe (%d)" % ids_usados.size())
	_ok(sem_magia.is_empty(), "e todo chefe sabe ferir em área, curar e proteger%s" % (
		"" if sem_magia.is_empty() else " — " + ", ".join(sem_magia)))


func _teste_o_chefe_nao_age_sempre_por_ultimo() -> void:
	print("\n[chefe: %s]" % Bestiario.PROMESSAS[Bestiario.CHEFE])

	## Um chefe é um contra cinco. Se ele ainda age DEPOIS dos cinco, o grupo
	## joga um turno inteiro de graça antes de ele abrir a boca — e a promessa
	## "páreo para o grupo inteiro" vira vida alta e mais nada. Sete dos dez
	## estavam entre 41% e 72% da régua de agilidade do nível deles.
	var lentos: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.CHEFE):
		var regua := Bestiario.agi_ref(ed.level)
		if ed.agi < regua * 0.9:
			lentos.append("%s (%d contra %d)" % [ed.enemy_name, int(ed.agi), int(regua)])
	_ok(lentos.is_empty(), "todo chefe age no ritmo do grupo, e não depois dele%s" % (
		"" if lentos.is_empty() else " — " + ", ".join(lentos)))


func _teste_o_mini_chefe_nao_cai_como_bicho_comum() -> void:
	print("\n[mini-chefe: o tenente aguenta mais que a tropa]")

	## Quatro ancestrais de nível 20 caíam em cinco, seis, nove e dez golpes —
	## menos que um bicho COMUM de nível 8. "Mini-chefe" era só a palavra na
	## ficha: o encontro terminava antes de o jogador perceber quem era.
	var fracos: Array[String] = []
	for ed: EnemyData in _do_papel(Bestiario.MINI_CHEFE):
		var golpes := Bestiario.golpes_para_cair(ed)
		if golpes < 12:
			fracos.append("%s (%d)" % [ed.enemy_name, golpes])
	_ok(fracos.is_empty(), "todo mini-chefe aguenta pelo menos 12 golpes%s" % (
		"" if fracos.is_empty() else " — " + ", ".join(fracos)))


func _teste_todo_inimigo_pode_usar_a_habilidade() -> void:
	print("\n[o defeito que deixou oito habilidades mortas]")
	## Toda família tem um truque desenhado, todo truque custa MP, e todo
	## inimigo tinha zero de MP. `pode_usar` recusava sempre. Nenhum inimigo do
	## jogo usou a habilidade dele uma única vez, em nenhuma batalha — e nada
	## acusava, porque a IA caía calada no ataque básico.
	var mudos: Array[String] = []
	var poucos: Array[String] = []
	for ed: EnemyData in _fichas:
		var s := Bestiario.habilidade_de(ed)
		if s == null:
			mudos.append(ed.enemy_name)
			continue
		var u := UnitFactory.do_inimigo(ed)
		if u.mp < s.custo_mp:
			mudos.append("%s (MP %d, custo %d)" % [
				ed.enemy_name, int(u.mp), int(s.custo_mp)])
		elif u.mp < s.custo_mp * 2.0:
			poucos.append(ed.enemy_name)
	_ok(mudos.is_empty(), "todo inimigo consegue usar a habilidade dele%s" % (
		"" if mudos.is_empty() else " — " + ", ".join(mudos)))
	_ok(poucos.is_empty(), "e nenhum consegue usá-la uma vez só%s" % (
		"" if poucos.is_empty() else " — " + ", ".join(poucos)))


func _teste_o_grupo_de_abertura_paga_o_ritmo() -> void:
	print("\n[o ritmo: quantas batalhas por nível]")
	## O encontro que abre o jogo, o mesmo que a cena monta.
	var grupo := ["Eco_Comum", "Eco_Elite", "Guardiao_de_Pedra_Comum",
		"Trapaceiro_Comum", "Eco_Comum"]
	var total := 0
	for id: String in grupo:
		var ed := load(PASTA + id + ".tres") as EnemyData
		if ed != null:
			total += ed.exp_reward
	var custo := TacticalUnit.exp_para_nivel(9) - TacticalUnit.exp_para_nivel(8)
	var batalhas := float(custo) / maxf(1.0, float(total))
	print("       o encontro de abertura paga %d; o nível 8→9 custa %d" % [total, custo])
	_ok(batalhas >= 1.5 and batalhas <= 4.0,
		"são %.1f batalhas por nível — entre 1,5 e 4" % batalhas)


func _teste_exp_vira_nivel_e_nivel_vira_bp() -> void:
	print("\n[o ciclo que não existia: lutar, subir, andar na rede]")
	## O EXP era um número flutuante e mais nada. `PartyLoadout.nivel` estava
	## fixo em 8 e nunca subia. Desde 22/09/2026 o ciclo tem DUAS metades, e as
	## duas têm de andar: o EXP sobe o nível do grupo (a curva da ficha) e o AP
	## abre os passos da rede. Medir só uma deixaria a outra parada em silêncio.
	var l := PartyLoadout.sugestao()
	var nivel_antes := l.nivel
	var passos_antes := l.progresso_de("Lu").pontos_totais()

	var subiu := l.ganhar_exp(500)
	_ok(subiu > 0, "500 de EXP subiram %d nível(is), de %d para %d" % [
		subiu, nivel_antes, l.nivel])
	var ficha_antes := UnitFactory.do_personagem("Lu", nivel_antes).max_hp
	var ficha_depois := UnitFactory.do_personagem("Lu", l.nivel).max_hp
	_ok(ficha_depois > ficha_antes, "e a ficha acompanhou: %d → %d de vida" % [
		int(ficha_antes), int(ficha_depois)])
	_ok(l.progresso_de("Lu").pontos_totais() == passos_antes,
		"a rede NÃO anda com o nível: ela anda com AP (%d passos)" % passos_antes)
	l.progresso_de("Lu").ganhar_ap(500)
	_ok(l.progresso_de("Lu").pontos_totais() > passos_antes,
		"e com 500 de AP ela anda: %d → %d passos" % [
			passos_antes, l.progresso_de("Lu").pontos_totais()])

	_ok(l.ganhar_exp(0) == 0, "ganhar zero não muda nada")
	_ok(l.exp_no_nivel() >= 0 and l.exp_no_nivel() < l.exp_do_nivel(),
		"a barra do nível fica dentro do próprio nível (%d de %d)" % [
			l.exp_no_nivel(), l.exp_do_nivel()])

	## E atravessa o save: progresso que se perde ao fechar não é progresso.
	var caminho_velho := PartyLoadout.caminho_ativo
	PartyLoadout.caminho_ativo = "user://teste_balanco.json"
	l.salvar()
	var lido := PartyLoadout.carregar()
	PartyLoadout.caminho_ativo = caminho_velho
	_ok(lido.nivel == l.nivel and lido.exp_total == l.exp_total,
		"nível %d e %d de EXP atravessaram o save" % [lido.nivel, lido.exp_total])


## A IA do suporte escolhe CURAR, e cura o mais machucado.
##
## O teste anterior confere que ele carrega uma habilidade de cura na ficha.
## Este confere que ele a USA — que são coisas diferentes, e a diferença é toda
## a `TacticsAI`: a pontuação de turno inteira é sobre atacar, e cura não soma
## nada nela. Sem um desvio próprio, o curandeiro sai com Remendo na ficha e
## passa a batalha dando socos.
func _teste_o_suporte_realmente_cura() -> void:
	print("
[o curandeiro cura, e cura o certo]")
	var b := TacticsBattle.new(4242)
	var curandeiro := UnitFactory.do_inimigo(
		load(PASTA + "Eco_Coral.tres") as EnemyData)
	var ferido := UnitFactory.do_inimigo(load(PASTA + "Eco_Comum.tres") as EnemyData)
	var inteiro := UnitFactory.do_inimigo(load(PASTA + "Eco_Elite.tres") as EnemyData)
	var heroi := UnitFactory.do_personagem("Lu", 8)
	b.iniciar("vaelthar", [heroi], [curandeiro, ferido, inteiro])

	## Ninguém machucado: ele tem de ir para cima do jogador, e não ficar
	## parado esperando alguém apanhar.
	var plano_seco := TacticsAI.decidir(b, curandeiro)
	_ok(plano_seco.habilidade == null or plano_seco.habilidade.tipo != "cura",
		"com o time inteiro, ele não desperdiça o Remendo")

	## Agora um companheiro cai a 30% e o outro fica intacto.
	ferido.hp = ferido.max_hp * 0.30
	var plano := TacticsAI.decidir(b, curandeiro)
	_ok(plano.acao == "habilidade" and plano.habilidade != null
			and plano.habilidade.tipo == "cura",
		"com um ferido em campo, ele escolhe curar (escolheu: %s)" % plano.acao)
	_ok(plano.alvo == ferido.cell,
		"e mira no FERIDO, não no que está inteiro")

	## E o remendo devolve vida de verdade quando é executado.
	b.atual = curandeiro
	var antes := ferido.hp
	b.usar_habilidade(plano.habilidade, plano.alvo)
	_ok(ferido.hp > antes, "o Remendo devolveu %d de vida" % int(ferido.hp - antes))
	_ok(curandeiro.mp < curandeiro.max_mp, "e custou MP, como qualquer conjuração")


## --- A família tem de existir em CINCO lugares --------------------------------
##
## Uma família do bestiário não é uma palavra no `.tres`: é uma chave que cinco
## dicionários diferentes precisam ter, e cada um deles falha CALADO quando não
## tem.
##
##   TacticalSkillbook  — sem entrada, o bicho entra em campo mudo (`get` devolve
##                        nulo, a IA cai no ataque básico e nada acusa)
##   Elements           — sem entrada, tabela vazia = neutro a tudo, e o bicho
##                        nasce sem identidade elemental nenhuma
##   UnitFactory.PASSO  — sem entrada, passo 4 por padrão, e a geografia do
##                        campo some
##   ALCANCE_BASICO     — sem entrada, alcance 1: o bicho voador tem de encostar
##   SpriteFactory      — sem paleta, ele cai na paleta dos Ecos e vira um Eco
##                        colorido
##
## Este projeto já pagou por cada um desses silêncios: oito habilidades
## desenhadas que nunca dispararam uma vez, e dez inimigos com o mesmo contorno.
## De oito famílias para vinte e quatro, conferir isso a olho deixou de ser
## possível — então quem confere é o teste.
##
## O mapa de ARTE fica de fora de propósito: `ArteImportada` cai no gerador
## quando não acha a folha, que é um estado legítimo e não um defeito.
func _teste_toda_familia_esta_registrada() -> void:
	print("
[toda família existe nos cinco dicionários]")
	var familias := {}
	for ed: EnemyData in _fichas:
		familias[ed.family] = true

	## A ÂNCORA DA POPULAÇÃO DE FAMÍLIAS, posta aqui em 22/10/2026 porque é aqui
	## que as fichas são carregadas.
	##
	## Tudo abaixo varre `familias` e afirma "nenhuma família faltou nos cinco
	## dicionários". **Família que não foi lida não falta em nada**, então sem esta
	## linha o teste inteiro enfraquece na proporção das fichas perdidas — a mesma
	## forma da guarda do `_teste_toda_ficha_tem_papel`, que era `>= 27` com 83
	## fichas na pasta e só pegava o vazio total.
	##
	## A âncora é a IGUALDADE entre o que as fichas declaram e o que a tabela
	## registra, e não um número escrito. Eu tentei escrever "oito famílias",
	## citando um comentário do `UnitFactory` — e **a minha âncora é que estava
	## errada**: as fichas declaram 28 e a tabela tem 28; o comentário é de quando
	## eram oito. **Citar comentário como fonte é citar algo que ninguém
	## atualiza.** Comparar as duas coleções não envelhece: quando o bestiário
	## crescer, a tabela cresce junto ou esta linha reprova e alguém decide.
	## E COBRA PERTENCIMENTO, NÃO TAMANHO — conserto de 23/10/2026, no dia
	## seguinte ao de escrever esta linha, e achado pela reversão dela própria.
	##
	## A primeira versão era `POR_FAMILIA.size() == familias.size()`. Plantei a
	## família `Cardume` renomeada na tabela e ela **passou verde**: renomear não
	## muda o tamanho, e **duas coleções do mesmo tamanho podem ser disjuntas.**
	## A mensagem dizia "as 28 famílias das fichas têm entrada na tabela", que é
	## afirmação de pertencimento, e o código conferia contagem — **nome da regra
	## não era a regra**, dentro de uma cobrança escrita para impedir exatamente
	## esse tipo de coisa.
	##
	## É a mesma forma da "âncora que se compara a outra âncora": comparar dois
	## números deixa passar tudo que mantém os números e troca o conteúdo.
	var sem_entrada: Array[String] = []
	for f: String in familias:
		if not TacticalSkillbook.POR_FAMILIA.has(f):
			sem_entrada.append(f)
	var amostra_fam: Array[String] = []
	for i in mini(5, sem_entrada.size()):
		amostra_fam.append(sem_entrada[i])
	_ok(familias.size() > 0 and sem_entrada.is_empty(),
		"as %d famílias das fichas têm entrada na tabela (a tabela tem %d)%s" % [
			familias.size(), TacticalSkillbook.POR_FAMILIA.size(),
			"" if sem_entrada.is_empty() else " — SEM ENTRADA: " + ", ".join(amostra_fam)])

	## "elemento" saiu da lista em 11/09/2026, com os elementos.
	##
	## Este teste cobrava que toda família tivesse tabela elemental. A tabela
	## deixou de existir: ninguém recebe resistência por padrão, nem herói nem
	## monstro. Cobrar uma tabela que o jogo não consulta mais seria manter
	## verde uma promessa que já não é feita a ninguém.
	var faltas := {"golpe": [], "par": [], "passo": [],
		"alcance": [], "paleta": []}
	for f: String in familias.keys():
		if TacticalSkillbook.da_familia(f) == null:
			faltas["golpe"].append(f)
		if TacticalSkillbook.todas_da_familia(f).size() < 2:
			faltas["par"].append(f)
		if not UnitFactory.PASSO_DA_FAMILIA.has(f):
			faltas["passo"].append(f)
		if not UnitFactory.ALCANCE_BASICO.has(f):
			faltas["alcance"].append(f)
		var chave := "inimigo_" + f.to_lower().replace(" ", "_")
		if not SpriteFactory.PALETAS_INIMIGO.has(chave):
			faltas["paleta"].append("%s (%s)" % [f, chave])

	_ok(faltas["golpe"].is_empty(), "toda família tem golpe%s" % _lista(faltas["golpe"]))
	_ok(faltas["par"].is_empty(), "e todas as %d têm o PAR%s" % [
		familias.size(), _lista(faltas["par"])])
	_ok(faltas["passo"].is_empty(), "toda família tem passo próprio%s" % (
		_lista(faltas["passo"])))
	_ok(faltas["paleta"].is_empty(), "toda família tem paleta própria%s" % (
		_lista(faltas["paleta"])))

	## O alcance é o único que tem padrão LEGÍTIMO — bicho que briga de perto
	## não precisa de linha. Então aqui a cobrança é ao contrário: quem voa ou
	## atira tem de estar na tabela, e a lista de quem voa é esta.
	var voadoras := ["Vespario", "Asas da Falesia", "Rei Vespa", "Wyrm Branca"]
	var no_chao: Array[String] = []
	for f: String in voadoras:
		if familias.has(f) and not UnitFactory.ALCANCE_BASICO.has(f):
			no_chao.append(f)
	_ok(no_chao.is_empty(), "quem voa alcança de longe%s" % _lista(no_chao))

	## Contorno emprestado é estado aceito hoje (oito formas desenhadas para
	## vinte e quatro famílias), mas EMPRESTAR NÃO É REPETIR SEM LIMITE: se um
	## contorno passar a servir cinco famílias, o bestiário volta a ser uma
	## paleta trocada por cima do mesmo boneco, que é o defeito que
	## `PALETAS_INIMIGO` foi criado para consertar.
	const TETO_POR_FORMA := 3
	var por_forma := {}
	for f: String in familias.keys():
		var chave := "inimigo_" + f.to_lower().replace(" ", "_")
		if not SpriteFactory.PALETAS_INIMIGO.has(chave):
			continue
		var forma := String(SpriteFactory.PALETAS_INIMIGO[chave]["forma"])
		por_forma[forma] = int(por_forma.get(forma, 0)) + 1
	var lotadas: Array[String] = []
	for forma: String in por_forma.keys():
		if int(por_forma[forma]) > TETO_POR_FORMA:
			lotadas.append("%s (%d famílias)" % [forma, int(por_forma[forma])])
	_ok(lotadas.is_empty(), "nenhum contorno serve mais de %d famílias%s" % [
		TETO_POR_FORMA, _lista(lotadas)])

	## A arte é o sexto lugar, e a cobrança dela é diferente das outras cinco.
	##
	## Aqui não dá para exigir folha: rodar só no gerador é um estado válido, e
	## um teste que proibisse isso proibiria uma decisão de desenho legítima.
	##
	## O que dá para exigir é que a decisão esteja ESCRITA. Família sem folha e
	## sem estar em `SO_GERADOR` não é uma escolha, é uma linha que faltou — e
	## as duas produzem o mesmo silêncio na tela. Eu tinha deixado este mapa
	## fora deste teste alegando "de propósito", que foi a mesma alegação que
	## deixou o gerador dois dias sem ninguém olhar para ele.
	var sem_decisao: Array[String] = []
	for f: String in familias.keys():
		if ArteImportada.ARQUETIPO_DE_FAMILIA.has(f):
			continue
		if f in ArteImportada.SO_GERADOR:
			continue
		sem_decisao.append(f)
	_ok(sem_decisao.is_empty(),
		"toda família diz se tem folha ou se roda no gerador%s" % _lista(sem_decisao))


func _lista(faltando: Array) -> String:
	return "" if faltando.is_empty() else " — falta: " + ", ".join(faltando)


## --- O MIRIM É O DEBUFFER (cliente, 30/09/2026) ------------------------------
##
## Ordem do cliente: "dê ao Mirim as habilidades de debuff". Antes desta rodada
## o kit dele tinha SETE técnicas e ZERO penduravam status ruim — eram éteres e
## limpeza, tudo virado para o próprio time.
##
## ## ESTE TESTE MEDE A UNIDADE MONTADA, E NÃO A TABELA
##
## É a regra que custou o Bill curando por semanas: o kit se cobra em
## `UnitFactory.do_personagem`, porque a âncora e a assinatura entram POR FORA
## da roda e nenhuma leitura de `NodeCatalog` as vê.
const DEBUFFS_DO_MIRIM := {
	"mirim_remedio": "cegueira",
	"mirim_agua_benta": "silencio",
	"mirim_eter_concentrado": "fragilidade",
	"mirim_elixir": "pes_de_gelo",
}


func _teste_o_mirim_e_o_debuffer() -> void:
	print("\n[o Mirim pendura status ruim no inimigo]")
	var mirim := UnitFactory.do_personagem("Mirim", 20, _rede_cheia("Mirim", 20))

	## 1. QUANTAS penduram status ruim, contado na ficha montada.
	var com_status: Array[String] = []
	for s: TacticalSkill in mirim.skills:
		if s.condicao != "" and not Condicoes.eh_boa(s.condicao):
			com_status.append("%s/%s" % [s.nome, s.condicao])
	_ok(com_status.size() >= DEBUFFS_DO_MIRIM.size(),
		"o kit montado dele pendura %d status ruim (%s)" % [
			com_status.size(), ", ".join(com_status)])

	## 2. Cada id com a condição CERTA, e mirando o inimigo. Um debuff que cai
	##    no próprio time não é debuff, é acidente.
	var erradas: Array[String] = []
	for id: String in DEBUFFS_DO_MIRIM:
		var s := TacticalSkill.criar(NodeCatalog.habilidade_do_grid(id))
		if s.condicao != String(DEBUFFS_DO_MIRIM[id]):
			erradas.append("%s pendura '%s' e não '%s'" % [id, s.condicao,
				DEBUFFS_DO_MIRIM[id]])
		if s.alvo == "aliado":
			erradas.append("%s mira aliado" % id)
		## ADR-022: `fx` "frasco" é o que manda a técnica para o desenho de
		## frasco. Sem ele a habilidade sai SEM ARTE, e foi assim que a Fada
		## saiu sem desenho.
		if s.fx != "frasco":
			erradas.append("%s tem fx '%s' e não frasco" % [id, s.fx])
	_ok(erradas.is_empty(), "cada frasco pendura a condição dele, no inimigo, com arte%s" % (
		"" if erradas.is_empty() else " — " + ", ".join(erradas)))

	## 3. E ele continua SEM devolver vida: a ordem do cliente foi debuff, e a
	##    regra de que só o Reger cura com magia não se mexeu (30/09/2026).
	var devolve: Array[String] = []
	for s: TacticalSkill in mirim.skills:
		if s.tipo == "cura" or s.enche_vida:
			devolve.append(s.nome)
	_ok(devolve.is_empty(), "e nenhum frasco dele devolve vida%s" % (
		"" if devolve.is_empty() else " — " + ", ".join(devolve)))


## O KIT TEM DE VALER CONTRA QUEM RESISTE, e isto é medido EM CAMPO.
##
## Foi o argumento que decidiu os quatro status, e argumento não medido é chute:
## `Condicoes.fatia_de_dano` escala a fatia da família DANO por
## `vitima.resistencia_a(elemento)` e zera contra imune, enquanto MODIFICADOR
## não passa por lá. Então veneno apaga contra chefe imune e cegueira não.
##
## O golpe imune devolve `acertou = true` de propósito
## (`TacticalCombat.resolver`, para a cena mostrar a etiqueta "Imune"), e é isso
## que deixa a condição cair mesmo com dano zero. Se alguém trocar aquele
## `acertou` por `false`, o Mirim inteiro morre contra quem resiste — e é este
## teste que grita.
func _teste_o_debuff_sobrevive_a_imunidade() -> void:
	print("\n[o frasco pega mesmo em quem é imune ao elemento dele]")
	var b := TacticsBattle.new(11)
	var mirim := UnitFactory.do_personagem("Mirim", 20, _rede_cheia("Mirim", 20))
	var chefe := UnitFactory.do_inimigo(
		load("res://data/enemies/Colosso_Elite.tres") as EnemyData)
	b.iniciar("vaelthar", [mirim], [chefe])
	b.grid.colocar(mirim, Vector2i(4, 4))
	b.grid.colocar(chefe, Vector2i(4, 6))

	## Um chefe IMUNE ao elemento do frasco — o pior caso que o motor sabe
	## representar hoje, já que nenhum bicho declara imunidade a status.
	chefe.resistencias[Elements.FISICO] = Elements.IMUNE
	_ok(is_equal_approx(chefe.resistencia_a(Elements.FISICO), Elements.IMUNE),
		"o chefe está imune ao elemento do frasco")

	var breu := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("mirim_agua_benta"))
	b.atual = mirim
	mirim.iniciar_turno()
	mirim.mp = mirim.max_mp
	b.fase = TacticsBattle.Fase.MENU
	var vida := chefe.hp
	b.usar_habilidade(breu, chefe.cell)

	_ok(is_equal_approx(chefe.hp, vida),
		"o dano é zero, porque ele é imune (%d de %d)" % [int(chefe.hp), int(vida)])
	_ok(chefe.tem_condicao("silencio"),
		"e AINDA ASSIM o silêncio pegou — é isso que salva o kit dele")

	## O contraste que justifica a escolha: a família DANO perde a fatia inteira
	## contra o mesmo alvo.
	var veneno := Condicoes.Ativa.new("veneno", 3, 20.0)
	chefe.resistencias[Elements.SOMBRA] = Elements.IMUNE
	_ok(is_equal_approx(Condicoes.fatia_de_dano(veneno, chefe), 0.0),
		"enquanto o veneno tira ZERO do mesmo chefe — por isso o kit não é de veneno")

	## E o número do modificador chegou de verdade na ficha: silêncio corta a
	## conjuração pela metade. Sem esta medida, "pegou" seria só um ícone.
	var mat_cheio := UnitFactory.do_inimigo(
		load("res://data/enemies/Colosso_Elite.tres") as EnemyData).mat
	_ok(chefe.mat < mat_cheio,
		"e a conjuração dele caiu na ficha (%.1f contra %.1f)" % [chefe.mat, mat_cheio])


## TODO BICHO RECEBE HABILIDADE, E TODO PAPEL NOVO TEM DE SE DECLARAR.
##
## **Esta cobrança nasceu VERMELHA por um motivo que vale mais que ela.** Eu a
## escrevi para nascer verde, como rede, depois de passar o dia convencido de um
## defeito que não existia — e ela reprovou na primeira corrida, achando um
## OITAVO papel que a minha contagem não enxergava: `comum`, **18 fichas**.
##
## Por que eu não o vi: contei os papéis com `grep "^papel ="` nos `.tres`, e
## `comum` é o valor PADRÃO de `EnemyData.papel` — ele nunca está escrito em
## arquivo nenhum. A minha régua contava o que está escrito e o jogo usa o que
## está em vigor. Terceira vez hoje que a janela que eu escolhi era o problema.
##
## E o histórico do engano que veio antes: `POR_PAPEL` tem quatro chaves e as
## fichas usam oito papéis, do que eu concluí que 38 fichas herdavam habilidade
## calada. Era falso — existe `MAGIAS_DO_PAPEL`, que cobre `magico`,
## `mini_chefe` e `chefe`, e são duas tabelas POR DESENHO: a primeira é o ofício
## que define o bicho, a segunda é a magia que amplia o repertório (o chefe leva
## as três porque é a batalha inteira; o mini-chefe leva só o estouro porque é o
## tenente e não o ato final). O erro foi ler `Bestiario.habilidade_de`
## (singular), que cai em `da_familia`, e tratá-la como o que o bicho usa em
## campo. Quem monta é `habilidades_de` (plural).
##
## Por isso a cobrança principal abaixo pergunta pelo **resultado** e não pela
## tabela: o bicho recebe habilidade? Essa não tem isenção e não depende de eu
## saber quantas tabelas existem — que é exatamente o que eu não sabia.
func _teste_todo_papel_tem_habilidade_declarada() -> void:
	var papeis := {}
	var sem_kit: Array[String] = []
	var fichas_ilegiveis: Array[String] = []
	var fichas := 0
	for arquivo: String in DirAccess.get_files_at("res://data/enemies"):
		if not arquivo.ends_with(".tres"):
			continue
		var ed := load("res://data/enemies/%s" % arquivo) as EnemyData
		if ed == null:
			fichas_ilegiveis.append(arquivo)
			continue
		fichas += 1
		var p := Bestiario.papel_de(ed)
		if not papeis.has(p):
			papeis[p] = []
		papeis[p].append(ed.enemy_name)
		## Pelo caminho de verdade, o plural, e nao pelo acessorio singular.
		if Bestiario.habilidades_de(ed).is_empty():
			sem_kit.append("%s (papel %s)" % [ed.enemy_name, p])

	## A mensagem mostra NO MÁXIMO cinco nomes e conta o resto. A primeira versão
	## despejou os 83 numa linha quando a reversão a derrubou: falha que inunda o
	## log esconde as outras falhas da mesma corrida, e quem lê precisa de um
	## exemplo e de um tamanho, não da lista inteira.
	var amostra := sem_kit.slice(0, mini(5, sem_kit.size()))
	_ok(sem_kit.is_empty(),
		"todo bicho sai da ficha com pelo menos uma habilidade (%d fichas, %d papéis)%s" % [
			fichas, papeis.size(),
			"" if sem_kit.is_empty() else " — %d sem nenhuma, entre elas %s" % [
				sem_kit.size(), ", ".join(PackedStringArray(amostra))]])

	## A SEGUNDA, com a isenção escrita por nome e com o motivo.
	##
	## `comum` não tem entrada nas duas tabelas e NÃO é defeito: bicho comum é
	## justamente o que leva a habilidade da família, e `da_familia` é o galho
	## certo para ele. A isenção fica por nome, e não por "se não achar, deixa
	## passar" — assim um papel inventado em dezembro ainda reprova aqui.
	const ISENTO := "comum"
	var orfaos: Array[String] = []
	for p: String in papeis:
		if p == ISENTO:
			continue
		if not TacticalSkillbook.POR_PAPEL.has(p) and not TacticalSkillbook.MAGIAS_DO_PAPEL.has(p):
			orfaos.append("%s (%d fichas, p.ex. %s)" % [
				p, papeis[p].size(), papeis[p][0]])

	_ok(orfaos.is_empty(),
		"e todo papel fora de '%s' se declara numa das duas tabelas (%s)%s" % [
			ISENTO, ", ".join(PackedStringArray(papeis.keys())),
			"" if orfaos.is_empty() else " — sem entrada em nenhuma: %s" % ", ".join(PackedStringArray(orfaos))])

	## GUARDA DE VACUIDADE: sem ela, uma pasta vazia ou um `papel_de` devolvendo
	## string vazia fariam as duas passarem sem conferir nada.
	_ok(papeis.size() >= 5 and fichas >= 40,
		"e conferiu de verdade (%d fichas, %d papéis distintos)" % [fichas, papeis.size()])
	_ok(fichas_ilegiveis.is_empty(),
		"e nenhuma ficha de bicho ficou ilegivel%s" % (
			"" if fichas_ilegiveis.is_empty() else " - %d: %s"
				% [fichas_ilegiveis.size(), ", ".join(fichas_ilegiveis)]))


## Nenhum arquivo de texto da árvore tem texto quebrado por encoding.
##
## O defeito, achado em 26/10/2026: `scripts/tactics/ProgressoMundo.gd` tinha
## 134 linhas escritas em UTF-8 e relidas como cp1252, duas delas STRINGS DE
## TELA — o jogador abria um baú e lia "3 provis<quebrado>es" com o "Baú" certo
## na mesma frase, o que parece fonte quebrada e é texto quebrado. Documento
## corrompido é chato; string corrompida o jogador vê.
##
## POR QUE ESTA COBRANÇA EXISTE DEPOIS DO CONSERTO: o defeito não entra por
## ninguém o escrever — entra por colagem, por uma ferramenta que grava sem
## declarar o encoding, por um editor que salva no codepage do sistema. Pode
## voltar amanhã em qualquer arquivo, e ninguém vai reler 500 arquivos.
##
## COMO SE DETECTA, e isto é a parte que já errou três vezes num dia:
##   - enumerar PARES ("A-til c-cedilha", "A-til e-agudo"...) é lista, e lista
##     fica incompleta: a minha primeira varredura não tinha os dois pares que
##     eram exatamente as duas linhas de tela;
##   - `A-til` cru casa 40 arquivos legítimos, por causa do "NÃO" maiúsculo;
##   - dois acentuados vizinhos casa a árvore inteira, porque "ção" é isso.
## A definição do defeito é o IDA-E-VOLTA: texto é quebrado se, recodificado
## no caminho que o gerou (cp1252, senão latin-1) e decodificado como UTF-8, a
## decodificação der certo e der texto DIFERENTE. O que esta cobrança faz é a
## forma barata disso: as três letras que abrem toda sequência quebrada
## (`0xC3`, `0xC2`, `0xE2`) seguidas de um caractere que NENHUMA palavra
## portuguesa põe depois delas — símbolo da faixa `0x80`-`0xBF`, `×`, `÷`, ou
## qualquer coisa acima de `0x100`. Letra acentuada depois delas NÃO conta, e é
## por isso que a tabela de tirar acento do `InvocacoesTests` passa.
##
## E OS MARCADORES VÃO POR CÓDIGO, nunca com o caractere no fonte: aviso do
## SISTEMAS, que escreveu a varredura com os acentos literais, viu os próprios
## marcadores se corromperem no caminho que ele media e acusou oito arquivos
## limpos. Instrumento que passa pelo caminho que audita não audita nada.
## O SENTINELA DO INSTRUMENTO DE MEDIDA, e nao e zelo: instrumentacao deixada
## LIGADA dentro de um pacote e um classico, e esta e invisivel — um contador
## contando nao muda nada na tela, nao escreve log e nao reprova nada. Sem
## esta linha, a unica coisa entre o jogo e um contador rodando em toda
## decisao de IA e alguem lembrar de desligar.
##
## `-1` e o valor de repouso declarado em `TacticsAI`, e ele foi escolhido
## justamente para nao poder ser confundido com uma contagem: zero seria
## numero plausivel.
func _teste_o_contador_de_triplas_esta_em_repouso() -> void:
	print("
[o instrumento do 6.6 nao fica ligado sozinho]")
	_ok(TacticsAI.triplas_avaliadas == -1,
		"TacticsAI.triplas_avaliadas em repouso vale -1 (vale %d) — se nao"
			% TacticsAI.triplas_avaliadas
			+ " valer, a medida do 6.6 ficou ligada e o jogo esta contando")


func _teste_nenhum_arquivo_da_arvore_tem_texto_quebrado() -> void:
	print("\n[nenhum arquivo da árvore tem texto quebrado]")
	## MARCADOR DE CITAÇÃO, declarado HOJE, com ZERO usos. No dia em que um
	## `.gd` precisar citar texto quebrado — e vai, no dia em que alguém
	## escrever a conversão —, a linha carrega este marcador e a cobrança a
	## pula. Está aqui agora porque **escape declarado antes da vermelha é
	## guarda; escape inventado depois da vermelha é silenciador**: um nome de
	## arquivo acrescentado à lista no dia em que a cobrança reprova é
	## indistinguível de desligá-la, e desligar calado já está no caderno.
	const MARCA_DE_CITACAO := "TEXTO-QUEBRADO-CITADO"
	var abridores := [0xC3, 0xC2, 0xE2]
	var quebrados: Array[String] = []
	var recusaram: Array[String] = []
	var arquivos := 0
	var linhas_lidas := 0
	for caminho: String in _varrer_texto("res://"):
		arquivos += 1
		var f := FileAccess.open(caminho, FileAccess.READ)
		if f == null:
			recusaram.append(caminho)
			continue
		var n := 0
		while not f.eof_reached():
			var linha := f.get_line()
			n += 1
			if linha.contains(MARCA_DE_CITACAO):
				continue
			for i: int in range(linha.length() - 1):
				if not abridores.has(linha.unicode_at(i)):
					continue
				var depois := linha.unicode_at(i + 1)
				if (depois >= 0x80 and depois <= 0xBF) or depois == 0xD7 \
						or depois == 0xF7 or depois >= 0x100:
					quebrados.append("%s:%d" % [caminho, n])
					break
		linhas_lidas += n
		f.close()

	_ok(quebrados.is_empty(),
		"nenhum arquivo de texto da árvore tem encoding quebrado%s" % [
			"" if quebrados.is_empty() else " — %d linha(s), p.ex. %s" % [
				quebrados.size(), ", ".join(PackedStringArray(quebrados.slice(0, 4)))]])

	## GUARDA DE VACUIDADE: a varredura é recursiva e devolve lista; se ela
	## voltasse vazia — pasta errada, extensão errada, `res://` fechado — a
	## cobrança acima passaria verde sem ter aberto arquivo nenhum. É o defeito
	## que mais nos custou este mês, e ele passa verde por construção.
	_ok(arquivos > 400 and linhas_lidas > 50000,
		"e varreu de verdade (%d arquivos, %d linhas)" % [arquivos, linhas_lidas])

	## E NENHUM ARQUIVO COMEÇA COM BOM, que é a variante que a cobrança de cima
	## NÃO PODE pegar.
	##
	## Em 26/10/2026 a mesma ferramenta reescreveu dois arquivos sem ter nada
	## para mudar neles: um saiu com BOM **e** 132 linhas quebradas, o outro só
	## com BOM e zero linhas quebradas. O ida-e-volta é a definição certa do
	## texto quebrado e por isso mesmo é cego ao segundo: **não há nada para
	## desfazer**. Critério que depende do que o defeito APAGA só acha onde havia
	## acento para estragar.
	##
	## A assinatura que qualquer um de nós reconhece no `git diff`, e que é mais
	## útil que as duas cobranças juntas: **N inserções, N remoções e nenhuma
	## mudança de sentido é dano de codificação, não trabalho.**
	var com_bom: Array[String] = []
	for caminho: String in _varrer_texto("res://"):
		var f := FileAccess.open(caminho, FileAccess.READ)
		if f == null:
			recusaram.append(caminho)
			continue
		var tres := f.get_buffer(3)
		f.close()
		if tres.size() == 3 and tres[0] == 0xEF and tres[1] == 0xBB and tres[2] == 0xBF:
			com_bom.append(caminho)
	_ok(com_bom.is_empty(), "e nenhum deles começa com BOM%s" % [
		"" if com_bom.is_empty() else " — %d: %s" % [
			com_bom.size(), ", ".join(PackedStringArray(com_bom.slice(0, 4)))]])

	## ESTA COBRANCA MORA DEPOIS DOS DOIS LACOS DE PROPOSITO: o contador
	## `recusaram` e enchido por AMBOS, e com ela antes do segundo laco o
	## segundo sitio nunca contava. Descoberto por reversao isolada — o
	## plantio so no primeiro sitio acendia, o plantio so no segundo dava
	## VERDE. Juntos teriam acendido e a metade morta passava despercebida.
	_ok(recusaram.is_empty(),
		"e nenhum arquivo de texto recusou abrir%s" % (
			"" if recusaram.is_empty() else " - %d: %s"
				% [recusaram.size(), ", ".join(recusaram.slice(0, 4))]))


## Todo arquivo de TEXTO debaixo de uma pasta, recursivo. As extensões são
## lista fechada de propósito: `.png` e `.ttf` casariam a cobrança acima por
## acidente, porque bytes de imagem contêm qualquer sequência.
func _varrer_texto(pasta: String) -> Array[String]:
	## ESCOPO: o que o MOTOR carrega, e o motivo é de campo. O defeito que
	## machuca é texto que chega ao jogador, e o que chega ao jogador passa por
	## aqui. Prosa nossa em `.md` não chega a ninguém — e documentar um defeito
	## exige CITÁ-LO, então o `STATUS.md` de 26/10 tem três linhas quebradas de
	## propósito. O ida-e-volta é a definição certa do defeito e por isso mesmo
	## não distingue citação de ocorrência: não tem como, e fazê-lo adivinhar
	## intenção pioraria uma regra boa.
	const EXTENSOES := ["gd", "tres", "tscn", "json"]
	var saida: Array[String] = []
	var dir := DirAccess.open(pasta)
	if dir == null:
		return saida
	for arquivo: String in dir.get_files():
		if EXTENSOES.has(arquivo.get_extension().to_lower()):
			saida.append(pasta.path_join(arquivo))
	for sub: String in dir.get_directories():
		## `.godot` é cache do motor e `.git` não é nosso texto.
		if sub.begins_with("."):
			continue
		saida.append_array(_varrer_texto(pasta.path_join(sub)))
	return saida



## AS VESTES FECHAM O ORCAMENTO DO GRAU, como as armas — e ate hoje ninguem
## conferia. O `_teste_orcamento_das_armas` da TacticsTests percorre
## `Armory.ids()`, que itera **so o CATALOGO**: as dez `VESTES` ficavam de fora.
## Medidas em 10/11: as dez fechavam exatamente. O dado estava certo e
## desguardado, que e o estado em que a proxima peca torta entra calada.
func _teste_orcamento_das_vestes() -> void:
	print("
[toda veste fecha o orcamento do grau dela]")
	var fora: Array[String] = []
	var contadas := 0
	for id: Variant in Armory.VESTES.keys():
		var i := String(id)
		contadas += 1
		if Armory.pontos(i) != Armory.orcamento(i):
			fora.append("%s (%d de %d)" % [i, Armory.pontos(i), Armory.orcamento(i)])
	_ok(fora.is_empty(), "toda veste vale o que o grau dela permite%s" % (
		"" if fora.is_empty() else " — fora: " + ", ".join(fora)))
	## Guarda de vacuidade: se `VESTES` mudar de nome ou esvaziar, a linha de
	## cima passa sem ter olhado nada.
	_ok(contadas >= 10, "e conferiu as dez de verdade (%d)" % contadas)


## NINGUEM E OUTRA PESSOA MENOS ALGUMA COISA.
##
## O bestiario tem `PROMESSAS` por papel e testes que as cobram. Os dezesseis
## herois tem papel ESCRITO em `BuildLibrary` e, ate hoje, **nada media** se a
## ficha entrega — nome da regra nao e a regra.
##
## A pergunta que esta cobranca faz nao inventa regua: e sobre os proprios
## dados. Se uma pessoa e pior-ou-igual em TODOS os oito multiplicadores e pior
## em algum, ela e a outra menos alguma coisa — a nao ser que a ANCORA compense.
##
## Medido em 10/11: o Lucca e dominado pelo Bill (igual em seis, pior em `mdf`
## 1,15 contra 1,25 e em `agi` 0,85 contra 0,95). **Nao e defeito**, porque a
## ancora `raiz` da alcance 2 contra o 1 da `vigilia`. Mas essa compensacao nao
## estava escrita em lugar nenhum que reprovasse: mexer na ancora deixaria o
## Lucca estritamente pior sem nada acender.
func _teste_ninguem_e_outra_pessoa_menos_alguma_coisa() -> void:
	print("
[ninguem e outra pessoa menos alguma coisa]")
	var atribs: Array[String] = ["mhp", "mmp", "atk", "def", "mat", "mdf", "agi", "luk"]
	var nomes: Array[String] = []
	for n: Variant in Identidades.PERFIL.keys():
		nomes.append(String(n))
	var sem_saida: Array[String] = []
	var compensados: Array[String] = []
	for a: String in nomes:
		for c: String in nomes:
			if a == c:
				continue
			var pa: Dictionary = Identidades.PERFIL[a]
			var pc: Dictionary = Identidades.PERFIL[c]
			var pior_ou_igual := true
			var pior_em_algum := false
			for k: String in atribs:
				var va := float(pa.get(k, 0.0))
				var vc := float(pc.get(k, 0.0))
				if va > vc:
					pior_ou_igual = false
					break
				if va < vc:
					pior_em_algum = true
			if not pior_ou_igual or not pior_em_algum:
				continue
			var anc_a := Identidades.ancora(a)
			var anc_c := Identidades.ancora(c)
			var ba: Dictionary = BuildLibrary.BUILDS.get(anc_a, {})
			var bc: Dictionary = BuildLibrary.BUILDS.get(anc_c, {})
			var mais_alcance := int(ba.get("alcance", 0)) > int(bc.get("alcance", 0))
			var mais_mobil := int(ba.get("mobilidade", 0)) > int(bc.get("mobilidade", 0))
			if mais_alcance or mais_mobil:
				compensados.append("%s<%s, e a ancora %s compensa" % [a, c, anc_a])
			else:
				sem_saida.append("%s e %s menos alguma coisa, e a ancora nao devolve nada" % [a, c])
	_ok(sem_saida.is_empty(),
		"nenhuma ficha e outra ficha menos alguma coisa (%d dominacoes, todas compensadas%s)%s" % [
			compensados.size(), "" if compensados.is_empty() else ": " + ", ".join(compensados),
			"" if sem_saida.is_empty() else " — SEM SAIDA: " + ", ".join(sem_saida)])
	## Guarda de vacuidade: dezesseis pessoas, ou a linha de cima nao olhou o elenco.
	_ok(nomes.size() >= 16, "e olhou o elenco inteiro (%d pessoas)" % nomes.size())



## NENHUMA ANCORA E OUTRA ANCORA MENOS ALGUMA COISA.
##
## Irma da cobranca das pessoas, no eixo da HABILIDADE. Duas habilidades de
## ancora so se comparam quando tem a MESMA forma e o MESMO alvo — comparar um
## golpe unico com uma area seria regua menor que a coisa medida.
##
## Medido em 11/11, e a primeira leitura estava ERRADA por um campo:
##   · `chamado_telurico` (raiz) parecia dominada por `lanca_de_cinzas` (cinza)
##     — menos poder, mais mp, menos alcance. **Nao esta:** a da raiz alcanca a
##     partir de **1** casa e a da cinza so a partir de **2**. `alcance_min`
##     menor e vantagem, e eu nao a tinha comparado;
##   · `baque_de_escudo` (baluarte) E dominada por `palma_ascendente` (punho):
##     **identicas em todos os campos** — elemento, custo 5, recarga 1, alcance
##     1-1, forma, alvo, tipo — menos o poder, 1,25 contra 1,30.
##
## A compensacao da segunda existe e vive FORA da habilidade: o baluarte tem
## mhp 1,35 e def 1,35 contra 1,05 e 0,95 do punho. Paga-se o golpe mais fraco
## com couro mais grosso. Esta linha exige que esse pagamento EXISTA — se
## alguem baixar a guarda do baluarte, a habilidade fica pior de graca e acende.
func _teste_nenhuma_ancora_e_outra_menos_alguma_coisa() -> void:
	print("
[nenhuma ancora e outra ancora menos alguma coisa]")
	var atribs: Array[String] = ["mhp", "mmp", "atk", "def", "mat", "mdf", "agi", "luk"]
	var ids: Array[String] = []
	for k: Variant in BuildLibrary.BUILDS.keys():
		ids.append(String(k))
	var sem_saida: Array[String] = []
	var pagas: Array[String] = []
	for a: String in ids:
		for c: String in ids:
			if a == c:
				continue
			var ba: Dictionary = BuildLibrary.BUILDS[a]
			var bc: Dictionary = BuildLibrary.BUILDS[c]
			var ha: Dictionary = ba.get("habilidade", {})
			var hc: Dictionary = bc.get("habilidade", {})
			if ha.is_empty() or hc.is_empty():
				continue
			## So se comparam golpes da mesma forma e do mesmo alvo.
			if String(ha.get("forma", "")) != String(hc.get("forma", "")):
				continue
			if String(ha.get("alvo", "")) != String(hc.get("alvo", "")):
				continue
			var pior := (float(hc.get("poder", 0.0)) >= float(ha.get("poder", 0.0))
				and float(hc.get("custo_mp", 0.0)) <= float(ha.get("custo_mp", 0.0))
				and int(hc.get("recarga", 0)) <= int(ha.get("recarga", 0))
				and int(hc.get("alcance_max", 0)) >= int(ha.get("alcance_max", 0))
				and int(hc.get("alcance_min", 99)) <= int(ha.get("alcance_min", 99))
				and int(hc.get("tamanho", 0)) >= int(ha.get("tamanho", 0)))
			var estrito := (float(hc.get("poder", 0.0)) > float(ha.get("poder", 0.0))
				or float(hc.get("custo_mp", 0.0)) < float(ha.get("custo_mp", 0.0))
				or int(hc.get("recarga", 0)) < int(ha.get("recarga", 0))
				or int(hc.get("alcance_max", 0)) > int(ha.get("alcance_max", 0))
				or int(hc.get("alcance_min", 99)) < int(ha.get("alcance_min", 99))
				or int(hc.get("tamanho", 0)) > int(ha.get("tamanho", 0)))
			if not pior or not estrito:
				continue
			## Golpe dominado. So passa se a FICHA pagar: algum multiplicador
			## da build dominada tem de ser estritamente maior.
			var paga := false
			for k: String in atribs:
				if float(ba.get(k, 0.0)) > float(bc.get(k, 0.0)):
					paga = true
					break
			if paga:
				pagas.append("%s<%s, e a ficha do %s paga" % [a, c, a])
			else:
				sem_saida.append("%s e %s menos alguma coisa, e a ficha nao paga nada" % [a, c])
	_ok(sem_saida.is_empty(),
		"nenhum golpe de ancora e outro menos alguma coisa de graca (%d dominados, todos pagos%s)%s" % [
			pagas.size(), "" if pagas.is_empty() else ": " + ", ".join(pagas),
			"" if sem_saida.is_empty() else " — SEM SAIDA: " + ", ".join(sem_saida)])
	## Guarda de vacuidade: oito ancoras, ou a linha de cima nao comparou nada.
	_ok(ids.size() >= 8, "e comparou as oito ancoras (%d)" % ids.size())
