extends SceneTree

## BANCADA TEMPORÁRIA — 27/10/2026, HERÓIS GIRD. Sai da árvore hoje.
##
## Uma pergunta só, do diretor: a magia do trecho IV em 20,0 golpes é o bicho
## batendo fraco ou o herói defendendo demais? Então o que se mede é a RAZÃO
## `mat` do bicho contra `mdf` do herói, nos dois trechos, na amplitude
## publicada (grupo sem progresso, nível no topo da faixa do grupo).

const GRUPO := ["Reger", "Lu", "Mirim", "Juka", "Ronin"]

const TRECHOS := [
	{"nome": "IV", "regiao": "necropole_areias",
		"bichos": ["Manto_de_Areia", "Ossada_Lacrada", "Garganta_de_Duna",
			"Dorso_de_Gesso"]},
	{"nome": "VII", "regiao": "cidadela_cinza",
		"bichos": ["Borralho_Andante", "Fagulha_Tecida", "Boca_de_Fornalha"]},
]


func _init() -> void:
	for t: Dictionary in TRECHOS:
		var faixa: Array = Escalonamento.faixa_do_grupo(String(t["regiao"]))
		var nivel := int(faixa[1])
		print("\n== TRECHO %s — grupo no nivel %d (topo da faixa %s) ==" % [
			t["nome"], nivel, str(faixa)])

		var mdf := 0.0
		var def := 0.0
		for quem: String in GRUPO:
			var h := UnitFactory.do_personagem(quem, nivel)
			mdf += h.mdf
			def += h.def
		mdf /= float(GRUPO.size())
		def /= float(GRUPO.size())
		print("   HEROI medio: mdf %.1f | def %.1f" % [mdf, def])

		for id: String in t["bichos"]:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed == null:
				continue
			var u := UnitFactory.do_inimigo(ed)
			## As duas razoes que decidem o dano: `bruto = ofensa * poder -
			## defesa * PESO_DEFESA`, com mat/mdf na magia e atk/def no golpe.
			print("   %-22s nv%-3d mat %5.1f (mat/mdf %.2f) | atk %5.1f (atk/def %.2f)" % [
				id, u.level, u.mat, u.mat / maxf(1.0, mdf),
				u.atk, u.atk / maxf(1.0, def)])
			## QUAIS habilidades ele tem, e quais delas sao magicas: a coluna
			## magica da regua soma TODO golpe que cobrou mat/mdf, e um bicho
			## fisico com uma magia fraca entra nela.
			for sk: TacticalSkill in u.skills:
				if sk == null:
					continue
				print("       %-26s magica=%-5s poder %.2f  dano esperado %.1f" % [
					sk.id, str(sk.magica), sk.poder,
					sk.poder * (u.mat if sk.magica else u.atk)
						- (mdf if sk.magica else def) * TacticalCombat.PESO_DEFESA])
	quit()
