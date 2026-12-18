extends Node

signal round_end(_winner:PlayerController)

## Emitted by SceneTransition just before a scene change starts.
signal scene_changing(from_path: String, to_path: String)
## Emitted by SceneTransition once the new scene is the current scene.
signal scene_changed(new_scene: Node)

signal stamina_use(_user:PlayerController)

signal stamina_update(_user:PlayerController)
