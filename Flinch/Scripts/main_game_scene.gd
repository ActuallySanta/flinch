extends Node3D
class_name MainGameScene

@export var stage : Stage
@export var round_over_wait_timer : float = 5.0
@export var countdown_interval_timer : float = 1.0
@export var player_one : PlayerController
@export var player_two:PlayerController

@onready var player_scores: Label = $"Game UI/Upper UI/VBoxContainer/Player Scores"

var player_one_score : int = 0
var player_two_score : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.round_end.connect(end_round)
	
	start_round(stage.stage_info)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
var curr_stage : Stage

func end_round(_winner : PlayerController):
	print(str(_winner.curr_player) + " WINS!")
	
	if(_winner == player_one):
		player_one_score +=1
	elif(_winner == player_two):
		player_two_score +=1
	
	player_scores.text = str(player_one_score) + " - " + str(player_two_score)
	
	await get_tree().create_timer(round_over_wait_timer).timeout
	#Start the next round
	start_round(stage.stage_info)

func start_round(_info : StageInfo):
	player_one.velocity = Vector3.ZERO
	player_two.velocity = Vector3.ZERO
	
	player_one.can_move = false;
	player_two.can_move = false;
	
	player_one.position = _info.player_start_positions[0]
	player_two.position = _info.player_start_positions[1]
	
	for countdown in range(3,0,-1):
		await get_tree().create_timer(countdown_interval_timer).timeout
		print(countdown)
	
	player_one.can_move = true;
	player_two.can_move = true;
	pass
