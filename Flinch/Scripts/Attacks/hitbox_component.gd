extends Area3D
class_name Hitbox

@export var AttackInfo : Attack = Attack.new()
@export var owner_hurtbox:Hurtbox
@export var owner_player_controller : PlayerController
signal Hit(target : Hurtbox)

func _on_area_entered(area: Area3D) -> void:
	if(area is Hurtbox and area != owner_hurtbox):
		print("HIT!")
		Hit.emit(area)
		EventBus.round_end.emit(owner_player_controller)
		
