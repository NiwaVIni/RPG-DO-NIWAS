extends Node

## Quanto MP cada um dos dezesseis tem no nivel da demonstracao.
##
## Instrumento de escrita de habilidade, e nao teste: o teto de custo de uma
## habilidade nova e o MP de quem vai usa-la, e chutar esse numero produz um no
## comprado que nunca vira jogada. Rodar antes de escrever, nao depois.
func _ready() -> void:
	var l := PartyLoadout.sugestao()
	print("nivel %d" % l.nivel)
	var nomes := Identidades.nomes()
	for quem: String in nomes:
		var u := UnitFactory.do_personagem(quem, l.build_de(quem), l.nivel,
			l.progresso_de(quem))
		print("%-9s mp %3d  atk %3d  mat %3d  arma %s" % [
			quem, int(u.max_mp), int(u.atk), int(u.mat),
			Identidades.arma(quem, "-")])
	get_tree().quit(0)
