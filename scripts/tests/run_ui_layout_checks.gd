extends SceneTree
## Prueft Hauptmenue, Setup, Spieltisch (inkl. HUD, Sitzordnung, Gegnerfokus)
## und Rundenergebnis bei mehreren Fenstergroessen und beim dynamischen
## Umschalten (headless, ohne Bildausgabe).
## Start: godot --headless --path . --script res://scripts/tests/run_ui_layout_checks.gd

const CASES := [
	["16:9", Vector2i(1280, 720)],
	["21:9", Vector2i(1680, 720)],
	["4:3", Vector2i(960, 720)],
	["9:16", Vector2i(720, 1280)],
	["9:20", Vector2i(720, 1600)],
	["Quadrat", Vector2i(900, 900)],
]

var _failed := 0
var _current: Control = null


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if condition:
		print("OK   ", message)
	else:
		_failed += 1
		print("FAIL ", message)


func _wait_frames(count: int) -> void:
	for i in count:
		await process_frame


func _load_scene(path: String) -> Control:
	if _current != null and is_instance_valid(_current):
		_current.queue_free()
		await _wait_frames(1)
	var node := (load(path) as PackedScene).instantiate() as Control
	root.add_child(node)
	_current = node
	await _wait_frames(3)
	return node


func _rect_inside(rect: Rect2, canvas_rect: Rect2, label: String) -> void:
	_check(canvas_rect.encloses(rect.grow(-0.5)), "%s: liegt in der Canvas (%s)" % [label, str(rect)])


## Bildschirm-Rechteck inklusive Drehung (get_global_rect ignoriert rotation).
func _transformed_rect(control: Control) -> Rect2:
	return control.get_global_transform() * Rect2(Vector2.ZERO, control.size)


func _verify_common(label: String, window_size: Vector2i, scene: Control, check_background: bool = true) -> Rect2:
	var canvas := root.get_visible_rect().size
	var expected_canvas := Responsive.canvas_size(Vector2(window_size))
	_check(canvas.is_equal_approx(expected_canvas), "%s: Canvas %s == erwartet %s" % [label, str(canvas), str(expected_canvas)])
	_check(scene.size.is_equal_approx(canvas), "%s: Szene fuellt die Canvas (%s)" % [label, str(scene.size)])
	if check_background:
		var bg := scene.get_node("Background") as ColorRect
		_check(bg.size.is_equal_approx(canvas), "%s: Hintergrund deckt die Canvas komplett (keine Balken)" % label)
	var safe := scene.find_child("SafeArea", true, false)
	_check(safe != null and safe is MarginContainer, "%s: SafeArea vorhanden" % label)
	return Rect2(Vector2.ZERO, canvas)


func _verify_main(label: String, window_size: Vector2i, scene: Control) -> void:
	var canvas_rect := _verify_common(label, window_size, scene)
	var canvas := canvas_rect.size
	var content := scene.get_node("%Content") as BoxContainer
	var title := scene.get_node("%Title") as Label
	var actions := scene.get_node("%Actions") as VBoxContainer
	var header := scene.find_child("Header", true, false) as VBoxContainer
	var button := scene.get_node("%StartButton") as Button
	var quit_button := scene.get_node("%QuitButton") as Button
	var page_margin := scene.get_node("%PageMargin") as MarginContainer
	var portrait := Responsive.is_portrait(canvas)

	_check(content.vertical == portrait, "%s: Menue %s nach Seitenverhaeltnis" % [label, "hochkant" if portrait else "quer"])
	_check(title.get_theme_font_size("font_size") == Responsive.title_font_size(canvas), "%s: Titelschriftgroesse %d" % [label, title.get_theme_font_size("font_size")])
	_check(page_margin.get_theme_constant("margin_left") >= 20, "%s: Seitenabstand links (%d)" % [label, page_margin.get_theme_constant("margin_left")])
	_check(button.size.x >= 64.0 and button.size.y >= 64.0, "%s: Startknopf %s ist gross genug fuer Touch" % [label, str(button.size)])
	_check(quit_button.size.y >= 64.0, "%s: Beenden-Knopf %s ist gross genug fuer Touch" % [label, str(quit_button.size)])

	var header_rect := header.get_global_rect()
	var actions_rect := actions.get_global_rect()
	_rect_inside(header_rect, canvas_rect, label + " Header")
	_rect_inside(actions_rect, canvas_rect, label + " Actions")
	_check(not header_rect.grow(-1.0).intersects(actions_rect.grow(-1.0)), "%s: Header und Actions ueberlappen nicht" % label)
	if portrait:
		_check(header_rect.end.y <= actions_rect.position.y + 0.5, "%s: hochkant untereinander" % label)
	else:
		_check(header_rect.end.x <= actions_rect.position.x + 0.5, "%s: quer nebeneinander" % label)


