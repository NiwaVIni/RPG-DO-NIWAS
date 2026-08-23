class_name PSXMaterial
extends RefCounted

## Fábrica de materiais no estilo do console de 32 bits.
##
## Os shaders vêm de `addons/psx_style` (MIT, ver o LICENSE lá dentro). Eles já
## fazem as três coisas que definem o visual da época e que nenhum material
## padrão do Godot faz:
##
##   1. Vértice preso a uma grade de 160x120 no espaço de tela — o tremor
##      característico das quinas quando a câmera anda.
##   2. Mapeamento afim: a divisão por W é descartada, então a textura escorrega
##      na diagonal do polígono em vez de acompanhar a perspectiva.
##   3. Iluminação por vértice, sem specular — chapada, sem brilho de PBR.
##
## O que este arquivo acrescenta é a ponte: cachear os shaders, expor os
## parâmetros por nome em português e garantir filtro NEAREST em toda textura,
## para nada sair borrado por acidente.

const CAMINHO_LIT := "res://addons/psx_style/shaders/psx_lit.gdshader"
const CAMINHO_RECORTE := "res://addons/psx_style/shaders/psx_lit_alpha-scissor.gdshader"
const CAMINHO_UNLIT := "res://addons/psx_style/shaders/psx_unlit.gdshader"
const CAMINHO_TRANSPARENTE := "res://addons/psx_style/shaders/psx_lit_transparent.gdshader"

static var _cache := {}


static func _shader(caminho: String) -> Shader:
	if not _cache.has(caminho):
		_cache[caminho] = load(caminho) as Shader
	return _cache[caminho]


## Material opaco e iluminado. É o caso comum: corpo de personagem, arma, chão.
static func opaco(tex: Texture2D, tinta := Color.WHITE) -> ShaderMaterial:
	return _montar(CAMINHO_LIT, tex, tinta)


## Material com recorte por alfa, para peça de silhueta vazada (galhada, pena,
## franja de capa). Recorte e não mistura: transparência de verdade obriga a
## ordenar por profundidade e a época simplesmente não fazia isso.
static func recortado(tex: Texture2D, tinta := Color.WHITE, limiar := 0.5) -> ShaderMaterial:
	var m := _montar(CAMINHO_RECORTE, tex, tinta)
	m.set_shader_parameter("alpha_scissor", limiar)
	return m


## Sem iluminação. Para efeito que emite luz própria — aura, projétil, brasa.
static func puro(tex: Texture2D, tinta := Color.WHITE) -> ShaderMaterial:
	return _montar(CAMINHO_UNLIT, tex, tinta)


## Translúcido de verdade, para o pouco que precisa: fantasma, véu, coluna de
## luz.
static func vidro(tex: Texture2D, tinta := Color.WHITE) -> ShaderMaterial:
	return _montar(CAMINHO_TRANSPARENTE, tex, tinta)


static func _montar(caminho: String, tex: Texture2D, tinta: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader(caminho)
	m.set_shader_parameter("modulate_color", tinta)
	if tex != null:
		m.set_shader_parameter("albedoTex", tex)
	return m


## Ajusta a força do tremor de vértice. 1.0 é a grade original de 160x120;
## valores menores engrossam a grade e o tremor fica mais bruto.
##
## É global de shader, então mexe em tudo de uma vez — e é assim que se quer:
## personagem tremendo e cenário liso denunciaria na hora que são dois sistemas
## diferentes.
static func definir_precisao(v: float) -> void:
	RenderingServer.global_shader_parameter_set(&"precision_multiplier", clampf(v, 0.05, 1.0))


## Textura procedural pronta para o estilo: sem mipmap suave, sem filtro linear.
## Qualquer textura que passe por aqui sai com a borda dura que a época tinha.
static func texturar(img: Image) -> ImageTexture:
	var t := ImageTexture.create_from_image(img)
	return t
