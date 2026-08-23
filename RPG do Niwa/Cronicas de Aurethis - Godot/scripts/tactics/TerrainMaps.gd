class_name TerrainMaps
extends RefCounted

## Os campos de batalha, desenhados como arte ASCII.
##
## Legenda (ver BattleGrid.SIMBOLOS):
##   .  laje rasa      ,  musgo         x  escombro (custa 2)
##   ~  água rasa (custa 3)
##   1 2 3  laje elevada em 1, 2 ou 3 degraus
##   m  musgo elevado    #  coluna baixa (bloqueia)   H  coluna alta (bloqueia)
##   (espaço)  abismo — o piso cedeu, não dá para pisar nem atravessar
##
## Como só se sobe um degrau por passo (BattleGrid.DEGRAU_MAXIMO), as rampas
## precisam ser desenhadas: um 3 encostado num 1 é um paredão, não um atalho.

const VAELTHAR := {
	"id": "vaelthar",
	"nome": "Ruínas de Vaelthar",
	"descricao": "O santuário resistiu. O pátio, não.",
	## Norte (y baixo) = santuário elevado e intacto, onde os inimigos esperam.
	## Sul (y alto) = pátio rachado ao nível do chão, por onde o grupo entra.
	## O rasgo no meio obriga a escolher um dos dois flancos.
	"mapa": [
		",,##2222##,,,",
		",,,22333322,,",
		"~,,2233332,,,",
		"~,,x22222x,,,",
		"~,,,11111,,,,",
		"~~,,11 11,,,,",
		"~,,,1   1,,,,",
		",,,,.   ..,,,",
		",,x,..  ..,x,",
		",,,,,,,,,,,,,",
		",,,,,,,,,,,,,",
	],
	## Onde cada lado entra em campo. A ordem casa com a ordem do elenco.
	"aliados": [
		Vector2i(4, 10), Vector2i(6, 10), Vector2i(8, 10),
		Vector2i(3, 9), Vector2i(9, 9),
	],
	"inimigos": [
		Vector2i(5, 1), Vector2i(7, 1), Vector2i(6, 0),
		Vector2i(3, 3), Vector2i(9, 3),
	],
	## Tiles com comportamento escondido. Nada disso é obrigatório para vencer;
	## são recompensas de quem repara no cenário.
	"segredos": {
		## A laje solta no canto do pátio. Quem pisa acha o que caiu na fenda.
		Vector2i(2, 8): "laje_solta",
		## A calha alagada mais funda: água corrente ainda carrega ânima.
		Vector2i(0, 5): "veio_dagua",
	},
}

const MAPAS := {"vaelthar": VAELTHAR}


static func obter(id: String) -> Dictionary:
	return MAPAS.get(id, VAELTHAR)