func _verify_setup(label: String, window_size: Vector2i, scene: Control) -> void:
	var canvas_rect := _verify_common(label, window_size, scene)
	var canvas := canvas_rect.size
	var content := scene.get_node("%Content") as BoxContainer
	var title := scene.get_node("%Title") as Label
	var form := scene.find_child("Form", true, false) as Control
	var start_button := scene.get_node("%StartButton") as Button
	var back_button := scene.get_node("%BackButton") as Button
	var name_edit := scene.get_node("%NameEdit") as LineEdit
	var count_option := scene.get_node("%CountOption") as OptionButton
	var level_option := scene.get_node("%LevelOption") as OptionButton
	var portrait := Responsive.is_portrait(canvas)

	_check(content.vertical == portrait, "%s: Setup %s nach Seitenverhaeltnis" % [label, "hochkant" if portrait else "quer"])
	_check(title.get_theme_font_size("font_size") == Responsive.heading_font_size(canvas), "%s: Ueberschriftgroesse %d" % [label, title.get_theme_font_size("font_size")])
	_check(start_button.size.y >= 64.0 and back_button.size.y >= 64.0, "%s: Knoepfe %s / %s gross genug" % [label, str(start_button.size), str(back_button.size)])
	_check(name_edit.size.y >= 48.0, "%s: Namensfeld %s hoch genug" % [label, str(name_edit.size)])
	_check(count_option.size.y >= 48.0 and level_option.size.y >= 48.0, "%s: Auswahlfelder hoch genug" % label)
	_check(name_edit.get_global_rect().size.x >= 200.0, "%s: Namensfeld breit genug (%d)" % [label, int(name_edit.size.x)])
	_rect_inside(form.get_global_rect(), canvas_rect, label + " Form")
	_rect_inside(start_button.get_global_rect(), canvas_rect, label + " StartButton")
	_rect_inside(back_button.get_global_rect(), canvas_rect, label + " BackButton")
	var header := scene.find_child("Header", true, false) as Control
	var header_rect := header.get_global_rect()
	var form_rect := form.get_global_rect()
	_check(not header_rect.grow(-1.0).intersects(form_rect.grow(-1.0)), "%s: Header und Form ueberlappen nicht" % label)
	if portrait:
		_check(header_rect.end.y <= form_rect.position.y + 0.5, "%s: hochkant untereinander" % label)
	else:
		_check(header_rect.end.x <= form_rect.position.x + 0.5, "%s: quer nebeneinander" % label)


func _visible_opponents(board: Control) -> Array:
	var list: Array = []
	for o in 3:
		var panel := board.get_node("Opponent%d" % o) as Control
		if panel.visible:
			list.append(panel)
	return list


func _blocks_overlap(blocks: Array) -> bool:
	for i in blocks.size():
		for j in range(i + 1, blocks.size()):
			if (blocks[i] as Rect2).grow(-1.0).intersects((blocks[j] as Rect2).grow(-1.0)):
				return true
	return false


