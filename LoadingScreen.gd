extends CanvasLayer

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.02, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	var label = Label.new()
	label.text = "ЗАГРУЗКА ГОРОДА..."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	add_child(label)
	
	# Крутим лейбл, чтобы было не скучно
	var tween = create_tween().set_loops()
	tween.tween_property(label, "modulate:a", 0.5, 1.0)
	tween.tween_property(label, "modulate:a", 1.0, 1.0)
