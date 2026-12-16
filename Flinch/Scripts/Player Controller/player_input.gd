extends Node
class_name PlayerInput

@onready var player: PlayerController = $".."

var input_X : float

signal dash_input
signal attack_input
signal jump_input
signal parry_input
signal crouch_input
signal crouch_end_input

func _physics_process(delta: float) -> void:
	var _temp_X : int = 0
	
	if(player.curr_player == PlayerController.Players.PLAYER_ONE):
			if(Input.is_action_pressed("P1_LEFT")): _temp_X -=1;
			if(Input.is_action_pressed("P1_RIGHT")): _temp_X +=1;
			
			if(Input.is_action_just_pressed("P1_DASH")): dash_input.emit()
			if(Input.is_action_just_pressed("P1_CROUCH")): crouch_input.emit()
			if(Input.is_action_just_released("P1_CROUCH")):crouch_end_input.emit()
			if(Input.is_action_just_pressed("P1_ATTACK")): attack_input.emit()
			if(Input.is_action_just_pressed("P1_PARRY")): parry_input.emit()
			if(Input.is_action_just_pressed("P1_JUMP")): jump_input.emit()
			
	else: 	if(player.curr_player == PlayerController.Players.PLAYER_TWO):
			if(Input.is_action_pressed("P2_LEFT")): _temp_X -=1;
			if(Input.is_action_pressed("P2_RIGHT")): _temp_X +=1;
			
			if(Input.is_action_just_pressed("P2_DASH")): dash_input.emit()
			if(Input.is_action_just_pressed("P2_CROUCH")): crouch_input.emit()
			if(Input.is_action_just_released("P2_CROUCH")):crouch_end_input.emit()
			if(Input.is_action_just_pressed("P2_ATTACK")): attack_input.emit()
			if(Input.is_action_just_pressed("P2_PARRY")): parry_input.emit()
			if(Input.is_action_just_pressed("P2_JUMP")): jump_input.emit()
	input_X = _temp_X
