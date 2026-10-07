@abstract class_name Item extends Resource

@export var name: String
@export var icon: Texture2D
@export_multiline var description: String
@export var stackable: bool

@abstract func use() -> void
