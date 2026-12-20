extends Node

const PINGS_PER_TICK := 32

var rng := RandomNumberGenerator.new()
var ants: Array[Ant] = []
var next_index := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for ant in get_tree().get_nodes_in_group("ant"):
		ant.rng = rng
		ant.controller = self
		ants.append(ant)
		ant.set_target($Node3D)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	var count := ants.size()
	if count == 0:
		return
	for i in mini(PINGS_PER_TICK, count):
		if i < ants.size():
			ants[next_index].ping()
		next_index = (next_index + 1) % count

func ant_died(ant: Ant):
	if ants.has(ant):
		ants.remove_at(ants.find(ant))
