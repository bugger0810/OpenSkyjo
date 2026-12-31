extends Control
## Overlay fuer Rundenergebnis und Spielende. Zeigt Summen, Verdopplung und Gesamtstand.
## Wird als Szene in game.tscn instanziert und von game.gd gefuellt.

signal next_pressed
signal menu_pressed

const VALUE_WIDTH := 112.0

@onready var title_label: Label = %Title
@onready var info_label: Label = %Info
@onready var rows: VBoxContainer = %Rows
@onready var winner_label: Label = %Winner
@onready var next_button: Button = %NextButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	next_button.pressed.connect(_on_next_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)


func show_result(state: GameState) -> void:
	var result := state.round_result
	var game_over := state.phase == GameState.Phase.GAME_OVER
	title_label.text = "Spiel beendet" if game_over else "Runde %d beendet" % int(result["round_number"])

	var trigger := int(result["trigger"])
	var doubled: Array = result["doubled"]
	var info := "Auslöser: %s" % state.players[trigger].display_name
	if bool(doubled[trigger]):
		info += " (Runde %d verdoppelt auf %d)" % [int(result["raw_sums"][trigger]), int(result["round_points"][trigger])]
	info += " - Spielende ab %d Punkten" % state.config.game_end_threshold
	info_label.text = info

	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	for i in state.players.size():
		var player: PlayerState = state.players[i]
		var row := HBoxContainer.new()
		row.name = "Row%d" % i
		row.add_theme_constant_override("separation", 12)
		var name_text := player.display_name
		if player.is_bot:
			name_text += " (Bot)"
		row.add_child(_make_label(name_text, true, 20))
		var round_points := int(result["round_points"][i])
		var round_text := str(round_points)
		if bool(doubled[i]):
			round_text = "%d (x2)" % round_points
		row.add_child(_make_label(round_text, false, 20))
		row.add_child(_make_label(str(int(result["totals_after"][i])), false, 20))
		rows.add_child(row)

	if game_over:
		winner_label.visible = true
		var names: Array = []
		for winner in state.winners:
			names.append(state.players[winner].display_name)
		var human_won := state.winners.has(0) and not state.players[0].is_bot
		if names.size() > 1:
			winner_label.text = "Gleichstand: " + ", ".join(names)
		elif human_won:
			winner_label.text = "Du gewinnst!"
		elif names.size() == 1:
			winner_label.text = "%s gewinnt!" % names[0]
		else:
			winner_label.text = ""
		next_button.text = "Revanche"
	else:
		winner_label.visible = false
		next_button.text = "Nächste Runde"
	visible = true
	next_button.grab_focus()


func _make_label(text: String, expand: bool, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if expand:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		label.custom_minimum_size = Vector2(VALUE_WIDTH, 0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label


func _on_next_button_pressed() -> void:
	next_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
