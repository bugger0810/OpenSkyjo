class_name DeckBuilder
extends RefCounted
## Baut das 150-Karten-Deck (Verteilung laut docs/REGELN.md) und mischt es.

const DECK_COUNTS := {
	-2: 5,
	-1: 10,
	0: 15,
	1: 10,
	2: 10,
	3: 10,
	4: 10,
	5: 10,
	6: 10,
	7: 10,
	8: 10,
	9: 10,
	10: 10,
	11: 10,
	12: 10,
}


static func total_cards() -> int:
	var total := 0
	for value in DECK_COUNTS:
		total += int(DECK_COUNTS[value])
	return total


static func build_deck() -> Array[Card]:
	var deck: Array[Card] = []
	var next_id := 0
	for value in DECK_COUNTS:
		for i in int(DECK_COUNTS[value]):
			deck.append(Card.new(next_id, int(value), false))
			next_id += 1
	return deck


## Gibt eine gemischte Kopie zurueck (Fisher-Yates, deterministisch mit Seed).
static func shuffle(cards: Array[Card], rng: RandomNumberGenerator) -> Array[Card]:
	var result: Array[Card] = []
	for card in cards:
		result.append(card)
	for i in range(result.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Card = result[i]
		result[i] = result[j]
		result[j] = tmp
	return result
