class_name RunConfig extends Resource

## Hold data that describes a roguelite run. Different run types would made different resource files

@export_range(1, 50) var max_depth: int = 5

@export_group("Difficulty")
@export var enemy_health_increase_per_level := 0.15 ## + 15% health per level cleared
@export var enemy_damage_increase_per_level := 0.10 ## + 10% damage per level cleared

@export var start_level: Level # optional starting level we make ourselves, if it's empty then just generate it
# i currently have the idea that scrap collected during the run turns into a different currency at home base, but I don't know the conversion rate, so it's 1 for now
@export var scrap_conversion_rate = 1

# when the run ends, how much scrap do we collect based on the run's outcome
@export_range(0.0, 1.0) var save_scrap_win: float = 1.0
@export_range(0.0, 1.0) var save_scrap_death: float = 0.5
@export_range(0.0, 1.0) var save_scrap_abandon: float = 0.5

func save_scrap_rate(outcome: String) -> float:
	match outcome:
		"win": return save_scrap_win
		"death": return save_scrap_death
		"abandon": return save_scrap_abandon
		
	return 0.0
