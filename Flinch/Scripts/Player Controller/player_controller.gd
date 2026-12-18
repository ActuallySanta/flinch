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
	REVERSE_WALK,
	IN_AIR,
	CROUCH,
	ATTACK,
	PARRY,
	HURT,
	DEAD
}

const MAX_SPEED : float = 15.00
## The slash animation the Attack One Shot plays; when it finishes the attack ends.
const ATTACK_ANIMATION : StringName = &"slash"

@export var curr_player : Players
@export_category("ANIMATION")
@export var curr_anim : AnimStates = AnimStates.IDLE

@export_category("MOVEMENT VALUES")
@export var move_speed : float = 5.0;
@export var jump_downforce : float = 1.0
@export var downforce_start_value : float = 1.5
@export var jump_speed : float = 25.0;
@export var dash_speed : float = 50.0;
@export var ground_dash_decay : float = 0.15
@export var air_dash_decay : float = 0.05 

@export_category("COMBAT")
## Seconds the attacker can't move or attack after being parried.
@export var parry_stun_time : float = 1.2
## Seconds a player can't move, attack or parry after a parry that caught
## nothing. This is the opening the other player gets to punish a guessed parry,
## so it should cover their reaction time plus the attack's startup.
@export var parry_whiff_recovery : float = 0.6
@export var hurtbox : Hurtbox
## Every ParryHurtbox this player has (the body one and the sword one).
## They all open and close together as a single parry window.
@export var parry_hurtboxes : Array[ParryHurtbox] = []
@export var hitbox : Hitbox

@export_category("CANCELLING MECHANIC")
@export var max_cancel_stamina : int = 6
@export var cancel_stamina_refill_rate : float = 3
@onready var curr_cancel_stamina : int = max_cancel_stamina

@onready var visual: Node3D = $Visual
@onready var animation_tree: AnimationTree = $Visual/AnimationTree
@onready var input: PlayerInput = $Input
@onready var cancel_recharge_timer: Timer = $"Cancel Recharge Timer"

var can_move : bool = true
var is_dashing : bool = false
## True from the start of an attack until the hitbox emits `ended`.
## Kept apart from can_move so an attack ending can't unlock the round countdown.
var is_attack_locked : bool = false

## True while locked out of acting: staggered by a parry, or recovering from a missed one.
var is_stunned : bool = false
var _stun_timer : SceneTreeTimer

var facing_direction : float = 0
## Which way the body faces on X, set by the face-the-other-player logic: 1 = +X, -1 = -X.
var facing_sign : float = 1.0

var other_player : PlayerController

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	other_player = find_other_player()
	
	input.dash_input.connect(_on_dash_input)
	input.jump_input.connect(_on_jump_input)
	input.parry_input.connect(_on_parry_input)
	input.attack_input.connect(_on_attack_input)
	input.crouch_input.connect(_on_crouch_input)
	input.crouch_end_input.connect(_on_crouch_end_input)

	hurtbox.hurt.connect(_on_hurt)
	for _parry_box in parry_hurtboxes:
		_parry_box.parried.connect(_on_parried_attack)
		_parry_box.missed.connect(_on_parry_missed)
	hitbox.got_parried.connect(_on_attack_parried)
	hitbox.ended.connect(_on_attack_ended)
	animation_tree.animation_finished.connect(_on_animation_finished)
	cancel_recharge_timer.wait_time = cancel_stamina_refill_rate
	cancel_recharge_timer.timeout.connect(refill_cancel_meter)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	set_anim_state()
	pass

func _physics_process(delta: float) -> void:
	
	determine_anim(delta)
	
	#Make sure the players always face each other
	if(other_player.position.x < position.x):
		rotation.y = PI
		facing_sign = -1.0
	else:
		rotation.y = 0
		facing_sign = 1.0
	
	velocity += get_gravity()*delta
	
	
	#Make the gravity increase on the way down only
	if(!is_on_floor()):
		velocity.y -= jump_downforce
	
	if(is_stunned):
		if(is_on_floor()): velocity.x = 0
	elif(is_attack_locked):
		if(is_on_floor() && !is_dashing): velocity.x = 0
	elif(can_move && !is_dashing):
		if(is_on_floor()): #Make it so that you can't move in air but you can still change dash direction
			velocity.x = input.input_X*move_speed
		if(input.input_X != 0): facing_direction = input.input_X
		
	if(!is_dashing):
		velocity.x = clampf(velocity.x,-MAX_SPEED,MAX_SPEED)
	else: #Decay the dash until it is under the max speed
		var _dir : float = signf(velocity.x)
		if(is_on_floor()):
			velocity.x = lerpf(velocity.x, _dir*MAX_SPEED, ground_dash_decay)
		else:
			velocity.x = lerpf(velocity.x, _dir*MAX_SPEED, air_dash_decay)

		if(absf(velocity.x) <= MAX_SPEED+0.1):
			velocity.x = _dir*MAX_SPEED
			is_dashing = false
	
	move_and_slide()
	pass

func _on_dash_input():
	if(is_dashing): return
	is_dashing = true
	velocity.x = (facing_direction*dash_speed)

