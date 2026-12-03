extends SceneTree

func _initialize() -> void:
	var config := FileAccess.open("res://project.godot", FileAccess.READ)
	assert(config != null, "Project configuration must exist")
	config.close()

	var scene: PackedScene = load("res://scenes/main.tscn")
	assert(scene != null, "Main scene must load")

	var node: Node = scene.instantiate()
	assert(node != null, "Main scene must instantiate")
	node.free()

	print("Eldoria smoke tests passed.")
	quit(0)
