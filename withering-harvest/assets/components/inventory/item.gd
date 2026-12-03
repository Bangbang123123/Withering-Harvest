class_name Item extends Resource

# To add later: Armor, Consumable
enum Category {WEAPON, ARTIFACT, MATERIAL, CULTIVE, TOOL}

@export var name: String
@export var category:Category
@export var icon: Texture2D
@export_multiline var description: String
@export var max_stack:int = 64

@export var item_logic:PackedScene
