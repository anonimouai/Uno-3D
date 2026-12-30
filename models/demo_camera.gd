extends Camera3D
## Perspective orbit camera that frames everything under ../Props. Drag with the left mouse button to orbit,
## scroll to zoom. Arguments after `--`: --orbit=<deg/s> --zoom=<factor> --az=<deg> --el=<deg>
## --up=<fraction>  looks higher (part of the picture's height), which moves the scene down in the picture

@export var azimuth := -36.0
@export var elevation := 27.0
@export var zoom := 1.0  ## start closer in (< 1) or further out (> 1)
@export var auto_orbit := 0.0  ## degrees per second (the menu backdrop uses this)

var _center := Vector3.ZERO
var _radius := 10.0
var _distance := 1.0


func _ready() -> void:
	fov = 32.0
	var bounds := AABB()
	var first := true
	for node in get_parent().get_node("Props").find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var box := mi.global_transform * mi.get_aabb()
		if box.size.x > 100.0:
			continue  # backdrop ground
		bounds = box if first else bounds.merge(box)
		first = false
	_center = bounds.get_center()
	_radius = max(bounds.size.length() * 0.5, 1.0)
	_distance = _radius / tan(deg_to_rad(fov * 0.5)) * 0.72 * zoom
	far = 600.0
	near = max(0.05, _radius * 0.002)
	for a in OS.get_cmdline_user_args():  # trailer capture: --orbit=<deg/s> --zoom=<factor> --az=<deg> --el=<deg>
		if a.begins_with("--orbit="):
			auto_orbit = a.trim_prefix("--orbit=").to_float()
		elif a.begins_with("--zoom="):
			_distance /= a.trim_prefix("--zoom=").to_float()
		elif a.begins_with("--az="):
			azimuth = a.trim_prefix("--az=").to_float()
		elif a.begins_with("--el="):
			elevation = a.trim_prefix("--el=").to_float()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--up="):
			_center.y += a.trim_prefix("--up=").to_float() * 2.0 * _distance * tan(deg_to_rad(fov * 0.5))
	_update()


func _process(delta: float) -> void:
	if auto_orbit != 0.0:
		azimuth += auto_orbit * delta
		_update()


func _update() -> void:
	var az := deg_to_rad(azimuth)
	var el := deg_to_rad(elevation)
	var dir := Vector3(-cos(el) * sin(az), sin(el), cos(el) * cos(az))
	global_position = _center + dir * _distance
	look_at(_center, Vector3.UP)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		azimuth -= event.relative.x * 0.3
		elevation = clamp(elevation + event.relative.y * 0.2, 4.0, 85.0)
		_update()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_distance *= 0.9
			_update()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_distance *= 1.1
			_update()
