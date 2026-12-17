extends Area3D
class_name Hitbox
## The damaging part of an attack. It collects every Hurtbox it touches in a
## physics frame, then resolves once: the touched hurtbox with the highest
## priority receives the hit (so a ParryHurtbox wins over the body Hurtbox).

@export var AttackInfo : Attack = Attack.new()
@export var owner_hurtbox:Hurtbox
@export var owner_player_controller : PlayerController

## Emitted on the attacker's side when the attack lands on a body.
signal landed(target : Hurtbox)
## Emitted on the attacker's side when the attack is parried.
signal got_parried(by : ParryHurtbox)

var _pending : Array[Hurtbox] = []

func _on_area_entered(area: Area3D) -> void:
	if not (area is Hurtbox): return
	var _hurtbox := area as Hurtbox
	if _hurtbox == owner_hurtbox: return
	if _hurtbox.owner_player_controller == owner_player_controller: return

	if _pending.is_empty():
		_resolve_contacts.call_deferred()
	_pending.append(_hurtbox)

func _resolve_contacts() -> void:
	var _best : Hurtbox = null
	for _hurtbox in _pending:
		if _best == null or _hurtbox.get_contact_priority() > _best.get_contact_priority():
			_best = _hurtbox
	_pending.clear()
	if _best == null or not monitoring: return

	# One contact per swing: stop detecting until the attack turns us on again.
	set_deferred("monitoring", false)
	_best.receive_hit(self)
