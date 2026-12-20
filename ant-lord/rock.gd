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
	mouse_entered.connect(func(): hovering = true)
	mouse_exited.connect(func(): hovering = false)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and (hovering or held):
		held = not held

func _physics_process(delta: float) -> void:
	if held:
		var mouse_pos := get_viewport().get_mouse_position()
		var target := cam.project_position(mouse_pos, distance)
		velocity = ((target - global_position) * follow_speed).limit_length(max_speed)
	else:
		# Gravity
		if not is_on_floor():
			velocity += get_gravity() * delta
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * delta)

	move_and_slide()
