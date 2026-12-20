class_name Pickups
extends CharacterBody3D

@export var follow_speed := 15.0
@export var max_speed := 30.0
@export var friction := 10.0

var cam: Camera3D
var held := false
var distance := 1.0
var hovering := false

func _ready() -> void:
	cam = get_viewport().get_camera_3d()
	print("ready, cam = ", cam, " pickable = ", input_ray_pickable)
	mouse_entered.connect(func(): hovering = true; print("hover on"))
	mouse_exited.connect(func(): hovering = false; print("hover off"))

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and (hovering or held):
		print("pick me")
		held = not held

func _physics_process(delta: float) -> void:
	if held:
		var mouse_pos := get_viewport().get_mouse_position()
		var target_pos := cam.project_position(mouse_pos, distance)
		velocity = ((target_pos - global_position) * follow_speed).limit_length(max_speed)
		move_and_slide()
	else:
		_free_physics(delta)

func _free_physics(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	velocity.z = move_toward(velocity.z, 0.0, friction * delta)
	move_and_slide()
