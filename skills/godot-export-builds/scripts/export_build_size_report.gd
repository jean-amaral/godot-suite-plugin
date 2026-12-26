@tool
extends EditorScript

## Expert Build Size Analyzer.
## Scans resources and identifies the largest contributors to build size.

func _run() -> void:
	var files: Array = _get_all_files("res://")
	var sorted_files: Array[Dictionary] = []
	
	for f in files:
		var size: int = _get_file_size(f)
		sorted_files.append({"path": f, "size": size})
		
	sorted_files.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.size > b.size)
	
	print("--- Top 20 Largest Resources ---")
	for i in range(min(20, sorted_files.size())):
		var f: Dictionary = sorted_files[i]
		print("%s: %.2f MB" % [f.path, f.size / 1024.0 / 1024.0])

func _get_file_size(file_path: String) -> int:
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file:
		var length: int = file.get_length()
		file.close()
		return length
	return 0

func _get_all_files(path: String) -> Array:
	var arr: Array = []
	var dir := DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				arr.append_array(_get_all_files(path + file_name + "/"))
			else:
				arr.append(path + file_name)
			file_name = dir.get_next()
	return arr
