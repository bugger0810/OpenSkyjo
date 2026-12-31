class_name Card
extends RefCounted
## Eine Spielkarte. id ist eindeutig innerhalb einer Partie.

var id: int = 0
var value: int = 0
var face_up: bool = false


func _init(card_id: int = 0, card_value: int = 0, is_face_up: bool = false) -> void:
	id = card_id
	value = card_value
	face_up = is_face_up


func clone() -> Card:
	return Card.new(id, value, face_up)
