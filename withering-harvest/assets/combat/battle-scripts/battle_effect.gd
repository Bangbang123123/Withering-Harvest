@abstract class_name BattleEffect extends Resource

@export var name:String

@abstract func check_effect(source:BattleStats,target:BattleStats) -> void
@abstract func remove_effect(source:BattleStats,target:BattleStats) -> void
