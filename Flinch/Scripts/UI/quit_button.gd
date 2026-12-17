class_name QuitButton
extends Button
## A button that closes the game when pressed.


func _ready() -> void:
	pressed.connect(get_tree().quit)
