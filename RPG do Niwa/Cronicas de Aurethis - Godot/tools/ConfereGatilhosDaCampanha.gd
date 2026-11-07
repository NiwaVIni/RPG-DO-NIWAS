extends SceneTree

## Confere o DISPARO das cenas da campanha, sem abrir o jogo.
##
## Roda com:
##     godot --headless --path . --script res://tools/ConfereGatilhosDaCampanha.gd
##
## Sai com 0 quando tudo passa e 1 quando nao. NAO e teste da suite: fica aqui
## porque e conferencia de mao, como os outros `Confere*` desta pasta, e porque
## a pergunta que ele responde nao se responde lendo — "esta cena abre neste
## estado?" e um caminho com tres condicoes, e ler as tres da a resposta que a
## gente espera, nao a que o codigo da.
##
## As seis conferencias, e o que cada uma pegaria:
##   1. lugar inexistente num dos oito ids (id trocado a mao);
##   2. cena abrindo em lugar que nao e de capitulo;
##   3. cena repetindo na segunda chegada ao mesmo lugar;
##   4. ordem furada — com save zerado so o capitulo I pode abrir. Se a trava
##      de ordem morrer, este numero vira 8, e e ele que separa as duas coisas;
##   5. ida e volta pelo save (grava 8, le 8);
##   6. save de antes da campanha abre com zero cena vista.

