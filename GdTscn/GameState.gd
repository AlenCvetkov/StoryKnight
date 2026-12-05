extends Node

signal coins_changed(amount: int)

var has_golden_key: bool = false
var door_unlocked: bool = false
var coins: int = 0
var damage_bonus: int = 0
var armor_bonus: int = 0
var damage_upgrade_purchased: bool = false
var armor_upgrade_purchased: bool = false


func add_coin() -> void:
	coins += 1
	coins_changed.emit(coins)

func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true
