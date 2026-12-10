extends RefCounted
## Painéis que abrem por cima da cena: item, nome, cadeado, zoom, relógio, álbum,
## câmara escura, caderno, escolha, apito/sinos, balança, almofariz, carretéis,
## abas (exame de consciência) e a grade do confessionário.
## Separado de main.gd para cada arquivo ter uma responsabilidade.

const I18n := preload("res://scripts/game/i18n.gd")
const Content := preload("res://scripts/game/content.gd")
const Logic := preload("res://scripts/game/logic.gd")
const Cap2 := preload("res://scripts/game/logic_cap2.gd")
const Cap3 := preload("res://scripts/game/logic_cap3.gd")
const LockPanel := preload("res://scripts/ui/panels/lock_panel.gd")
const DarkroomPanel := preload("res://scripts/ui/panels/darkroom_panel.gd")
const ListPanel := preload("res://scripts/ui/panels/list_panel.gd")
const ZoomPanel := preload("res://scripts/ui/panels/zoom_panel.gd")
const ItemPanel := preload("res://scripts/ui/panels/item_panel.gd")
const ClockSetPanel := preload("res://scripts/ui/panels/clock_set_panel.gd")
const ChoicePanel := preload("res://scripts/ui/panels/choice_panel.gd")
const SequencePanel := preload("res://scripts/ui/panels/sequence_panel.gd")
const BalancePanel := preload("res://scripts/ui/panels/balance_panel.gd")
const MortarPanel := preload("res://scripts/ui/panels/mortar_panel.gd")
const SpoolPanel := preload("res://scripts/ui/panels/spool_panel.gd")
const TabsPanel := preload("res://scripts/ui/panels/tabs_panel.gd")
const GradePanel := preload("res://scripts/ui/panels/grade_panel.gd")

var main


func _init(owner) -> void:
	main = owner


# --- Itens e nomes --------------------------------------------------------

func on_item_added(id: String) -> void:
	main.item_queue.append(id)
	if main.modal_kind == "balance":
		# Primeiro o jogador vê os pratos parados; depois, o item.
		# Espera o balanço do travessão (BalancePanel.SWING_TIME) e um instante parado.
		await main.get_tree().create_timer(1.1).timeout
	if main.modal_kind != "item":
		_show_next_item.call_deferred()


func _show_next_item() -> void:
	if main.item_queue.is_empty() or main.modal_kind == "item":
		return
	open_item(main.item_queue[0], true)


func open_item(id: String, is_new: bool) -> void:
	var panel := ItemPanel.new()
	panel.setup_item(id, is_new)
	panel.closed.connect(close_item_panel)
	panel.use_requested.connect(func(item_id):
		main.close_modal()
		GameState.selected_item = item_id
		GameState.commit()
		main.show_message(I18n.f("%s pronto para usar. Toque no lugar certo da cena.", Content.item_name(item_id))))
	main.open_modal(panel, "item")
	if not is_new:
		GameState.play("page")


func close_item_panel() -> void:
	if not main.item_queue.is_empty():
		main.item_queue.pop_front()
	else:
		# Examinar pelo inventário: fechar também desmarca o item.
		GameState.selected_item = ""
		GameState.commit()
	main.close_modal()
	if not main.item_queue.is_empty():
		open_item(main.item_queue[0], true)
		return
	main.check_chapter_end()


func open_name(index: int, where: String) -> void:
	var panel := ItemPanel.new()
	panel.setup_name(index, where)
	panel.closed.connect(func():
		main.close_modal()
		main.check_chapter_end())
	main.open_modal(panel, "name")


# --- Quebra-cabeças -------------------------------------------------------

func open_lock(lock_id: String, digits: int, title_text: String, symbols: Array = []) -> void:
	var panel := LockPanel.new()
	panel.setup(digits, title_text, symbols)
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(code):
		if Logic.try_code(GameState, lock_id, code):
			if main.modal_kind == "lock":
				main.close_modal())
	main.open_modal(panel, "lock")


func open_zoom(params: Dictionary) -> void:
	var panel := ZoomPanel.new()
	panel.setup(params)
	panel.closed.connect(main.close_modal)
	panel.action.connect(func(action_id):
		main.close_modal()
		Logic.zoom_action(GameState, action_id))
	main.open_modal(panel, "zoom")


func open_clock_set(params: Dictionary = {}) -> void:
	var panel := ClockSetPanel.new()
	if not params.is_empty():
		panel.setup(params)
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(hour, minute):
		if Logic.set_clock(GameState, hour, minute, params.get("id", "pendulo")) and main.modal_kind == "clock":
			main.close_modal())
	main.open_modal(panel, "clock")


