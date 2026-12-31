extends "res://scripts/tests/test_case.gd"
## Rundenaufbau: Austeilen, Startkarten, Startspieler.
const Helpers := preload("res://scripts/tests/helpers.gd")


func test_deal_gives_each_player_12_hidden_cards() -> void:
	var engine := Helpers.make_engine(3, 42)
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.SETUP, "Phase")
	assert_eq(state.round_number, 1, "Rundennummer")
	assert_eq(state.round_result.size(), 0, "noch kein Rundenergebnis")
	for player in state.players:
		assert_eq(player.grid.size(), 4, "Spalten")
		for column in player.grid:
			assert_eq(column.size(), 3, "Zeilen")
		assert_eq(player.face_up_count(), 0, "noch keine offene Karte")
		assert_eq(player.hidden_count(), 12, "verdeckte Karten")
		assert_eq(player.total_score, 0, "Startpunktestand")
	assert_eq(state.stock.size(), 150 - 3 * 12 - 1, "Nachziehstapel")
	assert_eq(state.discard.size(), 1, "Ablagestapel")
	assert_true(state.discard[0].face_up, "Ablage liegt offen")
	assert_eq(Helpers.count_all_cards(state), 150, "alle Karten im Spiel")
	assert_eq(state.current_player, 0, "vor dem Aufdecken kein aktiver Spieler")
	assert_eq(state.trigger_player, -1, "kein Ausloeser")


func test_reveal_two_start_cards_then_turn_phase() -> void:
	var engine := Helpers.make_engine(2, 7)
	var state := engine.state
	assert_true(engine.reveal_start_card(0, 0, 0), "Startkarte 1")
	assert_eq(state.phase, GameState.Phase.SETUP, "noch SETUP")
	assert_true(engine.reveal_start_card(0, 0, 1), "Startkarte 2")
	assert_eq(state.phase, GameState.Phase.SETUP, "Spieler 1 fehlt noch")
	assert_eq(state.players[0].face_up_count(), 2, "zwei offene Karten")
	assert_true(engine.reveal_start_card(1, 0, 0), "Spieler 1 darf aufdecken")
	assert_eq(state.phase, GameState.Phase.SETUP, "noch eine Karte offen")
	assert_true(engine.reveal_start_card(1, 3, 2), "letzte Startkarte")
	assert_eq(state.phase, GameState.Phase.TURN, "Turnphase beginnt")
	assert_eq(state.players[1].face_up_count(), 2, "zwei offene Karten bei Spieler 1")
	assert_eq(state.players[1].hidden_count(), 10, "zehn verdeckte Karten")
	var events := Helpers.event_types(state)
	assert_true(events.has("TURN_PHASE_STARTED"), "Ereignis TURN_PHASE_STARTED")


func test_start_card_limits_and_invalid_positions() -> void:
	var engine := Helpers.make_engine(2, 8)
	var state := engine.state
	assert_true(engine.reveal_start_card(0, 1, 1), "erste Karte")
	assert_false(engine.reveal_start_card(0, 1, 1), "gleiche Karte nicht zweimal")
	assert_false(engine.reveal_start_card(0, 4, 0), "Spalte ausserhalb")
	assert_false(engine.reveal_start_card(0, 0, 3), "Zeile ausserhalb")
	assert_false(engine.reveal_start_card(-1, 0, 0), "Spieler -1")
	assert_false(engine.reveal_start_card(2, 0, 0), "Spieler existiert nicht")
	assert_true(engine.reveal_start_card(0, 2, 0), "zweite Karte")
	assert_false(engine.reveal_start_card(0, 3, 0), "dritte Karte abgelehnt")
	assert_eq(state.players[0].face_up_count(), 2, "bleibt bei zwei offenen Karten")
	assert_eq(state.reveal_counts[0], 2, "Zaehler bleibt bei zwei")
	assert_false(state.players[0].card_at(3, 0).face_up, "dritte Karte bleibt verdeckt")


