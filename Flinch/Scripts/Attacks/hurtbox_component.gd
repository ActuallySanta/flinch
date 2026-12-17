extends Area3D
class_name Hurtbox
## An area that can be struck by a Hitbox. The Hitbox finds it and calls
## receive_hit(); this base version means "the attack landed on the body".
## Subclasses (ParryHurtbox) override receive_hit() to react differently.

## The player this hurtbox belongs to.
@export var owner_player_controller : PlayerController

## Emitted when an attack lands on this hurtbox.
signal hurt(by : Hitbox)

## When two hurtboxes of the same player are touched in the same frame,
## the one with the higher priority wins (a parry beats a body hit).
func get_contact_priority() -> int:
	return 0

## Called by the Hitbox once it has decided this hurtbox is the one it struck.
func receive_hit(by : Hitbox) -> void:
	print("HIT!")
	hurt.emit(by)
	by.landed.emit(self)
