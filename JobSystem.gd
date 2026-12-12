extends Node

var current_job = ""
var salary = 0
var work_timer = 0.0
var is_working = false

func start_job(job_name, job_salary):
	current_job = job_name
	salary = job_salary
	is_working = true
	work_timer = 0.0
	print("Ты устроился на работу: ", job_name, " (ЗП: ", salary, " в час)")

func stop_job():
	is_working = false
	current_job = ""
	salary = 0
	print("Ты уволился.")

func _process(delta):
	if is_working:
		work_timer += delta
		# Каждые 10 секунд (для теста) начисляем 100 рублей
		if work_timer >= 10.0:
			work_timer = 0.0
			var earned = int(salary / 60) # Примерно за минуту
			get_parent().money += earned
			print("Зарплата: +", earned, " Р")
