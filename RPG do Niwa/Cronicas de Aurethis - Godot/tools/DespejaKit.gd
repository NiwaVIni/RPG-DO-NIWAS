extends Node

## Despeja o KIT DE VERDADE das habilidades em JSON, para a ferramenta que
## desenha as animações (`tools/gera_animacoes_habilidades.py`).
##
##   godot --headless --path . res://tools/DespejaKit.tscn
##
## Por que existe: até 17/09/2026 o desenho saía da lista escrita à mão em
## `CLAUDE_ANIMACOES_HABILIDADES.md`. Quando a sessão das classes refez os kits,
## vinte e uma folhas passaram a contar outra história — nome trocado, alvo
## trocado, alcance trocado — e nenhum teste reclamou, porque o teste comparava
## a folha com a MESMA lista velha. Agora a fonte é a engine: `NodeCatalog`
## (rodas) e `Identidades` (assinaturas). A lista escrita fica só com a prosa.
##
## A saída é gravada em `tools/kit_das_habilidades.json` e vai para o git: assim
## o desenho se refaz sem abrir o Godot, e o arquivo aparece no diff quando um
## kit muda.

const DESTINO := "res://tools/kit_das_habilidades.json"
## `preload`, e não `class_name`: ver o cabeçalho de `AnimacoesHabilidade.gd`.
const Animacoes := preload("res://scripts/tactics3d/AnimacoesHabilidade.gd")


func _ready() -> void:
	var saida := {}
	for quem: String in Identidades.HEROIS:
		var ident: Dictionary = Identidades.HEROIS[quem]
		var lista: Array = []
		var ass: Dictionary = ident.get("assinatura", {})
		if not ass.is_empty():
			lista.append(_ficha(ass, "assinatura", String(ident.get("arma", ""))))
		for anel in range(1, NodeCatalog.aneis_do_grid(quem).size()):
			for spec: Array in NodeCatalog.conteudo_pessoal(quem, anel):
				if spec.size() >= 2 and String(spec[0]) == "skill":
					var d := NodeCatalog.habilidade_do_grid(String(spec[1]))
					if not d.is_empty():
						lista.append(_ficha(d, "anel %d" % anel, String(ident.get("arma", ""))))
		saida[quem] = {
			"classe": "%s (%s)" % [NodeCatalog.classe_do_grid(quem), NodeCatalog.categoria_do_grid(quem)],
			"arma": String(ident.get("arma", "")),
			"habilidades": lista,
		}

	var f := FileAccess.open(DESTINO, FileAccess.WRITE)
	f.store_string(JSON.stringify(saida, "\t", false) + "\n")
	f.close()
	var n := 0
	for quem: String in saida:
		n += (saida[quem]["habilidades"] as Array).size()
	print("kit despejado: %d herois, %d habilidades -> %s" % [saida.size(), n, DESTINO])
	get_tree().quit(0)


## Só o que a ARTE precisa saber. Poder, custo e recarga ficam de fora de
## propósito: mudar o dano de uma habilidade não pede desenho novo, e se
## entrassem aqui o arquivo mudaria a cada afinação de balanço.
func _ficha(d: Dictionary, anel: String, arma: String) -> Dictionary:
	var s := TacticalSkill.criar(d)
	return {
		"id": s.id, "nome": s.nome, "anel": anel,
		"familia": Animacoes.familia_de_desenho(s, arma),
		"area": Animacoes.area_de_desenho(s),
		"tipo": s.tipo, "fx": s.fx, "alvo": s.alvo,
		"forma": s.forma, "tamanho": s.tamanho,
		"alcance_min": s.alcance_min, "alcance_max": s.alcance_max,
		"condicao": s.condicao, "limpa": s.limpa, "rouba": s.rouba, "provoca": s.provoca,
		"elemento": s.elemento,
		"descricao": s.descricao,
	}
