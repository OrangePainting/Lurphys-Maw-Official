class_name UpgradeApplier

## apply all the saved upgrade levels to the player, grab from upgrade catalog.gd

## "stat": max health, speed, etc.
## "mode": add (+ 5), multiply * (1.08)
## "level_amount": how much to add / multiply per level

static func apply_to(player: Object) -> void:
	for upgrade in UpgradeCatalog.ALL:
		if not upgrade.has("stat"): print("upgrade does not have stat"); continue;
		
		var level := SaveManager.get_upgrade_level(upgrade["id"])
		var stat: String = String(upgrade["stat"])
		if not (stat in player):
			push_warning("no property %s found in %s" % [stat, player])
			continue
		
		var base_key := "upgrade_base_" + stat
		if not player.has_meta(base_key): player.set_meta(base_key, player.get(stat))
		var current = player.get_meta(base_key)
		var level_amount: float = upgrade.get("level_amount", 0.0)
		var value: float
		
		match String(upgrade.get("mode", "add")):
			"multiply": value = float(current) * pow(level_amount, level)
			_: value = float(current) + level_amount * level
		
		if typeof(current) == TYPE_INT: player.set(stat, roundi(value))
		else: player.set(stat, value)