## Prueft den Gegnerfokus fuer den oberen Gegner (Opponent 1 bei 4 Spielern).
func _check_focus(game: Control, label: String, canvas_rect: Rect2, status_bar: Control) -> void:
	var frame := game._opponent_frames[1] as Control
	var opp_grid := game._opponent_panels[1] as Control
	var focus_layer := game.get_node("%FocusLayer") as Control
	var focus_view := game.get_node("%FocusView") as Control
	var focus_close := game.get_node("%FocusClose") as Control
	var tap_point := _transformed_rect(frame).get_center()
	game._open_focus_at(tap_point)
	await create_timer(0.5).timeout
	_check(game._focus_state == game.FOCUS_STATE_OPEN, "%s Fokus: offen nach Animation" % label)
	_check(focus_layer.visible, "%s Fokus: Ebene sichtbar" % label)
	_check(absf(focus_view.rotation) < 0.01 and focus_view.scale.is_equal_approx(Vector2.ONE), "%s Fokus: aufrecht und volle Groesse" % label)
	var view_rect := focus_view.get_global_rect()
	_rect_inside(view_rect, canvas_rect, label + " Fokus-Ansicht")
	_check(view_rect.end.y <= status_bar.get_global_rect().position.y + 1.0, "%s Fokus: ueber der HUD-Leiste" % label)
	_check(not opp_grid.visible, "%s Fokus: Originalfeld waehrend Fokus ausgeblendet" % label)
	var state: GameState = game.state
	var player: PlayerState = state.players[2]
	var cards_ok := true
	var readonly := true
	var focus_cards: Array = game._focus_cards
	for slot in focus_cards.size():
		var view := focus_cards[slot] as CardView
		var col := slot % 4
		var row := slot / 4
		if player.has_card(col, row):
			var card: Card = player.card_at(col, row)
			if not view.visible or view.is_face_up != card.face_up or view.current_value != card.value:
				cards_ok = false
		elif view.visible:
			cards_ok = false
		if view.is_playable:
			readonly = false
	_check(cards_ok, "%s Fokus: Karten entsprechen dem oeffentlichen Stand" % label)
	_check(readonly, "%s Fokus: Karten sind nicht bedienbar" % label)
	# Schliessen ueber den X-Knopf (simulierter Klick)
	var close_point := focus_close.get_global_rect().get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = close_point
	game._handle_focus_input(press)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = close_point
	game._handle_focus_input(release)
	await create_timer(0.45).timeout
	_check(game._focus_state == game.FOCUS_STATE_NONE and not focus_layer.visible, "%s Fokus: ueber X geschlossen" % label)
	_check(opp_grid.visible, "%s Fokus: Originalfeld wieder sichtbar" % label)


