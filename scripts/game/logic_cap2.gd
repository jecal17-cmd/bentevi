extends RefCounted
## Regras do Capítulo 2 — A Botica.
## Cadeia: página arrancada (receita em português) · herbário de 1899 traduz para o
## latim → cadeado de letras LETE abre o armário · rótulo de 1899 (37 gr) → balança
## → chave da escrivaninha → 31 atestados + mão de pilão · livro de registro de 1899
## (três colheres) → almofariz: as quatro ervas na ordem da receita → o chá.

const I18n := preload("res://scripts/game/i18n.gd")
const Names := preload("res://scripts/game/names.gd")

## Iniciais em latim das ervas da receita, na ordem: Lactuca, Erythrina, Tilia, Eschscholzia.
## Cadeados de símbolos devolvem os símbolos separados por hífen.
const HERB_CODE := "L-E-T-E"
const ALPHABET := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "L", "M", "N", "O", "P", "R", "S", "T", "U", "V"]
## Herbário de 1899: nome popular → nome em latim. Também são as gavetinhas do armário.
const HERBS := [
	["Alface-brava", "Lactuca"], ["Maracujá", "Passiflora"], ["Mulungu", "Erythrina"], ["Erva-cidreira", "Melissa"],
	["Tília", "Tilia"], ["Lúpulo", "Humulus"], ["Papoula-da-califórnia", "Eschscholzia"], ["Valeriana", "Valeriana"],
]
const RECIPE := ["Lactuca", "Erythrina", "Tilia", "Eschscholzia"]
const SPOONS := 3
const WEIGHTS := [1, 2, 5, 10, 20, 50]
## Peso do frasco escuro, legível só no rótulo de 1899.
const FLASK_GRAMS := 37


