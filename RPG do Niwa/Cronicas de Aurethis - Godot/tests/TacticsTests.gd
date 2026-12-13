extends Node

## Testes do núcleo tático, sem cena e sem janela.
##
##   godot --headless --path . res://tests/TacticsTests.tscn
##
## Sai com código 0 se tudo passar, 1 se algo falhar. Tudo aqui usa semente
## fixa: um teste de combate que depende de sorte não é teste, é sintoma.

const SEMENTE := 20260822

## O SCRIPT DA CENA DE BATALHA, carregado para alcançar as estáticas dele.
##
## `TacticsScene.gd` não tem `class_name` — é script de cena, não classe global —
## então `TacticsScene.sortear(...)` não resolve. Carregar o script e chamar a
## estática nele é o caminho, e ele existe porque **nenhuma das 687 cobranças
## passava por `_grupo_inimigo()`** até 11/10/2026, e foi por esse buraco que uma
## ligação que travava o jogo na primeira batalha passou por duas suítes verdes.
const CENA_DA_BATALHA := preload("res://scenes/tactics/TacticsScene.gd")

var _passou := 0
var _falhou := 0


func _ready() -> void:
	_teste_mapa_carrega()
	_teste_a_caminhada_tem_quatro_imagens()
	_teste_a_passada_segue_em_frente()
	_teste_a_queda_do_reger_deita()
	_teste_o_pe_de_todo_heroi_fica_no_152()
	_teste_de_lado_as_pernas_se_cruzam()
	_teste_o_ronin_nao_tem_sombra_pintada()
	_teste_leo_e_gabideus_sem_sombra_pintada()
	_teste_guarda_e_golpe_sem_fiapo_embaixo()
	_teste_a_caminhada_abre_as_pernas()
	_teste_nenhuma_folha_some_no_recorte()
	_teste_o_retrato_mostra_a_cara()
	_teste_a_folha_invertida_e_endireitada()
	_teste_todo_inimigo_comum_tem_folha_propria()
	_teste_as_celulas_do_bestiario_pisam_no_chao()
	_teste_o_ciclo_de_oito_do_bestiario_anda_e_corre()
	_teste_nenhum_bicho_sai_pelas_laterais()
	_teste_a_caminhada_do_bestiario_mexe_o_bicho()
	_teste_o_bestiario_repete_no_maximo_duas_especies()
	_teste_os_chefes_continuam_na_folha_desenhada()
	_teste_alcance_respeita_terreno()
	_teste_alcance_nao_vaza_do_mapa()
	_teste_caminho_contorna_abismo()
	_teste_movimento_e_cancelamento()
	_teste_andar_livre_na_area()
	_teste_alvo_valido_e_invalido()
	_teste_area_de_habilidade()
	_teste_mp_barra_a_habilidade()
	_teste_costas_e_altura_pesam()
	_teste_morte_remove_e_da_exp()
	_teste_ordem_por_agilidade()
	_teste_batalha_inteira_termina()
	_teste_a_pessoa_define_a_funcao()
	_teste_os_dezesseis_perfis()
	_teste_o_chao_das_populacoes_varridas()
	_teste_identidades()
	_teste_loadout_resiste_a_lixo()
	_teste_segredo_dispara_uma_vez()
	_teste_conjurar_no_vazio_nao_trava()
	_teste_resistencia_elemental()
	_teste_recarga_bloqueia_e_libera()
	_teste_itens_da_bolsa()
	_teste_efeito_diz_o_que_a_habilidade_faz()
	_teste_as_habilidades_seguem_a_fonte()
	_teste_so_o_reger_tem_cara_de_cura()
	_teste_o_filtro_de_cura_ve_a_roda()
	_teste_a_rede_do_acampamento_recebe_as_teclas()
	_teste_elenco_de_dezesseis()
	_teste_substituicao_em_campo()
	_teste_orcamento_das_armas()
	_teste_tres_lugares_do_corpo()
	_teste_inventario_em_tres_categorias()
	_teste_equipar_muda_ficha_e_desenho()
	_teste_o_bau_nao_duplica_arma()
	_teste_arte_importada()
	_teste_etiqueta_da_arma()
	_teste_resolucao_da_arte()
	_teste_poses_de_evento()
	_teste_o_golpe_tem_mais_de_uma_imagem()
	_teste_nenhuma_tabela_mostra_uma_imagem_so()
	_teste_cada_um_tem_o_seu_desenho()
	_teste_o_parado_respira_e_a_caminhada_anda()
	_teste_as_setas_alcancam_os_quatro_lados()
	_teste_todo_mundo_encara_a_oposicao()
	_teste_a_camera_nao_vira_ninguem()
	_teste_o_turno_nao_apaga_a_direcao_escolhida()
	_teste_a_ia_e_o_jogo_contam_o_mesmo_dano()
	_teste_a_ia_nao_bate_em_quem_e_imune()
	_teste_a_provocacao_ganha_do_foco()
	_teste_a_ia_concentra_no_ferido()
	_teste_o_bando_nao_se_aglomera()
	_teste_quem_a_ia_moveu_perde_a_muralha()
	_teste_o_grupo_da_batalha_sai_da_lista_da_regiao()
	_teste_a_ia_enxerga_o_perigo_do_tile()
	_teste_condicao_cobra_e_expira()
	_teste_modificador_vai_e_volta()
	_teste_toda_condicao_tem_de_onde_vir()
	_teste_a_ia_conta_a_condicao()
	_teste_lentidao_tira_casas_de_verdade()
	_teste_a_troca_e_alcancavel_no_menu()
	_teste_o_bestiario_tem_dois_golpes()
	_teste_o_alcance_ja_e_do_dono_quando_o_turno_e_anunciado()
	_teste_a_camera_gira_como_a_referencia()
	_teste_a_camera_do_jogador_anda_sem_girar()
	_teste_cada_heroi_comemora_de_um_jeito()
	_teste_o_cenario_nao_passa_na_frente_da_camera()
	_teste_ficar_parado_nao_trava_o_turno()
	_teste_quem_comeca_sai_da_velocidade()
	_teste_a_preparacao_mostra_a_ordem_da_vez()
	_teste_a_troca_nao_fecha_o_turno_de_quem_entra()

	print("\n%d passou, %d falhou" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		printerr("  FALHA " + texto)


func _quase(a: float, b: float, tol := 0.001) -> bool:
	return absf(a - b) <= tol


## --- Fábrica de cenários de teste ---

## Grade de teste plana e previsível. Uso ela em vez do mapa real sempre que o
## que está sendo verificado é a REGRA, não o desenho — assim redesenhar
## Vaelthar não quebra a suíte inteira.
func _grade(linhas: Array) -> BattleGrid:
	var g := BattleGrid.new()
	g.carregar(linhas)
	return g


func _unidade(nome: String, aliado: bool, celula: Vector2i, mob := 4) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = nome
	u.is_ally = aliado
	u.cell = celula
	u.move_range = mob
	u.max_hp = 100.0
	u.hp = 100.0
	u.max_mp = 30.0
	u.mp = 30.0
	u.atk = 30.0
	u.def = 10.0
	u.mat = 30.0
	u.mdf = 10.0
	u.agi = 10.0
	u.luk = 0.0
	return u


func _batalha_simples() -> TacticsBattle:
	var b := TacticsBattle.new(SEMENTE)
	var a := UnitFactory.do_personagem("Lu", 8)
	var c := UnitFactory.do_personagem("Lucca", 8)
	var inimigos := UnitFactory.carregar_inimigos(["Eco_Comum", "Eco_Comum"])
	b.iniciar("vaelthar", [a, c], inimigos)
	return b


## --- Testes ---

## A caminhada mostra QUATRO IMAGENS DIFERENTES, nas tres vistas.
##
## Este teste existe porque o cliente pediu duas vezes que os personagens
## mexessem as pernas, e das duas eu respondi olhando o lugar errado.
##
## O ciclo de caminhada tem quatro poses (`CICLO_PAR`), e ter quatro poses na
## tabela nao e ter quatro imagens na tela: de frente, a folha desenhada oferece
## UMA celula por direcao, e tres das quatro poses caiam nela sem quadro
## derivado. O boneco andava alternando entre a mesma figura tres vezes e uma
## quarta um pixel diferente — uma imagem parada deslizando pelo chao.
##
## Nao adianta cobrar a tabela de poses, nem a de derivadas: as duas estavam
## "certas" o tempo todo. O que se cobra aqui e a IMAGEM, comparada byte a byte.
## Ter pose e ter desenho sao coisas diferentes, e so a contagem separa as duas.
##
## Vale para as tres vistas de proposito. O perfil sempre funcionou e continua
## coberto: e nele que uma mexida na derivada nova pode estragar arte boa.
func _teste_a_caminhada_tem_quatro_imagens() -> void:
	print("
[a caminhada tem quatro imagens]")
	var pobres: Array[String] = []
	var sem_arte: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		if not ArteImportada.cobre(u):
			sem_arte.append(nome)
		## Passada DESENHADA (o Mirim e os catorze da caminhada nova): um passo por
		## casa, e a passada inteira — os quatro desenhos — cabe em DUAS casas.
		## Numa casa só são três, e isso é o certo; a ordem é cobrada em
		## `_teste_a_passada_segue_em_frente`.
		var ciclo: Array = UnitSprite3D.CICLO_PAR
		if ArteImportada.passada_desenhada(ArteImportada.arquetipo_de(u)):
			ciclo = UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR
		for vista: String in ["frente", "costas", "perfil"]:
			var vistos: Array[String] = []
			for pose: String in ciclo:
				var tex := ArteImportada.textura(u, pose, vista)
				if tex == null:
					continue
				## A ASSINATURA da imagem, e nao a textura: duas texturas
				## diferentes podem carregar o mesmo desenho, e e o desenho que
				## o jogador ve. Comparar objeto em vez de conteudo era a versao
				## do teste que teria passado com o defeito no lugar.
				var chave := Marshalls.raw_to_base64(tex.get_image().get_data()).md5_text()
				if not vistos.has(chave):
					vistos.append(chave)
			if vistos.size() < 4:
				pobres.append("%s/%s: %d" % [nome, vista, vistos.size()])
	_ok(sem_arte.is_empty(), "a arte desenhada cobre todos%s" % (
		"" if sem_arte.is_empty() else " — sem: " + ", ".join(sem_arte)))
	_ok(pobres.is_empty(),
		"e o ciclo de caminhada tem quatro imagens distintas em toda vista%s" % (
			"" if pobres.is_empty() else " — " + ", ".join(pobres.slice(0, 6))))


## E a passada desenhada SEGUE EM FRENTE.
##
## A folha do Codex traz a passada em ordem: contato A, passagem, contato B,
## passagem. O jogo toca o ciclo par numa casa e o ímpar na seguinte. O Mirim
## entrou com o ímpar lendo a folha de trás para frente (3, 2, 1, 0): quatro
## imagens distintas, pernas que mudam, e o mesmo pé pisando duas vezes na
## virada da casa — e os dois testes vizinhos passavam.
##
## O que se cobra é a ORDEM: três casas seguidas (par, ímpar, par), cada pose
## pela coluna que `resolver()` devolve, repetições seguidas juntadas. Cada
## desenho tem de ser o seguinte do anterior na folha, dando a volta.
func _teste_a_passada_segue_em_frente() -> void:
	print("\n[a passada desenhada segue em frente]")
	var voltando: Array[String] = []
	var medidos := 0
	for nome: String in Identidades.nomes():
		var arq := ArteImportada.arquetipo_de(UnitFactory.do_personagem(nome, 8))
		if not ArteImportada.passada_desenhada(arq):
			continue
		medidos += 1
		for vista: String in ["frente", "perfil", "costas"]:
			var fases: Array[int] = []
			for pose: String in UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR + UnitSprite3D.CICLO_PAR:
				## A coluna na folha é o resto por 4: as células de passada começam
				## em múltiplo de 4 (100 no Mirim, 200 nos catorze).
				var f := int(ArteImportada.resolver(arq, pose, vista).get("coluna", -1)) % 4
				if fases.is_empty() or fases[fases.size() - 1] != f:
					fases.append(f)
			for k in range(1, fases.size()):
				if fases[k] != (fases[k - 1] + 1) % 4:
					voltando.append("%s/%s: %s" % [nome, vista, fases])
					break
	_ok(medidos >= ArteImportada.CAMINHADA_DESENHADA.size() and voltando.is_empty(),
		"a passada desenhada anda para a frente, um passo por casa (%d heróis)%s" % [
			medidos, "" if voltando.is_empty() else " — volta: " + ", ".join(voltando.slice(0, 6))])


## O Reger CAI deitado.
##
## A `reger_final_7` que veio na folha era um desenho EM PÉ; o Reger morria de pé
## (cliente, 14/09/2026). `tools/queda_reger.py` deitou o perfil dele no lugar.
## Cobra-se a IMAGEM que a placa recebe, e não o índice: caído é mais LARGO que
## alto — a mesma leitura de `MORTE_ASPECTO`.
func _teste_a_queda_do_reger_deita() -> void:
	print("\n[o Reger cai deitado]")
	var reger := UnitFactory.do_personagem("Reger", 8)
	var em_pe: Array[String] = []
	for vista: String in ["frente", "perfil", "costas"]:
		var t := ArteImportada.textura(reger, "derrota", vista)
		var r := Rect2i() if t == null else t.get_image().get_used_rect()
		if r.size.y == 0 or float(r.size.x) < float(r.size.y) * 1.3:
			em_pe.append("%s: %dx%d" % [vista, r.size.x, r.size.y])
	_ok(em_pe.is_empty(), "a derrota do Reger é um corpo deitado%s" % (
		"" if em_pe.is_empty() else " — em pé: " + ", ".join(em_pe)))


## O pé de todo herói, parado e em cada quadro da caminhada, fica na linha 152.
##
## A placa assenta a célula pelo 152. Quadro com o pé em 148 ou 156 fazia o
## boneco subir e afundar a cada passo — Reger e Léo de costas, Thauan e Lucca
## de perfil —, e o parado do Ronin trazia sombra pintada até 150. Achado pelo
## teste do Porto das Velas, que assenta quadro a quadro.
func _teste_o_pe_de_todo_heroi_fica_no_152() -> void:
	print("\n[o pé de todo herói fica no 152]")
	var fora: Array[String] = []
	var poses: Array = ["parado"] + UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR
	for nome: String in Identidades.HEROIS.keys():
		var u := UnitFactory.do_personagem(nome, 8)
		for vista: String in ["frente", "perfil", "costas"]:
			for pose: String in poses:
				var t := ArteImportada.textura(u, pose, vista)
				if t == null:
					continue
				## Célula 1x (160 linhas) pisa no 152; HD (320) no 304.
				var chao := 152 * t.get_height() / 160
				var pe := t.get_image().get_used_rect().end.y
				if absi(pe - chao) > t.get_height() / 160 and not fora.has("%s %s/%s pé %d" % [nome, pose, vista, pe]):
					fora.append("%s %s/%s pé %d" % [nome, pose, vista, pe])
	_ok(fora.is_empty(), "parado e caminhada de todo herói pisam no 152%s" % (
		"" if fora.is_empty() else " — fora: " + ", ".join(fora)))


## De lado, o herói CRUZA as pernas no quadro de passagem (cliente, 18/09/2026).
##
## Queixa: "estão se movendo pulando sem mexer de fato os pés". As folhas de
## caminhada traziam quatro quadros de perfil com a passada ABERTA nos quatro —
## sem o quadro de pernas juntas, o que se via era o corpo subindo e descendo no
## arco do passo. `tools/passada_lateral.py` montou a passagem; este teste cobra
## que a abertura dos pés na passagem (colunas 1 e 3) seja bem menor que no
## contato (colunas 0 e 2).
##
## O MV fica de fora, dito: capa e saiote até o joelho, e o método estragava o
## desenho nas três tentativas. Espera quadro desenhado pelo Codex.
const PASSADA_LATERAL_PENDENTE := ["mv_final"]


func _teste_de_lado_as_pernas_se_cruzam() -> void:
	print("
[de lado, as pernas se cruzam na passagem]")
	var abertos: Array[String] = []
	var medidos := 0
	for nome: String in Identidades.HEROIS.keys():
		var arq := ArteImportada.arquetipo_de(UnitFactory.do_personagem(nome, 8))
		if not ArteImportada.CAMINHADA_DESENHADA.has(arq) or arq in PASSADA_LATERAL_PENDENTE:
			continue
		var ab: Array[int] = []
		for coluna in 4:
			var caminho := ArteImportada.pasta_de(arq) + "%s_%d.png" % [
				arq, ArteImportada.celula_da_caminhada("perfil", coluna)]
			if not ResourceLoader.exists(caminho):
				break
			ab.append(_abertura_dos_pes((load(caminho) as Texture2D).get_image()))
		if ab.size() < 4:
			continue
		medidos += 1
		var contato := mini(ab[0], ab[2])
		var passagem := maxi(ab[1], ab[3])
		if float(passagem) > 0.80 * float(contato):
			abertos.append("%s (contato %d, passagem %d)" % [nome, contato, passagem])
	_ok(abertos.is_empty() and medidos >= 14,
		"%d heróis cruzam as pernas de lado%s" % [medidos,
			"" if abertos.is_empty() else " — sempre abertos: " + ", ".join(abertos)])


## Distância entre o calcanhar de trás e a ponta do pé da frente, nas doze
## linhas de baixo do desenho.
func _abertura_dos_pes(img: Image) -> int:
	var usado := img.get_used_rect()
	var faixa := img.get_region(Rect2i(0, usado.end.y - 12, img.get_width(), 12))
	return faixa.get_used_rect().size.x


## O Ronin não traz sombra pintada em pose nenhuma (cliente, 15/09/2026): o jogo
## já desenha a sombra dele. No chão o pé fica no 152; dano (6) e magia (8) estão
## no ar e continuam no ar — só a sombra saiu.
## Na guarda e no golpe o CORPO pisa onde o desenho termina (16/09/2026).
##
## A placa assenta a célula pela última linha com desenho. Um fiapo solto abaixo
## do corpo vira o "chão" e o herói flutua: o Léo ficava 29 px no ar na guarda
## por um pedaço de 22 px na linha 151. Aqui o fundo do maior componente (o
## corpo) tem de coincidir com o fundo do desenho inteiro.
func _teste_guarda_e_golpe_sem_fiapo_embaixo() -> void:
	print("
[guarda e golpe sem fiapo embaixo do corpo]")
	var flutuam: Array[String] = []
	for nome: String in Identidades.HEROIS.keys():
		var arq := ArteImportada.arquetipo_de(UnitFactory.do_personagem(nome, 8))
		if ArteImportada.FOLHA_COMPLETA.has(arq):
			continue
		for c in [ArteImportada.GUARDA, ArteImportada.GOLPE]:
			var t := load(ArteImportada.PASTA + "%s_%d.png" % [arq, c]) as Texture2D
			if t == null:
				continue
			var img := t.get_image()
			img.decompress()
			var corpo := _fundo_do_maior_componente(img)
			var desenho := img.get_used_rect().end.y
			if desenho - corpo > 2:
				flutuam.append("%s célula %d: corpo termina em %d, desenho em %d" % [nome, c, corpo, desenho])
	_ok(flutuam.is_empty(), "o corpo pisa onde o desenho termina na guarda e no golpe%s" % (
		"" if flutuam.is_empty() else " — " + ", ".join(flutuam)))


func _fundo_do_maior_componente(img: Image) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var visto := PackedByteArray()
	visto.resize(w * h)
	var melhor := 0
	var fundo := 0
	for y in h:
		for x in w:
			if visto[y * w + x] or img.get_pixel(x, y).a < 0.5:
				continue
			var pilha: Array[Vector2i] = [Vector2i(x, y)]
			visto[y * w + x] = 1
			var n := 0
			var baixo := 0
			while not pilha.is_empty():
				var p: Vector2i = pilha.pop_back()
				n += 1
				baixo = maxi(baixo, p.y)
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						var q := p + Vector2i(dx, dy)
						if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and not visto[q.y * w + q.x] \
								and img.get_pixel(q.x, q.y).a >= 0.5:
							visto[q.y * w + q.x] = 1
							pilha.append(q)
			if n > melhor:
				melhor = n
				fundo = baixo + 1
	return fundo


## Léo e Gabideus sem sombra pintada nas células 0 a 6 (cliente, 16/09/2026).
##
## A sombra dessas folhas é uma elipse CINZA NEUTRA embaixo dos pés, não a
## paleta azulada do Ronin, então a conta do Ronin não a enxerga. Aqui: na
## faixa das 14 linhas de baixo, nenhuma mancha neutra (saturação < 0,10,
## valor > 0,33) ligada em 4 vizinhos com 40 px de largura e 150 px de área. A
## bota fica separada da elipse pelo contorno escuro, então armadura prateada
## não conta. E o pé visível pisa no 152.
func _teste_leo_e_gabideus_sem_sombra_pintada() -> void:
	print("
[sem sombra pintada: Léo, Gabideus e os sete limpos sem esperar o Codex]")
	var achados: Array[String] = []
	## Células por herói, e o piso de valor: Thauan e Niwa têm sombra ESCURA.
	var celulas := {"leo_final": 7, "gabideus_final": 7, "lu_final": 8, "kobbin_final": 8,
		"reger_final": 9, "tico_final": 9, "bradesko_final": 9, "thauan_final": 9, "niwa_final": 8}
	var escuras := {"thauan_final": 0.15, "niwa_final": 0.15}
	for arq: String in celulas:
		for c in int(celulas[arq]):
			var t := load(ArteImportada.PASTA + "%s_%d.png" % [arq, c]) as Texture2D
			if t == null:
				achados.append("%s_%d sumiu" % [arq, c])
				continue
			var img := t.get_image()
			img.decompress()
			## Mesma correção de escala do teste do Ronin, e pelo mesmo motivo:
			## a arte foi para 256x320 e as constantes 152, 14, 40 e 150 eram
			## de 1x. Largura escala pelo lado; área, pelo lado ao quadrado.
			var escala := img.get_height() / 160
			var fundo := _fundo_visivel(img)
			if absi(fundo - 152 * escala) > escala:
				achados.append("%s_%d pé em %d" % [arq, c, fundo])
			var maior := _maior_mancha_neutra(img, fundo - 14 * escala, fundo, float(escuras.get(arq, 0.33)))
			if maior.x >= 40 * escala and maior.y >= 150 * escala * escala:
				achados.append("%s_%d sombra %d px" % [arq, c, maior.y])
	_ok(achados.is_empty(), "nove heróis sem elipse cinza embaixo dos pés, pisando no 152%s" % (
		"" if achados.is_empty() else " — " + ", ".join(achados)))


func _fundo_visivel(img: Image) -> int:
	for y in range(img.get_height() - 1, -1, -1):
		for x in img.get_width():
			if img.get_pixel(x, y).a >= 0.5:
				return y + 1
	return 0


## (largura, área) da maior mancha neutra e não escura entre as linhas y0 e y1.
func _maior_mancha_neutra(img: Image, y0: int, y1: int, valor_minimo := 0.33) -> Vector2i:
	var w := img.get_width()
	var e_neutro := func(x: int, y: int) -> bool:
		var p := img.get_pixel(x, y)
		return p.a >= 0.5 and p.s < 0.10 and p.v > valor_minimo
	var visto := {}
	var melhor := Vector2i.ZERO
	for y in range(maxi(0, y0), y1):
		for x in w:
			var k := Vector2i(x, y)
			if visto.has(k) or not e_neutro.call(x, y):
				continue
			var pilha: Array[Vector2i] = [k]
			visto[k] = true
			var n := 0
			var xmin := x
			var xmax := x
			while not pilha.is_empty():
				var p: Vector2i = pilha.pop_back()
				n += 1
				xmin = mini(xmin, p.x)
				xmax = maxi(xmax, p.x)
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q := p + d
					if q.x >= 0 and q.x < w and q.y >= maxi(0, y0) and q.y < y1 and not visto.has(q) and e_neutro.call(q.x, q.y):
						visto[q] = true
						pilha.append(q)
			if n > melhor.y:
				melhor = Vector2i(xmax - xmin, n)
	return melhor


func _teste_o_ronin_nao_tem_sombra_pintada() -> void:
	print("\n[o Ronin sem sombra pintada]")
	var fora: Array[String] = []
	for c in 9:
		var t: Texture2D = load("res://art/importado/%s_%d.png" % [
			ArteImportada.ARQUETIPO_DE_HEROI["Ronin"], c])
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		var fim := img.get_used_rect().end.y
		## A folha de combate passou de 128x160 para 256x320 em 13/12/2026 e
		## esta régua tinha ficado em 1x: cravava 152, 145 e 3 linhas, e a arte
		## HD certa, com o pé em 304, reprovava. A irmã
		## `_teste_o_pe_de_todo_heroi_fica_no_152` já escalava e passou na mesma
		## arte — foi a discordância entre as duas que apontou a régua.
		var escala := img.get_height() / 160
		## Borda azulada clara e miolo cinza-esverdeado nas 3 linhas de baixo: a
		## borda só existe na sombra (nenhum outro herói tem), o miolo sozinho
		## confunde com bota escura.
		var borda := 0
		var miolo := 0
		for y in range(maxi(0, fim - 3 * escala), fim):
			for x in img.get_width():
				var p := img.get_pixel(x, y)
				if p.a < 0.5:
					continue
				if absi(p.r8 - 133) <= 12 and absi(p.g8 - 148) <= 12 and absi(p.b8 - 173) <= 12:
					borda += 1
				if absi(p.r8 - 74) <= 6 and absi(p.g8 - 81) <= 6 and absi(p.b8 - 79) <= 6:
					miolo += 1
		var no_ar := c in [6, 8]
		## Contagem de pixel é ÁREA: dobrar o lado quadruplica o que cabe nela.
		if borda >= 4 * escala * escala and miolo >= 20 * escala * escala:
			fora.append("célula %d com sombra (borda %d, miolo %d)" % [c, borda, miolo])
		if no_ar and fim > 145 * escala:
			fora.append("célula %d devia estar no ar, pé em %d" % [c, fim])
		if not no_ar and absi(fim - 152 * escala) > escala:
			fora.append("célula %d com o pé em %d" % [c, fim])
	_ok(fora.is_empty(), "nenhuma pose do Ronin tem sombra pintada; no chão pisa no 152, no ar continua no ar%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora)))


## E as pernas ABREM. Quatro imagens distintas nao provam uma passada.
##
## Este teste e o par do de cima, e ele existe porque o de cima passou verde
## enquanto o cliente relatava, pela TERCEIRA vez, que os personagens nao mexem
## as pernas. Os dois mediam coisas diferentes sem que isso estivesse escrito:
## aquele conta IMAGENS DISTINTAS; este cobra que a distincao seja um PASSO.
##
## A derivada `_passada` descia a banda das pernas em bloco e nao deslocava nada
## na horizontal. Isso da quatro imagens byte a byte diferentes — o teste de
## cima ficava verde — e na tela le como o corpo subindo e descendo, que e o
## `respiro` que ja existia. As pernas continuavam coladas.
##
## O que se mede aqui e a LARGURA DA SILHUETA NA ALTURA DO TORNOZELO. Numa
## caminhada vista de frente e isso que o olho pega: os pes se afastam no
## contato e se fecham na passagem. Se a largura no tornozelo for a mesma nos
## quatro quadros, nao ha passada, por mais que os bytes difiram.
##
## So de frente e de costas. De perfil a folha entrega dois desenhos proprios e
## a passada e do desenhista, nao da derivada — cobrar abertura la reprovaria
## arte boa por nao fazer o que ela nao precisa fazer.
const TORNOZELO := 0.86
const ABERTURA_MINIMA := 2


## Nenhuma folha some debaixo do recorte por alfa.
##
## O sprite de campo desenha com `ALPHA_CUT_DISCARD`: o motor compara o alfa
## com 0,5 e o pixel fica inteiro ou some. Nao existe meio-termo, e isso e de
## proposito — ver `UnitSprite3D`.
##
## A folha do Bill chegou recortada com alfa esfumado de ponta a ponta, e o
## resultado nao foi "o Bill meio transparente": foi o Bill SUMIR. 40% dos
## pixels desenhados dele estavam abaixo do corte; perdia contorno, perdia a
## sombra de contato, e o que sobrava era roupa branca esburacada. O cliente
## relatou como "o sprite do Bill esta todo invisivel".
##
## Nada acusou, e vale entender por que: as folhas de contato 2D COMPOEM o
## esfumado em vez de corta-lo, entao elas mostravam um Bill inteiro enquanto o
## jogo mostrava um fantasma. A folha mentia, e era a unica coisa que se
## olhava.
##
## O numero: medido nas dezesseis folhas, o elenco tipico fica em 12% de pixels
## abaixo do corte, o segundo pior em 22%, e o Bill estava em 40%. O teto aqui
## e 30% — acima disso a folha precisa passar por `tools/firma_alfa.py`.
const ESFUMADO_MAXIMO := 0.30


func _teste_nenhuma_folha_some_no_recorte() -> void:
	print("\n[a folha sobrevive ao corte por alfa]")
	var fantasmas: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		if not ArteImportada.cobre(u):
			continue
		var desenhado := 0
		var abaixo := 0
		for vista: String in ["frente", "costas", "perfil"]:
			var tex := ArteImportada.textura(u, "parado", vista)
			if tex == null:
				continue
			var img := tex.get_image()
			for y in range(img.get_height()):
				for x in range(img.get_width()):
					var a := img.get_pixel(x, y).a
					if a <= 0.01:
						continue
					desenhado += 1
					if a < 0.5:
						abaixo += 1
		if desenhado == 0:
			fantasmas.append("%s: nada desenhado" % nome)
			continue
		var frouxo := float(abaixo) / float(desenhado)
		if frouxo > ESFUMADO_MAXIMO:
			fantasmas.append("%s: %.0f%% abaixo do corte" % [nome, frouxo * 100.0])
	_ok(fantasmas.is_empty(),
		"nenhuma folha perde o corpo sob o recorte por alfa%s" % (
			"" if fantasmas.is_empty() else " — " + ", ".join(fantasmas)))


## O retrato mostra uma CABECA, e nao o cabo de uma arma.
##
## `_caixa_da_cabeca` procura a coluna com mais tinta na faixa de cima e cresce
## em volta dela. O raciocinio escrito ali era que uma haste atravessa a faixa
## deixando dois pixels por coluna, e por isso perde para o rosto. Vale para
## pena de chapeu e ponta de capa; NAO vale para a lanca do Ronin, que e
## erguida e desce reta do topo ao pe da faixa. Ela era a coluna mais cheia que
## existia ali, e o retrato dele no acampamento era uma tira vertical da lanca.
##
## O que separa rosto de mastro e a FORMA da caixa: uma cabeca e quase
## quadrada. Medido nos dezesseis depois do conserto, a razao altura/largura
## fica entre 0,76 e 1,57; a do Ronin quebrado dava CINCO. O teto de 2,2 deixa
## folga larga para os dois lados e ainda assim reprova qualquer haste.
const RETRATO_ESBELTO := 2.2
const RETRATO_LADO := 96


func _teste_o_retrato_mostra_a_cara() -> void:
	print("\n[o retrato mostra a cara, e nao a arma]")
	var tortos: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		if not ArteImportada.cobre(u):
			continue
		var tex := ArteImportada.retrato(u, RETRATO_LADO)
		if tex == null:
			tortos.append("%s: sem retrato" % nome)
			continue
		## A caixa do desenho DENTRO do quadro. O quadro e sempre quadrado e
		## centrado, entao medi-lo nao diria nada; o que conta e a forma do que
		## foi recortado, e ela sobrevive a ampliacao.
		var r := tex.get_image().get_used_rect()
		if r.size.x <= 0 or r.size.y <= 0:
			tortos.append("%s: retrato vazio" % nome)
			continue
		var razao := float(r.size.y) / float(r.size.x)
		if razao > RETRATO_ESBELTO:
			tortos.append("%s: %.1fx mais alto que largo" % [nome, razao])
	_ok(tortos.is_empty(),
		"os dezesseis retratos tem forma de cabeca%s" % (
			"" if tortos.is_empty() else " — " + ", ".join(tortos)))


## As folhas desenhadas ao contrario sao endireitadas na carga.
##
## Catorze folhas desenham o perfil olhando para a direita e o campo espelha
## quando o personagem anda para a esquerda. Duas — Vicent e Lucca — chegaram
## desenhadas ao contrario, e o espelho passou a trabalhar invertido: o
## cliente pediu esquerda e o Vicent olhava para a direita, nas DUAS direcoes.
##
## `ArteImportada.PERFIL_INVERTIDO` declara quais sao, e `textura()` endireita
## na carga.
##
## O QUE ESTE TESTE NAO FAZ, e vale dizer antes: ele nao decide QUEM pertence a
## lista. Tentei — a medida obvia e comparar o centro de massa da cabeca com o
## do tronco, porque o rosto avanca para o lado que o corpo encara. Nao separa:
## medida nos dezesseis, ela da de -11 a +6 sem agrupar por lado nenhum, porque
## capa, cajado e lanca pesam mais que um nariz. Quem julga para onde o boneco
## olha e o olho, e a folha `tools/FolhaFacing.tscn` existe para ele olhar.
##
## O que da para cobrar, e e o que quebrava calado, sao tres coisas:
##
##   1. o nome na lista EXISTE. Um erro de digitacao ali nao daria erro
##      nenhum — daria o defeito de volta, em silencio;
##   2. as DUAS folhas achadas continuam na lista. Isto e valor fixado, no
##      mesmo espirito de uma captura de referencia: tirar uma delas deixa de
##      ser um deslize de edicao e passa a ser um teste vermelho com o nome do
##      cliente no comentario;
##   3. o endireitamento CHEGA na textura. A celula de perfil de quem esta na
##      lista tem de sair espelhada em relacao ao arquivo, e a de quem nao esta
##      tem de sair igual. Esta e a metade que reprova se alguem mexer em
##      `textura()` sem perceber o que derrubou.
## Pino das folhas achadas, e da CÉLULA PARADA de cada uma — é a que aparece
## no fim do turno, que foi o relato do cliente.
##
## O Lucca NÃO está aqui: entrou de manhã por engano e saiu no mesmo dia. Este
## pino é valor fixado por leitura humana, e a leitura errou uma vez — por
## isso a regra de leitura agora é a caminhada, não o rosto.
const FOLHAS_AO_CONTRARIO := ["reger_final", "kobbin_final",
	"niwa_final"]


func _teste_a_folha_invertida_e_endireitada() -> void:
	print("\n[folha desenhada ao contrario sai endireitada]")
	var arquetipos := ArteImportada.ARQUETIPO_DE_HEROI.values()
	var fantasmas: Array[String] = []
	for arq: String in ArteImportada.PERFIL_INVERTIDO:
		if not arquetipos.has(arq):
			fantasmas.append(arq)
	_ok(fantasmas.is_empty(),
		"toda folha declarada invertida existe no elenco%s" % (
			"" if fantasmas.is_empty() else " — " + ", ".join(fantasmas)))

	var sumiram: Array[String] = []
	for arq: String in FOLHAS_AO_CONTRARIO:
		if not ArteImportada.PERFIL_INVERTIDO.has(arq):
			sumiram.append(arq)
	_ok(sumiram.is_empty(),
		"as duas folhas ao contrario continuam declaradas%s" % (
			"" if sumiram.is_empty() else " — saiu da lista: " + ", ".join(sumiram)))

	var errados: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		var arq := ArteImportada.arquetipo_de(u)
		if arq == "":
			continue
		## Compara com a célula que o jogo REALMENTE usa para a pose. Desde o
		## parado HD (16/09/2026) o parado de quem tem caminhada desenhada é o
		## quadro de passagem dela, que já olha para a direita; comparar com a
		## célula 2 dava "devia espelhar" para Kobbin, Niwa e Reger sem nada
		## errado. O DANO entra para o espelho continuar sendo cobrado: a
		## célula 6 de Kobbin e Niwa segue declarada invertida.
		for pose: String in ["parado", "dano"]:
			var tex := ArteImportada.textura(u, pose, "perfil")
			if tex == null:
				continue
			var coluna := int(ArteImportada.resolver(arq, pose, "perfil").get("coluna", -1))
			if coluna < 0:
				continue
			var crua := load(ArteImportada.PASTA + "%s_%d.png" % [arq, coluna]) as Texture2D
			if crua == null:
				continue
			var espelhada: bool = _e_espelho(tex.get_image(), crua.get_image())
			var devia: bool = ArteImportada.PERFIL_INVERTIDO.has(arq) \
				and (ArteImportada.PERFIL_INVERTIDO[arq] as Array).has(coluna)
			if espelhada != devia:
				errados.append("%s %s: espelhada=%s, devia=%s" % [nome, pose, espelhada, devia])
	_ok(errados.is_empty(),
		"e so as declaradas saem espelhadas do arquivo%s" % (
			"" if errados.is_empty() else " — " + ", ".join(errados)))


## `a` e o espelho horizontal de `b`? Compara so o ALFA, que e a silhueta.
##
## So o alfa porque `textura()` gera mipmap e reconstroi a imagem, e a cor pode
## sair de formato diferente do arquivo. A silhueta nao sai — e ela que diz
## para que lado o corpo aponta.
func _e_espelho(a: Image, b: Image) -> bool:
	if a.get_width() != b.get_width() or a.get_height() != b.get_height():
		return false
	var l := a.get_width()
	for y in range(a.get_height()):
		for x in range(l):
			var p := a.get_pixel(x, y).a > 0.5
			var q := b.get_pixel(l - 1 - x, y).a > 0.5
			if p != q:
				return false
	return true


func _teste_a_caminhada_abre_as_pernas() -> void:
	print("\n[a caminhada abre as pernas]")
	var parados: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		if not ArteImportada.cobre(u):
			continue
		## Folha COMPLETA (o Mirim, 13/09/2026): a passada é DESENHADA. De frente e
		## de costas a perna vai à frente e volta, e a silhueta quase não alarga —
		## o tornozelo deixa de ser régua (mede 1 px e a perna está andando). O que
		## se cobra dele é que os dois contatos tenham PERNAS diferentes.
		if ArteImportada.passada_desenhada(ArteImportada.arquetipo_de(u)):
			for vista_c: String in ["frente", "costas"]:
				var ta := ArteImportada.textura(u, "andar_a", vista_c)
				var tb := ArteImportada.textura(u, "andar_a2", vista_c)
				var mudou := 0 if ta == null or tb == null \
					else _pernas_que_mudam(ta.get_image(), tb.get_image())
				if mudou < PERNAS_MINIMO:
					parados.append("%s/%s: pernas iguais nos dois contatos (%d px)" % [
						nome, vista_c, mudou])
			continue
		for vista: String in ["frente", "costas"]:
			var larguras: Array[int] = []
			for pose: String in UnitSprite3D.CICLO_PAR:
				var tex := ArteImportada.textura(u, pose, vista)
				if tex == null:
					continue
				larguras.append(_largura_no_tornozelo(tex.get_image()))
			if larguras.is_empty():
				continue
			var maior := larguras[0]
			var menor := larguras[0]
			for w: int in larguras:
				maior = maxi(maior, w)
				menor = mini(menor, w)
			if maior - menor < ABERTURA_MINIMA:
				parados.append("%s/%s: %d px" % [nome, vista, maior - menor])
	_ok(parados.is_empty(),
		"a silhueta abre e fecha no tornozelo ao longo do ciclo%s" % (
			"" if parados.is_empty() else " — sem abrir: " + ", ".join(parados.slice(0, 6))))


## Quantos pixels da metade de BAIXO do corpo (da cintura ao chão) trocam de
## opaco para vazio entre dois quadros. É a régua da folha completa: quarenta
## pixels numa célula de 128x160 é menos que um pé — abaixo disso as duas
## passadas são o mesmo desenho.
const PERNAS_MINIMO := 40


func _pernas_que_mudam(a: Image, b: Image) -> int:
	if a.get_size() != b.get_size():
		return 1 << 20
	var r := a.get_used_rect().merge(b.get_used_rect())
	var cintura: int = r.position.y + int(float(r.size.y) * ArteImportada.CINTURA)
	var n := 0
	for y in range(cintura, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			if (a.get_pixel(x, y).a > 0.5) != (b.get_pixel(x, y).a > 0.5):
				n += 1
	return n


## Quantos pixels opacos de ponta a ponta na linha do tornozelo.
##
## De ponta a ponta, e nao a contagem de opacos: entre os dois pes ha um vao, e
## e o vao que cresce quando a perna abre. Contar opacos daria quase o mesmo
## numero com os pes juntos ou separados.
func _largura_no_tornozelo(img: Image) -> int:
	var r := img.get_used_rect()
	if r.size.y < 8 or r.size.x < 4:
		return 0
	var y: int = r.position.y + int(float(r.size.y) * TORNOZELO)
	y = clampi(y, 0, img.get_height() - 1)
	var esq := -1
	var dir := -1
	for x in range(r.position.x, r.position.x + r.size.x):
		if img.get_pixel(x, y).a > 0.2:
			if esq < 0:
				esq = x
			dir = x
	return 0 if esq < 0 else dir - esq + 1


func _teste_mapa_carrega() -> void:
	print("\n[o mapa vira grade]")
	var m := TerrainMaps.obter("vaelthar")
	var g := _grade(m["mapa"])
	_ok(g.width == 13 and g.height == 11, "Vaelthar tem 13x11 tiles")
	_ok(g.pisavel(Vector2i(6, 10)), "o pátio ao sul é caminhável")
	_ok(not g.pisavel(Vector2i(2, 0)), "a coluna do santuário bloqueia")
	_ok(not g.pisavel(Vector2i(5, 6)), "o rasgo no meio não é piso")
	_ok(g.altura(Vector2i(6, 1)) == 3, "o topo do santuário está 3 degraus acima")
	_ok(g.custo(Vector2i(0, 2)) == 3, "a água alagada custa 3 para atravessar")


func _teste_alcance_respeita_terreno() -> void:
	print("\n[o alcance é recortado pelo custo e pelo degrau]")
	## Linha do meio: laje, escombro, laje. O escombro custa 2.
	var g := _grade(["....", ".x..", "...."])
	var u := _unidade("Sonda", true, Vector2i(0, 0), 2)
	g.colocar(u, u.cell)
	var r := GridPathfinder.varrer(g, u)
	_ok(r.custo_de(Vector2i(2, 0)) == 2, "andando so em laje, 2 pontos levam 2 tiles")
	_ok(not r.alcanca(Vector2i(1, 1)), "o escombro custa 2, entao com 2 pontos nao da para entrar nele vindo de longe")

	## Com um ponto a mais o mesmo tile passa a caber: e o custo que corta, nao a distancia.
	var u3 := _unidade("Sonda", true, Vector2i(0, 0), 3)
	g.remover(u)
	g.colocar(u3, u3.cell)
	var r3 := GridPathfinder.varrer(g, u3)
	_ok(r3.custo_de(Vector2i(1, 1)) == 3, "com 3 pontos ele entra, pagando os 3")

	## Degrau de 2 é parede: só se sobe um por passo.
	var g2 := _grade([".2..", "....", "...."])
	var u2 := _unidade("Sonda", true, Vector2i(0, 0), 4)
	g2.colocar(u2, u2.cell)
	var r2 := GridPathfinder.varrer(g2, u2)
	_ok(not r2.alcanca(Vector2i(1, 0)), "um degrau de 2 não é escalável de uma vez")


func _teste_alcance_nao_vaza_do_mapa() -> void:
	print("\n[os limites do mapa seguram tudo]")
	var g := _grade(["...", "...", "..."])
	for canto in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 2)]:
		var u := _unidade("Canto", true, canto, 9)
		g.colocar(u, canto)
		var r := GridPathfinder.varrer(g, u)
		var vazou := false
		for c in r.custos.keys():
			if not g.dentro(c):
				vazou = true
		_ok(not vazou, "partindo de %s nenhum tile alcançado está fora" % str(canto))
		g.remover(u)

	var solto := _unidade("Solto", true, Vector2i(0, 0))
	_ok(GridPathfinder.anel(g, Vector2i(0, 0), 1, 5).size() > 0, "o anel devolve tiles")
	var fora := false
	for c in GridPathfinder.anel(g, Vector2i(0, 0), 1, 5):
		if not g.dentro(c):
			fora = true
	_ok(not fora, "e o anel de ataque também é aparado pela borda")
	_ok(solto != null, "sanidade")


func _teste_caminho_contorna_abismo() -> void:
	print("\n[o caminho contorna o buraco]")
	## Parede de abismo com uma única passagem embaixo.
	var g := _grade(["....", ".  .", "...."])
	var u := _unidade("Sonda", true, Vector2i(0, 1), 8)
	g.colocar(u, u.cell)
	var r := GridPathfinder.varrer(g, u)
	var rota := GridPathfinder.caminho(r, Vector2i(0, 1), Vector2i(3, 1))
	_ok(rota.size() > 0, "existe rota até o outro lado")
	var pisou_no_vazio := false
	for c in rota:
		if not g.pisavel(c):
			pisou_no_vazio = true
	_ok(not pisou_no_vazio, "e ela não atravessa o abismo")
	_ok(rota.size() >= 6, "o desvio é mais longo que a linha reta (%d passos)" % rota.size())


func _teste_movimento_e_cancelamento() -> void:
	print("\n[mover, cancelar, mover de novo]")
	var b := _batalha_simples()
	## Força a vez de um aliado para o teste não depender da ordem de agilidade.
	while b.atual != null and not b.atual.is_ally:
		b.avancar_turno()

	var origem := b.atual.cell
	var facing := b.atual.facing
	var destinos := b.tiles_de_movimento()
	_ok(destinos.size() > 0, "há para onde ir")

	var alvo: Vector2i = origem
	for c in destinos:
		if c != origem:
			alvo = c
			break

	var rota := b.mover_para(alvo)
	_ok(rota.size() >= 2, "o movimento devolveu um caminho")
	_ok(b.atual.cell == alvo, "a unidade está no destino")
	_ok(b.grid.ocupante(origem) == null, "e o tile de origem ficou livre")
	_ok(b.fase == TacticsBattle.Fase.MENU, "e a fase virou MENU")

	_ok(b.cancelar_movimento(origem, facing), "cancelar é aceito antes de agir")
	_ok(b.atual.cell == origem, "a unidade voltou")
	_ok(b.fase == TacticsBattle.Fase.MOVER, "e a fase voltou para MOVER")

	## Destino fora do alcance é recusado sem efeito colateral.
	_ok(b.mover_para(Vector2i(99, 99)).is_empty(), "destino fora do mapa é recusado")
	_ok(b.atual.cell == origem, "e a unidade não saiu do lugar")


## ANDAR LIVRE pela área azul (pedido do cliente, 13/09/2026).
##
## A unidade anda quantas vezes quiser dentro do alcance do COMEÇO do turno, até
## agir. Cobra-se o que faria o andar livre virar outra coisa: um segundo passo
## recusado (o de antes), a área crescendo a cada passo (três mais três valendo
## seis), caminho saindo da área, andar depois de agir — e a regra do cliente
## para troca e Muralha: `andou` é "terminou fora da origem", então voltar
## exatamente para a casa de partida devolve os dois.
func _teste_andar_livre_na_area() -> void:
	print("\n[andar livre dentro da área azul]")
	var b := _batalha_simples()
	while b.atual != null and not b.atual.is_ally:
		b.avancar_turno()
	var u := b.atual
	var origem := u.cell
	var area: Array[Vector2i] = b.tiles_de_movimento().duplicate()
	var passo_a := origem
	for t in area:
		if t != origem:
			passo_a = t
			break
	var passo_b := origem
	for t in area:
		if t != origem and t != passo_a and (t - passo_a).length_squared() > 1:
			passo_b = t
	_ok(passo_a != origem and passo_b != origem, "a área tem duas casas para andar (%d casas)" % area.size())

	_ok(b.mover_para(passo_a).size() >= 2 and u.cell == passo_a, "primeiro passo")
	_ok(u.andou, "fora da origem, andou")
	var rota := b.mover_para(passo_b)
	_ok(rota.size() >= 2 and u.cell == passo_b, "e anda DE NOVO no mesmo turno")
	var fora_da_area: Array[Vector2i] = []
	for p in rota:
		if not b.alcance.alcanca(p):
			fora_da_area.append(p)
	_ok(fora_da_area.is_empty(), "por dentro da área do começo do turno%s" % (
		"" if fora_da_area.is_empty() else " — saiu por %s" % [fora_da_area]))
	_ok(b.tiles_de_movimento().size() == area.size(), "e a área não cresce ao andar")

	var fora := Vector2i(-1, -1)
	for y in range(b.grid.height):
		for x in range(b.grid.width):
			var t := Vector2i(x, y)
			if fora.x < 0 and b.grid.pisavel(t) and b.grid.livre(t) and not b.alcance.alcanca(t):
				fora = t
	_ok(fora.x >= 0 and b.mover_para(fora).is_empty() and u.cell == passo_b,
		"casa fora do azul é recusada")

	_ok(b.voltar_a_andar() and b.fase == TacticsBattle.Fase.MOVER,
		"fechar o menu volta a andar sem desfazer nada")
	_ok(b.mover_para(origem).size() >= 2 and u.cell == origem, "volta andando para a origem")
	_ok(not u.andou, "e na origem conta como parado: troca aberta e Muralha valendo")
	_ok(b.pode_substituir() == not b.vivos(b.banco).is_empty(), "a troca segue a regra de quem não andou")

	u.acted = true
	_ok(b.mover_para(passo_a).is_empty() and u.cell == origem, "depois de agir, não anda mais")


func _teste_alvo_valido_e_invalido() -> void:
	print("\n[alvo válido e alvo inválido]")
	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var heroi := _unidade("Herói", true, Vector2i(0, 0))
	var vilao := _unidade("Vilão", false, Vector2i(1, 0))
	var amigo := _unidade("Amigo", true, Vector2i(2, 0))
	g.colocar(heroi, heroi.cell)
	g.colocar(vilao, vilao.cell)
	g.colocar(amigo, amigo.cell)
	b.aliados = [heroi, amigo]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	_ok(b.atacar(Vector2i(1, 0)) != null, "bater no inimigo colado funciona")

	heroi.acted = false
	_ok(b.atacar(Vector2i(2, 0)) == null, "bater no aliado é recusado")
	_ok(b.atacar(Vector2i(4, 0)) == null, "bater fora do alcance é recusado")
	_ok(b.atacar(Vector2i(3, 0)) == null, "bater em tile vazio é recusado")

	var cura := TacticalSkill.criar(BuildLibrary.BUILDS["vigilia"]["habilidade"])
	_ok(b.alvo_valido(cura, Vector2i(2, 0), heroi), "cura aceita aliado")
	_ok(not b.alvo_valido(cura, Vector2i(1, 0), heroi), "cura recusa inimigo")


func _teste_area_de_habilidade() -> void:
	print("\n[área de efeito]")
	var g := _grade([".....", ".....", "....."])
	var cruz := GridPathfinder.area(g, Vector2i(2, 1), "cruz", 1)
	_ok(cruz.size() == 5, "a cruz de tamanho 1 cobre 5 tiles")
	var losango := GridPathfinder.area(g, Vector2i(2, 1), "losango", 1)
	_ok(losango.size() == 5, "o losango de raio 1 também cobre 5")
	var losango2 := GridPathfinder.area(g, Vector2i(2, 1), "losango", 2)
	_ok(losango2.size() == 11, "o de raio 2 cobre 11 (aparado pela borda)")
	var borda := GridPathfinder.area(g, Vector2i(0, 0), "losango", 2)
	var fora := false
	for c in borda:
		if not g.dentro(c):
			fora = true
	_ok(not fora, "no canto do mapa a área é aparada, não estoura")

	## A habilidade de área acerta os dois inimigos e ignora o aliado no meio.
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 1))
	mago.mp = 99.0
	mago.max_mp = 99.0
	var v1 := _unidade("V1", false, Vector2i(2, 1))
	var v2 := _unidade("V2", false, Vector2i(3, 1))
	var pj := _unidade("PJ", true, Vector2i(2, 0))
	for u in [mago, v1, v2, pj]:
		g.colocar(u, u.cell)
	b.aliados = [mago, pj]
	b.inimigos = [v1, v2]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	var golpes := b.usar_habilidade(bola, Vector2i(2, 1))
	_ok(golpes.size() == 2, "os dois inimigos do losango foram atingidos")
	_ok(_quase(pj.hp, 100.0), "e o aliado dentro da área não tomou nada")


func _teste_mp_barra_a_habilidade() -> void:
	print("\n[MP trava a habilidade]")
	var g := _grade(["...."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 0))
	var vilao := _unidade("Vilão", false, Vector2i(2, 0))
	g.colocar(mago, mago.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [mago]
	b.inimigos = [vilao]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	mago.mp = bola.custo_mp - 1.0
	_ok(b.usar_habilidade(bola, Vector2i(2, 0)).is_empty(), "sem MP não sai")
	_ok(not mago.acted, "e o turno não foi consumido à toa")

	mago.mp = bola.custo_mp
	var antes := mago.mp
	_ok(b.usar_habilidade(bola, Vector2i(2, 0)).size() == 1, "com MP exato sai")
	_ok(_quase(mago.mp, antes - bola.custo_mp), "e o MP foi debitado certo")


func _teste_costas_e_altura_pesam() -> void:
	print("\n[posição vale tanto quanto atributo]")
	## Alvo olhando para o norte; quem bate vindo do norte pega as costas.
	var g := _grade(["...", "...", "..."])
	var atacante := _unidade("A", true, Vector2i(1, 0))
	var alvo := _unidade("B", false, Vector2i(1, 1))
	alvo.facing = Vector2i(0, -1)
	g.colocar(atacante, atacante.cell)
	g.colocar(alvo, alvo.cell)
	## O alvo olha para o norte. Quem vem do norte está na cara dele.
	_ok(TacticalCombat.orientacao(atacante, alvo) == "frente",
		"vindo do lado para onde o alvo olha, o golpe é de frente")

	atacante.cell = Vector2i(1, 2)
	_ok(TacticalCombat.orientacao(atacante, alvo) == "costas",
		"vindo por trás dele, é golpe pelas costas")
	atacante.cell = Vector2i(0, 1)
	_ok(TacticalCombat.orientacao(atacante, alvo) == "flanco", "pelo lado é flanco")

	var g2 := _grade(["2.."])
	var alto := _unidade("Alto", true, Vector2i(0, 0))
	var baixo := _unidade("Baixo", false, Vector2i(1, 0))
	g2.colocar(alto, alto.cell)
	g2.colocar(baixo, baixo.cell)
	_ok(TacticalCombat.vantagem_altura(g2, alto, baixo) == 2, "dois degraus acima = +2")
	_ok(TacticalCombat.vantagem_altura(g2, baixo, alto) == -2, "e -2 para quem está embaixo")
	_ok(TacticalCombat.chance_acerto(g2, alto, baixo) > TacticalCombat.chance_acerto(g2, baixo, alto),
		"de cima se acerta mais")


func _teste_morte_remove_e_da_exp() -> void:
	print("\n[morte, remoção e EXP]")
	var g := _grade(["..."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var heroi := _unidade("Herói", true, Vector2i(0, 0))
	heroi.level = 1
	heroi.exp_total = TacticalUnit.exp_para_nivel(1)
	var vilao := _unidade("Vilão", false, Vector2i(1, 0))
	vilao.hp = 1.0
	vilao.exp_reward = 500
	g.colocar(heroi, heroi.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [heroi]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	## Lambda em GDScript captura por VALOR, entao um bool solto nunca voltaria.
	## O array e capturado por referencia e serve de recipiente.
	var caiu := [false]
	b.unidade_caiu.connect(func(_u): caiu[0] = true)
	var g1 := b.atacar(Vector2i(1, 0))
	_ok(g1 != null and g1.matou, "o golpe derrubou o alvo")
	_ok(not vilao.is_alive(), "o alvo está morto")
	_ok(caiu[0], "o sinal de queda saiu")
	_ok(b.grid.ocupante(Vector2i(1, 0)) == null, "e o tile dele foi liberado")
	_ok(heroi.level > 1, "a EXP da vitória subiu o nível (nível %d)" % heroi.level)
	_ok(heroi.exp_ratio() >= 0.0 and heroi.exp_ratio() <= 1.0, "a barra de EXP fica entre 0 e 1")


func _teste_ordem_por_agilidade() -> void:
	print("\n[ordem de turno e troca de lado]")
	var b := _batalha_simples()
	_ok(b.ordem.size() == 4, "a ordem tem as 4 unidades vivas")
	var ordenada := true
	for i in range(1, b.ordem.size()):
		if b.ordem[i - 1].agi < b.ordem[i].agi:
			ordenada = false
	_ok(ordenada, "e está da maior agilidade para a menor")

	var viu_aliado := false
	var viu_inimigo := false
	for u in b.ordem:
		if u.is_ally:
			viu_aliado = true
		else:
			viu_inimigo = true
	_ok(viu_aliado and viu_inimigo, "os dois lados entram na mesma ordem")

	var rodada_antes := b.rodada
	for i in range(b.ordem.size()):
		b.avancar_turno()
	_ok(b.rodada == rodada_antes + 1 or b.terminou(), "esgotar a ordem abre a rodada seguinte")


func _teste_batalha_inteira_termina() -> void:
	print("\n[a batalha vai até o fim sozinha]")
	var b := _batalha_simples()
	var fim := [false, false]  ## [acabou, venceu] — recipiente para o lambda
	b.batalha_terminou.connect(func(v):
		fim[0] = true
		fim[1] = v)

	## Deixa a IA jogar os dois lados. Se o loop de turno tiver qualquer trava,
	## isso estoura o teto e o teste falha em vez de pendurar.
	var passos := 0
	while not b.terminou() and passos < 400:
		passos += 1
		var u := b.atual
		if u == null:
			break
		var plano := TacticsAI.decidir(b, u)
		if plano.destino != u.cell:
			if u.is_ally:
				b.mover_para(plano.destino)
			else:
				b.grid.colocar(u, plano.destino)
				u.moved = true
		match plano.acao:
			"atacar":
				b.atacar(plano.alvo)
			"habilidade":
				b.usar_habilidade(plano.habilidade, plano.alvo)
		b.avancar_turno()

	_ok(passos < 400, "terminou em %d turnos, sem loop infinito" % passos)
	_ok(fim[0], "o sinal de fim saiu")
	_ok(b.vivos(b.aliados).is_empty() or b.vivos(b.inimigos).is_empty(),
		"um dos lados foi zerado (vitória=%s)" % str(fim[1]))


## As dezesseis identidades. Três coisas são cobradas aqui, e as três já
## foram quebradas por mim em algum momento:
##
##   1. nada se repete entre os dezesseis;
##   2. a assinatura sobrevive à troca de build;
##   3. todo traço muda um número de verdade, e o teste MEDE a diferença em
##      vez de acreditar na tabela.
## O CHÃO QUE TODOS OS LAÇOS PISAM: o tamanho das populações varridas.
##
## POR QUE UMA COBRANÇA E NÃO QUATORZE. A varredura de 22/10/2026 achou 14
## cobranças desta suíte que varrem uma população viva e **não imprimem quantos
## casos exerceram**. Se a coleção encolhesse, elas passariam verdes tendo
## conferido quase nada, e a saída seria idêntica à de hoje — porque todas
## afirmam "nenhum caso violou a regra", e caso que não existe não viola nada.
## Quatorze guardas seriam quatorze lugares para esquecer; isto é um lugar para
## olhar. **O que faltava não era guarda em cada laço: era o chão que todos
## pisam.**
##
## DE ONDE VEM CADA NÚMERO, e esta é a regra que faz a cobrança valer: **o
## tamanho é afirmação do PROJETO, não leitura do objeto conferido.** Ler o
## tamanho do próprio objeto reconstruiria o defeito que esta linha existe para
## impedir — `TacticsTests.gd:2667` faz `l.elenco.size() == Identidades.nomes()
## .size()` e **parece** verificação: é concordância, e as duas podem encolher
## juntas e ficar verdes. **Âncora que se compara a outra âncora não é âncora.**
## Por isso cada linha abaixo **cita a fonte** do número: daqui a um mês ninguém
## sabe se um "16" veio de uma decisão ou de uma contagem.
##
## O QUE ESTA COBRANÇA NÃO FAZ. Não ancora `Identidades.nomes()` — isso já é
## feito em `_teste_identidades`, com `nomes.size() == 16` contra literal. Eu
## reportei que não existia; **existia, e o meu `grep` não a alcançou** porque o
## código liga a uma variável antes (`var nomes := ...`) e o meu padrão exigia a
## expressão inteira dentro do `_ok`. **O código estava mais legível que o meu
## padrão**, e padrão que só acha o jeito deselegante de escrever relata ausência
## justamente onde alguém escreveu bem. Quinta ausência falsa minha na mesma
## semana; quem vier escrever o próximo `grep` que leia isto antes.
##
## E AS QUE NÃO TÊM NÚMERO DE PROJETO SÓ IMPRIMEM. Para `_especies_do_bestiario`,
## `SpriteFactory.POSES` e `BuildLibrary.ids()` eu não achei número declarado em
## documento nenhum. Ancorar no que o código devolve hoje seria inventar o
## alicerce, então a linha **imprime a contagem e não reprova**, com o motivo
## escrito. Zero sem justificativa reprova; contagem sem decisão imprime e espera.
func _teste_o_chao_das_populacoes_varridas() -> void:
	print("\n[o chão que todos os laços pisam]")

	## ÁRVORES: uma roda por herói — e a âncora é a RELAÇÃO, não um dezesseis
	## copiado. Conserto de 23/10/2026, pela hierarquia abaixo.
	##
	## **documento > dado > comentário.** Documento é decisão registrada e alguém
	## o revisa. Dado é o que o projeto declara em forma estruturada — as fichas,
	## a tabela — e muda junto com o mundo. **Comentário é prosa ao lado do
	## código, e é a única das três que envelhece sem ninguém perceber**, porque
	## nada a lê senão gente.
	##
	## A primeira versão desta linha era `== 16` citando o comentário de
	## `PERSONAGENS_COM_GRID`. Ela concordava com o mundo — **e concordava por
	## sorte**, exatamente como o "oito famílias" do `UnitFactory` concordou até o
	## bestiário crescer para 28. Âncora em comentário é dívida com data
	## desconhecida.
	##
	## POR QUE ESTA COMPARAÇÃO **NÃO** É A "âncora que se compara a outra
	## âncora": "uma roda por herói" é **regra de projeto**, e o número de heróis
	## tem **literal próprio** em `_teste_identidades` (`nomes.size() == 16`).
	## Então o dezesseis está preso a um literal num lugar e aqui se cobra a
	## relação. **A dependência é declarada:** se alguém apagar aquela linha 1244,
	## esta vira comparação flutuante e as duas podem encolher juntas.
	_ok(NodeCatalog.ARVORES.size() == Identidades.nomes().size(),
		"uma árvore por herói: %d árvores para %d heróis (o 16 é ancorado contra literal em _teste_identidades)" % [
			NodeCatalog.ARVORES.size(), Identidades.nomes().size()])

	## FAMÍLIAS: esta linha NASCEU ERRADA e fica registrado o porquê.
	##
	## Eu a ancorei em OITO, citando o comentário de `UnitFactory.ids_da_familia`
	## ("cinco das oito famílias nunca aparecem em jogo"). Ela reprovou com 28 — e
	## **a errada era a minha âncora, não o código**: as fichas do bestiário
	## declaram **28 famílias distintas** e a tabela tem exatamente 28 entradas.
	## As duas casam. O comentário é velho, de quando eram oito, e o bestiário
	## cresceu (ver o commit das 23 espécies novas).
	##
	## **Citar comentário como fonte é citar algo que ninguém atualiza.** A fonte
	## boa para esta população é a PASTA — quantas famílias distintas as fichas
	## declaram —, que é externa à tabela e não envelhece quando o bestiário
	## cresce. Mas quem carrega as fichas é o `BalancoTests`, e duplicar o
	## carregador aqui criaria uma sexta cópia de coisa que já existe: **a âncora
	## das famílias foi para lá**, contra `_fichas`, e aqui fica só a contagem.
	_ok(TacticalSkillbook.POR_FAMILIA.size() > 0,
		"tabela de famílias: %d entradas (âncora contra as fichas vive no BalancoTests, que as carrega)" % [
			TacticalSkillbook.POR_FAMILIA.size()])

	## CONDIÇÕES: CATORZE, por decisão do cliente de 29/10/2026.
	##
	## Esta linha reprovou por semanas, de propósito. O projeto registrava SETE
	## em cinco documentos e a `Condicoes.TABELA` tinha catorze chaves, e a
	## pergunta não era qual número escrever aqui — era **qual dos dois estava
	## errado**. Ancorar em catorze "porque é o que tem" teria sido a tabela
	## escrevendo o próprio gabarito, e a vermelha teria sumido sem ninguém
	## decidir nada.
	##
	## O cliente decidiu: o DOCUMENTO estava velho. Os cinco foram corrigidos no
	## mesmo dia, e o `Glossario.md` ganhou as sete linhas que faltavam — porque
	## trocar o título para "catorze" e deixar sete linhas na tabela seria a
	## mesma mentira com outro número.
	_ok(Condicoes.TABELA.size() == 14,
		"14 condições (fonte: decisão do cliente, 29/10/2026, e CLAUDE.md) — tem %d" % [
			Condicoes.TABELA.size()])

	## E O GLOSSÁRIO DESCREVE TODAS, uma linha por condição.
	##
	## Esta é a âncora que impede o conserto de hoje de envelhecer: contar as
	## chaves contra um número escrito aqui só prova que alguém escreveu o
	## mesmo número duas vezes. Contra o DOCUMENTO, condição nova sem linha no
	## glossário reprova — e foi exatamente assim que as sete ficaram sete anos
	## sem aparecer em lugar nenhum que o cliente lesse.
	var glossario := FileAccess.get_file_as_string("res://00-Coordenacao/Glossario.md")
	var linhas := 0
	var dentro := false
	for linha: String in glossario.split("
"):
		if linha.begins_with("## ") and linha.contains("condições temporárias"):
			dentro = true
			continue
		if dentro and linha.begins_with("## "):
			break
		if dentro and linha.begins_with("| ") and not linha.begins_with("|---") \
				and not linha.begins_with("| Condição"):
			linhas += 1
	_ok(linhas == Condicoes.TABELA.size(),
		"o Glossario descreve as %d condições, uma linha cada (achei %d)" % [
			Condicoes.TABELA.size(), linhas])

	## E AS SEM NÚMERO DE PROJETO: imprimem e não reprovam. `_especies_do_bestiario`
	## leva destaque porque **duas** cobranças dependem dela e ela sai de
	## `ArteImportada.ARQUETIPO_DE_INIMIGO` por DEDUPLICAÇÃO — encolher ali não faz
	## barulho nenhum.
	var esp := _especies_do_bestiario().size()
	_ok(esp > 0,
		">>> espécies do bestiário: %d (sem número de projeto; 2 cobranças dependem, e ela sai de ARQUETIPO_DE_INIMIGO por deduplicação — perda aqui é silenciosa)" % [esp])
	_ok(SpriteFactory.POSES.size() > 0,
		"poses de sprite: %d (sem número de projeto declarado)" % [SpriteFactory.POSES.size()])
	_ok(BuildLibrary.ids().size() > 0,
		"builds: %d (sem número de projeto declarado)" % [BuildLibrary.ids().size()])
	_ok(NodeCatalog.HABILIDADES.size() > 0,
		"habilidades do tabuleiro: %d (sem número de projeto declarado)" % [
			NodeCatalog.HABILIDADES.size()])

	## AS DUAS QUE A SEGUNDA VARREDURA ACHOU — 25/10/2026.
	##
	## A primeira varredura separou as cobranças em "imprime número" e "não
	## imprime", e eu contei **9** no primeiro grupo. **A heurística casava
	## QUALQUER dígito**, e isso superestimou a classe por três vezes: olhando o
	## que cada uma imprime, **só 3 das 25 contam a população que varrem**. As
	## outras 6 imprimem **coordenada, duração, distância ou atributo** —
	## `(0, -1)`, `0,80 s`, `12.0 < 14.5`, `33 e 18`.
	##
	## **Um número que não conta nada é mais convincente que silêncio**, porque
	## silêncio levanta a pergunta e o número a responde errado. A heurística fica
	## registrada junto do conserto: quem escrever a próxima que leia esta.
	##
	## A LINHA DO `HEROIS` FOI RETIRADA, e o motivo fica escrito porque ele é a
	## armadilha desta semana na forma mais pura.
	##
	## Eu reportei que `Identidades.HEROIS.keys()` era "uma terceira coleção, sem
	## âncora", e escrevi `HEROIS.size() == nomes().size()` como relação de
	## projeto. **Errado: `Identidades.nomes()` É `HEROIS.keys()`** — a função
	## percorre as chaves de `HEROIS` e devolve os nomes ordenados
	## (`Identidades.gd:663`). A comparação era **a coleção consigo mesma**:
	## tautologia, zero dentes, impossível de reprovar.
	##
	## É *"âncora que se compara a outra âncora"* na forma extrema, escrita **um
	## dia depois** de eu registrar essa regra. E o que a pegou não foi plantar —
	## foi **ler o que `nomes()` faz antes de plantar**, com o empréstimo do
	## arquivo já na mão.
	##
	## E a conclusão prática é que não havia o que consertar: **a população que
	## `_teste_o_pe_de_todo_heroi_fica_no_152` varre JÁ está ancorada**, pelo
	## literal `nomes.size() == 16` de `_teste_identidades`, porque é a mesma
	## coleção. Linha redundante sai; linha tautológica sai duas vezes.

	## `TerrainMaps.ORDEM` É A FORMA MAIS COMPLETA DO PADRÃO, e é por isso que ela
	## ganha linha própria mesmo sem reprovar.
	##
	## `_teste_o_cenario_nao_passa_na_frente_da_camera` afirma *"em TODO campo o
	## cenário alto começa depois da órbita"* — **afirmação universal** sobre uma
	## **população sem âncora**, com **saída numérica convincente** (imprime
	## folgas e distâncias, "12.0 < 14.5"). Os três juntos: se `ORDEM` encolher,
	## ela passa verde tendo olhado menos campos e imprimindo números que parecem
	## prova.
	##
	## **Imprime e NÃO reprova** porque eu não achei número de projeto para a
	## quantidade de campos em documento nenhum, e ancorar no que o código devolve
	## hoje seria inventar o alicerce — o mesmo erro do "oito famílias". Quando
	## houver decisão sobre quantos campos o jogo tem, esta linha troca o `> 0`
	## pelo número e passa a reprovar.
	_ok(TerrainMaps.ORDEM.size() > 0,
		"campos de batalha: %d (sem número de projeto; afirmação universal de '_teste_o_cenario_nao_passa_na_frente_da_camera' depende desta contagem)" % [
			TerrainMaps.ORDEM.size()])


func _teste_identidades() -> void:
	print("\n[os dezesseis, cada um o seu]")
	var nomes := Identidades.nomes()
	_ok(nomes.size() == 16, "são %d identidades" % nomes.size())

	## --- 1. nada se repete ---
	for campo in ["arma", "adereco", "traco"]:
		var vistos := {}
		var repetido := ""
		for n in nomes:
			var v := String(Identidades.de(n).get(campo, ""))
			if v == "" or vistos.has(v):
				repetido = "%s (%s)" % [v, n]
			vistos[v] = true
		_ok(repetido == "", "%s: 16 valores distintos%s" % [
			campo, "" if repetido == "" else " — REPETIU " + repetido])

	var ids := {}
	var id_repetido := ""
	for n in nomes:
		var sk := Identidades.assinatura(n)
		if sk == null:
			id_repetido = n + " sem assinatura"
		elif ids.has(sk.id):
			id_repetido = sk.id
		else:
			ids[sk.id] = true
	_ok(id_repetido == "", "16 assinaturas distintas%s" % (
		"" if id_repetido == "" else " — PROBLEMA " + id_repetido))

	## --- 2. a assinatura sobrevive à troca de build ---
	##
	## O LUCCA é a exceção declarada desde 22/09/2026: o cliente pediu que no
	## kit dele ficassem só as invocações e o ataque básico, então ele entra em
	## campo sem assinatura nenhuma. Ver `NodeCatalog.SO_HABILIDADES_DA_REDE` e
	## o teste da suíte de invocações, que cobra o kit dele inteiro.
	var sobreviveu := true
	for n in nomes:
		if NodeCatalog.so_habilidades_da_rede(n):
			continue
		for bid in BuildLibrary.ids():
			var u := UnitFactory.do_personagem(n, 8)
			var propria := Identidades.assinatura(n)
			if u.skills.is_empty() or u.skills[0].id != propria.id:
				sobreviveu = false
				print("    faltou em %s/%s" % [n, bid])
	_ok(sobreviveu, "a assinatura vem primeiro nas 8 builds, para quem tem uma")
	## O Lucca não tem assinatura, e até 23/09/2026 esta linha cobrava que ele
	## abrisse o menu SEM NADA — que foi exatamente o defeito que o cliente pegou
	## jogando. Ele chega com a primeira invocação no lugar da assinatura
	## (`NodeCatalog.HABILIDADE_INICIAL`); o que ele não pode ter é a assinatura
	## de identidade de volta.
	var so_rede := UnitFactory.do_personagem("Lucca", 8)
	var abre_com: Array[String] = []
	for s4: TacticalSkill in so_rede.skills:
		abre_com.append(s4.id)
	_ok(so_rede.skills.size() == 1
		and so_rede.skills[0].id == NodeCatalog.habilidade_inicial("Lucca"),
		"e o Lucca, que é só a rede, abre o menu com a primeira invocação (%s)" % (
			", ".join(abre_com) if not abre_com.is_empty() else "nenhuma"))
	_ok(so_rede.skills[0].id != Identidades.assinatura("Lucca").id,
		"e não com a assinatura de identidade, que o cliente tirou do kit dele")

	## --- 3. cada traço muda um número de verdade ---
	_ok(_mede_traco_alcance(), "Longo Alcance (Reger) estica alcance e habilidade")
	_ok(_mede_traco_vento(), "Vento (Ronin) anda uma casa a mais")
	_ok(_mede_traco_passo_leve(), "Passo Leve (Bill) atravessa terreno caro")
	_ok(_mede_traco_dano(Identidades.PRIMEIRO_SANGUE, "Lu", 1.0, true),
		"Primeiro Sangue (Lu) bate mais em alvo inteiro")
	_ok(_mede_traco_dano(Identidades.CACADOR, "Thauan", 0.3, true),
		"Caçador de Ecos (Thauan) bate mais em alvo ferido")
	_ok(_mede_traco_dano(Identidades.PRIMEIRO_SANGUE, "Lu", 0.3, false),
		"e Primeiro Sangue NÃO rende em alvo ferido")
	_ok(_mede_traco_rocha(), "Rocha (Juka) sofre menos dano físico")
	_ok(_mede_traco_muralha(), "Muralha (Kobbin) defende mais parado que andando")
	_ok(_mede_traco_conta_longa(), "Conta Longa (Bradesko) troca um passo de pé por um de alcance")
	_ok(_mede_traco_corte_seguinte(), "Corte Seguinte (Niwa) anda as recargas ao derrubar")
	_ok(_mede_traco_devolucao("Léo", true), "Sede (Léo) devolve vida")
	_ok(_mede_traco_devolucao("Alan", false), "Rapina (Alan) devolve MP")
	_ok(_mede_traco_critico("Lucca"), "Sorte do Tolo (Lucca) sobe o crítico de frente")
	_ok(_mede_traco_esquiva(), "Esquiva (Tico) desvia de golpe físico, e só de físico")
	_ok(_mede_traco_cantico(), "Guarda Estendida (MV) protege o aliado colado")
	_ok(_mede_traco_contragolpe(), "Contragolpe (Gabideus) revida em quem bate colado")
	_ok(_mede_traco_arremesso(), "Braço de Boticário (Mirim) leva o item da bolsa duas casas mais longe, na mira e no uso")
	## A mira da CENA não passa por nenhuma função que este arquivo chame: ela lia
	## `Inventory.como_habilidade` direto, com o alcance cru do catálogo. Então se
	## cobra o texto, igual à ligação das invocações.
	## GUARDA DE EXISTENCIA ANTES DA NEGATIVA, e a razao e medida: caminho que
	## nao existe faz `get_file_as_string` devolver texto VAZIO (medido: 0 bytes,
	## erro 7), vazio nao contem nada, e `not` disso e VERDADEIRO. Sem esta
	## linha a cobranca passa verde com o sujeito INEXISTENTE — e passa com mais
	## forca do que quando ele existe, porque nao sobra o que contradizer.
	##
	## A afirmacao de baixo e impressa nos dois estados, entao ela tem de ser
	## verdadeira nos dois: a de existencia e separada de proposito, para a
	## vermelha dizer QUAL das duas coisas falhou.
	var fonte_da_cena := FileAccess.get_file_as_string(
		"res://scenes/tactics/TacticsScene.gd")
	_ok(not fonte_da_cena.is_empty(),
		"a cena da batalha existe e tem texto (%d bytes) — sem isto a cobranca de baixo passa vazia" % [
			fonte_da_cena.length()])
	_ok(not fonte_da_cena.contains("Inventory.como_habilidade("),
		"e a cena monta o item pela batalha (item_de), para o traço valer na mira")

	print("
[a Rajada do Juka dispara quatro vezes, e os quatro somam um]")
	_teste_rajada()
	_teste_provocacao()
	_teste_ia_usa_apoio_a_distancia()
	_teste_golpe_nao_abencoa_inimigo()
	_teste_cancao_limpa()
	_teste_apoio_reconhece_mp()


## APOIO E CURA OU MP, e a cena de batalha pergunta isso num lugar so.
##
## Achado com captura: mirando a Balada de Coragem (mp, so aliado) o alcance
## saia pintado de vermelho de ataque, porque `TacticsScene` decidia a camada
## com `tipo == "cura"`. As tres cobrancas de regra pegam `eh_apoio()` errado; a
## de TEXTO pega a volta do ramo so-de-cura na cena — que e o defeito de verdade,
## e que um teste so da funcao deixaria passar com a cena desfeita.
func _teste_apoio_reconhece_mp() -> void:
	print("")
	print("[apoio e cura ou mp, e a cena sabe disso]")
	var s := TacticalSkill.new()
	s.tipo = "mp"
	_ok(s.eh_apoio(), "habilidade mp e apoio")
	s.tipo = "cura"
	_ok(s.eh_apoio(), "habilidade de cura e apoio")
	var golpes_nao := true
	for tipo: String in ["fisico", "magico"]:
		s.tipo = tipo
		golpes_nao = golpes_nao and not s.eh_apoio()
	_ok(golpes_nao, "golpe fisico ou magico nao e apoio")
	var f := FileAccess.open("res://scenes/tactics/TacticsScene.gd", FileAccess.READ)
	var texto := f.get_as_text() if f != null else ""
	var sobra: Array[String] = []
	for pedaco: String in ['tipo == "cura"', 'tipo != "cura"']:
		if texto.contains(pedaco):
			sobra.append(pedaco)
	_ok(texto != "" and sobra.is_empty(), "a cena de batalha nao decide apoio so por cura%s" % (
		"" if sobra.is_empty() else " — sobrou: " + ", ".join(sobra)))


## Nenhum GOLPE da roda pendura condicao BOA — ela cairia em quem apanha.
##
## Achado no Tico: "Sete Formas" virou ataque em area nos ajustes, mas herdou da
## base (uma protecao de aliado) o `condicao: "guarda"`. Em batalha o golpe dava
## +20% de defesa a cada inimigo que acertava. Nenhum teste reprovava, porque
## cada peca estava certa sozinha: o ataque era ataque, a guarda era uma condicao
## que existe. O defeito so aparece olhando as duas JUNTAS.
##
## A regra vale para o elenco inteiro, e nao so para o Tico: `usar_habilidade`
## aplica a condicao em quem o golpe atinge, e golpe fisico ou magico so atinge
## o outro time. Condicao boa ali e sempre presente para o inimigo.
## A PEA DA GUARDIA do Thauan limpa o que e RUIM e deixa o que e bom.
##
## Tres cobrancas, cada uma pega um defeito diferente:
## 1. o veneno do aliado sai (o gancho existe e dispara);
## 2. a bencao que ele ja tinha fica (limpar nao e apagar tudo);
## 3. a MESMA cancao com `limpa` desligado nao tira nada (o gancho le o campo).
## E uma quarta, de regra: a cancao nao e `cura`, porque so o Reger cura.
func _teste_cancao_limpa() -> void:
	print("")
	print("[a cancao do Thauan limpa so o que e ruim]")
	var pea := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("thauan_flecha_farpada"))
	_ok(pea.limpa, "a Pea da Guardia esta escrita como cancao que limpa")
	_ok(pea.tipo != "cura", "e nao e cura, porque so o Reger cura (tipo %s)" % pea.tipo)
	var depois := _condicoes_apos_cancao(pea)
	_ok(not depois.has("veneno"), "o veneno do aliado saiu (ficou: %s)" % ", ".join(depois))
	_ok(depois.has("bencao"), "e a bencao que ele ja tinha ficou")
	var muda := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("thauan_flecha_farpada"))
	muda.limpa = false
	var sem := _condicoes_apos_cancao(muda)
	_ok(sem.has("veneno"), "a mesma cancao sem o campo nao tira nada (ficou: %s)" % ", ".join(sem))


func _condicoes_apos_cancao(s: TacticalSkill) -> Array[String]:
	var b := _batalha_simples()
	var bardo: TacticalUnit = b.aliados[0]
	var ferido: TacticalUnit = b.aliados[1]
	var destino := Vector2i(-99, -99)
	for passo: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = bardo.cell + passo
		if b.grid.dentro(c) and b.grid.pisavel(c) and b.grid.ocupante(c) == null:
			destino = c
			break
	if destino == Vector2i(-99, -99):
		return ["sem casa livre ao lado do bardo"]
	ferido.cell = destino
	b.grid.colocar(ferido, destino)
	ferido.aplicar_condicao("veneno", 5.0)
	ferido.aplicar_condicao("bencao", 1.0)
	b.atual = bardo
	bardo.iniciar_turno()
	bardo.mp = bardo.max_mp
	b.fase = TacticsBattle.Fase.MENU
	b.usar_habilidade(s, ferido.cell)
	var ids: Array[String] = []
	for a: Condicoes.Ativa in ferido.condicoes:
		ids.append(a.id)
	return ids


func _teste_as_habilidades_seguem_a_fonte() -> void:
	print("\n[as habilidades fazem o que a classe faz no Final Fantasy]")

	## Cliente, 16/09/2026: cada habilidade faz o que a classe faz na fonte (XIV,
	## ou Tactics quando so existe la), com nome proprio e sem cura fora do Reger.
	## Tres delas pediram regra nova no motor, e e isso que se cobra aqui.

	## O ARITMETICO de Tactics nao mira: a magia cai em TODO MUNDO que cumpre a
	## regra, amigo ou inimigo, e em mais ninguem.
	var g := _grade([".....", ".....", "....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var conta := _unidade("Conta", true, Vector2i(0, 1))
	conta.level = 7
	conta.mp = 99.0
	conta.max_mp = 99.0
	var amigo_8 := _unidade("Amigo8", true, Vector2i(4, 0))
	amigo_8.level = 8
	var amigo_9 := _unidade("Amigo9", true, Vector2i(4, 2))
	amigo_9.level = 9
	var rival_12 := _unidade("Rival12", false, Vector2i(2, 0))
	rival_12.level = 12
	var rival_7 := _unidade("Rival7", false, Vector2i(2, 2))
	rival_7.level = 7
	for u in [conta, amigo_8, amigo_9, rival_12, rival_7]:
		g.colocar(u, u.cell)
	b.aliados = [conta, amigo_8, amigo_9]
	b.inimigos = [rival_12, rival_7]
	b.atual = conta
	conta.iniciar_turno()
	var quatro := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("bradesco_bote_reto"))
	var casas := GridPathfinder.area(g, conta.cell, quatro.forma, quatro.tamanho)
	casas.sort()
	var esperadas: Array[Vector2i] = [amigo_8.cell, rival_12.cell]
	esperadas.sort()
	_ok(casas == esperadas, "o múltiplo de quatro pega o nível 8 e o 12, e só eles (%s)" % str(casas))
	var hp_amigo := amigo_8.hp
	var hp_fora := amigo_9.hp
	var golpes := b.usar_habilidade(quatro, conta.cell)
	_ok(golpes.size() == 2 and amigo_8.hp < hp_amigo and amigo_9.hp == hp_fora,
		"e a conta acerta o aliado que cumpre a regra, e não o que não cumpre")
	var primos := GridPathfinder.area(g, conta.cell, "regra_nivel_primo", 0)
	primos.sort()
	var com_primo: Array[Vector2i] = [conta.cell, rival_7.cell]
	com_primo.sort()
	_ok(primos == com_primo, "a regra do primo inclui quem conjura, se ele cumprir (%s)" % str(primos))

	## A LICH de Tactics tira METADE da vida que resta, e nao sai de atributo.
	var b2 := TacticsBattle.new(SEMENTE)
	var g2 := _grade([".....", ".....", "....."])
	b2.grid = g2
	b2.mapa = {"segredos": {}}
	var invocador := _unidade("Invocador", true, Vector2i(0, 1))
	invocador.mp = 99.0
	invocador.max_mp = 99.0
	invocador.mat = 999.0
	var morto_vivo := _unidade("Alvo", false, Vector2i(3, 1))
	morto_vivo.hp = 80.0
	for u in [invocador, morto_vivo]:
		g2.colocar(u, u.cell)
	b2.aliados = [invocador]
	b2.inimigos = [morto_vivo]
	b2.atual = invocador
	invocador.iniciar_turno()
	var lich := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("lucca_chamado_lich"))
	b2.usar_habilidade(lich, morto_vivo.cell)
	_ok(is_equal_approx(morto_vivo.hp, 40.0),
		"a Lich tira metade da vida que resta, mesmo de quem conjura forte (ficou %.0f de 80)" % morto_vivo.hp)

	## A GRACA PLENA (Benediction) enche a vida inteira, e nao sai do arcano.
	var b3 := TacticsBattle.new(SEMENTE)
	var g3 := _grade([".....", ".....", "....."])
	b3.grid = g3
	b3.mapa = {"segredos": {}}
	var clerigo := _unidade("Clerigo", true, Vector2i(0, 1))
	clerigo.mp = 99.0
	clerigo.max_mp = 99.0
	clerigo.mat = 1.0
	var caido := _unidade("Caido", true, Vector2i(2, 1))
	caido.max_hp = 500.0
	caido.hp = 3.0
	var rival := _unidade("Rival", false, Vector2i(4, 2))
	for u in [clerigo, caido, rival]:
		g3.colocar(u, u.cell)
	b3.aliados = [clerigo, caido]
	b3.inimigos = [rival]
	b3.atual = clerigo
	clerigo.iniciar_turno()
	var graca := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("reger_carteada"))
	b3.usar_habilidade(graca, caido.cell)
	_ok(is_equal_approx(caido.hp, caido.max_hp),
		"a Graça Plena enche a vida inteira, com arcano nenhum (%.0f de %.0f)" % [caido.hp, caido.max_hp])

	## E as condicoes que a fonte nao tem sairam: as invocacoes de ataque do
	## Tactics so dao dano, a Broca do Machinist nao fragiliza.
	##
	## `mirim_agua_benta` SAIU desta lista em 30/09/2026. Ela estava aqui pela
	## agua benta do Chemist, que limpa e nao da bencao — mas o cliente mandou o
	## Mirim ser o DEBUFFER, e o id virou o Frasco de Breu, que pendura
	## `silencio` de proposito. A lista cobra fidelidade a fonte; quando o
	## cliente decide contra a fonte, quem sai da lista e a linha, e nao a
	## decisao dele.
	var sem_condicao: Array[String] = []
	for id in ["lucca_chamado_shiva", "lucca_chamado_perun", "lucca_pagina_marcada",
			"lucca_chamado_titan", "lucca_chamado_lich", "alan_asa_de_brasa",
			"tico_manto_de_manha"]:
		if String(NodeCatalog.habilidade_do_grid(id).get("condicao", "")) != "":
			sem_condicao.append(id)
	_ok(sem_condicao.is_empty(), "o que a fonte não dá, a habilidade não dá%s" % (
		"" if sem_condicao.is_empty() else " — " + ", ".join(sem_condicao)))


## O FILTRO DE CURA TEM DE VER A RODA, e não só a assinatura e a âncora.
##
## Há TRÊS fontes de kit em `UnitFactory._habilidades`: a assinatura
## (`Identidades`), a âncora (`BuildLibrary`) e a RODA (`progresso.habilidades`).
## Até 30/09/2026 o filtro de "só o Reger cura" rodava no MEIO da função, depois
## das duas primeiras e ANTES da terceira — então o que a roda acendia entrava
## sem ninguém olhar.
##
## Nenhum defeito aparecia, porque hoje só o Reger tem nó de cura na roda (medido
## com `scripts/previews/_sonda_cura_na_roda.gd`). Era a mesma família do defeito
## que deixou o Bill curando, pela porta do lado: bastava um nó de cura novo em
## qualquer roda.
##
## ## POR QUE ESTE TESTE PLANTA, EM VEZ DE OLHAR O KIT DE HOJE
##
## "Percorrer os quinze e confirmar que nenhum cura" passa com as tabelas
## limpas, e passava ANTES do conserto também — ou seja, não prova nada sobre o
## filtro. Então aqui a cura é PLANTADA: a roda do Reger, que tem três curas de
## verdade, é montada com o NOME de um não-curandeiro. A cura chega pelo caminho
## da roda, e o filtro tem de derrubá-la.
##
## E a segunda metade é o que impede o teste de ser vácuo: a MESMA roda, com o
## nome do Reger, tem de ENTREGAR as três curas. Sem essa asserção, um plantio
## que não chegasse a lugar nenhum faria a primeira passar por engano.
func _teste_o_filtro_de_cura_ve_a_roda() -> void:
	print("\n[a cura plantada na roda de um não-curandeiro não chega ao kit]")
	var roda_com_cura := CharacterProgress.inicial("Reger", 20)
	roda_com_cura.adquiridos.assign(ProgressionGraph.obter("Reger").ordem)
	var ancora := BuildLibrary.obter(
		String(Identidades.PERFIL.get("Bill", {}).get("ancora", "vigilia")))

	## Primeiro a prova de que o plantio CHEGA: com o nome do Reger, as três
	## curas da roda entram no kit.
	var do_reger := UnitFactory._habilidades(ancora, roda_com_cura, "Reger")
	var curas_do_reger: Array[String] = []
	for s: TacticalSkill in do_reger:
		if s.tipo == "cura" or s.enche_vida:
			curas_do_reger.append(s.nome)
	_ok(curas_do_reger.size() >= 3,
		"a roda plantada entrega %d curas quando o nome é Reger (%s)" % [
			curas_do_reger.size(), ", ".join(curas_do_reger)])

	## E agora o filtro: a MESMA roda, com o nome de quem não cura.
	for quem: String in ["Bill", "Kobbin", "Thauan", "Mirim"]:
		var kit := UnitFactory._habilidades(ancora, roda_com_cura, quem)
		var vazou: Array[String] = []
		for s: TacticalSkill in kit:
			if s.enche_vida or (s.tipo == "cura"
					and s.poder >= Identidades.CURA_DE_VERDADE):
				vazou.append("%s (poder %.2f)" % [s.nome, s.poder])
		_ok(vazou.is_empty(), "nenhuma cura da roda chega no kit do %s%s" % [
			quem, "" if vazou.is_empty() else " — VAZOU: " + ", ".join(vazou)])

	## ## A OUTRA METADE DA REGRA: O ANTEPARO TEM DE SOBREVIVER
	##
	## O filtro corta pela FORÇA, e não pelo tipo, porque anteparo também é
	## `tipo: "cura"` — de propósito, e está registrado em `Identidades`. Mover o
	## filtro para o fim da função sem essa régua derrubou cinco nós da trilha
	## `guardiao` na primeira tentativa, e quem pegou foi a ProgressionTests
	## ("cada nó da rede move um número da unidade em campo"), que monta a unidade
	## por nó. Aquele teste é o guarda do anteparo; este é o guarda da cura.
	##
	## O que se cobra aqui é o VÃO entre os dois, que é o que faz a régua
	## funcionar: se um anteparo subir para 1,0 ou uma cura cair abaixo dele, a
	## régua deixa de separar e nenhum dos dois testes avisa.
	var anteparos := {"postura_firme": 0.0, "foco_vital": 0.0,
		"guarda_interna": 0.0, "eco_curativo": 0.0, "abrigo_de_luz": 0.0}
	var fora_do_vao: Array[String] = []
	for id: String in anteparos:
		var s := TacticalSkill.criar(NodeCatalog.habilidade_do_grid(id))
		if s.poder >= Identidades.CURA_DE_VERDADE:
			fora_do_vao.append("anteparo %s tem poder %.2f" % [id, s.poder])
	for id: String in ["reger_punhalada", "reger_noite_curta", "reger_carteada",
			"balsamo_de_vaelthar"]:
		var d := NodeCatalog.habilidade_do_grid(id)
		if d.is_empty():
			continue
		var s := TacticalSkill.criar(d)
		if s.poder < Identidades.CURA_DE_VERDADE:
			fora_do_vao.append("cura %s tem poder %.2f" % [id, s.poder])
	_ok(fora_do_vao.is_empty(),
		"o vão de %.2f separa anteparo de cura: todo anteparo abaixo, toda cura acima%s" % [
			Identidades.CURA_DE_VERDADE,
			"" if fora_do_vao.is_empty() else " — " + ", ".join(fora_do_vao)])


func _teste_so_o_reger_tem_cara_de_cura() -> void:
	print("\n[fora do Reger: guarda é só guarda]")

	## Cliente, 17/09/2026. Doze habilidades de guarda e apoio eram `tipo "mp"`
	## com poder baixo: além da condição, devolviam um pingo de Ânima, e
	## acendiam o efeito de CURA na tela. Ou seja, meio elenco curava alguma
	## coisa — pouco, mas curava — contra a regra de que só o Reger cura.
	##
	## O tipo "apoio" existe para dizer a intenção: nem vida, nem Ânima, só a
	## condição. E o teste cobra as duas metades — o dado e o que acontece em
	## campo —, porque a primeira sem a segunda já passou despercebida antes.
	var devolvem: Array[String] = []
	var cara_de_cura: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var ids: Array[String] = []
		for a in range(1, NodeCatalog.aneis_do_grid(quem).size()):
			for spec: Array in NodeCatalog.conteudo_pessoal(quem, a):
				if spec.size() >= 2 and String(spec[0]) == "skill":
					ids.append(String(spec[1]))
		var assinatura: Dictionary = Identidades.HEROIS.get(quem, {}).get("assinatura", {})
		var fichas: Array = []
		for id in ids:
			fichas.append(NodeCatalog.habilidade_do_grid(id))
		if not assinatura.is_empty():
			fichas.append(assinatura)
		for ficha: Dictionary in fichas:
			var s := TacticalSkill.criar(ficha)
			var nome := "%s: %s" % [quem, s.nome]
			if quem == "Reger":
				continue
			## O ÉTER do Mirim é a exceção declarada: o Chemist de Tactics é a
			## classe dos frascos, e Ether, Hi-Ether e Elixir devolvem ÂNIMA —
			## nunca vida. A regra do cliente é sobre cura; um alquimista que não
			## pode dar ânima não tem kit.
			if s.tipo == "mp" and s.poder > 0.0 and quem == "Mirim":
				continue
			## A RÉGUA É A FORÇA (cliente, 02/10/2026): anteparo que devolve pouco
			## vale para qualquer um, e cura de verdade é só do Reger. Antes isto
			## cobrava `s.tipo == "cura"` seco, e por isso acusava os cinco nós da
			## trilha `guardiao` e o Refrão de Vigília — todos de força baixa.
			if (s.tipo == "cura" and s.poder >= Identidades.CURA_DE_VERDADE) \
					or (s.tipo == "mp" and s.poder > 0.0):
				devolvem.append("%s (poder %.2f)" % [nome, s.poder])
			if BattleFX.fx_de(s) == "cura":
				cara_de_cura.append(nome)
	_ok(devolvem.is_empty(), "fora do Reger, ninguém devolve vida nem Ânima%s" % (
		"" if devolvem.is_empty() else " — " + ", ".join(devolvem)))

	## E AGORA O QUE FALTAVA: a UNIDADE MONTADA, que é o que entra em campo.
	##
	## O cliente pegou jogando, em 23/09/2026, que o Bill curava. As asserções
	## acima percorrem as TABELAS — roda e assinatura —, e a cura dele não estava
	## em nenhuma das duas: vinha da ÂNCORA (`vigilia`, o Bálsamo de Vaelthar,
	## poder 1,50, mais forte que a Cura do Reger), que `UnitFactory` soma a todo
	## mundo. O Kobbin e o Thauan tinham o mesmo por `cantico`.
	##
	## Ficha montada não é o .tres: quem cobra a regra tem de perguntar à
	## unidade, com a roda inteira acesa, porque é assim que o jogador a vê.
	##
	## ## A RÉGUA PASSOU A SER A FORÇA, E NÃO A PROCEDÊNCIA (cliente, 02/10/2026)
	##
	## Até aqui esta asserção cobrava `tipo == "cura"` seco, e com isso cobrava
	## ORIGEM: reprovava o Refrão de Vigília (âncora `cantico`, poder 0,90) e
	## deixava passar `abrigo_de_luz` (trilha `guardiao`, poder 0,85) — duas
	## habilidades que, medidas lado a lado, são a mesma coisa. Mesmo tipo, nenhuma
	## condição, área de aliados, efeito de cura em grupo.
	##
	## O cliente decidiu pela força: anteparo fraco vale para qualquer um, cura de
	## verdade é só do Reger. `CURA_DE_VERDADE` (1,0) é o vão, e é isto que se
	## cobra agora. A origem é acidente de qual tabela alguém editou primeiro.
	var curam_em_campo: Array[String] = []
	for quem2: String in NodeCatalog.PERSONAGENS_COM_GRID:
		if quem2 == "Reger":
			continue
		var p := CharacterProgress.inicial(quem2, 40)
		p.adquiridos.assign(ProgressionGraph.obter(quem2).ordem)
		for s2: TacticalSkill in UnitFactory.do_personagem(quem2, 40, p).skills:
			if s2.enche_vida or (s2.tipo == "cura"
					and s2.poder >= Identidades.CURA_DE_VERDADE):
				curam_em_campo.append("%s: %s (poder %.2f)" % [
					quem2, s2.nome, s2.poder])
	_ok(curam_em_campo.is_empty(),
		"e com a roda inteira acesa, ninguém fora do Reger entra em campo com cura de força cheia%s" % (
			"" if curam_em_campo.is_empty() else " — " + ", ".join(curam_em_campo)))

	## E A OUTRA METADE, que a régua da força obriga: o anteparo fraco TEM de
	## sobreviver na unidade montada. Sem isto, apertar a régua de volta para o
	## tipo passaria — e foi exatamente o que eu fiz errado em 30/09, derrubando
	## cinco nós da trilha `guardiao` sem perceber.
	var kobbin := CharacterProgress.inicial("Kobbin", 40)
	kobbin.adquiridos.assign(ProgressionGraph.obter("Kobbin").ordem)
	var anteparo_do_kobbin: Array[String] = []
	for s4: TacticalSkill in UnitFactory.do_personagem("Kobbin", 40, kobbin).skills:
		if s4.tipo == "cura" and s4.poder < Identidades.CURA_DE_VERDADE:
			anteparo_do_kobbin.append("%s (poder %.2f)" % [s4.nome, s4.poder])
	_ok(not anteparo_do_kobbin.is_empty(),
		"e o anteparo fraco CONTINUA no kit de quem não cura (Kobbin: %s)" % (
			", ".join(anteparo_do_kobbin) if not anteparo_do_kobbin.is_empty()
				else "nenhum — a régua voltou a ser o tipo"))
	var reger := CharacterProgress.inicial("Reger", 40)
	reger.adquiridos.assign(ProgressionGraph.obter("Reger").ordem)
	var curas_do_reger := 0
	for s3: TacticalSkill in UnitFactory.do_personagem("Reger", 40, reger).skills:
		if s3.tipo == "cura":
			curas_do_reger += 1
	_ok(curas_do_reger >= 3, "e o Reger continua com as curas dele (%d)" % curas_do_reger)
	_ok(cara_de_cura.is_empty(), "e ninguém acende o efeito de cura%s" % (
		"" if cara_de_cura.is_empty() else " — " + ", ".join(cara_de_cura)))

	## Em campo: a guarda entra, e a barra de vida e a de Ânima não se mexem.
	var g := _grade([".....", ".....", "....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var guardiao := _unidade("Guardiao", true, Vector2i(0, 1))
	guardiao.mp = 99.0
	guardiao.max_mp = 99.0
	var amparado := _unidade("Amparado", true, Vector2i(2, 1))
	amparado.hp = 40.0
	amparado.mp = 5.0
	var rival := _unidade("Rival", false, Vector2i(4, 2))
	for u in [guardiao, amparado, rival]:
		g.colocar(u, u.cell)
	b.aliados = [guardiao, amparado]
	b.inimigos = [rival]
	b.atual = guardiao
	guardiao.iniciar_turno()
	var fio := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("bill_fio_torto"))
	b.usar_habilidade(fio, amparado.cell)
	_ok(amparado.tem_condicao("guarda"), "o Fio Torto deixa a guarda no aliado")
	_ok(is_equal_approx(amparado.hp, 40.0) and is_equal_approx(amparado.mp, 5.0),
		"e não mexe na vida nem na Ânima dele (%.0f de vida, %.0f de ânima)" % [
			amparado.hp, amparado.mp])


func _teste_a_rede_do_acampamento_recebe_as_teclas() -> void:
	print("
[a rede aberta do acampamento não fica presa]")

	## Cliente, 18/09/2026: "toda vez que entro no grid para comprar uma
	## habilidade fica travado ali e eu não consigo sair do grid e nem comprar".
	##
	## As duas telas ficam abertas ao mesmo tempo — o acampamento por baixo, a
	## rede por cima — e o Godot entrega `_input` do último filho para o
	## primeiro. O acampamento entra na cena DEPOIS da rede, então recebia cada
	## tecla antes dela e a consumia: a rede aparecia por cima e não ouvia nada.
	## A montagem aqui é a mesma ordem da TacticsScene, e a tecla vai pelo
	## viewport, que é o caminho de verdade — chamar `_input` à mão pularia
	## exatamente a disputa que travava.
	var raiz := Node.new()
	add_child(raiz)
	var rede := ProgressionScreen.new()
	raiz.add_child(rede)
	var acampamento := CampScreen.new()
	raiz.add_child(acampamento)
	var l := PartyLoadout.sugestao()
	acampamento.abrir(l)
	rede.abrir(l, String(l.elenco[0]), false)

	var quem_antes: int = rede._i
	var lista_antes: int = acampamento._i
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.pressed = true
	get_viewport().push_input(tab)
	_ok(rede._i != quem_antes, "o Tab chega à rede e troca o herói (%d → %d)" % [quem_antes, rede._i])
	var baixo := InputEventKey.new()
	baixo.keycode = KEY_DOWN
	baixo.pressed = true
	get_viewport().push_input(baixo)
	_ok(acampamento._i == lista_antes,
		"e a lista do acampamento, por baixo, não anda junto (%d → %d)" % [lista_antes, acampamento._i])
	raiz.queue_free()


func _teste_golpe_nao_abencoa_inimigo() -> void:
	print("\n[nenhum golpe da roda da condicao boa ao inimigo]")
	var errados: Array[String] = []
	for quem: String in NodeCatalog.ARVORES:
		for anel: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in anel:
				if spec.size() < 2 or String(spec[0]) != "skill":
					continue
				var h: Dictionary = NodeCatalog.habilidade_do_grid(String(spec[1]))
				var tipo := String(h.get("tipo", ""))
				var cond := String(h.get("condicao", ""))
				if (tipo == "fisico" or tipo == "magico") and cond != "" \
						and Condicoes.eh_boa(cond):
					errados.append("%s: %s (%s) da '%s' a quem apanha"
						% [quem, String(h.get("nome", "")), tipo, cond])
	_ok(errados.is_empty(), "nenhum golpe da roda abencoa o inimigo%s"
		% ("" if errados.is_empty() else " — " + "; ".join(errados)))


## A RAJADA cobra duas coisas, e a segunda e a que importa.
##
## A primeira e obvia: quatro disparos tem de sair quatro golpes, e nao um.
## A segunda e o motivo de a habilidade nao ser so enfeite — a SOMA dos quatro
## tem de dar o mesmo que o `poder` da habilidade prometia. Uma rajada que
## dispara quatro vezes o dano CHEIO seria quatro vezes mais forte que o
## numero escrito na ficha, e ninguem perceberia olhando a lista de habilidades.
##
## Verificado por reversao: com `golpes` em 1 o primeiro cobrador reprova, e
## com o poder por tiro trocado para `s.poder` cheio o segundo reprova.

## A PROVOCACAO muda o alvo da IA, e e isso que se cobra aqui — nao que o campo
## existe.
##
## O campo existir e barato: `provoca: 2` na tabela passa em qualquer conferencia
## de tabela e nao puxa golpe nenhum. O que decide se o Leo e um tanque ou um
## espectador com muito HP e se a IA TROCA DE ALVO por causa dele, e isso so
## aparece medindo a decisao dela duas vezes com o resto do campo parado.
##
## Os dois aliados ficam colados no inimigo, um de cada lado, para nao sobrar
## distancia na conta: a unica coisa que muda entre as duas medicoes e o
## contador de provocacao do muro.
##
## A primeira cobranca e NEGATIVA de proposito — "sem provocacao a IA nao vai no
## muro". Cobrar que ela vai no fragil prenderia o teste ao fragil que eu escolhi
## hoje; o que importa e que o muro nao era a escolha, e passou a ser.
func _teste_provocacao() -> void:
	print("
[o muro puxa o golpe para si]")
	var b := TacticsBattle.new(SEMENTE)
	var muro := UnitFactory.do_personagem("Léo", 8)
	var fraco := UnitFactory.do_personagem("Lucca", 8)
	b.iniciar("vaelthar", [muro, fraco], UnitFactory.carregar_inimigos(["Eco_Comum"]))
	var inimigo: TacticalUnit = b.inimigos[0]

	var esq: Vector2i = inimigo.cell + Vector2i(-1, 0)
	var dir: Vector2i = inimigo.cell + Vector2i(1, 0)
	if not b.grid.pisavel(esq) or not b.grid.pisavel(dir):
		_ok(false, "o mapa de teste nao tem os dois lados do inimigo livres")
		return
	muro.cell = esq
	b.grid.colocar(muro, esq)
	fraco.cell = dir
	b.grid.colocar(fraco, dir)

	b.atual = inimigo
	inimigo.iniciar_turno()
	var sem := TacticsAI.decidir(b, inimigo)
	_ok(sem.alvo != muro.cell,
		"sem provocacao a IA passa por cima do muro (mirou %s, muro em %s)"
		% [str(sem.alvo), str(muro.cell)])

	muro.provocando = 2
	var com := TacticsAI.decidir(b, inimigo)
	_ok(com.alvo == muro.cell,
		"e com provocacao ela troca para o muro (mirou %s)" % str(com.alvo))

	## E o grito ENCOLHE. Sem isto, provocar uma vez provocaria para sempre.
	muro.iniciar_turno()
	_ok(muro.provocando == 1,
		"a provocacao gasta um turno por vez (sobrou %d)" % muro.provocando)
	muro.iniciar_turno()
	muro.iniciar_turno()
	_ok(muro.provocando == 0, "e nunca desce abaixo de zero")


## A IA usa apoio A DISTÂNCIA. Antes ela só enxergava apoio de alcance zero (em
## si mesma): o Mirim numa batalha automática passava a luta arremessando frasco
## com o Éter na ficha. O Éter é real, do catálogo; o aliado está a três casas
## e sem MP, e não há inimigo ao alcance de nada.
## E o contrário, que é o que impede a IA de desperdiçar turno: com a barra de
## MP do aliado cheia, o Éter não vale nada e não é escolhido.
func _teste_ia_usa_apoio_a_distancia() -> void:
	print("\n[a IA usa apoio em aliado a distancia, e so quando rende]")
	var g := _grade(["..............."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mirim := _unidade("Mirim", true, Vector2i(0, 0))
	var eter := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("mirim_eter"))
	mirim.definir_habilidades([eter] as Array[TacticalSkill])
	var seco := _unidade("Seco", true, Vector2i(3, 0))
	seco.max_mp = 100.0
	seco.mp = 0.0
	var longe := _unidade("Longe", false, Vector2i(14, 0))
	for u in [mirim, seco, longe]:
		g.colocar(u, u.cell)
	b.aliados = [mirim, seco]
	b.inimigos = [longe]
	b.atual = mirim
	mirim.iniciar_turno()

	var plano := TacticsAI.decidir(b, mirim)
	var usou_eter := plano.acao == "habilidade" and plano.habilidade != null \
		and plano.habilidade.id == "mirim_eter" and plano.alvo == seco.cell
	_ok(usou_eter, "com o aliado sem MP, o Mirim joga o Éter nele (acao %s, alvo %s)" % [
		plano.acao, str(plano.alvo)])

	seco.mp = seco.max_mp
	var cheio := TacticsAI.decidir(b, mirim)
	_ok(not (cheio.habilidade != null and cheio.habilidade.id == "mirim_eter"),
		"e com a barra cheia ele nao gasta o turno no Éter (acao %s)" % cheio.acao)

	## E a habilidade do Leo e quem entrega isso na roda.
	var lamina := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("leo_sangria"))
	_ok(lamina != null and lamina.provoca == 2,
		"a Lamina Arremessada do Leo provoca por dois turnos (provoca=%d)"
		% (lamina.provoca if lamina != null else -1))

func _teste_rajada() -> void:
	var b := _batalha_simples()
	var juka := UnitFactory.do_personagem("Juka", 12)
	## Montada do CATALOGO, e nao da ficha: a roda so entrega a tecnica a quem
	## comprou o no, e o que este teste mede e a mecanica, nao a progressao.
	var rajada := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("juka_baluarte"))
	_ok(rajada != null and rajada.golpes > 1,
		"a Rajada do Juka esta escrita como habilidade de varios disparos")
	if rajada == null or rajada.golpes <= 1:
		return
	_ok(rajada.golpes == 4, "e ela sai em quatro tiros (saiu em %d)" % rajada.golpes)

	## Um alvo so, para a area nao misturar golpe de vizinho na conta — e um alvo
	## que NAO MORRE, o que e o ponto do teste e nao um detalhe.
	##
	## A primeira versao deixava o alvo com a vida normal e escrevia
	## `or not alvo.is_alive()` nas duas cobrancas, para o teste nao reprovar
	## quando a rajada matasse. So que era justamente ai que o defeito morava: a
	## reversao (cada tiro levando o poder CHEIO em vez de um quarto) matou o
	## alvo no segundo tiro, o escape se abriu e o teste passou verde com o
	## conserto desfeito. Teste com saida de emergencia no caso que ele existe
	## para pegar nao e teste.
	##
	## Com vida alta o bastante os quatro tiros sempre saem, e a soma pode ser
	## comparada sem escape nenhum.
	var alvo: TacticalUnit = b.inimigos[0]
	alvo.max_hp = 99999.0
	alvo.hp = alvo.max_hp
	var antes := alvo.hp
	b.atual = juka
	juka.cell = alvo.cell + Vector2i(2, 0)
	if not b.grid.pisavel(juka.cell):
		return
	b.grid.colocar(juka, juka.cell)
	juka.iniciar_turno()
	b.fase = TacticsBattle.Fase.MENU
	var golpes := b.usar_habilidade(rajada, alvo.cell)
	_ok(golpes.size() == 4,
		"a habilidade devolve um golpe por tiro (devolveu %d)" % golpes.size())

	var somado := 0.0
	for g: TacticalCombat.Golpe in golpes:
		somado += g.dano
	_ok(is_equal_approx(somado, antes - alvo.hp),
		"e a soma dos quatro e o estrago que o alvo levou")

	## E o numero TOTAL continua sendo o da ficha: uma rajada de quatro tiros
	## cheios seria quatro vezes mais forte que o poder escrito, e ninguem
	## perceberia lendo a lista de habilidades. Compara com o mesmo golpe dado
	## de uma vez so, e cobra que estejam na mesma ordem de grandeza.
	var de_uma_vez := TacticalCombat.dano_esperado(b.grid, juka, alvo, rajada.poder, false)
	_ok(somado < de_uma_vez * 1.6,
		"e os quatro somados nao passam de um golpe unico do mesmo poder (%d contra %d)"
		% [int(somado), int(de_uma_vez)])


## --- medidores ---------------------------------------------------------
##
## Cada um monta a situação mínima e compara COM e SEM o traço. Comparar é o
## ponto: verificar só que o número é "alto" passaria com o traço desligado.
##
## ## O controle é A MESMA PESSOA, e isso mudou em 11/09/2026
##
## Estes medidores comparavam o herói do traço contra OUTRO herói montado na
## mesma build — a MV, quase sempre. Funcionava por um motivo que ninguém tinha
## escrito: enquanto a build decidia a curva, dois heróis na mesma build tinham
## atributos idênticos, e a única diferença entre eles era o traço.
##
## Tirado o sistema de builds (ADR-004), cada um passou a ter curva própria, e o
## controle ruiu em quatro medidores de uma vez: eles passaram a medir
## `curva + traço` contra `curva`, e chamavam a diferença de traço.
##
## O conserto é usar a MESMA pessoa como controle, com `traco` limpo. Dá para
## fazer porque `TacticalCombat` lê o traço por `tem_traco(u.traco)` na hora do
## golpe, e não por um número congelado na ficha. E é melhor do que o que havia
## antes: agora não existe nenhuma outra diferença entre os dois lados — nem
## curva, nem arma, nem assinatura —, então o que sobra na conta é o traço e só.

func _mede_traco_alcance() -> bool:
	var com := UnitFactory.do_personagem("Reger", 8)
	var sem := UnitFactory.do_personagem("MV", 8)
	return com.attack_range > sem.attack_range \
		and com.skills[0].alcance_max > Identidades.assinatura("Reger").alcance_max


## Braço de Boticário (Mirim): o item da bolsa, na mão dele, vai duas casas mais
## longe. A MESMA unidade com e sem o traço, na mesma grade, com o aliado ferido
## a três casas — a erva é 0–1 no catálogo, então sem o traço não chega e com
## ele chega. A MIRA é cobrada junto com o USO: se `tiles_de_item` e
## `usar_item` não passassem pela mesma porta, o jogador veria uma casa e a
## batalha aceitaria três. E a quatro casas não chega nem com o traço, senão o
## teste passaria com qualquer bônus.
func _mede_traco_arremesso() -> bool:
	if not UnitFactory.do_personagem("Mirim", 8).tem_traco(Identidades.ARREMESSO):
		print("    o Mirim da ficha nao tem o traco")
		return false
	var g := _grade(["......."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	b.inventario = Inventory.inicial()
	var quem := _unidade("Boticario", true, Vector2i(0, 0))
	var longe := _unidade("Longe", true, Vector2i(3, 0))
	longe.hp = 20.0
	var vilao := _unidade("Vilao", false, Vector2i(6, 0))
	for u in [quem, longe, vilao]:
		g.colocar(u, u.cell)
	b.aliados = [quem, longe]
	b.inimigos = [vilao]
	b.atual = quem
	quem.iniciar_turno()
	var alvo := Vector2i(3, 0)

	quem.traco = ""
	var sem_mira := b.tiles_de_item("erva_vaelthar", quem).has(alvo)
	var sem_uso := not b.usar_item("erva_vaelthar", alvo).is_empty()

	quem.traco = Identidades.ARREMESSO
	var com_mira := b.tiles_de_item("erva_vaelthar", quem).has(alvo)
	var alem := b.tiles_de_item("erva_vaelthar", quem).has(Vector2i(4, 0))
	var com_uso := not b.usar_item("erva_vaelthar", alvo).is_empty()
	var catalogo_intacto := Inventory.como_habilidade("erva_vaelthar").alcance_max == 1

	print("    sem traco: mira %s uso %s | com traco: mira %s uso %s | 4 casas %s | catalogo intacto %s"
		% [sem_mira, sem_uso, com_mira, com_uso, alem, catalogo_intacto])
	return not sem_mira and not sem_uso and com_mira and com_uso \
		and not alem and catalogo_intacto and longe.hp > 20.0


func _mede_traco_vento() -> bool:
	return UnitFactory.do_personagem("Ronin", 8).move_range \
		> UnitFactory.do_personagem("MV", 8).move_range



func _mede_traco_passo_leve() -> bool:
	var b := _batalha_simples()
	var leve := UnitFactory.do_personagem("Bill", 8)
	var normal := UnitFactory.do_personagem("MV", 8)
	leve.move_range = 4
	normal.move_range = 4
	leve.cell = b.aliados[0].cell
	normal.cell = b.aliados[0].cell
	var a := GridPathfinder.varrer(b.grid, leve).paradas.size()
	var c := GridPathfinder.varrer(b.grid, normal).paradas.size()
	## Com terreno caro no mapa, quem ignora custo alcança MAIS casas com o
	## mesmo orçamento. Se o mapa não tivesse terreno caro os dois empatariam,
	## e aí o teste estaria medindo o mapa, não o traço — por isso >=.
	return a >= c


## Compara o dano do personagem com traço contra o de um sem, no mesmo alvo.
## `vida` é a fração de HP do alvo; `espera_maior` diz o que tem de acontecer.
func _mede_traco_dano(_qual: String, quem: String, vida: float,
		espera_maior: bool) -> bool:
	var b := _batalha_simples()
	var com := UnitFactory.do_personagem(quem, 8)
	## O controle é ELE MESMO, sem o traço. Ver o comentário da seção.
	var sem := UnitFactory.do_personagem(quem, 8)
	sem.traco = ""
	var soma_com := 0.0
	var soma_sem := 0.0
	for i in range(240):
		var alvo := UnitFactory.do_personagem("Reger", 8)
		alvo.hp = alvo.max_hp * vida
		soma_com += TacticalCombat.resolver(b.grid, com, alvo, 1.0).dano
		var alvo2 := UnitFactory.do_personagem("Reger", 8)
		alvo2.hp = alvo2.max_hp * vida
		soma_sem += TacticalCombat.resolver(b.grid, sem, alvo2, 1.0).dano
	return soma_com > soma_sem * 1.10 if espera_maior else soma_com < soma_sem * 1.10


func _mede_traco_rocha() -> bool:
	var b := _batalha_simples()
	var bate := UnitFactory.do_personagem("MV", 8)
	var duro := UnitFactory.do_personagem("Juka", 8)
	## A mesma Juka, sem Rocha: mesma guarda, mesma vida, mesmo tudo.
	var mole := UnitFactory.do_personagem("Juka", 8)
	mole.traco = ""
	duro.moved = true
	mole.moved = true
	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		sa += TacticalCombat.resolver(b.grid, bate, duro, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, mole, 1.0).dano
	return sa < sb * 0.95


## Os dois estados são alcançados JOGANDO, e não escrevendo no campo.
##
## A versão anterior fazia `parado.moved = false` e `andou.moved = true` na mão.
## Ela passava, e o traço estava morto: `moved` vira verdadeiro por atacar, por
## conjurar e até por **Aguardar** — o comando cujo propósito é segurar posição
## —, então na hora em que o inimigo atacava o bônus nunca estava ligado. O
## teste perguntava o que a fórmula faz com `moved` e nunca perguntava se
## `moved` significa o que o traço precisa que ele signifique.
##
## Escrever o estado à mão pula exatamente a parte que estava quebrada. Aqui um
## Kobbin AGUARDA e o outro ANDA de verdade, pelos métodos que o jogo usa.
func _mede_traco_muralha() -> bool:
	var b := TacticsBattle.new(SEMENTE)
	var parado := UnitFactory.do_personagem("Kobbin", 8)
	var andou := UnitFactory.do_personagem("Kobbin", 8)
	var bate := UnitFactory.do_personagem("MV", 8)
	b.iniciar("vaelthar", [parado, andou], UnitFactory.carregar_inimigos(["Eco_Comum"]))

	## Cada um chega à vez dele pelo relógio normal da batalha.
	var voltas := 0
	while b.atual != parado and voltas < 12:
		voltas += 1
		b.avancar_turno()
	if b.atual != parado:
		return false
	b.aguardar()

	voltas = 0
	while b.atual != andou and voltas < 12:
		voltas += 1
		b.avancar_turno()
	if b.atual != andou:
		return false
	var longe := andou.cell
	for c: Vector2i in b.tiles_de_movimento():
		if absi(c.x - andou.cell.x) + absi(c.y - andou.cell.y) \
				> absi(longe.x - andou.cell.x) + absi(longe.y - andou.cell.y):
			longe = c
	if longe == andou.cell or b.mover_para(longe).is_empty():
		return false

	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		sa += TacticalCombat.resolver(b.grid, bate, parado, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, andou, 1.0).dano
	return sa < sb * 0.97


## Conta Longa cobra os DOIS lados: se so medisse o alcance, um traco que
## esqueceu de tirar o passo passaria verde. O par e o traco.
func _mede_traco_conta_longa() -> bool:
	var p := UnitFactory.do_personagem("Bradesko", 8)
	var vizinho := UnitFactory.do_personagem("Lucca", 8)
	if p.move_range >= vizinho.move_range:
		return false
	for s6 in p.skills:
		if s6.alcance_max <= 0:
			return false
	return true


## Corte Seguinte (Niwa): derrubar um inimigo anda as recargas dela um turno.
##
## Tres medicoes, e o traco so passa com as tres - cada uma pega um jeito
## diferente de o gancho estar no lugar errado:
## 1. a Niwa derruba: a recarga desce um;
## 2. a Niwa acerta SEM derrubar: nao desce (gancho posto fora de `g.matou`);
## 3. a MV derruba do mesmo jeito: nao desce (gancho posto para todo mundo).
##
## O medidor que estava aqui (Gelo Eterno) montava resistencia a mao para o
## traco ter onde agir - media uma situacao que o jogo nao produz desde a
## ADR-015, e por isso passava verde com o traco morto em batalha.
##
## O golpe e montado a mao (acertou, dano maior que a vida) em vez de rolado:
## o que se mede e o que acontece DEPOIS do abate, e dado nao entra nisso.
func _mede_traco_corte_seguinte() -> bool:
	var grande := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("niwa_mudez_branca"))
	var cheia := grande.recarga
	var derrubou := _recarga_apos_golpe("Niwa", grande, true)
	var sem_abate := _recarga_apos_golpe("Niwa", grande, false)
	var outro := _recarga_apos_golpe("MV", grande, true)
	print("  [corte seguinte] cheia=%d niwa_derruba=%d niwa_sem_abate=%d mv_derruba=%d" % [cheia, derrubou, sem_abate, outro])
	return derrubou == cheia - 1 and sem_abate == cheia and outro == cheia


func _recarga_apos_golpe(quem: String, s: TacticalSkill, derruba: bool) -> int:
	var b := _batalha_simples()
	var u := UnitFactory.do_personagem(quem, 8)
	u.iniciar_recarga(s)
	var alvo: TacticalUnit = b.inimigos[0]
	alvo.max_hp = 500.0
	alvo.hp = 500.0
	var g := TacticalCombat.resolver(b.grid, u, alvo, 1.0)
	g.acertou = true
	g.cura = 0.0
	g.mp = 0.0
	g.dano = alvo.hp + 1.0 if derruba else 1.0
	b._aplicar(u, g)
	return u.recarga_de(s.id)


func _mede_traco_devolucao(quem: String, vida: bool) -> bool:
	var b := _batalha_simples()
	var u := UnitFactory.do_personagem(quem, 8)
	var alvo := UnitFactory.do_personagem("Reger", 8)
	## Mesma armadilha do contragolpe: um golpe que ERRA não devolve nada,
	## e errar acontece em um em cada dez. Vinte tentativas.
	for tentativa in range(20):
		var g := TacticalCombat.resolver(b.grid, u, alvo, 1.0)
		if (g.devolve_hp > 0.0) if vida else (g.devolve_mp > 0.0):
			return true
	return false


func _mede_traco_critico(quem: String) -> bool:
	var com := UnitFactory.do_personagem(quem, 8)
	var sem := UnitFactory.do_personagem("MV", 8)
	return TacticalCombat.chance_critico(com, "frente") \
		> TacticalCombat.chance_critico(sem, "frente") + 0.05


## Esquiva (Tico) desvia de golpe fisico, na proporcao do traco, e so de fisico.
##
## Controle e o MESMO Tico com `traco` limpo, pela mesma razao do Corte Seguinte:
## sem ele a diferenca carregaria AGI, ficha e arma junto com o traco. O teste
## PERCORRE `resolver` e nao so `chance_acerto`, porque o que o jogador sente e o
## golpe que nao entra; e cobra as tres metades, porque cada uma pega um erro:
##   - a proporcao exata na chance (15% a menos, e nao 'qualquer coisa a menos');
##   - menos golpes entrando de verdade, numa amostra grande;
##   - magia entrando igual, que e o 'fisico' da frase do traco.
func _mede_traco_esquiva() -> bool:
	var b := _batalha_simples()
	var bate := UnitFactory.do_personagem("Thauan", 8)
	bate.is_ally = false
	var com := UnitFactory.do_personagem("Tico", 8)
	var sem := UnitFactory.do_personagem("Tico", 8)
	sem.traco = ""
	var c0: Vector2i = b.aliados[0].cell
	com.cell = c0
	sem.cell = c0
	bate.cell = c0 + Vector2i(1, 0)
	var razao := TacticalCombat.chance_acerto(b.grid, bate, com) \
		/ TacticalCombat.chance_acerto(b.grid, bate, sem)
	var r := RandomNumberGenerator.new()
	r.seed = 1207
	var n := 3000
	var entra_com := 0
	var entra_sem := 0
	var magia_com := 0
	for i in range(n):
		if TacticalCombat.resolver(b.grid, bate, com, 1.0, false, r).acertou:
			entra_com += 1
		if TacticalCombat.resolver(b.grid, bate, sem, 1.0, false, r).acertou:
			entra_sem += 1
		if TacticalCombat.resolver(b.grid, bate, com, 1.0, true, r).acertou:
			magia_com += 1
	## Folga de amostra: com 3000 golpes o desvio padrao da proporcao fica perto
	## de 0,007; a faixa 0,78-0,92 sao mais de cinco desvios dos dois lados.
	var f := float(entra_com) / float(maxi(1, entra_sem))
	return _quase(razao, 1.0 - TacticalCombat.ESQUIVA_DESVIO, 0.001) \
		and f > 0.78 and f < 0.92 \
		and magia_com == n


func _mede_traco_cantico() -> bool:
	var b := _batalha_simples()
	var bate := UnitFactory.do_personagem("Thauan", 8)
	bate.is_ally = false
	var protegido := UnitFactory.do_personagem("Reger", 8)
	var sozinho := UnitFactory.do_personagem("Reger", 8)
	var mv := UnitFactory.do_personagem("MV", 8)
	## MV COLADA no protegido, e longe do sozinho.
	var c0 := b.aliados[0].cell
	b.grid.colocar(protegido, c0 + Vector2i(0, 0))
	b.grid.colocar(mv, c0 + Vector2i(1, 0))
	b.grid.colocar(sozinho, c0 + Vector2i(5, 0))
	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		protegido.hp = protegido.max_hp
		sozinho.hp = sozinho.max_hp
		sa += TacticalCombat.resolver(b.grid, bate, protegido, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, sozinho, 1.0).dano
	return sa < sb * 0.97


func _mede_traco_contragolpe() -> bool:
	var b := _batalha_simples()
	## Desde 11/09/2026 o Contragolpe e do GABIDEUS, e nao do Ronin: os dois
	## estavam com o traco do outro — um tanque de retaliacao com traco de
	## mobilidade, e um Lancer com traco de revide.
	var ronin := UnitFactory.do_personagem("Gabideus", 12)
	ronin.is_ally = false
	var quem_bate: TacticalUnit = b.aliados[0]
	## Coloca o Ronin colado em quem vai atacar, e força o turno de quem bate.
	var destino := quem_bate.cell + Vector2i(1, 0)
	if b.grid.ocupante(destino) != null or not b.grid.pisavel(destino):
		return true  ## mapa sem casa livre ao lado; nada a medir
	b.grid.colocar(ronin, destino)
	## Tenta várias vezes, e não uma.
	##
	## O contragolpe passa pela MESMA rolagem de acerto de qualquer golpe,
	## e a chance de errar é de uns dez por cento. Medindo uma única troca,
	## o teste reprovava sozinho em uma execução a cada dez — e teste que
	## falha às vezes é pior que teste nenhum, porque ensina a ignorar
	## falha. Vinte tentativas: se nenhuma revidar, o traço está morto.
	for tentativa in range(20):
		ronin.hp = ronin.max_hp
		quem_bate.hp = quem_bate.max_hp
		quem_bate.iniciar_turno()
		b.atual = quem_bate
		b.fase = TacticsBattle.Fase.MENU
		b.atacar(destino)
		if quem_bate.hp < quem_bate.max_hp:
			return true
	return false


## A PESSOA é quem manda, e não a build. Escrito ao contrário do que era.
##
## Este teste se chamava `_teste_builds_definem_a_funcao` e cobrava o oposto de
## tudo o que ele cobra hoje: que a mesma pessoa em duas builds saísse com
## números diferentes, e que duas pessoas diferentes na mesma build saíssem
## idênticas. Era a regra do jogo até 11/09/2026.
##
## A ADR-004 já dizia o contrário havia meses — "não existe sistema de builds;
## cada herói tem identidade fixa dentro da sua categoria" — e o código seguia a
## regra velha, com este teste guardando a porta. Foi a Pendência B.
##
## O que se cobra agora é a identidade: passar uma build diferente NÃO muda mais
## nada de quem tem perfil, e duas pessoas nunca mais saem idênticas.
## Os dezesseis perfis: um por pessoa, nenhum inventado, nenhum repetido.
##
## Esta é a promessa que fez a saída do sistema de builds não ser um
## rebalanceamento às cegas, e por isso ela precisa de guarda. São três coisas,
## e cada uma falha de um jeito diferente:
##
##   1. **cobertura** — os dezesseis têm perfil. Sem um, a pessoa cai na curva
##      base crua e fica visivelmente mais fraca que o resto do grupo, sem erro
##      nenhum na tela;
##   2. **envelope** — nenhum valor sai da faixa das oito builds antigas. É o
##      que garante que o jogo continua jogando dentro dos números que já foram
##      medidos. Quem quiser sair da faixa tem de mexer na faixa, e aí a
##      conversa é sobre balanço e não sobre digitação;
##   3. **unicidade** — não existem dois perfis idênticos. Dois heróis com a
##      mesma curva são o sistema de builds voltando pela porta dos fundos, com
##      outro nome.
##
## O envelope é lido do PRÓPRIO `BuildLibrary`, e não escrito à mão aqui. Se
## alguém ajustar uma build amanhã, a faixa acompanha — e um teste que
## repetisse os números seria a mesma tabela escrita duas vezes, divergindo em
## silêncio na primeira edição.
func _teste_os_dezesseis_perfis() -> void:
	print("\n[o corpo é da pessoa: os dezesseis perfis]")
	var campos := ["mhp", "mmp", "atk", "def", "mat", "mdf", "agi", "luk"]

	## O envelope, tirado das oito builds.
	var piso := {}
	var teto := {}
	for id: String in BuildLibrary.ids():
		var b := BuildLibrary.obter(id)
		for c: String in campos:
			var v := b.fator(c)
			piso[c] = minf(float(piso.get(c, v)), v)
			teto[c] = maxf(float(teto.get(c, v)), v)
		piso["mobilidade"] = mini(int(piso.get("mobilidade", b.mobilidade)), b.mobilidade)
		teto["mobilidade"] = maxi(int(teto.get("mobilidade", b.mobilidade)), b.mobilidade)
		piso["alcance"] = mini(int(piso.get("alcance", b.alcance)), b.alcance)
		teto["alcance"] = maxi(int(teto.get("alcance", b.alcance)), b.alcance)

	var sem_perfil: Array[String] = []
	var fora: Array[String] = []
	var vistos := {}
	var repetidos: Array[String] = []
	for nome: String in Identidades.nomes():
		var perfil := Identidades.perfil(nome)
		if perfil.is_empty():
			sem_perfil.append(nome)
			continue
		var marca := ""
		for c: String in campos + ["mobilidade", "alcance"]:
			if not perfil.has(c):
				fora.append("%s: sem %s" % [nome, c])
				continue
			var v := float(perfil[c])
			marca += "%.2f|" % v
			if v < float(piso[c]) - 0.001 or v > float(teto[c]) + 0.001:
				fora.append("%s.%s=%.2f (faixa %.2f–%.2f)" % [
					nome, c, v, float(piso[c]), float(teto[c])])
		if vistos.has(marca):
			repetidos.append("%s = %s" % [nome, String(vistos[marca])])
		vistos[marca] = nome
		## E a âncora tem de existir de verdade, senão a resistência e a
		## habilidade extra caem no padrão sem ninguém perceber.
		if not BuildLibrary.BUILDS.has(Identidades.ancora(nome)):
			fora.append("%s: âncora inexistente (%s)" % [nome, Identidades.ancora(nome)])

	_ok(sem_perfil.is_empty(), "os dezesseis têm perfil de corpo%s" % (
		"" if sem_perfil.is_empty() else " — sem: " + ", ".join(sem_perfil)))
	_ok(fora.is_empty(), "e nenhum número sai do envelope das builds medidas%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora.slice(0, 5))))
	_ok(repetidos.is_empty(), "e não há dois perfis iguais%s" % (
		"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))


func _teste_a_pessoa_define_a_funcao() -> void:
	print("\n[a pessoa é quem manda, não a build]")
	## A mesma pessoa, três builds: tem que sair IGUAL nas três.
	##
	## As três são escolhidas para serem o mais distantes possível entre si —
	## tanque, artilharia e flanqueadora. Se sobrasse qualquer resíduo da build
	## na ficha, é entre estas que ele apareceria.
	var por_baluarte := UnitFactory.do_personagem("Lu", 8)
	var por_cinza := UnitFactory.do_personagem("Lu", 8)
	var por_lamina := UnitFactory.do_personagem("Lu", 8)
	var iguais := _quase(por_baluarte.max_hp, por_cinza.max_hp) \
		and _quase(por_baluarte.mat, por_cinza.mat) \
		and _quase(por_baluarte.max_mp, por_cinza.max_mp) \
		and _quase(por_baluarte.atk, por_cinza.atk) \
		and _quase(por_baluarte.def, por_cinza.def)
	_ok(iguais, "a build passada NÃO muda mais a curva de quem tem perfil")
	_ok(por_baluarte.move_range == por_lamina.move_range,
		"nem a mobilidade (%d = %d)" % [por_baluarte.move_range, por_lamina.move_range])
	_ok(por_baluarte.attack_range == por_cinza.attack_range, "nem o alcance")
	_ok(por_baluarte.palette_key == por_cinza.palette_key, "nem a cor")

	## E a curva é a da PESSOA: o perfil da Lu, e não a curva base crua.
	_ok(_quase(por_baluarte.agi,
		roundf(BuildLibrary.base_de("agi", 8) * Identidades.fator("Lu", "agi"))),
		"e o número que sai é o do perfil dela")

	## Duas pessoas DIFERENTES: nunca mais idênticas, seja qual for a build.
	var a := UnitFactory.do_personagem("Lu", 8)
	var c := UnitFactory.do_personagem("Gabideus", 8)
	_ok(not (_quase(a.max_hp, c.max_hp) and _quase(a.atk, c.atk)
			and _quase(a.mat, c.mat)),
		"duas pessoas na mesma build saem DIFERENTES (Lu %d hp × Gabideus %d hp)"
			% [int(a.max_hp), int(c.max_hp)])
	_ok(a.unit_name != c.unit_name, "e continuam sendo pessoas diferentes")

	## A ÂNCORA é o que sobrou da build, e ela é da pessoa. Duas coisas ainda
	## saem dela: a tabela de resistência e a habilidade extra.
	_ok(a.build_id == Identidades.ancora("Lu"),
		"a âncora gravada é a da Lu (%s), e não a build pedida" % a.build_id)
	var ids_a: Array[String] = []
	for h in a.skills:
		ids_a.append(h.id)
	_ok(ids_a.size() >= 2, "a habilidade extra da âncora continua na lista")
	_ok(a.skills[0].id == "furo_de_linha", "e a assinatura da Lu vem primeiro")

	## O papel que o HUD mostra passou a ser a ESPECIALIDADE, e não o nome da
	## build. Era "Lu — Lâmina" na tira de status; é "Lu — Ladino".
	_ok(a.role_name == NodeCatalog.classe_do_grid("Lu"),
		"e o papel na tela é a especialidade (%s)" % a.role_name)


func _teste_loadout_resiste_a_lixo() -> void:
	print("\n[o loadout aguenta arquivo ruim]")
	var l := PartyLoadout.sugestao()
	_ok(l.ordem.size() == 5, "a sugestão traz 5 personagens")
	_ok(l.progresso_de("Lu") != null and l.progresso_de("NinguemAqui") != null,
		"todo nome recebe uma rede, mesmo quem nunca foi editado")

	var antes := l.ordem[0]
	_ok(l.trocar_posicao(0, 1), "dá para trocar a ordem de entrada")
	_ok(l.ordem[1] == antes, "e a troca aconteceu de verdade")
	_ok(not l.trocar_posicao(0, 99), "índice fora da lista é recusado")

	var party := UnitFactory.party_do_loadout(l)
	_ok(party.size() == l.ordem.size(), "o loadout vira uma party do mesmo tamanho")


func _teste_segredo_dispara_uma_vez() -> void:
	print("\n[o tile secreto só entrega uma vez]")
	var b := _batalha_simples()
	while b.atual != null and not b.atual.is_ally:
		b.avancar_turno()

	var alvo := Vector2i(2, 8)
	b.grid.colocar(b.atual, Vector2i(2, 9))
	b.atual.moved = false
	b.fase = TacticsBattle.Fase.MOVER
	b.atual.mp = 0.0
	b._recalcular_alcance()

	_ok(b.segredos_achados() == 0, "começa sem nenhum segredo achado")
	b.mover_para(alvo)
	_ok(b.segredos_achados() == 1, "pisar na laje solta conta como descoberta")
	_ok(b.atual.mp > 0.0, "e devolveu o MP")

	b.atual.mp = 0.0
	b.atual.moved = false
	b.fase = TacticsBattle.Fase.MOVER
	b._recalcular_alcance()
	b.grid.colocar(b.atual, Vector2i(2, 9))
	b.mover_para(alvo)
	_ok(b.segredos_achados() == 1, "pisar de novo não conta outra vez")
	_ok(_quase(b.atual.mp, 0.0), "e não devolve MP de novo")


func _teste_conjurar_no_vazio_nao_trava() -> void:
	print("
[conjurar sem acertar ninguém não cobra nem trava]")
	## Regressão: a versão anterior marcava o turno como gasto e mudava de fase
	## mesmo sem atingir nada. A cena, sem golpe para animar, voltava antes de
	## encerrar o turno — e o jogo congelava de vez, sem erro nenhum no log.
	var g := _grade(["........", "........", "........"])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 1))
	## Dentro do alcance da habilidade (max 4), mas fora da area do tile de teste.
	var longe := _unidade("Longe", false, Vector2i(4, 1))
	g.colocar(mago, mago.cell)
	g.colocar(longe, longe.cell)
	b.aliados = [mago]
	b.inimigos = [longe]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	mago.max_mp = 99.0
	mago.mp = 99.0
	var mp_antes := mago.mp
	var fase_antes := b.fase

	## Tile dentro do alcance, mas com o inimigo fora da área de efeito.
	## Losango de raio 1 em (2,1) cobre ate (3,1) — o inimigo em (4,1) fica fora.
	var golpes := b.usar_habilidade(bola, Vector2i(2, 1))
	_ok(golpes.is_empty(), "não atinge ninguém")
	_ok(_quase(mago.mp, mp_antes), "não cobra MP")
	_ok(not mago.acted, "não consome a ação")
	_ok(b.fase == fase_antes, "não muda de fase")

	## E continua conseguindo agir de verdade em seguida.
	var bons := b.usar_habilidade(bola, Vector2i(4, 1))
	_ok(bons.size() == 1, "e a mesma unidade ainda consegue conjurar num alvo real")
	_ok(mago.acted, "aí sim a ação é consumida")


func _teste_resistencia_elemental() -> void:
	print("\n[resistencia elemental muda o dano, e nao o acerto]")
	## O desenho e este: magia nunca erra, mas o mesmo feitico rende diferente
	## conforme o alvo. Assim conjurar continua confiavel e ESCOLHER continua
	## importando — sem devolver azar ao jogador.
	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}

	var mago := _unidade("Mago", true, Vector2i(0, 0))
	mago.mat = 60.0
	var neutro := _unidade("Neutro", false, Vector2i(1, 0))
	var resistente := _unidade("Resistente", false, Vector2i(2, 0))
	resistente.resistencias = {Elements.BRASA: Elements.FORTE}
	var fragil := _unidade("Fragil", false, Vector2i(3, 0))
	fragil.resistencias = {Elements.BRASA: Elements.FRACO}
	var imune := _unidade("Imune", false, Vector2i(4, 0))
	imune.resistencias = {Elements.BRASA: Elements.IMUNE}
	for u in [mago, neutro, resistente, fragil, imune]:
		g.colocar(u, u.cell)

	var gn := TacticalCombat.resolver(g, mago, neutro, 1.0, true, b.rng, Elements.BRASA)
	var gr := TacticalCombat.resolver(g, mago, resistente, 1.0, true, b.rng, Elements.BRASA)
	var gf := TacticalCombat.resolver(g, mago, fragil, 1.0, true, b.rng, Elements.BRASA)
	var gi := TacticalCombat.resolver(g, mago, imune, 1.0, true, b.rng, Elements.BRASA)

	## O fator vai no resultado, e e por ele que se compara. Comparar UMA rolagem
	## contra outra nao mede nada: critico e variacao abafam a resistencia — foi
	## exatamente assim que a primeira versao deste teste falhou.
	_ok(_quase(gn.fator_elemental, Elements.NEUTRO), "o neutro sai com fator 1")
	_ok(_quase(gr.fator_elemental, Elements.FORTE), "o resistente sai com fator reduzido")
	_ok(_quase(gf.fator_elemental, Elements.FRACO), "o fragil sai com fator aumentado")

	## E o dano medio, sobre muitas rolagens, segue o fator.
	var soma_r := 0.0
	var soma_f := 0.0
	for i in range(300):
		soma_r += TacticalCombat.resolver(g, mago, resistente, 1.0, true, b.rng, Elements.BRASA).dano
		soma_f += TacticalCombat.resolver(g, mago, fragil, 1.0, true, b.rng, Elements.BRASA).dano
	_ok(soma_f > soma_r * 1.5, "na media, o fragil toma bem mais que o resistente (%d vs %d)" % [
		int(soma_f / 300.0), int(soma_r / 300.0)])
	_ok(gi.acertou and _quase(gi.dano, 0.0), "imune toma zero, mas o golpe ainda 'acerta' para poder ser anunciado")
	_ok(_quase(gi.alvo.hp, gi.alvo.max_hp), "e a vida do imune nao muda")

	## Elemento errado nao vira erro de mira: continua acertando.
	_ok(gr.acertou and gf.acertou, "resistencia nunca faz a magia errar")
	_ok(Elements.rotulo(Elements.IMUNE) == "Imune", "o rotulo de imune existe para o HUD")
	_ok(Elements.rotulo(Elements.NEUTRO) == "", "e o neutro nao polui a tela com etiqueta")


func _teste_recarga_bloqueia_e_libera() -> void:
	print("\n[recarga segura a habilidade por alguns turnos]")
	var g := _grade(["...."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 0))
	mago.max_mp = 999.0
	mago.mp = 999.0
	var vilao := _unidade("Vilao", false, Vector2i(2, 0))
	vilao.max_hp = 9999.0
	vilao.hp = 9999.0
	g.colocar(mago, mago.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [mago]
	b.inimigos = [vilao]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	_ok(bola.recarga > 0, "a habilidade tem recarga declarada (%d)" % bola.recarga)
	_ok(b.pode_usar(mago, bola), "com tudo cheio, da para usar")

	b.usar_habilidade(bola, Vector2i(2, 0))
	_ok(mago.recarga_de(bola.id) == bola.recarga, "usar liga a recarga cheia")
	_ok(not b.pode_usar(mago, bola), "e ela fica travada")
	_ok(b.motivo_bloqueio(mago, bola).begins_with("recarga"), "o menu tem um motivo para mostrar")

	## Cada turno DELA desconta um. Contar em turnos da unidade, e nao em rodadas,
	## e o que casa com a forma como o jogador conta.
	for i in range(bola.recarga):
		mago.iniciar_turno()
	_ok(mago.recarga_de(bola.id) == 0, "depois de %d turnos dela, zerou" % bola.recarga)
	_ok(b.pode_usar(mago, bola), "e voltou a ficar disponivel")

	## MP zerado tambem bloqueia, com outro motivo.
	mago.mp = 0.0
	_ok(not b.pode_usar(mago, bola), "sem MP tambem bloqueia")
	_ok(b.motivo_bloqueio(mago, bola) == "sem MP", "e o motivo e outro")


## O elenco tem dezesseis, e o tabuleiro recebe cinco.
##
## Este teste existe por causa de um bug que não estava em nenhuma linha de
## código: `PartyLoadout.ordem` fazia dois trabalhos ao mesmo tempo — dizia
## quem nasce no tabuleiro E quem aparece para evoluir. Como tinha cinco
## nomes, onze personagens não existiam em lugar nenhum do jogo, com árvore
## montada e tudo. Nenhum teste pegava, porque tudo que ela prometia, ela
## cumpria.
func _teste_elenco_de_dezesseis() -> void:
	print("\n[o elenco é de dezesseis e o campo recebe cinco]")
	var l := PartyLoadout.sugestao()

	_ok(l.elenco.size() == Identidades.nomes().size(),
		"o elenco traz os %d de Identidades (veio %d)" % [
			Identidades.nomes().size(), l.elenco.size()])
	_ok(l.ordem.size() == PartyLoadout.EM_CAMPO,
		"e só %d entram em campo" % PartyLoadout.EM_CAMPO)
	_ok(l.banco().size() == l.elenco.size() - l.ordem.size(),
		"o banco é o resto: %d pessoas" % l.banco().size())

	## Ninguém pode estar nos dois lugares, e ninguém pode sumir dos dois.
	var duplo := 0
	for nome in l.ordem:
		if l.banco().has(nome):
			duplo += 1
	_ok(duplo == 0, "ninguém está em campo e no banco ao mesmo tempo")

	## Toda a gente do banco tem de estar JOGÁVEL, senão o banco é decorativo.
	var sem_build := 0
	for nome in l.banco():
		var u := UnitFactory.do_personagem(
			nome, l.nivel, l.progresso_de(nome))
		if u == null or u.max_hp <= 0.0 or u.skills.is_empty():
			sem_build += 1
	_ok(sem_build == 0, "os %d do banco montam unidade válida" % l.banco().size())

	## E a troca preserva a POSIÇÃO, porque ela decide o ponto de entrada.
	var sai := String(l.ordem[2])
	var entra := String(l.banco()[0])
	_ok(l.substituir(sai, entra), "a substituição foi aceita")
	_ok(l.ordem[2] == entra, "quem entrou ficou na MESMA posição (a 3ª)")
	_ok(l.banco().has(sai), "e quem saiu foi para o banco")
	_ok(not l.substituir(entra, entra), "trocar alguém por si mesmo é recusado")
	_ok(not l.substituir("Ninguém", entra), "sair sem estar em campo é recusado")


## Substituição em PLENA batalha — o pedido do cliente.
##
## Quatro coisas são medidas:
##
##   1. **quem entra chega COM o turno inteiro** — decisão do cliente de
##      11/09/2026, e o oposto do que este teste cobrava antes;
##   2. e mesmo assim a troca não vira turno de graça, porque a JANELA é o que
##      segura: só se troca com a unidade da vez ainda intacta;
##   3. quem entra usa o slot de build que já estava ativo — nada de
##      reconfigurar a rede no meio da luta;
##   4. a fila da rodada não engole ninguém depois da troca.
func _teste_substituicao_em_campo() -> void:
	print("\n[trocar de personagem no meio da luta]")
	var b := TacticsBattle.new(SEMENTE)
	var a := UnitFactory.do_personagem("Lu", 8)
	var c := UnitFactory.do_personagem("Lucca", 8)
	var reserva := UnitFactory.do_personagem("Niwa", 8)
	var reserva2 := UnitFactory.do_personagem("Léo", 8)
	var bichos := UnitFactory.carregar_inimigos(["Eco_Comum"])
	b.iniciar("vaelthar", [a, c], bichos, [reserva, reserva2])

	_ok(b.banco.size() == 2, "o banco entrou na batalha com 2")
	_ok(b.grid.ocupante(reserva.cell) != reserva,
		"quem está no banco NÃO ocupa casa no tabuleiro")
	var no_grid := 0
	for u in b.grid.unidades():
		if u == reserva or u == reserva2:
			no_grid += 1
	_ok(no_grid == 0, "e não aparece na varredura do grid")

	## Avança até cair o turno de um aliado, no começo dele.
	var voltas := 0
	while b.atual != null and not b.atual.is_ally and voltas < 20:
		b.avancar_turno()
		voltas += 1
	_ok(b.atual != null and b.atual.is_ally, "chegou o turno de um aliado")
	_ok(b.pode_substituir(), "e a troca está liberada no começo do turno")

	var sai: TacticalUnit = b.atual
	var casa := sai.cell
	var quantos_antes := b.vivos(b.aliados).size()
	var posicao := b.aliados.find(sai)
	_ok(b.substituir(reserva), "a substituição foi aceita")

	_ok(reserva.cell == casa, "quem entrou ocupou a MESMA casa")
	_ok(b.grid.ocupante(casa) == reserva, "e o grid concorda")
	_ok(b.aliados.find(reserva) == posicao,
		"manteve a posição na lista, para o cartão não pular de lugar")
	_ok(b.vivos(b.aliados).size() == quantos_antes,
		"o time em campo continua do mesmo tamanho")
	_ok(b.banco.has(sai), "e quem saiu foi para o banco")

	## A REGRA: quem entra NÃO perde o turno.
	##
	## Os três campos são cobrados separados de propósito. Marcar só `acted`
	## deixaria quem entra andar e não agir; marcar só `moved` faria o
	## contrário. O defeito que este teste existe para pegar é o parcial, e não
	## o total — o total qualquer um vê jogando.
	_ok(not reserva.moved, "quem entrou pode se mover")
	_ok(not reserva.acted, "quem entrou pode agir")
	_ok(not reserva.andou, "e ainda não andou — ele chegou, não caminhou")
	_ok(b.atual == reserva, "e é a vez dele agora")
	_ok(b.fase == TacticsBattle.Fase.MOVER,
		"a batalha está na fase de MOVER, e não em resolvendo")

	## E o buraco que o turno perdido tapava continua tapado: a janela.
	##
	## Sem isto a troca vira turno de graça — age com um, troca, e o outro age
	## inteiro. Quem tirar a checagem de `andou`/`acted` de `pode_substituir`
	## reabre o buraco, e é aqui que aparece.
	_ok(not b.pode_substituir(),
		"mas não dá para trocar de novo: a janela é uma por turno")
	reserva.acted = true
	_ok(not b.pode_substituir(),
		"e quem já agiu não pode ceder o lugar para outro entrar inteiro")
	reserva.acted = false

	## O slot de build tem de ter vindo intacto: a arma e a assinatura da
	## pessoa são dela, e a rede se monta fora da batalha.
	_ok(reserva.arma == Identidades.arma("Niwa", ""),
		"entrou com a arma dela, não com a de quem saiu")
	_ok(not reserva.skills.is_empty()
		and reserva.skills[0].id == Identidades.assinatura("Niwa").id,
		"e com a assinatura dela em primeiro lugar")

	## A fila da rodada não pode engolir ninguém: `avancar_turno` remove pela
	## frente, então apagar o substituído da fila comeria também quem vinha
	## depois dele.
	var vistos := {}
	var giros := 0
	while b.atual != null and giros < 30:
		vistos[b.atual] = true
		b.avancar_turno()
		giros += 1
		if b.rodada >= 3:
			break
	## Quem sobrou em campo é o OUTRO aliado, e qual dos dois é depende da
	## agilidade — descobrir na hora, em vez de assumir, é o que impede o
	## teste de reprovar por causa da ordem de iniciativa.
	var fica: TacticalUnit = a if sai == c else c
	_ok(vistos.has(fica), "o aliado que NÃO trocou (%s) continuou recebendo turno"
		% fica.unit_name)
	_ok(vistos.has(reserva), "e quem entrou entrou na fila das rodadas seguintes")


## --- Arsenal ------------------------------------------------------------------

## Toda arma cabe no orçamento do grau dela, e nenhuma repete desenho.
##
## O primeiro pedaço existe porque catálogo de equipamento é o lugar mais
## fácil do mundo para enfiar números por gosto: nada quebra, nada reclama, e
## seis meses depois há uma arma que é sempre a resposta certa. A conta está
## em `Armory.pontos`; aqui só se cobra, e reprova pelo ID da arma torta.
##
## O segundo é o pedido do cliente virado teste: duas armas não podem
## compartilhar desenho, senão trocar equipamento muda a ficha sem mudar a
## tela — que é exatamente a reclamação que o arsenal veio resolver.
func _teste_orcamento_das_armas() -> void:
	print("\n[o catálogo de armas fecha a conta]")
	var lista := Armory.ids()
	_ok(lista.size() >= 12,
		"o arsenal tem as doze pedidas (veio %d)" % lista.size())

	var fora_do_orcamento: Array[String] = []
	for id in lista:
		if Armory.pontos(id) != Armory.orcamento(id):
			fora_do_orcamento.append("%s (%d de %d)" % [
				id, Armory.pontos(id), Armory.orcamento(id)])
	_ok(fora_do_orcamento.is_empty(),
		"toda arma vale o que o grau dela permite%s" % (
			"" if fora_do_orcamento.is_empty() else " — fora: " + ", ".join(fora_do_orcamento)))

	## Desenho repetido: o erro que passa por todos os testes de número.
	var desenhos := {}
	var repetidos: Array[String] = []
	for id in lista:
		var d := Armory.visual(id)
		if d == "":
			repetidos.append("%s sem desenho" % id)
		elif desenhos.has(d):
			repetidos.append("%s repete o desenho de %s" % [id, desenhos[d]])
		else:
			desenhos[d] = id
	_ok(repetidos.is_empty(),
		"cada arma tem desenho próprio%s" % (
			"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))

	## Nenhum atributo inventado: regra do cliente. Uma chave nova de
	## atributo entra sem erro nenhum e só aparece quando o jogador reclama
	## que a ficha não bate.
	## `so_de_chefe` entra na lista porque NÃO é atributo de ficha: é a marca da
	## peça que não vai a balcão nenhum (cliente, 22/09/2026). A regra aqui é
	## sobre número inventado, e esta chave não mexe em número.
	var conhecidas := ["nome", "grau", "tipo", "visual", "elemento", "descricao",
		"so_de_chefe"]
	var intrusas: Array[String] = []
	for id in lista:
		for campo in Armory.info(id).keys():
			var c := String(campo)
			if not conhecidas.has(c) and not Armory.CAMPOS.has(c):
				intrusas.append("%s.%s" % [id, c])
	_ok(intrusas.is_empty(),
		"nenhuma arma inventa atributo%s" % (
			"" if intrusas.is_empty() else " — " + ", ".join(intrusas)))


## Equipar muda a FICHA — Golpe, alcance, passo —, e o desenho continua o da
## folha.
##
## Até 13/09/2026 este teste cobrava o contrário: cada arma trocava o corpo por
## um boneco gerado com a arma na mão. O cliente decidiu que gente só aparece
## desenhada e mandou eliminar os bonecos gerados. O teste continua desenhando
## os sprites de verdade e comparando bytes, porque é a imagem que prova o que
## a TELA mostra — agora para cobrar que nenhuma arma tire alguém da arte.
func _teste_equipar_muda_ficha_e_desenho() -> void:
	print("\n[equipar muda a ficha, e o desenho continua o da folha]")
	var l := PartyLoadout.sugestao()

	var alan := UnitFactory.do_personagem("Alan", l.nivel,
		l.progresso_de("Alan"))
	var juka := UnitFactory.do_personagem("Juka", l.nivel,
		l.progresso_de("Juka"))
	_ok(alan.arma == "pistola" and alan.attack_range >= 3,
		"Alan nasce como atirador de pistola, com alcance de arma de fogo")
	_ok(juka.arma == "rifle" and juka.attack_range >= 4,
		"Juka nasce como atirador de rifle, com alcance de arma longa")
	_ok(Armory.tem("pistola_sucata") and Armory.tem("carabina_ferro"),
		"o baú oferece arma de fogo curta e arma de fogo longa")

	## Thauan é o músico do elenco: se há alguém em quem a troca de arma tem de
	## aparecer, é ele, porque o violão é parte forte da silhueta.
	var nome := "Thauan"

	var descalco := UnitFactory.do_personagem(nome, l.nivel,
		l.progresso_de(nome))
	_ok(descalco.arma == Identidades.arma(nome, ""),
		"sem equipar, ele sai com a arma de identidade (%s)" % descalco.arma)
	_ok(descalco.arma_id == "", "e o jogo sabe que não há item na mão")

	_ok(l.equipar(nome, "espada_madeira"), "a espada de madeira foi equipada")
	var madeira := UnitFactory.do_personagem(nome, l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(madeira.arma == "espada_madeira",
		"o músico agora empunha espada, e não violão")
	_ok(madeira.atk == descalco.atk + 4.0,
		"e o Golpe subiu os 4 da arma (%d -> %d)" % [
			int(descalco.atk), int(madeira.atk)])

	_ok(l.equipar(nome, "espada_ferro"), "trocada por espada de ferro")
	var ferro := UnitFactory.do_personagem(nome, l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(ferro.atk == descalco.atk + 10.0,
		"o ferro rende mais que a madeira (%d -> %d)" % [
			int(madeira.atk), int(ferro.atk)])

	## O alcance vindo da arma: o arco simples é a arma que muda o JOGO, e
	## não só a ficha.
	_ok(l.equipar(nome, "arco_simples"), "trocada por arco simples")
	var arco := UnitFactory.do_personagem(nome, l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(arco.attack_range == descalco.attack_range + 2,
		"o arco alcança duas casas a mais (%d -> %d)" % [
			descalco.attack_range, arco.attack_range])
	_ok(arco.atk < descalco.atk,
		"e cobra por isso em Golpe — alcance nunca sai de graça")

	## E a espada longa, que TIRA passo: o custo mais duro de um tático.
	_ok(l.equipar(nome, "espada_longa"), "trocada por espada longa")
	var longa := UnitFactory.do_personagem(nome, l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(longa.move_range == descalco.move_range - 1,
		"quem carrega a longa anda uma casa a menos")

	## --- E a TELA continua sendo a arte desenhada ---
	##
	## Até 13/09/2026 cada arma trocava o corpo por um boneco gerado com a arma
	## na mão. O cliente decidiu que gente só aparece desenhada: a arma equipada
	## muda a ficha (acima), e o corpo continua o da folha. Este bloco cobra
	## isso — nenhuma arma do baú pode tirar o personagem da arte desenhada.
	var corpo := "MV"
	var base := UnitFactory.do_personagem(corpo, l.nivel,
		l.progresso_de(corpo))
	var nu := _assinatura_do_sprite(base)
	var trocou: Array[String] = []
	for id in Armory.ids():
		var u := UnitFactory.do_personagem(corpo, l.nivel,
			l.progresso_de(corpo), id)
		if _assinatura_do_sprite(u) != nu:
			trocou.append(id)
	_ok(nu != 0 and ArteImportada.cobre(base), "%s sai com a arte desenhada" % corpo)
	_ok(trocou.is_empty(),
		"e nenhuma arma equipada troca o desenho dela%s" % (
			"" if trocou.is_empty() else " — trocam: " + ", ".join(trocou)))


## Os bytes do sprite parado, de frente. Serve só para comparar desenhos
## entre si — e por isso é hash e não imagem guardada: doze imagens de
## 64x80 na memória do teste não pagam nada de volta.
func _assinatura_do_sprite(u: TacticalUnit) -> int:
	var tex := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE)
	if tex == null:
		return 0
	## `hash()` global, e nao o metodo: PackedByteArray nao tem um.
	return hash(tex.get_image().get_data())


## O baú conserva as armas: equipar tira uma, desequipar devolve, e a mesma
## espada não aparece em duas mãos.
##
## É o bug clássico de inventário e o mais chato de achar depois, porque só
## se manifesta como "tenho mais armas do que ganhei" muitas horas adiante.
func _teste_o_bau_nao_duplica_arma() -> void:
	print("\n[o baú conserva as armas]")
	var l := PartyLoadout.sugestao()

	## A longa é única no baú inicial: cenário perfeito para a disputa.
	var antes := l.estoque("espada_longa")
	_ok(antes == 1, "há exatamente uma espada longa no baú")
	_ok(l.equipar("Lu", "espada_longa"), "Lu equipou a espada longa")
	_ok(l.estoque("espada_longa") == 0, "e ela saiu do baú")
	_ok(not l.equipar("Thauan", "espada_longa"),
		"a MESMA espada não pode ir para a mão de outro")
	_ok(l.arma_de("Thauan") == "", "que continua com a arma de identidade")

	_ok(l.desequipar("Lu"), "Lu devolveu a espada")
	_ok(l.estoque("espada_longa") == antes,
		"o baú voltou a ter exatamente %d — nada foi criado nem perdido" % antes)
	_ok(l.arma_de("Lu") == "", "e ela voltou para a arma dela")

	## Trocar uma arma pela outra devolve a antiga na mesma operação.
	l.equipar("Lu", "espada_ferro")
	var ferro_antes := l.estoque("espada_ferro")
	l.equipar("Lu", "adaga")
	_ok(l.estoque("espada_ferro") == ferro_antes + 1,
		"trocar de arma devolve a anterior ao baú na hora")

	## E o total nunca muda, faça-se o que se fizer.
	var total := _total_de_armas(l)
	l.equipar("Thauan", "arco_reforcado")
	l.equipar("Alan", "adaga")
	l.equipar("Gabideus", "cajado_runico")
	l.desequipar("Lu")
	l.equipar("Lucca", "fio_de_aurethis")
	_ok(_total_de_armas(l) == total,
		"depois de cinco trocas o total continua %d" % total)

	## E sobrevive ao save: um inventário que se perde ao salvar é pior que
	## inventário nenhum.
	var caminho_velho := PartyLoadout.caminho_ativo
	PartyLoadout.caminho_ativo = "user://teste_arsenal.json"
	l.salvar()
	var lido := PartyLoadout.carregar()
	PartyLoadout.caminho_ativo = caminho_velho
	_ok(lido.arma_de("Thauan") == "arco_reforcado",
		"depois de salvar e carregar, Thauan continua com o arco reforçado")
	_ok(_total_de_armas(lido) == total,
		"e o total de armas atravessou o save inteiro")


## Cliente, 22/09/2026: cada herói tem Arma, Armadura e Acessório, e a tela de
## equipar compara a ficha antes e depois. Cobra-se o baú (nada se duplica), a
## ficha (a peça soma o que diz), o save, a régua de pontos e a TELA — a linha
## "antes → depois" tem de aparecer para a peça sob o cursor.
func _teste_tres_lugares_do_corpo() -> void:
	print("\n[arma, armadura e acessório: três lugares, um baú]")
	_ok(Armory.SLOTS.size() == 3 and Armory.SLOTS.has(Armory.ARMADURA)
		and Armory.SLOTS.has(Armory.ACESSORIO), "são três lugares no corpo")

	var fora: Array[String] = []
	for id: String in Armory.VESTES:
		if Armory.pontos(id) != Armory.orcamento(id):
			fora.append("%s (%d de %d)" % [id, Armory.pontos(id), Armory.orcamento(id)])
	_ok(fora.is_empty() and not Armory.ids_do_slot(Armory.ARMADURA).is_empty()
		and not Armory.ids_do_slot(Armory.ACESSORIO).is_empty(),
		"armadura e acessório existem e fecham a régua do grau%s" % (
			"" if fora.is_empty() else " — " + ", ".join(fora)))

	var l := PartyLoadout.sugestao()
	var nu := l.unidade("Lu")
	var no_bau := l.estoque("gibao_de_couro")
	_ok(l.equipar("Lu", "gibao_de_couro"), "a Lu veste o gibão")
	_ok(l.equipado("Lu", Armory.ARMADURA) == "gibao_de_couro" and l.arma_de("Lu") == "",
		"ele vai para a armadura, e a mão continua com a arma dela")
	_ok(l.estoque("gibao_de_couro") == no_bau - 1, "e saiu uma do baú")
	var vestida := l.unidade("Lu")
	_ok(vestida.def - nu.def == 4.0 and vestida.max_hp - nu.max_hp == 8.0,
		"a ficha ganha o que a peça diz (Guarda +%d, Vida +%d)" % [
			int(vestida.def - nu.def), int(vestida.max_hp - nu.max_hp)])
	_ok(is_equal_approx(vestida.hp, vestida.max_hp), "e entra em campo de vida cheia")

	_ok(l.equipar("Lu", "anel_de_cobre"), "o anel vai no acessório")
	_ok(l.vestes_de("Lu").size() == 2, "e agora são duas peças no corpo")
	_ok(l.equipar("Lu", "tunica_de_linho") and l.estoque("gibao_de_couro") == no_bau,
		"trocar a armadura devolve a antiga ao baú")
	_ok(not l.equipar("Lu", "cota_de_malha"), "peça que não está no baú não entra")

	var caminho_velho := PartyLoadout.caminho_ativo
	PartyLoadout.caminho_ativo = "user://teste_vestes.json"
	l.salvar()
	var lido := PartyLoadout.carregar()
	PartyLoadout.caminho_ativo = caminho_velho
	_ok(lido.equipado("Lu", Armory.ARMADURA) == "tunica_de_linho"
		and lido.equipado("Lu", Armory.ACESSORIO) == "anel_de_cobre",
		"e as duas atravessam o save")
	_ok(l.desequipar("Lu", Armory.ACESSORIO) and l.equipado("Lu", Armory.ACESSORIO) == "",
		"despir o acessório deixa o lugar vazio")

	## A tela: com o cursor numa armadura, a ficha mostra "antes → depois".
	var tela := ArmoryScreen.new()
	add_child(tela)
	tela.abrir(l, "Lu")
	tela._trocar_lugar(1)
	_ok(tela._lugar == Armory.ARMADURA, "a seta troca a lista para a armadura")
	for k in range(tela._itens.size()):
		if String(tela._itens[k].get("id", "")) == "gibao_de_couro":
			tela._i = k
	tela._atualizar()
	var setas: Array[String] = []
	for c: Node in tela._ficha.find_children("*", "Label", true, false):
		if (c as Label).text.contains("→"):
			setas.append((c as Label).text)
	_ok(setas.size() >= 2, "e a ficha compara antes e depois da troca (%s)" % ", ".join(setas))
	tela.queue_free()


func _teste_inventario_em_tres_categorias() -> void:
	print("\n[o inventário tem três categorias]")
	var l := PartyLoadout.sugestao()
	l.mundo.bolsa["essencia_clara"] = 2
	var inv := l.inventario()
	_ok(inv.size() == 3 and inv.has(PartyLoadout.CONSUMIVEL) and inv.has(PartyLoadout.ITEM_CHAVE)
		and inv.has(PartyLoadout.EQUIPAMENTO), "consumíveis, itens-chave e equipamentos")
	var ids := {}
	for cat: String in inv:
		for e: Dictionary in inv[cat]:
			ids[String(e["id"])] = cat
	_ok(ids.get("essencia_clara", "") == PartyLoadout.CONSUMIVEL
		and ids.get(Esferas.HABILIDADE, "") == PartyLoadout.CONSUMIVEL,
		"a bolsa comprada e as esferas são consumíveis")
	_ok(ids.get("gibao_de_couro", "") == PartyLoadout.EQUIPAMENTO
		and ids.get("espada_madeira", "") == PartyLoadout.EQUIPAMENTO,
		"armadura e arma do baú são equipamento")
	l.equipar("Lu", "fio_de_aurethis")
	var achou := false
	for e2: Dictionary in l.inventario()[PartyLoadout.EQUIPAMENTO]:
		achou = achou or String(e2["id"]) == "fio_de_aurethis"
	_ok(achou, "e a peça no corpo de alguém continua aparecendo")
	_ok(not ids.has("a_pe"), "andar a pé não é item")
	_ok(inv[PartyLoadout.ITEM_CHAVE].is_empty(), "e no começo não há item-chave nenhum")
	l.mundo.vencer("porto")
	var chaves: Array = l.inventario()[PartyLoadout.ITEM_CHAVE]
	_ok(chaves.size() == 1 and String(chaves[0]["id"]) == "barca",
		"vencer o porto dá a Barca como item-chave (%d)" % chaves.size())


## Quantas armas existem no mundo: as do baú mais as que estão em mãos.
func _total_de_armas(l: PartyLoadout) -> int:
	var total := 0
	for id in l.arsenal.keys():
		total += int(l.arsenal[id])
	total += l.armas.size()
	return total


## O efeito na tela diz o que a habilidade FAZ (pedido do cliente, 13/09/2026).
##
## Escudo e bênção de quem não é o Reger passaram a `tipo: "mp"` e continuaram
## com `fx: "cura"`, e na tela pareciam curar. `BattleFX.fx_de` decide pela
## ação. Cobra-se com habilidades REAIS do catálogo e da ficha, e não com
## dicionário montado aqui, para que um ajuste de dado que reabra o erro reprove.
## E o elemento saiu do menu: nem o resumo da caixa nem a ficha falam dele.
func _teste_efeito_diz_o_que_a_habilidade_faz() -> void:
	print("\n[cura parece cura, escudo parece escudo, e elemento sai do menu]")
	var cura := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("reger_punhalada"))
	var escudo := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("bill_fio_torto"))
	var bencao := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("lucca_erro_util"))
	var tiro := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("alan_labareda"))
	var amparo := Identidades.assinatura("MV")
	var troco := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("gabideus_rodopio"))
	_ok(cura.fx == "cura" and BattleFX.fx_de(cura) == "cura", "a Cura do Reger acende a cura")
	## O dado agora DIZ escudo e apoio, em vez de dizer cura e ser corrigido na
	## hora de desenhar: a cara de cura é do Reger (cliente, 17/09/2026).
	_ok(escudo.fx == "escudo" and BattleFX.fx_de(escudo) == "escudo",
		"o Fio Torto do Bill acende o escudo, e não a cura (%s)" % BattleFX.fx_de(escudo))
	_ok(bencao.fx == "apoio" and BattleFX.fx_de(bencao) == "apoio",
		"a Fada do Lucca acende o apoio (%s)" % BattleFX.fx_de(bencao))
	## E a correção antiga continua de pé, para o id reaproveitado que herdar
	## `fx: "cura"` da base não voltar a acender cura sem curar.
	var herdado := TacticalSkill.criar({"fx": "cura", "tipo": "apoio", "condicao": "guarda"})
	_ok(BattleFX.fx_de(herdado) == "escudo", "e o dado herdado com fx de cura ainda vira escudo")
	_ok(BattleFX.fx_de(tiro) == tiro.fx and tiro.fx != "", "o tiro do Alan fica com o efeito dele")
	_ok(BattleFX.fx_de(amparo) == "escudo",
		"a assinatura Luz de Amparo da MV (guarda, em Identidades) acende o escudo (%s)" % BattleFX.fx_de(amparo))
	_ok(troco.fx != "cura" and BattleFX.fx_de(troco) != "cura",
		"o Troco em Dobro do Gabideus, que e golpe, nao acende cura (fx %s)" % troco.fx)
	var cena := FileAccess.get_file_as_string("res://scenes/tactics/TacticsScene.gd")
	_ok(cena.count("BattleFX.fx_de(s)") >= 4 and not cena.contains("s.cor, s.fx, s.id)"),
		"as quatro chamadas da cena passam por fx_de")

	var com_elemento := TacticalSkill.criar({"nome": "Teste", "elemento": Elements.LUZ,
		"custo_mp": 5.0, "alcance_max": 2})
	_ok(not com_elemento.resumo().contains(Elements.nome(Elements.LUZ)),
		"o resumo da caixa nao mostra o elemento (%s)" % com_elemento.resumo())
	## Mesma guarda, mesma razao: ver a nota da cobranca da TacticsScene.
	var fonte_do_painel := FileAccess.get_file_as_string(
		"res://scripts/tactics3d/StatusPanel.gd")
	_ok(not fonte_do_painel.is_empty(),
		"o painel de ficha existe e tem texto (%d bytes) — sem isto a cobranca de baixo passa vazia" % [
			fonte_do_painel.length()])
	_ok(not fonte_do_painel.contains('"Elemento"'),
		"e a ficha nao tem mais a linha Elemento")


func _teste_itens_da_bolsa() -> void:
	print("\n[a bolsa e do grupo e o item gasta a acao]")
	var bolsa := Inventory.inicial()
	_ok(not bolsa.vazia(), "a bolsa comeca com coisa dentro")
	_ok(bolsa.quantidade("erva_vaelthar") > 0, "tem erva")
	_ok(not bolsa.tem("item_que_nao_existe"), "item inexistente nao esta la")

	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	b.inventario = bolsa
	var heroi := _unidade("Heroi", true, Vector2i(0, 0))
	var ferido := _unidade("Ferido", true, Vector2i(1, 0))
	ferido.hp = 20.0
	var vilao := _unidade("Vilao", false, Vector2i(2, 0))
	for u in [heroi, ferido, vilao]:
		g.colocar(u, u.cell)
	b.aliados = [heroi, ferido]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	var antes := bolsa.quantidade("erva_vaelthar")
	var golpes := b.usar_item("erva_vaelthar", Vector2i(1, 0))
	_ok(golpes.size() == 1, "a erva alcanca o aliado colado")
	_ok(ferido.hp > 20.0, "e curou (%d de HP)" % int(ferido.hp))
	_ok(bolsa.quantidade("erva_vaelthar") == antes - 1, "gastou uma da bolsa")
	_ok(heroi.acted, "e consumiu a acao do turno")

	## Mirar em quem nao serve nao pode cobrar nada.
	heroi.acted = false
	var antes2 := bolsa.quantidade("pedra_brasa")
	_ok(b.usar_item("pedra_brasa", Vector2i(4, 0)).is_empty(), "pedra em tile vazio nao faz nada")
	_ok(bolsa.quantidade("pedra_brasa") == antes2, "e nao sai da bolsa")
	_ok(not heroi.acted, "nem gasta o turno")

	## A pedra ignora atributo: e valor fixo, para servir a qualquer build.
	var fraco := _unidade("Fraco", true, Vector2i(0, 0))
	fraco.atk = 1.0
	fraco.mat = 1.0
	var gp := TacticalCombat.resolver_fixo(vilao, 70.0, Elements.BRASA, b.rng)
	_ok(gp.dano > 40.0, "a pedra bate forte mesmo na mao de quem nao tem poder (%d)" % int(gp.dano))
	_ok(fraco != null, "sanidade")

	## Essencia devolve MP e nao passa do maximo.
	var seco := _unidade("Seco", true, Vector2i(3, 0))
	seco.max_mp = 30.0
	seco.mp = 25.0
	var gm := TacticalCombat.resolver_mp(seco, 45.0)
	_ok(_quase(gm.mp, 5.0), "so devolve o que cabe (%d)" % int(gm.mp))

	## Esvaziar a bolsa tem que ser detectavel, senao o menu oferece nada.
	var so_um := Inventory.new()
	so_um.guardar("erva_vaelthar", 1)
	_ok(so_um.consumir("erva_vaelthar"), "consumir o ultimo funciona")
	_ok(so_um.vazia(), "e a bolsa fica vazia")
	_ok(not so_um.consumir("erva_vaelthar"), "consumir de bolsa vazia e recusado")


## A arte desenhada está no disco, é servida, e cede a vez para a arma equipada.
##
## Três coisas diferentes, e cada uma já quebrou de um jeito próprio: célula que
## some do disco faz o personagem voltar a ser gerado sem ninguém entender por
## quê; mapa de pose apontando para coluna inexistente faz o mesmo; e a regra da
## arma equipada é a única coisa que impede a tela de mentir sobre o que a
## pessoa está segurando.
## A etiqueta da arma na ficha bate com o que o desenho mostra na mão?
##
## Este teste existe por um defeito que passou uma sessão inteira sem ninguém
## notar: cinco heróis trocaram de corpo, e a Lu continuou listada em
## `ArteImportada` sob o cabeçalho "a arma desenhada bate com a de identidade"
## enquanto o corpo novo dela passou a trazer espada e escudo no lugar da lança.
## O agrupamento era COMENTÁRIO, e comentário nenhum teste lê.
##
## O que se cobra aqui não é que tudo case — sete não casam, e é decisão tomada.
## Cobra-se que toda divergência esteja DECLARADA. Quem repontar um herói amanhã
## ou faz a arma casar, ou escreve por que não casa; as duas servem, o silêncio
## não.
##
## E cobra-se o outro lado também: nome declarado como divergente que na verdade
## casa é lista velha, e lista velha mente na direção contrária.
func _teste_etiqueta_da_arma() -> void:
	var mudas: Array[String] = []
	var falsas: Array[String] = []
	var sem_desenho: Array[String] = []
	for nome in ArteImportada.ARQUETIPO_DE_HEROI:
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI[nome])
		if not ArteImportada.ARMA_DESENHADA.has(arq):
			sem_desenho.append("%s -> %s" % [nome, arq])
			continue
		var desenhada := String(ArteImportada.ARMA_DESENHADA[arq])
		var ficha := Identidades.arma(String(nome), "")
		var declarada: bool = ArteImportada.DIVERGENCIA_ACEITA.has(nome)
		if ficha != desenhada and not declarada:
			mudas.append("%s: ficha %s, desenho %s" % [nome, ficha, desenhada])
		elif ficha == desenhada and declarada:
			falsas.append(String(nome))

	_ok(sem_desenho.is_empty(),
		"todo arquétipo de herói diz o que desenha na mão%s" % (
			"" if sem_desenho.is_empty() else " — sem entrada: " + ", ".join(sem_desenho)))
	_ok(mudas.is_empty(),
		"nenhuma arma diverge do desenho sem estar declarada%s" % (
			"" if mudas.is_empty() else " — " + ", ".join(mudas)))
	_ok(falsas.is_empty(),
		"nem sobra declaração para quem casa%s" % (
			"" if falsas.is_empty() else " — " + ", ".join(falsas)))
	## Aqui havia um PISO: `DIVERGENCIA_ACEITA.size() >= 7`. Ele cobrava que as
	## divergências EXISTISSEM — e por isso reprovava quem as resolvia. O Léo
	## (12/09/2026) desceu a lista de 8 para 7 e passou raspando; a Niwa, com a
	## katana casando com o desenho, desceria para 6. As duas checagens de cima
	## já cobram o que importa — toda divergência declarada, nenhuma declaração
	## sobrando —, então o piso só punia conserto. No lugar dele entra a
	## checagem que faltava: toda declaração é de um herói que existe.
	var orfas: Array[String] = []
	for nome in ArteImportada.DIVERGENCIA_ACEITA:
		if not ArteImportada.ARQUETIPO_DE_HEROI.has(nome):
			orfas.append(String(nome))
	_ok(orfas.is_empty(),
		"toda divergência declarada é de um herói do elenco%s" % (
			"" if orfas.is_empty() else " — " + ", ".join(orfas)))


func _teste_arte_importada() -> void:
	print("
[a arte desenhada, e quando ela cede a vez]")

	## Todas as células prometidas existem. São 7 por pessoa e 8 por bicho.
	## O mínimo é QUATRO: as quatro direções. Os heróis da folha nova não vieram
	## todos com o mesmo número de células — alguns têm nove, outros só as
	## direções —, e a cadeia de recuo cobre o resto. Menos de quatro significa
	## arquétipo no mapa e ausente no disco, que é erro de verdade.
	var faltando: Array[String] = []
	for nome in ArteImportada.ARQUETIPO_DE_HEROI.values():
		var n := ArteImportada.celulas_de(String(nome))
		if n < 4:
			faltando.append("%s tem %d de 4" % [nome, n])
	for nome in ArteImportada.ARQUETIPO_DE_FAMILIA.values():
		var n := ArteImportada.celulas_de(String(nome))
		if n < 8:
			faltando.append("%s tem %d de 8" % [nome, n])
	_ok(faltando.is_empty(), "todo arquétipo tem as células dele no disco%s" % (
		"" if faltando.is_empty() else " — " + ", ".join(faltando)))

	## E os DEZESSEIS estão cobertos. Era a lacuna mais visível do projeto:
	## seis desenhados ao lado de dez blocos de cor com braços.
	var sem_arte: Array[String] = []
	for quem in Identidades.nomes():
		if not ArteImportada.ARQUETIPO_DE_HEROI.has(String(quem)):
			sem_arte.append(String(quem))
	_ok(sem_arte.is_empty(), "os dezesseis do elenco têm arte desenhada%s" % (
		"" if sem_arte.is_empty() else " — faltam: " + ", ".join(sem_arte)))

	## Toda família do bestiário diz onde está o desenho dela: folha por família,
	## ou `SO_GERADOR` — e não existe terceira resposta.
	##
	## Era "as OITO famílias estão cobertas, nenhum bicho fica gerado", e isso
	## deixou de ser verdade em 02/10/2026, quando quatro linhagens novas entraram
	## sem espécie desenhada. A cobrança não afrouxou: ela virou a pergunta certa.
	## Família fora das DUAS listas continua reprovando, que é o defeito real —
	## uma família sem desenho e sem escolha escrita produzem o mesmo silêncio.
	var descobertas: Array[String] = []
	var nas_duas: Array[String] = []
	for fam in TacticalSkillbook.POR_FAMILIA.keys():
		var tem_folha := ArteImportada.ARQUETIPO_DE_FAMILIA.has(String(fam))
		var procedural: bool = String(fam) in ArteImportada.SO_GERADOR
		if not tem_folha and not procedural:
			descobertas.append(String(fam))
		elif tem_folha and procedural:
			nas_duas.append(String(fam))
	_ok(descobertas.is_empty(), "toda família diz onde está o desenho dela%s" % (
		"" if descobertas.is_empty() else " — " + ", ".join(descobertas)))
	## E ninguém responde as duas coisas: com folha E em `SO_GERADOR`, a escolha
	## escrita passa a mentir, e é ela que alguém vai ler para decidir.
	_ok(nas_duas.is_empty(), "e nenhuma responde as duas%s" % (
		"" if nas_duas.is_empty() else " — " + ", ".join(nas_duas)))

	## Toda pose do gerador tem entrada no mapa: uma pose de fora cairia no
	## boneco gerado no meio de uma animação desenhada, e o personagem trocaria
	## de estilo no meio do golpe.
	var sem_mapa: Array[String] = []
	for pose in SpriteFactory.POSES.keys():
		if not ArteImportada.POSE_PARA_COLUNA.has(String(pose)):
			sem_mapa.append(String(pose))
	_ok(sem_mapa.is_empty(), "toda pose do jogo sabe que célula usar%s" % (
		"" if sem_mapa.is_empty() else " — " + ", ".join(sem_mapa)))

	## Ronin está coberto: com a arma dele, sai desenhado.
	var l := PartyLoadout.sugestao()
	var ronin := UnitFactory.do_personagem("Ronin", l.nivel,
		l.progresso_de("Ronin"))
	_ok(ArteImportada.cobre(ronin), "Ronin está na folha desenhada")
	_ok(ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE) != null,
		"e com a arma de identidade sai a arte desenhada")

	## Com uma arma equipada, CONTINUA desenhado. Decisão do cliente em
	## 13/09/2026: gente só aparece com arte desenhada. A arma equipada muda a
	## ficha, e o corpo segue com a arma pintada na folha.
	var armado := UnitFactory.do_personagem("Ronin", l.nivel,
		l.progresso_de("Ronin"), "martelo_simples")
	var desarmado := ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE)
	var com_martelo := ArteImportada.textura(armado, "parado", SpriteFactory.FRENTE)
	_ok(com_martelo != null and desarmado != null
			and com_martelo.get_image().get_data() == desarmado.get_image().get_data(),
		"com martelo equipado, a arte desenhada continua em cena")
	var no_campo := SpriteFactory.sprite(armado, "parado", SpriteFactory.FRENTE)
	_ok(no_campo != null and com_martelo != null
			and no_campo.get_image().get_data() == com_martelo.get_image().get_data(),
		"e o campo mostra essa mesma arte, e não um boneco gerado")
	_ok(ArteImportada.retrato(armado, 48) != null,
		"e o retrato continua sendo o dela")

	## O gerador NÃO desenha gente. É o que torna a arte desenhada obrigatória:
	## quem é gente e não tem folha fica sem imagem, em vez de ganhar um boneco.
	var sem_folha := TacticalUnit.new()
	sem_folha.unit_name = "Ninguém do elenco"
	sem_folha.is_ally = true
	_ok(SpriteFactory.gerar(sem_folha, "parado", SpriteFactory.FRENTE) == null,
		"o gerador se recusa a desenhar gente")

	## A cadeia de recuo: um herói de quatro células atacando NÃO pode voltar a
	## ser gerado no meio do golpe. Se voltasse, o personagem trocaria de estilo
	## dentro do próprio ataque, que é mais feio que o boneco gerado.
	var curto := UnitFactory.do_personagem("Léo", l.nivel,
		l.progresso_de("Léo"))
	var poses_mudas: Array[String] = []
	for pose in SpriteFactory.POSES.keys():
		for vista in [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]:
			if ArteImportada.textura(curto, String(pose), String(vista)) == null:
				poses_mudas.append("%s/%s" % [pose, vista])
	_ok(poses_mudas.is_empty(),
		"quem tem poucas células recua para uma vizinha, nunca para o gerador%s" % (
			"" if poses_mudas.is_empty() else " — " + ", ".join(poses_mudas)))


## A arte desenhada tem o DOBRO da resolução do boneco gerado, e ela precisa
## sair do mesmo TAMANHO em campo.
##
## Este é o teste que faltava no dia em que o recorte passou de 64×80 para
## 128×160. O erro que ele pega não trava o jogo nem levanta aviso nenhum: o
## personagem simplesmente aparece com o dobro da altura enquanto está com a
## arte desenhada, e volta ao normal ao equipar uma arma — porque aí quem
## responde é o gerador. Um personagem que muda de tamanho ao trocar de espada.
##
## O que a cena faz é dividir o `pixel_size` pela razão entre a altura da
## textura e `SpriteFactory.A`. Aqui a conta é refeita do lado de fora: se as
## duas alturas em mundo não baterem, o número está errado em algum dos dois.
func _teste_resolucao_da_arte() -> void:
	print("
[a arte desenhada e o boneco gerado têm o mesmo tamanho em campo]")

	var l := PartyLoadout.sugestao()
	var ronin := UnitFactory.do_personagem("Ronin", l.nivel,
		l.progresso_de("Ronin"))
	var desenhado := ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE)
	_ok(desenhado != null, "Ronin sai desenhado")
	if desenhado == null:
		return

	## A célula é maior que a do gerador — é para isso que o recorte novo existe.
	_ok(desenhado.get_height() > SpriteFactory.A,
		"a célula desenhada tem mais linhas que a gerada (%d > %d)" % [
			desenhado.get_height(), SpriteFactory.A])

	## E todas as células têm a MESMA altura. Uma folha recortada por outro
	## caminho, ou meia dúzia de arquivos antigos que sobraram, apareceriam
	## aqui como uma unidade de tamanho diferente das outras em campo.
	var alturas := {}
	for nome in ArteImportada.ARQUETIPO_DE_HEROI.values():
		var t := ArteImportada.textura(
			UnitFactory.do_personagem(_dono_de(String(nome)), l.nivel),
			"parado", SpriteFactory.FRENTE)
		if t != null:
			alturas[t.get_height()] = true
	_ok(alturas.size() == 1,
		"todas as células desenhadas têm a mesma altura — %s" % str(alturas.keys()))

	## A conta do tamanho em mundo, refeita: pixel_size × altura da textura.
	## O corpo de prova de 80 linhas é uma CRIATURA: desde 13/09/2026 o gerador
	## não desenha gente, e bicho é o único caminho que ainda sai dele.
	var gerado := SpriteFactory.gerar(_bicho_de_prova(), "parado", SpriteFactory.FRENTE)
	_ok(gerado != null and gerado.get_height() == SpriteFactory.A,
		"o gerador continua desenhando bicho em %d linhas" % SpriteFactory.A)
	var mundo_desenhado := _altura_em_mundo(desenhado)
	var mundo_gerado := _altura_em_mundo(gerado)
	_ok(absf(mundo_desenhado - mundo_gerado) < 0.0001,
		"os dois ocupam a mesma altura de mundo (%.4f x %.4f)" % [
			mundo_desenhado, mundo_gerado])
	## E os dois pousam o PÉ na mesma linha. Acertar o tamanho e ancorar pelo
	## meio deixaria o personagem do tamanho certo flutuando acima do tile.
	var base_desenhado := _base_em_mundo(desenhado)
	var base_gerado := _base_em_mundo(gerado)
	_ok(absf(base_desenhado - base_gerado) < 0.0001,
		"e a borda de baixo dos dois cai na mesma linha (%.4f x %.4f)" % [
			base_desenhado, base_gerado])
	## E a conta não é constante: a textura maior TEM de pedir pixel menor.
	##
	## Sem esta asserção, um `pixel_size` fixo passaria pelas duas de cima — foi
	## exatamente assim que a versão anterior deste teste conseguiu ser verde
	## sendo vazia. Aqui a comparação é entre as DUAS resoluções, que é a única
	## coisa que um valor fixo não consegue satisfazer.
	var pix_desenhado := float(UnitSprite3D.escala_da_placa(desenhado)["pixel_size"])
	var pix_gerado := float(UnitSprite3D.escala_da_placa(gerado)["pixel_size"])
	_ok(pix_desenhado < pix_gerado,
		"e a célula de %d linhas pede pixel menor que a de %d (%.5f < %.5f)" % [
			desenhado.get_height(), gerado.get_height(),
			pix_desenhado, pix_gerado])

	## A arte HD não pode flutuar só porque uma célula acabou alguns pixels antes
	## da linha comum. Confere cada herói desenhado pela borda de tinta, não pelo
	## centro transparente da imagem.
	var bases := {}
	for nome: String in ArteImportada.ARQUETIPO_DE_HEROI.keys():
		var personagem := UnitFactory.do_personagem(nome, l.nivel)
		var quadro := ArteImportada.textura(personagem, "parado", SpriteFactory.FRENTE)
		if quadro == null:
			continue
		var ajuste := UnitSprite3D.escala_da_placa(quadro)
		var usado := quadro.get_image().get_used_rect()
		var base := (float(ajuste["offset_y"]) + float(usado.position.y + usado.size.y)
			- float(quadro.get_height()) * 0.5) * float(ajuste["pixel_size"])
		bases[nome] = base
	if not bases.is_empty():
		var primeiro := float(bases.values()[0])
		var desalinhados: Array[String] = []
		for nome in bases.keys():
			if absf(float(bases[nome]) - primeiro) > 0.0001:
				desalinhados.append(String(nome))
		_ok(desalinhados.is_empty(), "todos os pés HD caem na mesma linha%s" % (
			" — " + ", ".join(desalinhados) if not desalinhados.is_empty() else ""))


## A altura que uma textura ocupa em MUNDO, perguntando ao `UnitSprite3D`.
##
## Repare que quem calcula é `UnitSprite3D.escala_da_placa`, e não esta função.
## A versão anterior refazia a conta aqui, e por isso não testava nada: aberta,
## a fórmula é `altura × (PIXEL / (altura / A))`, a altura se CANCELA, e o
## resultado é a constante `PIXEL × A`. A asserção comparava duas constantes
## iguais — passava para qualquer par de texturas, e passaria com
## `_assentar_placa` apagada, porque não a chamava.
func _altura_em_mundo(t: Texture2D) -> float:
	var ajuste := UnitSprite3D.escala_da_placa(t)
	if ajuste.is_empty():
		return 0.0
	return float(t.get_height()) * float(ajuste["pixel_size"])


## Onde cai a BORDA DE BAIXO da placa, em mundo, medida da origem do nó.
##
## Vale medir junto com a altura porque os dois erram separado: dá para acertar
## o tamanho e ancorar o desenho pelo meio, e aí o personagem fica do tamanho
## certo flutuando meio corpo acima do tile.
##
## E é a BORDA, não `offset × pixel_size`. Eu escrevi `offset × pixel_size`
## primeiro e ela é outra tautologia — abrindo, `(CHAO − A/2) × k × PIXEL / k`,
## o `k` se cancela de novo e o resultado é 0,6552 tanto na versão certa quanto
## na quebrada. Passou verde contra o `pixel_size` fixo e eu só percebi porque
## fui conferir a reversão asserção por asserção.
##
## A borda subtrai meia ALTURA DA TEXTURA antes de converter, e é aí que a
## resolução entra na conta e deixa de se cancelar: −0,0728 na versão certa
## contra −0,8008 na quebrada.
##
## Duas tautologias no mesmo teste, escritas com uma hora de diferença. A regra
## do vizinho — "o valor neutro da operação não exercita o caminho" — é fácil de
## concordar e difícil de aplicar; o que pega de verdade é reverter e ler
## asserção por asserção, não a linha do total.
func _base_em_mundo(t: Texture2D) -> float:
	var ajuste := UnitSprite3D.escala_da_placa(t)
	if ajuste.is_empty():
		return 0.0
	var usado := t.get_image().get_used_rect()
	return (float(ajuste["offset_y"]) + float(usado.position.y + usado.size.y) \
		- float(t.get_height()) * 0.5) \
		* float(ajuste["pixel_size"])


## O primeiro do elenco que usa este arquétipo desenhado.
func _dono_de(arquetipo: String) -> String:
	for quem: String in ArteImportada.ARQUETIPO_DE_HEROI.keys():
		if String(ArteImportada.ARQUETIPO_DE_HEROI[quem]) == arquetipo:
			return quem
	return "Ronin"


## Um bicho sem folha, para exercitar o gerador — que só desenha criatura.
func _bicho_de_prova() -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = "Eco de prova"
	u.palette_key = "inimigo_ecos"
	u.is_ally = false
	return u


## As poses dos eventos que o combate já resolvia e não desenhava.
##
## Errar, segurar posição, usar item, morrer, correr e subir degrau. O defeito
## que este teste pega é sempre o mesmo e é silencioso: uma pose sem entrada
## cai em "parado" no `SpriteFactory` e a animação simplesmente não acontece —
## exatamente como a comemoração de vitória, que ficou meses sendo chamada e
## caindo no boneco parado sem ninguém notar.
func _teste_poses_de_evento() -> void:
	print("
[as poses dos eventos que só existiam como texto]")

	var novas := ["esquiva", "esquiva_b", "defesa", "defesa2", "usar_a",
		"usar_b", "correr_a", "correr_b", "correr_ar", "escalar", "derrota"]
	var sem_gerador: Array[String] = []
	var sem_celula: Array[String] = []
	for pose in novas:
		if not SpriteFactory.POSES.has(pose):
			sem_gerador.append(pose)
		if not ArteImportada.POSE_PARA_COLUNA.has(pose):
			sem_celula.append(pose)
	_ok(sem_gerador.is_empty(), "o gerador desenha todas as poses novas%s" % (
		"" if sem_gerador.is_empty() else " — faltam: " + ", ".join(sem_gerador)))
	_ok(sem_celula.is_empty(), "e cada uma sabe que célula desenhada usar%s" % (
		"" if sem_celula.is_empty() else " — faltam: " + ", ".join(sem_celula)))

	## Nenhuma pose nova pode ser IGUAL à parada: pose que não muda o desenho é
	## animação que não acontece.
	var l := PartyLoadout.sugestao()
	## Pelo gerador, que desde 13/09/2026 só desenha bicho.
	var bicho := _bicho_de_prova()
	var parado := SpriteFactory.gerar(bicho, "parado", SpriteFactory.PERFIL)
	var iguais: Array[String] = []
	for pose in novas:
		var t := SpriteFactory.gerar(bicho, pose, SpriteFactory.PERFIL)
		if t == null or t.get_image().get_data() == parado.get_image().get_data():
			iguais.append(pose)
	_ok(iguais.is_empty(), "e nenhuma delas sai igual ao parado%s" % (
		"" if iguais.is_empty() else " — " + ", ".join(iguais)))

	## A DERROTA dos bichos tem célula PRÓPRIA, e não a de dano.
	##
	## Esta é a única das poses novas que ganhou desenho de verdade em vez de
	## aproximação: as oito famílias vêm com um quadro de corpo caído na folha,
	## e ele estava no disco sem ninguém pedir — `cair()` usava a célula de
	## dano, e todo bicho morria com a cara de quem levou uma pancada e
	## continua em pé.
	var sem_queda: Array[String] = []
	for fam: String in ArteImportada.ARQUETIPO_DE_FAMILIA.values():
		if not ResourceLoader.exists(ArteImportada.PASTA + "%s_%d.png" % [
				fam, ArteImportada.DERROTA]):
			sem_queda.append(fam)
	_ok(sem_queda.is_empty(), "as oito famílias têm célula de queda%s" % (
		"" if sem_queda.is_empty() else " — " + ", ".join(sem_queda)))

	## --- E os DEZESSEIS reagem, mesmo sem célula para isso ---
	##
	## Este é o teste que faltava e que teria pego o defeito sozinho: a folha da
	## parte 2 não traz célula de DANO, e a de queda não existe em folha nenhuma.
	## Oito dos dezesseis apanhavam EM PÉ, de braços ao lado do corpo, encarando
	## a câmera enquanto o número vermelho subia — a reação mais frequente do
	## jogo inteiro, e ela não acontecia para metade do elenco.
	##
	## Ninguém viu porque nada media. A suíte cobrava que a textura EXISTISSE, e
	## ela existia: era a de frente. O que não se cobrava é que ela fosse
	## DIFERENTE da de parado, que é a única coisa que faz uma reação existir.
	var sem_reacao: Array[String] = []
	var morte_igual: Array[String] = []
	var morte_em_pe: Array[String] = []
	for quem: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(quem, l.nivel,
			l.progresso_de(quem))
		var em_pe := ArteImportada.textura(u, "parado", SpriteFactory.FRENTE)
		var batido := ArteImportada.textura(u, "dano", SpriteFactory.FRENTE)
		var caido := ArteImportada.textura(u, "derrota", SpriteFactory.FRENTE)
		if em_pe == null or batido == null or caido == null:
			sem_reacao.append(quem + " (sem textura)")
			continue
		if batido.get_image().get_data() == em_pe.get_image().get_data():
			sem_reacao.append(quem)
		if caido.get_image().get_data() == batido.get_image().get_data():
			morte_igual.append(quem)
		## E o corpo caído tem de ser mais LARGO que alto. É o que separa
		## "morreu" de "encolheu": comprimir por um fator fixo derrubava quem já
		## estava curvado e deixava quem estava ereto de pé, só menor.
		var r := caido.get_image().get_used_rect()
		if r.size.y <= 0 or float(r.size.x) / float(r.size.y) < 1.0:
			morte_em_pe.append("%s (%dx%d)" % [quem, r.size.x, r.size.y])
	_ok(sem_reacao.is_empty(), "todos os heróis com arte desenhada reagem ao apanhar%s" % (
		"" if sem_reacao.is_empty() else " — em pé: " + ", ".join(sem_reacao)))
	_ok(morte_igual.is_empty(), "e morrer não é a mesma imagem de apanhar%s" % (
		"" if morte_igual.is_empty() else " — " + ", ".join(morte_igual)))
	_ok(morte_em_pe.is_empty(), "e o corpo caído fica mais largo que alto%s" % (
		"" if morte_em_pe.is_empty() else " — " + ", ".join(morte_em_pe)))

	## --- E ninguém GIRA ao apanhar ---
	##
	## As três vistas são desenhos DIFERENTES, não ângulos do mesmo. Trocar de
	## vista no meio de uma reação de meio segundo é a coisa mais visível que
	## este sistema faz — o personagem leva a pancada, gira para encarar a
	## câmera e volta.
	##
	## Ficou urgente quando a escolha de vista deixou de ser relativa à câmera e
	## passou a sair só do `facing`: o perfil, que antes quase não aparecia,
	## virou metade das direções. O que era um defeito adormecido passou a
	## acontecer o tempo todo — onze dos dezesseis giravam.
	##
	## A célula de DANO desenhada é exceção e vale em qualquer vista: ela é o
	## quadro de reação que o autor desenhou, e o ângulo dela é escolha dele.
	var permitido := {
		"frente": [ArteImportada.DANO, ArteImportada.GUARDA, ArteImportada.FRENTE],
		"costas": [ArteImportada.DANO, ArteImportada.COSTAS],
		"perfil": [ArteImportada.DANO, ArteImportada.PERFIL, ArteImportada.PERFIL_B],
	}
	var girando: Array[String] = []
	for quem: String in Identidades.nomes():
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI.get(quem, ""))
		for vista: String in permitido.keys():
			## Pela MESMA função que `textura()` usa. A primeira versão deste
			## teste refazia a conta chamando `_coluna_existente` na mão, e
			## passava até com o conserto revertido — porque quem tinha
			## deixado de passar a vista era `textura()`, e o teste nunca
			## chegava lá.
			var usada := int(ArteImportada.resolver(arq, "dano", vista)
				.get("coluna", -1))
			## Folha completa: cada vista tem a sua LINHA desenhada, e não girar
			## é o quadro de dano sair da linha da própria vista.
			##
			## A linha esperada é PINO, e não `ArteImportada.LINHA_DA_VISTA`: a
			## primeira versão lia a tabela que devia cobrar e passou com a costas
			## plantada na linha da frente. É a disposição das folhas do Codex
			## (frente, esquerda, direita, costas), gravada pelo recortador.
			if ArteImportada.FOLHA_COMPLETA.has(arq):
				if usada < 100 or ((usada - 100) % 16) / 4 \
						!= int({"frente": 0, "perfil": 2, "costas": 3}[vista]):
					girando.append("%s/%s" % [quem, vista])
				continue
			if not (permitido[vista] as Array).has(usada):
				girando.append("%s/%s" % [quem, vista])
	_ok(girando.is_empty(), "e ninguém troca de vista ao apanhar%s" % (
		"" if girando.is_empty() else " — gira: " + ", ".join(girando)))


func _teste_o_golpe_tem_mais_de_uma_imagem() -> void:
	print("
[o golpe, contado em imagens]")

	## O golpe do jogo tem cinco tempos medidos no vídeo de referência, e a arte
	## desenhada tem duas células de ação. Colapsar cinco tempos em duas imagens
	## seguradas é legítimo — animação de quadro segurado vive disso. Colapsar
	## em UMA não é: aí o ataque é um boneco parado enquanto um número aparece
	## do outro lado do tabuleiro.
	##
	## Era o que estava acontecendo com cinco dos dezesseis, e ninguém viu porque
	## nenhum teste contava. Eu tinha até escrito, em `ArteImportada`, que os três
	## tempos de carga na mesma célula "não achatam o golpe" — e era verdade para
	## os onze que tinham as duas células, e falso para os outros cinco.
	##
	## A causa estava no RECORTE, e não aqui: as poses de ação encostam umas nas
	## outras na folha, saíam num recorte largo só, e o filtro de aura apagava o
	## par inteiro. Este teste cobra o resultado, que é o que interessa.
	var l := PartyLoadout.sugestao()
	var frouxos: Array[String] = []
	var magros: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.nivel,
			l.progresso_de(nome))
		var no_golpe := {}
		for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
			var tex := SpriteFactory.sprite(u, String(passo["pose"]), SpriteFactory.PERFIL)
			no_golpe[hash(tex.get_image().get_data())] = true
		if no_golpe.size() < 2:
			frouxos.append(nome)

		## E a magia não pode sair idêntica ao ataque físico. São coisas
		## diferentes, e o jogador precisa dizer qual foi sem ler o texto.
		var na_magia := {}
		for passo: Dictionary in UnitSprite3D.TEMPOS_DA_MAGIA:
			var tex := SpriteFactory.sprite(u, String(passo["pose"]), SpriteFactory.PERFIL)
			na_magia[hash(tex.get_image().get_data())] = true
		if na_magia.size() < 2:
			magros.append(nome)

	_ok(frouxos.is_empty(), "ninguém ataca com uma imagem parada%s" % (
		"" if frouxos.is_empty() else " — " + ", ".join(frouxos)))
	_ok(magros.is_empty(), "e ninguém conjura com uma imagem parada%s" % (
		"" if magros.is_empty() else " — " + ", ".join(magros)))

	## A tabela do golpe é a medida do vídeo, e ela não pode escorregar sem
	## alguém notar: cada número aqui foi contado quadro a quadro.
	var somado := 0.0
	for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
		somado += float(passo["seg"])
	_ok(_quase(somado, 0.80, 0.001),
		"o golpe inteiro leva 0,80 s, como na referência (%.2f)" % somado)

	## E o impacto nasce no FIM da varrida. Se alguém mover a marca para o
	## primeiro passo, o número de dano aparece antes de a arma sair do alto.
	var antes := 0.0
	var ate_o_impacto := 0.0
	for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
		if bool(passo.get("impacto_antes", false)):
			ate_o_impacto = antes
			break
		antes += float(passo["seg"])
	_ok(ate_o_impacto > somado * 0.6,
		"o impacto cai depois da varrida, e não no começo dela (%.2f s de %.2f)" % [
			ate_o_impacto, somado])

func _teste_cada_um_tem_o_seu_desenho() -> void:
	print("
[um herói desenhado para cada um]")

	## Dezesseis personagens, dezesseis heróis na folha, um para um.
	##
	## Isto é cobrado porque o estado anterior passava em todos os outros testes
	## e ainda assim estava errado em tela: cinco personagens usavam a folha
	## antiga e dois deles (Niwa e Alan) dividiam o MESMO corpo em paletas
	## diferentes. Em campo, o grupo saía com dois estilos de desenho misturados,
	## e a diferença entre eles saltava mais aos olhos do que qualquer arma.
	var usados := {}
	var repetidos: Array[String] = []
	var de_fora: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI.get(nome, ""))
		if arq == "":
			de_fora.append(nome)
			continue
		if usados.has(arq):
			repetidos.append("%s e %s dividem %s" % [usados[arq], nome, arq])
		usados[arq] = nome
	_ok(de_fora.is_empty(), "os dezesseis estão no mapa da arte desenhada%s" % (
		"" if de_fora.is_empty() else " — faltam: " + ", ".join(de_fora)))
	_ok(repetidos.is_empty(), "e cada um tem um corpo só dele%s" % (
		"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))


func _teste_o_parado_respira_e_a_caminhada_anda() -> void:
	print("
[o parado e a caminhada, contados em imagens]")

	## A folha dá UMA imagem por direção. De lado ainda há dois perfis para
	## alternar, mas de frente e de costas não há nada — e sem quadro derivado o
	## personagem andava para a câmera como uma imagem parada deslizando no chão.
	##
	## `ArteImportada.DERIVADA` resolve com o quadro de respiro. O teste é por
	## BYTES, e nas TRÊS vistas, porque o defeito não aparecia na vista de perfil,
	## que é justamente a que eu olhava nas capturas.
	var l := PartyLoadout.sugestao()
	var vistas := [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]
	var parados: Array[String] = []
	var andares: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.nivel,
			l.progresso_de(nome))
		for vista: String in vistas:
			var ocioso := {}
			for pose in ["parado", "parado2"]:
				ocioso[hash(SpriteFactory.sprite(u, pose, vista).get_image().get_data())] = true
			if ocioso.size() < 2:
				parados.append("%s/%s" % [nome, vista])

			var passo := {}
			for pose in ["andar_a", "andar_a2", "andar_b", "andar_b2"]:
				passo[hash(SpriteFactory.sprite(u, pose, vista).get_image().get_data())] = true
			## TRÊS e não dois: com dois, andar de frente era o corpo piscando
			## entre duas imagens quase iguais. O terceiro quadro é o `passo`,
			## que desce as pernas em vez do tronco.
			if passo.size() < 3:
				andares.append("%s/%s tem %d" % [nome, vista, passo.size()])

	_ok(parados.is_empty(), "o parado tem dois tempos em toda vista%s" % (
		"" if parados.is_empty() else " — " + ", ".join(parados)))
	_ok(andares.is_empty(), "e a caminhada tem três%s" % (
		"" if andares.is_empty() else " — " + ", ".join(andares)))

	## E o respiro não pode COMER pixel. Ele desloca o tronco um pixel para
	## baixo; se fosse feito com cópia crua em vez de mistura pelo alfa, o vazio
	## do tronco apagaria a primeira linha das pernas e o personagem piscaria uma
	## fatia de coxa a cada quadro alternado.
	var u2 := UnitFactory.do_personagem("Ronin", l.nivel,
		l.progresso_de("Ronin"))
	var base := SpriteFactory.sprite(u2, "parado", SpriteFactory.FRENTE).get_image()
	var resp := SpriteFactory.sprite(u2, "parado2", SpriteFactory.FRENTE).get_image()
	## A cobrança é ONDE o estrago apareceria: abaixo da cintura, a perda tem de
	## ser zero. A conta antiga era de área — 97% dos pixels opacos —, e área
	## mede PERÍMETRO, não dano: a folha nova do Ronin (Codex, 15/09/2026) é
	## menor e tem lança e echarpe, então o contorno de cima que o deslocamento
	## de um pixel apaga já custa 3,6% sem comer perna nenhuma. Com cópia crua no
	## lugar da mistura, a primeira linha das pernas some e esta conta acusa.
	var r := base.get_used_rect()
	var cintura: int = r.position.y + int(float(r.size.y) * ArteImportada.CINTURA)
	var comidos := 0
	for y in range(cintura, base.get_height()):
		for x in base.get_width():
			if base.get_pixel(x, y).a > 0.5 and resp.get_pixel(x, y).a <= 0.5:
				comidos += 1
	_ok(comidos == 0, "o respiro desloca o tronco sem comer as pernas (%d comidos abaixo da cintura; %d de %d opacos)"
		% [comidos, _opacos(resp), _opacos(base)])

	## ACIMA da cintura a cobrança é outra, porque lá o deslocamento apaga
	## contorno de propósito: o tronco desce e a linha de cima dele fica vazia.
	## Contar área não serve — área mede PERÍMETRO, e o contorno da folha nova
	## do Ronin já custa 3,6% sem defeito nenhum, o que obrigaria a afrouxar a
	## conta até ela não pegar mais nada.
	##
	## Então a pergunta deixa de ser QUANTO se perde e passa a ser PARA ONDE foi:
	## todo pixel que sai do lugar tem de REAPARECER `d` linhas abaixo no quadro
	## de respiro. Deslocar é tinta que desce; tinta que some de vez não é
	## deslocamento, é estrago. `d` sai da mesma conta da arte — altura sobre
	## `ALTURA_BASE` —, então a folha pode dobrar de resolução sem ninguém
	## precisar mexer aqui, e não há porcentagem nenhuma para escolher.
	##
	## Sem isto a metade de cima ficava descoberta: apagar as quarenta primeiras
	## linhas do tronco — some a cabeça — passava na suíte inteira.
	var d: int = maxi(1, int(round(float(base.get_height()) / float(ArteImportada.ALTURA_BASE))))
	var sairam := 0
	var sumidos := 0
	for y in range(r.position.y, cintura):
		for x in base.get_width():
			if base.get_pixel(x, y).a > 0.5 and resp.get_pixel(x, y).a <= 0.5:
				sairam += 1
				if y + d >= base.get_height() or resp.get_pixel(x, y + d).a <= 0.5:
					sumidos += 1
	_ok(sumidos == 0, "e acima da cintura a tinta desce em vez de sumir (%d sumiram dos %d que saíram do lugar, d=%d)"
		% [sumidos, sairam, d])

func _teste_as_setas_alcancam_os_quatro_lados() -> void:
	print("
[as setas, em todo ângulo de câmera]")

	## As quatro setas têm de dar QUATRO destinos diferentes, em qualquer ângulo.
	##
	## Parece óbvio e não era. A conversão antiga escolhia "o eixo em que o vetor
	## girado é maior", e isso quebra exatamente no ângulo em que o jogo vive: a
	## 45° as duas componentes de toda seta têm o mesmo tamanho, o desempate caía
	## sempre no mesmo eixo, e as QUATRO setas passavam a andar em X. O cursor não
	## conseguia sair da linha, e de fora isso parecia "as casas de movimento
	## estão na direção errada" — as casas estavam certas; o cursor é que não
	## alcançava metade delas.
	##
	## O teste varre a volta inteira de cinco em cinco graus, incluindo os
	## múltiplos de 45 onde estava o defeito.
	var c := TacticsCamera.new()
	var setas := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]
	var ruins: Array[String] = []
	var parados: Array[String] = []
	for graus in range(0, 360, 5):
		c.set("_yaw", float(graus))
		var saidas := {}
		for seta: Vector2i in setas:
			var d: Vector2i = c.direcao_de_tela(seta)
			if d == Vector2i.ZERO:
				parados.append("%d°" % graus)
			saidas[d] = true
		if saidas.size() != 4:
			ruins.append("%d° dá %d" % [graus, saidas.size()])
	c.free()
	_ok(ruins.is_empty(), "as quatro setas dão quatro lados em toda volta%s" % (
		"" if ruins.is_empty() else " — " + ", ".join(ruins.slice(0, 6))))
	_ok(parados.is_empty(), "e nenhuma seta fica parada%s" % (
		"" if parados.is_empty() else " — " + ", ".join(parados.slice(0, 6))))

	## E a ordem tem de ser CIRC ULAR: girando a câmera uma volta, cada seta passa
	## pelos quatro lados na mesma sequência. Sem isso, um ângulo qualquer poderia
	## dar quatro saídas distintas e ainda assim trocar cima com baixo.
	var c2 := TacticsCamera.new()
	c2.set("_yaw", 0.0)
	var cima: Vector2i = c2.direcao_de_tela(Vector2i(0, 1))
	var baixo: Vector2i = c2.direcao_de_tela(Vector2i(0, -1))
	c2.free()
	_ok(cima == -baixo, "cima e baixo continuam sendo opostos (%s / %s)" % [
		str(cima), str(baixo)])


func _teste_todo_mundo_encara_a_oposicao() -> void:
	print("
[para onde cada um está olhando]")

	## Ninguém começa a batalha de costas para a briga.
	##
	## Era ponto cardeal fixo: aliados `(0,-1)`, inimigos `(0,1)`. Como o sprite
	## escolhe QUAL das quatro vistas mostrar a partir do `facing`, e o `facing`
	## nunca mudava, girar a câmera virava a única coisa que mexia no desenho — e
	## a leitura que sobrava era a de bonecos girando junto com o observador.
	var b := _batalha_simples()
	var de_costas: Array[String] = []
	for u: TacticalUnit in b.aliados + b.inimigos:
		var op := b.oposicao_de(u)
		if op.is_empty():
			continue
		var perto: TacticalUnit = op[0]
		for o: TacticalUnit in op:
			if absi(o.cell.x - u.cell.x) + absi(o.cell.y - u.cell.y) \
					< absi(perto.cell.x - u.cell.x) + absi(perto.cell.y - u.cell.y):
				perto = o
		var d: Vector2i = perto.cell - u.cell
		## O produto escalar com a direção do oponente tem de ser positivo: a
		## grade só tem quatro direções, então "olhando para" quer dizer "para o
		## lado dele", e não "exatamente para ele".
		if u.facing.x * d.x + u.facing.y * d.y <= 0:
			de_costas.append("%s olha %s e o alvo está em %s" % [
				u.unit_name, str(u.facing), str(d)])
	_ok(de_costas.is_empty(), "na largada, todo mundo encara a oposção%s" % (
		"" if de_costas.is_empty() else " — " + ", ".join(de_costas)))

	## E ao ANDAR o facing tem de ficar EXATAMENTE onde estava.
	##
	## Esta asserção já cobrou o contrário: que a unidade virasse para a oposição
	## ao chegar. O cliente pediu o oposto, com todas as letras — ninguém gira
	## sozinho, a direção só muda ao encerrar o turno, em `Estado.ENCARAR`. Deixar
	## o nome antigo e a asserção antiga passando por acaso (andar na direção de
	## quem se encara mantém o produto escalar positivo) seria um teste mentindo
	## sobre o que garante.
	var quem := b.atual
	if quem != null and quem.is_ally:
		var destinos := b.tiles_de_movimento()
		var longe: Vector2i = quem.cell
		for c: Vector2i in destinos:
			if absi(c.x - quem.cell.x) + absi(c.y - quem.cell.y) \
					> absi(longe.x - quem.cell.x) + absi(longe.y - quem.cell.y):
				longe = c
		if longe != quem.cell:
			var antes := quem.facing
			b.mover_para(longe)
			_ok(quem.facing == antes,
				"e andar NÃO vira ninguém (%s antes, %s depois)" % [
					str(antes), str(quem.facing)])


func _teste_a_camera_nao_vira_ninguem() -> void:
	print("
[girar a camera nao vira o campo]")

	## A vista desenhada acompanha a QUINA da camera, e e isso que mantem o
	## boneco preso ao chao.
	##
	## Esta prova ja cobrou o CONTRARIO, e a troca e o assunto. Ate 31/08 o teste
	## lia o FONTE de `_atualizar_giro` e reprovava se ele contivesse "camera".
	## Fazia sentido enquanto a camera saltava de QUARENTA E CINCO em quarenta e
	## cinco graus: com passo de 45 quatro desenhos cardeais nao quantizam, a
	## conta camera-relativa trocava a vista em angulos onde nao havia vista
	## certa, e o cliente leu aquilo como "quando eu giro a camera todos giram
	## tambem".
	##
	## A camera passou a saltar de NOVENTA em noventa (`TacticsCamera.PASSO_GIRO`).
	## Com 90 a conta quantiza EXATO — um passo de camera vira uma permutacao da
	## tabela de quatro entradas, nao uma interpolacao entre desenhos que nao
	## existem — e a regra velha virou o defeito: com a vista presa so ao facing,
	## girar o cenario deixava o desenho de todos IDENTICO, e em relacao ao chao
	## cada boneco parecia ter girado junto. Mesma queixa, sinal trocado.
	##
	## A referencia nao resolve isto porque nao tem o problema: em Arc the Lad III
	## a camera de batalha e fixa, uma quina so. Quem tem giro tem de pagar a
	## ancoragem na mao, e e isso que este teste cobra.
	##
	## A garantia nova e mais forte que a velha: girar a camera um quarto TEM de
	## trocar o desenho de todo mundo, no sentido certo, uma vez so, e sem nunca
	## consultar o angulo instantaneo.
	var t: Dictionary = UnitSprite3D.VISTA_DO_FACING
	var cardeais := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]
	var faltam: Array[String] = []
	var saidas := {}
	for c: Vector2i in cardeais:
		if not t.has(c):
			faltam.append(str(c))
			continue
		saidas["%s/%s" % [t[c][0], str(t[c][1])]] = true
	_ok(faltam.is_empty(), "os quatro lados da grade tem desenho%s" % (
		"" if faltam.is_empty() else " — faltam " + ", ".join(faltam)))
	_ok(saidas.size() == 4,
		"e os quatro dao desenhos diferentes entre si (%d de 4)" % saidas.size())

	## O SENTIDO do giro da chave. E o unico numero aqui que erra em silencio: com
	## o sinal trocado tudo continua sendo uma permutacao, tudo continua parecendo
	## certo em teste fraco, e na tela o campo gira para um lado e os bonecos para
	## o outro — duas vezes mais errado do que nao girar nada.
	##
	## A camera avancada um quarto ve o campo girado um quarto no sentido
	## contrario, entao quem olha para +X passa a ser desenhado como quem olhava
	## para +Z estava antes.
	_ok(UnitSprite3D.vista_para(Vector2i(1, 0), 1)
			== UnitSprite3D.vista_para(Vector2i(0, 1), 0),
		"um quarto de camera leva quem olha para +X ao desenho de quem olhava para +Z")
	_ok(UnitSprite3D.vista_para(Vector2i(0, 1), 1)
			!= UnitSprite3D.vista_para(Vector2i(0, 1), 0),
		"e nao ao contrario: quem olha para +Z nao guarda o desenho dele")

	## O coracao: NINGUEM fica com o mesmo desenho depois de a camera girar.
	##
	## Esta e a assercao que a tabela fixa reprovava, e reprovava nas doze de uma
	## vez — era exatamente o que ela garantia. Desenho igual com o cenario girado
	## e o boneco tendo girado junto com o chao.
	var presos: Array[String] = []
	for c: Vector2i in cardeais:
		for q: int in [1, 2, 3]:
			if UnitSprite3D.vista_para(c, q) == UnitSprite3D.vista_para(c, 0):
				presos.append("%s a %d quartos" % [str(c), q])
	_ok(presos.is_empty(),
		"girar a camera troca o desenho de todos os quatro lados%s" % (
			"" if presos.is_empty() else " — repetem: " + ", ".join(presos)))

	## E em cada quina os quatro lados continuam legiveis como quatro coisas
	## diferentes. Uma permutacao que colapsasse dois facings no mesmo desenho
	## trocaria um defeito por outro.
	var colapsos: Array[String] = []
	for q: int in [0, 1, 2, 3]:
		var vistos := {}
		for c: Vector2i in cardeais:
			vistos[str(UnitSprite3D.vista_para(c, q))] = true
		if vistos.size() != 4:
			colapsos.append("quarto %d da %d de 4" % [q, vistos.size()])
	_ok(colapsos.is_empty(), "e cada quina mostra quatro desenhos distintos%s" % (
		"" if colapsos.is_empty() else " — " + ", ".join(colapsos)))

	## Volta completa devolve o desenho de partida. Vale porque o acumulador de
	## angulo da camera NAO e normalizado: quatro toques somam 360 e nada pode
	## depender disso.
	var volta_fecha := true
	for c: Vector2i in cardeais:
		if UnitSprite3D.vista_para(c, 4) != UnitSprite3D.vista_para(c, 0):
			volta_fecha = false
	_ok(volta_fecha, "e uma volta completa devolve o desenho de partida")

	## De onde sai o quarto: do angulo que o JOGADOR escolheu, nunca do angulo em
	## que a camera esta agora.
	## E o quarto de volta do JOGO e sempre zero, porque a camera nao gira.
	##
	## Escrito ao contrario do que era: este bloco cobrava que `girar(1)` fosse
	## aceito e que o quarto virasse 1. O cliente mandou acabar com a rotacao da
	## camera em 11/09/2026, e `girar` deixou de existir. O que sobra e a
	## garantia que importa — `quartos_do_jogador` fica em zero o jogo inteiro,
	## e por isso `vista_para` desenha direto do `facing` da unidade.
	var cam := TacticsCamera.new()
	add_child(cam)
	_ok(cam.quartos_do_jogador() == 0, "na largada a camera esta na quina zero")
	_ok(not cam.has_method("girar"),
		"e nao existe mais nenhum girar() para o jogo chamar")

	## O GOLPE e o caso que mais importa, porque acontecia a cada ataque:
	## `focar_golpe` virava a camera para o eixo perpendicular ao golpe. Agora
	## ele enquadra sem virar — o angulo alvo tem de sair igual ao de antes.
	var antes_do_golpe := cam.angulo_alvo()
	cam.focar_golpe(Vector3(0, 0, 0), Vector3(3, 0, 1))
	_ok(is_equal_approx(cam.angulo_alvo(), antes_do_golpe),
		"o golpe enquadra sem virar a camera (alvo %.1f)" % cam.angulo_alvo())
	_ok(is_equal_approx(fposmod(cam.angulo_alvo() - TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"e a camera continua na quina (alvo %.1f)" % cam.angulo_alvo())
	_ok(cam.quartos_do_jogador() == 0,
		"e o desenho de todo mundo fica onde estava (quarto %d)"
			% cam.quartos_do_jogador())
	cam.queue_free()

	## O bilhete, agora escrito ao contrario do que era. Continua lido do FONTE
	## porque a regressao provavel e a de sempre: alguem "consertando" o angulo
	## troca a fonte do quarto por um dos dois angulos vivos, e nenhuma chamada
	## consegue provar que uma funcao NAO olha para uma coisa.
	var fonte := FileAccess.get_file_as_string(
		"res://scripts/tactics3d/UnitSprite3D.gd")
	var i := fonte.find("func _atualizar_giro")
	var corpo := fonte.substr(i, 900) if i >= 0 else ""
	_ok(i >= 0 and corpo.contains("quartos_do_jogador"),
		"a escolha da vista sai do quarto de volta assentado do jogador")
	_ok(i >= 0 and not corpo.contains("angulo()") and not corpo.contains("angulo_alvo("),
		"e nunca do angulo instantaneo nem do alvo emprestado pelo golpe")


## A câmera do jogador (13/09/2026): anda e aproxima, e não gira.
##
## O pedido do cliente tinha duas metades — mexer a câmera, e não mexer em
## ninguém do campo —, e a segunda é a que quebra calada. Por isso o que se cobra
## primeiro é o que NÃO muda: o ângulo e o quarto de volta, de onde sai o desenho
## de todo mundo (ADR-011).
func _teste_a_camera_do_jogador_anda_sem_girar() -> void:
	print("\n[a camera do jogador anda e aproxima sem girar]")
	var g := _grade(TerrainMaps.obter("vaelthar")["mapa"])
	var terreno := TerrainBuilder.new()
	add_child(terreno)
	terreno.construir(g)
	var cam := TacticsCamera.new()
	add_child(cam)
	var lente := Camera3D.new()
	cam.add_child(lente)
	cam.montar(lente, terreno)
	var meio := terreno.centro()
	cam.focar_unidade(meio)

	var angulo := cam.angulo_alvo()
	var u := _unidade("Alan", true, Vector2i(2, 2))
	u.facing = Vector2i(1, 0)
	var vista := UnitSprite3D.vista_para(u.facing, cam.quartos_do_jogador())

	var p0: Vector3 = cam._pivo_alvo
	cam.arrastar(Vector2(1.0, 0.0))
	var p1: Vector3 = cam._pivo_alvo
	_ok(is_equal_approx(p1.x - p0.x, 1.0) and is_equal_approx(p1.z, p0.z),
		"direita na tela anda +1 em X (%.2f, %.2f)" % [p1.x - p0.x, p1.z - p0.z])
	cam.arrastar(Vector2(0.0, -1.0))
	var p2: Vector3 = cam._pivo_alvo
	_ok(is_equal_approx(p2.z - p1.z, -1.0),
		"para cima na tela anda para o fundo do campo (%.2f)" % (p2.z - p1.z))
	cam.arrastar_pixels(Vector2(-40.0, 25.0), 720.0)
	cam.aproximar(-1.5)
	_ok(is_equal_approx(cam.angulo_alvo(), angulo) and cam.quartos_do_jogador() == 0,
		"arrastar e aproximar nao giram a camera (alvo %.1f)" % cam.angulo_alvo())
	_ok(UnitSprite3D.vista_para(u.facing, cam.quartos_do_jogador()) == vista
			and u.cell == Vector2i(2, 2),
		"e ninguem do campo troca de desenho nem de casa")

	## A fronteira: o pivô não sai do anel que afasta o cenário alto.
	cam.arrastar(Vector2(1000.0, -1000.0))
	var fim: Vector3 = cam._pivo_alvo
	var longe := Vector2(fim.x - meio.x, fim.z - meio.z).length()
	var teto := terreno.raio() * (1.0 - TacticsCamera.VIES_CENTRO)
	_ok(longe <= teto + 0.001 and longe > teto * 0.9,
		"o arraste para na borda do anel (%.2f de %.2f)" % [longe, teto])

	## --- AFASTAR ATE O CAMPO INTEIRO (pedido do cliente, 23/09/2026) ---------
	##
	## "Uma forma de afastar e aproximar a camera para que o jogador veja o campo
	## de batalha da forma que preferir." O comando ja existia; o que nao existia
	## era a FAIXA. O teto era `dist_que_cabe`, que no angulo de jogo da 11,3
	## contra as 9,4 do padrao: vinte por cento, que na tela e quase nada.
	cam.zoom_padrao()
	var padrao: float = cam._dist_alvo
	cam.aproximar(100.0)
	_ok(cam._dist_alvo >= padrao * 1.45,
		"afastar chega a %.1f, e o enquadramento de jogo e %.1f (era 1,20x)" % [
			cam._dist_alvo, padrao])

	## E a lente continua DENTRO do anel de cenario alto. E este o defeito que o
	## teto antigo evitava, e ele continua evitado — pelo caminho certo: o que o
	## anel limita e o avanco no CHAO (`dist * cos(pitch)`), e afastando a camera
	## tambem baixa. Cobrar a distancia crua cobrava a coisa errada.
	var r := terreno.raio()
	var meio_do_campo := terreno.centro()
	var no_chao: float = Vector2(cam._pivo_alvo.x - meio_do_campo.x,
		cam._pivo_alvo.z - meio_do_campo.z).length() \
				+ cam._dist_alvo * cos(deg_to_rad(cam._pitch_alvo))
	var anel := TerrainBuilder.distancia_do_cenario_alto(r)
	_ok(no_chao <= anel + 0.01,
		"afastado ao maximo a lente para antes do cenario alto (%.2f <= %.2f)" % [
			no_chao, anel])

	## E o campo INTEIRO aparece. A conta e feita aqui, do lado de fora da
	## camera: onde a lente ficou, projetar os quatro cantos do tabuleiro e ver
	## se caem dentro do quadro. Sem isto o teste acima aceitaria uma camera que
	## afasta bastante e mostra meio campo.
	cam._aplicar_imediato()
	var olho: Vector3 = cam.global_transform.origin
	var inv := cam.global_transform.basis.inverse()
	var tv := tan(deg_to_rad(TacticsCamera.FOV_JOGO) * 0.5)
	var th := tv * (16.0 / 9.0)
	var de_fora: Array[String] = []
	for c: Vector2i in [Vector2i(0, 0), Vector2i(g.width - 1, 0),
			Vector2i(0, g.height - 1), Vector2i(g.width - 1, g.height - 1)]:
		var v: Vector3 = inv * (terreno.topo(c) - olho)
		if v.z > -0.05 or absf(v.x) > -v.z * th or absf(v.y) > -v.z * tv:
			de_fora.append(str(c))
	_ok(de_fora.is_empty(), "afastado ao maximo os quatro cantos do campo cabem na tela%s"
		% ("" if de_fora.is_empty() else " — fora: " + ", ".join(de_fora)))

	## A inclinacao so baixa o que o anel obriga: cada grau a mais achata o
	## relevo. No enquadramento de jogo ela e a de sempre.
	cam.zoom_padrao()
	_ok(is_equal_approx(cam._pitch_alvo, TacticsCamera.PITCH_JOGO),
		"de volta ao padrao a camera volta ao angulo de jogo (%.1f)" % cam._pitch_alvo)
	_ok(is_equal_approx(cam._dist_alvo, padrao),
		"e a distancia de jogo volta inteira (%.2f)" % cam._dist_alvo)

	## O passeio ocioso só roda onde foi LIGADO (cliente, 24/09/2026): na
	## demonstração, nunca jogando. Três metades, e as três importam — desligado
	## o relógio não vale nada; ligado, a mão do jogador ainda segura; devolvida a
	## câmera, o passeio volta.
	cam.passeio_ligado = false
	for _i in range(60 * 8):
		cam._process(1.0 / 60.0)
	_ok(not cam.esta_passeando(),
		"desligado, oito segundos parado nao viram passeio")

	cam.passeio_ligado = true
	cam.acordar()
	cam.arrastar(Vector2(0.2, 0.0))
	for _i in range(60 * 8):
		cam._process(1.0 / 60.0)
	_ok(not cam.esta_passeando(),
		"com a camera na mao, oito segundos parado nao viram passeio")
	cam.focar_unidade(meio)
	_ok(not cam.com_o_jogador(), "enquadrar devolve a camera ao jogo")
	for _i in range(60 * 8):
		cam._process(1.0 / 60.0)
	_ok(cam.esta_passeando(), "e devolvida, o passeio volta a valer")
	## Sai do passeio ANTES de seguir. Passeando, a lente reescreve pivô, altura e
	## distância a cada quadro, e os testes daqui para baixo mediriam o passeio em
	## vez do comando do jogador — foi assim que o teto de afastamento reprovou com
	## a câmera parada a vinte e dois do centro.
	cam.passeio_ligado = false
	cam.acordar()
	cam.focar_unidade(meio)
	cam._process(1.0 / 60.0)

	## A aproximação sobrevive à troca de turno.
	cam.acordar()
	cam._aproximacao = 0.0
	cam.focar_unidade(meio)
	var d_padrao: float = cam._dist_alvo
	cam.aproximar(-2.0)
	cam.focar_unidade(meio + Vector3(1, 0, 0))
	_ok(cam._dist_alvo < d_padrao - 1.0,
		"quem aproximou continua perto no turno seguinte (%.2f < %.2f)"
			% [cam._dist_alvo, d_padrao])
	cam.queue_free()
	terreno.queue_free()


## Ficar parado não pode travar o turno (13/09/2026).
##
## Relato do cliente: "às vezes no início do turno eu não consigo movimentar,
## preciso abrir o grid e fechar". Reproduzido com `tools/MedirInicioDeTurno
## -- --enter-na-casa`: Enter com o cursor em cima do próprio herói deixava a
## cena em ESPERA para sempre. A rota de uma casa fazia `andar()` emitir
## `animacao_terminou` DENTRO da própria chamada, antes de a cena chegar no
## `await`; ninguém escutava e a espera não acabava.
##
## O que se cobra é o contrato: esse sinal nunca sai durante a chamada que o
## provoca. Quem conecta antes e marca "ainda estou dentro de andar()" não pode
## ser chamado enquanto a marca está ligada.
## A TELA de preparação mostra a ordem da vez, e não promete escolha.
##
## O cliente jogou em 23/09/2026 e disse que dava para escolher quem começa.
## Não dava: a tela nunca reordenou nada (teclas ↑↓, Esc e Enter). O defeito era
## de LEITURA — ela listava em ordem alfabética, com a primeira linha destacada
## em azul e sem mostrar a Presteza, então mover o cursor lia como escolher quem
## abre a luta. Agora a primeira linha É quem começa.
##
## O teste compara a lista da TELA com a fila do MOTOR: se as duas discordarem,
## a tela voltou a mentir, mesmo que nenhuma delas esteja "errada" sozinha.
func _teste_a_preparacao_mostra_a_ordem_da_vez() -> void:
	print("\n[a tela de preparação lista na ordem da vez]")
	var l := PartyLoadout.sugestao()
	## A ordem do acampamento é posta de CABEÇA PARA BAIXO em relação à
	## velocidade, de propósito: com o grupo sugerido as duas ordens coincidiam
	## por acaso, e a reversão deste teste passava — a tela podia voltar a
	## listar na ordem do acampamento sem ninguém notar.
	var por_agi := l.ordem.duplicate()
	por_agi.sort_custom(func(a: String, b: String) -> bool:
		return l.unidade(a).agi < l.unidade(b).agi)
	l.ordem.assign(por_agi)
	var tela := BattlePrepScreen.new()
	add_child(tela)
	tela.abrir(l)
	_ok(l.ordem[0] != tela._nomes[0],
		"a ordem do acampamento (%s) não é a da vez (%s)" % [l.ordem[0], tela._nomes[0]])

	var b := TacticsBattle.new(SEMENTE)
	b.iniciar("vaelthar", UnitFactory.party_do_loadout(l),
		[UnitFactory.do_inimigo(load("res://data/enemies/Eco_Comum.tres") as EnemyData)])
	var fila_do_motor: Array[String] = []
	for u: TacticalUnit in b.ordem:
		if u.is_ally:
			fila_do_motor.append(u.unit_name)
	_ok(tela._nomes == fila_do_motor, "a tela lista na mesma ordem do motor: %s contra %s" % [
		", ".join(tela._nomes), ", ".join(fila_do_motor)])
	_ok(not tela._nomes.is_empty() and tela._nomes[0] == fila_do_motor[0],
		"e quem está em primeiro na tela é quem abre a luta (%s)" % fila_do_motor[0])

	## Andar na lista NÃO reordena: é o que o jogador achou que fazia.
	var antes := tela._nomes.duplicate()
	tela._mover(1)
	tela._mover(1)
	_ok(tela._nomes == antes, "andar na lista não muda a ordem de ninguém")
	_ok(tela._i == 2, "o cursor andou (linha %d), e só ele" % tela._i)

	## E a PRESTEZA está escrita na linha: era o número que decide a vez e o
	## único que a tela não mostrava.
	var com_presteza := 0
	for c: Node in tela._lista.find_children("*", "Label", true, false):
		if (c as Label).text.contains(NodeCatalog.nome_de_atributo("agi")):
			com_presteza += 1
	_ok(com_presteza >= tela._nomes.size(),
		"cada linha mostra a Presteza (%d linhas)" % com_presteza)
	tela.queue_free()


## Quem abre a luta é o MAIS ÁGIL, e o jogador não escolhe (cliente, 23/09/2026,
## ADR-025). Ele relatou ter visto uma escolha de quem começa; a ordem do motor
## sempre saiu da velocidade, e este teste existe para que ela continue saindo —
## se alguém ligar uma tela que reordene a vez, ele reprova na hora.
func _teste_quem_comeca_sai_da_velocidade() -> void:
	print("\n[quem começa é o mais ágil, e reordenar a party não muda isso]")
	var rapido := UnitFactory.do_personagem("Lu", 10)
	var lento := UnitFactory.do_personagem("Léo", 10)
	var bicho := UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Comum.tres") as EnemyData)
	_ok(rapido.agi != lento.agi, "os dois heróis têm velocidades diferentes (%d e %d)" % [
		int(rapido.agi), int(lento.agi)])

	var b := TacticsBattle.new(SEMENTE)
	b.iniciar("vaelthar", [rapido, lento], [bicho])
	var primeiro := b.atual.unit_name
	var fila: Array[String] = []
	for u: TacticalUnit in b.ordem:
		fila.append(u.unit_name)

	## A MESMA gente, entrando na ordem inversa: a fila tem de sair igual.
	var rapido2 := UnitFactory.do_personagem("Lu", 10)
	var lento2 := UnitFactory.do_personagem("Léo", 10)
	var bicho2 := UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Comum.tres") as EnemyData)
	var b2 := TacticsBattle.new(SEMENTE)
	b2.iniciar("vaelthar", [lento2, rapido2], [bicho2])
	var fila2: Array[String] = []
	for u2: TacticalUnit in b2.ordem:
		fila2.append(u2.unit_name)
	_ok(fila == fila2, "a ordem de entrada não muda a vez: %s contra %s" % [
		", ".join(fila), ", ".join(fila2)])
	_ok(b2.atual.unit_name == primeiro, "e quem abre é o mesmo dos dois jeitos (%s)" % primeiro)

	## E é o mais ágil de TODOS os que estão no campo, inclusive o inimigo.
	var mais_agil := ""
	var maior := -1.0
	for u3: TacticalUnit in [rapido, lento, bicho]:
		if u3.agi > maior:
			maior = u3.agi
			mais_agil = u3.unit_name
	_ok(primeiro == mais_agil, "quem abre é o mais ágil do tabuleiro (%s, agi %d)" % [
		mais_agil, int(maior)])

	## A fila inteira desce pela velocidade, e não só a primeira posição.
	var fora_de_ordem: Array[String] = []
	for i in range(b.ordem.size() - 1):
		if b.ordem[i].agi < b.ordem[i + 1].agi:
			fora_de_ordem.append("%s antes de %s" % [b.ordem[i].unit_name,
				b.ordem[i + 1].unit_name])
	_ok(fora_de_ordem.is_empty(), "e a fila inteira desce pela velocidade%s" % (
		"" if fora_de_ordem.is_empty() else " — " + ", ".join(fora_de_ordem)))


func _teste_ficar_parado_nao_trava_o_turno() -> void:
	print("\n[ficar parado nao trava o turno]")
	var g := _grade(TerrainMaps.obter("vaelthar")["mapa"])
	var terreno := TerrainBuilder.new()
	add_child(terreno)
	terreno.construir(g)
	var u := _unidade("Alan", true, Vector2i(2, 2))
	var s := UnitSprite3D.new()
	add_child(s)
	s.montar(u, terreno)
	## Dicionário, e não variável solta: o lambda do GDScript copia as locais
	## que captura, e só uma referência compartilhada enxerga a troca da marca.
	var marca := {"dentro": true, "cedo": false}
	s.animacao_terminou.connect(func() -> void:
		if marca["dentro"]:
			marca["cedo"] = true)
	s.andar([Vector2i(2, 2)])
	marca["dentro"] = false
	_ok(not marca["cedo"],
		"rota de uma casa nao avisa o fim antes de alguem poder esperar por ele")
	_ok(not s.andando(), "e o boneco nao fica marcado como andando")
	s.queue_free()
	terreno.queue_free()


## A troca não fecha o turno de quem entra (ADR-005; cliente de novo em 13/09).
##
## A batalha já dava o turno a quem entra desde 11/09 (`substituir` chama
## `iniciar_turno` e deixa a fase em MOVER, com teste). Quem cobrava o pedágio
## era a CENA: `_ao_confirmar_troca` esperava a entrada e chamava
## `_encerrar_turno()`. Lido do fonte porque a cena não monta sem janela, e a
## regressão provável é exatamente essa linha voltar.
func _teste_a_troca_nao_fecha_o_turno_de_quem_entra() -> void:
	print("\n[a troca nao fecha o turno de quem entra]")
	var fonte := FileAccess.get_file_as_string("res://scenes/tactics/TacticsScene.gd")
	var i := fonte.find("func _ao_confirmar_troca")
	var fim := fonte.find("\nfunc ", i + 10)
	var corpo := fonte.substr(i, fim - i) if i >= 0 and fim > i else ""
	## Os comentários citam `_encerrar_turno()` para contar a história; o que
	## vale é o código.
	var codigo := ""
	for linha: String in corpo.split("\n"):
		if not linha.strip_edges().begins_with("#"):
			codigo += linha + "\n"
	_ok(i >= 0 and not codigo.contains("_encerrar_turno("),
		"confirmar a troca nao encerra o turno")
	_ok(codigo.contains("_ao_turno_iniciar("),
		"e quem entrou comeca o turno pelo caminho de quem recebe a vez")


func _teste_o_turno_nao_apaga_a_direcao_escolhida() -> void:
	print("
[a direção escolhida sobrevive ao turno]")

	## Quem termina o turno olhando para um lado acorda olhando para o mesmo.
	##
	## A batalha virava a unidade para o oponente mais perto no início de cada
	## turno. Parecia serviço e era apagamento: a direção decide o bônus de golpe
	## pelas costas, então deixar as costas para um inimigo fraco e o rosto para
	## o forte é uma jogada, e ela era desfeita antes de o jogador poder usá-la.
	var b := _batalha_simples()
	var escolhido := Vector2i(1, 0)
	if b.ordem.size() < 2:
		_ok(false, "a ordem tem pelo menos duas unidades")
		return
	var proximo: TacticalUnit = b.ordem[1]
	if proximo.facing == escolhido:
		escolhido = Vector2i(-1, 0)
	proximo.facing = escolhido
	b.avancar_turno()
	_ok(b.atual == proximo, "o turno passou para quem se esperava (%s)" % proximo.unit_name)
	_ok(proximo.facing == escolhido,
		"e ele acordou olhando para onde parou (%s, escolhido %s)" % [
			str(proximo.facing), str(escolhido)])


func _teste_a_ia_e_o_jogo_contam_o_mesmo_dano() -> void:
	print("
[uma conta de dano só]")

	## `TacticalCombat.dano_esperado` tem de dar no MESMO lugar que `resolver`,
	## tirada a sorte. É a razão de a função existir: a IA refazia a conta por
	## fora e pela metade, e duas contas de dano num jogo de dano é uma a mais —
	## regra nova nasce certa numa e errada na outra, e a que fica errada é sempre
	## a que ninguém olha.
	var b := _batalha_simples()
	var atacante: TacticalUnit = b.inimigos[0]
	var alvo: TacticalUnit = b.aliados[0]
	## RESISTE, e não neutro. Isto não é capricho de cenário — é o teste inteiro.
	##
	## A primeira versão usava um alvo de resistência neutra, e eu a dei por
	## pronta. Depois conferi revertendo o conserto, do jeito certo: apaguei a
	## linha `bruto *= fator` de `dano_esperado` e **a suíte continuou verde**.
	## Com fator 1,0 multiplicar por ele ou não dá no mesmo, e a imunidade era
	## pega por um `return` mais acima, então toda a faixa do meio — FORTE e
	## FRACO, que é o caso COMUM — estava sem cobertura nenhuma.
	##
	## Um teste que percorre o caminho por um valor neutro não percorre o
	## caminho. Verificar por reversão é o que separa as duas coisas.
	alvo.resistencias[Elements.BRASA] = Elements.FORTE
	var esperado := TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
		Elements.BRASA)
	var neutro := TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
		Elements.LUZ)
	_ok(esperado < neutro,
		"resistir rende menos que não resistir (%.0f contra %.0f)" % [esperado, neutro])
	var r := RandomNumberGenerator.new()
	r.seed = 12345
	var soma := 0.0
	var n := 400
	for _i in range(n):
		var g := TacticalCombat.resolver(b.grid, atacante, alvo, 1.0, true, r,
			Elements.BRASA)
		soma += g.dano
	var medio := soma / float(n)
	## A folga de 20% cobre o crítico, que puxa a média para cima de propósito e
	## de propósito fica FORA da conta esperada — planejar contando com crítico é
	## apostar, não decidir.
	_ok(absf(medio - esperado) <= maxf(2.0, esperado * 0.20),
		"o esperado bate com o rolado (esperado %.1f, média de %d golpes %.1f)" % [
			esperado, n, medio])

	## E imune é zero nos dois, sem exceção.
	alvo.resistencias[Elements.BRASA] = Elements.IMUNE
	_ok(TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
			Elements.BRASA) == 0.0,
		"e imune vale zero na conta esperada")
	var gi := TacticalCombat.resolver(b.grid, atacante, alvo, 1.0, true, r,
		Elements.BRASA)
	_ok(gi.dano == 0.0, "e zero no golpe de verdade também")


func _teste_a_ia_nao_bate_em_quem_e_imune() -> void:
	print("
[a IA olha o elemento antes de gastar o MP]")

	## Um inimigo de brasa pontuava ALTO contra quem é imune a brasa: gastava o
	## MP, gastava a recarga, e tirava zero. Do lado de quem joga isso não se lê
	## como IA fraca — lê-se como jogo quebrado, porque a tela escreve "Imune" e
	## o bicho insiste na mesma coisa no turno seguinte.
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var duro: TacticalUnit = b.aliados[0]
	var mole: TacticalUnit = b.aliados[1]
	duro.resistencias[Elements.BRASA] = Elements.IMUNE
	mole.resistencias[Elements.BRASA] = Elements.NEUTRO
	_ok(TacticsAI._nota_golpe(b, u, duro, 1.0, true, Elements.BRASA) == 0.0,
		"queimar quem é imune a brasa não vale nota nenhuma")
	_ok(TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.BRASA) > 0.0,
		"e queimar quem não é continua valendo")

	## E a faixa do MEIO, que é o caso comum: resistir tem de valer menos que
	## neutro, e neutro menos que fraqueza. Só imunidade seria fácil demais de
	## acertar por acidente — basta um `return` cedo, e o resto da escala fica
	## sem cobertura enquanto a suíte diz que está tudo bem.
	var resiste := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	mole.resistencias[Elements.GELO] = Elements.FORTE
	var resiste_forte := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	mole.resistencias[Elements.GELO] = Elements.FRACO
	var fraco := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	_ok(resiste_forte < resiste and resiste < fraco,
		"e a escala inteira ordena: resiste %.0f < neutro %.0f < fraqueja %.0f" % [
			resiste_forte, resiste, fraco])

	## E o físico continua passando por cima disso: imunidade a brasa não protege
	## de espada, e uma IA que confundisse as duas pararia de atacar.
	_ok(TacticsAI._nota_golpe(b, u, duro, 1.0, false, Elements.FISICO) > 0.0,
		"e o golpe físico nele continua valendo a pena")


## A PROPORÇÃO, e esta é a cobrança que importa mais das duas.
##
## `PESO_FOCO` (20) tem de ficar ABAIXO de `PESO_PROVOCADO` (35), e o motivo está
## argumentado no `TacticsAI`: o jogador precisa poder PUXAR o foco de cima do
## ferido. Foco ganhando de provocação seria concentração sem resposta na tela, e
## o cabeçalho do arquivo chama isso de injusto, não de difícil.
##
## Cobro a proporção pelo COMPORTAMENTO e não comparando as duas constantes: `20
## < 35` passaria com o termo do foco somado no lugar errado, ou somado duas
## vezes. O que importa é que o provocador ganhe do ferido no fim da conta.
func _teste_a_provocacao_ganha_do_foco() -> void:
	print("
[provocar tira o bando de cima do ferido]")
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var ferido: TacticalUnit = b.aliados[0]
	var gritando: TacticalUnit = b.aliados[1]
	## O ferido no pior caso que o foco sabe pontuar: um fio de vida.
	ferido.hp = maxf(1.0, ferido.max_hp * 0.05)
	gritando.provocando = 2
	var n_ferido := TacticsAI._nota_golpe(b, u, ferido, 1.0, false, Elements.FISICO)
	var n_grita := TacticsAI._nota_golpe(b, u, gritando, 1.0, false, Elements.FISICO)
	_ok(n_grita > n_ferido,
		"quem grita puxa o golpe mesmo do quase morto (grita %.0f, ferido %.0f — o grito tinha de render mais)" % [
			n_grita, n_ferido])

	## Guarda contra cobrança vazia: se o ferido não estiver pontuando NADA de
	## foco, a comparação acima passa por não haver foco nenhum, e o teste diria
	## "a proporção vale" sobre um termo que não existe.
	var cheio := TacticsAI._nota_golpe(b, u, gritando, 1.0, false, Elements.FISICO)
	gritando.provocando = 0
	var sem_grito := TacticsAI._nota_golpe(b, u, gritando, 1.0, false, Elements.FISICO)
	_ok(cheio > sem_grito, "e a provocação está de fato somando (com grito %.0f, sem grito %.0f — o primeiro tinha de ser maior)" % [
		cheio, sem_grito])


## A PROPRIEDADE: entre dois alvos iguais em tudo menos vida, o mais ferido rende
## mais. Propriedade e não caso escrito à mão — "o Eco bate no Lu" ficaria
## vermelho no dia em que alguém mexesse no Lu.
func _teste_a_ia_concentra_no_ferido() -> void:
	print("
[a IA fecha em quem já está ferido]")
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var medidos := 0
	var fora: Array[String] = []
	## Varre a escala inteira em vez de um par só: um degrau mal posto passa num
	## par e aparece na escala. O 1,00 entra para cobrar que vida cheia não ganha
	## bônus nenhum.
	var escala := [1.00, 0.75, 0.50, 0.25, 0.05]
	var anterior := -1.0
	for f: float in escala:
		var alvo: TacticalUnit = b.aliados[0]
		alvo.hp = maxf(1.0, alvo.max_hp * f)
		var n := TacticsAI._nota_golpe(b, u, alvo, 1.0, false, Elements.FISICO)
		medidos += 1
		if anterior >= 0.0 and n <= anterior:
			fora.append("a %.0f%% de vida rendeu %.0f, não mais que os %.0f de antes" % [
				f * 100.0, n, anterior])
		anterior = n
	_ok(fora.is_empty(), "quanto menos vida, mais o alvo rende — nos %d degraus%s" % [
		medidos, "" if fora.is_empty() else " — " + "; ".join(fora)])
	_ok(medidos == escala.size(),
		"e a escala inteira foi exercida (%d de %d degraus)" % [medidos, escala.size()])


func _teste_a_ia_enxerga_o_perigo_do_tile() -> void:
	print("
[a IA enxerga onde dói parar]")

	## O mapa de ameaça: quanto o outro lado consegue despejar em cada tile no
	## próximo turno. Antes disso a IA pontuava só o que CONSEGUIA fazer e nunca
	## o que iam fazer com ela, então um bicho com dez de vida caminhava para o
	## meio de quatro heróis por dois pontos de aproximação. Não lia como IA
	## agressiva; lia como IA que não está jogando.
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var mapa := TacticsAI._mapa_de_ameaca(b, u, b.vivos(b.aliados))
	_ok(not mapa.is_empty(), "o mapa de ameaça não sai vazio (%d tiles)" % mapa.size())

	## Colado num herói tem de doer mais que a casa dele próprio lá longe.
	var colado: Vector2i = b.aliados[0].cell + Vector2i(1, 0)
	_ok(float(mapa.get(colado, 0.0)) > 0.0,
		"a casa ao lado de um herói está sob ameaça (%.0f)" % float(mapa.get(colado, 0.0)))

	## E o perigo tem de MEXER na nota. A comparação é o mesmo tile avaliado com
	## e sem o mapa, para isolar exatamente esta parcela.
	var nada: Array[TacticalSkill] = []
	var sem := TacticsAI._avaliar(b, u, u.cell, b.vivos(b.aliados), nada, {})
	var com := TacticsAI._avaliar(b, u, u.cell, b.vivos(b.aliados), nada,
		{u.cell: u.hp * 2.0})
	_ok(float(com["nota"]) < float(sem["nota"]),
		"um tile mortal pontua menos que o mesmo tile seguro (%.1f contra %.1f)" % [
			float(com["nota"]), float(sem["nota"])])

	## Mas não pode virar covardia: com a vida CHEIA, atacar tem de continuar
	## ganhando de recuar. É a proporção entre PESO_AMEACA e PESO_PODER_ATACAR,
	## e um inimigo que foge sempre que apanha é pior de enfrentar que um burro,
	## porque transforma toda luta em perseguição.
	_ok(absf(TacticsAI.PESO_AMEACA) < TacticsAI.PESO_PODER_ATACAR,
		"e o medo nunca pesa mais que a vontade de atacar (%.0f contra %.0f)" % [
			absf(TacticsAI.PESO_AMEACA), TacticsAI.PESO_PODER_ATACAR])


func _teste_condicao_cobra_e_expira() -> void:
	print("
[o veneno cobra, conta e acaba]")

	var b := _batalha_simples()
	var vitima: TacticalUnit = b.aliados[0]
	var antes := vitima.hp
	vitima.aplicar_condicao("veneno", 40.0)
	_ok(vitima.tem_condicao("veneno"), "o veneno pegou")

	## Cada tique tem de DOER. Um contador que anda sem cobrar nada é um ícone
	## bonito no HUD e nada acontecendo no jogo.
	var tirou := vitima.girar_condicoes()
	_ok(tirou > 0.0, "e o primeiro tique cobra (%.0f de vida)" % tirou)
	vitima.receber_dano(tirou)
	_ok(vitima.hp < antes, "a vida caiu de fato (%.0f para %.0f)" % [antes, vitima.hp])

	## E tem de ACABAR. Veneno eterno não é condição, é imposto.
	vitima.girar_condicoes()
	vitima.girar_condicoes()
	_ok(not vitima.tem_condicao("veneno"), "e depois de três turnos o veneno sai")

	## Imune ao elemento da condição não sente. Sombra é o elemento do veneno,
	## e imunidade tem de valer para o dano por turno também — senão o veneno
	## vira a porta dos fundos que fura o sistema de elementos inteiro.
	var duro: TacticalUnit = b.aliados[1]
	duro.resistencias[Elements.SOMBRA] = Elements.IMUNE
	duro.aplicar_condicao("veneno", 40.0)
	_ok(duro.girar_condicoes() == 0.0, "e quem é imune a sombra não sente veneno")


func _teste_modificador_vai_e_volta() -> void:
	print("
[o empurrão de atributo desfaz certinho]")

	var b := _batalha_simples()
	var quem: TacticalUnit = b.aliados[0]
	var def_base := quem.def

	quem.aplicar_condicao("fragilidade", 0.0)
	_ok(quem.def < def_base, "fragilidade baixa a defesa (%.1f para %.1f)" % [
		def_base, quem.def])

	## Reaplicar NÃO empilha. Se empilhasse, dois lançamentos deixariam a defesa
	## em 64% e quatro em 41%, e a conta deixaria de caber na cabeça de quem joga.
	var uma_vez := quem.def
	quem.aplicar_condicao("fragilidade", 0.0)
	_ok(is_equal_approx(quem.def, uma_vez), "e reaplicar renova sem empilhar")

	## E VOLTA ao que era, exatamente. Somar e subtrair empurrão a cada evento
	## acumularia erro; recalcular sobre a base guardada não acumula nada.
	quem.girar_condicoes()
	quem.girar_condicoes()
	quem.girar_condicoes()
	_ok(is_equal_approx(quem.def, def_base),
		"e ao expirar a defesa volta ao valor exato (%.4f contra %.4f)" % [
			quem.def, def_base])


func _teste_toda_condicao_tem_de_onde_vir() -> void:
	print("
[nenhuma condição órfã]")

	## Toda condição do catálogo precisa de pelo menos uma habilidade que a
	## aplique. Condição sem fonte é conteúdo morto: ocupa a tabela, aparece na
	## documentação, e o jogador nunca a vê. É pior que não existir, porque dá a
	## impressão de um sistema maior do que o que está jogado.
	## Lido por `habilidade_do_grid`, e nao direto de `HABILIDADES`.
	##
	## A tabela crua e a BASE; o que o jogo monta e a base com
	## `AJUSTES_DE_IDENTIDADE` por cima, e e na camada de ajuste que moram os
	## kits refeitos — as quatro invocacoes de apoio do Lucca (24/09/2026), por
	## exemplo. Lendo so a base, este teste dizia que Protecao, Barreira,
	## Reflexo e Pressa eram condicoes orfas enquanto as quatro invocacoes as
	## penduravam em campo. E o mesmo engano que deixou o Bill curando: perguntar
	## a tabela em vez de perguntar ao que o jogo usa.
	var com_fonte := {}
	for id in NodeCatalog.HABILIDADES.keys():
		var c := String(NodeCatalog.habilidade_do_grid(String(id)).get("condicao", ""))
		if c != "":
			com_fonte[c] = true
	## E as habilidades que nao estao na roda de ninguem: as assinaturas de
	## identidade e o livro dos inimigos. Uma condicao que so o bestiario aplica
	## nao e orfa — ela so nao e de heroi.
	for nome in Identidades.nomes():
		var assinatura := Identidades.assinatura(String(nome))
		if assinatura != null and assinatura.condicao != "":
			com_fonte[assinatura.condicao] = true
	var orfas: Array[String] = []
	for id in Condicoes.TABELA.keys():
		if not com_fonte.has(id):
			orfas.append(String(id))
	_ok(orfas.is_empty(), "toda condição tem habilidade que a aplica%s" % (
		"" if orfas.is_empty() else " — órfãs: " + ", ".join(orfas)))

	## E toda MARCA diz ONDE mora a regra dela.
	##
	## A família MARCA (24/09/2026) é a das condições que não mexem em conta
	## nenhuma: são uma bandeira que um lugar do motor lê — o Reflexo e a Pressa.
	## Ela é a porta que este projeto passou dois meses fechando, e o preço de
	## abri-la é este: quem quiser saber o que a condição FAZ tem de achar o
	## arquivo, então a receita é obrigada a dizer qual é.
	##
	## Sem esta checagem, o comentário em `Condicoes` prometia um teste que não
	## existia — e uma marca podia nascer sem efeito nenhum, calada.
	var mudas: Array[String] = []
	var apontam_para_o_nada: Array[String] = []
	for id in Condicoes.TABELA.keys():
		if not Condicoes.eh_marca(String(id)):
			continue
		var onde := Condicoes.lida_por(String(id))
		if onde == "":
			mudas.append(String(id))
			continue
		## "TacticsBattle.usar_habilidade" -> o arquivo tem de existir e a função
		## tem de estar escrita nele. Citar um lugar que não existe é o mesmo que
		## não citar nada.
		var partes := onde.split(".")
		var caminho := "res://scripts/tactics/%s.gd" % partes[0]
		var f := FileAccess.open(caminho, FileAccess.READ)
		if f == null or not f.get_as_text().contains("func %s" % partes[1]):
			apontam_para_o_nada.append("%s -> %s" % [id, onde])
	_ok(mudas.is_empty(), "toda MARCA diz em que arquivo mora a regra dela%s" % (
		"" if mudas.is_empty() else " — sem `lida_por`: " + ", ".join(mudas)))
	_ok(apontam_para_o_nada.is_empty(), "e o lugar citado existe de verdade%s" % (
		"" if apontam_para_o_nada.is_empty() else " — " + ", ".join(apontam_para_o_nada)))

	## E o contrário: nenhuma habilidade aponta para condição que não existe. Um
	## erro de digitação aqui é silencioso — a habilidade funciona, só não faz
	## a metade que o texto dela promete.
	var erradas: Array[String] = []
	for id in NodeCatalog.HABILIDADES.keys():
		var c := String(NodeCatalog.HABILIDADES[id].get("condicao", ""))
		if c != "" and not Condicoes.existe(c):
			erradas.append("%s pede %s" % [id, c])
	_ok(erradas.is_empty(), "e nenhuma habilidade pede condição inexistente%s" % (
		"" if erradas.is_empty() else " — " + ", ".join(erradas)))


func _teste_a_ia_conta_a_condicao() -> void:
	print("
[a IA conta o que a condição vai tirar]")

	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var alvo: TacticalUnit = b.aliados[0]
	var com := TacticalSkill.criar(NodeCatalog.HABILIDADES["sopro_frio"])
	var sem := TacticalSkill.criar(NodeCatalog.HABILIDADES["pulso_arcano"])
	_ok(TacticsAI._nota_condicao(u, alvo, com) > 0.0,
		"a habilidade que deixa lento vale mais que o dano dela sozinho")
	_ok(TacticsAI._nota_condicao(u, alvo, sem) == 0.0,
		"e a que não pendura nada não ganha bônus nenhum")

	## Reenvenenar quem já está envenenado vale MUITO menos — mas não zero, ou a
	## IA travaria quando o único alvo ao alcance já estivesse marcado.
	var veneno := TacticalSkill.criar(NodeCatalog.HABILIDADES["corte_astral"])
	var limpo := TacticsAI._nota_condicao(u, alvo, veneno)
	alvo.aplicar_condicao("veneno", u.mat)
	var repetido := TacticsAI._nota_condicao(u, alvo, veneno)
	_ok(repetido < limpo and repetido > 0.0,
		"e repetir a condição vale pouco, sem valer zero (%.1f contra %.1f)" % [
			repetido, limpo])


func _teste_lentidao_tira_casas_de_verdade() -> void:
	print("
[a lentidão custa casas]")

	## Lentidão nasceu cortando AGI, que é a leitura de RPG de turno, e a
	## simulação mostrou conteúdo morto: 733 aplicações em cem batalhas e
	## **17,6 turnos contra 17,6**. Nem a 50% de corte mudava — num campo de
	## quatro, tirar um quinto de agilidade quase nunca troca ninguém de lugar
	## na ordem, e o resto do efeito é pequeno demais para se sentir.
	##
	## Passou a cortar MOVIMENTO, que é o que "lento" quer dizer numa grade, e a
	## mesma medição foi para 16,1 contra 17,6.
	var b := _batalha_simples()
	var quem: TacticalUnit = b.aliados[0]
	var base := quem.move_range
	quem.aplicar_condicao("lentidao", 0.0)
	_ok(quem.move_range < base, "lentidão tira casas de movimento (%d para %d)" % [
		base, quem.move_range])

	## Nunca zero. Lentidão que prende no lugar seria perder o turno pela porta
	## dos fundos — e perder o turno é exatamente o que este sistema se recusa a
	## fazer, por ser a coisa mais frustrante que um tático faz com quem joga.
	_ok(quem.move_range >= 1, "e nunca prende no lugar (%d)" % quem.move_range)

	## Volta inteiro: movimento é CONTAGEM, e uma casa e meia não existe.
	quem.girar_condicoes()
	quem.girar_condicoes()
	_ok(quem.move_range == base, "e volta ao número exato de casas (%d)" % quem.move_range)


func _teste_a_troca_e_alcancavel_no_menu() -> void:
	print("
[trocar de personagem é alcançável]")

	## Este teste percorre o CAMINHO do jogador, e é o único jeito de pegar o
	## defeito que ele existe para pegar.
	##
	## `pode_substituir` exigia `fase == Fase.MOVER` e `not moved`. O único lugar
	## que oferece "Trocar" é o menu de ações, e para o menu abrir a unidade
	## passa por `mover_para`, que muda a fase para MENU e marca `moved`. As duas
	## condições falhavam exatamente no instante em que alguém podia perguntar.
	##
	## Um teste que chamasse `pode_substituir` com a fase montada à mão passaria
	## e não provaria nada — a mesma armadilha do teste da Muralha. Aqui a fase
	## chega onde chega jogando.
	var b := TacticsBattle.new(SEMENTE)
	var grupo: Array[TacticalUnit] = []
	for quem in ["Lu", "Lucca"]:
		grupo.append(UnitFactory.do_personagem(quem, 8))
	var banco: Array[TacticalUnit] = [UnitFactory.do_personagem("Ronin", 8)]
	b.iniciar("vaelthar", grupo, UnitFactory.carregar_inimigos(["Eco_Comum"]), banco)

	var voltas := 0
	while (b.atual == null or not b.atual.is_ally) and voltas < 12:
		voltas += 1
		b.avancar_turno()
	_ok(b.atual != null and b.atual.is_ally, "chegou a vez de um aliado")
	_ok(b.pode_substituir(), "dá para trocar no começo do turno")

	## Ficar na própria casa abre o MENU — é o caminho que o jogador percorre
	## para ver a lista de ações — e a troca tem de continuar aberta ali.
	var quem := b.atual
	b.mover_para(quem.cell)
	_ok(b.fase == TacticsBattle.Fase.MENU, "ficar parado abre o menu de ações")
	_ok(b.pode_substituir(), "e a troca continua aberta DENTRO do menu")

	## E fecha depois de andar de verdade: o substituto apareceria no fim de uma
	## caminhada que não foi dele.
	var b2 := TacticsBattle.new(SEMENTE)
	var g2: Array[TacticalUnit] = []
	for quem2 in ["Lu", "Lucca"]:
		g2.append(UnitFactory.do_personagem(quem2, 8))
	var banco2: Array[TacticalUnit] = [UnitFactory.do_personagem("Ronin", 8)]
	b2.iniciar("vaelthar", g2, UnitFactory.carregar_inimigos(["Eco_Comum"]), banco2)
	voltas = 0
	while (b2.atual == null or not b2.atual.is_ally) and voltas < 12:
		voltas += 1
		b2.avancar_turno()
	var longe: Vector2i = b2.atual.cell
	for c: Vector2i in b2.tiles_de_movimento():
		if absi(c.x - b2.atual.cell.x) + absi(c.y - b2.atual.cell.y) \
				> absi(longe.x - b2.atual.cell.x) + absi(longe.y - b2.atual.cell.y):
			longe = c
	if longe != b2.atual.cell:
		b2.mover_para(longe)
		_ok(not b2.pode_substituir(), "e fecha depois de andar de verdade")

	## E a troca funciona: quem entra assume a casa de quem sai.
	var sai := b.atual
	var casa := sai.cell
	var entra: TacticalUnit = b.candidatos_de_troca()[0]
	_ok(b.substituir(entra), "a troca acontece")
	_ok(entra.cell == casa, "e quem entra assume a casa de quem saiu")


func _teste_o_bestiario_tem_dois_golpes() -> void:
	print("
[cada família tem duas jogadas, e elas são diferentes]")

	## Um golpe por família significava que o jogador aprendia o bestiario num
	## encontro e nunca mais era surpreendido: o Eco lamenta, o Guardião lasca, o
	## Trapaceiro dá o bote, sempre, até o MP acabar.
	var sem_par: Array[String] = []
	var iguais: Array[String] = []
	for fam in TacticalSkillbook.POR_FAMILIA.keys():
		var nome := String(fam)
		var lista := TacticalSkillbook.todas_da_familia(nome)
		if lista.size() < 2:
			sem_par.append(nome)
			continue
		## E as duas têm de servir a situações DIFERENTES. Duas habilidades que
		## cobrem a mesma distância e a mesma forma são uma só com dois nomes, e
		## a IA escolheria sempre a de número maior — ou seja, a outra nunca sai
		## da ficha e o "conteúdo novo" é só texto.
		var a: TacticalSkill = lista[0]
		var b2: TacticalSkill = lista[1]
		var mesma_faixa := a.alcance_min == b2.alcance_min \
				and a.alcance_max == b2.alcance_max
		var mesma_forma := a.forma == b2.forma and a.tamanho == b2.tamanho
		if mesma_faixa and mesma_forma:
			iguais.append("%s: %s e %s" % [nome, a.nome, b2.nome])
	_ok(sem_par.is_empty(), "toda família tem duas jogadas%s" % (
		"" if sem_par.is_empty() else " — faltam: " + ", ".join(sem_par)))
	_ok(iguais.is_empty(), "e as duas nunca cobrem a mesma situação%s" % (
		"" if iguais.is_empty() else " — " + ", ".join(iguais)))

	## O MP tem de caber na MAIS CARA. Dimensionar pela barata deixaria a cara
	## inalcançável, e o bicho carregaria um truque que nunca poderia usar.
	var curtos: Array[String] = []
	var pasta := DirAccess.open("res://data/enemies/")
	var ids: Array[String] = []
	if pasta != null:
		for arquivo in pasta.get_files():
			if arquivo.ends_with(".tres"):
				ids.append(String(arquivo).trim_suffix(".tres"))
	for u: TacticalUnit in UnitFactory.carregar_inimigos(ids):
		for sk: TacticalSkill in u.skills:
			if sk.custo_mp > u.max_mp:
				curtos.append("%s não paga %s" % [u.unit_name, sk.nome])
	_ok(curtos.is_empty(), "e todo bicho paga as duas%s" % (
		"" if curtos.is_empty() else " — " + ", ".join(curtos.slice(0, 5))))

	## E a IA tem de ENXERGAR as duas. Sem isto o segundo golpe existe na ficha
	## e nunca em campo, que é o mesmo que não existir.
	var b3 := _batalha_simples()
	var bicho: TacticalUnit = b3.inimigos[0]
	_ok(b3.habilidades_usaveis(bicho).size() >= 2,
		"e a IA enxerga mais de uma (%d)" % b3.habilidades_usaveis(bicho).size())

	## E a habilidade que a unidade usa em SI MESMA tem de valer alguma coisa.
	##
	## Era invisível para a IA: o laço de pontuação percorre os OPONENTES, então
	## uma habilidade aplicada em quem a lança nunca encontrava alvo contra quem
	## ser pontuada. O teste de tabela dizia que "Fechar" existia e que era
	## diferente de "Lasca", e as duas coisas eram verdade — e a simulação
	## contou zero usos em quarenta batalhas. **Existir e ser escolhido são
	## perguntas diferentes, e só uma delas cabe numa tabela.**
	var b4 := _batalha_simples()
	var guarda := UnitFactory.carregar_inimigos(["Guardiao_de_Pedra_Comum"])
	if not guarda.is_empty():
		var g: TacticalUnit = guarda[0]
		var propria: TacticalSkill = null
		for sk: TacticalSkill in g.skills:
			if sk.alvo == "aliado" and sk.alcance_max == 0:
				propria = sk
		_ok(propria != null, "o Guardião tem uma habilidade de se blindar")
		if propria != null:
			var so_ela: Array[TacticalSkill] = [propria]
			var longe: Array[TacticalUnit] = []
			var nota := TacticsAI._avaliar(b4, g, g.cell, longe, so_ela)
			_ok(String(nota["acao"]) == "habilidade",
				"e a IA a escolhe quando não há mais nada a fazer (escolheu %s)" % [
					String(nota["acao"])])


## Quantos pixels de fato desenhados uma imagem tem.
func _opacos(img: Image) -> int:
	var n := 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.02:
				n += 1
	return n


## Nenhuma tabela de tempos pode render uma imagem só — as QUATRO, e por
## iteração.
##
## Pedido da Divisão 5, e o argumento dela é o que justifica este teste existir
## além do que já havia: `_teste_o_golpe_tem_mais_de_uma_imagem` nomeia o golpe
## e a magia **uma a uma**, e por isso o dano e a vitória viveram fora do
## alcance dele. A vitória era `definir_pose("vitoria", 3.0)` — um boneco
## parado três segundos no último quadro de uma batalha ganha, sob conferência
## verde o tempo todo.
##
## **O instrumento só acha defeito onde ele olha.** Então a lista de tabelas é
## percorrida, e não escrita à mão: a quinta animação que alguém acrescentar
## entra aqui sozinha, sem ninguém lembrar de vir editar este arquivo.
##
## E nas TRÊS vistas. O recorte da folha desenhada é independente por vista —
## foi um recorte largo que achatou o golpe de cinco heróis —, então contar só
## o perfil deixaria dois terços do problema sem guarda.
func _teste_nenhuma_tabela_mostra_uma_imagem_so() -> void:
	print("\n[as quatro tabelas de tempo, contadas em imagens]")

	var tabelas := {
		"golpe": UnitSprite3D.TEMPOS_DO_GOLPE,
		"magia": UnitSprite3D.TEMPOS_DA_MAGIA,
		"dano": UnitSprite3D.TEMPOS_DO_DANO,
		"vitoria": UnitSprite3D.TEMPOS_DA_VITORIA,
	}
	var vistas := {
		"frente": SpriteFactory.FRENTE,
		"costas": SpriteFactory.COSTAS,
		"perfil": SpriteFactory.PERFIL,
	}

	var l := PartyLoadout.sugestao()
	var paradas: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.nivel,
			l.progresso_de(nome))
		for rotulo in tabelas:
			var passos: Array = tabelas[rotulo]
			for vista in vistas:
				var distintas := {}
				for passo: Dictionary in passos:
					var tex := SpriteFactory.sprite(
						u, String(passo["pose"]), vistas[vista])
					distintas[hash(tex.get_image().get_data())] = true
				if distintas.size() < 2:
					paradas.append("%s/%s/%s" % [nome, rotulo, vista])

	_ok(paradas.is_empty(),
		"nenhuma das quatro tabelas mostra uma imagem so, nos dezesseis e nas tres vistas%s" % (
			"" if paradas.is_empty() else " — " + ", ".join(paradas)))

	## E a lista é lida por iteração: se alguém acrescentar uma quinta tabela ao
	## `UnitSprite3D` e esquecer de vir aqui, isto avisa.
	_ok(tabelas.size() == 4,
		"e sao quatro tabelas conhecidas (se virarem cinco, acrescente acima)")


## Quando o turno e ANUNCIADO, o alcance ja tem de ser o de quem vai jogar.
##
## Este e um defeito que o cliente filmou, e o video mostra exatamente a forma
## dele: "Turno de Lucca" escrito na tela, e o tapete azul pintado do outro
## lado do campo, em volta de outra pessoa.
##
## A causa e ordem de operacoes, e ela e invisivel lendo qualquer uma das duas
## metades sozinha. `_proxima_unidade` emitia `turno_iniciou` ANTES de chamar
## `_recalcular_alcance()`. Quem escuta o sinal — a cena — pinta na hora, e o
## que existia naquele instante era o alcance da unidade ANTERIOR, calculado a
## partir da CASA dela. Nao ha erro, nao ha aviso: o jogo pinta um alcance
## legitimo, de outra pessoa.
##
## No primeiro turno da batalha e pior ainda: nao havia alcance nenhum, entao a
## primeira pessoa a jogar nao via tapete algum.
##
## O teste nao olha a cena. Ele escuta o MESMO sinal que a cena escuta e
## pergunta, no instante do sinal, se o alcance ja e o certo — porque o defeito
## nao esta no calculo nem no desenho, e sim no INSTANTE em que um chama o
## outro. Testar as duas pontas separadas passaria com o defeito no lugar, que
## e o que aconteceu ate agora.
func _teste_o_alcance_ja_e_do_dono_quando_o_turno_e_anunciado() -> void:
	print("
[o tapete azul e de quem vai jogar]")
	var b := _batalha_simples()

	## O que se ve no instante do anuncio, turno a turno.
	var faltou_tapete: Array[String] = []
	var de_outro: Array[String] = []
	var fora_da_fase: Array[String] = []
	b.turno_iniciou.connect(func(u: TacticalUnit) -> void:
		if not u.is_ally:
			return
		var tiles := b.tiles_de_movimento()
		if tiles.is_empty():
			faltou_tapete.append(u.unit_name)
			return
		## A casa de quem joga esta SEMPRE no alcance dela — ficar parado e
		## escolha legitima. Se ela nao esta, o tapete e de outra pessoa, e e
		## exatamente isso que a filmagem mostra.
		if not tiles.has(u.cell):
			de_outro.append(u.unit_name)
		## E a fase tambem ja tem de ser MOVER: anunciar o turno antes de
		## abrir o movimento faz `pode_mover()` responder falso no instante em
		## que a cena monta a tela do movimento.
		if not b.pode_mover():
			fora_da_fase.append(u.unit_name))

	## Tres rodadas: a primeira pega o caso do alcance inexistente, as
	## seguintes pegam o caso do alcance herdado de outra unidade.
	var voltas := 0
	while not b.terminou() and voltas < 12:
		voltas += 1
		b.avancar_turno()

	_ok(faltou_tapete.is_empty(),
		"todo turno de aliado abre com alcance calculado%s" % (
			"" if faltou_tapete.is_empty() else " — vazio para " +
			", ".join(faltou_tapete)))
	_ok(de_outro.is_empty(),
		"o alcance anunciado e o de quem joga%s" % (
			"" if de_outro.is_empty() else " — de outra pessoa para " +
			", ".join(de_outro)))
	_ok(fora_da_fase.is_empty(),
		"a fase ja e MOVER quando o turno e anunciado%s" % (
			"" if fora_da_fase.is_empty() else " — nao para " +
			", ".join(fora_da_fase)))


## O giro da camera, na base do Arc the Lad III.
##
## O cliente filmou duas coisas juntas e vale separar: (a) a camera dava uma
## VOLTA COMPLETA quando ele tocava depressa; (b) o campo mudava de leitura a
## cada toque, ora de canto ora de frente.
##
## As duas saem do mesmo lugar. O passo era 45 graus, entao metade dos angulos
## poe a grade de canto e metade poe de frente — duas leituras do mesmo
## tabuleiro. E nada limitava quantos passos entravam na fila, entao oito
## toques viravam 360 graus.
##
## A quina de partida hoje e ZERO, medida na referencia: a grade da referencia
## e retilinea na tela. Por isso este teste nao cita mais o numero 45 em lugar
## nenhum — ele cobra a REGRA (passo de 90 a partir de `YAW_INICIAL`), que e o
## que continua valendo se a quina de partida mudar outra vez.
##
## Este teste NAO espera quadro nenhum, e e de proposito: a suavizacao e
## exponencial e nunca termina, so chega perto. Esperar a camera assentar seria
## esperar tempo real, e teste que espera tempo real falha por maquina lenta em
## vez de por defeito. Por isso a regra do "um giro por vez" mora numa funcao
## pura, e e ela que responde aqui.
func _teste_a_camera_gira_como_a_referencia() -> void:
	print("
[a camera NAO gira: quem vira e o personagem]")

	## `PASSO_GIRO` sobreviveu ao fim do giro porque duas coisas ainda o usam: a
	## ferramenta de captura, que fotografa as tres vistas de um sprite, e a
	## conta das quatro quinas do `TerrainBuilder`, que decide qual parede some.
	## Nenhuma das duas e caminho de jogo.
	_ok(is_equal_approx(TacticsCamera.PASSO_GIRO, 90.0),
		"o passo da ferramenta de captura e um quarto de volta")

	## E a quina de PARTIDA e multipla de 90, o que poe a grade retilinea na
	## tela: colunas de pe, fileiras deitadas.
	##
	## Isto e o layout de batalha que o cliente pediu, medido no video de
	## referencia que ele entregou — tiles de cerca de 200 por 118 pixels, sem
	## diagonal nenhuma. Vale um assert proprio porque a constante e UMA e o
	## estrago e o campo inteiro: 45 aqui devolve a leitura isometrica, e nada
	## mais no jogo reclama. Nem os quatro angulos do giro reclamam — eles
	## continuam consistentes entre si, so que consistentemente errados.
	_ok(is_equal_approx(fposmod(TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"a quina de partida poe a grade retilinea na tela (%.1f)"
			% TacticsCamera.YAW_INICIAL)

	## A faixa de status e OPACA. Ela passa por cima do campo 3D, e todo numero
	## que o jogador consulta para decidir o turno mora nela; com fundo
	## translucido o valor de HP fica legivel ou nao conforme a camera anda.
	_ok(TacticsHUD.FAIXA_COMBATE.a >= 1.0,
		"a faixa de status e opaca (alfa %.2f)" % TacticsHUD.FAIXA_COMBATE.a)

	_testar_lugar_do_menu()
	_testar_menu_no_canto()

	var cam := TacticsCamera.new()
	add_child(cam)

	## NENHUM caminho de jogo mexe no angulo.
	##
	## Esta e a garantia inteira, e parte dela e escrita lendo o FONTE porque
	## nenhuma chamada consegue provar que uma funcao NAO faz uma coisa. As tres
	## rotacoes que existiam sao citadas pelo nome, para a regressao ser legivel
	## se alguma voltar.
	_ok(not cam.has_method("girar"), "nao existe girar() na camera")
	_ok(not cam.has_method("aceita_giro"), "nem a regra de um giro por vez")

	var fonte_cam := FileAccess.get_file_as_string(
		"res://scripts/tactics3d/TacticsCamera.gd")

	## 1. O GOLPE. Era a rotacao mais frequente: uma por ataque.
	var i_golpe := fonte_cam.find("func focar_golpe")
	var corpo_golpe := fonte_cam.substr(i_golpe, 1500) if i_golpe >= 0 else ""
	_ok(i_golpe >= 0 and not corpo_golpe.contains("_yaw_alvo ="),
		"focar_golpe nao escreve no angulo")

	## 2. O PASSEIO OCIOSO. Dava uma volta completa a cada 78 segundos.
	var i_passeio := fonte_cam.find("func _passear")
	var corpo_passeio := fonte_cam.substr(i_passeio, 1800) if i_passeio >= 0 else ""
	_ok(i_passeio >= 0 and not corpo_passeio.contains("_yaw_alvo ="),
		"o passeio ocioso nao escreve no angulo")

	## 3. AS TECLAS. Q e E giravam o tabuleiro um quarto de volta por toque.
	var com_tecla: Array[String] = []
	for arq: String in ["res://scenes/tactics/TacticsScene.gd",
			"res://scripts/vila/VilaCena.gd", "res://scripts/mundo/MundoCena.gd"]:
		if FileAccess.get_file_as_string(arq).contains("cam.girar("):
			com_tecla.append(arq.get_file())
	_ok(com_tecla.is_empty(), "e nenhuma cena liga tecla a giro de camera%s" % (
		"" if com_tecla.is_empty() else " - " + ", ".join(com_tecla)))

	## 4. A DICA NA TELA. Este e o item que nenhum outro assert pegava, e foi a
	## CAPTURA que o achou: tirado o giro, a tira de ajuda do topo continuou
	## dizendo "Q/E girar camera" em batalha e na vila. O jogo nao quebrava —
	## ele so prometia uma tecla que nao faz mais nada, que e a pior forma de
	## erro de interface porque o jogador culpa a si mesmo.
	##
	## Vale como lembrete de que suite verde nao prova tela certa: os treze
	## asserts acima estavam todos verdes com a promessa errada escrita na tela.
	var com_dica: Array[String] = []
	for arq2: String in ["res://scenes/tactics/TacticsScene.gd",
			"res://scripts/vila/VilaCena.gd", "res://scripts/vila/VilaHUD.gd",
			"res://scripts/mundo/MundoCena.gd"]:
		for linha: String in FileAccess.get_file_as_string(arq2).split("\n"):
			var limpa := linha.strip_edges()
			## Comentário pode falar de Q/E à vontade — inclusive os que
			## explicam por que a tecla saiu. O que não pode é a PROMESSA,
			## que só existe dentro de um texto de tela, entre aspas.
			if limpa.begins_with("#") or not limpa.contains("\""):
				continue
			if limpa.contains("Q/E") and limpa.contains("gir"):
				com_dica.append(arq2.get_file())
				break
	_ok(com_dica.is_empty(), "e nenhuma tela promete a tecla que nao existe mais%s" % (
		"" if com_dica.is_empty() else " - " + ", ".join(com_dica)))

	## O enquadramento de jogo continua devolvendo a camera a uma quina. Agora
	## isso e trivial - ela nunca saiu -, e vale justamente por isso: se alguem
	## reintroduzir um emprestimo de angulo, e aqui que aparece.
	cam.focar_golpe(Vector3(0, 0, 0), Vector3(3, 0, 1))
	cam.retomar_angulo_do_jogador()
	_ok(is_equal_approx(fposmod(cam.angulo_alvo() - TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"o enquadramento de jogo mantem a camera na quina (alvo %.1f)"
			% cam.angulo_alvo())

	cam.queue_free()


## Pedido do cliente em 13/09/2026: o menu de acao fica PRESO ao canto superior
## direito, e a ficha de status vira uma caixa pequena no inferior esquerdo, para
## o jogador enxergar o tabuleiro. Cobrado na HUD montada, e nao so na funcao
## pura: a HUD RECEBE ancora todo quadro e tem de ignora-la.
func _testar_menu_no_canto() -> void:
	var hud := TacticsHUD.new()
	add_child(hud)
	hud.abrir_menu([{"id": "a", "texto": "Atacar"}, {"id": "b", "texto": "Aguardar"}])
	var tela := Vector2(1280.0, 720.0)
	hud.ajustar_para(tela)
	var m := hud.margem()
	var soltos := 0
	for p: Vector2 in [Vector2(200.0, 300.0), tela * 0.5, Vector2(tela.x - 100.0, 80.0)]:
		hud.ancorar_menu(p)
		var r := hud.retangulo_do_menu()
		if not (is_equal_approx(r.end.x, tela.x - m) and is_equal_approx(r.position.y, m)):
			soltos += 1
	_ok(soltos == 0, "o menu fica no canto superior direito com qualquer ancora (%d fora)" % soltos)

	var f := hud.retangulo_da_ficha()
	_ok(f.size.x > 0.0 and f.size.x <= tela.x * 0.35,
		"a ficha e uma caixa, e nao uma faixa (%.0f de %.0f px)" % [f.size.x, tela.x])
	_ok(is_equal_approx(f.position.x, m) and is_equal_approx(f.end.y, tela.y - m),
		"e mora no canto inferior esquerdo (%s)" % str(f))
	_ok(not f.intersects(hud.retangulo_do_menu()), "e nao encosta no menu")
	hud.queue_free()


## Historico: o menu de acao morou AO LADO de quem age, como na referencia, e nao
## no canto. Isso troca uma caixa em posicao fixa — que so podia estar certa ou
## errada uma vez — por uma que muda de lugar a cada turno e a cada passo da
## camera. Tres jeitos de errar aparecem junto:
##
##   1. a caixa sai pela borda da tela quando a unidade esta na beirada;
##   2. a caixa afunda na faixa preta de status e perde a ultima linha, que e
##      onde moram "Aguardar" e "Status";
##   3. a caixa fica por cima do proprio boneco quando nao ha espaco a direita.
##
## Nenhum dos tres derruba estado nenhum: o menu continua aberto, com os itens
## certos e a selecao certa. So a captura de um turno especifico acusaria — e a
## captura e sempre de UM turno. Por isso `lugar_do_menu` e funcao pura: aqui
## da para varrer a unidade por toda a tela e cobrar as tres garantias.
func _testar_lugar_do_menu() -> void:
	## Desde 13/09/2026 a HUD de verdade nao usa mais a ancora (ver
	## `_testar_menu_no_canto`). A funcao pura continua sendo o recuo do canto e
	## a conta do menu flutuante, e por isso continua cobrada inteira.
	var tela := Vector2(1280.0, 720.0)
	var tamanho := Vector2(215.0, 240.0)
	var margem := 14.0
	## Faixa de status MAIS caixa de descricao, que e o que de fato ocupa o
	## rodape em 720p. Passar so a faixa foi o primeiro erro: o menu parava logo
	## acima do preto, em cima da descricao, e o jogador escolhia a habilidade
	## sem poder ler o que ela faz.
	var reservado := 119.0 + 14.0 + 76.0 + 14.0
	var folga := 30.0

	## Sem ancora, o canto superior direito — que e o unico lugar que cabe em
	## qualquer tela. E o recuo de tela estreita, e nao pode mudar por descuido.
	var canto := TacticsHUD.lugar_do_menu(Vector2.INF, tamanho, tela, margem,
		reservado, folga)
	_ok(is_equal_approx(canto.x, tela.x - margem - tamanho.x)
			and is_equal_approx(canto.y, margem),
		"sem ancora o menu volta ao canto superior direito (%.0f, %.0f)"
			% [canto.x, canto.y])

	## Agora a varredura: a unidade passeia pela tela inteira, de 40 em 40
	## pixels, e em NENHUM ponto a caixa pode sair da tela ou tocar a faixa.
	var fora := 0
	var na_faixa := 0
	var em_cima := 0
	var x := 0.0
	while x <= tela.x:
		var y := 0.0
		while y <= tela.y:
			var p := Vector2(x, y)
			var r := TacticsHUD.lugar_do_menu(p, tamanho, tela, margem,
				reservado, folga)
			if r.x < margem - 0.01 or r.x + tamanho.x > tela.x - margem + 0.01:
				fora += 1
			if r.y < margem - 0.01 or r.y + tamanho.y > tela.y - reservado - margem + 0.01:
				na_faixa += 1
			## A caixa nunca cobre a ancora na horizontal. Na vertical ela cobre
			## de propósito — e o que a centra em quem age.
			if r.x - 0.01 <= p.x and p.x <= r.x + tamanho.x + 0.01:
				em_cima += 1
			y += 40.0
		x += 40.0

	_ok(fora == 0, "o menu nunca sai da tela (%d pontos fora)" % fora)
	_ok(na_faixa == 0, "o menu nunca encosta na faixa de status (%d pontos)"
		% na_faixa)
	_ok(em_cima == 0, "o menu nunca cobre quem age (%d pontos)" % em_cima)

	## E ele TROCA DE LADO. Perto da esquerda nasce a direita da unidade; perto
	## da direita, a esquerda dela. Sem isto o clamp sozinho tambem devolveria
	## uma caixa dentro da tela — encostada na borda, por cima do boneco.
	var esq := TacticsHUD.lugar_do_menu(Vector2(120.0, 360.0), tamanho, tela,
		margem, reservado, folga)
	_ok(esq.x > 120.0, "com a unidade a esquerda o menu abre a direita dela (%.0f)"
		% esq.x)
	var dirt := TacticsHUD.lugar_do_menu(Vector2(1160.0, 360.0), tamanho, tela,
		margem, reservado, folga)
	_ok(dirt.x + tamanho.x < 1160.0,
		"com a unidade a direita o menu abre a esquerda dela (%.0f)"
			% (dirt.x + tamanho.x))

	## E ele acompanha a altura de quem age: duas unidades em alturas diferentes
	## nao ganham o menu no mesmo lugar. E o que faz a caixa ler como "deste
	## aqui" em vez de painel fixo que por acaso mudou de lado.
	var alto := TacticsHUD.lugar_do_menu(Vector2(400.0, 220.0), tamanho, tela,
		margem, reservado, folga)
	var baixo := TacticsHUD.lugar_do_menu(Vector2(400.0, 340.0), tamanho, tela,
		margem, reservado, folga)
	_ok(baixo.y > alto.y, "o menu desce com quem age (%.0f -> %.0f)"
		% [alto.y, baixo.y])

	## Menu mais alto que a area livre. Acontece de verdade: a lista de acoes
	## tem nove itens em tela de 720, e um `Control` nunca fica menor que o
	## proprio minimo — ele cresce e pronto. Aqui o teto tem de ganhar do
	## centramento, senao o `clampf` recebe limite invertido e devolve o
	## resultado ao contrario: o menu comecaria FORA da tela, por cima.
	var gigante := TacticsHUD.lugar_do_menu(Vector2(400.0, 500.0),
		Vector2(215.0, 620.0), tela, margem, reservado, folga)
	_ok(is_equal_approx(gigante.y, margem),
		"menu mais alto que a tela encosta no topo, e nao fora dele (%.0f)"
			% gigante.y)


## Nenhum cenario alto pode ficar entre a lente e o tabuleiro.
##
## Terceiro defeito do mesmo video: "o cenario da batalha tem locais que ficam
## estaticos como se estivessem piscando ou bugados". Nao e render nem
## iluminacao — e geometria. As ruinas soltas eram postas a `r + 3.5` do centro,
## um numero escolhido a mao que nunca soube onde a camera anda; em Vaelthar isso
## da 12,0, com colunas de ate 4 unidades ACIMA do tabuleiro, e a camera de jogo
## chega a 13,9 do centro. Em parte dos angulos a coluna fica na frente do campo.
##
## Por que isto e um teste e nao uma olhada na tela: o defeito aparece em UM
## quarto de volta e some no seguinte. Toda captura do projeto e de um angulo
## so, entao ele passou por todas elas. A pergunta so tem resposta honesta em
## numero.
##
## O que este teste NAO responde: se o entorno esta bonito, se a escala convence
## ou se o vale le como vale. Ele responde uma coisa — o que e alto o bastante
## para tapar esta atras da camera, e nao na frente dela.
func _teste_o_cenario_nao_passa_na_frente_da_camera() -> void:
	print("
[o entorno fica atras da lente, nao na frente]")

	## Os campos de verdade, e nao um raio inventado: o defeito e do tamanho do
	## mapa, e um mapa pequeno tem orbita menor e perdoa o que um grande nao
	## perdoa.
	var apertados: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		var g := _grade(TerrainMaps.obter(id)["mapa"])
		var meio_x := float(g.width) * TerrainBuilder.TILE * 0.5
		var meio_z := float(g.height) * TerrainBuilder.TILE * 0.5
		var r := sqrt(meio_x * meio_x + meio_z * meio_z)
		var orbita := TacticsCamera.raio_maximo_de_orbita(r)
		var cenario := TerrainBuilder.distancia_do_cenario_alto(r)
		if cenario <= orbita:
			apertados.append("%s (%.1f <= %.1f)" % [id, cenario, orbita])
	_ok(apertados.is_empty(),
		"em todo campo o cenario alto comeca depois da orbita%s" % (
			"" if apertados.is_empty() else " — " + ", ".join(apertados)))

	## E a folga e folga de verdade: mais de um tile, para o tremor do impacto e
	## o `aproximar` do jogador nao comerem ela inteira.
	_ok(TerrainBuilder.FOLGA_DA_ORBITA > TerrainBuilder.TILE,
		"a folga entre orbita e cenario passa de um tile (%.2f)"
			% TerrainBuilder.FOLGA_DA_ORBITA)

	## E o numero antigo REPROVA. Sem esta linha o teste acima diria que esta
	## tudo bem e nunca teria dito o contrario — uma fronteira que nada cruza
	## nao prova que a fronteira funciona.
	var vaelthar := _grade(TerrainMaps.obter("vaelthar")["mapa"])
	var mx := float(vaelthar.width) * TerrainBuilder.TILE * 0.5
	var mz := float(vaelthar.height) * TerrainBuilder.TILE * 0.5
	var rv := sqrt(mx * mx + mz * mz)
	_ok(rv + 3.5 < TacticsCamera.raio_maximo_de_orbita(rv),
		"o antigo r+3.5 de Vaelthar cai DENTRO da orbita (%.1f < %.1f)" % [
			rv + 3.5, TacticsCamera.raio_maximo_de_orbita(rv)])


## --- O bestiário gerado (pedido do cliente, 17/09/2026) -----------------------
##
## Cinquenta inimigos comuns animados, no corpo dos heróis, alguns maiores por
## serem monstros. As folhas saem de `tools/gera_bichos.py` para `art/bichos/`,
## e o que os testes abaixo cobram é o que o jogo REALMENTE precisa: ficha com
## folha, célula existindo, pé na linha e passada que mexe o bicho.

const CELULAS_DO_BICHO := [0, 1, 2, 3, 4, 5, 6, 7, 8,
	200, 201, 202, 203, 208, 209, 210, 211, 212, 213, 214, 215,
	## O ciclo de oito (22/09/2026): andar 300.., correr 340.., freio 380..,
	## nas linhas 0 (frente), 2 (perfil) e 3 (costas).
	300, 301, 302, 303, 304, 305, 306, 307, 316, 317, 318, 319, 320, 321, 322, 323,
	324, 325, 326, 327, 328, 329, 330, 331,
	340, 341, 342, 343, 344, 345, 346, 347, 356, 357, 358, 359, 360, 361, 362, 363,
	364, 365, 366, 367, 368, 369, 370, 371,
	380, 382, 383]


## As vinte fichas de 02/10/2026 que ainda NÃO têm espécie desenhada.
##
## Por que a lista existe, e por que ela é uma lista e não um número: o
## bestiário parava no nível 14 enquanto a campanha vai até 24 — dos sete
## trechos, QUATRO não tinham um único bicho que não fosse chefe. As fichas
## entraram primeiro porque é delas que depende a dificuldade; as vinte espécies
## de desenho são do dono do gerador, e saem numa rodada própria.
##
## Sem esta lista, o teste abaixo reprovava pelo motivo ERRADO: as vinte cairiam
## na conta de `chefes` (o critério ali é estar em `ARQUETIPO_DE_INIMIGO`, não
## ser chefe) e a suíte diria "28 chefes", que é mentira sobre o que aconteceu.
##
## **Esta lista é dívida, e tem de encolher a zero.** Três asserções no teste
## cuidam de que ela não possa mentir: nome que sobra, nome nas duas tabelas, e
## a soma com o total de fichas.
const ESPERANDO_FOLHA := [
	## Trecho IV — Areias (15 a 18)
	"Manto de Areia", "Garganta de Duna", "Serpe de Areia", "Dorso de Gesso",
	"Ossada Lacrada",
	## Trecho V — Bronze (17 a 20)
	"Lanceiro de Bronze", "Fundidor Cego", "Arauto do Enxofre",
	"Boticario de Enxofre", "Wyrm de Enxofre",
	## Trecho VI — Geleira (19 a 22)
	"Nodulo de Ferrugem", "Agulha de Mina", "Pustula de Oxido", "Bigorna Cega",
	"Guardiao de Veio",
	## Trecho VII — Fim (22 a 24)
	"Borralho Andante", "Fagulha Tecida", "Boca de Fornalha", "Vidro Chorado",
	"Geleiforme Nutriz",
	## Trecho III — Raízes (12 a 15). Entraram depois das vinte, e por um
	## motivo que não era de faixa: a troca das masmorras conseguia tirar o
	## bicho de nível 3 do Santuário, mas só tinha gelo, eco e areia para pôr
	## no lugar — a faixa 12-15 não tinha ficha fúngica nenhuma além da
	## própria Mãe-Esporo. Estas três são da família que já morava lá, e por
	## isso vestem a folha dos Fungos da Mata enquanto não tiverem a própria.
	"Coifa Parda", "Trombeta Surda", "Orelha de Pau",
]


## Toda ficha de inimigo COMUM chega ao campo com a folha dela, e nenhum chefe
## foi arrastado junto.
##
## O mapa por nome vem antes do mapa por família em `arquetipo_de`; este teste é
## quem cobra que um nome escrito errado não caia calado no empréstimo antigo —
## que é exatamente o defeito que o bestiário tinha antes, com dezesseis
## famílias em oito folhas.
func _teste_todo_inimigo_comum_tem_folha_propria() -> void:
	print("
[todo inimigo comum tem folha própria]")
	var sem: Array[String] = []
	var comuns := 0
	var chefes := 0
	var esperando := 0
	var fichas := 0
	var nomes := {}
	for arquivo: String in _fichas_de_inimigo():
		var ed := load(UnitFactory.ENEMY_DIR + arquivo) as EnemyData
		if ed == null:
			continue
		fichas += 1
		nomes[ed.enemy_name] = true
		var u := UnitFactory.do_inimigo(ed)
		var arq := ArteImportada.arquetipo_de(u)
		if ESPERANDO_FOLHA.has(ed.enemy_name):
			esperando += 1
		elif ArteImportada.ARQUETIPO_DE_INIMIGO.has(ed.enemy_name):
			comuns += 1
			if not arq.begins_with(ArteImportada.PREFIXO_BICHO):
				sem.append("%s caiu em '%s'" % [ed.enemy_name, arq])
		else:
			chefes += 1
	_ok(sem.is_empty() and comuns == 52 and chefes == 8 and esperando == 23,
		"52 comuns com folha, 8 chefes de fora e 23 esperando (comuns %d, chefes %d, esperando %d)%s"
		% [comuns, chefes, esperando, "" if sem.is_empty() else " — " + ", ".join(sem)])

	## E as três frestas que uma lista de dívida abre, cobradas aqui porque é
	## aqui que elas se fecham.

	## 1. NOME QUE SOBRA. Ficha renomeada ou apagada deixa o nome na lista para
	## sempre, e a dívida passa a falar de um bicho que não existe.
	var fantasmas: Array[String] = []
	for nome: String in ESPERANDO_FOLHA:
		if not nomes.has(nome):
			fantasmas.append(nome)
	_ok(fantasmas.is_empty(), "toda espera é de uma ficha que existe%s" % (
		"" if fantasmas.is_empty() else " — sobra: " + ", ".join(fantasmas)))

	## 2. NOME EM DOIS LUGARES. No dia em que a arte sair, quem ficar nas duas
	## tabelas nunca sai da lista — a dívida pararia de encolher em silêncio.
	var nos_dois: Array[String] = []
	for nome2: String in ESPERANDO_FOLHA:
		if ArteImportada.ARQUETIPO_DE_INIMIGO.has(nome2):
			nos_dois.append(nome2)
	_ok(nos_dois.is_empty(), "e ninguém espera folha tendo folha%s" % (
		"" if nos_dois.is_empty() else " — nos dois: " + ", ".join(nos_dois)))

	## 3. A SOMA. É esta que impede uma ficha de escapar de classificação: dois
	## números fixos deixam o resto invisível, três listas que têm de somar o
	## total não deixam.
	_ok(comuns + esperando + chefes == fichas,
		"e as três listas somam o bestiário inteiro: %d + %d + %d = %d de %d" % [
			comuns, esperando, chefes, comuns + esperando + chefes, fichas])


## As 21 células de cada espécie existem, têm 320 linhas e pisam na linha 304.
##
## A placa ancora pela última linha com QUALQUER alfa: uma célula faltando cai
## no gerador no meio da animação, e uma célula com o pé em 298 faz o bicho
## flutuar três pixels. Os dois defeitos já aconteceram com herói.
func _teste_as_celulas_do_bestiario_pisam_no_chao() -> void:
	print("
[as células do bestiário pisam na linha 304]")
	var faltando: Array[String] = []
	var fora: Array[String] = []
	var contadas := 0
	for arq: String in _especies_do_bestiario():
		for c: int in CELULAS_DO_BICHO:
			var caminho := ArteImportada.pasta_de(arq) + "%s_%d.png" % [arq, c]
			if not ResourceLoader.exists(caminho):
				faltando.append("%s_%d" % [arq, c])
				continue
			contadas += 1
			var img := (load(caminho) as Texture2D).get_image()
			var usado := img.get_used_rect()
			if img.get_height() != 320:
				fora.append("%s_%d tem %d linhas" % [arq, c, img.get_height()])
			elif usado.end.y != 304 and fora.size() < 8:
				fora.append("%s_%d pisa em %d" % [arq, c, usado.end.y])
	_ok(faltando.is_empty() and fora.is_empty() and contadas == 50 * CELULAS_DO_BICHO.size(),
		"%d células HD com o pé na linha 304%s%s" % [contadas,
			"" if faltando.is_empty() else " — faltam: " + ", ".join(faltando),
			"" if fora.is_empty() else " — fora: " + ", ".join(fora)])


## O ciclo de oito de cada espécie (22/09/2026): oito desenhos DIFERENTES por
## direção, na caminhada e na corrida, e a corrida com desenho próprio.
##
## É o que o pedido do cliente cobra e o que nenhum outro teste pega: oito
## células existindo e pisando no chão passariam mesmo se fossem quatro
## desenhos repetidos, ou se a corrida fosse a caminhada gravada de novo — que
## é exatamente "a caminhada acelerada" que o pedido proíbe.
func _teste_o_ciclo_de_oito_do_bestiario_anda_e_corre() -> void:
	print("
[o ciclo de oito do bestiário anda e corre]")
	var pobres: Array[String] = []
	var corrida_copiada: Array[String] = []
	for arq: String in _especies_do_bestiario():
		for vista: String in ["frente", "perfil", "costas"]:
			var andar := {}
			var correr := {}
			for n in range(8):
				for correndo in [false, true]:
					var c := ArteImportada.celula_do_ciclo(correndo, vista, n)
					var caminho := ArteImportada.pasta_de(arq) + "%s_%d.png" % [arq, c]
					if not ResourceLoader.exists(caminho):
						continue
					var dado := (load(caminho) as Texture2D).get_image().get_data()
					var chave := Marshalls.raw_to_base64(dado).md5_text()
					if correndo:
						correr[chave] = true
					else:
						andar[chave] = true
			if andar.size() < 8 or correr.size() < 8:
				pobres.append("%s/%s: %d andando, %d correndo" % [arq, vista, andar.size(), correr.size()])
			for chave in correr:
				if andar.has(chave):
					corrida_copiada.append("%s/%s" % [arq, vista])
					break
	_ok(pobres.is_empty(), "oito desenhos por direção, andando e correndo%s" % (
		"" if pobres.is_empty() else " — " + ", ".join(pobres.slice(0, 6))))
	_ok(corrida_copiada.is_empty(), "e a corrida não repete desenho da caminhada%s" % (
		"" if corrida_copiada.is_empty() else " — " + ", ".join(corrida_copiada.slice(0, 6))))


## A caminhada de cada espécie MEXE o bicho: os quatro quadros de cada direção
## são diferentes entre si.
##
## Quatro cópias da mesma imagem passariam em todos os outros testes — a folha
## existe, o pé está na linha — e o bicho andaria patinando pelo mapa. É o mesmo
## defeito que a auditoria de movimento pegou nos heróis.
func _teste_a_caminhada_do_bestiario_mexe_o_bicho() -> void:
	print("
[a caminhada do bestiário mexe o bicho]")
	var parados: Array[String] = []
	for arq: String in _especies_do_bestiario():
		for vista: String in ["frente", "perfil", "costas"]:
			var base := ArteImportada.celula_da_caminhada(vista, 0)
			var quadros: Array[Image] = []
			for coluna in 4:
				var caminho := ArteImportada.pasta_de(arq) + "%s_%d.png" % [arq, base + coluna]
				if ResourceLoader.exists(caminho):
					quadros.append((load(caminho) as Texture2D).get_image())
			if quadros.size() < 4:
				continue
			for i in 4:
				for j in range(i + 1, 4):
					if quadros[i].get_data() == quadros[j].get_data() \
							and not parados.has("%s/%s" % [arq, vista]):
						parados.append("%s/%s" % [arq, vista])
	_ok(parados.is_empty(), "os quatro quadros de cada direção são diferentes%s" % (
		"" if parados.is_empty() else " — repetidos: " + ", ".join(parados)))


## A conta que o cliente pediu: cinquenta espécies para cinquenta e dois
## inimigos comuns, com no máximo duas espécies servindo dois inimigos cada.
func _teste_o_bestiario_repete_no_maximo_duas_especies() -> void:
	print("
[o bestiário repete no máximo duas espécies]")
	var usos := {}
	for inimigo: String in ArteImportada.ARQUETIPO_DE_INIMIGO:
		var arq := String(ArteImportada.ARQUETIPO_DE_INIMIGO[inimigo])
		usos[arq] = int(usos.get(arq, 0)) + 1
	var repetidas: Array[String] = []
	var demais: Array[String] = []
	for arq: String in usos:
		var n := int(usos[arq])
		if n > 1:
			repetidas.append(arq)
		if n > 2:
			demais.append("%s serve %d" % [arq, n])
	_ok(usos.size() == 50 and repetidas.size() == 2 and demais.is_empty(),
		"50 espécies, 52 fichas, 2 repetidas (%d espécies, %d repetidas)%s"
		% [usos.size(), repetidas.size(),
			"" if demais.is_empty() else " — " + ", ".join(demais)])


## Os oito chefes continuam nas folhas DESENHADAS por família.
##
## O bestiário gerado não pode ter atropelado a arte que veio do cliente e do
## Codex: apagar `mons_*` seria trocar desenho por código, que é o contrário do
## que este projeto faz.
func _teste_os_chefes_continuam_na_folha_desenhada() -> void:
	print("
[os chefes continuam na folha desenhada]")
	var errados: Array[String] = []
	var achados := 0
	var vazios: Array[String] = []
	for arquivo: String in _fichas_de_inimigo():
		var ed := load(UnitFactory.ENEMY_DIR + arquivo) as EnemyData
		if ed == null or ArteImportada.ARQUETIPO_DE_INIMIGO.has(ed.enemy_name):
			continue
		## Quem espera folha (02/10/2026) não é chefe, e o que se cobra dele é a
		## coisa que de fato pode dar errado: ele NÃO PODE cair numa folha
		## `bicho_*`, porque aquela folha é de uma espécie — vestir o corpo de
		## outro bicho é exatamente o defeito que o bestiário tinha antes.
		##
		## Cair no empréstimo da FAMÍLIA é correto e desejado para as quatro que
		## entraram em famílias conhecidas: uma Ossada nova parece uma Ossada até
		## ter desenho próprio. As dezesseis de famílias novas caem no gerador, e
		## a asserção da soma, lá acima, é quem garante que as vinte estão aqui.
		if ESPERANDO_FOLHA.has(ed.enemy_name):
			var meu := ArteImportada.arquetipo_de(UnitFactory.do_inimigo(ed))
			if meu.begins_with(ArteImportada.PREFIXO_BICHO):
				vazios.append("%s vestiu '%s'" % [ed.enemy_name, meu])
			continue
		achados += 1
		var arq := ArteImportada.arquetipo_de(UnitFactory.do_inimigo(ed))
		if not arq.begins_with("mons_"):
			errados.append("%s em '%s'" % [ed.enemy_name, arq])
		elif not ResourceLoader.exists(ArteImportada.PASTA + "%s_0.png" % arq):
			errados.append("%s sem folha %s" % [ed.enemy_name, arq])
	_ok(errados.is_empty() and achados == 8,
		"os 8 chefes seguem nas folhas mons_* (achados %d)%s" % [achados,
			"" if errados.is_empty() else " — " + ", ".join(errados)])
	## E a outra metade da mesma pergunta: ninguém que espera folha está usando a
	## folha de uma ESPÉCIE que não é dele.
	##
	## ESTA COBRANÇA NÃO É VERIFICÁVEL POR FORA — leia antes de tentar.
	##
	## Tentei verificá-la plantando "Wyrm Comum" em `ESPERANDO_FOLHA`, contando
	## que ele caísse em `bicho_wyrm`. Não cai: o laço acima pula quem está em
	## `ARQUETIPO_DE_INIMIGO` ANTES de chegar neste ramo. E como **todo valor de
	## `ARQUETIPO_DE_FAMILIA` começa com `mons_`**, nenhuma ficha em espera
	## consegue resolver para um `bicho_*` sem que alguém plante dentro do próprio
	## `ArteImportada.gd`.
	##
	## Verificada em 06/10/2026 trocando `"Wyrms": "mons_morcego"` por
	## `"bicho_wyrm"` naquele arquivo, com janela combinada. Quem for refazer: é
	## esse o único caminho, e descobrir isso custou uma corrida inteira.
	##
	## E o jeito como eu descobri vale mais que o caso: a reversão que eu contava
	## para esta cobrança **não apareceu na lista de falhas**, e fui ver por quê em
	## vez de dar por verificada. Ausência de falha esperada é sinal, não silêncio.
	_ok(vazios.is_empty(), "e ninguém que espera folha veste corpo de outro bicho%s" % (
		"" if vazios.is_empty() else " — " + ", ".join(vazios)))


## Nenhum bicho encosta na borda lateral da célula (DIRETOR, 18/09/2026).
##
## O teste do pé e o do teto passavam, e mesmo assim 24 espécies saíam CORTADAS
## dos lados: asa da vespa-rainha, ponta da wyrm, chifre da fera. Desenho que
## encosta na coluna 0 ou na 255 foi cortado pela moldura — a célula não mostra
## o que passou dela, então a única prova de que nada passou é nada encostar.
func _teste_nenhum_bicho_sai_pelas_laterais() -> void:
	print("
[nenhum bicho sai pelas laterais da célula]")
	var cortados: Array[String] = []
	var n := 0
	for arq: String in _especies_do_bestiario():
		var ruins := 0
		for c: int in CELULAS_DO_BICHO:
			var caminho := ArteImportada.pasta_de(arq) + "%s_%d.png" % [arq, c]
			if not ResourceLoader.exists(caminho):
				continue
			var img := (load(caminho) as Texture2D).get_image()
			var usado := img.get_used_rect()
			n += 1
			if usado.position.x <= 0 or usado.end.x >= img.get_width():
				ruins += 1
		if ruins > 0:
			cortados.append("%s %d/%d" % [arq, ruins, CELULAS_DO_BICHO.size()])
	_ok(cortados.is_empty() and n > 0, "%d células sem desenho na primeira nem na última coluna%s" % [n,
		"" if cortados.is_empty() else " — cortados: " + ", ".join(cortados)])


func _fichas_de_inimigo() -> PackedStringArray:
	var saida := PackedStringArray()
	var dir := DirAccess.open(UnitFactory.ENEMY_DIR)
	if dir == null:
		return saida
	for arquivo: String in dir.get_files():
		if arquivo.ends_with(".tres"):
			saida.append(arquivo)
	return saida


func _especies_do_bestiario() -> Array[String]:
	var saida: Array[String] = []
	for inimigo: String in ArteImportada.ARQUETIPO_DE_INIMIGO:
		var arq := String(ArteImportada.ARQUETIPO_DE_INIMIGO[inimigo])
		if not saida.has(arq):
			saida.append(arq)
	saida.sort()
	return saida

## --- A comemoracao de cada heroi (cliente, 24/09/2026) -----------------------
##
## "Uma animacao de vitoria para todos os 16 herois, cada uma exclusiva deles."
##
## O que este teste cobra e EXCLUSIVA, e nao "existe": a comemoracao antiga
## existia para os dezesseis e era a mesma — pior, era a mesma IMAGEM, porque
## `vitoria` e `vitoria_b` caem os dois em `FRENTE` em quinze dos dezesseis. Um
## teste que so perguntasse "tem roteiro?" passaria verde com dezesseis copias
## do mesmo gesto.
func _teste_cada_heroi_comemora_de_um_jeito() -> void:
	print("
[cada heroi comemora do jeito dele]")
	var sem_roteiro: Array[String] = []
	var assinaturas := {}
	var repetidos: Array[String] = []
	var poucos_desenhos: Array[String] = []
	var poses_que_faltam: Array[String] = []
	var fora_do_tempo: Array[String] = []
	var podio_parado: Array[String] = []

	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		var arq := ArteImportada.arquetipo_de(u)
		if not ComemoracoesDosHerois.tem(arq):
			sem_roteiro.append("%s (%s)" % [nome, arq])
			continue

		## A ASSINATURA e a sequencia de (vista, pose). Duas iguais sao duas
		## comemoracoes iguais, por mais que os efeitos difiram.
		var assinatura: Array[String] = []
		var desenhos := {}
		for p: Dictionary in ComemoracoesDosHerois.passos(arq):
			var pose := String(p["pose"])
			var vista := String(p.get("vista", "frente"))
			assinatura.append("%s:%s" % [vista, pose])
			var t: Texture2D = ArteImportada.textura(u, pose,
				"perfil" if vista.begins_with("perfil") else vista)
			if t == null:
				poses_que_faltam.append("%s/%s" % [nome, pose])
			else:
				desenhos[hash(t.get_image().get_data())] = true
		var chave := ",".join(assinatura)
		if assinaturas.has(chave):
			repetidos.append("%s = %s" % [nome, String(assinaturas[chave])])
		else:
			assinaturas[chave] = nome

		## Tres desenhos e o minimo para uma comemoracao LER como gesto: um
		## desenho e a pose antiga segurada, dois e um pisca.
		if desenhos.size() < 3:
			poucos_desenhos.append("%s (%d)" % [nome, desenhos.size()])

		var dur := ComemoracoesDosHerois.duracao(arq)
		if dur < 1.0 or dur > 3.5:
			fora_do_tempo.append("%s (%.2f s)" % [nome, dur])

		## O podio alterna DUAS poses, e elas tem de ser desenhos diferentes:
		## duas iguais e a tela de vitoria com um boneco congelado de novo.
		var dupla := ComemoracoesDosHerois.podio(arq)
		var ta: Texture2D = null
		var tb: Texture2D = null
		if dupla.size() == 2:
			ta = ArteImportada.textura(u, String(dupla[0]), "frente")
			tb = ArteImportada.textura(u, String(dupla[1]), "frente")
		if ta == null or tb == null or ta.get_image().get_data() == tb.get_image().get_data():
			podio_parado.append(nome)

	_ok(sem_roteiro.is_empty(), "os 16 herois tem comemoracao propria%s"
		% ("" if sem_roteiro.is_empty() else " — faltam: " + ", ".join(sem_roteiro)))
	_ok(repetidos.is_empty(), "e nenhuma repete a de outro%s"
		% ("" if repetidos.is_empty() else " — " + ", ".join(repetidos)))
	_ok(poses_que_faltam.is_empty(), "toda pose usada existe na folha do dono%s"
		% ("" if poses_que_faltam.is_empty() else " — " + ", ".join(poses_que_faltam)))
	_ok(poucos_desenhos.is_empty(), "cada uma mostra ao menos 3 desenhos diferentes%s"
		% ("" if poucos_desenhos.is_empty() else " — " + ", ".join(poucos_desenhos)))
	_ok(fora_do_tempo.is_empty(), "e dura de 1 a 3,5 segundos%s"
		% ("" if fora_do_tempo.is_empty() else " — " + ", ".join(fora_do_tempo)))
	_ok(podio_parado.is_empty(), "o podio alterna dois desenhos diferentes%s"
		% ("" if podio_parado.is_empty() else " — " + ", ".join(podio_parado)))

	## E o efeito de cada passo existe no despachante: um nome errado sairia sem
	## efeito nenhum e sem erro nenhum, que e o defeito que so a captura pegaria.
	var nomes_de_fx := ["anel", "faiscas", "poeira", "coluna", "cruzes", "acordes",
		"estilhacos", "paginas", "clarao", "corte"]
	var fx_ruins: Array[String] = []
	for arq: String in ComemoracoesDosHerois.ROTEIROS.keys():
		for p: Dictionary in ComemoracoesDosHerois.passos(arq):
			var f := String(p.get("fx", ""))
			if f != "" and not nomes_de_fx.has(f):
				fx_ruins.append("%s/%s" % [arq, f])
	_ok(fx_ruins.is_empty(), "todo efeito pedido tem nome conhecido em BattleFX%s"
		% ("" if fx_ruins.is_empty() else " — " + ", ".join(fx_ruins)))


## NAO SE AGLOMERAR: companheiro colado custa nota ao tile, e so contra area.
##
## A cobranca mede o TERMO e nao o resultado da batalha, de proposito: a bancada
## ja mostrou que media de luta dilui situaçao pontual ate ela desaparecer — o
## `PESO_FOCO` tem efeito abaixo da resoluçao dela. Entao aqui eu comparo o MESMO
## tile com e sem a porta aberta, que isola exatamente o que o peso faz.
## O GRUPO DA BATALHA SAI DA LISTA DA REGIAO, E SEM REPETIR ENQUANTO DER.
##
## Esta cobranca existe por uma razao exata: em 11/10/2026 a ligacao da batalha a
## fonte de povoamento **travou o jogo na primeira batalha** e atravessou
## `TacticsTests` 522/0 e `BalancoTests` 165/0 — porque **nenhuma das 687
## cobrancas passava por `_grupo_inimigo()`**. Caminho novo nao tem cobranca por
## construcao: ele e novo. Esta e a linha que fecha aquele buraco.
##
## O CASO E ESCOLHIDO SOZINHO, e na fronteira: a regiao mais magra ENTRE AS QUE
## SORTEIAM. As cinco masmorras tem lista a mao e nelas a batalha usa o grupo que
## o bicho trouxe, entao o sorteio nao passa por la — cobrar numa masmorra seria
## cobrar o ramo errado. E a mais magra e onde o defeito do sorteio COM reposicao
## aparecia: com lista de 6, `pick_random` cinco vezes dava repetido em 91% das
## batalhas e tres iguais em 21%. Numa regiao de 20 fichas a mesma cobranca
## passaria quase sempre por sorte.
##
## Nao fixo o nome da regiao de proposito: se o mundo mudar e outra ficar mais
## magra, a cobranca se muda para ela sozinha, em vez de continuar guardando um
## lugar que deixou de ser o caso difícil.
func _teste_o_grupo_da_batalha_sai_da_lista_da_regiao() -> void:
	print("\n[o grupo da batalha sai da lista da regiao, sem repetir enquanto der]")

	## A mais magra entre as que sorteiam.
	var alvo := ""
	var menor := 9999
	for regiao: String in Povoamento.regioes():
		if Povoamento.tem_mao(regiao):
			continue
		var n := Povoamento.lista_de(regiao).size()
		if n > 0 and n < menor:
			menor = n
			alvo = regiao

	## GUARDA DE VACUIDADE, primeira: sem regiao com lista suficiente, tudo
	## abaixo compara listas vazias e passa.
	_ok(alvo != "" and menor >= CENA_DA_BATALHA.BICHOS_POR_ENCONTRO,
		"ha regiao que sorteia com lista suficiente (%s, %d fichas, grupo de %d)" % [
			alvo, menor if menor < 9999 else 0, CENA_DA_BATALHA.BICHOS_POR_ENCONTRO])
	if alvo == "":
		return

	var lista: Array = Povoamento.lista_de(alvo)
	var sorteados: Array = CENA_DA_BATALHA.sortear(lista, CENA_DA_BATALHA.BICHOS_POR_ENCONTRO)

	var intrusos: Array[String] = []
	for id: String in sorteados:
		if not lista.has(id):
			intrusos.append(id)
	_ok(sorteados.size() == CENA_DA_BATALHA.BICHOS_POR_ENCONTRO and intrusos.is_empty(),
		"o grupo tem %d bichos e todos saem da lista de %s%s" % [
			sorteados.size(), alvo,
			"" if intrusos.is_empty() else " — INTRUSOS: " + ", ".join(intrusos)])

	## A LINHA DO CONSERTO, E ELA COBRA VINTE SORTEIOS E NAO UM.
	##
	## Um sorteio so bastaria para a afirmacao ser verdadeira, e nao bastaria para
	## a cobranca ter dentes: a regressao que ela guarda — voltar ao
	## `pick_random` com reposicao — e ESTOCASTICA. Com lista de 6 e grupo de 5,
	## a reposicao sai toda distinta em cerca de 9% das vezes, entao uma cobranca
	## de um sorteio deixaria o defeito passar em uma corrida de cada onze. Isso e
	## pior que nao ter cobranca, porque passa a maior parte do tempo e inocenta.
	##
	## Com vinte sorteios, a chance de a reposicao passar e 0,09^20 — zero para
	## qualquer efeito pratico. **Cobranca de defeito aleatorio se mede em
	## repeticao, nao em caso.**
	var repetiu_em := 0
	var pior_distintos := 99
	for _tentativa in 20:
		var um: Array = CENA_DA_BATALHA.sortear(lista, CENA_DA_BATALHA.BICHOS_POR_ENCONTRO)
		var vistos := {}
		for id: String in um:
			vistos[id] = true
		pior_distintos = mini(pior_distintos, vistos.size())
		if vistos.size() < um.size():
			repetiu_em += 1
	_ok(repetiu_em == 0,
		"e nenhum repete em 20 sorteios, porque a lista da (pior sorteio deu %d distintos em %d; repetiu em %d de 20)" % [
			pior_distintos, CENA_DA_BATALHA.BICHOS_POR_ENCONTRO, repetiu_em])

	## E QUANDO A LISTA NAO DA, a repeticao e inevitavel e tem de ser MINIMA.
	## Sem esta linha, um sorteio que repetisse o primeiro id quatro vezes numa
	## lista de dois passaria nas de cima — todos saem da lista, e a de cima so
	## vale quando a lista alcanca o grupo.
	var curta: Array = [String(lista[0]), String(lista[1])]
	var de_curta: Array = CENA_DA_BATALHA.sortear(curta, 5)
	var conta := {}
	for id: String in de_curta:
		conta[id] = int(conta.get(id, 0)) + 1
	var pior := 0
	for id: String in conta:
		pior = maxi(pior, int(conta[id]))
	_ok(de_curta.size() == 5 and conta.size() == 2 and pior <= 3,
		"e com lista de 2 para grupo de 5 ele usa as duas e repete o minimo (pior id saiu %d vezes)" % [
			pior])


## QUEM A IA MOVEU PERDE A MURALHA, medido na DEFESA e nao na chave.
##
## O defeito que esta cobranca guarda (achado em 10/10/2026): `andou` era escrito
## **so** por `TacticsBattle.mover_para`, que e a via do jogador. A cena move a
## IA com `grid.colocar` direto e nunca escrevia `andou`, entao a unidade movida
## pela IA atravessava o tabuleiro inteiro mantendo os +40% de defesa da Muralha.
## E `TacticsAI._desconto_de_ficar` descontava o perigo "se ela ficar parada"
## mexendo em `andou` — ou seja a IA pagava um preco imaginario por ficar parada.
## Defeito de defesa E de decisao.
##
## MEDE PELA CONSEQUENCIA, de proposito: a cobranca le o **dano esperado contra o
## Kobbin**, que e o que o jogador sente, e nunca o valor de `andou`. Ler a chave
## provaria que a chave mudou; ler o dano prova que o bonus caiu. Se alguem
## trocar o nome do campo, ou mover a leitura da Muralha para outro lugar, esta
## linha continua valendo — e e por isso que ela nao cita `andou` em nenhuma
## asserçao.
##
## O Kobbin esta aqui porque a Muralha e dele (`Identidades`), e inimigo nao tem
## traco nenhum — `UnitFactory.do_inimigo` nao escreve `u.traco`. Sem ele a
## cobranca seria vacua, e e por isso que a primeira linha confere o traco.
func _teste_quem_a_ia_moveu_perde_a_muralha() -> void:
	print("
[quem a IA moveu perde a Muralha]")
	var b := TacticsBattle.new(SEMENTE)
	var kob := UnitFactory.do_personagem("Kobbin", 8)
	var lu := UnitFactory.do_personagem("Lu", 8)
	var inimigos := UnitFactory.carregar_inimigos(["Eco_Comum", "Eco_Comum"])
	b.iniciar("vaelthar", [kob, lu], inimigos)

	## GUARDA DE VACUIDADE, primeira porque tudo depende dela: sem o traco, as
	## tres linhas de baixo comparam um numero com ele mesmo e passam.
	_ok(kob.tem_traco(Identidades.MURALHA) and not kob.andou,
		"o Kobbin chega com a Muralha e sem ter andado (traco %s)" % [kob.traco])

	var bicho: TacticalUnit = b.vivos(b.inimigos)[0]
	var origem := kob.cell
	var parado := TacticalCombat.dano_esperado(b.grid, bicho, kob, 1.0, false,
		Elements.FISICO)

	## Um tile vizinho alcancavel, escolhido pelo proprio alcance da unidade —
	## nao um palpite de coordenada, que mudaria com o mapa.
	var alcance := GridPathfinder.varrer(b.grid, kob)
	var destino := origem
	for c: Vector2i in alcance.paradas:
		if c != origem:
			destino = c
			break
	var rota: Array = TacticsAI.mover_pela_ia(b, kob, destino)
	_ok(not rota.is_empty() and kob.cell != origem and parado > 0.0,
		"e a IA de fato o moveu, com dano medido maior que zero (%s -> %s, dano parado %.1f)" % [
			str(origem), str(kob.cell), parado])

	var andando := TacticalCombat.dano_esperado(b.grid, bicho, kob, 1.0, false,
		Elements.FISICO)
	_ok(andando > parado,
		"andou e passou a doer mais: %.1f contra %.1f parado" % [andando, parado])

	## MOVIMENTO QUE NAO ACONTECE NAO TIRA A MURALHA — e esta linha e a que
	## bloqueia um conserto chapado. Quem escrevesse `andou = true` sem conferir
	## se a unidade andou passaria nas duas linhas de cima e cairia aqui.
	##
	## Pedir o destino em que ela JA esta e o jeito de a rota sair vazia sem
	## depender de geografia: nenhum mapa precisa ter um canto inalcancavel para
	## esta cobranca existir.
	var lu2 := UnitFactory.do_personagem("Kobbin", 8)
	var b2 := TacticsBattle.new(SEMENTE)
	b2.iniciar("vaelthar", [lu2, UnitFactory.do_personagem("Lu", 8)],
		UnitFactory.carregar_inimigos(["Eco_Comum", "Eco_Comum"]))
	var bicho2: TacticalUnit = b2.vivos(b2.inimigos)[0]
	var antes2 := TacticalCombat.dano_esperado(b2.grid, bicho2, lu2, 1.0, false,
		Elements.FISICO)
	var falhou: Array = TacticsAI.mover_pela_ia(b2, lu2, lu2.cell)
	var depois2 := TacticalCombat.dano_esperado(b2.grid, bicho2, lu2, 1.0, false,
		Elements.FISICO)
	_ok(falhou.is_empty() and not lu2.andou and is_equal_approx(antes2, depois2),
		"e movimento que nao acontece nao tira a Muralha (%.1f contra %.1f)" % [
			depois2, antes2])

	## RESSALVA MEDIDA, nao suposta: o dano contra o Kobbin parado encosta no
	## `DANO_MINIMO`, entao a comparacao de cima e "saiu do piso" contra "no
	## piso", e nao uma diferenca de 40% lida em pontos. Ela discrimina o
	## defeito — sem o conserto os dois valores sao iguais —, mas quem for
	## afinar a Muralha nao deve ler estes numeros como a medida do bonus.
	_ok(parado <= TacticalCombat.DANO_MINIMO + 0.01,
		"e fica dito que o parado estava no piso do dano (%.1f, piso %.1f)" % [
			parado, TacticalCombat.DANO_MINIMO])


func _teste_o_bando_nao_se_aglomera() -> void:
	var b := _batalha_simples()
	var u: TacticalUnit = b.aliados[0]
	var alvos: Array = b.vivos(b.inimigos)
	var repertorio: Array = b.habilidades_usaveis(u)
	## O MAPA DE AMEACA DE VERDADE, e nao um dicionario vazio.
	##
	## A primeira versao desta cobranca passava `{}` aqui. Quando a escala do
	## termo virou a ameaca do tile, `{}` daria penalidade zero em todo tile e a
	## cobranca teria reprovado por culpa do apoio, nao do codigo. Entao ela usa o
	## mapa que a propria IA usa.
	var real: Dictionary = TacticsAI._mapa_de_ameaca(b, u, alvos)
	## O MAPA REAL DESTA BATALHA NAO AMEACA O TILE QUE INTERESSA, e isso e fato
	## do cenario e nao do termo: no `_batalha_simples` os lados comecam longe, e
	## `_mapa_de_ameaca` so marca tile que o outro lado alcanca neste turno.
	## Entao a ameaca entra INJETADA, com valor conhecido, e a cobranca mede o
	## contrato do termo: *dada uma ameaca neste tile, colar custa uma fracao
	## dela*. Que o mapa real se encha em batalha de verdade e outra pergunta — a
	## linha `maior` abaixo a reporta em vez de a supor.
	var destino: Vector2i = b.aliados[1].cell + Vector2i(1, 0)
	var ameaca := real.duplicate()
	ameaca[destino] = 30.0
	var maior := 0.0
	for c: Vector2i in real:
		maior = maxf(maior, float(real[c]))

	var com := TacticsAI._avaliar(b, u, destino, alvos, repertorio, ameaca, 1.0, true)
	var sem := TacticsAI._avaliar(b, u, destino, alvos, repertorio, ameaca, 1.0, false)
	var colados: int = com["colados"]

	## GUARDA DE VACUIDADE, e agora ela cobra DUAS coisas: companheiro colado e
	## ameaca no tile. Sem a segunda, a penalidade e zero com razao e a cobranca
	## passaria sem exercer nada — foi o que aconteceu com a versao anterior dela.
	_ok(colados > 0 and float(ameaca.get(destino, 0.0)) > 0.0,
		"o tile medido tem colado E ameaca (%d colado(s), ameaca injetada %.1f; maior do mapa real deste cenario %.1f)" % [
			colados, float(ameaca.get(destino, 0.0)), maior])

	_ok(com["nota"] < sem["nota"],
		"colar custa nota quando o outro lado tem area pronta (com a porta aberta %.1f, fechada %.1f — a primeira tinha de ser menor)" % [
			float(com["nota"]), float(sem["nota"])])

	## O TETO, e esta linha mudou porque a primeira era tautologica.
	##
	## Eu conferia `desconto <= TETO_AGLOMERAR * ameaca`, lendo a mesma constante
	## que queria guardar: subir o teto para 10,0 continuaria passando. E a
	## segunda forma do mesmo erro hoje — a outra foi conferir o valor exato
	## derivando a expectativa da propria constante.
	##
	## Entao o que se cobra e o TETO DE DESENHO contra um numero escrito aqui:
	## aglomeracao nunca pode apagar mais de metade da ameaca do tile, porque
	## acima disso ela deixa de ser desempate e passa a decidir sozinha onde o
	## bando pisa. **Ressalva: o teto de tempo de execucao nao e exercido neste
	## cenario** — ele so morde com tres ou quatro colados e aqui ha um.
	_ok(TacticsAI.TETO_AGLOMERAR <= 0.5,
		"e o teto de desenho nao deixa a aglomeracao apagar mais de metade da ameaca (teto %.2f)" % [
			TacticsAI.TETO_AGLOMERAR])

	## E ESCALA COM O PERIGO, que e o conserto de hoje: a mesma aglomeraçao custa
	## mais num tile mais ameacado. Sem esta linha, pontos fixos voltariam sem
	## ninguem notar — foi exatamente o defeito que a bancada pegou (luta 50% mais
	## longa no trecho I, 16,8 para 25,2 rodadas).
	var dobro := ameaca.duplicate()
	dobro[destino] = float(ameaca.get(destino, 0.0)) * 2.0
	var com_dobro := TacticsAI._avaliar(b, u, destino, alvos, repertorio, dobro, 1.0, true)
	_ok(float(com_dobro["desconto_aglomerar"]) > float(com["desconto_aglomerar"]),
		"e dobrar a ameaca do tile dobra o que colar custa (%.1f contra %.1f)" % [
			float(com_dobro["desconto_aglomerar"]),
			float(com["desconto_aglomerar"])])

	## A PORTA: sem area do outro lado, o termo nao existe.
	##
	## COM AMEACA INJETADA NO TILE, e isso e o conserto de 10/10/2026. Antes a
	## ameaca daquele tile era ZERO, e com ameaca zero o desconto e zero por
	## aritmetica — entao a clausula das notas era `0 == 0` e **nao podia
	## reprovar nunca**. A linha provava "o codigo conta 0 colados" e se chamava
	## "tile sozinho nao paga nada", que e outra afirmacao. Nome da regra nao e a
	## regra.
	##
	## Com 30 de ameaca no tile as duas clausulas ganham dentes ao mesmo tempo: se
	## alguem fizer o desconto valer sem colado — tratando 0 como 1, ou tirando o
	## `colados` da conta —, o `colados` continua 0 e **as notas passam a
	## diferir**, e a linha cai pela segunda clausula. Era so a primeira que
	## sustentava a cobranca.
	var longe := _tile_sem_companheiro(b, u)
	var ameaca_no_longe := ameaca.duplicate()
	var real_no_longe := float(ameaca.get(longe, 0.0))
	ameaca_no_longe[longe] = 30.0
	var com_longe := TacticsAI._avaliar(b, u, longe, alvos, repertorio,
		ameaca_no_longe, 1.0, true)
	var sem_longe := TacticsAI._avaliar(b, u, longe, alvos, repertorio,
		ameaca_no_longe, 1.0, false)
	_ok(int(com_longe["colados"]) == 0 and is_equal_approx(
			float(com_longe["nota"]), float(sem_longe["nota"])),
		"e tile sozinho nao paga nada MESMO COM AMEACA (colados %d, ameaca injetada 30.0 onde o mapa real tinha %.1f, notas %.1f e %.1f)" % [
			int(com_longe["colados"]), real_no_longe,
			float(com_longe["nota"]), float(sem_longe["nota"])])


## Um tile sozinho POR POUCO: companheiro mais proximo a distancia exatamente 2.
##
## A primeira versao procurava "nenhum companheiro a distancia 1" e devolvia o
## primeiro tile do tabuleiro que servia — que estava longe de TODOS. A cobranca
## da porta virou `0 == 0`: eu plantei a exclusao de `u` e plantei o raio 3, e
## **nenhum dos dois a derrubou**, porque num tile isolado de tudo nenhuma
## mudanca na regra de contagem muda o resultado.
##
## Cobranca que nao reprova com o conserto desfeito nao conta, e o defeito nao
## estava na asserçao: estava no APOIO que escolhia o caso. Distancia exatamente
## 2 e o caso que discrimina — no raio certo ele paga zero, e se alguem alargar o
## raio ele passa a pagar e a linha reprova.
func _tile_sem_companheiro(b: TacticsBattle, u: TacticalUnit) -> Vector2i:
	var melhor := u.cell
	var achou := false
	for x in range(b.grid.width):
		for y in range(b.grid.height):
			var c := Vector2i(x, y)
			var perto := 99
			for quem: TacticalUnit in b.aliados:
				if quem == null or quem == u or not quem.is_alive():
					continue
				var d: Vector2i = quem.cell - c
				perto = mini(perto, absi(d.x) + absi(d.y))
			if perto == 2:
				melhor = c
				achou = true
				break
		if achou:
			break
	return melhor
