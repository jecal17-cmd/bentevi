extends RefCounted
## Regras do Capítulo 1 — O Velório.
## Cadeia principal: medalha da coroa · fósforos → velas → foto do salão ·
## reflexo de 1899 (1408) → cômoda (medalha + atestado) · chave de corda de 1899 →
## pêndulo em 2h40 (medalha) · três medalhas → caixão.
## Desde a 0.5: cartão da coroa → aparador de flores → chavinha → gaveta de cima
## (fósforos) · chave da porta tirada da fechadura em 1899 → porta de 1924.

const I18n := preload("res://scripts/game/i18n.gd")
const Names := preload("res://scripts/game/names.gd")

const MIRROR_CODE := "1408"
## Aparador: a plaquinha diz "Saudades eternas", como a fita da coroa (Ester, Augusto
## e Celeste); o cartão da floricultura dá a flor de cada um.
const FLOWERS := ["Lírio", "Cravo", "Rosa", "Dália", "Violeta", "Jasmim"]
const FLOWER_CODE := "Lírio-Cravo-Rosa"
const OFFICIAL_TIME := [2, 40]
const MEDALS := {"medalha_torre": "slot_torre", "medalha_muleta": "slot_muleta", "medalha_sol": "slot_sol"}
## Mineiro cujo nome está no recibo: o pai de Lúcia.
const FATHER_INDEX := 14


