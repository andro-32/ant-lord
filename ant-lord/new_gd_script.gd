extends AnimatableBody3D

@export var size : Vector2
@export var noise : Texture2D
@export var height_intensity := 1.0
@export var resolution := 1.0
@export var normal : Texture2D

var mesh : MeshInstance3D
var array_mesh : ArrayMesh
var vertices = PackedVector3Array()
var uv = PackedVector2Array()
var normals = PackedVector3Array()
var image : Image

func add_position(pos: Vector3):
	if !mesh:
		mesh = MeshInstance3D.new()
		add_child(mesh)
	if !array_mesh:
		array_mesh = ArrayMesh.new()
	
	vertices.push_back(pos)
	vertices.push_back(Vector3(pos.x+resolution, get_height(Vector2(pos.x+resolution,pos.z),image), pos.z))
	vertices.push_back(Vector3(pos.x+resolution, get_height(Vector2(pos.x+resolution,pos.z+resolution),image), pos.z+resolution))
	vertices.push_back(Vector3(pos.x+resolution, get_height(Vector2(pos.x+resolution,pos.z+resolution),image), pos.z+resolution))
	vertices.push_back(Vector3(pos.x, get_height(Vector2(pos.x,pos.z+resolution),image), pos.z+resolution))
	vertices.push_back(pos)
	
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	uv.push_back(Vector2(pos.x * (1.0/image.get_width()),pos.z * (1.0/image.get_height())))
	
	normals.push_back(Vector3(0.0,pos.y,0.0))
	normals.push_back(Vector3(0.0,get_height(Vector2(pos.x+resolution,pos.z),image),0.0))
	normals.push_back(Vector3(0.0,get_height(Vector2(pos.x+resolution,pos.z+resolution),image),0.0))
	normals.push_back(Vector3(0.0,get_height(Vector2(pos.x+resolution,pos.z+resolution),image),0.0))
	normals.push_back(Vector3(0.0,get_height(Vector2(pos.x,pos.z+resolution),image),0.0))
	normals.push_back(Vector3(0.0,pos.y,0.0))

func get_height(pos: Vector2i, texture: Image):
	var brightness := 0.0
	if noise is NoiseTexture2D:
		brightness = noise.noise.get_noise_2d(pos.x,pos.y)
	else:
		var col := texture.get_pixel(pos.x % texture.get_width(),pos.y % texture.get_height())
		brightness = (col.r + col.g + col.b) / 3.0
	return brightness * height_intensity

func generate(position: Vector2) -> void:
	if noise == null:
		print("texture2d is null");
		noise = NoiseTexture2D.new()
		noise.noise = FastNoiseLite.new()
		noise.noise.noise_type = FastNoiseLite.NoiseType.TYPE_CELLULAR
		noise.noise.seed = Time.get_unix_time_from_system()
		normal = noise.duplicate()
		normal.as_normal_map = true
	if noise.get_image() == null and noise is NoiseTexture2D:
		while noise.get_image() == null:
			await(get_tree().create_timer(0.5).timeout)
	if normal == null: normal = noise
	
	
	image = noise.get_image()
	image.decompress()
	
	for x in range(size.x):
		for z in range(size.y):
			add_position(Vector3(x*resolution + (position.x * size.x * resolution),get_height(Vector2i(x*resolution + (position.x * size.x * resolution),z*resolution + (position.y * size.y * resolution)),image),z*resolution + (position.y * size.y * resolution)))
			#if col.pos.z != 0.0:
				#var bmesh = BoxMesh.new()
				#var meshinstance := MeshInstance3D.new()
				#var shader := preload("res://colour.tres").duplicate()
				#shader.set_shader_parameter("colour",col)
				#bmesh.material = shader
				#meshinstance.mesh = bmesh
				#add_child(meshinstance)
				#meshinstance.position = Vector3(x,brightness * height_intensity,z)
			#await(get_tree().process_frame)
	print("finish")
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_NORMAL] = normals
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	array_mesh.regen_normal_maps()
	$CollisionShape3D.shape = array_mesh.create_trimesh_shape()
	mesh.mesh = array_mesh
	
	#var shader := preload("res://colour.tres")
	#shader.set_shader_parameter("noise",noise)
	#shader.set_shader_parameter("use_texture",!noise is NoiseTexture2D)
	#shader.set_shader_parameter("normalmap",normal)
	#shader.set_shader_parameter("resolution",float(resolution))
	#mesh.material_override = shader

func _ready() -> void:
	for x in range(0,1):
		for y in range(0,1):
			await(generate(Vector2(x,y)))
