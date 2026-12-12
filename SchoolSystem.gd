extends Node

var lesson_active = false
var bell_rung = false
var time_to_class = 20.0 # 20 секунд на то, чтобы забежать
var lesson_duration = 120.0 # Урок идет 2 минуты (для теста)

signal bell_ring
signal lesson_started

func _ready():
	# Запускаем таймер звонка (например, каждые 3 минуты)
	var timer = Timer.new()
	timer.wait_time = 180.0 # Звонок каждые 3 минуты реального времени
	timer.autostart = true
	timer.timeout.connect(_on_bell)
	add_child(timer)

func _on_bell():
	if lesson_active: return
	bell_rung = true
	lesson_active = true
	print("=== ЗВОНОК НА УРОК! У ТЕБЯ 20 СЕКУНД, ЧТОБЫ СЕСТЬ ЗА ПАРТУ! ===")
	
	await get_tree().create_timer(time_to_class).timeout
	if not lesson_active:
		print("Ты не успел на урок. Учитель злится.")
		# Тут можно накинуть штраф игроку
	
	# Начинаем урок
	await get_tree().create_timer(lesson_duration).timeout
	lesson_active = false
	bell_rung = false
	print("=== УРОК ЗАКОНЧИЛСЯ. ПЕРЕМЕНА ===")

func start_test():
	if not lesson_active: return
	print("=== КОНТРОЛЬНАЯ! ===")
	print("Вопрос: Сколько будет 5 * 5?")
	print("1) 20")
	print("2) 25")
	print("3) 30")
	# Логика ответа
