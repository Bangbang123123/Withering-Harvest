extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		GlobalMenuManager.close_all()
		get_tree().change_scene_to_file("res://assets/combat/combat.tscn")
