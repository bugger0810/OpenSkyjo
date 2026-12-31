extends SceneTree
## Erstellt Screenshots des Hauptmenues in mehreren Fenstergroessen (nur zur
## Sichtpruefung, nicht Teil der Tests).
## Start (mit Fenster): godot --path . --script res://scripts/tools/capture_layout.gd
## Zielordner: Umgebungsvariable SKYJO_SHOT_DIR oder <Temp>/skyjo_layout

const CASES := [
	["16x9", Vector2i(800, 450)],
	["21x9", Vector2i(1050, 450)],
	["4x3", Vector2i(600, 450)],
	["9x16", Vector2i(450, 800)],
	["9x20", Vector2i(450, 1000)],
	["quadrat", Vector2i(600, 600)],
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out_dir := OS.get_environment("SKYJO_SHOT_DIR")
	if out_dir == "":
		out_dir = OS.get_temp_dir().path_join("skyjo_layout")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	root.add_child(main)
	for case in CASES:
		var label: String = case[0]
		var window_size: Vector2i = case[1]
		DisplayServer.window_set_size(window_size)
		root.size = window_size
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := out_dir.path_join("main_%s.png" % label)
		image.save_png(path)
		print("saved ", label, " window=", window_size, " canvas=", root.get_visible_rect().size, " image=", image.get_size())
	quit()
