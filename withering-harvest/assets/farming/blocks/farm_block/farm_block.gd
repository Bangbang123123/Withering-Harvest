extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}

@export var world:World

var watering_can:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tscn").instantiate()
@export var texture: Sprite2D
var time_planted: float = 2
var state: FarmState = FarmState.EMPTY
var seed_planted:String

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
		texture.frame = floor(time_planted)
	
	if time_planted >= 5:
		texture.frame = 5
		time_planted = 2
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
				world.create_item_drop("Everbloom",5,global_position)
				world.create_item_drop("EverbloomSeeds",1,global_position)
				print("thoughts?")
			"EmberbloomSeeds":
				world.create_item_drop("Emberbloom",5,global_position)
				world.create_item_drop("EmberbloomSeeds",1,global_position)
			_:
				assert(false,"Invalid Seed")
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Harvest)
		return true
	elif state == FarmState.PLANTED and item == watering_can.item_resource:
		state = FarmState.WATERED
		return true
	return false