func test_highest_start_sum_starts_round() -> void:
	var engine := Helpers.make_engine(3, 11)
	var state := engine.state
	# p0: -2 + -1 = -3 | p1: 8 + 4 = 12 | p2: 5 + 5 = 10
	state.players[0].card_at(0, 0).value = -2
	state.players[0].card_at(1, 0).value = -1
	state.players[1].card_at(0, 0).value = 8
	state.players[1].card_at(1, 0).value = 4
	state.players[2].card_at(0, 0).value = 5
	state.players[2].card_at(1, 0).value = 5
	for p in 3:
		assert_true(engine.reveal_start_card(p, 0, 0))
		assert_true(engine.reveal_start_card(p, 1, 0))
	assert_eq(state.phase, GameState.Phase.TURN, "Turn")
	assert_eq(state.round_starter, 1, "hoechste Startsumme beginnt")
	assert_eq(state.current_player, 1, "aktueller Spieler ist Startspieler")


func test_start_sum_counts_only_revealed_cards() -> void:
	var engine := Helpers.make_engine(2, 12)
	var state := engine.state
	state.players[0].card_at(0, 0).value = 1
	state.players[0].card_at(1, 0).value = 1
	state.players[1].card_at(0, 0).value = 6
	state.players[1].card_at(1, 0).value = 6
	# Verdeckte Karten mit hohen Werten duerfen nicht zaehlen.
	state.players[0].card_at(2, 0).value = 12
	state.players[0].card_at(3, 0).value = 12
	engine.reveal_start_card(0, 0, 0)
	engine.reveal_start_card(0, 1, 0)
	engine.reveal_start_card(1, 0, 0)
	engine.reveal_start_card(1, 1, 0)
	assert_eq(state.round_starter, 1, "nur offene Startkarten zaehlen")


func test_start_tie_lowest_seat() -> void:
	var config := RuleConfig.new()
	config.tie_breaker = "lowest_seat"
	var engine := Helpers.make_engine(3, 4, config)
	var state := engine.state
	# p0: 10, p1: 10, p2: 3 -> Gleichstand zwischen 0 und 1, Sitz 0 gewinnt.
	_set_start_values(state.players[0], 5, 5)
	_set_start_values(state.players[1], 6, 4)
	_set_start_values(state.players[2], 1, 2)
	_reveal_all_start(engine, 3)
	assert_eq(state.round_starter, 0, "niedrigster Sitz bei Gleichstand")


func test_start_tie_random_is_among_tied_players() -> void:
	var seen_zero := false
	var seen_one := false
	for seed_value in range(1, 31):
		var engine := Helpers.make_engine(3, seed_value)
		var state := engine.state
		_set_start_values(state.players[0], 5, 5)
		_set_start_values(state.players[1], 6, 4)
		_set_start_values(state.players[2], 1, 2)
		_reveal_all_start(engine, 3)
		assert_true(state.round_starter == 0 or state.round_starter == 1, "nur Gleichstaende starten (Seed %d)" % seed_value)
		if state.round_starter == 0:
			seen_zero = true
		elif state.round_starter == 1:
			seen_one = true
	assert_true(seen_zero and seen_one, "Zufall waehlt beide Gleichstands-Spieler")


func test_reveal_at_start_zero_skips_setup() -> void:
	var config := RuleConfig.new()
	config.reveal_at_start = 0
	var engine := Helpers.make_engine(2, 3, config)
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.TURN, "sofort Turnphase")
	assert_true(state.current_player == 0 or state.current_player == 1, "Startspieler bestimmt")
	assert_false(engine.reveal_start_card(0, 0, 0), "Aufdecken nicht mehr in SETUP")


func test_invalid_config_is_reported() -> void:
	var config := RuleConfig.new()
	config.columns = 0
	config.game_end_threshold = 0
	var errors := config.validate()
	assert_true(errors.size() >= 2, "Fehler werden gemeldet")
	var config_b := RuleConfig.new()
	config_b.final_tiebreaker = "unbekannt"
	assert_true(config_b.validate().size() >= 1, "unbekannter Tiebreaker wird gemeldet")
	assert_eq(RuleConfig.new().validate().size(), 0, "Standardkonfiguration ist gueltig")


func _set_start_values(player: PlayerState, first: int, second: int) -> void:
	player.card_at(0, 0).value = first
	player.card_at(1, 0).value = second


func _reveal_all_start(engine: RulesEngine, player_count: int) -> void:
	for p in player_count:
		engine.reveal_start_card(p, 0, 0)
		engine.reveal_start_card(p, 1, 0)
