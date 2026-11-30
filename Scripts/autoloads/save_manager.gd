extends Node

## save all the information between runs

# coins: currency at home base
# scrap: currency during the run
signal coins_changed(total: int)
signal upgrade_changed(id: String, level: int)

var coins: int = 0
var tutorial_done := false
var upgrades: Dictionary = {}

func add_coins(amount: int) -> void:
	if amount <= 0: return
	coins += amount
	coins_changed.emit(coins)

func try_spend(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true

func get_upgrade_level(id: String) -> int: return upgrades.get(id, 0)
func set_upgrade_level(id: String, level: int) -> void:
	upgrades[id] = level
	upgrade_changed.emit(id, level)
