class_name RulesEngine
extends RefCounted
## Steuert eine Skyjo-Partie nach docs/REGELN.md.
## Alle Aktionen beziehen sich auf den aktuellen Spieler (state.current_player).

var state: GameState


func _init(config: RuleConfig = null, rng: RandomNumberGenerator = null) -> void:
	var cfg: RuleConfig = config if config != null else RuleConfig.new()
	var generator: RandomNumberGenerator = rng
	if generator == null:
		generator = RandomNumberGenerator.new()
		generator.randomize()
	state = GameState.new()
	state.config = cfg
	state.rng = generator


# --- Partie und Runden -------------------------------------------------------

## player_infos: [{"name": String, "is_bot": bool}, ...] (mindestens 2).
func start_game(player_infos: Array) -> bool:
	if player_infos.size() < 2:
		push_error("start_game braucht mindestens 2 Spieler")
		return false
	var errors := state.config.validate()
	if not errors.is_empty():
		push_error("Ungueltige RuleConfig: " + ", ".join(errors))
		return false
	state.players.clear()
	for i in player_infos.size():
		var info: Dictionary = player_infos[i]
		var player := PlayerState.new(i, str(info.get("name", "Spieler %d" % (i + 1))), bool(info.get("is_bot", false)))
		player.total_score = state.config.starting_points
		state.players.append(player)
	state.round_number = 0
	state.round_starter = -1
	state.trigger_player = -1
	state.round_history.clear()
	state.events.clear()
	state.round_result = {}
	state.winners.clear()
	return start_round()


## Startet die naechste Runde. Nur nach ROUND_END (nicht nach GAME_OVER).
func start_next_round() -> bool:
	if state.phase != GameState.Phase.ROUND_END:
		return false
	return start_round()


## Legt eine neue Runde auf. In Runde 1 wird der Startspieler nach dem
## Aufdecken bestimmt, danach ist es der Ausloeser der vorherigen Runde.
func start_round() -> bool:
	if state.players.size() < 2:
		return false
	var previous_trigger := state.trigger_player
	state.round_number += 1
	state.trigger_player = -1
	state.round_starter = previous_trigger if state.round_number > 1 else -1
	state.pending = {}
	state.current_player = 0
	state.phase = GameState.Phase.SETUP
	state.round_result = {}
	state.winners.clear()

	var deck := DeckBuilder.shuffle(DeckBuilder.build_deck(), state.rng)
	for player in state.players:
		player.grid = []
		for c in state.config.columns:
			var column: Array = []
			for r in state.config.rows:
				column.append(deck.pop_back())
			player.grid.append(column)
	var new_discard: Array[Card] = []
	var first_discard: Card = deck.pop_back()
	first_discard.face_up = true
	new_discard.append(first_discard)
	state.discard = new_discard
	state.stock = deck
	state.reveal_counts = []
	for i in state.players.size():
		state.reveal_counts.append(0)
	state.events.append({"type": "ROUND_STARTED", "round": state.round_number})
	if state.config.reveal_at_start <= 0:
		_finish_setup()
	return true


# --- Phase SETUP -------------------------------------------------------------

## Deckt eine Startkarte eines Spielers auf. Nur in Phase SETUP, nur bis
## reveal_at_start Karten je Spieler.
func reveal_start_card(player_idx: int, col: int, row: int) -> bool:
	if state.phase != GameState.Phase.SETUP:
		return false
	if player_idx < 0 or player_idx >= state.players.size():
		return false
	if state.reveal_counts[player_idx] >= state.config.reveal_at_start:
		return false
	var player: PlayerState = state.players[player_idx]
	if not player.has_card(col, row):
		return false
	var card: Card = player.card_at(col, row)
	if card.face_up:
		return false
	card.face_up = true
	state.reveal_counts[player_idx] += 1
	state.events.append({"type": "START_CARD_REVEALED", "player": player_idx, "col": col, "row": row, "value": card.value})
	for i in state.players.size():
		if state.reveal_counts[i] < state.config.reveal_at_start:
			return true
	_finish_setup()
	return true


func _finish_setup() -> void:
	if state.round_starter < 0:
		state.round_starter = _pick_round_starter()
	state.current_player = state.round_starter
	state.phase = GameState.Phase.TURN
	state.pending = {}
	state.events.append({"type": "TURN_PHASE_STARTED", "starter": state.round_starter})


