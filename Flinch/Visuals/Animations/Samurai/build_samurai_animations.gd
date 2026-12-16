@tool
extends EditorScript
## Builds samurai_animations.res, one AnimationLibrary holding every Mixamo clip in Source/.
##
## Run it from the Script editor (File > Run, or Ctrl+Shift+X) after adding or changing clips.
##
## Why it exists: the clips were made by uploading the samurai (a Rigify metarig) to Mixamo.
## Mixamo kept the samurai's bone names, so the clips play on the model directly, but it put the
## hip motion on the armature node `metarig` instead of on the hip bone `spine`. Played raw, every
## clip starts at a different spot and the run/walk clips walk away and snap back on each loop.
## This script fixes that, per clip:
##   1. moves the whole clip so the hips start right above the model's origin (no jumps between clips);
##   2. for looping clips, removes the steady forward travel so they play in place
##      (the PlayerController moves the body), keeping the hip sway and bob.
## Non-looping clips keep their travel (lunges, jumps, deaths).

const SOURCE_DIR := "res://Visuals/Animations/Samurai/Source"
const MODEL_PATH := "res://Visuals/Models/Samurai.fbx"
const OUTPUT_PATH := "res://Visuals/Animations/Samurai/samurai_animations.res"
## Clips whose name starts with one of these loop and get their travel removed.
const LOOPING_PREFIXES: PackedStringArray = ["idle", "run", "walk"]
const ARMATURE_NODE := "metarig"
const HIP_BONE := "spine"


func _run() -> void:
	build()


static func build() -> Error:
	var model: Node = (load(MODEL_PATH) as PackedScene).instantiate()
	var rest_hips: Vector3 = _hip_position(model, Transform3D.IDENTITY, true)
	var reset := _make_reset(model.get_node(ARMATURE_NODE))
	model.free()

	var library := AnimationLibrary.new()
	library.add_animation(&"RESET", reset)
	var files := DirAccess.get_files_at(SOURCE_DIR)
	files.sort()
	for file in files:
		if file.get_extension().to_lower() != "fbx":
			continue
		var clip_name := file.get_basename()
		var anim := _load_clip(SOURCE_DIR.path_join(file), rest_hips, _is_looping(clip_name))
		if anim == null:
			push_warning("Skipped %s: no animation found." % file)
			continue
		library.add_animation(clip_name, anim)

	var err := ResourceSaver.save(library, OUTPUT_PATH)
	print("Samurai animations: saved %d clips to %s (%s)" % [library.get_animation_list().size(), OUTPUT_PATH, error_string(err)])
	return err


## RESET holds the armature node at its imported transform (it carries Blender's -90° X turn).
## An AnimationTree blends every track toward RESET; without it, `metarig` falls back to
## zero rotation and the samurai tips over. Bones need no tracks here: they fall back to their rest.
static func _make_reset(armature: Node3D) -> Animation:
	var anim := Animation.new()
	anim.length = 0.001
	var pos := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(pos, NodePath(ARMATURE_NODE))
	anim.position_track_insert_key(pos, 0.0, armature.position)
	var rot := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(rot, NodePath(ARMATURE_NODE))
	anim.rotation_track_insert_key(rot, 0.0, armature.quaternion)
	return anim


static func _is_looping(clip_name: String) -> bool:
	for prefix in LOOPING_PREFIXES:
		if clip_name.begins_with(prefix):
			return true
	return false


static func _load_clip(path: String, rest_hips: Vector3, looping: bool) -> Animation:
	var scene: Node = (load(path) as PackedScene).instantiate()
	var players := scene.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		scene.free()
		return null
	var player: AnimationPlayer = players[0]
	var anim: Animation = player.get_animation(player.get_animation_list()[0]).duplicate(true)
	# Hip bone offset inside the armature node, already scaled by the node's import scale.
	var armature: Node3D = scene.get_node(ARMATURE_NODE)
	var hip_offset: Vector3 = _hip_position(scene, Transform3D(Basis.from_scale(armature.scale), Vector3.ZERO), false)
	scene.free()

	anim.loop_mode = Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE
	var pos_track := anim.find_track(NodePath(ARMATURE_NODE), Animation.TYPE_POSITION_3D)
	var rot_track := anim.find_track(NodePath(ARMATURE_NODE), Animation.TYPE_ROTATION_3D)
	if pos_track == -1:
		return anim

	var hips_at := func(key: int) -> Vector3:
		var t := anim.track_get_key_time(pos_track, key)
		var rot := Quaternion.IDENTITY if rot_track == -1 else anim.rotation_track_interpolate(rot_track, t)
		return anim.track_get_key_value(pos_track, key) + rot * hip_offset

	var key_count := anim.track_get_key_count(pos_track)
	var first: Vector3 = hips_at.call(0)
	var drift: Vector3 = hips_at.call(key_count - 1) - first
	var length := maxf(anim.length, 0.0001)
	for key in key_count:
		var t := anim.track_get_key_time(pos_track, key)
		var shift := Vector3(rest_hips.x - first.x, 0.0, rest_hips.z - first.z)
		if looping:
			shift -= Vector3(drift.x, 0.0, drift.z) * (t / length)
		anim.track_set_key_value(pos_track, key, anim.track_get_key_value(pos_track, key) + shift)
	return anim


## Hip bone position. With use_node_transform, in the scene's space using the armature node's
## own transform; otherwise relative to the armature node, through `armature_xform`.
static func _hip_position(scene: Node, armature_xform: Transform3D, use_node_transform: bool) -> Vector3:
	var armature: Node3D = scene.get_node(ARMATURE_NODE)
	var skeleton: Skeleton3D = armature.find_children("*", "Skeleton3D", true, false)[0]
	var bone := skeleton.find_bone(HIP_BONE)
	var hip_in_skeleton: Vector3 = skeleton.get_bone_global_rest(bone).origin
	var xform := armature.transform if use_node_transform else armature_xform
	return xform * (skeleton.transform * hip_in_skeleton)
