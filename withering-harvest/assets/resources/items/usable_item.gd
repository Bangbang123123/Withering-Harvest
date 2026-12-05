@abstract class_name UsableItem extends Node2D

@warning_ignore("unused_signal") signal stopped_use
@warning_ignore("unused_signal") signal started_use

@abstract func activate() -> void
@abstract func stop() -> void
@abstract func input(event:InputEvent) -> void
