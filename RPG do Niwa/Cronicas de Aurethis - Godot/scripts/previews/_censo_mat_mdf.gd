extends SceneTree

## BANCADA DE 27/10/2026, HERÓIS GIRD. **FICA NA ÁRVORE**, por decisão do
## diretor no mesmo dia — e esta linha existe porque a anterior dizia o
## contrário.
##
## Ela dizia "sai da árvore hoje", escrito pelo autor antes da decisão. Em
## 29/10/2026 o arquivo foi APAGADO por quem leu essa frase, e estava certo em
## obedecer ao que o arquivo dizia de si mesmo: **a decisão de mantê-lo morava
## fora dele** — num comentário de `tools/CensoDaCamada.gd` e numa mensagem
## entre setores. A instrução mais perto do leitor ganhou, como sempre ganha.
##
## A REGRA QUE O MANTÉM: **instrumento que produziu número PUBLICADO não se
## joga fora**, senão o número publicado deixa de ter como ser conferido. As
## razões `mat`/`mdf` que esta bancada mediu foram ao cliente; enquanto elas
## estiverem num documento, isto aqui é a única forma de refazer a conta.
##
## Recuperado de `add54647`. Quem quiser tirá-lo de novo: tire primeiro o
## número do documento, e aí este arquivo pode ir junto.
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
			##
			## A CLASSIFICACAO E A EXPRESSAO DO MOTOR, e nao um proxy: quem decide
			## magia e `TacticsBattle.gd:663`, que passa `s.tipo == "magico"` para
			## `TacticalCombat.resolver`. A linha daqui repete aquela, de letra.
			##
			## A versao anterior lia `sk.magica`, campo que NUNCA existiu em
			## `TacticalSkill` — o campo e `tipo` (`TacticalSkill.gd:27`). Ela
			## estourava no PRIMEIRO bicho e, como o `quit()` desta bancada mora
			## depois daqui, o processo ficava PENDURADO em vez de sair com erro:
			## dez linhas de log, nenhum trecho medido, e saida 0 para quem
			## matasse o processo. `--check-only` passa limpo nisso, porque
			## propriedade inexistente e erro de execucao e nao de sintaxe.
			for sk: TacticalSkill in u.skills:
				if sk == null:
					continue
				var eh_mag := sk.tipo == "magico"
				## `cura`, `apoio` e `mp` nao chegam a `resolver` (os desvios de
				## `TacticsBattle:583-585` as pegam antes): nao produzem golpe, e
				## dano esperado para elas seria numero inventado. Sai escrito.
				if not (eh_mag or sk.tipo == "fisico"):
					print("       %-26s tipo %-7s poder %.2f  SEM GOLPE — nao passa por resolver" % [
						sk.id, sk.tipo, sk.poder])
					continue
				var ofensa := u.mat if eh_mag else u.atk
				var defesa := mdf if eh_mag else def
				var bruto := sk.poder * ofensa - defesa * TacticalCombat.PESO_DEFESA
				## O PISO E O QUE O JOGADOR SENTE: bruto negativo sai valendo
				## `DANO_MINIMO`. Os DOIS numeros vao impressos porque so o bruto
				## diz quanto falta para a habilidade sair do piso — foi assim que
				## o item 5.1 se explicou (`canto_de_areia` na mao de ficha de mat
				## 18 da bruto NEGATIVO, nao pequeno).
				##
				## E O QUE ESTE NUMERO NAO E: e o termo da FICHA, sem o
				## multiplicador de traco nem a reducao de condicao que
				## `TacticalCombat.resolver` aplica depois (`:214` e `:223`), e sem
				## sorteio de acerto. Dano medido em luta e do `_prova_pesos.gd`;
				## daqui sai so o que a ficha e a habilidade prometem.
				print("       %-26s tipo %-7s poder %.2f  bruto %7.1f  entregue %5.1f%s" % [
					sk.id, sk.tipo, sk.poder, bruto,
					maxf(bruto, TacticalCombat.DANO_MINIMO),
					"  <-- NO PISO" if bruto <= TacticalCombat.DANO_MINIMO else ""])
	quit()
