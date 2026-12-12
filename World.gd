extends Node3D

var money = 500
var wanted = 0
var in_jail = false
var tax_timer = 60.0

var ui_label_money: Label
var ui_label_tax: Label

func _ready():
	# Находим UI элементы
	ui_label_money = $UI/MoneyLabel
	ui_label_tax = $UI/TaxLabel
	update_ui()

func _process(delta):
	if in_jail:
		return
		
	# Таймер налогов
	tax_timer -= delta
	if tax_timer <= 0:
		pay_taxes()
		tax_timer = 60.0
	
	update_ui()

func pay_taxes():
	money -= 500
	print("Налоги уплачены. -500 рублей.")
	if money < 0:
		print("Долг по налогам! Полиция в пути.")
		go_to_jail()

func update_ui():
	if ui_label_money:
		ui_label_money.text = "Деньги: " + str(money) + " Р"
	if ui_label_tax:
		ui_label_tax.text = "Налоги через: " + str(int(tax_timer)) + " сек"

func steal_car():
	if in_jail: return
	wanted = 3
	print("Ты угнал машину! Полиция в пути.")
	await get_tree().create_timer(5.0).timeout
	if wanted > 0 and not in_jail:
		go_to_jail()

func go_to_jail():
	in_jail = true
	print("ТЫ В ТЮРЬМЕ. Штраф 1000Р")
	money -= 1000
	if money < 0: money = 0
	await get_tree().create_timer(2.0).timeout
	in_jail = false
	print("Ты вышел из тюрьмы. Деньги: ", money)
