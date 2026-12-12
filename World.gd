extends Node3D

var ui_label_money: Label
var ui_label_health: Label
var ui_label_hunger: Label
var ui_label_food: Label
var ui_label_grade: Label

func _ready():
	ui_label_money = $UI/MoneyLabel
	ui_label_health = $UI/HealthLabel
	ui_label_hunger = $UI/HungerLabel
	ui_label_food = $UI/FoodLabel
	ui_label_grade = $UI/GradeLabel

func _process(delta):
	var player = $Player
	if player:
		ui_label_money.text = "Деньги: " + str(player.money) + " Р"
		ui_label_health.text = "Здоровье: " + str(int(player.health))
		ui_label_hunger.text = "Голод: " + str(int(player.hunger))
		ui_label_food.text = "Еда: " + str(player.food) + " (F - съесть)"
		ui_label_grade.text = "Оценка в школе: " + str(player.grade)
