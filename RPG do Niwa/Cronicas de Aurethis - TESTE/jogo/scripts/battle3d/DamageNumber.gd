class_name DamageNumber
extends Label3D

## Número que sobe sobre o alvo ao levar o golpe, como na referência.
## Substitui o antigo tingimento do modelo como leitura visual do acerto.

static func mostrar(pai: Node3D, ponto: Vector3, valor: int, tipo: String = "dano") -> void:
	var n := DamageNumber.new()
	n.text = str(valor)
	n.font_size = 128
	n.outline_size = 34
	n.outline_modulate = Color(0, 0, 0, 0.9)
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = true
	n.pixel_size = 0.0032
	n.position = ponto + Vector3(randf_range(-0.25, 0.25), 0.35, 0.35)

	match tipo:
		"cura":
			n.modulate = Color(0.55, 1.0, 0.60)
			n.text = "+" + n.text
		"erro":
			n.modulate = Color(0.85, 0.85, 0.90)
			n.text = "Errou"
			n.font_size = 84
		_:
			n.modulate = Color(1.0, 1.0, 1.0)

	pai.add_child(n)

	# Sobe, alarga no impacto e some.
	n.scale = Vector3.ONE * 0.4
	var t := n.create_tween()
	t.set_trans(Tween.TRANS_BACK)
	t.tween_property(n, "scale", Vector3.ONE * 1.15, 0.16).set_ease(Tween.EASE_OUT)
	t.set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "scale", Vector3.ONE, 0.10)
	t.parallel().tween_property(n, "position:y", n.position.y + 1.15, 0.85)
	t.tween_property(n, "modulate:a", 0.0, 0.30)
	t.tween_callback(n.queue_free)
