extends Enemy

@export var mine_scene: PackedScene
@export var mine_timer: Timer
@export var trigger_distance: float = 400.0
@export var mine_interval: float = 1.5

var target_direction: Vector2
var target_distance: float
var is_dropping_mines: bool = false

@export var wander_interval_min: float = 3.0
@export var wander_interval_max: float = 5.0

var wander_direction: Vector2 = Vector2.ZERO
var wander_time_left: float = 0.0

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health
	loot_table = [
		{ "name": &"SoulCrystal", "chance": 0.4, "min": 1, "max": 2 },
		{ "name": &"EmberbloomSeeds", "chance": 0.1, "min": 1, "max": 1 },
	]

	if mine_timer:
		mine_timer.one_shot = false
		mine_timer.wait_time = mine_interval
		if not mine_timer.timeout.is_connected(_on_mine_timer_timeout):
			mine_timer.timeout.connect(_on_mine_timer_timeout)

func _physics_process(delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		_stop_mine_clock()
		death()
		return

	if is_dead:
		velocity = Vector2.ZERO
		_stop_mine_clock()
		move_and_slide()
		return

	_update_wander(delta)
	velocity = wander_direction * battle_stats.move_speed
	if wander_direction.x != 0.0:
		$Sprite2D.flip_h = wander_direction.x < 0.0
	if animation_player and not animation_player.is_playing():
		animation_player.play(&"idle")

	if target:
		target_distance = global_position.distance_to(target.global_position)
		if target_distance <= trigger_distance:
			_start_mine_clock()
		else:
			_stop_mine_clock()
	else:
		_stop_mine_clock()

	move_and_slide()

func _update_wander(delta: float) -> void:
	wander_time_left -= delta
	if wander_time_left <= 0.0 or get_slide_collision_count() > 0:
		wander_direction = Vector2.from_angle(randf_range(0.0, TAU))
		wander_time_left = randf_range(wander_interval_min, wander_interval_max)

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
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.WormEnemyDropingExplosiveFruit)
	mine.global_position = global_position
	mine.speed = 0.0
	mine.source = self
	mine.damage *= battle_stats.attack_base
	get_parent().add_child(mine)
	await get_tree().create_timer(1.2).timeout
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
