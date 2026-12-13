class_name GameSaveData extends Resource

@export var version: int = 1
@export var storages: Dictionary[String,StorageSaveData] = {}
