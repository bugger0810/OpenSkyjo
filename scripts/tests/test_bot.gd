extends "res://scripts/tests/test_case.gd"
## Einfacher Bot: ganze Partien und typische Entscheidungen.
const Helpers := preload("res://scripts/tests/helpers.gd")


func _play_full_game(player_count: int, seed_value: int, config: RuleConfig = null) -> RulesEngine:
	var engine := Helpers.make_engine(player_count, seed_value, config)
	var bot := SimpleBot.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + 7
	var state := engine.state
	var actions := 0
	while state.phase != GameState.Phase.GAME_OVER and state.round_number <= 300:
		if state.phase == GameState.Phase.ROUND_END:
			assert_true(engine.start_next_round(), "start_next_round")
			continue
		if state.phase == GameState.Phase.SETUP:
			for i in state.players.size():
				if state.reveal_counts[i] < state.config.reveal_at_start:
					var pos: Array = bot.choose_start_card(engine, i, rng)
					assert_true(engine.reveal_start_card(i, pos[0], pos[1]), "Startkarte aufdecken")
		else:
			bot.take_turn(engine, rng)
		actions += 1
		assert_eq(Helpers.count_all_cards(state), 150, "Kartenanzahl bleibt 150")
		if actions > 200000:
			fail("zu viele Aktionen (Seed %d)" % seed_value)
			break
	return engine


func test_bots_play_full_games_with_two_to_four_players() -> void:
	for seed_value in range(1, 5):
		for player_count in [2, 3, 4]:
			var engine := _play_full_game(player_count, seed_value * 100 + player_count)
			var state := engine.state
			assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spiel endet (Seed %d, %d Spieler)" % [seed_value, player_count])
			assert_true(state.winners.size() >= 1, "es gibt einen Gewinner")
			assert_true(state.round_history.size() >= 1, "mindestens eine Runde")
			for player in state.players:
				assert_eq(player.hidden_count(), 0, "am Ende alle Karten offen")


func test_bots_finish_small_variant() -> void:
	var config := RuleConfig.new()
	config.columns = 3
	config.rows = 3
	var engine := _play_full_game(3, 777, config)
	assert_eq(engine.state.phase, GameState.Phase.GAME_OVER, "3x3-Variante endet")


func _bot_grid() -> Array:
	# Offene 8 bei (1,0), verdeckte 5 bei (0,2), sonst offen und ohne Drillinge.
	return Helpers.columns([[1, 1, null], [8, 2, 3], [1, 2, 3], [2, 3, 4]])


func test_bot_takes_low_discard_and_swaps_worst_card() -> void:
	var engine := Helpers.make_engine(2, 1)
	Helpers.rig_turn(engine, [_bot_grid(), Helpers.face_up_no_triple()], [7, 6], [-2], 0)
	var bot := SimpleBot.new()
	bot.take_turn(engine, RandomNumberGenerator.new())
	var me: PlayerState = engine.state.players[0]
	assert_eq(me.card_at(1, 0).value, -2, "schlechteste offene Karte (8) getauscht")
	assert_true(me.card_at(1, 0).face_up, "neue Karte liegt offen")
	assert_eq(engine.state.discard.back().value, 8, "alte 8 liegt auf der Ablage")
	assert_eq(engine.state.current_player, 1, "Zug beendet")
	assert_eq(engine.state.trigger_player, -1, "noch kein Ausloeser (verdeckte Karte bleibt)")


func test_bot_draws_and_swaps_when_drawn_card_is_better() -> void:
	var engine := Helpers.make_engine(2, 2)
	Helpers.rig_turn(engine, [_bot_grid(), Helpers.face_up_no_triple()], [7, 3], [12], 0)
	var bot := SimpleBot.new()
	bot.take_turn(engine, RandomNumberGenerator.new())
	var me: PlayerState = engine.state.players[0]
	assert_eq(me.card_at(1, 0).value, 3, "gezogene 3 ersetzt die 8")
	assert_eq(engine.state.discard.back().value, 8, "alte 8 auf der Ablage")
	assert_eq(engine.state.stock.size(), 1, "eine Karte bleibt im Stapel")
	assert_eq(engine.state.current_player, 1, "Zug beendet")


func test_bot_discards_and_reveals_when_drawn_card_is_worse() -> void:
	var engine := Helpers.make_engine(2, 3)
	Helpers.rig_turn(engine, [_bot_grid(), Helpers.face_up_no_triple()], [7, 11], [12], 0)
	var bot := SimpleBot.new()
	bot.take_turn(engine, RandomNumberGenerator.new())
	var me: PlayerState = engine.state.players[0]
	assert_eq(engine.state.discard.back().value, 11, "gezogene 11 abgeworfen")
	assert_true(me.card_at(0, 2).face_up, "einzige verdeckte Karte aufgedeckt")
	assert_eq(me.card_at(0, 2).value, 5, "Wert bleibt erhalten")
	assert_eq(me.card_at(1, 0).value, 8, "keine offene Karte getauscht")
	assert_eq(engine.state.current_player, 1, "Zug beendet")


func test_bot_swaps_when_no_hidden_card_is_left() -> void:
	var engine := Helpers.make_engine(2, 4)
	# Alle Karten offen: Bot muss tauschen, auch wenn die gezogene Karte schlechter ist.
	var open_grid := Helpers.columns([[1, 1, 2], [8, 2, 3], [1, 2, 3], [2, 3, 4]])
	Helpers.rig_turn(engine, [open_grid, Helpers.face_up_no_triple()], [11], [12], 0)
	var bot := SimpleBot.new()
	bot.take_turn(engine, RandomNumberGenerator.new())
	var me: PlayerState = engine.state.players[0]
	assert_eq(me.card_at(1, 0).value, 11, "schlechtester Wert getauscht, da Abwerfen verboten ist")
	assert_eq(engine.state.discard.back().value, 8, "alte 8 auf der Ablage")
	assert_eq(engine.state.trigger_player, 0, "alle Karten offen loest die Runde aus")
	assert_eq(engine.state.phase, GameState.Phase.LAST_TURN, "Schlussphase beginnt")


func test_bot_choose_start_card_returns_hidden_position() -> void:
	var engine := Helpers.make_engine(2, 5)
	var state := engine.state
	var bot := SimpleBot.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var pos: Array = bot.choose_start_card(engine, 1, rng)
	assert_true(state.players[1].has_card(pos[0], pos[1]), "Position existiert")
	assert_false(state.players[1].card_at(pos[0], pos[1]).face_up, "Karte ist verdeckt")