func open_choice(params: Dictionary) -> void:
	var panel := ChoicePanel.new()
	panel.setup(params["title"], params.get("caption", ""), params["options"], params.get("art", ""), params.get("cells", []), params.get("columns", 0), params.get("labels", false))
	panel.closed.connect(main.close_modal)
	panel.chosen.connect(func(option):
		var result: Dictionary = Logic.choose(GameState, params["id"], option)
		# Resposta vazia = "vazio, tente outro": o painel continua aberto.
		if result.is_empty():
			return
		main.close_modal()
		main.handle_result(result))
	main.open_modal(panel, "choice")


func open_sequence(params: Dictionary) -> void:
	var panel := SequencePanel.new()
	panel.setup(params["title"], params.get("caption", ""), params.get("buttons", []), params.get("submit", ""), params.get("max", 0))
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(sequence):
		if Logic.try_sequence(GameState, params["id"], sequence):
			main.close_modal()
			main.check_chapter_end())
	main.open_modal(panel, "sequence")


func open_balance() -> void:
	var panel := BalancePanel.new()
	panel.setup(Cap2.WEIGHTS)
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(weights):
		var tilt: int = Logic.try_balance(GameState, weights)
		panel.show_result(tilt)
		if tilt == 0:
			# Deixa ver o travessão assentar (BalancePanel.SWING_TIME) antes de mostrar a chave.
			await main.get_tree().create_timer(1.2).timeout
			if main.modal_kind == "balance":
				main.close_modal())
	main.open_modal(panel, "balance")


func open_mortar() -> void:
	var herbs: Array = []
	for pair in Cap2.HERBS:
		herbs.append(pair[1])
	var panel := MortarPanel.new()
	panel.setup(herbs)
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(chosen, spoons):
		if Logic.try_mortar(GameState, chosen, spoons):
			main.close_modal()
			main.check_chapter_end())
	main.open_modal(panel, "mortar")


func open_spools() -> void:
	var panel := SpoolPanel.new()
	panel.setup(Cap3.LID, Cap3.spools_available(GameState))
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(order):
		if Logic.try_spools(GameState, order) and main.modal_kind == "spools":
			main.close_modal())
	main.open_modal(panel, "spools")


func open_tabs(params: Dictionary) -> void:
	var panel := TabsPanel.new()
	panel.setup(params["title"], params.get("caption", ""), params["options"], params.get("lines", []))
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(chosen):
		if Logic.try_tabs(GameState, params["id"], chosen) and main.modal_kind == "tabs":
			main.close_modal())
	main.open_modal(panel, "tabs")


func open_grade(params: Dictionary) -> void:
	var panel := GradePanel.new()
	panel.setup(params["page"])
	panel.closed.connect(main.close_modal)
	panel.submitted.connect(func(turns):
		if Logic.try_grade(GameState, turns) and main.modal_kind == "grade":
			main.close_modal()
			main.check_chapter_end())
	main.open_modal(panel, "grade")


# --- Fotos e caderno ------------------------------------------------------

func open_album() -> void:
	var rows: Array = []
	for view in GameState.photos:
		var developed: bool = GameState.photos[view] == "developed"
		rows.append({
			"text": I18n.f("%s · revelada" if developed else "%s · não revelada", Content.view_title(view)),
			"action": "Entrar na foto" if developed else "Revelar",
			"id": view,
			"kind": "enter" if developed else "develop",
		})
	var panel := ListPanel.new()
	panel.setup(I18n.f("Álbum · %d chapa(s) livre(s)", GameState.plates), rows, "Nenhuma foto ainda.")
	panel.closed.connect(main.close_modal)
	panel.action.connect(func(view, kind):
		if kind == "develop":
			open_darkroom(view)
		else:
			main.close_modal()
			Logic.enter_photo(GameState, view))
	main.open_modal(panel, "album")


func open_darkroom(view: String) -> void:
	var panel := DarkroomPanel.new()
	panel.setup(Content.view_title(view), view)
	panel.closed.connect(main.close_modal)
	panel.developed.connect(func():
		Logic.develop(GameState, view)
		open_album())
	main.open_modal(panel, "darkroom")


func open_notebook() -> void:
	var rows: Array = []
	for i in range(GameState.notes.size() - 1, -1, -1):
		rows.append({"text": "• " + I18n.t(GameState.notes[i])})
	var panel := ListPanel.new()
	panel.setup(I18n.f("Caderno de Lúcia · nomes encontrados: %d de 31", GameState.names_found.size()), rows, "Ainda não anotei nada.")
	panel.closed.connect(main.close_modal)
	main.open_modal(panel, "notebook")
	GameState.play("page")
