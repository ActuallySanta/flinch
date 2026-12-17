extends Hurtbox
class_name ParryHurtbox
## A Hurtbox that turns an incoming attack into a parry instead of a hit.
## It is only touchable while its parry window is open (open_window()).
## On a parry, both sides are told: this box emits `parried`, and the
## attacking Hitbox emits `got_parried`.

## How long the parry stays active after open_window(), in seconds.
@export var parry_window : float = 0.2

## Emitted on the defender's side when an attack is parried.
signal parried(attacker_hitbox : Hitbox)
## Emitted when the window runs out without parrying anything (a whiff).
signal missed

var _window_timer : SceneTreeTimer
var _window_open : bool = false

func _ready() -> void:
	# Closed until the player parries. monitorable is what lets a Hitbox see us.
	monitorable = false

## Parry beats a body hit landed in the same frame.
func get_contact_priority() -> int:
	return 10

func is_window_open() -> bool:
	return _window_open

## Opens the parry window for parry_window seconds.
func open_window() -> void:
	_window_open = true
	set_deferred("monitorable", true)
	_window_timer = get_tree().create_timer(parry_window, false, true)
	_window_timer.timeout.connect(_on_window_timeout.bind(_window_timer))

func close_window() -> void:
	_window_open = false
	_window_timer = null
	set_deferred("monitorable", false)

func _on_window_timeout(timer : SceneTreeTimer) -> void:
	# Ignore timers from an earlier window that was re-opened.
	if timer == _window_timer:
		close_window()
		missed.emit()

func receive_hit(by : Hitbox) -> void:
	print("PARRIED!")
	close_window()
	parried.emit(by)
	by.got_parried.emit(self)
