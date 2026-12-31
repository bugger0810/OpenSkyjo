class_name PlayerState
extends RefCounted
## Zustand eines Spielers. grid[col][row] ist eine Card; eine abgeraeumte
## Spalte ist ein leeres Array und wird nicht neu befuellt.

var seat: int = 0
var display_name: String = ""
var is_bot: bool = false
var total_score: int = 0
var grid: Array = []


func _init(p_seat: int = 0, p_display_name: String = "", p_is_bot: bool = false) -> void:
	seat = p_seat
	display_name = p_display_name
	is_bot = p_is_bot


func has_card(col: int, row: int) -> bool:
	return col >= 0 and col < grid.size() and row >= 0 and row < (grid[col] as Array).size()


func card_at(col: int, row: int) -> Card:
	return grid[col][row]


func set_card(col: int, row: int, card: Card) -> void:
	grid[col][row] = card


func hidden_count() -> int:
	var count := 0
	for column in grid:
		for card: Card in column:
			if not card.face_up:
				count += 1
	return count


func has_hidden_cards() -> bool:
	return hidden_count() > 0


func face_up_count() -> int:
	var count := 0
	for column in grid:
		for card: Card in column:
			if card.face_up:
				count += 1
	return count


func all_cards() -> Array:
	var cards: Array = []
	for column in grid:
		for card in column:
			cards.append(card)
	return cards


func raw_sum() -> int:
	var total := 0
	for card: Card in all_cards():
		total += card.value
	return total
