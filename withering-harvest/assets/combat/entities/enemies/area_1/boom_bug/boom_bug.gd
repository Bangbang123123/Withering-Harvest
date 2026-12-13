extends Enemy

@export var mine_scene: PackedScene
@export var mine_timer: Timer
@export var trigger_distance: float = 400.0
@export var mine_interval: float = 1.5

var target_direction: Vector2
var target_distance: float
var is_dropping_mines: bool = false

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health
	loot_table = [
		{ "name": &"SoulCrystal", "chance": 0.9, "min": 2, "max": 4 },
		{ "name": &"EmberbloomSeeds", "chance": 0.2, "min": 1, "max": 3 },
	]

	if mine_timer:
		mine_timer.one_shot = false
		mine_timer.wait_time = mine_interval
		if not mine_timer.timeout.is_connected(_on_mine_timer_timeout):
			mine_timer.timeout.connect(_on_mine_timer_timeout)

func _physics_process(_delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		_stop_mine_clock()
		death()
		return

	if not target or is_dead:
		velocity = Vector2.ZERO
		_stop_mine_clock()
		move_and_slide()
		return

	var to_target: Vector2 = target.global_position - global_position
	target_distance = to_target.length()
	target_direction = to_target.normalized()

	$Sprite2D.flip_h = sign(target_direction.x) < 0

	# Always run toward the player while alive
	velocity = target_direction * battle_stats.move_speed
	if animation_player and not animation_player.is_playing():
		animation_player.play(&"idle")

	# Start/keep the clock running when within x distance, stop it if out of range
	if target_distance <= trigger_distance:
		_start_mine_clock()
	else:
		_stop_mine_clock()

	move_and_slide()

func _start_mine_clock() -> void:
	if not mine_timer or is_dropping_mines:
		return
	is_dropping_mines = true
	mine_timer.wait_time = mine_interval
	mine_timer.start()
	_spawn_mine()

func _stop_mine_clock() -> void:
	if not is_dropping_mines:
		return
	is_dropping_mines = false
	if mine_timer:
		mine_timer.stop()

func _on_mine_timer_timeout() -> void:
	if is_dead or not mine_scene:
		return
	
	if target and global_position.distance_to(target.global_position) > trigger_distance:
		_stop_mine_clock()
		return

	_spawn_mine()

func _spawn_mine() -> void:
	var mine: Projectile = mine_scene.instantiate()
	mine.global_position = global_position
	mine.speed = 0.0
	mine.source = self
	mine.damage *= battle_stats.attack_base
	get_parent().add_child(mine)
