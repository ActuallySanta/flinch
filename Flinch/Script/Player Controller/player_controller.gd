extends CharacterBody3D
class_name PlayerController

enum Players{
	PLAYER_ONE,
	PLAYER_TWO,
}

@export var curr_player : Players
@export var move_speed : float = 10.0;
@onready var input: PlayerInput = $Input

var can_move : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	input.dash_input.connect(_on_dash_input)
	input.jump_input.connect(_on_jump_input)
	input.parry_input.connect(_on_parry_input)
	input.crouch_input.connect(_on_crouch_input)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	velocity += get_gravity()*delta
	
	if(can_move):
		velocity.x = input.input_X*move_speed*delta
	
	move_and_slide()
	pass

func _on_dash_input():
	pass

func _on_attack_input():
	pass

func _on_parry_input():
	pass

func _on_crouch_input():
	pass

func _on_jump_input():
	pass
