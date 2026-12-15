extends Node

const SAVE_PATH := "user://save_game.tres"

var _registered_storages: Dictionary[String,SaveableStorage] = {}
var _pending_storages: Dictionary[String,StorageSaveData] = {}
var _registered_farm_blocks: Dictionary[String,FarmBlock] = {}
var _pending_farm_blocks: Dictionary[String,FarmBlockSaveData] = {}
var flags: Dictionary[String,bool] = {}

func register_farm_block(block_id: String, block: FarmBlock) -> void:
	_registered_farm_blocks[block_id] = block
	if _pending_farm_blocks.has(block_id):
		block.apply_save_data(_pending_farm_blocks[block_id])
		_pending_farm_blocks.erase(block_id)

func unregister_farm_block(block_id: String, block: FarmBlock) -> void:
	if _registered_farm_blocks.get(block_id) == block:
		_registered_farm_blocks.erase(block_id)

func register_storage(storage_id: String, storage_node: SaveableStorage) -> void:
	assert(not storage_id.is_empty(), "Storage must have a non-empty storage_id")
	
	var old: Variant = _registered_storages.get(storage_id)
	assert(old == null or not is_instance_valid(old), "Storage id must be unique")
	_registered_storages[storage_id] = storage_node
	
	if _pending_storages.has(storage_id):
		_apply_to_storage(storage_node, _pending_storages[storage_id])
		_pending_storages.erase(storage_id)

func unregister_storage(storage_id: String) -> void:
	_registered_storages.erase(storage_id)

func save_game() -> Error:
	var save_data := GameSaveData.new()
	
	var previous := read_save_data()
	if previous: 
		save_data.storages = previous.storages.duplicate()
		save_data.farm_blocks = previous.farm_blocks.duplicate()
		save_data.flags = previous.flags.duplicate()
	for flag_id: String in flags:
		save_data.flags[flag_id] = flags[flag_id]
	
	for storage_id: String in _registered_storages:
		var storage: SaveableStorage = _registered_storages[storage_id]
		save_data.storages[storage_id] = storage.serialize_storage()
	
	for block_id: String in _registered_farm_blocks.keys():
		var block: FarmBlock = _registered_farm_blocks[block_id]
		if not is_instance_valid(block):
			_registered_farm_blocks.erase(block_id)
			continue
		save_data.farm_blocks[block_id] = block.serialize()
	
	var err := ResourceSaver.save(save_data, SAVE_PATH)
	_log_result("SAVE", err)
	return err

func read_save_data() -> GameSaveData:
	if not ResourceLoader.exists(SAVE_PATH): return null
	var loaded := ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	return loaded as GameSaveData

func load_game() -> Error:
	if not ResourceLoader.exists(SAVE_PATH): return ERR_FILE_NOT_FOUND
	
	var loaded := ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	if not (loaded is GameSaveData): return ERR_INVALID_DATA
	
	var save_data: GameSaveData = loaded
	_pending_storages = save_data.storages.duplicate()
	
	flags = save_data.flags.duplicate()
	
	for storage_id: String in save_data.storages:
		if _registered_storages.has(storage_id):
			var node: Variant = _registered_storages[storage_id]
			if is_instance_valid(node):
				_apply_to_storage(node, save_data.storages[storage_id])
				_pending_storages.erase(storage_id)
	
	_pending_farm_blocks = save_data.farm_blocks.duplicate()
	for block_id: String in save_data.farm_blocks:
		var block: Variant = _registered_farm_blocks.get(block_id)
		if is_instance_valid(block):
			block.apply_save_data(save_data.farm_blocks[block_id])
			_pending_farm_blocks.erase(block_id)
	
	_log_result("LOAD", OK)
	return OK

func _log_result(action: String, err: Error) -> void:
	var full_path := ProjectSettings.globalize_path(SAVE_PATH)
	var status := "SUCCESS" if err == OK else "FAILED"
	var line := "[SaveManager][%s][%s] path=\"%s\" (%s) | error=%s (%d)" % [
		action,
		status,
		full_path,
		SAVE_PATH,
		error_string(err),
		err
	]
	
	if err == OK:
		print(line)
	else:
		push_warning(line)

func _apply_to_storage(storage: SaveableStorage, storage_data: StorageSaveData) -> void:
	storage.apply_storage_data(storage_data)

func has_save() -> bool:
	return ResourceLoader.exists(SAVE_PATH)

func delete_save() -> void:
	flags.clear()
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)

func set_flag(flag_id: String, value: bool = true) -> void:
	flags[flag_id] = value

func has_flag(flag_id: String) -> bool:
	return flags.get(flag_id, false)
