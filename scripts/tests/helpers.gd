extends RefCounted
## Hilfsfunktionen fuer Tests (kein Testfall, wird vom Runner uebersprungen).

static var _id_counter: int = 0


static func _next_id() -> int:
	_id_counter += 1
	return _id_counter


## Erstellt eine Engine, startet eine Partie und laesst sie in Phase SETUP.
static func make_engine(player_count: int = 2, seed_value: int = 1234, config: RuleConfig = null) -> RulesEngine:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var engine := RulesEngine.new(config, rng)
	var infos: Array = []
	for i in player_count:
		infos.append({"name": "Spieler %d" % (i + 1), "is_bot": i != 0})
	engine.start_game(infos)
	return engine


## Baut eine Auslage aus Spalten: cols_spec[col] = [wert_oben, wert_mitte, wert_unten].
## null bedeutet verdeckt (mit hidden_value). [] bedeutet abgeraeumte Spalte.
## Rueckgabe: [[ [value, face_up], ... ], ...] je Spalte.
static func columns(cols_spec: Array, hidden_value: int = 5) -> Array:
	var result: Array = []
	for col_spec in cols_spec:
		var column: Array = []
		for entry in col_spec:
			if entry == null:
				column.append([hidden_value, false])
			else:
				column.append([int(entry), true])
		result.append(column)
	return result


## Standard-Auslage: 4x3, alles offen, keine Drillinge. Summe je Spieler 30.
## Spalten: (1,2,3) (2,3,4) (3,4,1) (4,1,2)
static func face_up_no_triple() -> Array:
	return columns([[1, 2, 3], [2, 3, 4], [3, 4, 1], [4, 1, 2]])


## Setzt Auslage, Stapel und Zugphase direkt. Nur fuer Tests gedacht.
## grids[player] = columns(...) oder face_up_no_triple().
static func rig_turn(engine: RulesEngine, grids: Array, stock_values: Array, discard_values: Array, current: int = 0) -> void:
	var state := engine.state
	for p in state.players.size():
		var player: PlayerState = state.players[p]
		player.grid = []
		for col_spec in grids[p]:
			var column: Array = []
			for entry in col_spec:
				column.append(Card.new(_next_id(), int(entry[0]), bool(entry[1])))
			player.grid.append(column)
	var new_stock: Array[Card] = []
	for v in stock_values:
		new_stock.append(Card.new(_next_id(), int(v), false))
	state.stock = new_stock
	var new_discard: Array[Card] = []
	for v in discard_values:
		new_discard.append(Card.new(_next_id(), int(v), true))
	state.discard = new_discard
	state.phase = GameState.Phase.TURN
	state.current_player = current
	state.round_starter = current
	state.trigger_player = -1
	state.pending = {}
	state.events.clear()
	state.round_result = {}
	state.winners.clear()


## Zaehlt alle Karten im Spiel (Auslagen + pending + Stapel). Muss 150 sein.
static func count_all_cards(state: GameState) -> int:
	var total := state.stock.size() + state.discard.size()
	for player in state.players:
		total += player.all_cards().size()
	if state.pending.has("card"):
		total += 1
	return total


static func event_types(state: GameState) -> Array:
	var types: Array = []
	for event in state.events:
		types.append(str(event["type"]))
	return types
