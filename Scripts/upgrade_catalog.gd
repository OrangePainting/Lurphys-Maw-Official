class_name UpgradeCatalog
## PLACEHOLDER list of upgrades
## Cost of the next level = base_cost + cost_step * current_level.
## "stat": player property
## "mode": add, multiply
## "level_amount": amount per level


const ALL: Array[Dictionary] = [
	{
		"id": &"extra_dash",
		"name": "Extra Dash Charge",
		"description": "Hold one more dash charge.",
		"max_level": 2,
		"base_cost": 50,
		"cost_step": 75,
		"stat": &"dash_max_charges",
		"mode": "add",
		"level_amount": 1.0
	},
	{
		"id": &"swim_speed",
		"name": "Stronger Fins",
		"description": "Swim faster.",
		"max_level": 3,
		"base_cost": 30,
		"cost_step": 30,
		"stat": &"speed",
		"mode": "multiply",
		"level_amount": 1.1
	},
	{
		"id": &"max_oxygen",
		"name": "Bigger Tank",
		"description": "More max oxygen.",
		"max_level": 5,
		"base_cost": 40,
		"cost_step": 40,
		"stat": &"max_health",
		"mode": "add",
		"level_amount": 100
	},
]
