extends SceneTree
## Einmaliger Szenen-Generator fuer M2: setup.tscn, round_result.tscn, game.tscn.
## Die erzeugten .tscn-Dateien sind danach die Quelle und werden im Editor gepflegt.
## Start: godot --headless --path . --script res://scripts/tools/build_scenes.gd

const THEME_PATH := "res://assets/theme/game_theme.tres"
const CARD_SCENE := "res://scenes/card.tscn"
const AVATAR_SCRIPT := "res://scripts/ui/avatar_icon.gd"
const SAFE_AREA_SCRIPT := "res://scripts/ui/safe_area.gd"
const BG_TEX := "res://assets/theme/table_bg.jpg"
const TITLE_FONT := "res://assets/fonts/TitanOne-Regular.ttf"
const INK := Color(0.09, 0.168627, 0.180392, 1.0)
const CREAM := Color(0.965, 0.945, 0.91)
const MUTED := Color(0.74, 0.82, 0.8)
const MINT := Color(0.659, 0.851, 0.745)


func _initialize() -> void:
	_build_setup()
	_build_round_result()
	_build_game()
	print("Szenen gebaut.")
	quit()


func _save(root: Node, path: String) -> void:
	_own(root, root)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("pack fehlgeschlagen: %s -> %s" % [path, str(err)])
		root.free()
		return
	err = ResourceSaver.save(packed, path)
	print("gespeichert: ", path, " (", err, ")")
	root.free()


func _own(node: Node, root: Node) -> void:
	for child in node.get_children():
		if child.scene_file_path != "":
			# Wurzel einer instanziierten Szene: nur sie selbst gehoert zur Szene.
			child.owner = root
			continue
		child.owner = root
		_own(child, root)


# --- Bausteine ---------------------------------------------------------------

func _full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _vbox(name: String, parent: Node, separation: int = 8) -> VBoxContainer:
	var n := VBoxContainer.new()
	n.name = name
	n.add_theme_constant_override("separation", separation)
	parent.add_child(n)
	return n


func _hbox(name: String, parent: Node, separation: int = 8) -> HBoxContainer:
	var n := HBoxContainer.new()
	n.name = name
	n.add_theme_constant_override("separation", separation)
	parent.add_child(n)
	return n


func _label(parent: Node, name: String, text: String, font_size: int, centered: bool = true) -> Label:
	var n := Label.new()
	n.name = name
	n.text = text
	n.add_theme_font_size_override("font_size", font_size)
	if centered:
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(n)
	return n


func _button(parent: Node, name: String, text: String, min_size: Vector2) -> Button:
	var n := Button.new()
	n.name = name
	n.text = text
	n.custom_minimum_size = min_size
	parent.add_child(n)
	return n


func _card_instance(parent: Node, card_name: String, min_size: Vector2, unique: bool) -> CardView:
	var scene: PackedScene = load(CARD_SCENE)
	var card := scene.instantiate() as CardView
	card.name = card_name
	card.unique_name_in_owner = unique
	card.custom_minimum_size = min_size
	parent.add_child(card)
	return card


func _margins(node: Control, value: int) -> void:
	for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		node.add_theme_constant_override(side, value)


func _safe_area(parent: Node) -> MarginContainer:
	var safe := MarginContainer.new()
	safe.name = "SafeArea"
	safe.set_script(load(SAFE_AREA_SCRIPT))
	parent.add_child(safe)
	_full(safe)
	return safe


