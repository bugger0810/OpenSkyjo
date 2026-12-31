extends "res://scripts/tests/test_case.gd"
## Grundgeruest-Smoke-Test. Wird in M1 durch echte Regeltests ergaenzt.


func test_runner_works() -> void:
	assert_true(true)
	assert_eq(1 + 1, 2, "Mathe")