func _init() -> void:
	var erros := 0

	## 1. Os oito lugares existem?
	for cap: Variant in Campanha.CAPITULOS:
		var lugar := String(GatilhosDaCampanha.LUGAR_DO_CAPITULO.get(cap, ""))
		if lugar.is_empty():
			print("SEM LUGAR: ", cap); erros += 1
		elif not Vilas.existe(lugar):
			print("LUGAR INEXISTENTE: ", cap, " -> ", lugar); erros += 1
	print("lugares conferidos: ", GatilhosDaCampanha.LUGAR_DO_CAPITULO.size())

	## 2. Lugar que nao e de capitulo nao dispara nada.
	var c := Campanha.new()
	for qual: String in ["selane_docas", "ravena_praca", "cidadela_cinza"]:
		if GatilhosDaCampanha.cena_de_chegada(qual, c) != "":
			print("DISPAROU EM LUGAR SEM CAPITULO: ", qual); erros += 1

	## 3. Na ordem: cada chegada toca uma vez, e so depois a seguinte abre.
	var tocadas: Array[String] = []
	for cap2: Variant in Campanha.CAPITULOS:
		var lugar2 := String(GatilhosDaCampanha.LUGAR_DO_CAPITULO[cap2])
		var cena := GatilhosDaCampanha.cena_de_chegada(lugar2, c)
		if cena.is_empty():
			print("NADA DEVIDO EM ", lugar2, " (capitulo ", cap2, ")"); erros += 1
			continue
		tocadas.append(cena)
		c.ver_cena(cena)
		## Chegar de novo no mesmo lugar nao repete.
		if GatilhosDaCampanha.cena_de_chegada(lugar2, c) != "":
			print("REPETIU: ", cena); erros += 1
	print("cenas tocadas na ordem: ", tocadas.size())

	## 4. Fora de ordem: num estado zerado, so o capitulo I abre.
	var z := Campanha.new()
	var abrem := 0
	for cap3: Variant in Campanha.CAPITULOS:
		if GatilhosDaCampanha.cena_de_chegada(
				String(GatilhosDaCampanha.LUGAR_DO_CAPITULO[cap3]), z) != "":
			abrem += 1
	print("com save zerado, cenas que abrem: ", abrem, " (esperado 1)")
	if abrem != 1:
		erros += 1

	## 5. O save guarda e devolve.
	var d := c.para_dicionario()
	var volta := Campanha.de_dicionario(d)
	print("cenas vistas gravadas/lidas: ", c.cenas_vistas.size(), "/", volta.cenas_vistas.size())
	if volta.cenas_vistas.size() != c.cenas_vistas.size():
		erros += 1

	## 6. Save de antes da campanha abre sem cena vista.
	var antigo := Campanha.de_dicionario(null)
	print("save antigo: cenas vistas = ", antigo.cenas_vistas.size(), " (esperado 0)")
	if antigo.cenas_vistas.size() != 0:
		erros += 1

	## --- Missoes secundarias ---

	## 7. Os cinco lugares de missao existem, e toda missao tem cena de inicio
	##    e uma conclusao para cada escolha.
	for mi: Variant in Campanha.MISSOES:
		var m := String(mi)
		var onde := String(GatilhosDaCampanha.LUGAR_DA_MISSAO.get(m, ""))
		if onde.is_empty() or not Vilas.existe(onde):
			print("LUGAR DE MISSAO INVALIDO: ", m, " -> ", onde); erros += 1
		if FalasDaCampanha.cena_de_inicio(m).is_empty():
			print("MISSAO SEM CENA DE INICIO: ", m); erros += 1
		var opcoes: Array = Campanha.ESCOLHAS_DA_MISSAO.get(m, [])
		if opcoes.size() != 2:
			print("MISSAO SEM AS DUAS ESCOLHAS: ", m); erros += 1
		## QUATRO das cinco fecham com uma fala. A `sq05_carta` NAO fecha, e
		## isso e a fonte e nao um buraco: o pacote da a ela uma conversa de
		## entrada e uma consequencia no EPILOGO ("se guardada, o epilogo da
		## Porta Aberta confirma que a letra e de Ronin"), e nenhuma fala de
		## conclusao. A primeira versao desta conferencia cobrava conclusao das
		## cinco e reprovou a sq05 — a cobranca e que estava errada, nao o
		## conteudo. Esta versao cobra os dois lados, para continuar reprovando
		## se alguem apagar uma conclusao que existe.
		var fecha_com_fala := m != "sq05_carta"
		for e: Variant in opcoes:
			var tem := not FalasDaCampanha.cena_de_fim(m, String(e)).is_empty()
			if tem != fecha_com_fala:
				print("CONCLUSAO FORA DO ESPERADO: ", m, " / ", e,
					" (tem=", tem, ", esperado=", fecha_com_fala, ")")
				erros += 1
	print("missoes conferidas: ", Campanha.MISSOES.size())

	## 7b. A sq05 fecha no epilogo, e so com a carta guardada E a Porta Aberta.
	##     As tres condicoes sao cobradas, porque e a combinacao que importa.
	if FalasDaCampanha.epilogo_da_carta(
			Campanha.FINAL_PORTA_ABERTA, "guardar") != "sq05_carta_epilogo_guardada":
		print("A CARTA GUARDADA NAO APARECE NA PORTA ABERTA"); erros += 1
	if FalasDaCampanha.epilogo_da_carta(
			Campanha.FINAL_PORTA_ABERTA, "destruir") != "":
		print("A CARTA DESTRUIDA APARECEU MESMO ASSIM"); erros += 1
	if FalasDaCampanha.epilogo_da_carta(
			Campanha.FINAL_MAPA_RASGADO, "guardar") != "":
		print("A CARTA APARECEU NUM FINAL QUE NAO E A PORTA ABERTA"); erros += 1

	## 8. As duas conclusoes da sq02 e da sq03 sao DIFERENTES. E o que separa
	##    "a escolha muda a fala" de "a escolha e enfeite": se a `cena_de_fim`
	##    caisse sempre na comum, estas quatro viravam duas.
	for par: Array in [["sq02_mapa", "ambas", "conhecida"],
			["sq03_pomar", "plantar", "consumir"]]:
		if FalasDaCampanha.cena_de_fim(par[0], par[1]) == 				FalasDaCampanha.cena_de_fim(par[0], par[2]):
			print("AS DUAS ESCOLHAS DAO A MESMA FALA: ", par[0]); erros += 1

	## 9. Escolha invalida nao fecha missao.
	var q := Campanha.new()
	q.abrir_missao("sq03_pomar")
	if q.fechar_missao("sq03_pomar", "guardar"):
		print("FECHOU COM ESCOLHA DE OUTRA MISSAO"); erros += 1
	if not q.fechar_missao("sq03_pomar", "plantar"):
		print("NAO FECHOU COM ESCOLHA VALIDA"); erros += 1
	print("missao fechada com escolha: ", q.escolha_da_missao("sq03_pomar"))
	if q.escolha_da_missao("sq03_pomar") != "plantar":
		erros += 1

	## 10. A escolha sobrevive ao save.
	var qv := Campanha.de_dicionario(q.para_dicionario())
	if qv.escolha_da_missao("sq03_pomar") != "plantar" 			or qv.estado_da_missao("sq03_pomar") != Campanha.MISSAO_FECHADA:
		print("A ESCOLHA NAO SOBREVIVEU AO SAVE"); erros += 1

	## 11. Missao fechada com escolha que nao existe mais volta ABERTA.
	var torto := q.para_dicionario()
	(torto["missoes"] as Dictionary)["sq03_pomar"] = {
		"estado": "fechada", "escolha": "escolha_que_sumiu"}
	var recuperado := Campanha.de_dicionario(torto)
	print("escolha extinta -> estado: ", recuperado.estado_da_missao("sq03_pomar"),
		" (esperado aberta)")
	if recuperado.estado_da_missao("sq03_pomar") != Campanha.MISSAO_ABERTA:
		erros += 1

	## 12. No lugar que tem capitulo E missao, o capitulo vem primeiro, e a
	##     missao so aparece depois. Este e o unico lugar onde a ORDEM das duas
	##     perguntas e visivel.
	var dupla := Campanha.new()
	var passo := "marcos_posto"
	if GatilhosDaCampanha.missao_de_chegada(passo, dupla) == "":
		print("A MISSAO DO PASSO NUNCA APARECE"); erros += 1
	var cap_primeiro := GatilhosDaCampanha.cena_de_chegada(passo, dupla)
	print("primeira chegada ao Passo: ", cap_primeiro, " (esperado m01_cartografo)")
	if cap_primeiro != "m01_cartografo":
		erros += 1
	dupla.ver_cena(cap_primeiro)
	if GatilhosDaCampanha.cena_de_chegada(passo, dupla) != "":
		print("O CAPITULO REPETIU NA SEGUNDA CHEGADA"); erros += 1
	var m2 := GatilhosDaCampanha.missao_de_chegada(passo, dupla)
	print("segunda chegada ao Passo: ", m2, " (esperado sq02_mapa)")
	if m2 != "sq02_mapa":
		erros += 1
	dupla.abrir_missao(m2)
	if GatilhosDaCampanha.missao_de_chegada(passo, dupla) != "":
		print("A MISSAO FOI OFERECIDA DUAS VEZES"); erros += 1

	## --- O prologo ---

	## 13. As duas conversas da abertura existem e nao estao vazias. Tela preta
	##     com conversa vazia e um jogo que nao arranca, e a `TelaDeAbertura`
	##     recusa abrir nesse caso — entao o defeito apareceria como o prologo
	##     simplesmente nao acontecer.
	for cena_pro: String in [FalasDaCampanha.CENA_DA_ABERTURA,
			FalasDaCampanha.CENA_DAS_DOCAS]:
		if FalasDaCampanha.conversa(cena_pro).is_empty():
			print("CENA DE PROLOGO VAZIA: ", cena_pro); erros += 1
	print("falas do prologo: ",
		FalasDaCampanha.conversa(FalasDaCampanha.CENA_DA_ABERTURA).size(), " + ",
		FalasDaCampanha.conversa(FalasDaCampanha.CENA_DAS_DOCAS).size())

	## 14. A ORDEM DO PORTO, em tres degraus. E o unico lugar do jogo onde tres
	##     coisas diferentes disputam a mesma chegada, e a ordem e conteudo:
	##     sem ela o jogador conhece a missao da carta antes de saber que uma
	##     carta chegou.
	var porto := Campanha.new()
	if GatilhosDaCampanha.cena_de_chegada("selane_docas", porto) != "":
		print("AS DOCAS TOCARAM ANTES DA ABERTURA"); erros += 1
	porto.abertura_vista = true
	var d1 := GatilhosDaCampanha.cena_de_chegada("selane_docas", porto)
	print("porto, 1a chegada: ", d1, " (esperado cin01_docas)")
	if d1 != FalasDaCampanha.CENA_DAS_DOCAS:
		erros += 1
	porto.ver_cena(d1)
	if GatilhosDaCampanha.cena_de_chegada("selane_docas", porto) != "":
		print("AS DOCAS REPETIRAM"); erros += 1
	var d2 := GatilhosDaCampanha.missao_de_chegada("selane_docas", porto)
	print("porto, 2a chegada: ", d2, " (esperado sq05_carta)")
	if d2 != "sq05_carta":
		erros += 1

	## 15. A abertura marcada sobrevive ao save, e um save sem ela abre com a
	##     campanha NAO comecada.
	if not Campanha.de_dicionario(porto.para_dicionario()).comecou():
		print("A ABERTURA VISTA NAO SOBREVIVEU AO SAVE"); erros += 1
	if Campanha.de_dicionario(null).comecou():
		print("SAVE ANTIGO ABRIU COM A CAMPANHA JA COMECADA"); erros += 1

	## --- O save de verdade, e nao so a Campanha sozinha ---
	##
	## As conferencias 5 e 6 testam `Campanha.de_dicionario` DIRETO. Isso nao
	## cobre o lugar onde o save e realmente lido: `PartyLoadout.carregar`, que
	## faz `dados.get("campanha", null)`. Trocar esse `null` por um default
	## alegre passaria calado por tudo o que esta acima — achado do GIRD, e ele
	## tem razao: caminho de primeira vez sem guarda e onde o defeito mora.
	##
	## Escreve num arquivo DESCARTAVEL. Nunca no save do jogador.
	PartyLoadout.caminho_ativo = "user://confere_campanha_tmp.json"
	if FileAccess.file_exists(PartyLoadout.caminho_ativo):
		DirAccess.remove_absolute(PartyLoadout.caminho_ativo)

	## 16. Ida e volta pelo arquivo: cena vista e missao fechada com escolha
	##     sobrevivem a gravar e carregar.
	var l := PartyLoadout.sugestao()
	l.campanha.abertura_vista = true
	l.campanha.ver_cena("cin01_docas")
	l.campanha.abrir_missao("sq03_pomar")
	l.campanha.fechar_missao("sq03_pomar", "plantar")
	l.salvar()
	var lido := PartyLoadout.carregar()
	var ok_cena := lido.campanha != null and lido.campanha.cena_vista("cin01_docas")
	var ok_missao := lido.campanha != null 		and lido.campanha.escolha_da_missao("sq03_pomar") == "plantar"
	print("pelo arquivo: cena vista = ", ok_cena, ", escolha = ", ok_missao)
	if not ok_cena or not ok_missao:
		erros += 1

	## 17. Save SEM a chave `campanha` abre com a campanha nao comecada. E o
	##     requisito do pacote, e ate hoje so existia como comentario.
	var cru: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(PartyLoadout.caminho_ativo))
	cru.erase("campanha")
	var fa := FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.WRITE)
	fa.store_string(JSON.stringify(cru))
	fa.close()
	var velho := PartyLoadout.carregar()
	var comecou := velho.campanha != null and velho.campanha.comecou()
	print("save sem a chave campanha: comecou = ", comecou, " (esperado false)")
	if velho.campanha == null or comecou:
		erros += 1
	DirAccess.remove_absolute(PartyLoadout.caminho_ativo)

	## 18. As reacoes de vila: todo morador citado existe, e as tres que devem
	##     tocar hoje tocam.
	for dito: Variant in FalasDaCampanha.REACOES.keys():
		## VARRE `Vilas.VILAS` INTEIRO, e nao `Vilas.ordem()`.
		##
		## A primeira versao usava `ordem()`, que lista so os povoados de fora,
		## e acusou `corvan_mae` e `kernvalt_fortaleza_dono` como inexistentes.
		## Os dois existem — moram DENTRO, na casa do Corvan e no salao da
		## fortaleza. A regua era menor que a coisa medida, e o sintoma foi o
		## pior possivel: a cobranca disse "nao existe" sobre quem existe.
		var achou := false
		for lugar: Variant in Vilas.VILAS.keys():
			if not Vilas.npc_por_id(String(lugar), String(dito)).is_empty():
				achou = true
				break
		if not achou:
			print("REACAO PARA MORADOR QUE NAO EXISTE: ", dito); erros += 1
	var c3 := Campanha.new()
	c3.abertura_vista = true
	c3.ver_cena("cin01_docas")
	var tocam := 0
	for dito2: Variant in FalasDaCampanha.REACOES.keys():
		if not FalasDaCampanha.reacao(String(dito2), c3).is_empty():
			tocam += 1
	print("reacoes: ", FalasDaCampanha.REACOES.size(), " escritas, ", tocam,
		" tocando so com a cena das docas (esperado 1)")
	if tocam != 1:
		erros += 1
	## Sem campanha nenhuma, NINGUEM reage - e o que garante que a fala de
	## sempre continua a ser a fala de sempre.
	for dito3: Variant in FalasDaCampanha.REACOES.keys():
		if not FalasDaCampanha.reacao(String(dito3), null).is_empty():
			print("REAGIU SEM CAMPANHA: ", dito3); erros += 1

	## --- O laco inteiro de uma missao, que e o que a demo mostra ---

	## 19. Toda missao tem dono que existe, pergunta e DUAS opcoes cujos ids
	##     batem com os do save. Id de opcao que nao bate deixaria o painel
	##     mostrar a escolha e a `fechar_missao` recusa-la depois - escolha que
	##     o jogador faz e o jogo ignora.
	for mqz: Variant in Campanha.MISSOES:
		var mz := String(mqz)
		var dono := String(GatilhosDaCampanha.DONO_DA_MISSAO.get(mz, ""))
		var tem_dono := false
		for lugar2: Variant in Vilas.VILAS.keys():
			if not Vilas.npc_por_id(String(lugar2), dono).is_empty():
				tem_dono = true
				break
		if not tem_dono:
			print("DONO DE MISSAO NAO EXISTE: ", mz, " -> ", dono); erros += 1
		if FalasDaCampanha.pergunta_da_missao(mz).is_empty():
			print("MISSAO SEM PERGUNTA: ", mz); erros += 1
		var ops := FalasDaCampanha.opcoes_da_missao(mz)
		if ops.size() != 2:
			print("MISSAO SEM DUAS OPCOES NA TELA: ", mz); erros += 1
			continue
		for o: Variant in ops:
			var oid := String((o as Dictionary)["id"])
			if not (Campanha.ESCOLHAS_DA_MISSAO[mz] as Array).has(oid):
				print("OPCAO QUE O SAVE NAO ACEITA: ", mz, " / ", oid); erros += 1
			if String((o as Dictionary)["texto"]).is_empty():
				print("OPCAO SEM TEXTO: ", mz, " / ", oid); erros += 1

	## 20. O LACO COMPLETO da sq03, degrau a degrau. E o caminho que a demo
	##     percorre, e cada degrau so pode acontecer depois do anterior.
	var c4 := Campanha.new()
	var dono3 := String(GatilhosDaCampanha.DONO_DA_MISSAO["sq03_pomar"])
	if GatilhosDaCampanha.missao_a_fechar(dono3, c4) != "":
		print("OFERECEU FECHAR MISSAO QUE NINGUEM ENCONTROU"); erros += 1
	c4.abrir_missao("sq03_pomar")
	if GatilhosDaCampanha.missao_a_fechar(dono3, c4) != "sq03_pomar":
		print("A MISSAO ABERTA NAO APARECE PARA FECHAR"); erros += 1
	if not c4.fechar_missao("sq03_pomar", "plantar"):
		print("NAO FECHOU"); erros += 1
	if GatilhosDaCampanha.missao_a_fechar(dono3, c4) != "":
		print("OFERECEU FECHAR DE NOVO DEPOIS DE FECHADA"); erros += 1
	var fim3 := FalasDaCampanha.cena_de_fim("sq03_pomar", "plantar")
	print("sq03 fechada em plantar -> conclusao: ", fim3)
	if fim3 != "sq03_pomar_fim_plantar":
		erros += 1
	## E a reacao do Herborista, que esperava a missao, acende agora.
	c4.ver_cena(fim3)
	if FalasDaCampanha.reacao("pomar_alto_2", c4).is_empty():
		print("A REACAO DO HERBORISTA NAO ACENDEU COM A MISSAO FECHADA"); erros += 1
	else:
		print("e a reacao do morador acende: ok")

	print("ERROS: ", erros)
	quit(1 if erros > 0 else 0)