func _verify_game(label: String, window_size: Vector2i, scene: Control) -> void:
	var canvas_rect := _verify_common(label, window_size, scene)
	var canvas := canvas_rect.size
	var game = scene
	var board := scene.get_node("%Board") as Control
	var piles := scene.get_node("%Piles") as Control
	var player_area := scene.get_node("%PlayerArea") as Control
	var player_field := scene.get_node("%PlayerField") as Control
	var player_badge := scene.get_node("%PlayerBadge") as Control
	var player_grid := scene.get_node("%PlayerGrid") as GridContainer
	var stock := scene.get_node("%StockCard") as CardView
	var discard := scene.get_node("%DiscardCard") as CardView
	var drawn_box := scene.get_node("%DrawnBox") as Control
	var throw_button := scene.get_node("%ThrowButton") as Button
	var status_bar := scene.get_node("%StatusBar") as Control
	var center_info := scene.get_node("%CenterInfo") as Control
	var round_label := scene.get_node("%RoundLabel") as Label
	var turn_label := scene.get_node("%TurnLabel") as Label
	var score_left := scene.get_node("%ScoreLeft") as Control
	var score_right := scene.get_node("%ScoreRight") as Control

	_rect_inside(board.get_global_rect(), canvas_rect, label + " Board")
	_rect_inside(status_bar.get_global_rect(), canvas_rect, label + " StatusBar")
	var board_rect := board.get_global_rect()
	var bar_rect := status_bar.get_global_rect()
	_check(board_rect.end.y <= bar_rect.position.y + 1.0, "%s: HUD-Leiste unter dem Tisch" % label)
	_check(bar_rect.end.y >= canvas_rect.end.y - 24.0, "%s: HUD-Leiste am unteren Rand" % label)
	_rect_inside(center_info.get_global_rect(), canvas_rect, label + " CenterInfo")
	_check(absf(center_info.get_global_rect().get_center().x - bar_rect.get_center().x) <= 1.5, "%s: Runde/Zug mittig in der Leiste" % label)
	_rect_inside(round_label.get_global_rect(), canvas_rect, label + " RoundLabel")
	_rect_inside(turn_label.get_global_rect(), canvas_rect, label + " TurnLabel")
	_check(round_label.text.begins_with("Runde") and turn_label.text != "", "%s: Runde und Zug haben Text" % label)

	# 4 Spieler: links Du + Bot 1, rechts Bot 2 + Bot 3 (jeweils mit Avatar/Name/Punkten)
	var state: GameState = game.state
	var left_rows: Array = []
	for child in score_left.get_children():
		if child.name.begins_with("Score") and (child as Control).visible:
			left_rows.append(child)
	var right_rows: Array = []
	for child in score_right.get_children():
		if child.name.begins_with("Score") and (child as Control).visible:
			right_rows.append(child)
	_check(left_rows.size() == 2 and right_rows.size() == 2, "%s: je 2 Spielerabschnitte links/rechts (%d/%d)" % [label, left_rows.size(), right_rows.size()])
	var bar_ok := true
	for i in 4:
		var row := game._score_rows[i] as Control
		if not row.visible or not status_bar.get_global_rect().encloses(row.get_global_rect().grow(-0.5)):
			bar_ok = false
			continue
		var name_text := (row.get_node("Info/Name") as Label).text
		var points_text := (row.get_node("Info/Points") as Label).text
		if name_text != state.players[i].display_name.to_upper() or points_text != "%d P" % state.players[i].total_score:
			bar_ok = false
	_check(bar_ok, "%s: 4 Abschnitte in der Leiste, Namen und Punkte stimmen" % label)

	# Ziehstapel zeigt die Rueckseite, Ablage die offene Karte.
	_check(stock is CardView and not stock.is_face_up, "%s: Ziehstapel zeigt die Rueckseite" % label)
	_check(discard.is_face_up, "%s: Ablage zeigt die offene Karte" % label)
	_check(stock.size.x >= 44.0 and stock.size.y > stock.size.x, "%s: Stapelkarte hochkant %s" % [label, str(stock.size)])

	var piles_rect := piles.get_global_rect()
	_rect_inside(piles_rect, canvas_rect, label + " Piles")
	var stock_rect := stock.get_global_rect()
	var discard_rect := discard.get_global_rect()
	_check(absf(piles_rect.get_center().x - board_rect.get_center().x) <= 1.0, "%s: Stapel horizontal in der Tischmitte" % label)
	_check(absf(stock_rect.get_center().y - discard_rect.get_center().y) <= 1.0, "%s: beide Stapel auf gleicher Hoehe" % label)
	_check(stock_rect.end.x <= discard_rect.position.x + 0.5, "%s: Ziehstapel links, Ablage rechts" % label)
	_check(not drawn_box.visible and not throw_button.visible, "%s: ohne gezogene Karte nur zwei Stapel sichtbar" % label)

	# Eigene Auslage: unten mittig, mit Rahmen und Namensschild links.
	var player_rect := player_area.get_global_rect()
	var field_rect := player_field.get_global_rect()
	_rect_inside(player_rect, canvas_rect, label + " PlayerArea")
	_rect_inside(field_rect, canvas_rect, label + " PlayerField")
	_check(field_rect.grow(1.0).encloses(player_rect), "%s: Rahmen umschliesst die eigene Auslage" % label)
	var badge_rect := player_badge.get_global_rect()
	_rect_inside(badge_rect, canvas_rect, label + " PlayerBadge")
	_check(player_badge.rotation == 0.0 and badge_rect.end.x <= field_rect.position.x + 0.5, "%s: Namensschild aufrecht links neben dem eigenen Feld" % label)
	_check(player_rect.position.y > piles_rect.end.y, "%s: eigene Auslage unterhalb der Stapel" % label)
	_check(absf(field_rect.get_center().x - board_rect.get_center().x) <= BADGE_CENTER_TOLERANCE, "%s: eigene Auslage mittig (mit Schild)" % label)
	var visible_cards := 0
	var cards_inside := true
	var cards_ok := true
	for child in player_grid.get_children():
		var card := child as Control
		if not card.visible:
			continue
		visible_cards += 1
		if not canvas_rect.encloses(card.get_global_rect().grow(-0.5)) or not field_rect.encloses(card.get_global_rect().grow(-0.5)):
			cards_inside = false
		if card.size.x < 44.0 or card.size.y < 44.0 or card.size.y <= card.size.x:
			cards_ok = false
	_check(visible_cards == 12, "%s: 12 eigene Karten sichtbar (%d)" % [label, visible_cards])
	_check(cards_inside, "%s: alle eigenen Karten liegen im Rahmen und in der Canvas" % label)
	_check(cards_ok, "%s: alle eigenen Karten sind hochkant und gross genug" % label)

	# 4 Spieler: 3 Gegner im Kreis (links +90, oben 180, rechts -90), Rahmen + Schilder.
	var opponents := _visible_opponents(board)
	_check(opponents.size() == 3, "%s: 3 Gegner sichtbar (%d)" % [label, opponents.size()])
	var expected_dirs := ["left", "top", "right"]
	var expected_rot := {"left": PI * 0.5, "top": PI, "right": -PI * 0.5}
	var piles_center := piles_rect.get_center()
	var blocks: Array = [piles_rect, field_rect, badge_rect]
	var opp_ok := true
	for i in mini(opponents.size(), expected_dirs.size()):
		var panel := opponents[i] as Control
		var frame := game._opponent_frames[i] as Control
		var badge := game._opponent_badges[i] as Control
		if not frame.visible or not badge.visible:
			opp_ok = false
		var rect := _transformed_rect(panel)
		var frame_rect := _transformed_rect(frame)
		var frame_ok := frame_rect.grow(1.0).encloses(rect)
		if not canvas_rect.encloses(rect.grow(-0.5)) or not canvas_rect.encloses(frame_rect.grow(-0.5)) or not frame_ok:
			opp_ok = false
		if absf(angle_difference(frame.rotation, float(expected_rot[expected_dirs[i]]))) > 0.01:
			opp_ok = false
		var badge_rect_i := badge.get_global_rect()
		if badge.rotation != 0.0 or not canvas_rect.encloses(badge_rect_i.grow(-0.5)) or field_rect.grow(-1.0).intersects(badge_rect_i.grow(-1.0)):
			opp_ok = false
		blocks.append(frame_rect)
		blocks.append(badge_rect_i)
		var dir: String = expected_dirs[i]
		var center := rect.get_center()
		_check(absf(angle_difference(panel.rotation, float(expected_rot[dir]))) < 0.01, "%s: Gegner %d (%s) gedreht" % [label, i + 1, dir])
		if dir == "top":
			_check(absf(center.x - board_rect.get_center().x) <= 1.5 and center.y < board_rect.get_center().y, "%s: Gegner oben mittig" % label)
		elif dir == "left":
			_check(center.x < piles_center.x and absf(center.y - piles_center.y) <= 1.5, "%s: Gegner links auf Stapelhoehe" % label)
		else:
			_check(center.x > piles_center.x and absf(center.y - piles_center.y) <= 1.5, "%s: Gegner rechts auf Stapelhoehe" % label)
	_check(opp_ok, "%s: Gegnerfelder mit Rahmen und aufrechten Schildern in der Canvas" % label)
	_check(not _blocks_overlap(blocks), "%s: Stapel, eigene Auslage, Schilder und Gegner ueberlappen nicht" % label)

	# Mit gezogener Karte: dritter Slot und Abwerfen-Knopf bleiben im Rahmen.
	drawn_box.visible = true
	throw_button.visible = true
	game._apply_layout()
	var throw_rect := throw_button.get_global_rect()
	var drawn_rect := _transformed_rect(drawn_box)
	_rect_inside(throw_rect, canvas_rect, label + " ThrowButton")
	_rect_inside(drawn_rect, canvas_rect, label + " DrawnBox")
	var rects_with_throw: Array = [piles_rect, field_rect, badge_rect, throw_rect]
	for panel in opponents:
		rects_with_throw.append(_transformed_rect(game._opponent_frames[opponents.find(panel)] as Control))
	_check(not _blocks_overlap(rects_with_throw), "%s: Abwerfen-Knopf ueberlappt nichts" % label)
	_check(absf(piles.get_global_rect().get_center().x - board_rect.get_center().x) <= 1.0, "%s: Stapel auch mit gezogener Karte zentriert" % label)
	drawn_box.visible = false
	throw_button.visible = false
	game._apply_layout()

	await _check_focus(game, label, canvas_rect, status_bar)


