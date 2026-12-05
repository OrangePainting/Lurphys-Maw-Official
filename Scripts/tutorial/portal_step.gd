class_name PortalStep extends TutorialStep

func start_work() -> void:
	tutorial.portal.enabled = true
	tutorial.portal.interacted.connect(on_portal_interacted)

func stop_work() -> void:
	if tutorial.portal.interacted.is_connected(on_portal_interacted):
		tutorial.portal.interacted.disconnect(on_portal_interacted)

func on_portal_interacted() -> void:
	finish()
