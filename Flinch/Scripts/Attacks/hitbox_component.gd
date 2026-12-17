extends Area3D
class_name Hitbox
## The damaging part of an attack. It collects every Hurtbox it touches in a
## physics frame, then resolves once: the touched hurtbox with the highest
## priority receives the hit (so a ParryHurtbox wins over the body Hurtbox).
## Each slash connects at most once: after a hit or a parry, every further
## contact is ignored until begin_slash() starts the next slash.

@export var AttackInfo : Attack = Attack.new()
@export var owner_hurtbox:Hurtbox
@export var owner_player_controller : PlayerController

## Emitted on the attacker's side when the attack lands on a body.
signal landed(target : Hurtbox)
## Emitted on the attacker's side when the attack is parried.
signal got_parried(by : ParryHurtbox)

var _pending : Array[Hurtbox] = []
## True once this slash has hit or been parried.
var _has_connected : bool = false

## Called when a new slash starts, so it can connect once again.
func begin_slash() -> void:
	_has_connected = false
	_pending.clear()

func _on_area_entered(area: Area3D) -> void:
	if _has_connected: return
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
	if _best == null or _has_connected: return

	# The slash animation may keep turning monitoring back on, so the flag,
	# not monitoring, is what stops a second hit. Turning monitoring off
	# also covers a slash cut short before its own key switches it off.
	_has_connected = true
	set_deferred("monitoring", false)
	_best.receive_hit(self)
