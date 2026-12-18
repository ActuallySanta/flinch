extends Node3D
class_name MainGameScene

@export var stage : Stage
@export var round_over_wait_timer : float = 5.0
@export var rounds_to_win : int = 3
@export var countdown_interval_timer : float = 1.0
@export var player_one : PlayerController
@export var player_two:PlayerController

@onready var player_scores: Label = $"Game UI/Upper UI/HBoxContainer/Center UI Container/Player Scores"
@onready var countdown_text: Label = $"Game UI/VBoxContainer/Countdown Text"
@onready var winner_text: Label = $"Game UI/VBoxContainer/Winner Text"

@onready var p_1_stamina_bar: ProgressBar = $"Game UI/Upper UI/HBoxContainer/Player 1 Stamina/VBoxContainer/P1 Stamina Bar"
@onready var p_2_stamina_bar: ProgressBar = $"Game UI/Upper UI/HBoxContainer/Player 2 Stamina/VBoxContainer/P2 Stamina Bar"

var player_one_score : int = 0
var player_two_score : int = 0

var round_in_progress : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.round_end.connect(end_round)
	EventBus.stamina_use.connect(update_stamina_bars)
	EventBus.stamina_update.connect(update_stamina_bars)
	start_round(stage.stage_info)
	pass # Replace with function body.

var curr_stage : Stage

func end_round(_winner : PlayerController):
	print(str(_winner.curr_player) + " WINS!")
	
	round_in_progress = false;
	
	winner_text.text = str(PlayerController.Players.keys()[_winner.curr_player]) + " WINS!"
	winner_text.visible = true
	if(_winner == player_one):
		player_one_score +=1
	elif(_winner == player_two):
		player_two_score +=1
	
	player_scores.text = str(player_one_score) + " - " + str(player_two_score)
	
	player_one.can_move = false;
	player_two.can_move = false;
	
	await get_tree().create_timer(round_over_wait_timer).timeout
	
	winner_text.visible = false
	
	if(player_one_score >= rounds_to_win || player_two_score >= rounds_to_win):
		SceneTransition.go_to_main_menu()
	else:
		#Start the next round
		start_round(stage.stage_info)

func start_round(_info : StageInfo):
	player_one.velocity = Vector3.ZERO
	player_two.velocity = Vector3.ZERO
	
	player_one.can_move = false;
	player_two.can_move = false;
	
	player_one.position = _info.player_start_positions[0]
	player_two.position = _info.player_start_positions[1]
	
	countdown_text.visible = true
	
	for countdown in range(3,0,-1):
		countdown_text.text = str(countdown)
		await get_tree().create_timer(countdown_interval_timer).timeout
	
	countdown_text.text = "FIGHT"
	await get_tree().create_timer(countdown_interval_timer).timeout
	
	countdown_text.visible = false
	
	player_one.curr_cancel_stamina = player_one.max_cancel_stamina
	player_two.curr_cancel_stamina = player_two.max_cancel_stamina
	
	initialize_stamina_bars()
	
	player_one.can_move = true;
	player_two.can_move = true;
	
	round_in_progress = true
	pass

func initialize_stamina_bars():
	p_1_stamina_bar.max_value = player_one.max_cancel_stamina
	p_1_stamina_bar.value = p_1_stamina_bar.max_value
	
	p_2_stamina_bar.max_value = player_two.max_cancel_stamina
	p_2_stamina_bar.value = p_2_stamina_bar.max_value

func update_stamina_bars(_user:PlayerController):
	if(_user == player_one):
		p_1_stamina_bar.value = player_one.curr_cancel_stamina
	elif(_user == player_two):
		p_2_stamina_bar.value = player_two.curr_cancel_stamina
	pass