func _flat_style(bg: Color, border: Color, border_width: int, radius: int, pad_h: int = 0, pad_v: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad_h
	style.content_margin_right = pad_h
	style.content_margin_top = pad_v
	style.content_margin_bottom = pad_v
	return style


## Glasiger Rahmen mit weichem Schatten (fuer Felder, HUD, Fokus, Formular).
func _glass_style(bg: Color, border: Color, border_width: int, radius: int, pad_h: int = 0, pad_v: int = 0, shadow_size: int = 18, shadow_alpha: float = 0.4) -> StyleBoxFlat:
	var style := _flat_style(bg, border, border_width, radius, pad_h, pad_v)
	style.shadow_color = Color(0.0, 0.02, 0.03, shadow_alpha)
	style.shadow_size = shadow_size
	style.shadow_offset = Vector2(0, 8)
	return style


## Tisch-Hintergrund: dunkle Flaeche (ColorRect) mit Filz-Textur darueber,
## fuellt die ganze Szene.
func _background(root: Control) -> void:
	var bg := ColorRect.new()
	bg.name = "Background"
	bg.color = INK
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	_full(bg)
	var felt := TextureRect.new()
	felt.name = "Felt"
	felt.texture = load(BG_TEX)
	felt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	felt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	felt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(felt)
	_full(felt)


func _style_title(label: Label) -> void:
	label.add_theme_font_override("font", load(TITLE_FONT))
	label.add_theme_color_override("font_color", CREAM)
	label.add_theme_color_override("font_shadow_color", Color(0.01, 0.03, 0.04, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 4)
	label.add_theme_constant_override("shadow_outline_size", 8)


func _avatar(parent: Node, avatar_name: String, size: float, is_bot: bool, accent: Color) -> Control:
	var icon := Control.new()
	icon.name = avatar_name
	icon.set_script(load(AVATAR_SCRIPT))
	icon.custom_minimum_size = Vector2(size, size)
	icon.size = Vector2(size, size)
	icon.set("is_bot", is_bot)
	icon.set("accent", accent)
	parent.add_child(icon)
	return icon


## Namensschild fuer ein Spielfeld: runder Avatar + Name darunter (immer aufrecht).
func _field_badge(parent: Node, badge_name: String, text: String, is_bot: bool, unique: bool = false) -> Control:
	var badge := Control.new()
	badge.name = badge_name
	badge.unique_name_in_owner = unique
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(badge)
	var chip := Panel.new()
	chip.name = "Chip"
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_theme_stylebox_override("panel", _glass_style(Color(0.03, 0.075, 0.09, 0.72), Color(MINT.r, MINT.g, MINT.b, 0.28), 1, 18, 0, 0, 8, 0.35))
	chip.position = Vector2(0, 2)
	chip.size = Vector2(64, 54)
	badge.add_child(chip)
	var icon := _avatar(badge, "Avatar", 34.0, is_bot, MINT if not is_bot else Color(0.91, 0.79, 0.54))
	icon.position = Vector2(15, 0)
	var label := _label(badge, "Name", text, 12)
	label.position = Vector2(0, 38)
	label.size = Vector2(64, 18)
	label.theme_type_variation = "BoldLabel"
	label.add_theme_color_override("font_color", CREAM)
	label.clip_text = true
	badge.size = Vector2(64, 58)
	return badge


# --- setup.tscn --------------------------------------------------------------

func _build_setup() -> void:
	var root := Control.new()
	root.name = "Setup"
	root.theme = load(THEME_PATH)
	root.set_script(load("res://scripts/ui/setup.gd"))
	_full(root)

	_background(root)

	var safe := _safe_area(root)

	var margin := MarginContainer.new()
	margin.name = "PageMargin"
	margin.unique_name_in_owner = true
	_margins(margin, 28)
	safe.add_child(margin)

	var center := CenterContainer.new()
	center.name = "Center"
	margin.add_child(center)

	var content := BoxContainer.new()
	content.name = "Content"
	content.vertical = true
	content.add_theme_constant_override("separation", 40)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.unique_name_in_owner = true
	center.add_child(content)

	var header := _vbox("Header", content, 8)
	header.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var title := _label(header, "Title", "Neues Spiel", 46)
	title.unique_name_in_owner = true
	_style_title(title)
	var subtitle := _label(header, "Subtitle", "Spielerzahl, Name und Bot-Stufe", 18)
	subtitle.add_theme_color_override("font_color", Color(0.76, 0.91, 0.83, 1))

	var form_card := PanelContainer.new()
	form_card.name = "FormCard"
	form_card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	form_card.add_theme_stylebox_override("panel", _glass_style(Color(0.075, 0.145, 0.165, 0.78), Color(MINT.r, MINT.g, MINT.b, 0.3), 1, 24, 24, 22, 26, 0.45))
	content.add_child(form_card)

	var form := _vbox("Form", form_card, 14)
	form.custom_minimum_size = Vector2(340, 0)

	var name_row := _vbox("NameRow", form, 4)
	_label(name_row, "NameLabel", "Dein Name", 18, false)
	var name_edit := LineEdit.new()
	name_edit.name = "NameEdit"
	name_edit.unique_name_in_owner = true
	name_edit.text = "Spieler"
	name_edit.max_length = 16
	name_edit.custom_minimum_size = Vector2(0, 54)
	name_row.add_child(name_edit)

	var count_row := _vbox("CountRow", form, 4)
	_label(count_row, "CountLabel", "Spieler am Tisch", 18, false)
	var count_option := OptionButton.new()
	count_option.name = "CountOption"
	count_option.unique_name_in_owner = true
	count_option.custom_minimum_size = Vector2(0, 54)
	for text in ["2 Spieler (1 Bot)", "3 Spieler (2 Bots)", "4 Spieler (3 Bots)"]:
		count_option.add_item(text)
	count_row.add_child(count_option)

	var level_row := _vbox("LevelRow", form, 4)
	_label(level_row, "LevelLabel", "Bot-Schwierigkeit", 18, false)
	var level_option := OptionButton.new()
	level_option.name = "LevelOption"
	level_option.unique_name_in_owner = true
	level_option.custom_minimum_size = Vector2(0, 54)
	level_option.add_item("Einfach")
	level_row.add_child(level_option)

	var buttons := _hbox("Buttons", form, 12)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var back := _button(buttons, "BackButton", "Zurück", Vector2(124, 64))
	back.unique_name_in_owner = true
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var start := _button(buttons, "StartButton", "Spiel starten", Vector2(176, 64))
	start.unique_name_in_owner = true
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_save(root, "res://scenes/setup.tscn")


# --- round_result.tscn -------------------------------------------------------

func _build_round_result() -> void:
	var root := Control.new()
	root.name = "RoundResult"
	root.theme = load(THEME_PATH)
	root.set_script(load("res://scripts/ui/round_result.gd"))
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	_full(root)

	_background(root)

	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0, 0, 0, 0.55)
	root.add_child(dim)
	_full(dim)

	var safe := MarginContainer.new()
	safe.name = "SafeArea"
	safe.set_script(load(SAFE_AREA_SCRIPT))
	safe.add_theme_constant_override("margin_left", 12)
	safe.add_theme_constant_override("margin_top", 12)
	safe.add_theme_constant_override("margin_right", 12)
	safe.add_theme_constant_override("margin_bottom", 12)
	root.add_child(safe)
	_full(safe)

	var center := CenterContainer.new()
	center.name = "Center"
	safe.add_child(center)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	center.add_child(panel)

	var pad := MarginContainer.new()
	pad.name = "Pad"
	_margins(pad, 16)
	panel.add_child(pad)

	var box := _vbox("Box", pad, 12)
	var title := _label(box, "Title", "Runde beendet", 34)
	title.unique_name_in_owner = true
	_style_title(title)
	var info := _label(box, "Info", "", 16)
	info.add_theme_color_override("font_color", Color(0.78, 0.86, 0.84, 1))
	info.unique_name_in_owner = true
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(360, 0)

	var header := _hbox("HeaderRow", box, 12)
	var name_h := _label(header, "NameHeader", "Spieler", 16, false)
	name_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var round_h := _label(header, "RoundHeader", "Runde", 16, false)
	round_h.custom_minimum_size = Vector2(112, 0)
	round_h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var total_h := _label(header, "TotalHeader", "Gesamt", 16, false)
	total_h.custom_minimum_size = Vector2(112, 0)
	total_h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var sep := HSeparator.new()
	sep.name = "Separator"
	box.add_child(sep)

	var rows := _vbox("Rows", box, 6)
	rows.unique_name_in_owner = true
	rows.custom_minimum_size = Vector2(360, 0)

	var winner := _label(box, "Winner", "", 28)
	winner.unique_name_in_owner = true
	winner.add_theme_color_override("font_color", Color(1.0, 0.86, 0.62, 1))
	winner.visible = false
	winner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var buttons := _hbox("Buttons", box, 12)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var menu := _button(buttons, "MenuButton", "Hauptmenü", Vector2(160, 64))
	menu.unique_name_in_owner = true
	var next := _button(buttons, "NextButton", "Nächste Runde", Vector2(210, 64))
	next.unique_name_in_owner = true

	_save(root, "res://scenes/round_result.tscn")


# --- game.tscn ---------------------------------------------------------------

func _build_game() -> void:
	var root := Control.new()
	root.name = "Game"
	root.theme = load(THEME_PATH)
	root.set_script(load("res://scripts/ui/game.gd"))
	_full(root)

	_background(root)

	var safe := _safe_area(root)

	var margin := MarginContainer.new()
	margin.name = "PageMargin"
	margin.unique_name_in_owner = true
	_margins(margin, 14)
	safe.add_child(margin)

	# GameRoot ist ein freier Control: Tisch, Fokus-Ebene und HUD-Leiste setzt das
	# Script nach Seitenverhaeltnis (Tischmitte, Sitzplaetze im Kreis).
	var game_root := Control.new()
	game_root.name = "GameRoot"
	game_root.unique_name_in_owner = true
	margin.add_child(game_root)

	var board := Control.new()
	board.name = "Board"
	board.unique_name_in_owner = true
	game_root.add_child(board)

	# Felder-Rahmen (dezent, hinter den Karten) und Namensschilder
	var player_field := Panel.new()
	player_field.name = "PlayerField"
	player_field.unique_name_in_owner = true
	player_field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_field.add_theme_stylebox_override("panel", _glass_style(Color(0.03, 0.075, 0.09, 0.4), Color(MINT.r, MINT.g, MINT.b, 0.3), 1, 20, 0, 0, 16, 0.32))
	board.add_child(player_field)
	_field_badge(board, "PlayerBadge", "DU", false, true)

	for o in 3:
		var frame := Panel.new()
		frame.name = "OpponentFrame%d" % o
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_theme_stylebox_override("panel", _glass_style(Color(0.03, 0.075, 0.09, 0.4), Color(MINT.r, MINT.g, MINT.b, 0.3), 1, 20, 0, 0, 16, 0.32))
		board.add_child(frame)
		_field_badge(board, "OpponentBadge%d" % o, "BOT %d" % (o + 1), true)

	# Gegnerfelder (Sitz 1..3 -> Opponent0..2): nur das Kartenraster,
	# Drehung und Platz setzt das Script.
	for o in 3:
		var panel := GridContainer.new()
		panel.name = "Opponent%d" % o
		panel.columns = 4
		panel.add_theme_constant_override("h_separation", 4)
		panel.add_theme_constant_override("v_separation", 4)
		board.add_child(panel)
		for slot in 12:
			_card_instance(panel, "Card%d" % slot, Vector2(34, 46), false)
		if o > 0:
			panel.visible = false

	# Eigene Auslage (unten, aufrecht), ohne Beschriftung
	var play_area := _vbox("PlayerArea", board, 0)
	play_area.unique_name_in_owner = true
	var player_grid := GridContainer.new()
	player_grid.name = "PlayerGrid"
	player_grid.unique_name_in_owner = true
	player_grid.columns = 4
	player_grid.add_theme_constant_override("h_separation", 8)
	player_grid.add_theme_constant_override("v_separation", 8)
	play_area.add_child(player_grid)
	for slot in 12:
		_card_instance(player_grid, "Slot%d" % slot, Vector2(72, 100), false)

	# Stapel in der Tischmitte: Ziehstapel (Rueckseite), Ablage, ggf. gezogene Karte
	var piles := Control.new()
	piles.name = "Piles"
	piles.unique_name_in_owner = true
	board.add_child(piles)

	var stock_card := _card_instance(piles, "StockCard", Vector2(68, 94), true)
	stock_card.preview_value = 0
	stock_card.show_value(0, false)

	_card_instance(piles, "DiscardCard", Vector2(68, 94), true)

	var drawn_box := _vbox("DrawnBox", piles, 0)
	drawn_box.unique_name_in_owner = true
	drawn_box.visible = false
	_card_instance(drawn_box, "DrawnCard", Vector2(68, 94), true)

	var throw_button := _button(board, "ThrowButton", "Abwerfen", Vector2(0, 52))
	throw_button.unique_name_in_owner = true
	throw_button.visible = false
	throw_button.add_theme_font_size_override("font_size", 20)

	# Fokus-Ebene (Gegneransicht): liegt ueber dem Tisch, die HUD-Leiste bleibt sichtbar
	var focus_layer := Control.new()
	focus_layer.name = "FocusLayer"
	focus_layer.unique_name_in_owner = true
	focus_layer.visible = false
	focus_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_root.add_child(focus_layer)

	var focus_dim := ColorRect.new()
	focus_dim.name = "FocusDim"
	focus_dim.unique_name_in_owner = true
	focus_dim.color = Color(0.02, 0.05, 0.07, 1.0)
	focus_dim.modulate = Color(1, 1, 1, 0)
	focus_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_layer.add_child(focus_dim)
	_full(focus_dim)

	var focus_view := Control.new()
	focus_view.name = "FocusView"
	focus_view.unique_name_in_owner = true
	focus_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_layer.add_child(focus_view)

	var focus_bg := Panel.new()
	focus_bg.name = "FocusBg"
	focus_bg.unique_name_in_owner = true
	focus_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.06, 0.12, 0.145, 0.98), Color(0.965, 0.847, 0.604, 0.55), 2, 26, 0, 0, 30, 0.55))
	focus_view.add_child(focus_bg)
	_full(focus_bg)

	var focus_header := _hbox("FocusHeader", focus_view, 10)
	focus_header.name = "FocusHeader"
	focus_header.unique_name_in_owner = true
	focus_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var focus_name := _label(focus_header, "FocusName", "Bot", 24, false)
	focus_name.unique_name_in_owner = true
	focus_name.theme_type_variation = "BoldLabel"
	focus_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	focus_name.add_theme_color_override("font_color", CREAM)
	focus_name.clip_text = true
	var close_button := _button(focus_header, "FocusClose", "×", Vector2(48, 48))
	close_button.unique_name_in_owner = true
	close_button.add_theme_font_size_override("font_size", 28)

	var focus_grid := GridContainer.new()
	focus_grid.name = "FocusGrid"
	focus_grid.unique_name_in_owner = true
	focus_grid.columns = 4
	focus_grid.add_theme_constant_override("h_separation", 8)
	focus_grid.add_theme_constant_override("v_separation", 8)
	focus_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_view.add_child(focus_grid)
	for slot in 12:
		var card := _card_instance(focus_grid, "Card%d" % slot, Vector2(72, 100), false)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# HUD-Leiste unten: Spielerabschnitte, Runde/Zug in der Mitte, Menue rechts
	var status_bar := PanelContainer.new()
	status_bar.name = "StatusBar"
	status_bar.unique_name_in_owner = true
	game_root.add_child(status_bar)
	var bar_style := _glass_style(Color(0.04, 0.085, 0.105, 0.94), Color(MINT.r, MINT.g, MINT.b, 0.3), 1, 20, 16, 7, 20, 0.45)
	bar_style.shadow_offset = Vector2(0, -6)
	status_bar.add_theme_stylebox_override("panel", bar_style)

	var status_row := _hbox("StatusBarRow", status_bar, 10)
	status_row.name = "StatusBarRow"
	status_row.unique_name_in_owner = true
	status_row.alignment = BoxContainer.ALIGNMENT_CENTER

	var score_left := _hbox("ScoreLeft", status_row, 14)
	score_left.name = "ScoreLeft"
	score_left.unique_name_in_owner = true
	score_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_left.alignment = BoxContainer.ALIGNMENT_CENTER

	var center_info := _vbox("CenterInfo", status_row, 0)
	center_info.name = "CenterInfo"
	center_info.unique_name_in_owner = true
	center_info.alignment = BoxContainer.ALIGNMENT_CENTER
	center_info.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center_info.custom_minimum_size = Vector2(170, 0)
	var round_label := _label(center_info, "RoundLabel", "Runde 1", 12)
	round_label.unique_name_in_owner = true
	round_label.add_theme_color_override("font_color", MUTED)
	var turn_label := _label(center_info, "TurnLabel", "Dein Zug", 20)
	turn_label.unique_name_in_owner = true
	turn_label.theme_type_variation = "BoldLabel"
	turn_label.add_theme_color_override("font_color", CREAM)
	turn_label.clip_text = true

	var score_right := _hbox("ScoreRight", status_row, 14)
	score_right.name = "ScoreRight"
	score_right.unique_name_in_owner = true
	score_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_right.alignment = BoxContainer.ALIGNMENT_CENTER

	var menu_button := _button(score_right, "MenuButton", "Menü", Vector2(84, 44))
	menu_button.unique_name_in_owner = true
	menu_button.add_theme_font_size_override("font_size", 16)

	# Spielerabschnitte der HUD-Leiste (werden je Spielerzahl links/rechts verteilt)
	var seat_names := ["Du", "Bot 1", "Bot 2", "Bot 3"]
	for i in 4:
		var row := _hbox("Score%d" % i, status_row, 6)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := _avatar(row, "Avatar", 30.0, i > 0, MINT if i == 0 else Color(0.91, 0.79, 0.54))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var info := _vbox("Info", row, 0)
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		var name_label := _label(info, "Name", seat_names[i], 11, false)
		name_label.add_theme_color_override("font_color", MUTED)
		var points_label := _label(info, "Points", "0 P", 20, false)
		points_label.add_theme_color_override("font_color", CREAM)

	var timer := Timer.new()
	timer.name = "BotTimer"
	timer.one_shot = true
	timer.wait_time = 0.45
	timer.unique_name_in_owner = true
	root.add_child(timer)

	var result_scene: PackedScene = load("res://scenes/round_result.tscn")
	var result := result_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Control
	result.name = "RoundResult"
	result.unique_name_in_owner = true
	result.visible = false
	root.add_child(result)

	_save(root, "res://scenes/game.tscn")
