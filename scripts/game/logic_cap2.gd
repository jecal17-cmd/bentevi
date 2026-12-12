extends RefCounted
## Regras do Capítulo 2 — A Botica.
## Cadeia: página arrancada (receita em português) · herbário de 1899 traduz para o
## latim → cadeado de letras LETE abre o armário · rótulo de 1899 (37 gr) → balança
## → chave da escrivaninha → 31 atestados + mão de pilão · livro de registro de 1899
## (três colheres) → almofariz: as quatro ervas na ordem da receita → o chá.
## Ramo novo (0.8.0): tabela de vidros (1899) → bandeja de 1924, o frasco de caneluras e
## losangos (arsênico, lacrado) → bilhete do coronel → alambique de 1899: a tinta de limão
## mostra a resposta de Augusto. Fim: o chá e a resposta lida.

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
## Bandeja de frascos (frascos_zoom_1924), da esquerda para a direita: o relevo de cada um.
const FLASKS := ["Liso", "Liso", "Canelado", "Liso", "Losangos", "Canelado", "Liso", "Caneluras e losangos"]
const FLASK_NAMES := ["Primeiro frasco", "Segundo frasco", "Terceiro frasco", "Quarto frasco", "Quinto frasco",
	"Sexto frasco", "Sétimo frasco", "Oitavo frasco"]
const POISON := "Caneluras e losangos"
const FLASK_CELLS := [Rect2(95, 330, 195, 425), Rect2(305, 330, 200, 425), Rect2(520, 330, 200, 425), Rect2(740, 330, 200, 425),
	Rect2(957, 330, 200, 425), Rect2(1175, 330, 200, 425), Rect2(1395, 330, 200, 425), Rect2(1612, 330, 210, 425)]
## Tabela de vidros (tabela_vidros_zoom_1899): o relevo e o uso, embaixo de cada frasco desenhado.
const GLASS_TABLE := ["Liso", "Xaropes e tinturas", "Canelado", "Uso externo", "Losangos", "Contraveneno",
	"Caneluras e losangos", "Veneno. O dedo reconhece no escuro."]
const GLASS_RECTS := [Rect2(395, 645, 255, 270), Rect2(675, 645, 270, 270), Rect2(970, 645, 270, 270), Rect2(1265, 645, 255, 270)]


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
			return _alambique(gs, past)
		"limao":
			gs.say("Meio limão espremido e uma pena seca ao lado do alambique. Augusto escrevia alguma coisa que ninguém devia ler.")
		"tabela_vidros":
			return _tabela_vidros(gs, past)
		"bandeja":
			return _bandeja(gs, past)
	return {}


# --- Ramo novo (0.8.0): o arsênico e a tinta de limão -------------------------

static func _tabela_vidros(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Uma tabela de vidros, comida pelo mofo. Só se veem os desenhos de quatro frascos, cada um com um relevo.")
		return {}
	if not gs.has_flag("leu_tabela_vidros"):
		gs.set_flag("leu_tabela_vidros")
		gs.add_note("Tabela de vidros da botica, 1899: liso = xaropes e tinturas; canelado = uso externo; losangos = contraveneno; caneluras e losangos = veneno, para o dedo reconhecer no escuro.")
		gs.commit()
	return {"open": "zoom", "art": "tabela_vidros_zoom_1899", "overlay": "paper",
		"data": {"lines": GLASS_TABLE, "rects": GLASS_RECTS, "wrap": true, "max_size": 44},
		"caption": "A tabela de vidros, nova, na letra caprichada de Augusto. O relevo diz o que há dentro."}


static func _bandeja(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Oito frascos novos na bandeja, de vidro claro. Cada um com o seu relevo.")
		return {}
	if gs.has_flag("frasco_lacrado"):
		gs.say("Os oito frascos, cinzentos de pó. O de caneluras e losangos continua lacrado.")
		return {}
	return {"open": "choice", "id": "frascos", "title": "Bandeja de frascos", "options": FLASK_NAMES,
		"art": "frascos_zoom_1924", "cells": FLASK_CELLS,
		"caption": "Oito frascos cinzentos de pó, rótulos podres. Só o relevo do vidro ainda diz alguma coisa."}


static func choose_flask(gs, option: String) -> Dictionary:
	var i := FLASK_NAMES.find(option)
	if i < 0:
		return {}
	if FLASKS[i] == POISON and not gs.has_flag("leu_tabela_vidros"):
		gs.play("tick")
		gs.say(I18n.f("%s: %s ao toque. Sem saber o que esse relevo quer dizer, não abro frasco de botica.", [I18n.t(option), I18n.t(FLASKS[i])]))
		return {}
	if FLASKS[i] != POISON:
		gs.play("tick")
		gs.say(I18n.f("%s: %s ao toque. Não é o que procuro.", [I18n.t(option), I18n.t(FLASKS[i])]))
		return {}
	gs.set_flag("frasco_lacrado")
	gs.add_note("Na bandeja da botica, o frasco de caneluras e losangos: arsênico, cheio e lacrado. Ninguém o usou. Embaixo, um bilhete do coronel: \"Para a menina. Hoje. — J. M.\"")
	gs.play("pickup")
	gs.say("Caneluras e losangos: veneno. Arsênico, cheio e lacrado, nunca aberto. Embaixo do frasco, um bilhete dobrado em quatro.")
	gs.add_item("bilhete_jm")
	gs.commit()
	return {"close": true}


static func _alambique(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("O alambique, frio. No vidro, a marca de muitas fervuras.")
		return {}
	if gs.selected_item != "bilhete_jm":
		gs.say("O alambique ferve. Uma gota por segundo, como um relógio.")
		return {}
	gs.set_flag("leu_resposta")
	gs.selected_item = ""
	gs.remove_item("bilhete_jm")
	gs.add_item("bilhete_jm_lido")
	gs.add_note("Aqueci o bilhete do coronel no alambique de 1899. A tinta de limão mostrou a resposta de Augusto: \"Não. Dei a ela o chá. Esquecer basta.\"")
	gs.play("reveal")
	gs.say("Seguro o bilhete sobre o vapor do alambique. No verso, letras pardas aparecem devagar: \"Não. Dei a ela o chá. Esquecer basta. — A.\"")
	gs.commit()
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
		["escrivaninha_aberta", "c2_escrivaninha"], ["frasco_lacrado", "c2_frascos"], ["leu_resposta", "c2_tinta"],
		["viu_registro", "c2_dose"], ["cha_pronto", "c2_cha"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("cha_pronto") and gs.has_flag("leu_resposta")


## Estado de quem terminou o Capítulo 2 (usado ao começar o Capítulo 3 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["receita_pega", "leu_herbario", "armario_aberto", "viu_rotulo", "balanca_ok", "escrivaninha_aberta",
			"pilao_no_lugar", "viu_registro", "passado_resiste", "cha_pronto", "leu_tabela_vidros", "frasco_lacrado", "leu_resposta"]:
		gs.set_flag(flag)
	# Documentos da botica ficam no caderno; para o quarto de costura só segue a câmera.
	for item in ["receita", "atestado_branco", "chave_escrivaninha", "atestados", "mao_pilao", "bilhete_jm", "bilhete_jm_lido"]:
		gs.remove_item(item)
	gs.add_note("Augusto assinou 31 atestados de 14/08/1899, todos \"febre\". E deu o chá do esquecimento a uma menina de 7 anos.")
