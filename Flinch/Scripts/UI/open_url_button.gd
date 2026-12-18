class_name OpenUrlButton
extends Button
## A button that opens a web page when pressed (a new tab in the web build,
## the default browser on desktop). Set the address in the Inspector.

@export var url: String


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	if url.is_empty():
		push_warning("%s has no URL set." % name)
		return
	var error := OS.shell_open(url)
	if error != OK:
		push_error("%s could not open %s (error %d)." % [name, url, error])
