extends Label


func _process(_delta: float) -> void:
	var bots_left := get_tree().get_nodes_in_group("bots").size()
	if bots_left < 4:
		add_theme_color_override("font_color", Color.RED)
