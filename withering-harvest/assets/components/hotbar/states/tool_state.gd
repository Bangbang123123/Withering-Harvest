class_name ToolHotbarState extends State

@export var tool:UsableItem

func enter() -> void:
	if not tool.stopped_use.is_connected(tool_stopped):
		tool.stopped_use.connect(tool_stopped)
	tool.activate()
func exit() -> void:
	if tool.stopped_use.is_connected(tool_stopped):
		tool.stopped_use.disconnect(tool_stopped)
	tool.stop()
func update(_delta:float) -> void: pass
func handle_input(event:InputEvent) -> void:
	tool.input(event)
func tool_stopped() -> void:
	state_machine.change_state(&"idle")
