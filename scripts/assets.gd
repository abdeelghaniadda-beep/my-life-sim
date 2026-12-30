extends RefCounted
## Central asset lookup. Every sprite lives in /assets/ using the manifest
## naming convention ([view]_[zone]_[item]_[WxH].png). Loading goes through
## here so a missing file degrades to procedural placeholder drawing instead
## of crashing the game.

static func tex(file_name: String) -> Texture2D:
	if file_name.is_empty():
		return null
	var path := "res://assets/" + file_name
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path)
	return null
