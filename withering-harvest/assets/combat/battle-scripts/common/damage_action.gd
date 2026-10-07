class_name DamageAction

func act(source:BattleStats,target:BattleStats) -> void:
	target.health -= source.attack_flat * source.attack_mult
