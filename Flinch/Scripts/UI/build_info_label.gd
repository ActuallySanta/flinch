class_name BuildInfoLabel
extends Label
## Shows which build is running ("Build <commit> · <date>"), so it's easy to
## tell whether a browser is still on an old cached web build.
## The deploy workflow (.github/workflows/deploy-web.yml) writes the stamp file
## and the Web preset ships it; local runs have no stamp and say "Build dev".

const BUILD_INFO_PATH := "res://build_info.txt"


func _ready() -> void:
	var stamp := ""
	if FileAccess.file_exists(BUILD_INFO_PATH):
		stamp = FileAccess.get_file_as_string(BUILD_INFO_PATH).strip_edges()
	text = "Build " + (stamp if not stamp.is_empty() else "dev")
