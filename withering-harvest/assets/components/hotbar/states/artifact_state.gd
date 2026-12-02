class_name ArtifactHotbarState extends State

@export var artifact:UsableItem

func enter() -> void:
	if not artifact.stopped_use.is_connected(artifact_stopped):
		artifact.stopped_use.connect(artifact_stopped)
	artifact.activate()
func exit() -> void:
	if artifact.stopped_use.is_connected(artifact_stopped):
		artifact.stopped_use.disconnect(artifact_stopped)
	artifact.stop()
func update(_delta:float) -> void: pass
func handle_input(event:InputEvent) -> void:
	artifact.input(event)
func artifact_stopped() -> void:
	state_machine.change_state(&"idle")
