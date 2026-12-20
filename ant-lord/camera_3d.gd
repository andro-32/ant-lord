extends Camera3D

var min_zoom = 0.5
var max_zoom = 10.0
var camera_speed = 5.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			global_position.y -= 0.5
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			global_position.y += 0.5
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("left", "right", "up", "down")
	var direction := Vector3(input_dir.x, 0.0, input_dir.y)
	
	global_position += direction * camera_speed * delta
	global_position.y = clamp(global_position.y, min_zoom, max_zoom)
