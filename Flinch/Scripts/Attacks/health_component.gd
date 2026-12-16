extends Node
class_name Entity_Health

@export var max_health : float = 3

@onready var curr_health = max_health

signal damage_taken
signal entity_death

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func take_damage(_amount_taken : float):
	curr_health-=damage_taken
	
	if(curr_health>0):
		damage_taken.emit()
	else:
		entity_death.emit()
