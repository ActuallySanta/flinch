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
## Emitted when the whole attack is over (its animation finished, or it was
## cancelled or parried), so the owner can act again.
signal ended

var _pending : Array[Hurtbox] = []
## True once this slash has hit or been parried.
var _has_connected : bool = false

## Called when a new slash starts, so it can connect once again.
func begin_slash() -> void:
	_has_connected = false
	_pending.clear()

## Shuts this slash off: it stops touching hurtboxes and ignores any contact
## still waiting to resolve, until begin_slash() starts the next slash.
## Use it when a slash ends early (cancelled or parried), since the slash
## animation's own key that switches monitoring off never gets to play.
func end_slash() -> void:
	# The flag, not monitoring, is what blocks a hit: the slash animation may
	# turn monitoring back on, and a contact may already be queued this frame.
	_has_connected = true
	_pending.clear()
	# Deferred, because monitoring can't change while overlaps are processed.
	set_deferred("monitoring", false)

## Ends the whole attack: shuts the slash off and emits `ended`.
## Call it when the slash animation finishes, or when the attack is cut short.
func end_attack() -> void:
	end_slash()
	ended.emit()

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

	# Each slash connects once: shut it off before handing over the hit.
	end_slash()
	_best.receive_hit(self)
