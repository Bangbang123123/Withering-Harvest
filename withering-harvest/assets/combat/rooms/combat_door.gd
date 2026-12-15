extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		GlobalMenuManager.close_all()
		GlobalSaveManager.save_game()
		get_tree().change_scene_to_file.call_deferred("res://assets/combat/combat.tscn")