const BADGE_CENTER_TOLERANCE := 40.0


func _verify_round_result(label: String, window_size: Vector2i, scene: Control, expected_rows: int) -> void:
	var canvas_rect := _verify_common(label, window_size, scene, false)
	var dim := scene.get_node("Dim") as ColorRect
	_check(dim.size.is_equal_approx(canvas_rect.size), "%s: Abdunkelung deckt die Canvas" % label)
	var panel := scene.find_child("Panel", true, false) as Control
	_rect_inside(panel.get_global_rect(), canvas_rect, label + " Panel")
	var rows := scene.get_node("%Rows") as VBoxContainer
	_check(rows.get_child_count() == expected_rows, "%s: %d Ergebniszeilen (%d)" % [label, expected_rows, rows.get_child_count()])
	var next_button := scene.get_node("%NextButton") as Button
	var menu_button := scene.get_node("%MenuButton") as Button
	_check(next_button.size.y >= 64.0 and menu_button.size.y >= 64.0, "%s: Ergebnis-Knoepfe gross genug" % label)
	_rect_inside(next_button.get_global_rect(), canvas_rect, label + " NextButton")
	_rect_inside(menu_button.get_global_rect(), canvas_rect, label + " MenuButton")


## Laesst Bots eine Partie bis ROUND_END oder GAME_OVER spielen.
func _play_with_bots(until_game_over: bool) -> GameState:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var engine := RulesEngine.new(RuleConfig.new(), rng)
	engine.start_game([{"name": "Du", "is_bot": false}, {"name": "Bot 1", "is_bot": true}])
	var bot := SimpleBot.new()
	var state := engine.state
	var guard := 0
	while guard < 100000:
		guard += 1
		if until_game_over:
			if state.phase == GameState.Phase.GAME_OVER:
				break
		elif state.phase == GameState.Phase.ROUND_END:
			break
		if state.phase == GameState.Phase.ROUND_END:
			engine.start_next_round()
		elif state.phase == GameState.Phase.SETUP:
			for i in state.players.size():
				if state.reveal_counts[i] < state.config.reveal_at_start:
					var pos: Array = bot.choose_start_card(engine, i, rng)
					engine.reveal_start_card(i, pos[0], pos[1])
		else:
			bot.take_turn(engine, rng)
	return state


