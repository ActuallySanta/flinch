extends CharacterBody3D
class_name PlayerController

enum Players{
	PLAYER_ONE,
	PLAYER_TWO,
}

enum AnimStates
{
	IDLE,
	WALK,
	IN_AIR,
	CROUCH,
	ATTACK,
	PARRY,
	HURT,
	DEAD
}

const MAX_SPEED : float = 15.00

@export var curr_player : Players
@export_category("ANIMATION")
@export var curr_anim : AnimStates = AnimStates.IDLE
@export var anim_blend_speed : int = 15

@export_category("MOVEMENT VALUES")
@export var move_speed : float = 5.0;
@export var jump_downforce : float = 1.0
@export var downforce_start_value : float = 1.5
@export var jump_speed : float = 30.0;
@export var dash_speed : float = 50.0;
@export var ground_dash_decay : float = 0.15
@export var air_dash_decay : float = 0.05 

@onready var visual: Node3D = $Visual
@onready var animation_tree: AnimationTree = $Visual/AnimationTree
@onready var input: PlayerInput = $Input

var can_move : bool = true
var is_dashing : bool = false

var facing_direction : float = 0

var walk_val :float = 0
var in_air_val : float = 0
var crouch_val : float = 0

var other_player : PlayerController

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	other_player = find_other_player()
	
	input.dash_input.connect(_on_dash_input)
	input.jump_input.connect(_on_jump_input)
	input.parry_input.connect(_on_parry_input)
	input.crouch_input.connect(_on_crouch_input)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	set_anim_state()
	update_anim_tree()
	pass

func _physics_process(delta: float) -> void:
	
	determine_anim(delta)
	
	#Make sure the players always face each other
	if(other_player.position.x < position.x):
		rotation.y = 180
	else:
		rotation.y = 0
	
	velocity += get_gravity()*delta
	
	
	#Make the gravity increase on the way down only
	if(!is_on_floor()):
		velocity.y -= jump_downforce
	
	if(can_move && !is_dashing):
		if(is_on_floor()): #Make it so that you can't move in air but you can still change dash direction
			velocity.x = input.input_X*move_speed
		if(input.input_X != 0): facing_direction = input.input_X
		
	if(!is_dashing):
		velocity.x = clampf(velocity.x,-MAX_SPEED,MAX_SPEED)
	else: #Decay the dash until it is under the max speed
		if(is_on_floor()):
			velocity.x = lerpf(velocity.x,MAX_SPEED,ground_dash_decay)
		else:
			velocity.x = lerpf(velocity.x,MAX_SPEED,air_dash_decay)
		
		#To avoid constantly decaying, add a cut off point
		if(absf(velocity.x) <= MAX_SPEED+0.1):
			velocity.x = MAX_SPEED
			is_dashing = false
	
	move_and_slide()
	pass

func _on_dash_input():
	if(is_dashing): return
	is_dashing = true
	velocity.x = (facing_direction*dash_speed)

func _on_attack_input():
	pass

func _on_parry_input():
	pass

func _on_crouch_input():
	pass

func _on_jump_input():
	if(is_on_floor()):
		velocity.y = jump_speed
	pass

func set_anim_state():
	if(!is_on_floor()):
		curr_anim = AnimStates.IN_AIR
		return
	
	if(velocity.x >0.1 || velocity.x <-0.1):
		curr_anim = AnimStates.WALK
	else:
		curr_anim = AnimStates.IDLE

func determine_anim(delta :float):
	match curr_anim:
		AnimStates.IDLE:
			walk_val = lerpf(walk_val,0,anim_blend_speed*delta)
			in_air_val = lerpf(in_air_val,0,anim_blend_speed*delta)
			crouch_val = lerpf(crouch_val,0,anim_blend_speed*delta)
		AnimStates.WALK:
			walk_val = lerpf(walk_val,1,anim_blend_speed*delta)
			in_air_val = lerpf(in_air_val,0,anim_blend_speed*delta)
			crouch_val = lerpf(crouch_val,0,anim_blend_speed*delta)
		AnimStates.IN_AIR:
			walk_val = lerpf(walk_val,0,anim_blend_speed*delta)
			in_air_val = lerpf(in_air_val,1,anim_blend_speed*delta)
			crouch_val = lerpf(crouch_val,0,anim_blend_speed*delta)
		AnimStates.CROUCH:
			walk_val = lerpf(walk_val,0,anim_blend_speed*delta)
			in_air_val = lerpf(in_air_val,0,anim_blend_speed*delta)
			crouch_val = lerpf(crouch_val,1,anim_blend_speed*delta)

func update_anim_tree():
	animation_tree["parameters/IdleToWalk/blend_amount"] = walk_val
	animation_tree["parameters/WalkToJump/blend_amount"] = in_air_val
	animation_tree["parameters/JumpToCrouch/blend_amount"] = crouch_val
	pass
	
func find_other_player() -> PlayerController:
	var _players : Array[Node] = get_tree().get_nodes_in_group("Players")
	
	for player in _players:
		if(player != self):
			return player as PlayerController
	return null
	
