extends SceneTree
## Ablauf-Check des Spieltischs (headless): Startkarten aufdecken, menschliche
## Zuege ueber die UI-Handler, Bot-Zuege, Rundenergebnis, naechste Runde,
## Spielende und Revanche.
## Start: godot --headless --path . --script res://scripts/tests/run_ui_flow_checks.gd

var _failed := 0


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


func _hidden_view(game: Control) -> CardView:
	var state: GameState = game.state
	var me: PlayerState = state.players[0]
	for col in game._player_cards.size():
		for row in (game._player_cards[col] as Array).size():
			var view := game._player_cards[col][row] as CardView
			if me.has_card(col, row) and view.visible and view.is_playable and not me.card_at(col, row).face_up:
				return view
	return null


func _worst_visible_view(game: Control) -> CardView:
	var state: GameState = game.state
	var me: PlayerState = state.players[0]
	var best: CardView = null
	var best_value := -2147483648
	for col in game._player_cards.size():
		for row in (game._player_cards[col] as Array).size():
			var view := game._player_cards[col][row] as CardView
			if me.has_card(col, row) and view.visible and view.is_playable:
				var card: Card = me.card_at(col, row)
				if card.face_up and card.value > best_value:
					best_value = card.value
					best = view
	return best


## Ein einfacher menschlicher Zug ueber die UI-Handler (keine Tastatur/Maus noetig).
func _human_step(game: Control) -> bool:
	var state: GameState = game.state
	if state.phase == GameState.Phase.SETUP:
		if game._human_must_reveal():
			var view := _hidden_view(game)
			if view != null:
				game._on_player_card_clicked(view)
				return true
		return false
	if not (state.is_active_turn() and state.current_player == 0):
		return false
	var kind := str(state.pending.get("type", ""))
	match kind:
		"":
			if game.stock_card.is_playable:
				game._on_stock_pressed()
				return true
			game._on_discard_clicked(game.discard_card)
			return true
		"drawn":
			if game.throw_button.visible and not game.throw_button.disabled:
				var hidden := _hidden_view(game)
				if hidden != null:
					game._on_throw_pressed()
					return true
			var swap_view := _worst_visible_view(game)
			if swap_view != null:
				game._on_player_card_clicked(swap_view)
				return true
		"discard_taken":
			var target := _worst_visible_view(game)
			if target != null:
				game._on_player_card_clicked(target)
				return true
		"reveal":
			var hidden_view := _hidden_view(game)
			if hidden_view != null:
				game._on_player_card_clicked(hidden_view)
				return true
	return false


