class_name SimpleBot
extends RefCounted
## Einfacher Bot (Stufe "Einfach").
## Regeln: kleine Ablagekarte nehmen und die schlechteste Karte tauschen;
## sonst ziehen und nur bei besserem Wert tauschen, sonst abwerfen und aufdecken.
## Nutzt nur die RulesEngine-API, keine UI.

const DISCARD_LIMIT := 4
const UNCERTAIN_HIDDEN_VALUE := 5


## Waehlt eine verdeckte Startkarte zum Aufdecken.
func choose_start_card(engine: RulesEngine, player_idx: int, rng: RandomNumberGenerator) -> Array:
	var player: PlayerState = engine.state.players[player_idx]
	var options := _hidden_positions(player)
	return options[rng.randi_range(0, options.size() - 1)]


## Fuehrt einen ganzen Zug des aktuellen Spielers aus.
func take_turn(engine: RulesEngine, rng: RandomNumberGenerator) -> void:
	var state := engine.state
	var player: PlayerState = state.players[state.current_player]
	var worst := _worst_visible(player)
	var hidden := _hidden_positions(player)

	if not state.discard.is_empty():
		var top_value: int = state.discard.back().value
		if top_value <= DISCARD_LIMIT and _take_discard(player, top_value, worst, hidden):
			engine.take_discard()
			var target := _discard_target(player, top_value, worst, hidden, rng)
			engine.swap_with(target[0], target[1])
			return

	engine.draw_from_stock()
	var drawn_value: int = (state.pending["card"] as Card).value
	var swap_target := _draw_target(player, drawn_value, worst, hidden, rng)
	if not swap_target.is_empty():
		engine.swap_with(swap_target[0], swap_target[1])
		return
	if hidden.is_empty():
		# Keine verdeckte Karte mehr: irgendwo muss getauscht werden.
		var fallback := _worst_visible(player)
		if not fallback.is_empty():
			engine.swap_with(fallback[0], fallback[1])
		return
	var reveal_pos: Array = hidden[rng.randi_range(0, hidden.size() - 1)]
	engine.discard_and_reveal(reveal_pos[0], reveal_pos[1])


func _take_discard(player: PlayerState, top_value: int, worst: Array, hidden: Array) -> bool:
	if top_value <= 0:
		return not hidden.is_empty() or not worst.is_empty()
	if not worst.is_empty() and int(worst[2]) > top_value:
		return true
	if not hidden.is_empty() and top_value <= 2:
		return true
	return false


func _discard_target(player: PlayerState, top_value: int, worst: Array, hidden: Array, rng: RandomNumberGenerator) -> Array:
	if not worst.is_empty() and int(worst[2]) > top_value:
		return [worst[0], worst[1]]
	if not hidden.is_empty():
		return hidden[rng.randi_range(0, hidden.size() - 1)]
	return [worst[0], worst[1]]


## Rueckgabe: [col, row] fuer einen Tausch oder [] fuer "abwerfen und aufdecken".
func _draw_target(player: PlayerState, drawn_value: int, worst: Array, hidden: Array, rng: RandomNumberGenerator) -> Array:
	if not worst.is_empty() and drawn_value < int(worst[2]):
		return [worst[0], worst[1]]
	if not hidden.is_empty() and drawn_value < UNCERTAIN_HIDDEN_VALUE:
		return hidden[rng.randi_range(0, hidden.size() - 1)]
	return []


func _worst_visible(player: PlayerState) -> Array:
	var best: Array = []
	var best_value := -2147483648
	for col in player.grid.size():
		for row in (player.grid[col] as Array).size():
			var card: Card = player.card_at(col, row)
			if card.face_up and card.value > best_value:
				best_value = card.value
				best = [col, row, card.value]
	return best


func _hidden_positions(player: PlayerState) -> Array:
	var positions: Array = []
	for col in player.grid.size():
		for row in (player.grid[col] as Array).size():
			if not player.card_at(col, row).face_up:
				positions.append([col, row])
	return positions
