extends Node

var step_player: AudioStreamPlayer
var hit_player: AudioStreamPlayer

func _ready():
	step_player = AudioStreamPlayer.new()
	hit_player = AudioStreamPlayer.new()
	add_child(step_player)
	add_child(hit_player)
	
	# Загружаем звуки (нужно будет скачать wav файлы)
	step_player.stream = load("res://sounds/step.wav")
	hit_player.stream = load("res://sounds/hit.wav")

func play_step():
	if step_player.stream:
		step_player.play()

func play_hit():
	if hit_player.stream:
		hit_player.play()