func _pick_round_starter() -> int:
	var sums: Array[int] = []
	var best := -2147483648
	for player in state.players:
		var start_sum := 0
		for card: Card in player.all_cards():
			if card.face_up:
				start_sum += card.value
		sums.append(start_sum)
		if start_sum > best:
			best = start_sum
	var candidates: Array[int] = []
	for i in sums.size():
		if sums[i] == best:
			candidates.append(i)
	if state.config.tie_breaker == "lowest_seat":
		return candidates[0]
	return candidates[state.rng.randi_range(0, candidates.size() - 1)]


# --- Phase TURN / LAST_TURN --------------------------------------------------

## Zieht die obere Karte verdeckt vom Nachziehstapel. Danach: swap_with oder
## discard_drawn (+ reveal_after_discard).
func draw_from_stock() -> bool:
	if not state.is_active_turn() or not state.pending.is_empty():
		return false
	if not _ensure_stock():
		return false
	var card: Card = state.stock.pop_back()
	card.face_up = false
	state.pending = {"type": "drawn", "card": card}
	state.events.append({"type": "CARD_DRAWN", "player": state.current_player, "value": card.value})
	return true


## Nimmt die obere Karte offen vom Ablagestapel. Danach ist nur swap_with erlaubt.
func take_discard() -> bool:
	if not state.is_active_turn() or not state.pending.is_empty() or state.discard.is_empty():
		return false
	var card: Card = state.discard.pop_back()
	card.face_up = true
	state.pending = {"type": "discard_taken", "card": card}
	state.events.append({"type": "DISCARD_TAKEN", "player": state.current_player, "value": card.value})
	return true


## Tauscht die pending Karte gegen die eigene Karte (col, row). Die alte Karte
## kommt offen auf den Ablagestapel, die neue liegt offen in der Auslage.
func swap_with(col: int, row: int) -> bool:
	if not state.is_active_turn():
		return false
	var kind := str(state.pending.get("type", ""))
	if kind != "drawn" and kind != "discard_taken":
		return false
	var player: PlayerState = state.players[state.current_player]
	if not player.has_card(col, row):
		return false
	var incoming: Card = state.pending["card"]
	var outgoing: Card = player.card_at(col, row)
	outgoing.face_up = true
	state.discard.append(outgoing)
	incoming.face_up = true
	player.set_card(col, row, incoming)
	state.pending = {}
	state.events.append({
		"type": "CARD_SWAPPED",
		"player": state.current_player,
		"col": col,
		"row": row,
		"placed": incoming.value,
		"removed": outgoing.value,
	})
	_check_column(player, col)
	_complete_turn()
	return true


## Wirft die vom Nachziehstapel gezogene Karte offen ab. Danach muss eine eigene
## verdeckte Karte aufgedeckt werden (reveal_after_discard).
## Nicht erlaubt, wenn der Spieler keine verdeckte Karte mehr hat.
func discard_drawn() -> bool:
	if not state.is_active_turn() or str(state.pending.get("type", "")) != "drawn":
		return false
	var player: PlayerState = state.players[state.current_player]
	if not player.has_hidden_cards():
		return false
	var card: Card = state.pending["card"]
	card.face_up = true
	state.discard.append(card)
	state.pending = {"type": "reveal"}
	state.events.append({"type": "CARD_DISCARDED", "player": state.current_player, "value": card.value})
	return true


## Deckt nach discard_drawn eine eigene verdeckte Karte auf und beendet den Zug.
func reveal_after_discard(col: int, row: int) -> bool:
	if not state.is_active_turn() or str(state.pending.get("type", "")) != "reveal":
		return false
	var player: PlayerState = state.players[state.current_player]
	if not player.has_card(col, row):
		return false
	var card: Card = player.card_at(col, row)
	if card.face_up:
		return false
	card.face_up = true
	state.pending = {}
	state.events.append({"type": "CARD_REVEALED", "player": state.current_player, "col": col, "row": row, "value": card.value})
	_check_column(player, col)
	_complete_turn()
	return true


