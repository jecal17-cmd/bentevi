extends RefCounted
## Regras do prólogo — A Estação.

const I18n := preload("res://scripts/game/i18n.gd")
const Hotspots := preload("res://scripts/game/hotspots.gd")
const Names := preload("res://scripts/game/names.gd")

const LOCK_CODE := "317"
## O sino da matriz em 1899 e o sinal que chama a carruagem: L = longo, C = curto.
const BELL_SIGNAL := ["L", "C", "C", "L"]
const CUBBIES := ["XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII"]
## Assento 14 no bilhete e 14 no avesso da carta: o escaninho certo.
const CUBBY_APITO := "XIV"
const CUBBY_NAME := "XII"
const CUBBY_NAME_INDEX := 7
## Cada escaninho (abertura + plaquinha) na arte escaninhos_zoom, 1920x1080.
const CUBBY_CELLS := [
	Rect2(120, 80, 390, 430), Rect2(550, 80, 390, 430), Rect2(988, 80, 390, 430), Rect2(1420, 80, 390, 430),
	Rect2(120, 530, 390, 440), Rect2(550, 530, 390, 440), Rect2(988, 530, 390, 440), Rect2(1420, 530, 390, 440),
]


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"mala":
			if gs.has_flag("mala_aberta"):
				gs.say("A mala está vazia. Só cheiro de viagem.")
				return {}
			return {"open": "lock", "id": "mala", "digits": 3, "title": "Cadeado da mala"}
		"relogio":
			if past:
				gs.say("Funciona. O ponteiro anda devagar, como se hesitasse.")
				gs.play("tick")
				return {}
			gs.set_flag("viu_relogio")
			gs.add_note("O relógio da plataforma parou às 3h17.")
			gs.commit()
			return {"open": "zoom", "art": "relogio_zoom", "clock": Hotspots.CLOCK_TIME[1924],
				"caption": "Os ponteiros pararam às 3h17. Uma pena amarela presa sob o aro."}
		"passaro":
			return {"open": "hint"}
		"banco":
			return _banco(gs, past)
		"gaveta":
			return _gaveta(gs, past)
		"quadro":
			gs.say("O mesmo retrato, novo. Uma menina de vestido claro olha direto para a câmera." if past
				else "Um retrato desbotado da família que inaugurou a estação. No canto: 1899.")
		"fogao":
			return _fogao(gs, past)
		"igreja":
			if not past:
				gs.say("A torre da igreja matriz. O sino não toca há anos.")
				return {}
			gs.play("sino_sinal")
			if not gs.has_flag("ouviu_sino"):
				gs.set_flag("ouviu_sino")
				gs.add_note("O sino da matriz, em 1899, tocou fora de hora: longo, curto, curto, longo.")
				gs.commit()
			gs.say("Dlém... dlim, dlim... dlém. Longo, curto, curto, longo. O sino toca fora de hora, como um sinal.")
		"escaninhos":
			if past:
				gs.say("Os escaninhos estão cheios de cartas, todas lacradas com o mesmo brasão: um M.")
				return {}
			if gs.has_flag("apito_pego"):
				gs.say("Oito nichos vazios. Só poeira e teia agora.")
				return {}
			return {"open": "choice", "id": "escaninhos", "title": "Escaninhos da bilheteria", "options": CUBBIES, "art": "escaninhos_zoom", "cells": CUBBY_CELLS,
				"caption": "Oito escaninhos, de XI a XVIII. Toque no escaninho onde quer procurar."}
		"trilhos":
			if gs.selected_item == "apito":
				return {"open": "sequence", "id": "apito", "title": "Apito do chefe da estação",
					"caption": "Curto ou longo? O telegrama diz que o apito repete o sino da matriz."}
			if gs.has_flag("carruagem_chamada"):
				gs.say("Na curva da estrada, a carruagem espera, com a lanterna acesa.")
				return {}
			gs.say("Os trilhos somem no mato. Nenhum trem passa aqui há anos.")
		"janela":
			gs.say("Pela janela, a plataforma nova em folha. O relógio anda." if past
				else "Pela janela, a plataforma. O relógio lá fora parou numa hora estranha.")
		"casinha":
			gs.say("A bilheteria, recém-pintada. Alguém lá dentro cantarola." if past
				else "A bilheteria onde deixei minha mala. A porta range com o vento.")
	return {}


static func _fogao(gs, past: bool) -> Dictionary:
	if not past:
		if gs.has_flag("telegrama_pego"):
			gs.say("Frio. Nas cinzas, nada: o telegrama que queimava está comigo.")
		else:
			gs.say("Frio há muitos anos. Nas cinzas, um canto de papel: \"...SINAL DE SEMPRE...\"")
		return {}
	if gs.has_flag("telegrama_pego"):
		gs.say("O fogo come o que sobrou da lenha.")
		return {}
	if gs.selected_item == "pinca":
		gs.set_flag("telegrama_pego")
		gs.remove_item("pinca")
		gs.add_note("Tirei do fogo de 1899 um telegrama do coronel: o carro do casarão só vem ao sinal; o apito repete o sino da matriz.")
		gs.play("pickup")
		gs.say("Com a pinça, puxo o papel das brasas. As bordas ainda fumegam.")
		gs.add_item("telegrama")
		gs.commit()
		return {}
	gs.play("match")
	gs.say("No fogo, um telegrama começa a queimar. Quente demais para os dedos.")
	return {}


