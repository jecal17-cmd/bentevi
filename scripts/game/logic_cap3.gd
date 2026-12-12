extends RefCounted
## Regras do Capítulo 3 — O Quarto de Costura.
## Cadeia: cesto → tesoura · molde de 1899 (bolso do lado do coração de quem veste) →
## tesoura no vestido do manequim → carretel amarelo + canhoto da passagem · dechado de 1899
## (motivo → cor) + tampa da caixa → carretéis na ordem → chave do baú → vestidinho.
## Em paralelo: letras em amarelo no manto = SOB A MESA → a menina, em 1899.
## Desenho completo em docs/cap3-quarto-de-costura.md.

const Names := preload("res://scripts/game/names.gd")
const I18n := preload("res://scripts/game/i18n.gd")
const Content := preload("res://scripts/game/content.gd")

## Costuras do vestido, vistas de frente (como o jogador vê o manequim).
const POCKETS := ["Gola", "Peito, à sua esquerda", "Peito, à sua direita", "Cintura, à sua esquerda", "Cintura, à sua direita", "Barra"]
## O manequim está de frente: o coração de quem veste fica à direita de quem olha.
const SECRET_POCKET := "Peito, à sua direita"
## Posições das costuras em vestido_zoom (1920x1080), na ordem de POCKETS.
const POCKET_CELLS := [Rect2(860, 60, 200, 200), Rect2(720, 360, 220, 160), Rect2(1000, 360, 220, 160),
	Rect2(720, 660, 220, 170), Rect2(1000, 660, 220, 170), Rect2(640, 950, 660, 120)]

## Dechado de 1899: motivo → linha. Cruz e coração não estão na tampa.
const SAMPLER := [["Pássaro", "Amarelo"], ["Lua", "Marfim"], ["Flor", "Carmim"], ["Folha", "Musgo"],
	["Estrela", "Anil"], ["Cruz", "Preto"], ["Coração", "Vinho"]]
## Etiquetas em branco à direita de cada motivo em dechado_zoom_1899 (o texto é escrito pelo jogo).
const SAMPLER_TAGS := [Rect2(990, 145, 260, 75), Rect2(990, 262, 260, 75), Rect2(990, 382, 260, 75),
	Rect2(990, 502, 260, 75), Rect2(990, 622, 260, 75), Rect2(990, 740, 260, 75), Rect2(990, 860, 260, 75)]
## Encaixes entalhados na tampa da caixa, da esquerda para a direita.
const LID := ["Lua", "Flor", "Pássaro", "Folha", "Estrela"]
## Carretéis velhos que já estão na caixa em 1924 (o amarelo vem do bolso).
const OLD_SPOOLS := ["Preto", "Vinho", "Carmim", "Anil", "Musgo", "Marfim"]

## "Linha preta", "linha amarela": nome da linha com a concordância certa.
## Cada nome escrito por inteiro (e não "linha " + cor) para virar chave de tradução.
const THREAD_NAMES := {
	"Preto": "linha preta", "Amarelo": "linha amarela", "Marfim": "linha marfim", "Carmim": "linha carmim",
	"Musgo": "linha musgo", "Anil": "linha anil", "Vinho": "linha vinho",
}


static func thread_name(color: String) -> String:
	return THREAD_NAMES.get(color, "linha " + color.to_lower())


## Recado bordado no manto: uma letra amarela por nome, na ordem dos nomes.
const MANTLE_MESSAGE := "SOBAMESA"