static func on_start(gs) -> void:
	gs.add_note("A porta do corredor dava na botica de Augusto, o filho boticário.")
	gs.say("Atravessei o corredor. A porta do fundo dava na botica de Augusto: vidro, álcool, ervas secas.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"frascos":
			gs.say("Frascos novos, rótulos caprichados. Um conta-gotas ainda pinga sobre o balcão." if past
				else "Fileiras de frascos âmbar. Os rótulos apodreceram. Falta um na prateleira — o escuro, sobre a balança.")
		"balanca":
			return _balanca(gs, past)
		"receituario":
			if past:
				gs.say("O receituário aberto no dia 14 de agosto: \"Para a menina — ver bancada.\"")
				return {}
			gs.add_note("No receituário de Augusto, arrancaram a página de 14 de agosto de 1899.")
			gs.commit()
			gs.say("O receituário de Augusto. Arrancaram a página de 14 de agosto de 1899.")
		"porta_corredor":
			gs.say("A porta para o corredor. Daqui ouço o pêndulo do salão, que agora anda." if not past
				else "Fechada. Do outro lado, alguém conta até trinta e um, baixinho.")
		"janela":
			gs.say("Por um instante, um vestido claro passa entre os canteiros floridos." if past
				else "Lá fora, o jardim de ervas virou mato.")
		"armario":
			return _armario(gs, past)
		"herbario_livro":
			if not past:
				gs.say("O herbário de Augusto. As páginas grudaram com a umidade; abrir agora seria rasgar tudo.")
				return {}
			if not gs.has_flag("leu_herbario"):
				gs.set_flag("leu_herbario")
				gs.add_note(I18n.f("Herbário de 1899: %s.", herb_pairs_text()))
				gs.commit()
			# Com arte: nome popular e, embaixo, o latim, nas áreas vazias das duas páginas.
			var lines: Array = []
			for pair in HERBS:
				lines.append(pair[0])
				lines.append(pair[1] + ".")
			return {"open": "zoom", "art": "herbario_livro_1899", "overlay": "paper",
				"data": {"lines": lines, "columns": 2, "rects": [Rect2(470, 140, 440, 800), Rect2(1010, 140, 400, 800)], "max_size": 44},
				"caption": "O herbário de Augusto, novo: cada planta seca com o nome popular e o nome em latim."}
		"escrivaninha":
			return _escrivaninha(gs, past)
		"almofariz":
			return _almofariz(gs, past)
		"receita":
			if gs.has_flag("receita_pega"):
				gs.say("Só a marca do papel na poeira da bancada.")
				return {}
			gs.set_flag("receita_pega")
			gs.add_note("Página arrancada: \"Para fazer esquecer. Alface-brava, mulungu, tília e papoula-da-califórnia. A dose, pela idade.\"")
			gs.play("page")
			gs.add_item("receita")
			gs.commit()
		"registro":
			if not gs.has_flag("viu_registro"):
				gs.set_flag("viu_registro")
				gs.add_note("Livro de registro de Augusto, 14/08/1899: \"Chá para a menina, 7 anos: três colheres rasas. Atestados: 31. Causa: febre.\"")
				gs.commit()
			return {"open": "zoom", "art": "registro_zoom_1899", "overlay": "paper",
				"data": {"lines": ["14 de agosto de 1899", "Chá para a menina, 7 anos:", "três colheres rasas.", "Atestados de óbito: 31.", "Causa: febre."],
					# Página esquerda (data e chá) e direita (atestados), medidas em registro_zoom_1899
					# da 0.6.4 (livro visto de cima); mesma altura de linha nas duas páginas.
					"rects": [Rect2(485, 250, 465, 330), Rect2(1000, 250, 580, 220)], "max_size": 44},
				"caption": "Livro de registro, 14 de agosto de 1899: \"Chá para a menina, 7 anos: três colheres rasas. Atestados de óbito: 31. Causa: febre.\""}
		"xicara":
			gs.set_flag("passado_resiste")
			gs.add_note("Em 1899, derramei o chá da xícara de criança. Quando olhei de novo, ela estava cheia. O passado resiste.")
			gs.commit()
			gs.say("Uma xícara de criança, cheia de chá morno. Eu a derramo... e, quando olho de novo, ela está cheia.")
		"alambique":
			gs.say("O alambique ferve. Uma gota por segundo, como um relógio." if past
				else "O alambique, frio. No vidro, a marca de muitas fervuras.")
	return {}


static func _balanca(gs, past: bool) -> Dictionary:
	if past:
		if not gs.has_flag("viu_rotulo"):
			gs.set_flag("viu_rotulo")
			gs.add_note("Em 1899, o frasco escuro da balança tinha rótulo: \"Xarope de mulungu — 37 gr.\"")
			gs.commit()
		return {"open": "zoom", "art": "frasco_zoom_1899", "overlay": "paper",
			"data": {"lines": ["Xarope de mulungu", "37 gr.", "A. M."], "painted": true},
			"caption": "Sobre o prato, o mesmo frasco escuro, com o rótulo novo: \"Xarope de mulungu — 37 gr.\""}
	if gs.has_flag("balanca_ok"):
		gs.say("A balança equilibrada. A gavetinha da base está aberta e vazia.")
		return {}
	return {"open": "balance"}


## Devolve para onde a balança pende: -1 frasco, 0 equilíbrio, 1 pesos.
static func try_balance(gs, weights: Array) -> int:
	var total := 0
	for w in weights:
		total += int(w)
	gs.play("balanca")
	if total != FLASK_GRAMS:
		gs.say("O prato do frasco desce." if total < FLASK_GRAMS else "O prato dos pesos desce.")
		return -1 if total < FLASK_GRAMS else 1
	gs.set_flag("balanca_ok")
	gs.add_note("Com 37 gramas, a balança equilibrou e a gavetinha da base se abriu: a chave da escrivaninha.")
	gs.play("lock_open")
	gs.say("Os pratos param no mesmo nível. Na base, uma gavetinha se abre com um clique.")
	gs.add_item("chave_escrivaninha")
	gs.commit()
	return 0


static func _armario(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Gavetinhas sem cadeado. Cada etiqueta, em latim, na letra caprichada de Augusto.")
		return {}
	if gs.has_flag("armario_aberto"):
		gs.say("As gavetinhas abertas: Lactuca, Passiflora, Erythrina, Melissa, Tilia, Humulus, Eschscholzia, Valeriana.")
		return {}
	return {"open": "lock", "id": "armario", "digits": 4, "symbols": ALPHABET,
		"title": "Cadeado de letras · \"Fale a língua das plantas\""}


static func try_code(gs, code: String) -> bool:
	if code != HERB_CODE:
		gs.play("lock_fail")
		gs.say("As letras giram em falso. O cadeado não cede.")
		return false
	gs.set_flag("armario_aberto")
	gs.add_note("LETE abriu o armário do herbário. Dentro, um atestado em branco já assinado por Augusto.")
	gs.play("lock_open")
	gs.say("L-E-T-E. O cadeado abre. Entre as gavetinhas de ervas, um papel dobrado.")
	gs.add_item("atestado_branco")
	gs.commit()
	return true


static func _escrivaninha(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A tinta ainda está fresca. Sobre a escrivaninha, uma pilha de papéis iguais, já assinados.")
		return {}
	if gs.has_flag("escrivaninha_aberta"):
		gs.say("A gaveta da escrivaninha, vazia. Só o cheiro de tinta.")
		return {}
	if gs.selected_item == "chave_escrivaninha":
		gs.set_flag("escrivaninha_aberta")
		gs.remove_item("chave_escrivaninha")
		gs.add_note("Na escrivaninha: 31 atestados de óbito de 14/08/1899, todos \"febre\", todos assinados por Augusto. E a mão de pilão.")
		gs.play("drawer")
		gs.say("A gaveta abre. Um maço amarrado com barbante preto... e, rolando no fundo, uma mão de pilão.")
		gs.add_item("atestados")
		gs.add_item("mao_pilao")
		gs.commit()
		return {}
	gs.play("lock_fail")
	gs.say("Trancada. Pela fresta, vejo papéis: muitos, iguais.")
	return {}


static func _almofariz(gs, past: bool) -> Dictionary:
	if past:
		gs.say("No almofariz, ervas recém-moídas. O cheiro me dá vertigem.")
		return {}
	if gs.has_flag("cha_pronto"):
		gs.say("O chá esfria no almofariz. Não vou beber.")
		return {}
	if gs.selected_item == "mao_pilao":
		gs.set_flag("pilao_no_lugar")
		gs.remove_item("mao_pilao")
		gs.play("click")
		gs.commit()
	if not gs.has_flag("pilao_no_lugar"):
		gs.say("Um almofariz de bronze, sem a mão de pilão.")
		return {}
	if not gs.has_flag("armario_aberto"):
		gs.say("O almofariz está pronto, mas as ervas estão trancadas no armário.")
		return {}
	return {"open": "mortar"}


static func try_mortar(gs, herbs: Array, spoons: int) -> bool:
	gs.play("pilao")
	if herbs != RECIPE:
		gs.say("O cheiro sai errado, amargo. Jogo fora e recomeço.")
		return false
	if spoons != SPOONS:
		gs.say("As ervas estão certas, mas a dose não. \"A dose, pela idade.\"")
		return false
	gs.set_flag("cha_pronto")
	gs.add_note("Refiz o chá do esquecimento. Eu conheço este cheiro.")
	gs.commit()
	return true


static func herb_pairs_text() -> String:
	var parts: Array[String] = []
	for pair in HERBS:
		parts.append("%s = %s" % [I18n.t(pair[0]), pair[1]])
	return ", ".join(parts)


static func stage(gs) -> String:
	for pair in [
		["receita_pega", "c2_receita"], ["armario_aberto", "c2_herbario"], ["balanca_ok", "c2_balanca"],
		["escrivaninha_aberta", "c2_escrivaninha"], ["viu_registro", "c2_dose"], ["cha_pronto", "c2_cha"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("cha_pronto")


## Estado de quem terminou o Capítulo 2 (usado ao começar o Capítulo 3 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["receita_pega", "leu_herbario", "armario_aberto", "viu_rotulo", "balanca_ok", "escrivaninha_aberta",
			"pilao_no_lugar", "viu_registro", "passado_resiste", "cha_pronto"]:
		gs.set_flag(flag)
	# Documentos da botica ficam no caderno; para o quarto de costura só segue a câmera.
	for item in ["receita", "atestado_branco", "chave_escrivaninha", "atestados", "mao_pilao"]:
		gs.remove_item(item)
	gs.add_note("Augusto assinou 31 atestados de 14/08/1899, todos \"febre\". E deu o chá do esquecimento a uma menina de 7 anos.")
