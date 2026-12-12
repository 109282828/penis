extends CanvasLayer

var color_rect: ColorRect

func _ready():
	# Создаем черный прямоугольник на весь экран
	color_rect = ColorRect.new()
	color_rect.color = Color(0, 0, 0, 0) # Изначально прозрачный
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(color_rect)

func fade_out(duration: float = 0.5) -> void:
	# Затемняем экран
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, duration)
	await tween.finished

func fade_in(duration: float = 0.5) -> void:
	# Осветляем экран
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 0.0, duration)
	await tween.finished
