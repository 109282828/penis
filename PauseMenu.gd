extends CanvasLayer

var is_paused = false
var pause_panel: Panel

func _ready():
	visible = false
	pause_panel = Panel.new()
	pause_panel.size = Vector2(400, 300)
	pause_panel.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 150)
	add_child(pause_panel)
	
	var btn_resume = Button.new()
	btn_resume.text = "ПРОДОЛЖИТЬ"
	btn_resume.position = Vector2(50, 50)
	btn_resume.size = Vector2(300, 50)
	btn_resume.pressed.connect(toggle_pause)
	pause_panel.add_child(btn_resume)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	visible = is_paused
	get_tree().paused = is_paused
	if is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