func _check_setup_player_infos(setup: Control) -> void:
	var name_edit := setup.get_node("%NameEdit") as LineEdit
	var count_option := setup.get_node("%CountOption") as OptionButton
	name_edit.text = "Ada"
	count_option.selected = 2
	var infos: Array = setup.build_player_infos()
	_check(infos.size() == 4, "Setup: 4 Spieler bei Auswahl 2 (%d)" % infos.size())
	_check(infos[0]["name"] == "Ada" and infos[0]["is_bot"] == false, "Setup: Sitz 0 ist der Mensch")
	_check(infos[1]["is_bot"] and infos[2]["is_bot"] and infos[3]["is_bot"], "Setup: Sitze 1-3 sind Bots")
	name_edit.text = "   "
	_check(setup.build_player_infos()[0]["name"] == "Spieler", "Setup: leerer Name faellt auf 'Spieler' zurueck")


## Sitzordnung bei 2 und 3 Spielern in Quer und Hochkant.
func _check_seating(player_count: int, expected: Array) -> void:
	var infos: Array = [{"name": "Du", "is_bot": false}]
	for i in range(1, player_count):
		infos.append({"name": "Bot %d" % i, "is_bot": true})
	GameSession.start_new_game(infos, "easy")
	var scene := await _load_scene("res://scenes/game.tscn")
	for case in [["16:9", Vector2i(1280, 720)], ["9:16", Vector2i(720, 1280)]]:
		root.size = case[1]
		await _wait_frames(4)
		var label := "%d Spieler %s" % [player_count, case[0]]
		# 1vs1 quer: auf breiten Flaechen sitzt der Gegner gross rechts,
		# hochkant bleibt er gegenueber oben.
		var dirs: Array = expected
		if player_count == 2 and case[0] == "16:9":
			dirs = ["right"]
		var canvas_rect := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var board := scene.get_node("%Board") as Control
		var board_rect := board.get_global_rect()
		var piles := scene.get_node("%Piles") as Control
		var piles_center := piles.get_global_rect().get_center()
		var status_bar := scene.get_node("%StatusBar") as Control
		var center_info := scene.get_node("%CenterInfo") as Control
		var opponents := _visible_opponents(board)
		_rect_inside(status_bar.get_global_rect(), canvas_rect, label + " StatusBar")
		Check_left_right_rows(scene, player_count, label)
		_check(absf(center_info.get_global_rect().get_center().x - status_bar.get_global_rect().get_center().x) <= 1.5, "%s: Runde/Zug mittig in der Leiste" % label)
		_check(opponents.size() == expected.size(), "%s: %d Gegner sichtbar (%d)" % [label, expected.size(), opponents.size()])
		if player_count == 2:
			var own_card := (scene.get_node("%PlayerGrid") as GridContainer).get_child(0) as Control
			var opp_card := (opponents[0] as GridContainer).get_child(0) as Control
			_check(own_card.custom_minimum_size.is_equal_approx(opp_card.custom_minimum_size), "%s: 1vs1 beide Felder gleich grosse Karten (%s / %s)" % [label, str(own_card.custom_minimum_size), str(opp_card.custom_minimum_size)])
			if case[0] == "16:9":
				_check(own_card.custom_minimum_size.x >= 90.0, "%s: 1vs1 quer grosse Karten (%s)" % [label, str(own_card.custom_minimum_size)])
		var side_centers: Array = []
		for i in mini(opponents.size(), expected.size()):
			var panel := opponents[i] as Control
			var frame := scene._opponent_frames[i] as Control
			var badge := scene._opponent_badges[i] as Control
			var rect := _transformed_rect(panel)
			var frame_rect := _transformed_rect(frame)
			var center := rect.get_center()
			var dir: String = dirs[i]
			var angle := {"top": PI, "left": PI * 0.5, "right": -PI * 0.5}
			_rect_inside(rect, canvas_rect, "%s Gegner %d" % [label, i + 1])
			_rect_inside(frame_rect, canvas_rect, "%s Gegner %d Rahmen" % [label, i + 1])
			_rect_inside(badge.get_global_rect(), canvas_rect, "%s Gegner %d Schild" % [label, i + 1])
			_check(badge.rotation == 0.0, "%s: Gegner %d Schild aufrecht" % [label, i + 1])
			_check(absf(angle_difference(panel.rotation, float(angle[dir]))) < 0.01, "%s: Gegner %d (%s) gedreht" % [label, i + 1, dir])
			if dir == "top":
				_check(absf(center.x - board_rect.get_center().x) <= 1.5 and center.y < board_rect.get_center().y, "%s: Gegner gegenueber oben mittig" % label)
			elif dir == "left":
				side_centers.append(center)
				_check(center.x < piles_center.x, "%s: Gegner links" % label)
			else:
				side_centers.append(center)
				_check(center.x > piles_center.x, "%s: Gegner rechts" % label)
		if side_centers.size() == 2:
			_check(absf((side_centers[0] as Vector2).y - (side_centers[1] as Vector2).y) <= 1.5, "%s: seitliche Gegner auf gleicher Hoehe" % label)
		_check(absf(piles.get_global_rect().get_center().x - board_rect.get_center().x) <= 1.0, "%s: Stapel in der Tischmitte" % label)