static func on_start(gs) -> void:
	gs.add_note("Casarão Monteverde, noite do velório. A família \"repousa\".")
	gs.say("A carruagem me deixou no casarão. A porta estava aberta, e ninguém veio me receber.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"janela":
			gs.say("Lá fora, homens com lampiões descem a encosta, rumo à mina." if past
				else "A lua sobre o morro. Lá embaixo, a boca da mina, fechada com tábuas.")
		"gaiola":
			if not past:
				return {"open": "hint"}
			gs.say("A gaiola está aberta e vazia. Ninguém sabe dizer para onde ele foi.")
		"coroa":
			return _coroa(gs)
		"caixao":
			return _caixao(gs)
		"mesa":
			gs.add_note("Em 1899, a mesa estava posta para seis, com um sétimo prato de criança.")
			gs.commit()
			gs.say("Uma mesa posta para seis. No canto, um sétimo lugar improvisado: um prato pequeno, de criança.")
		"castical":
			return _castical(gs, past)
		"parede":
			return _parede(past)
		"pendulo":
			return _pendulo(gs, past)
		"gaveta_cima":
			return _gaveta_cima(gs, past)
		"gaveta_meio":
			if past:
				gs.say("Trancada também em 1899. Nesta casa, alguém sempre guardou segredos.")
				return {}
			if gs.has_flag("comoda_aberta"):
				gs.say("A gaveta do meio está vazia agora.")
				return {}
			return {"open": "lock", "id": "comoda", "digits": 4, "title": "Cadeado de quatro números"}
		"gaveta_baixo":
			return _gaveta_baixo(gs, past)
		"retrato":
			if past:
				gs.say("O coronel, mais jovem. Na moldura: \"Mina da Aurora, 1890\".")
				return {}
			gs.say("Coronel Joaquim Monteverde. Alguém raspou os olhos da pintura.")
			return Names.find(gs, 6, "Atrás da moldura, a lápis:", true)
		"espelho":
			return _espelho(gs, past)
		"aparador":
			if past:
				gs.say("Sobre o aparador, uma passagem de volta para o Rio, 15 de agosto de 1899, em nome de C. Monteverde. Celeste nunca a usou.")
				return {}
			if gs.has_flag("aparador_aberto"):
				gs.say("O livro de condolências, com só três assinaturas. A família recebeu poucas visitas.")
				return {}
			return {"open": "lock", "id": "aparador", "digits": 3, "symbols": FLOWERS,
				"title": "Fechadura de flores · na plaquinha: \"Saudades eternas\""}
		"bilhete_ester":
			if gs.has_flag("recado_pego") or gs.has_item("bilhete_ester"):
				gs.say("Já peguei o recado de Dona Ester.")
				return {}
			gs.set_flag("recado_pego")
			gs.play("page")
			gs.add_item("bilhete_ester")
			gs.commit()
		"porta":
			return _porta(gs, past)
	return {}


static func _porta(gs, past: bool) -> Dictionary:
	if past:
		if gs.has_flag("chave_porta_pega"):
			gs.say("A porta aberta. O riso das crianças se afasta pelo corredor.")
			return {}
		gs.set_flag("chave_porta_pega")
		gs.add_note("Em 1899, a porta do corredor estava aberta, com a chave na fechadura, do lado de dentro.")
		gs.play("pickup")
		gs.say("Aberta. Do corredor vem o riso de duas crianças. Na fechadura, do lado de dentro, uma chave de ferro.")
		gs.add_item("chave_porta")
		gs.commit()
		return {}
	if gs.has_flag("porta_aberta"):
		gs.say("A porta do corredor está aberta. Lá dentro, cheiro de álcool e ervas.")
		return {}
	if gs.selected_item == "chave_porta":
		gs.set_flag("porta_aberta")
		gs.remove_item("chave_porta")
		gs.add_note("A chave de 1899 abriu a porta do corredor. Os passos do outro lado fugiram.")
		gs.play("lock_open")
		gs.say("A chave de 1899 gira. Do outro lado, passos que se afastam, depressa.")
		gs.commit()
		return {}
	gs.play("lock_fail")
	gs.say("Trancada. Do outro lado, passos que param quando eu paro. Pelo buraco da fechadura, nenhuma chave.")
	return {}


static func _coroa(gs) -> Dictionary:
	if not gs.has_flag("leu_cartao"):
		gs.set_flag("leu_cartao")
		gs.add_note("Cartão da coroa: \"Lírios por Ester, cravos por Augusto, rosas por Celeste.\" Na fita: \"Saudades eternas — Ester, Augusto e Celeste.\"")
		gs.commit()
	var result := {
		"open": "zoom", "art": "coroa_zoom_sem_medalha" if gs.has_flag("medalha_torre_pega") else "coroa_zoom", "overlay": "ribbon",
		"caption": "Na fita: \"Saudades eternas — Ester, Augusto e Celeste.\" Preso a ela, o cartão da floricultura: \"Lírios por Ester, cravos por Augusto, rosas por Celeste.\"",
	}
	if not gs.has_flag("medalha_torre_pega"):
		# Traduz as duas partes antes de juntar: o texto montado não é chave de tradução.
		result["caption"] = I18n.t(result["caption"]) + I18n.t(" Entre os lírios, algo prateado.")
		result["action"] = {"label": "Pegar a medalha", "id": "pegar_medalha"}
	return result


static func zoom_action(gs, action_id: String) -> void:
	if action_id == "pegar_medalha" and not gs.has_flag("medalha_torre_pega"):
		gs.set_flag("medalha_torre_pega")
		gs.play("pickup")
		gs.add_item("medalha_torre")
		gs.commit()


static func _try_flowers(gs, code: String) -> bool:
	if code != FLOWER_CODE:
		gs.play("lock_fail")
		gs.say("As flores de latão giram, mas a portinha não cede.")
		return false
	gs.set_flag("aparador_aberto")
	gs.add_note("Lírio, cravo, rosa: o aparador abriu. Dentro, o livro de condolências e uma chavinha.")
	gs.play("lock_open")
	gs.say("Um estalo. Dentro do aparador, o livro de condolências — e, marcando a página, uma chavinha.")
	gs.add_item("chavinha")
	gs.commit()
	return true


static func _caixao(gs) -> Dictionary:
	var item: String = gs.selected_item
	if MEDALS.has(item):
		gs.set_flag(MEDALS[item])
		gs.remove_item(item)
		gs.play("lock_open")
		var placed := placed_medals(gs)
		if placed < 3:
			gs.say(I18n.f("A medalha se encaixa com um estalo. Faltam %d.", 3 - placed))
		else:
			_open_coffin(gs)
		gs.commit()
		return {}
	if gs.has_flag("caixao_aberto"):
		gs.say("Terra da mina escorre da boca do coronel. Não consigo olhar de novo.")
		return {}
	return {
		"open": "zoom", "art": "caixao_zoom", "overlay": "slots",
		"data": {"torre": gs.has_flag("slot_torre"), "muleta": gs.has_flag("slot_muleta"), "sol": gs.has_flag("slot_sol")},
		"caption": "Um fecho de latão com três encaixes: uma torre, uma muleta, um sol.",
	}


static func placed_medals(gs) -> int:
	var count := 0
	for slot in MEDALS.values():
		if gs.has_flag(slot):
			count += 1
	return count


static func _open_coffin(gs) -> void:
	gs.set_flag("caixao_aberto")
	gs.play("coffin")
	gs.add_note("Na boca do coronel, terra da mina — e uma pepita de ouro.")
	gs.add_item("pepita")
	if not gs.has_flag("porta_aberta"):
		gs.say("Terra da mina na boca do coronel. Atrás da porta trancada, alguém chora baixinho.")


static func _castical(gs, past: bool) -> Dictionary:
	if past:
		gs.say("As velas estão acesas, e ninguém parece notar que estou aqui.")
		return {}
	if gs.has_flag("velas_acesas"):
		gs.say("As velas tremem. A luz chega até o caixão.")
		return {}
	if gs.selected_item == "fosforos":
		gs.set_flag("velas_acesas")
		gs.remove_item("fosforos")
		gs.play("match")
		gs.add_note("Acendi as velas do salão. Agora há luz para fotografar.")
		gs.say("Uma a uma, as cinco velas acendem. O salão aparece — e o caixão no meio dele.")
		gs.commit()
		return {}
	gs.say("Cinco velas apagadas. O salão está escuro demais.")
	return {}


## Horas dos cinco relógios da parede (Joaquim, Ester, Augusto, Celeste, "L.").
static func wall_times(past: bool) -> Array:
	if past:
		return [[9, 40], [6, 5], [11, 50], [3, 17], [3, 17]]
	return [[3, 17], [3, 17], [3, 17], [3, 17], [3, 17]]


## Relógio de pêndulo: em 1924 parado em 3h17 até ser acertado para 2h40.
static func grandfather_time(gs) -> Array:
	if gs.is_past():
		return [9, 40]
	return [2, 40] if gs.has_flag("pendulo_aberto") else [3, 17]


static func _parede(past: bool) -> Dictionary:
	# O zoom é um recorte da própria cena, para os relógios serem os mesmos nos dois.
	var region: Rect2 = preload("res://scripts/game/hotspots.gd").WALL_REGION
	var result := {"overlay": "wall", "open": "zoom", "data": {"times": wall_times(past), "scene_region": region}}
	if past:
		result["art"] = "relogios_1899"
		result["region"] = region
	else:
		# Em 1924 há uma arte própria, mais nítida, com os relógios nos mesmos lugares.
		result["art"] = "parede_zoom"
	if past:
		result["caption"] = "Em 1899, cada um marca uma hora. Só o de Celeste e o da plaquinha \"L.\" já estão em 3h17."
	else:
		result["caption"] = "Cinco relógios, cinco plaquinhas: Joaquim, Ester, Augusto, Celeste... e uma só com \"L.\". Todos parados em 3h17."
	return result


static func _pendulo(gs, past: bool) -> Dictionary:
	if past:
		if gs.has_flag("chave_corda_pega"):
			gs.say("O pêndulo bate firme. A porta de vidro continua aberta.")
			return {}
		gs.set_flag("chave_corda_pega")
		gs.add_note("Em 1899, a chave de corda ficava pendurada dentro do relógio de pêndulo.")
		gs.play("pickup")
		gs.add_item("chave_corda")
		gs.commit()
		return {}
	if gs.has_flag("pendulo_aberto"):
		gs.say("O pêndulo balança. Os outros cinco continuam em 3h17.")
		return {}
	if gs.selected_item == "chave_corda":
		gs.set_flag("pendulo_com_corda")
		gs.remove_item("chave_corda")
		gs.play("tick")
		gs.say("Três voltas na corda. O pêndulo hesita... e começa a bater.")
		gs.commit()
		return {"open": "clock_set"}
	if gs.has_flag("pendulo_com_corda"):
		return {"open": "clock_set"}
	gs.say("Parado, sem corda há anos. Na base, gravado: \"Marque a hora oficial.\"")
	gs.add_note("Na base do relógio de pêndulo: \"Marque a hora oficial.\"")
	gs.commit()
	return {}


static func set_clock(gs, hour: int, minute: int) -> bool:
	if hour % 12 != OFFICIAL_TIME[0] or minute != OFFICIAL_TIME[1]:
		gs.play("tick")
		gs.say("Os ponteiros ficam onde os deixei, mas nada acontece.")
		return false
	gs.set_flag("pendulo_aberto")
	gs.add_note("O atestado diz 2h40. Os relógios dizem 3h17. Alguém mentiu.")
	gs.play("chime")
	gs.say("O relógio bate duas vezes. Na base, uma gavetinha se abre.")
	gs.add_item("medalha_sol")
	gs.commit()
	return true


static func _gaveta_cima(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Guardanapos bordados, ainda engomados.")
		return {}
	if gs.has_flag("fosforos_pegos"):
		gs.say("Só tocos de vela e cheiro de mofo.")
		return {}
	if gs.selected_item != "chavinha":
		gs.play("lock_fail")
		gs.say("Trancada. Uma fechadura miúda, de chave pequena.")
		return {}
	gs.remove_item("chavinha")
	gs.set_flag("fosforos_pegos")
	gs.play("drawer")
	gs.add_item("fosforos")
	gs.commit()
	return {}


static func _gaveta_baixo(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Emperrada. A madeira inchou com a umidade de muitos anos.")
		return {}
	if gs.names_found.has(FATHER_INDEX):
		gs.say("Só papéis da mina e o recibo com o nome do meu pai.")
		return {}
	gs.play("drawer")
	gs.add_note("Recibo da Mina da Aurora: Tomás Vaz, perfurador. Vaz. O meu sobrenome.")
	return Names.find(gs, FATHER_INDEX, "Num recibo de pagamento da Mina da Aurora, 14 de agosto de 1899:", true)


static func _espelho(gs, past: bool) -> Dictionary:
	if not past:
		if gs.has_item("bilhete_ester"):
			gs.say("Coberto por um pano preto. Dona Ester pediu... e, por enquanto, vou respeitar.")
		else:
			gs.say("Um espelho grande, coberto por um pano preto, como manda o luto.")
		return {}
	if not gs.has_flag("viu_reflexo"):
		gs.set_flag("viu_reflexo")
		gs.add_note("No reflexo de 1899, alguém escreveu a giz na parede, ao contrário: 1408.")
		gs.commit()
	return {
		"open": "zoom", "art": "espelho_1899", "region": preload("res://scripts/game/hotspots.gd").MIRROR_GLASS, "overlay": "mirror",
		"caption": "No reflexo, alguém escreveu a giz na parede atrás de mim — ao contrário. Atrás da cortina, a barra de um vestido claro.",
	}


static func stage(gs) -> String:
	for pair in [
		# Espelho e cômoda logo depois da coroa: o espelho não precisa de luz, e assim quem
		# segue as dicas entra em 1899 cedo, em vez de resolver quatro puzzles antes da primeira foto.
		["medalha_torre_pega", "c1_coroa"], ["viu_reflexo", "c1_espelho"], ["comoda_aberta", "c1_comoda"],
		["aparador_aberto", "c1_aparador"], ["fosforos_pegos", "c1_fosforos"], ["velas_acesas", "c1_velas"],
		["chave_corda_pega", "c1_corda"], ["pendulo_aberto", "c1_pendulo"], ["caixao_aberto", "c1_caixao"],
		["porta_aberta", "c1_porta"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("caixao_aberto") and gs.has_flag("porta_aberta")


## Estado de quem terminou o Capítulo 1 (usado ao começar o Capítulo 2 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["medalha_torre_pega", "leu_cartao", "aparador_aberto", "fosforos_pegos", "velas_acesas", "viu_reflexo",
			"comoda_aberta", "chave_corda_pega", "pendulo_aberto", "caixao_aberto", "chave_porta_pega", "porta_aberta"]:
		gs.set_flag(flag)
	for item in ["bilhete_ester", "atestado", "pepita", "medalha_torre", "medalha_muleta", "medalha_sol", "chave_porta", "chavinha", "fosforos", "chave_corda", "bilhete"]:
		gs.remove_item(item)
	gs.add_note("Atestado do coronel: 2h40, \"o coração\", assinado pelo filho Augusto. Os relógios dizem 3h17.")
	gs.add_note("Na boca do coronel, terra da mina — e uma pepita de ouro.")


static func try_code(gs, lock_id: String, code: String) -> bool:
	if lock_id == "aparador":
		return _try_flowers(gs, code)
	if code != MIRROR_CODE:
		gs.play("lock_fail")
		gs.say("Os quatro discos giram, mas a gaveta não cede.")
		return false
	gs.set_flag("comoda_aberta")
	gs.add_note("Na cômoda: o atestado de óbito do coronel, assinado pelo filho.")
	gs.play("lock_open")
	gs.say("A gaveta do meio abre. Uma medalha e um documento dobrado.")
	gs.add_item("medalha_muleta")
	gs.add_item("atestado")
	gs.commit()
	return true