## Escaninhos: só o XIV guarda o apito; o XII guarda um nome.
static func choose(gs, option: String) -> Dictionary:
	if option == CUBBY_APITO and not gs.has_flag("apito_pego") and not knows_seat(gs):
		gs.play("drawer")
		gs.say("Escaninho XIV: papéis de algum passageiro. Não é meu para revirar.")
		return {}
	if option == CUBBY_APITO and not gs.has_flag("apito_pego"):
		gs.set_flag("apito_pego")
		gs.add_note("No escaninho XIV, o do meu assento, estava o apito do chefe da estação.")
		gs.play("pickup")
		gs.add_item("apito")
		gs.commit()
		return {"close": true}
	if option == CUBBY_NAME:
		gs.play("drawer")
		return Names.find(gs, CUBBY_NAME_INDEX, "No escaninho XII, um envelope sem selo, endereçado a:")
	gs.play("drawer")
	gs.say(I18n.f("Escaninho %s: vazio. Só poeira.", option))
	return {}


## O 14 está no verso do bilhete e no avesso da carta: sem virar um deles, o XIV é de outro.
static func knows_seat(gs) -> bool:
	return gs.has_flag("verso_bilhete") or gs.has_flag("verso_carta")


static func try_sequence(gs, sequence: Array) -> bool:
	if sequence != BELL_SIGNAL:
		gs.play("apito_curto")
		gs.say("O apito ecoa no vale. Nada responde.")
		return false
	gs.set_flag("carruagem_chamada")
	gs.remove_item("apito")
	gs.add_note("Apitei o sinal do sino. Ao longe, cascos de cavalo: a carruagem do casarão.")
	gs.play("whistle")
	if gs.has_flag("gaveta_aberta"):
		gs.say("Longo, curto, curto, longo. Ao longe, cascos de cavalo.")
	else:
		gs.say("Ao longe, cascos de cavalo. A carruagem para na curva... e espera. Ainda há algo trancado na bilheteria.")
	gs.commit()
	return true


static func _banco(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Madeira podre. Alguém esperou muito tempo aqui.")
		return {}
	if gs.has_flag("bilhete_pego"):
		gs.say("Só o banco, ainda com cheiro de verniz.")
		return {}
	gs.set_flag("bilhete_pego")
	gs.add_note("Bilhete de 1899 com o meu nome: Lúcia Vaz, 7 anos.")
	gs.play("pickup")
	gs.add_item("bilhete")
	gs.commit()
	return {}


static func _gaveta(gs, past: bool) -> Dictionary:
	if past:
		if gs.has_flag("chave_pega"):
			gs.say("A gaveta está aberta e vazia.")
			return {}
		gs.set_flag("chave_pega")
		gs.add_note("Em 1899 havia uma chave sobre o balcão da bilheteria.")
		gs.play("pickup")
		gs.add_item("chave")
		gs.commit()
		return {}
	if gs.has_flag("gaveta_aberta"):
		gs.say("A gaveta está vazia agora.")
		return {}
	if gs.selected_item == "chave":
		gs.remove_item("chave")
		gs.set_flag("gaveta_aberta")
		gs.add_note("Carta bordada em linha amarela: \"O bem-te-vi viu. Volte para casa. — C.\"")
		gs.play("drawer")
		gs.say("A chave de 1899 serviu.")
		gs.add_item("carta")
		gs.commit()
		return {}
	gs.play("lock_fail")
	gs.say("Trancada. A fechadura está tomada de ferrugem.")
	return {}


static func try_code(gs, code: String) -> bool:
	if code != LOCK_CODE:
		gs.play("lock_fail")
		gs.say("O cadeado não cede.")
		return false
	gs.set_flag("mala_aberta")
	gs.add_note("Na mala: a câmera de fole, 3 chapas de vidro e a pinça da câmara escura.")
	gs.play("lock_open")
	gs.say("A mala abriu. Minha câmera de fole, três chapas de vidro e a pinça da câmara escura.")
	gs.add_item("camera")
	gs.add_item("pinca")
	gs.commit()
	return true


static func stage(gs) -> String:
	if not gs.has_flag("mala_aberta"):
		return "mala"
	if gs.photos.is_empty():
		return "fotografar"
	if not gs.photos.values().has("developed"):
		return "revelar"
	if not gs.has_flag("bilhete_pego"):
		return "bilhete"
	if not gs.has_flag("chave_pega"):
		return "chave"
	if not gs.has_flag("gaveta_aberta"):
		return "gaveta"
	if not gs.has_flag("apito_pego"):
		return "escaninho"
	if not gs.has_flag("telegrama_pego"):
		return "telegrama"
	if not gs.has_flag("ouviu_sino"):
		return "sino"
	if not gs.has_flag("carruagem_chamada"):
		return "apito"
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("bilhete_pego") and gs.has_flag("gaveta_aberta") and gs.has_flag("carruagem_chamada")


## Estado de quem terminou o prólogo (usado ao começar o Capítulo 1 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["mala_aberta", "viu_relogio", "bilhete_pego", "chave_pega", "gaveta_aberta", "entrou_no_passado",
			"apito_pego", "telegrama_pego", "ouviu_sino", "carruagem_chamada", "prologo_completo"]:
		gs.set_flag(flag)
	gs.add_item("camera", false)
	gs.add_item("bilhete", false)
	# Só a câmera e o bilhete seguem viagem; o resto fica registrado no caderno.
	for item in ["chave", "pinca", "apito", "telegrama", "carta"]:
		gs.remove_item(item)
	gs.add_note("Bilhete de 1899 com o meu nome: Lúcia Vaz, 7 anos.")
	gs.add_note("Carta bordada em linha amarela: \"O bem-te-vi viu. Volte para casa. — C.\"")
	gs.add_note("Tirei do fogo de 1899 um telegrama do coronel: o carro do casarão só vem ao sinal; o apito repete o sino da matriz.")
