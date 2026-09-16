extends Node

## As pernas se mexem DURANTE a caminhada? A resposta é por medição, não por
## olhada.
##
## O ciclo dura um sexto de segundo por casa, então nenhuma captura de jogo
## responde: ela pega um quadro qualquer. E a folha de contato
## (`FolhaPassada`) também não responde — ela prova que os quadros DESENHADOS
## são distintos, que é outra pergunta. Entre a folha e a tela há
## `_atualizar_pose`, e é lá que um ciclo pode estar parado com toda a arte
## certa no disco.
##
## Aqui a unidade anda de verdade, e a cada quadro de jogo se anota a pose que
## o sprite está mostrando e o quanto a textura dela difere da anterior. O que
## se cobra é o que o cliente vê:
##
##   1. quantas POSES distintas o ciclo passou (se for 1, o boneco desliza);
##   2. quantas IMAGENS distintas — pose diferente com desenho igual não conta.

## Tres casas: abaixo de `CASAS_PARA_CORRER` (4), entao e CAMINHADA e nao
## corrida.
##
## Vale como aviso, porque a primeira medicao daqui mediu o ciclo errado: pedi
## uma rota de seis, o proprio `andar()` decidiu que aquilo era CORRIDA, e eu
## li o ciclo de corrida achando que era o de caminhada. Quem chamar com
## `--casas 6` esta medindo corrida de proposito; abaixo de quatro, caminhada.
const CASAS := 3


func _ready() -> void:
	var quem := "Alan"
	var casas := CASAS
	var args := OS.get_cmdline_user_args()
	var i := args.find("--quem")
	if i >= 0 and i + 1 < args.size():
		quem = args[i + 1]
	var j := args.find("--casas")
	if j >= 0 and j + 1 < args.size():
		casas = maxi(2, int(args[j + 1]))

	var modo := "CORRIDA" if casas - 1 >= UnitSprite3D.CASAS_PARA_CORRER else "CAMINHADA"
	print("[%s] %s, rota de %d casas" % [quem, modo, casas])

	## O terreno vem do mesmo caminho do jogo, mas SEM batalha: o que se mede
	## aqui e a troca de POSE, e ela nao depende de inimigo nenhum.
	var g := BattleGrid.new()
	g.carregar(TerrainMaps.obter("vaelthar")["mapa"])
	var terreno := TerrainBuilder.new()
	add_child(terreno)
	terreno.construir(g)

	var u := UnitFactory.do_personagem(quem, 8)
	var s := UnitSprite3D.new()
	add_child(s)
	s.montar(u, terreno)

	## Uma rota reta. O comprimento dela e que decide se o corpo anda ou corre,
	## e quem decide isso e o proprio `andar()` — nao esta cena.
	var rota: Array = []
	var base := Vector2i(2, 2)
	for k in range(casas):
		rota.append(base + Vector2i(k, 0))

	for vista: String in ["frente", "costas", "perfil"]:
		u.facing = {"frente": Vector2i(0, 1), "costas": Vector2i(0, -1),
			"perfil": Vector2i(1, 0)}[vista]
		s.definir_pose("parado")
		await get_tree().process_frame
		s.andar(rota)

		var poses := {}
		var ordem: Array[String] = []
		var imagens := {}
		var quadros := 0
		while s.andando() and quadros < 600:
			await get_tree().process_frame
			quadros += 1
			var p := s.pose_atual()
			if not poses.has(p):
				poses[p] = 0
				ordem.append(p)
			poses[p] += 1
			var tex := ArteImportada.textura(u, p, vista)
			if tex != null:
					imagens[_impressao(tex.get_image())] = true

		print("[%s / %s] %d quadros · %d poses distintas · %d imagens distintas"
			% [quem, vista, quadros, ordem.size(), imagens.size()])
		print("    ordem: ", ", ".join(ordem))
		await get_tree().process_frame

	get_tree().quit()


## Impressão digital de uma imagem: soma dos bytes por faixa.
##
## `PackedByteArray` não tem `hash()` no 4.7, e comparar imagem por imagem
## seria O(n²). Somar por faixa distingue o que interessa aqui — duas poses que
## devolvem o MESMO desenho caem na mesma impressão, e é isso que se conta.
static func _impressao(img: Image) -> String:
	var d := img.get_data()
	var somas := PackedInt64Array()
	somas.resize(8)
	for i in range(d.size()):
		somas[i % 8] += int(d[i])
	return str(somas)
