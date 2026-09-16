extends SceneTree

## Confere as folhas usadas de fato pelo campo, não apenas os PNGs em disco.
func _initialize() -> void:
	var falhas := 0
	var vistas := ["frente", "perfil", "costas"]
	var poses := ["andar_a", "salto", "andar_a2", "andar_b", "correr_a"]
	for arquetipo: String in ArteMovimento.ARQUIVOS:
		for vista: String in vistas:
			for pose: String in poses:
				var quadro := ArteMovimento.textura(arquetipo, pose, vista)
				if quadro == null or quadro.get_size() != Vector2(64, 80):
					push_error("Movimento ausente ou tamanho errado: %s/%s/%s" % [arquetipo, vista, pose])
					falhas += 1
		var primeiro := ArteMovimento.textura(arquetipo, "andar_a", "frente")
		var ultimo := ArteMovimento.textura(arquetipo, "andar_b", "frente")
		if primeiro != null and ultimo != null and primeiro.get_image().get_data() == ultimo.get_image().get_data():
			push_error("Caminhada imóvel: %s" % arquetipo)
			falhas += 1
	if ArteMovimento.textura("mirim_alquimista", "andar_a", "frente") != null:
		push_error("A folha do Mirim foi substituída")
		falhas += 1
	if ArteMovimento.textura("bill_final", "ataque", "frente") != null:
		push_error("A folha de movimento sobrepôs o ataque")
		falhas += 1
	print("ArteMovimento: 14 heróis, 3 vistas, 5 poses; falhas=", falhas)
	quit(0 if falhas == 0 else 1)
