class_name DashStep extends CountStep

# step 2 of tutorial, dash at least twice

func get_event_signal() -> Signal:
	return tutorial.player.dash_started
