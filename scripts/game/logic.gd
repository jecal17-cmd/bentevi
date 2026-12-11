extends RefCounted
## Regras comuns a todos os capítulos. Funções estáticas que recebem o estado (`gs`),
## para serem testadas sem interface. As regras de cada capítulo ficam em
## logic_prologo.gd e logic_capN.gd.
##
## interact() devolve {} ou um pedido para a interface, por exemplo:
##   {"open": "lock", "id": "mala", "digits": 3, "title": "..."}
##   {"open": "zoom", "art": "...", "caption": "...", "overlay": "...", "action": {...}}
##   {"open": "name", "index": 14, "where": "..."}
##   {"open": "clock_set"} · {"open": "hint"}
##   {"open": "choice", "id", "title", "options", "caption"} · {"open": "sequence", "id", "title", "caption"}
##   {"open": "balance"} · {"open": "mortar"} · {"open": "spools"}
##   {"open": "tabs", "id", "options", "lines"} · {"open": "grade", "page"}

const I18n := preload("res://scripts/game/i18n.gd")
const Content := preload("res://scripts/game/content.gd")
const Hotspots := preload("res://scripts/game/hotspots.gd")
const Prologo := preload("res://scripts/game/logic_prologo.gd")
const Cap1 := preload("res://scripts/game/logic_cap1.gd")
const Cap2 := preload("res://scripts/game/logic_cap2.gd")
const Cap3 := preload("res://scripts/game/logic_cap3.gd")
const Cap4 := preload("res://scripts/game/logic_cap4.gd")
const Cap5 := preload("res://scripts/game/logic_cap5.gd")
const Epilogo := preload("res://scripts/game/logic_epilogo.gd")
const Names := preload("res://scripts/game/names.gd")


static func interact(gs, id: String) -> Dictionary:
	var item: String = gs.selected_item
	if item != "" and not Content.can_use_on(item, id):
		gs.say("Isso não parece servir aqui.")
		gs.play("lock_fail")
		gs.selected_item = ""
		gs.commit()
		return {}
	if Content.NAME_SPOTS.has(id):
		var spot: Array = Content.NAME_SPOTS[id]
		return find_name(gs, spot[0], spot[1])
	match _chapter_of_view(gs.view):
		0:
			return Prologo.interact(gs, id)
		1:
			return Cap1.interact(gs, id)
		2:
			return Cap2.interact(gs, id)
		3:
			return Cap3.interact(gs, id)
		4:
			return Cap4.interact(gs, id)
		6:
			return Epilogo.interact(gs, id)
	return Cap5.interact(gs, id)


static func try_code(gs, lock_id: String, code: String) -> bool:
	match lock_id:
		"mala":
			return Prologo.try_code(gs, code)
		"comoda", "aparador":
			return Cap1.try_code(gs, lock_id, code)
		"armario":
			return Cap2.try_code(gs, code)
		"cordas":
			return Cap4.try_ropes(gs, code)
		"caixa":
			return Epilogo.try_code(gs, code)
	return false


static func zoom_action(gs, action_id: String) -> void:
	if action_id.begins_with("c3_"):
		Cap3.zoom_action(gs, action_id)
		return
	if action_id.begins_with("c4_"):
		Cap4.zoom_action(gs, action_id)
		return
	if action_id.begins_with("c5_"):
		Cap5.zoom_action(gs, action_id)
		return
	Cap1.zoom_action(gs, action_id)


## Escolha numa grade de opções (escaninhos do prólogo, chapéus e relatório do epílogo).
static func choose(gs, choice_id: String, option: String) -> Dictionary:
	if choice_id == "escaninhos":
		return Prologo.choose(gs, option)
	if choice_id == "bolsos":
		return Cap3.choose(gs, option)
	if choice_id == "mineiro":
		return Cap4.choose_part(gs, option)
	if choice_id == "ex_votos":
		return Cap4.choose_ex_voto(gs, option)
	if choice_id == "batismo_ano":
		return Cap4.choose_year(gs, option)
	if choice_id == "quadro":
		return Cap5.choose_hook(gs, option)
	if choice_id == "paiol":
		return Cap5.choose_paiol(gs, option)
	if choice_id == "clausula":
		return Cap5.choose_clause(gs, option)
	if choice_id == "chapeus":
		return Epilogo.choose_hat(gs, option)
	if choice_id.begins_with("relatorio_"):
		return Epilogo.choose_report(gs, choice_id, option)
	if choice_id == "frascos":
		return Cap2.choose_flask(gs, option)
	if choice_id.begins_with("batismo_mes_"):
		return Cap4.choose_month(gs, choice_id.trim_prefix("batismo_mes_"), option)
	return {}


static func try_sequence(gs, sequence_id: String, sequence: Array) -> bool:
	if sequence_id == "apito":
		return Prologo.try_sequence(gs, sequence)
	if sequence_id == "sinos":
		return Cap4.try_dobre(gs, sequence)
	if sequence_id == "lamparina":
		return Cap5.try_lamp(gs, sequence)
	if sequence_id == "sarilho":
		return Epilogo.try_descida(gs, sequence)
	return false


static func try_tabs(gs, tabs_id: String, chosen: Array) -> bool:
	if tabs_id == "exame":
		return Cap4.try_exame(gs, chosen)
	return false


static func try_grade(gs, quarter_turns: int) -> bool:
	return Cap4.try_grade(gs, quarter_turns)


static func try_balance(gs, weights: Array) -> int:
	return Cap2.try_balance(gs, weights)


static func try_mortar(gs, herbs: Array, spoons: int) -> bool:
	return Cap2.try_mortar(gs, herbs, spoons)


