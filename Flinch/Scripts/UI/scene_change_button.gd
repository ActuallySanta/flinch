class_name SceneChangeButton
extends Button
## A button that loads another scene when pressed.
## Pick the target scene in the Inspector.

@export_file("*.tscn") var target_scene: String
## Give this button keyboard/gamepad focus when its screen opens.
@export var grab_focus_on_ready: bool = false


func _ready() -> void:
	pressed.connect(_on_pressed)
	if grab_focus_on_ready:
		grab_focus()


func _on_pressed() -> void:
	if target_scene.is_empty():
		push_warning("%s has no target scene set." % name)
		return
	get_tree().change_scene_to_file(target_scene)
