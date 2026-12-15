class_name GameSaveData extends Resource

@export var version: int = 1
@export var storages: Dictionary[String,StorageSaveData] = {}
@export var farm_blocks: Dictionary[String,FarmBlockSaveData] = {}
@export var flags: Dictionary[String,bool] = {}
