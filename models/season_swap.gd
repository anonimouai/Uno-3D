extends Node3D
## Season swap for the demo: every model shares the pack's textures, so a season is
## just a different texture per material. Keys 1-4: base / spring / autumn / winter. Esc: menu.

@export var variant := "base"

const VARIANTS := ["base", "spring", "autumn", "winter"]

var _materials := {}  # material name -> duplicated StandardMaterial3D (shared by all instances)


func _ready() -> void:
	adopt(self)
	apply(variant)


func adopt(root: Node) -> void:
	## Route a (possibly runtime-spawned) model's materials through the shared season materials.
	var nodes := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		nodes.append(root)
	for node in nodes:
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i) as StandardMaterial3D
			if mat == null:
				continue
			var key := mat.resource_name
			if not _materials.has(key):
				_materials[key] = mat.duplicate()
				var path := _texture_for(key, variant)
				if ResourceLoader.exists(path):
					(_materials[key] as StandardMaterial3D).albedo_texture = load(path)
			mi.set_surface_override_material(i, _materials[key])


func _texture_for(material_name: String, v: String) -> String:
	material_name = material_name.get_slice("@", 0)  # "T_grass@ground": the backdrop plane's own material
	var base := "atlas" if material_name.begins_with("Atlas") else "t_" + material_name.trim_prefix("T_")
	var path := "res://Textures/%s_%s.png" % [base, v]
	if v == "base" or not ResourceLoader.exists(path):
		path = "res://Textures/%s.png" % base
	return path


func apply(v: String) -> void:
	for key in _materials:
		var path := _texture_for(key, v)
		if ResourceLoader.exists(path):
			(_materials[key] as StandardMaterial3D).albedo_texture = load(path)
	variant = v


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		apply(VARIANTS[event.keycode - KEY_1])
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if ResourceLoader.exists("res://demo/menu.tscn") and get_tree().current_scene == self:
			get_tree().change_scene_to_file("res://demo/menu.tscn")
