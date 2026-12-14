class_name LaserBeam extends Projectile

@export var max_length := 1500.0
@export var turn_speed := 0.5
@export var tick_interval := 0.02
@export var duration := 2.5

var target_node: Player
var source_node: Enemy

@onready var raycast: RayCast2D = $RayCast2D
@onready var line: Line2D = $Line2D
@onready var hit_timer: Timer = $HitTimer

func _ready() -> void:
	raycast.target_position = Vector2(max_length, 0.0)
	raycast.enabled = true
	
	line.clear_points()
	line.add_point(Vector2.ZERO)
	line.add_point(Vector2.ZERO)
	
	hit_timer.wait_time = tick_interval
	hit_timer.one_shot = false
	hit_timer.timeout.connect(_on_hit_timer_timeout)
	hit_timer.start()
	
	get_tree().create_timer(duration).timeout.connect(queue_free)

func _process(_delta: float) -> void: pass
func _physics_process(delta: float) -> void:
	if !is_instance_valid(target_node):
		queue_free()
		return
	
	var desired_angle:float = (target_node.global_position - global_position).angle()
	rotation = rotate_toward(rotation, desired_angle, turn_speed * delta)
	
	raycast.force_raycast_update()
	var end_local:Vector2 = raycast.target_position
	if raycast.is_colliding():
		end_local = raycast.to_local(raycast.get_collision_point())
	
	line.set_point_position(1, end_local)

func _on_hit_timer_timeout() -> void:
	if !is_instance_valid(target_node) or !(target_node is Player):
		return
	
	var beam_end_global: Vector2 = to_global(line.get_point_position(1))
	var beam_vec: Vector2 = beam_end_global - global_position
	var beam_len: float = beam_vec.length()
	if beam_len <= 0.001:
		return
	
	var beam_dir: Vector2 = beam_vec / beam_len
	var to_player: Vector2 = target_node.global_position - global_position
	var proj: float = to_player.dot(beam_dir)
	
	# Check distance along beam (blocked by wall at beam_len) and perpendicular width
	if proj >= 0.0 and proj <= beam_len:
		var closest_point: Vector2 = global_position + beam_dir * proj
		var perp_dist: float = target_node.global_position.distance_to(closest_point)
		var hit_radius: float = line.width * 0.5 + 12.0 # Adjust 12.0 to match player radius
		
		if perp_dist <= hit_radius:
			print(damage)
			target_node.direct_hit(damage)

func hit() -> void: pass
