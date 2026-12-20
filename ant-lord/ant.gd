class_name Ant
extends Pickups

var target : Node3D
var next_location
var rng: RandomNumberGenerator
var controller : Node

@export var health := 10.0

func _ready() -> void:
	super()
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
		$MeshInstance3D.look_at(global_position + -target_magnitude.normalized(), Vector3.UP)
	else:
		var randomX = rng.randf_range(- AntConfig.distance_to_walk,  AntConfig.distance_to_walk)
		var randomY = rng.randf_range(- AntConfig.distance_to_walk,  AntConfig.distance_to_walk)
		next_location = global_position + Vector3(randomX, 0.0, randomY)
		var direction = global_position.direction_to(next_location).normalized()
		velocity = direction *  AntConfig.speed
		$MeshInstance3D.look_at(global_position + -direction, Vector3.UP)

func _free_physics(delta: float) -> void:
	var jitter: float = AntConfig.jitter * (0.2 if target else 1.0)
	var step: Vector3 = velocity.rotated(Vector3.UP, rng.randf_range(-jitter, jitter))
	move_and_collide(step * delta)
		


func _on_body_entered(body: Node3D) -> void:
	if body.name == "Rock":
		if body.velocity.y <= -1.0: health = 0.0
		#else: health -= 3.0
		if health <= 0.0:
			print("ant died")
			controller.call("ant_died", self)
			queue_free()