func Check_left_right_rows(scene: Control, player_count: int, label: String) -> void:
	var left_rows := 0
	var right_rows := 0
	for i in player_count:
		var row := scene._score_rows[i] as Control
		if not row.visible:
			continue
		if row.get_parent() == scene.get_node("%ScoreLeft"):
			left_rows += 1
		elif row.get_parent() == scene.get_node("%ScoreRight"):
			right_rows += 1
	var expect_left := 1 if player_count <= 2 else 2
	_check(left_rows == expect_left and right_rows == player_count - expect_left, "%s: HUD-Abschnitte links/rechts (%d/%d)" % [label, left_rows, right_rows])


func _run() -> void:
	# 1) Hauptmenue
	var scene := await _load_scene("res://scenes/main.tscn")
	for case in CASES:
		root.size = case[1]
		await _wait_frames(4)
		_verify_main(case[0], case[1], scene)

	# 2) Setup
	scene = await _load_scene("res://scenes/setup.tscn")
	for case in CASES:
		root.size = case[1]
		await _wait_frames(4)
		_verify_setup(case[0], case[1], scene)
	_check_setup_player_infos(scene)

	# 3) Spieltisch (Partie mit 3 Bots starten)
	GameSession.start_new_game([
		{"name": "Du", "is_bot": false},
		{"name": "Bot 1", "is_bot": true},
		{"name": "Bot 2", "is_bot": true},
		{"name": "Bot 3", "is_bot": true},
	], "easy")
	scene = await _load_scene("res://scenes/game.tscn")
	for case in CASES:
		root.size = case[1]
		await _wait_frames(5)
		await _verify_game(case[0], case[1], scene)

	# 3b) Sitzordnung: 2 Spieler gegenueber, 3 Spieler links/rechts
	await _check_seating(2, ["top"])
	await _check_seating(3, ["left", "right"])

	# 4) Rundenergebnis und Spielende
	var round_state := _play_with_bots(false)
	_check(round_state.phase == GameState.Phase.ROUND_END, "Bots beenden eine Runde")
	scene = await _load_scene("res://scenes/round_result.tscn")
	scene.show_result(round_state)
	for case in CASES:
		root.size = case[1]
		await _wait_frames(4)
		_verify_round_result(case[0], case[1], scene, 2)
		_check((scene.get_node("%NextButton") as Button).text == "Nächste Runde", "%s: Knopf heisst 'Nächste Runde'" % case[0])
		_check(not (scene.get_node("%Winner") as Label).visible, "%s: kein Gewinnertext nach normaler Runde" % case[0])

	var final_state := _play_with_bots(true)
	_check(final_state.phase == GameState.Phase.GAME_OVER, "Bots beenden eine ganze Partie")
	scene = await _load_scene("res://scenes/round_result.tscn")
	scene.show_result(final_state)
	for case in CASES:
		root.size = case[1]
		await _wait_frames(4)
		_verify_round_result(case[0], case[1], scene, 2)
		_check((scene.get_node("%Title") as Label).text == "Spiel beendet", "%s: Titel 'Spiel beendet'" % case[0])
		_check((scene.get_node("%Winner") as Label).visible and (scene.get_node("%Winner") as Label).text != "", "%s: Gewinnertext sichtbar" % case[0])
		_check((scene.get_node("%NextButton") as Button).text == "Revanche", "%s: Knopf heisst 'Revanche'" % case[0])

	print("UI-Layout-Checks: fehlgeschlagen = ", _failed)
	quit(1 if _failed > 0 else 0)