func _on_attack_input():
	if(is_stunned || can_move == false): return
	# Mid-slash presses are ignored, so a slash can't be restarted to hit again.
	if(is_attacking()): return
	if(is_on_floor()):
		hitbox.begin_slash()
		is_attack_locked = true
		animation_tree.set("parameters/Attack One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

## The hitbox says the attack is over, so the player can walk again.
func _on_attack_ended():
	is_attack_locked = false

func _on_animation_finished(anim_name : StringName):
	if(anim_name == ATTACK_ANIMATION): hitbox.end_attack()


func _on_parry_input():
	if(is_stunned or is_parry_window_open() || !can_move): return
	for _parry_box in parry_hurtboxes:
		_parry_box.open_window()
	if(is_on_floor()):
		animation_tree.set("parameters/Block One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func is_parry_window_open() -> bool:
	for _parry_box in parry_hurtboxes:
		if(_parry_box.is_window_open()): return true
	return false

## Defender side: an attack hit our body, so the attacker wins the round.
func _on_hurt(by : Hitbox):
	if(curr_anim == AnimStates.CROUCH):
		#Play crouching hurt one shot
		animation_tree.set("parameters/Crouching Hurt One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		pass
	else:
		#Play standing hurt one shot
		animation_tree.set("parameters/Standing Hurt One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		pass
	
	EventBus.round_end.emit(by.owner_player_controller)

## Defender side: we parried the other player's attack.
func _on_parried_attack(attacker_hitbox : Hitbox):
	# One box caught it: close the others quietly so they don't report a miss.
	for _parry_box in parry_hurtboxes:
		_parry_box.close_window()
	print(name, " parried ", attacker_hitbox.owner_player_controller.name)

## Attacker side: our attack was parried, so we're staggered for a moment.
func _on_attack_parried(by : ParryHurtbox):
	animation_tree.set("parameters/Attack One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	hitbox.end_attack()
	stun(parry_stun_time)

## Our parry caught nothing: we're open for a moment so the other player can punish.
func _on_parry_missed():
	# Every box reports its own miss at the same moment; only stun once.
	if(is_stunned): return
	stun(parry_whiff_recovery)

## Stops moving, attacking and parrying for `seconds`.
func stun(seconds : float):
	is_stunned = true
	is_dashing = false
	_stun_timer = get_tree().create_timer(seconds, false, true)
	_stun_timer.timeout.connect(_on_stun_timeout.bind(_stun_timer))

func _on_stun_timeout(timer : SceneTreeTimer):
	if(timer == _stun_timer): is_stunned = false

func _on_crouch_input():
	
	if(curr_cancel_stamina > 0):
		if(is_attacking()):
			curr_cancel_stamina -=1
			animation_tree.set("parameters/Attack One Shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
			hitbox.end_attack()
			EventBus.stamina_use.emit(self)
			cancel_recharge_timer.start()
		elif (is_dashing):
			curr_cancel_stamina -=1
			is_dashing = false
			velocity.x = 0
			EventBus.stamina_use.emit(self)
			cancel_recharge_timer.start()
		print(curr_cancel_stamina)
	
	if(!can_move): return
	
	curr_anim = AnimStates.CROUCH
	velocity.x = 0
	can_move = false
	pass

func _on_crouch_end_input():
	# Make sure that the user was actually crouching
	if(curr_anim == AnimStates.CROUCH):
		curr_anim = AnimStates.IDLE
		can_move = true


func _on_jump_input():
	if(is_on_floor()):
		velocity.y = jump_speed
		animation_tree.set("parameters/Jump One Shot/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	pass

func set_anim_state():
	if(!is_on_floor()):
		curr_anim = AnimStates.IN_AIR
		return
	
	if(curr_anim == AnimStates.CROUCH):return
	
	#Walking toward the way you face is WALK, away from it is REVERSE_WALK,
	#so facing -X turns moving in +X into walking backwards
	var _forward_speed : float = velocity.x * facing_sign
	if(_forward_speed > 0.1):
		curr_anim = AnimStates.WALK
	elif(_forward_speed < -0.1):
		curr_anim = AnimStates.REVERSE_WALK
	else:
		curr_anim = AnimStates.IDLE

func determine_anim(delta :float):
	match curr_anim:
		AnimStates.IDLE:
			animation_tree.set("parameters/Movement/transition_request","Idle")
		AnimStates.WALK:
			animation_tree.set("parameters/Movement/transition_request","Walking")
		AnimStates.REVERSE_WALK:
			animation_tree.set("parameters/Movement/transition_request","Reverse Walking")
		AnimStates.CROUCH:
			animation_tree.set("parameters/Movement/transition_request","Crouching")

	
func find_other_player() -> PlayerController:
	var _players : Array[Node] = get_tree().get_nodes_in_group("Players")
	
	for player in _players:
		if(player != self):
			return player as PlayerController
	return null

func is_attacking()-> bool:
	return animation_tree.get("parameters/Attack One Shot/active")

func refill_cancel_meter():
	if(curr_cancel_stamina == max_cancel_stamina): return
	
	curr_cancel_stamina+=1
	EventBus.stamina_update.emit(self)
	
	if(curr_cancel_stamina < max_cancel_stamina):
		cancel_recharge_timer.start()
	
