extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_hunger: Label
var ui_label_food: Label
var ui_label_grade: Label
var ui_label_wanted: Label
var ui_label_rep: Label

var police_spawned = false
var police_instance = null

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_hunger = $UI/HungerLabel
	ui_label_food = $UI/FoodLabel
	ui_label_grade = $UI/GradeLabel
	ui_label_wanted = $UI/WantedLabel
	ui_label_rep = $UI/RepLabel

func _process(delta):
	var player = $Player
	if player:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_hunger.text = "Голод: " + str(int(player.hunger))
		ui_label_food.text = "Еда: " + str(player.food) + " (F - съесть)"
		ui_label_grade.text = "Оценка: " + str(player.grade)
		ui_label_rep.text = "Репутация: " + str(player.reputation)
		
		if player.wanted > 0:
			ui_label_wanted.text = "РОЗЫСК: " + str(player.wanted)
			if not police_spawned:
				spawn_police()
		else:
			ui_label_wanted.text = "Розыск: нет"
			if police_spawned:
				despawn_police()

func spawn_police():
	var police_scene = load("res://Police.tscn")
	if police_scene:
		police_instance = police_scene.instantiate()
		police_instance.target = $Player
		police_instance.is_chasing = true
		police_instance.global_position = $Player.global_position + Vector3(10, 0, 10)
		add_child(police_instance)
		police_spawned = true

func despawn_police():
	if police_instance:
		police_instance.queue_free()
		police_instance = null
		police_spawned = false
