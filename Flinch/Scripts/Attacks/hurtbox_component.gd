extends Area3D
class_name Hurtbox

@export var parent_player : PlayerController

func attack(attacker:Hitbox):
	assert(attacker != null, "NULL ")