static func try_spools(gs, order: Array) -> bool:
	return Cap3.try_spools(gs, order)


static func set_clock(gs, hour: int, minute: int, clock_id: String = "pendulo") -> bool:
	if clock_id == "escritorio":
		return Cap5.set_clock(gs, hour, minute)
	if clock_id == "quarto":
		return Epilogo.set_clock(gs, hour, minute)
	return Cap1.set_clock(gs, hour, minute)


## Registra um nome de mineiro. Se já foi encontrado, só repete onde estava.
static func find_name(gs, index: int, where: String) -> Dictionary:
	return Names.find(gs, index, where)


static func select_item(gs, id: String) -> void:
	gs.selected_item = "" if gs.selected_item == id else id
	gs.play("click")
	gs.commit()


static func take_photo(gs) -> bool:
	if gs.is_past():
		gs.say("Dentro de uma foto, a câmera não funciona.")
		return false
	if not gs.has_item("camera"):
		return false
	if gs.photos.has(gs.view):
		gs.say("Já tenho uma chapa deste lugar.")
		return false
	if gs.plates <= 0:
		gs.say("Acabaram as chapas.")
		return false
	var needs: String = Hotspots.PHOTO_NEEDS.get(gs.view, "")
	if needs != "" and not gs.has_flag(needs):
		gs.say("Escuro demais. A chapa não guardaria nada sem luz.")
		return false
	gs.plates -= 1
	gs.photos[gs.view] = "taken"
	gs.play("shutter")
	gs.say(I18n.f("Clique. A chapa guardou: %s. Revele no Álbum.", Content.view_title(gs.view)))
	gs.commit()
	return true


static func develop(gs, view: String) -> void:
	gs.photos[view] = "developed"
	gs.play("reveal")
	gs.say("A imagem surge na chapa... mas não é o lugar de hoje.")
	gs.commit()


static func enter_photo(gs, view: String) -> void:
	if gs.photos.get(view, "") != "developed":
		return
	gs.era = 1899
	gs.view = view
	gs.selected_item = ""
	gs.play("enter_past")
	if not gs.has_flag("entrou_no_passado"):
		gs.set_flag("entrou_no_passado")
		gs.add_note("As fotos reveladas mostram 14 de agosto de 1899. Posso entrar nelas.")
		gs.say("O cheiro de verniz novo. O relógio anda. Isto é 1899.")
	gs.commit()


static func leave_photo(gs) -> void:
	gs.era = 1924
	gs.selected_item = ""
	gs.play("leave_past")
	gs.commit()


static func go_view(gs, direction: String) -> void:
	if gs.is_past():
		return
	var target: String = Content.VIEWS[gs.view][direction]
	var locked := Content.view_lock(gs, target)
	if locked != "":
		gs.play("lock_fail")
		gs.say(locked)
		return
	gs.view = target
	gs.selected_item = ""
	gs.play("click")
	gs.commit()


static func go_next_view(gs) -> void:
	go_view(gs, "next")


## Começa um capítulo. Do menu, o jogo anterior é tratado como concluído.
static func start_chapter(gs, chapter: int) -> void:
	if chapter >= 1:
		Prologo.apply_completed(gs)
	if chapter >= 2:
		Cap1.apply_completed(gs)
	if chapter >= 3:
		Cap2.apply_completed(gs)
	if chapter >= 4:
		Cap3.apply_completed(gs)
	if chapter >= 5:
		Cap4.apply_completed(gs)
	if chapter >= 6:
		Cap5.apply_completed(gs)
	gs.chapter = chapter
	gs.view = Content.CHAPTERS[chapter]["start_view"]
	gs.era = 1924
	gs.photos = {}
	gs.plates = Content.CHAPTERS[chapter]["plates"]
	gs.selected_item = ""
	gs.hint_stage = ""
	gs.hint_level = 0
	if chapter == 1:
		Cap1.on_start(gs)
	elif chapter == 2:
		Cap2.on_start(gs)
	elif chapter == 3:
		Cap3.on_start(gs)
	elif chapter == 4:
		Cap4.on_start(gs)
	elif chapter == 5:
		Cap5.on_start(gs)
	elif chapter == 6:
		Epilogo.on_start(gs)
	gs.commit()


static func stage(gs) -> String:
	match gs.chapter:
		0:
			return Prologo.stage(gs)
		1:
			return Cap1.stage(gs)
		2:
			return Cap2.stage(gs)
		3:
			return Cap3.stage(gs)
		4:
			return Cap4.stage(gs)
		6:
			return Epilogo.stage(gs)
	return Cap5.stage(gs)


## Cada pedido na mesma etapa sobe um nível (até a solução).
static func next_hint(gs) -> String:
	var current := stage(gs)
	if current != gs.hint_stage:
		gs.hint_stage = current
		gs.hint_level = 0
	var lines: Array = Content.HINTS[current]
	var index: int = mini(gs.hint_level, lines.size() - 1)
	gs.hint_level = index + 1
	gs.play("bird")
	gs.commit()
	return I18n.f("Bem-te-vi (%d/3): %s", [index + 1, I18n.t(lines[index])])


static func chapter_complete(gs) -> bool:
	if gs.is_past():
		return false
	match gs.chapter:
		0:
			return Prologo.complete(gs)
		1:
			return Cap1.complete(gs)
		2:
			return Cap2.complete(gs)
		3:
			return Cap3.complete(gs)
		4:
			return Cap4.complete(gs)
		6:
			return Epilogo.complete(gs)
	return Cap5.complete(gs)


static func _chapter_of_view(view: String) -> int:
	return Content.VIEWS.get(view, {}).get("chapter", 0)
