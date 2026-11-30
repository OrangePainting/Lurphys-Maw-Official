class_name UpgradeApplier

## apply all the saved upgrade levels to the player, grab from upgrade catalog.gd

## "stat": max health, speed, etc.
## "mode": add (+ 5), multiply * (1.08)
## "level_amount": how much to add / multiply per level

static func apply_to(player: Object) -> void:
	for upgrade in UpgradeCatalog.ALL:
		if not upgrade.has("stat"): print("upgrade does not have stat"); continue;
		
		var level := SaveManager.get_upgrade_level(upgrade["id"])
		if level <= 0: continue
		
		var stat: String = String(upgrade["stat"])
		if not (stat in player):
			push_warning("no property %s found in %s" % [stat, player])
			continue
		
		var current = player.get(stat)
		var level_amount: float = upgrade.get("level_amount", 0.0)
		var value: float
		
		match String(upgrade.get("mode", "add")):
			"multiply": value = float(current) * pow(level_amount, level)
			_: value = float(current) + level_amount * level
		
		if typeof(current) == TYPE_INT: player.set(stat, roundi(value))
		else: player.set(stat, value)
