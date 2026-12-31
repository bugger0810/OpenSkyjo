extends "res://scripts/tests/test_case.gd"
## Simulation: ganze Partien mit zufaelligen, aber gueltigen Zuegen.
## Prueft, dass jede Aktion erlaubt ist, kein Zustand kaputtgeht und die Partie
## zuverlaessig endet.
const Helpers := preload("res://scripts/tests/helpers.gd")


func _pick(rng: RandomNumberGenerator, items: Array) -> Array:
	return items[rng.randi_range(0, items.size() - 1)]


func _all_positions(player: PlayerState) -> Array:
	var positions: Array = []
	for c in player.grid.size():
		for r in (player.grid[c] as Array).size():
			positions.append([c, r])
	return positions


func _hidden_positions(player: PlayerState) -> Array:
	var positions: Array = []
	for c in player.grid.size():
		for r in (player.grid[c] as Array).size():
			if not player.card_at(c, r).face_up:
				positions.append([c, r])
	return positions


func _check_invariants(engine: RulesEngine) -> void:
	var state := engine.state
	assert_eq(Helpers.count_all_cards(state), 150, "Kartenanzahl 150")
	for card in state.discard:
		assert_true(card.face_up, "Ablagekarten sind offen")
	for player in state.players:
		for column in player.grid:
			assert_true(column.size() == 0 or column.size() == state.config.rows, "Spalte ganz oder leer")
	if state.pending.has("card"):
		var pending_card: Card = state.pending["card"]
		var in_grid := false
		for player in state.players:
			for card: Card in player.all_cards():
				if card == pending_card:
					in_grid = true
		assert_false(in_grid, "pending Karte liegt nicht in einer Auslage")
	for i in state.players.size():
		var expected := state.config.starting_points
		for history in state.round_history:
			expected += int(history["round_points"][i])
		assert_eq(state.players[i].total_score, expected, "Gesamtstand = Summe der Rundenpunkte")


func _play_game(seed_value: int, player_count: int, config: RuleConfig) -> RulesEngine:
	var engine := Helpers.make_engine(player_count, seed_value, config)
	var state := engine.state
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919 + 13
	var actions := 0
	while state.phase != GameState.Phase.GAME_OVER and state.round_number <= 300:
		if state.phase == GameState.Phase.ROUND_END:
			_check_invariants(engine)
			assert_true(engine.start_next_round(), "start_next_round nach ROUND_END")
			_check_invariants(engine)
			continue
		var player: PlayerState = state.players[state.current_player]
		var ok := false
		if state.phase == GameState.Phase.SETUP:
			# In SETUP ist jeder Spieler mit offenen Startkarten waehlbar.
			var needing: Array[int] = []
			for i in state.players.size():
				if state.reveal_counts[i] < state.config.reveal_at_start:
					needing.append(i)
			var pidx: int = needing[rng.randi_range(0, needing.size() - 1)]
			var pos := _pick(rng, _hidden_positions(state.players[pidx]))
			ok = engine.reveal_start_card(pidx, pos[0], pos[1])
		else:
			var kind := str(state.pending.get("type", ""))
			var hidden := _hidden_positions(player)
			var visible := _all_positions(player)
			if kind == "":
				if rng.randi_range(0, 1) == 0:
					ok = engine.draw_from_stock()
				if not ok:
					ok = engine.take_discard()
			elif kind == "drawn":
				if rng.randi_range(0, 2) == 0 and not hidden.is_empty():
					var hpos := _pick(rng, hidden)
					ok = engine.discard_and_reveal(hpos[0], hpos[1])
				else:
					var spos := _pick(rng, visible)
					ok = engine.swap_with(spos[0], spos[1])
			elif kind == "discard_taken":
				var spos2 := _pick(rng, visible)
				ok = engine.swap_with(spos2[0], spos2[1])
			elif kind == "reveal":
				var hpos2 := _pick(rng, hidden)
				ok = engine.reveal_after_discard(hpos2[0], hpos2[1])
		if not ok:
			fail("Zufallsaktion wurde abgelehnt (Seed %d, Phase %d, pending %s, Aktion %d)" % [seed_value, state.phase, str(state.pending.get("type", "")), actions])
			break
		actions += 1
		_check_invariants(engine)
		if actions > 300000:
			fail("Zu viele Aktionen (Seed %d)" % seed_value)
			break
	return engine


func test_random_games_finish_with_valid_actions() -> void:
	for seed_value in range(1, 13):
		var player_count := 2 + (seed_value % 3)  # 2, 3 oder 4 Spieler
		var engine := _play_game(seed_value, player_count, RuleConfig.new())
		var state := engine.state
		assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spiel endet (Seed %d)" % seed_value)
		assert_true(state.winners.size() >= 1, "mindestens ein Gewinner (Seed %d)" % seed_value)
		assert_true(state.round_history.size() >= 1, "mindestens eine Runde gespielt")
		assert_false(engine.start_next_round(), "nach GAME_OVER keine weitere Runde")
		# Der Gewinner hat die niedrigste Gesamtsumme.
		var lowest := 2147483647
		for player in state.players:
			lowest = mini(lowest, player.total_score)
		for winner in state.winners:
			assert_eq(state.players[winner].total_score, lowest, "Gewinner hat niedrigste Summe")
		# Mindestens ein Spieler erreicht die Schwelle.
		var any_over := false
		for player in state.players:
			if player.total_score >= state.config.game_end_threshold:
				any_over = true
		assert_true(any_over, "Schwelle wurde erreicht")


func test_full_table_with_eight_players() -> void:
	var engine := _play_game(77, 8, RuleConfig.new())
	assert_eq(engine.state.phase, GameState.Phase.GAME_OVER, "8-Spieler-Partie endet")
	assert_eq(engine.state.players.size(), 8, "8 Spieler")


func test_small_variant_3x3_finishes() -> void:
	var config := RuleConfig.new()
	config.columns = 3
	config.rows = 3
	config.final_tiebreaker = "fewest_round_points"
	var engine := _play_game(5, 3, config)
	assert_eq(engine.state.phase, GameState.Phase.GAME_OVER, "3x3-Variante endet")
	assert_eq(engine.state.winners.size(), 1, "fewest_round_points liefert einen Sieger")


func test_same_seed_gives_same_game() -> void:
	var engine_a := _play_game(21, 3, RuleConfig.new())
	var engine_b := _play_game(21, 3, RuleConfig.new())
	assert_eq(engine_a.state.round_history.size(), engine_b.state.round_history.size(), "gleiche Rundenzahl")
	for i in engine_a.state.players.size():
		assert_eq(engine_a.state.players[i].total_score, engine_b.state.players[i].total_score, "gleicher Endstand Spieler %d" % i)
	assert_eq(engine_a.state.winners, engine_b.state.winners, "gleiche Gewinner")
