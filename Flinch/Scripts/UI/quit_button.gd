class_name QuitButton
extends Button
## A button that closes the game when pressed.


func _ready() -> void:
	pressed.connect(SceneTransition.quit_game)
