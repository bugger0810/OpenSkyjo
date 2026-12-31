extends RefCounted
## Basisklasse fuer Tests. Eine Testdatei erbt von test_case.gd und nutzt
## assert_true / assert_eq / assert_false / fail.

var failures: Array[String] = []


func before_each() -> void:
	failures.clear()


func fail(message: String) -> void:
	failures.append(message)


func assert_true(condition: bool, message: String = "Bedingung ist falsch") -> void:
	if not condition:
		fail(message)


func assert_false(condition: bool, message: String = "Bedingung ist wahr") -> void:
	if condition:
		fail(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		var prefix := message + ": " if message != "" else ""
		fail(prefix + "erwartet " + str(expected) + ", erhalten " + str(actual))
