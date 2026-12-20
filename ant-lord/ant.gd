class_name Ant
extends CharacterBody3D

var target : Node3D
var next_location
var rng: RandomNumberGenerator


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	max_slides = 2

func set_target(target_node : Node3D) -> void:
	target = target_node

func ping() -> void:
	if target:
		var target_magnitude := target.global_position - global_position

		if target_magnitude.length() <=  AntConfig.arrive_distance:
			target = null
			return
		velocity = target_magnitude.normalized() * AntConfig.speed
	else:
		var randomX = rng.randf_range(- AntConfig.distance_to_walk,  AntConfig.distance_to_walk)
		var randomY = rng.randf_range(- AntConfig.distance_to_walk,  AntConfig.distance_to_walk)
		next_location = global_position + Vector3(randomX, 0.0, randomY)
		var direction = global_position.direction_to(next_location).normalized()
		velocity = direction *  AntConfig.speed

func _physics_process(delta: float) -> void:
	var jitter: float = AntConfig.jitter * (0.2 if target else 1.0)
	var step: Vector3 = velocity.rotated(Vector3.UP, rng.randf_range(-jitter, jitter))
	move_and_collide(step * delta)
