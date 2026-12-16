extends Node

@export var round_over_wait_timer : float
var curr_stage : Stage
func end_round(_loser : PlayerController):
	print(str(_loser.curr_player) + " WINS!")
	
	await get_tree().create_timer(round_over_wait_timer).timeout
	reset_stage(curr_stage.stage_info)
	pass

func reset_stage(_stage_info:StageInfo):
	pass
