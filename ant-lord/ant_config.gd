extends Node

@export var speed := 0.75
@export var arrive_distance := 0.1
@export var distance_to_walk := 2.5
@export var jitter := 5
@export var max_health := 10.0
@export var max_hunger := 100.0
@export var hunger_rate := 1.0 # per second
@export var starve_damage := 0.5 # per second when hunger is 0
