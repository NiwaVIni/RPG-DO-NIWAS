class_name ArteMovimento
extends RefCounted

## As folhas transparentes de caminhada dos catorze heróis aprovados nesta leva.
## Cada folha tem quatro colunas por quatro direções: frente, esquerda,
## direita e costas. O campo usa o perfil direito e espelha para a esquerda.
const PASTA := "res://art/herois_movimento_aprovacao/03-16/"
const ARQUIVOS := {
	"bill_final": "bill", "bradesko_final": "bradesko",
	"gabideus_final": "gabideus", "juka_final": "juka",
	"kobbin_final": "kobbin", "leo_final": "leo",
	"lu_final": "lu", "lucca_invocador_v2": "lucca",
	"mv_final": "mv", "niwa_final": "niwa",
	"reger_final": "reger", "ronin_lancer_hd": "ronin",
	"thauan_final": "thauan", "tico_final": "tico",
}
const LINHAS := {"frente": 0, "perfil": 2, "costas": 3}
const COLUNAS := {
	"andar_a": 0, "salto": 1, "andar_a2": 2, "andar_b": 3,
	"salto2": 2, "andar_b2": 1, "escalar": 1,
	"correr_a": 0, "correr_ar": 1, "correr_b": 2,
}
const LARGURA := 64
const ALTURA := 80
static var _folhas: Dictionary = {}
static var _cache: Dictionary = {}


static func textura(arquetipo: String, pose: String, vista: String) -> Texture2D:
	if not ARQUIVOS.has(arquetipo) or not COLUNAS.has(pose) or not LINHAS.has(vista):
		return null
	var chave := "%s/%s/%s" % [arquetipo, pose, vista]
	if _cache.has(chave):
		return _cache[chave]
	if not _folhas.has(arquetipo):
		var caminho := PASTA + String(ARQUIVOS[arquetipo]) + "-andar-v1.png"
		var recurso := load(caminho) as Texture2D
		if recurso == null:
			return null
		_folhas[arquetipo] = recurso.get_image()
	var folha := _folhas[arquetipo] as Image
	var coluna := int(COLUNAS[pose])
	var linha := int(LINHAS[vista])
	# Bordas calculadas da dimensão total evitam perder pixels nas folhas cuja
	# largura ou altura não é divisível por quatro.
	var x0 := int(round(float(folha.get_width() * coluna) / 4.0))
	var x1 := int(round(float(folha.get_width() * (coluna + 1)) / 4.0))
	var y0 := int(round(float(folha.get_height() * linha) / 4.0))
	var y1 := int(round(float(folha.get_height() * (linha + 1)) / 4.0))
	var celula := folha.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
	var ocupado := celula.get_used_rect()
	if ocupado.size.x == 0 or ocupado.size.y == 0:
		return null
	var figura := celula.get_region(ocupado)
	var fator := minf(float(LARGURA - 4) / float(figura.get_width()),
		float(ALTURA - 4) / float(figura.get_height()))
	figura.resize(maxi(1, int(round(figura.get_width() * fator))),
		maxi(1, int(round(figura.get_height() * fator))), Image.INTERPOLATE_LANCZOS)
	var quadro := Image.create_empty(LARGURA, ALTURA, false, Image.FORMAT_RGBA8)
	quadro.fill(Color.TRANSPARENT)
	quadro.blend_rect(figura, Rect2i(Vector2i.ZERO, figura.get_size()),
		Vector2i((LARGURA - figura.get_width()) / 2, ALTURA - 2 - figura.get_height()))
	# Nas costas de Lucca e MV, o último contato ficava com a mesma largura
	# no tornozelo depois da redução para 64 px. Abrir os pés nessa passagem
	# preserva a leitura do passo na escala real do campo.
	if arquetipo in ["lucca_invocador_v2", "mv_final"] \
			and vista == "costas" and pose == "andar_b":
		quadro = _abrir_pes(quadro)
	quadro.generate_mipmaps()
	var resultado := ImageTexture.create_from_image(quadro)
	_cache[chave] = resultado
	return resultado


static func _abrir_pes(origem: Image) -> Image:
	var saida := Image.create_empty(LARGURA, ALTURA, false, Image.FORMAT_RGBA8)
	saida.fill(Color.TRANSPARENT)
	for y in range(ALTURA):
		var deslocamento := clampi((y - 58) / 4, 0, 3)
		for x in range(LARGURA):
			var px := origem.get_pixel(x, y)
			if px.a <= 0.0:
				continue
			var destino := x + (-deslocamento if x < LARGURA / 2 else deslocamento)
			if destino >= 0 and destino < LARGURA:
				saida.set_pixel(destino, y, px)
	return saida
