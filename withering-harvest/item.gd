@abstract
class_name Item extends Resource

@export var id: int
@export var nome: String
@export var icone: Texture2D
@export_multiline var descricao: String
@export var empilhavel: bool

@abstract
func usar() -> void