static func on_start(gs) -> void:
	gs.add_note("No fim do corredor, o quarto de costura de Celeste. A máquina parou quando entrei.")
	gs.say("No fim do corredor, uma porta entreaberta. A máquina de costura para no instante em que eu entro. A cadeira está vazia.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"maquina":
			gs.say("A máquina corre sozinha. O pedal sobe e desce, e ninguém está sentado." if past
				else "Uma máquina de costura de pedal. Ainda há linha amarela na agulha.")
		"janela":
			gs.say("Lá fora, a noite de agosto. Ao longe, um clarão sobre o morro da mina." if past
				else "A janela dá para o morro da mina. As vidraças estão pregadas por dentro.")
		"cesto":
			return _cesto(gs, past)
		"caixa_carreteis":
			return _caixa(gs, past)
		"sob_mesa":
			return _sob_mesa(gs, past)
		"manequim":
			return _manequim(gs, past)
		"molde":
			return _molde(gs, past)
		"gaveteiro":
			gs.say("Botões novos, separados por tamanho. Um par, pequeno, de madrepérola, já pregado num cartão." if past
				else "Botões, colchetes, alfinetes enferrujados. Tudo da mesma cor de poeira.")
		"manto":
			return _manto(gs, past)
		"dechado":
			return _dechado(gs, past)
		"cadeira":
			gs.say("A cadeira de Celeste, com uma almofada nova. Ainda está morna." if past
				else "A cadeira de Celeste, virada para o manto. O assento afundou de tantos anos.")
		"bau":
			return _bau(gs, past)
	return {}


static func _cesto(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O cesto transborda de retalhos de lã escura, cortados pequenos. Roupa de criança.")
		return {}
	if gs.has_flag("tesoura_pega"):
		gs.say("Só retalhos de crepe preto e um carretel vazio.")
		return {}
	gs.set_flag("tesoura_pega")
	gs.play("pickup")
	gs.say("No fundo do cesto, entre retalhos de luto, uma tesoura de costureira.")
	gs.add_item("tesoura")
	gs.commit()
	return {}


static func _caixa(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A caixa de carretéis aberta, cheia de linhas novas. O carretel amarelo está na máquina.")
		return {}
	if gs.has_flag("carreteis_ok"):
		gs.say("A caixa de carretéis, com o fundo falso aberto. Vazia.")
		return {}
	if not gs.has_flag("viu_tampa"):
		gs.set_flag("viu_tampa")
		gs.add_note("Na tampa da caixa de carretéis, cinco encaixes entalhados: lua, flor, pássaro, folha e estrela.")
		gs.commit()
	if not gs.has_item("carretel_amarelo"):
		return {"open": "zoom", "art": "caixa_zoom", "overlay": "paper",
			"data": {"lines": ["Lua · Flor · Pássaro · Folha · Estrela"], "painted": true},
			"caption": "Cinco encaixes entalhados na tampa: lua, flor, pássaro, folha e estrela. Dentro, seis carretéis velhos — nenhum amarelo."}
	return {"open": "spools"}


## Carretéis disponíveis no painel: os velhos e, se já veio do bolso, o amarelo.
static func spools_available(gs) -> Array:
	var result: Array = OLD_SPOOLS.duplicate()
	if gs.has_item("carretel_amarelo"):
		result.insert(2, "Amarelo")
	return result


## Ordem certa: a cor de cada motivo da tampa, segundo o dechado.
static func spool_solution() -> Array:
	var result: Array = []
	for motif in LID:
		for pair in SAMPLER:
			if pair[0] == motif:
				result.append(pair[1])
	return result


static func try_spools(gs, order: Array) -> bool:
	gs.play("click")
	if order.size() < LID.size():
		gs.say("Faltam carretéis nos encaixes.")
		return false
	if order != spool_solution():
		gs.play("lock_fail")
		gs.say("Os carretéis entram, mas nada acontece. As cores não conversam com os desenhos da tampa.")
		return false
	gs.set_flag("carreteis_ok")
	gs.remove_item("carretel_amarelo")
	gs.add_note("Marfim, carmim, amarelo, musgo e anil: a lua, a flor, o pássaro, a folha e a estrela. O fundo da caixa cedeu: uma chave de baú.")
	gs.play("lock_open")
	gs.say("Quando o último carretel encaixa, o fundo da caixa cede. Embaixo, uma chave de baú enrolada em linha amarela.")
	gs.add_item("chave_bau")
	gs.commit()
	return true


static func _sob_mesa(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Debaixo da mesa, na madeira, riscos pequenos — de unha. Na altura de uma criança sentada.")
		return {}
	if not gs.has_flag("leu_manto"):
		gs.say("A toalha de crochê vai até o chão. Por um instante, acho que ela se mexe.")
		return {}
	# A menina fecha o capítulo: só aparece depois do baú, para as iniciais "L. V." virem antes.
	if not gs.has_flag("bau_aberto"):
		gs.say("A toalha se mexe. Antes de olhar, quero abrir o que Celeste trancou neste quarto.")
		return {}
	if not gs.has_flag("viu_menina"):
		gs.set_flag("viu_menina")
		gs.add_note("Debaixo da mesa, em 1899: uma menina de uns sete anos, com as duas mãos sobre a boca. Ela tem os meus olhos.")
		gs.play("enter_past")
		gs.commit()
	return {"open": "zoom", "art": "menina_1899",
		"caption": "Levanto a ponta da toalha. Uma menina de uns sete anos, encolhida, com as duas mãos sobre a boca. Ela olha para mim. Tem os meus olhos.",
		"action": {"label": "Estender a mão", "id": "c3_mao"}}


static func zoom_action(gs, action_id: String) -> void:
	if action_id != "c3_mao":
		return
	if not gs.has_flag("passado_resiste_menina"):
		gs.set_flag("passado_resiste_menina")
		gs.add_note("Tentei tirar a menina de debaixo da mesa. Minha mão atravessou a toalha como fumaça. O passado resiste.")
		gs.commit()
	gs.say("Minha mão atravessa a toalha como fumaça. A menina não me vê. O passado resiste.")


static func _manequim(gs, past: bool) -> Dictionary:
	if past:
		gs.say("No manequim, um vestidinho de viagem de criança, de lã escura. A barra ainda está alinhavada.")
		return {}
	if gs.has_flag("bolso_aberto"):
		gs.say("O vestido de luto, com a costura do peito aberta. O bolso secreto está vazio.")
		return {}
	if gs.selected_item != "tesoura":
		gs.say("O vestido de luto de Celeste, vestido no manequim. As costuras dos bolsos foram fechadas à mão, ponto por ponto.")
		return {}
	return {"open": "choice", "id": "bolsos", "title": "Onde descosturar?", "options": POCKETS,
		"art": "vestido_zoom", "cells": POCKET_CELLS,
		"caption": "O manequim está de frente para mim. Seis costuras fechadas à mão."}


static func choose(gs, option: String) -> Dictionary:
	if option != SECRET_POCKET:
		gs.play("drawer")
		gs.say(I18n.f("%s: descosturo e só acho o forro. Celeste costura firme.", I18n.t(option)))
		return {}
	gs.set_flag("bolso_aberto")
	gs.selected_item = ""
	gs.remove_item("tesoura")
	gs.add_note("O bolso secreto do vestido de luto, do lado do coração de Celeste: um carretel de linha amarela e o canhoto de uma passagem de trem de 1899.")
	gs.play("pickup")
	gs.say("A costura cede. Do lado do coração, um bolso secreto: um carretel de linha amarela e um papel dobrado muitas vezes.")
	gs.add_item("carretel_amarelo")
	gs.add_item("passagem")
	gs.commit()
	return {"close": true}


static func _molde(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Na parede, a marca clara de um papel que ficou anos pregado ali.")
		return {}
	if not gs.has_flag("viu_molde"):
		gs.set_flag("viu_molde")
		gs.add_note("Molde de 1899, na letra de Celeste: \"Como em todos os meus vestidos: bolso secreto do lado do coração de quem veste.\"")
		gs.commit()
	return {"open": "zoom", "art": "molde_zoom_1899", "overlay": "paper",
		"data": {"lines": ["Vestido de viagem — menina, 7 anos", "Busto 62 · Cintura 56", "Comprimento 70",
			"Como em todos os meus vestidos:", "bolso secreto do lado do coração", "de quem veste.", "— C."],
			"rects": [Rect2(1200, 90, 420, 880)], "wrap": true, "max_size": 44},
		"caption": "O molde de papel, novo, cheio de alfinetes. Na margem, a letra de Celeste: \"Como em todos os meus vestidos: bolso secreto do lado do coração de quem veste.\""}


static func _dechado(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Um dechado emoldurado: motivos bordados, todos da mesma cor de poeira. Restam só os alfinetes onde havia etiquetas.")
		return {}
	if not gs.has_flag("viu_dechado"):
		gs.set_flag("viu_dechado")
		gs.add_note(I18n.f("Dechado de Celeste, 1899: %s.", sampler_text()))
		gs.commit()
	var lines: Array = []
	var tag_lines: Array = []
	for pair in SAMPLER:
		lines.append("%s — %s" % [I18n.t(pair[0]), I18n.t(thread_name(pair[1]))])
		tag_lines.append(thread_name(pair[1]))
	return {"open": "zoom", "art": "dechado_zoom_1899", "overlay": "paper",
		# Na arte, o motivo já está desenhado ao lado da etiqueta: nela vai só o nome da linha.
		"data": {"lines": lines, "art_lines": tag_lines, "rects": SAMPLER_TAGS, "max_size": 44},
		"caption": "O dechado de Celeste, novo. Ao lado de cada motivo, uma etiqueta alfinetada com o nome da linha."}


static func _manto(gs, past: bool) -> Dictionary:
	if past:
		gs.say("No bastidor pequeno, um lencinho de criança. Só uma letra começada, em linha amarela: L.")
		return {}
	if not gs.has_flag("leu_manto"):
		gs.set_flag("leu_manto")
		gs.add_note("No manto, os 31 nomes em linha escura. Uma letra de cada vez, em linha amarela, na ordem dos nomes: S-O-B-A-M-E-S-A.")
		gs.commit()
	return {"open": "zoom", "art": "manto_zoom", "overlay": "mantle",
		"data": {"names": first_names(), "marks": mantle_marks()},
		"caption": "O manto de Celeste: trinta e um nomes, em linha escura. Algumas letras foram bordadas em amarelo."}


static func _bau(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O baú, aberto e vazio. Uma mala de criança espera ao lado, já fechada.")
		return {}
	if gs.has_flag("bau_aberto"):
		gs.say("O baú aberto. Cheiro de cânfora.")
		return {}
	if gs.selected_item != "chave_bau":
		gs.play("lock_fail")
		gs.say("Um baú de viagem, trancado. A fechadura é pequena e redonda.")
		return {}
	gs.set_flag("bau_aberto")
	gs.selected_item = ""
	gs.remove_item("chave_bau")
	gs.add_note("No baú, o vestidinho de viagem de 1899, com a barra só alinhavada. Na gola, em linha amarela: L. V.")
	gs.play("drawer")
	gs.say("A chave gira. Dentro do baú, dobrado em papel de seda, o vestidinho do manequim de 1899.")
	gs.add_item("vestido_menina")
	gs.commit()
	return {}


## Primeiro nome de cada mineiro, como bordado no manto.
static func first_names() -> Array:
	var result: Array = []
	for miner in Content.MINERS:
		result.append(miner.split(",")[0].split(" ")[0])
	return result


## [índice do nome, índice da letra] de cada letra amarela. Uma letra por nome, em
## nomes cada vez mais adiante, para o recado se ler na ordem do manto.
static func mantle_marks() -> Array:
	var names := first_names()
	var marks: Array = []
	var start := 0
	for letter in MANTLE_MESSAGE.to_lower():
		for n in range(start, names.size()):
			var at: int = names[n].to_lower().find(letter)
			if at >= 0:
				marks.append([n, at])
				start = n + 1
				break
	return marks


static func sampler_text() -> String:
	var parts: Array[String] = []
	for pair in SAMPLER:
		parts.append("%s = %s" % [I18n.t(pair[0]).to_lower(), I18n.t(pair[1]).to_lower()])
	return ", ".join(parts)


static func stage(gs) -> String:
	for pair in [
		["tesoura_pega", "c3_tesoura"], ["viu_molde", "c3_molde"], ["bolso_aberto", "c3_bolso"],
		["viu_dechado", "c3_dechado"], ["carreteis_ok", "c3_carreteis"], ["bau_aberto", "c3_bau"],
		["leu_manto", "c3_manto"], ["viu_menina", "c3_menina"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("bau_aberto") and gs.has_flag("viu_menina")


## Estado de quem terminou o Capítulo 3 (usado ao começar o Capítulo 4 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["tesoura_pega", "viu_tampa", "viu_molde", "bolso_aberto", "viu_dechado", "carreteis_ok", "bau_aberto",
			"leu_manto", "viu_menina", "passado_resiste_menina"]:
		gs.set_flag(flag)
	for item in ["tesoura", "carretel_amarelo", "passagem", "chave_bau", "vestido_menina"]:
		gs.remove_item(item)
	gs.add_note("Em 1899, Celeste me escondeu debaixo da mesa e me mandou para o Rio no trem das 5h10. A menina era eu.")