func _run() -> void:
	root.size = Vector2i(1280, 720)
	# Deterministische Partie mit festem Seed ueber die GameSession.
	var setup_rng := RandomNumberGenerator.new()
	setup_rng.seed = 4242
	GameSession.player_infos = [{"name": "Du", "is_bot": false}, {"name": "Bot 1", "is_bot": true}]
	GameSession.bot_level = "easy"
	GameSession.engine = RulesEngine.new(RuleConfig.new(), setup_rng)
	GameSession.engine.start_game(GameSession.player_infos)
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Control
	root.add_child(game)
	game.bot_delay = 0.004
	await _wait_frames(4)

	var state: GameState = game.state
	_check(state.phase == GameState.Phase.SETUP, "Start: Phase SETUP")
	_check(game.turn_label.text == "Karten aufdecken", "Start: Zuganzeige zum Aufdecken")
	_check(not game.stock_card.is_playable, "Start: Ziehen im Setup gesperrt")
	_check(not game.stock_card.is_face_up, "Start: Ziehstapel zeigt die Rueckseite")
	_check(game.round_label.text == "Runde 1", "Start: Rundenhinweis")

	# Zwei Startkarten des Menschen aufdecken, Bots decken per Timer auf.
	_human_step(game)
	await _wait_frames(1)
	_human_step(game)
	await _wait_frames(1)
	await _wait_for_phase(game, GameState.Phase.TURN, 5.0)
	state = game.state
	_check(state.phase == GameState.Phase.TURN or state.phase == GameState.Phase.LAST_TURN, "Nach dem Aufdecken beginnt der Zug (Phase %d)" % state.phase)
	_check(state.players[0].face_up_count() >= 2, "Mensch hat zwei Startkarten offen")

	# Drag and Drop: Ablagekarte auf eine eigene Karte ziehen (nehmen + tauschen).
	var drag_guard := 0
	while not (state.is_active_turn() and state.current_player == 0 and state.pending.is_empty()) and drag_guard < 400:
		drag_guard += 1
		_human_step(game)
		await process_frame
		state = game.state
	if state.is_active_turn() and state.current_player == 0 and state.pending.is_empty() and state.discard.size() > 0:
		var own_view: CardView = null
		for col in game._player_cards.size():
			for row in (game._player_cards[col] as Array).size():
				var candidate := game._player_cards[col][row] as CardView
				if own_view == null and candidate.visible and not candidate.is_empty:
					own_view = candidate
		var slot_center := own_view.get_global_rect().get_center()
		game._begin_drag(game.discard_card)
		_check(game._dragging and game._drag_ghost != null, "Drag: Geist wird beim Ziehen erzeugt")
		game._update_drag(slot_center)
		_check(game._hover_view == own_view and own_view.is_selected, "Drag: Zielkarte wird hervorgehoben")
		game._end_drag(slot_center)
		_check(game._drag_ghost == null and not game._dragging and not own_view.is_selected, "Drag: Ziehen wird sauber beendet")
		state = game.state
		_check((state.is_active_turn() and state.current_player != 0) or not state.is_active_turn(), "Drag: Zug nach dem Tauschen beendet (Spieler %d)" % state.current_player)
		await _wait_frames(2)
	else:
		_check(false, "Drag: menschlicher Zug mit Ablagekarte nicht erreicht")

	# Erste Runde bis zum Rundenergebnis durchspielen.
	var guard := 0
	while guard < 60000 and not game.round_result.visible:
		guard += 1
		_human_step(game)
		await process_frame
	_check(game.round_result.visible, "Rundenergebnis erscheint (Schritte: %d)" % guard)
	_check(game.state.phase == GameState.Phase.ROUND_END or game.state.phase == GameState.Phase.GAME_OVER, "Phase nach der Runde ist ROUND_END oder GAME_OVER (%d)" % game.state.phase)
	var rows := (game.round_result.get_node("%Rows") as VBoxContainer).get_child_count()
	_check(rows == 2, "Ergebnis zeigt 2 Zeilen (%d)" % rows)
	var title := (game.round_result.get_node("%Title") as Label).text
	if game.state.phase == GameState.Phase.GAME_OVER:
		_check(title == "Spiel beendet", "Ergebnis-Titel 'Spiel beendet' (%s)" % title)
	else:
		_check(title.begins_with("Runde") and title.ends_with("beendet"), "Ergebnis-Titel nennt die Runde (%s)" % title)
		# Naechste Runde ueber den Knopf starten.
		(game.round_result.get_node("%NextButton") as Button).pressed.emit()
		await _wait_frames(3)
		_check(game.state.phase == GameState.Phase.SETUP, "Naechste Runde beginnt mit SETUP")
		_check(game.state.round_number == 2, "Rundennummer 2")
		_check(not game.round_result.visible, "Ergebnis-Overlay ist geschlossen")

	# Ganze Partie bis GAME_OVER durchspielen (Runden automatisch weiter).
	guard = 0
	while guard < 120000:
		guard += 1
		if game.state.phase == GameState.Phase.GAME_OVER and game.round_result.visible:
			break
		if game.round_result.visible:
			(game.round_result.get_node("%NextButton") as Button).pressed.emit()
			await _wait_frames(2)
			continue
		_human_step(game)
		await process_frame
	_check(game.round_result.visible and game.state.phase == GameState.Phase.GAME_OVER, "Partie endet mit GAME_OVER (Schritte: %d)" % guard)
	title = (game.round_result.get_node("%Title") as Label).text
	_check(title == "Spiel beendet", "Titel 'Spiel beendet' (%s)" % title)
	var winner_label := game.round_result.get_node("%Winner") as Label
	_check(winner_label.visible and winner_label.text != "", "Gewinner wird genannt (%s)" % winner_label.text)
	var next_button := game.round_result.get_node("%NextButton") as Button
	_check(next_button.text == "Revanche", "Knopf heisst 'Revanche'")
	_check(game.state.round_history.size() >= 1, "mindestens eine Runde gespielt (%d)" % game.state.round_history.size())

	# Revanche: neue Partie mit denselben Spielern.
	var final_totals: Array = [game.state.players[0].total_score, game.state.players[1].total_score]
	next_button.pressed.emit()
	await _wait_frames(3)
	_check(not game.round_result.visible, "Revanche: Overlay geschlossen")
	_check(game.state.phase == GameState.Phase.SETUP and game.state.round_number == 1, "Revanche: neue Partie in Runde 1 / SETUP")
	_check(game.state.players[0].total_score == 0 and game.state.players[1].total_score == 0, "Revanche: Punkte zurueckgesetzt (vorher %s)" % str(final_totals))

	game.queue_free()
	await _wait_frames(1)
	print("UI-Ablauf-Checks: fehlgeschlagen = ", _failed)
	quit(1 if _failed > 0 else 0)


func _wait_for_phase(game: Control, target: int, timeout_s: float) -> void:
	var waited := 0.0
	while waited < timeout_s:
		if game.state.phase == target:
			return
		await create_timer(0.02).timeout
		waited += 0.02
