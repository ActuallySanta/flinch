class_name SceneTransition
extends Object
## Static helpers for moving between scenes. Call from anywhere, e.g.
## SceneTransition.go_to_main_menu().
##
## Signals live on EventBus (GDScript has no static signals):
## - EventBus.scene_changing(from_path, to_path): before the change starts.
## - EventBus.scene_changed(new_scene): once the new scene is current.

const MAIN_MENU := "uid://celzdi2j5emp6"
const SETTINGS := "uid://cepys34djpg3l"
const CHARACTER_SELECT := "uid://b0gwj1qczxmi6"
const STAGE_SELECT := "uid://co88q4lgr87dc"
const GAMEPLAY := "uid://baqxqv84beetg"


static func go_to_main_menu() -> void:
	change_scene(MAIN_MENU)


static func go_to_settings() -> void:
	change_scene(SETTINGS)


static func go_to_character_select() -> void:
	change_scene(CHARACTER_SELECT)


static func go_to_stage_select() -> void:
	change_scene(STAGE_SELECT)


static func go_to_gameplay() -> void:
	change_scene(GAMEPLAY)


static func reload_current_scene() -> void:
	var tree := _tree()
	var current := tree.current_scene
	if current == null or current.scene_file_path.is_empty():
		push_warning("SceneTransition: no current scene file to reload.")
		return
	change_scene(current.scene_file_path)


## Loads the scene at scene_path (a res:// path or uid:// string).
static func change_scene(scene_path: String) -> void:
	if scene_path.is_empty():
		push_warning("SceneTransition: empty scene path.")
		return
	var tree := _tree()
	var from_path := ""
	if tree.current_scene != null:
		from_path = tree.current_scene.scene_file_path
	EventBus.scene_changing.emit(from_path, scene_path)
	var error := tree.change_scene_to_file(scene_path)
	if error != OK:
		push_error("SceneTransition: could not load %s (error %d)." % [scene_path, error])
		return
	await tree.scene_changed
	EventBus.scene_changed.emit(tree.current_scene)


static func quit_game() -> void:
	_tree().quit()


static func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