## Kurzform: gezogene Karte abwerfen und danach (col, row) aufdecken.
func discard_and_reveal(col: int, row: int) -> bool:
	if not state.is_active_turn() or str(state.pending.get("type", "")) != "drawn":
		return false
	var player: PlayerState = state.players[state.current_player]
	if not player.has_card(col, row) or player.card_at(col, row).face_up:
		return false
	discard_drawn()
	reveal_after_discard(col, row)
	return true


# --- Intern ------------------------------------------------------------------

func _ensure_stock() -> bool:
	if not state.stock.is_empty():
		return true
	if state.discard.size() <= 1:
		return false
	var top: Card = state.discard.pop_back()
	var rest: Array[Card] = state.discard
	state.discard = []
	state.discard.append(top)
	state.stock = DeckBuilder.shuffle(rest, state.rng)
	state.events.append({"type": "STOCK_REFILLED"})
	return true


## Raeumt Spalte col ab, wenn alle Karten offen und gleich sind (Pflicht).
## Die Karten kommen in den Ablagestapel, die Spalte wird leer.
func _check_column(player: PlayerState, col: int) -> bool:
	if col < 0 or col >= player.grid.size():
		return false
	var column: Array = player.grid[col]
	if column.size() != state.config.rows:
		return false
	var first: Card = column[0]
	if not first.face_up:
		return false
	for card: Card in column:
		if not card.face_up or card.value != first.value:
			return false
	for card: Card in column:
		state.discard.append(card)
	player.grid[col] = []
	state.events.append({"type": "COLUMN_CLEARED", "player": player.seat, "col": col, "value": first.value})
	return true


## Schliesst den Zug des aktuellen Spielers ab: Ausloeser pruefen, Spieler
## wechseln, letzte Zuege verwalten.
func _complete_turn() -> void:
	var player: PlayerState = state.players[state.current_player]
	var triggered_now := false
	if state.phase == GameState.Phase.TURN and not player.has_hidden_cards():
		state.trigger_player = state.current_player
		triggered_now = true
		state.events.append({"type": "ROUND_TRIGGERED", "player": state.current_player})

	var count := state.players.size()
	var next := (state.current_player + 1) % count
	if state.phase == GameState.Phase.TURN:
		state.current_player = next
		if triggered_now:
			state.phase = GameState.Phase.LAST_TURN
	elif state.phase == GameState.Phase.LAST_TURN:
		if next == state.trigger_player:
			_finish_round()
		else:
			state.current_player = next


func _finish_round() -> void:
	var config := state.config
	state.pending = {}
	# Alle verdeckten Karten aufdecken.
	for player in state.players:
		for card: Card in player.all_cards():
			if not card.face_up:
				card.face_up = true
	state.events.append({"type": "ROUND_REVEALED"})
	# Drillinge, die erst jetzt sichtbar werden, sind Pflicht. Von links nach rechts.
	for player in state.players:
		for c in config.columns:
			_check_column(player, c)

	var raw_sums: Array[int] = []
	for player in state.players:
		raw_sums.append(player.raw_sum())
	var scored := Scoring.score_round(raw_sums, state.trigger_player, config)
	var points: Array = scored["points"]
	var doubled: Array = scored["doubled"]

	var totals_before: Array[int] = []
	var totals_after: Array[int] = []
	for i in state.players.size():
		var player: PlayerState = state.players[i]
		totals_before.append(player.total_score)
		player.total_score += int(points[i])
		totals_after.append(player.total_score)

	state.round_result = {
		"round_number": state.round_number,
		"trigger": state.trigger_player,
		"raw_sums": raw_sums,
		"doubled": doubled,
		"round_points": points,
		"totals_before": totals_before,
		"totals_after": totals_after,
	}
	state.round_history.append(state.round_result.duplicate(true))
	state.events.append({"type": "ROUND_ENDED", "trigger": state.trigger_player})

	if Scoring.game_is_over(totals_after, config.game_end_threshold):
		var winners := Scoring.find_winners(totals_after, points, config.final_tiebreaker)
		if config.final_tiebreaker == "one_more_round" and winners.size() > 1:
			state.winners = []
			state.phase = GameState.Phase.ROUND_END
		else:
			state.winners = winners
			state.phase = GameState.Phase.GAME_OVER
			state.events.append({"type": "GAME_OVER", "winners": winners.duplicate()})
	else:
		state.phase = GameState.Phase.ROUND_END
