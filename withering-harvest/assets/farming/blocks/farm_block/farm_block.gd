extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}

@export var world:World
@export var grow_time: float = 20.0
var watering_can:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tscn").instantiate()
@export var texture: Sprite2D
var time_planted: float = 2
var state: FarmState = FarmState.EMPTY
var seed_planted:String
var save_id: String = ""

func _ready() -> void:
	save_id = "farm_%d_%d" % [int(global_position.x), int(global_position.y)]
	GlobalSaveManager.register_farm_block(save_id, self)

func _exit_tree() -> void:
	GlobalSaveManager.unregister_farm_block(save_id, self)

func serialize() -> FarmBlockSaveData:
	var data := FarmBlockSaveData.new()
	data.state = state
	data.seed_planted = seed_planted
	data.time_planted = time_planted
	return data

func apply_save_data(data: FarmBlockSaveData) -> void:
	if data == null: return
	state = data.state as FarmState
	seed_planted = data.seed_planted
	time_planted = data.time_planted
	refresh_visual()

func refresh_visual() -> void:
	match seed_planted:
		"EverbloomSeeds":
			texture.texture = load("res://assets/farming/blocks/farm_block/farming_block_everbloom.png")
		"EmberbloomSeeds":
			texture.texture = load("res://assets/farming/blocks/farm_block/farming_block_emberbloom.png")
	match state:
		FarmState.EMPTY: texture.frame = 0
		FarmState.PLANTED: texture.frame = 1
		FarmState.WATERED: texture.frame = 2 + int(clampf(time_planted / grow_time, 0.0, 0.999) * 3.0)
		FarmState.READY: texture.frame = 5

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
		
		var progress: float = clampf(time_planted / grow_time, 0.0, 0.999)
		texture.frame = 2 + int(progress * 3.0)
	
	if time_planted >= grow_time:
		texture.frame = 5
		time_planted = 0
		state = FarmState.READY

func is_interactible(_item: ItemResource) -> bool:
	return !(state == FarmState.WATERED)

func interact(item: ItemResource) -> bool:
	if state == FarmState.EMPTY and item and item.category == ItemResource.Category.CULTIVE:
		texture.frame = 1
		state = FarmState.PLANTED
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Planting)
		seed_planted = item.name
		
		match seed_planted:
			"EverbloomSeeds":
				texture.texture = load("res://assets/farming/blocks/farm_block/farming_block_everbloom.png")
			"EmberbloomSeeds":
				texture.texture = load("res://assets/farming/blocks/farm_block/farming_block_emberbloom.png")
			_:
				assert(false,"Invalid Seed")
		return true
	elif state == FarmState.READY:
		texture.frame = 0
		state = FarmState.EMPTY
		match seed_planted:
			"EverbloomSeeds":
				world.create_item_drop("Everbloom",1,global_position)
			"EmberbloomSeeds":
				world.create_item_drop("Emberbloom",1,global_position)
			_:
				assert(false,"Invalid Seed")
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Harvest)
		return true
	elif state == FarmState.PLANTED and item == watering_can.item_resource:
		state = FarmState.WATERED
		return true
	return false
