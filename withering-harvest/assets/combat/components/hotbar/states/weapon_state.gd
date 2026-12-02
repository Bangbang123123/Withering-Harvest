class_name WeaponHotbarState extends State

@export var weapon:UsableItem

func enter() -> void:
	if not weapon.stopped_use.is_connected(weapon_stopped):
		weapon.stopped_use.connect(weapon_stopped)
	weapon.activate()
func exit() -> void:
	if weapon.stopped_use.is_connected(weapon_stopped):
		weapon.stopped_use.disconnect(weapon_stopped)
	weapon.stop()
func update(_delta:float) -> void: pass
func handle_input(event:InputEvent) -> void:
	weapon.input(event)
func weapon_stopped() -> void:
	state_machine.change_state(&"idle")
