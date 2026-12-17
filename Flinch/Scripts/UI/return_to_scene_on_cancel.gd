class_name ReturnToSceneOnCancel
extends Node
## Loads another scene when the "ui_cancel" action (Escape by default) is pressed.
## Placeholder way to leave a match until there is a pause menu.

@export_file("*.tscn") var target_scene: String


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not target_scene.is_empty():
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file(target_scene)
