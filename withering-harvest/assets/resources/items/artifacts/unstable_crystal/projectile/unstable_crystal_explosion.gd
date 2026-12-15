extends AttackInstance

func attack() -> void:
	var targets:Array[Node2D] = get_overlapping_bodies()
	
	for target in targets:
		if target is Enemy:
			target.hit(damage)
			attack_hit.emit(target)
