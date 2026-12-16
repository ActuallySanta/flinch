extends Node3D
class_name Stage

@export var stage_info : StageInfo
@onready var right_world_bound: StaticBody3D = $"Right World Bound"
@onready var left_world_bound: StaticBody3D = $"Left World Bound"
@onready var player_2_spawn_pos: Node3D = $"Player 2 Spawn Pos"
@onready var player_1_spawn_pos: Node3D = $"Player 1 Spawn Pos"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stage_info.world_bound_left = left_world_bound.position.x
	stage_info.world_bound_right = right_world_bound.position.x
	
	stage_info.player_start_positions[0] = player_1_spawn_pos.position
	stage_info.player_start_positions[1] = player_2_spawn_pos.position
	
	stage_info.player_start_distance = player_2_spawn_pos.position.x - player_1_spawn_pos.position.x
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
